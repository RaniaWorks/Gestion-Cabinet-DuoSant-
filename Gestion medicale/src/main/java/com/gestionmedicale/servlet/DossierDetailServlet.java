package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;

public class DossierDetailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String medecinNom  = (String) req.getSession().getAttribute("medecinNom");
        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        String userId      = (String) req.getSession().getAttribute("userId");

        if (medecinNom == null) { resp.sendRedirect("login"); return; }

        String patientId = req.getParameter("id");
        if (patientId == null || patientId.isBlank()) {
            resp.sendRedirect("dossiers"); return;
        }

        // Initiales + rôle
        req.setAttribute("initiales", initiales(medecinNom));
        req.setAttribute("medecinRole", medecinRole);
        req.setAttribute("medecinNom",  medecinNom);
        req.setAttribute("dashLink",    dashLink(medecinRole));
        req.setAttribute("peutModifier", "secretaire".equals(medecinRole));

        // Accès aux onglets selon le rôle
        boolean voitGastro   = "gastrologue".equals(medecinRole)
                             || "infirmier".equals(medecinRole)
                             || "secretaire".equals(medecinRole)
                             || "admin".equals(medecinRole);
        boolean voitDentaire = "dentiste".equals(medecinRole)
                             || "secretaire".equals(medecinRole)
                             || "admin".equals(medecinRole);
        boolean voitExamens  = "gastrologue".equals(medecinRole)
                             || "infirmier".equals(medecinRole)
                             || "secretaire".equals(medecinRole)
                             || "admin".equals(medecinRole);
        boolean peutAjouterAntecedent = "gastrologue".equals(medecinRole)
                                      || "dentiste".equals(medecinRole)
                                      || "secretaire".equals(medecinRole);

        req.setAttribute("voitGastro",              voitGastro);
        req.setAttribute("voitDentaire",            voitDentaire);
        req.setAttribute("voitExamens",             voitExamens);
        req.setAttribute("peutAjouterAntecedent",   peutAjouterAntecedent);

        // Flash messages
        String flashOk  = (String) req.getSession().getAttribute("flashOk");
        String flashErr = (String) req.getSession().getAttribute("flashErr");
        req.getSession().removeAttribute("flashOk");
        req.getSession().removeAttribute("flashErr");
        req.setAttribute("flashOk",  flashOk);
        req.setAttribute("flashErr", flashErr);

        // Ordonnance à afficher ?
        boolean showOrdonnance = Boolean.TRUE.equals(req.getSession().getAttribute("showOrdonnance"));
        if (showOrdonnance) {
            req.setAttribute("showOrdonnance",      true);
            req.setAttribute("ordonnanceMeds",      req.getSession().getAttribute("ordonnanceMeds"));
            req.setAttribute("ordonnanceExamens",   req.getSession().getAttribute("ordonnanceExamens"));
            req.setAttribute("ordonnancePatient",   req.getSession().getAttribute("ordonnancePatient"));
            req.setAttribute("ordonnanceMedecin",   req.getSession().getAttribute("ordonnanceMedecin"));
            req.setAttribute("ordonnanceService",   req.getSession().getAttribute("ordonnanceService"));
            req.setAttribute("ordonnanceType",      req.getSession().getAttribute("ordonnanceType"));
            req.setAttribute("ordonnanceTypeExamen", req.getSession().getAttribute("ordonnanceTypeExamen"));
            
            req.getSession().removeAttribute("showOrdonnance");
            req.getSession().removeAttribute("ordonnanceMeds");
            req.getSession().removeAttribute("ordonnanceExamens");
            req.getSession().removeAttribute("ordonnancePatient");
            req.getSession().removeAttribute("ordonnanceMedecin");
            req.getSession().removeAttribute("ordonnanceService");
            req.getSession().removeAttribute("ordonnanceType");
            req.getSession().removeAttribute("ordonnanceTypeExamen");
        }

        // ── 1. Infos générales patient ───────────────────────────────────────
        Map<String,String> patient = null;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, p.nom, p.prenom, p.sexe, p.telephone, p.adresse, " +
                 "       DATE_FORMAT(p.date_naissance,'%d/%m/%Y') AS ddn_fmt, " +
                 "       TIMESTAMPDIFF(YEAR, p.date_naissance, CURDATE()) AS age, " +
                 "       dm.groupe_sanguin, dm.allergies, dm.antecedents " +
                 "FROM patients p " +
                 "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                 "WHERE p.id = ?")) {
            ps.setString(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    patient = new LinkedHashMap<>();
                    String prenom = rs.getString("prenom");
                    String nom    = rs.getString("nom");
                    patient.put("id",          patientId);
                    patient.put("prenom",      prenom);
                    patient.put("nom",         nom);
                    patient.put("nomComplet",  prenom + " " + nom);
                    patient.put("sexe",        nvl(rs.getString("sexe"), "—"));
                    patient.put("tel",         nvl(rs.getString("telephone"), "—"));
                    patient.put("adresse",     nvl(rs.getString("adresse"), "—"));
                    patient.put("ddn",         nvl(rs.getString("ddn_fmt"), "—"));
                    patient.put("age",         rs.getString("age") != null ? rs.getString("age") + " ans" : "—");
                    patient.put("groupe",      nvl(rs.getString("groupe_sanguin"), "—"));
                    patient.put("allergie",    nvl(rs.getString("allergies"), "Aucune"));
                    patient.put("antecedents", nvl(rs.getString("antecedents"), "—"));
                    patient.put("ini",         ini2(prenom, nom));
                }
            }
        } catch (Exception e) { e.printStackTrace(); }

        if (patient == null) { resp.sendRedirect("dossiers"); return; }
        req.setAttribute("patient",    patient);
        req.setAttribute("patientId",  patientId);

        // ── 2. Historique des Consultations (Filtre intelligent par rôle) ────
        List<Map<String,String>> consultationsGastro   = new ArrayList<>();
        List<Map<String,String>> consultationsDentaire = new ArrayList<>();
        String sqlConsultations = "SELECT c.id, " +
                                  "       DATE_FORMAT(c.date_consultation,'%d/%m/%Y') AS date_fmt, " +
                                  "       DATE_FORMAT(c.date_consultation,'%H:%i') AS heure_fmt, " +
                                  "       c.motif, c.observations, c.diagnostic, c.service, " +
                                  "       c.decisions_medicales, c.actes_techniques_realises, " +
                                  "       u.prenom AS med_prenom, u.nom AS med_nom " +
                                  "FROM consultations c " +
                                  "JOIN utilisateurs u ON u.id = c.medecin_id " +
                                  "WHERE c.patient_id = ? ";

        if ("gastrologue".equals(medecinRole)) {
            sqlConsultations += "AND c.service = 'gastro' ";
        } else if ("dentiste".equals(medecinRole)) {
            sqlConsultations += "AND c.service = 'dentaire' ";
        }
        sqlConsultations += "ORDER BY c.date_consultation DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sqlConsultations)) {
            ps.setString(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,String> c = new LinkedHashMap<>();
                    c.put("id",      String.valueOf(rs.getInt("id")));
                    c.put("date",    nvl(rs.getString("date_fmt"),  "—"));
                    c.put("heure",   nvl(rs.getString("heure_fmt"), "—"));
                    c.put("motif",   nvl(rs.getString("motif"), "—"));
                    c.put("obs",     nvl(rs.getString("observations"), ""));
                    c.put("diag",    nvl(rs.getString("diagnostic"), "—"));
                    c.put("dec",     nvl(rs.getString("decisions_medicales"), ""));
                    c.put("acte",    nvl(rs.getString("actes_techniques_realises"), ""));
                    c.put("service", rs.getString("service"));
                    c.put("medecin", "Dr. " + rs.getString("med_prenom") + " " + rs.getString("med_nom"));
                    if ("gastro".equals(rs.getString("service"))) {
                        consultationsGastro.add(c);
                    } else {
                        consultationsDentaire.add(c);
                    }
                }                 
            }
        } catch (Exception e) { e.printStackTrace(); }
            req.setAttribute("consultationsGastro",   consultationsGastro);
            req.setAttribute("consultationsDentaire", consultationsDentaire);

        // ── 3. Examens (Masqués si le praticien connecté est dentiste) ───────
        List<Map<String,String>> examensPrescris = new ArrayList<>();
        List<Map<String,String>> examensRealises = new ArrayList<>();

        if (voitExamens && !"dentiste".equals(medecinRole)) {
            // Zone 1 : Examens prescrits
        	try (Connection conn = getConnection();
        		     PreparedStatement ps = conn.prepareStatement(
        		             "SELECT ep.id, ep.intitule, ep.statut, ep.notes, " +
        		             "       DATE_FORMAT(ep.date_prescription,'%d/%m/%Y') AS date_fmt, " +
        		             "       u.prenom AS med_prenom, u.nom AS med_nom " +
        		             "FROM examen_prescrit ep " +
        		             "JOIN utilisateurs u ON u.id = ep.medecin_id " +
        		             "WHERE ep.patient_id = ? " +
        		             "ORDER BY ep.date_prescription DESC")) {
                ps.setString(1, patientId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String,String> ex = new LinkedHashMap<>();
                        ex.put("id",       String.valueOf(rs.getInt("id")));
                        ex.put("intitule", nvl(rs.getString("intitule"), "—"));
                        ex.put("statut",   nvl(rs.getString("statut"),   "demande"));
                        ex.put("notes",    nvl(rs.getString("notes"),    ""));
                        ex.put("date",     nvl(rs.getString("date_fmt"), "—"));
                        ex.put("medecin",  "Dr. " + rs.getString("med_prenom") + " " + rs.getString("med_nom"));
                        examensPrescris.add(ex);
                    }
                }
            } catch (Exception e) { e.printStackTrace(); }

            // Zone 2 : Examens réalisés
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "SELECT e.id, e.type_examen, e.observations, e.resultats, " +
                     "       DATE_FORMAT(e.date_examen,'%d/%m/%Y') AS date_fmt, " +
                     "       DATE_FORMAT(e.date_examen,'%H:%i') AS heure_fmt, " +
                     "       u.prenom AS med_prenom, u.nom AS med_nom " +
                     "FROM examen e " +
                     "JOIN utilisateurs u ON u.id = e.gastrologue_id " +
                     "WHERE e.patient_id = ? " +
                     "ORDER BY e.date_examen DESC")) {
                ps.setString(1, patientId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String,String> ex = new LinkedHashMap<>();
                        ex.put("id",     String.valueOf(rs.getInt("id")));
                        ex.put("type",   nvl(rs.getString("type_examen"),  "—"));
                        ex.put("obs",    nvl(rs.getString("observations"), ""));
                        ex.put("res",    nvl(rs.getString("resultats"),    ""));
                        ex.put("date",   nvl(rs.getString("date_fmt"),     "—"));
                        ex.put("heure",  nvl(rs.getString("heure_fmt"),    "—"));
                        ex.put("medecin","Dr. " + rs.getString("med_prenom") + " " + rs.getString("med_nom"));
                        examensRealises.add(ex);
                    }
                }
            } catch (Exception e) { e.printStackTrace(); }
        }
        req.setAttribute("examensPrescris", examensPrescris);
        req.setAttribute("examensRealises", examensRealises);

        // ── 4. Traitements & Médicaments (Vision croisée de sécurité) ────────
        List<Map<String,Object>> traitementsEnCours   = new ArrayList<>();
        List<Map<String,Object>> traitementsHistorique = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT t.id AS t_id, t.date_debut, " +
                 "       c.date_consultation AS date_source, 'consultation' AS source_type, " +
                 "       c.diagnostic AS source_label, c.service AS provenance " +
                 "FROM traitement t " +
                 "JOIN consultations c ON c.id = t.consultation_id " +
                 "WHERE c.patient_id = ? " +
                 "UNION ALL " +
                 "SELECT t.id AS t_id, t.date_debut, " +
                 "       e.date_examen AS date_source, 'examen' AS source_type, " +
                 "       e.type_examen AS source_label, 'gastro' AS provenance " +
                 "FROM traitement t " +
                 "JOIN examen e ON e.id = t.examen_id " +
                 "WHERE e.patient_id = ? " +
                 "ORDER BY date_source DESC")) {
            ps.setString(1, patientId);
            ps.setString(2, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int tId = rs.getInt("t_id");
                    String provenance = rs.getString("provenance");

                    List<Map<String,String>> meds = new ArrayList<>();
                    boolean enCours = false;

                    try (PreparedStatement pm = conn.prepareStatement(
                            "SELECT nom, dosage, DATE_FORMAT(date_fin,'%d/%m/%Y') AS date_fin_fmt, date_fin " +
                            "FROM medicament WHERE traitement_id = ?")) {
                        pm.setInt(1, tId);
                        try (ResultSet rm = pm.executeQuery()) {
                            while (rm.next()) {
                                Map<String,String> m = new LinkedHashMap<>();
                                m.put("nom",    rm.getString("nom") + " (" + provenance + ")");
                                m.put("dosage", nvl(rm.getString("dosage"), ""));
                                m.put("fin",    nvl(rm.getString("date_fin_fmt"), "Traitement continu"));
                                meds.add(m);

                                java.sql.Date df = rm.getDate("date_fin");
                                if (df == null || df.after(new java.sql.Date(System.currentTimeMillis()))){
                                    enCours = true;
                                }
                            }
                        }
                    }

                    if (meds.isEmpty()) continue;

                    Map<String,Object> t = new LinkedHashMap<>();
                    t.put("id",          tId);
                    t.put("dateDebut",   rs.getString("date_debut") != null ? rs.getString("date_debut").substring(0, 10) : "—");
                    t.put("dateSource",  rs.getString("date_source") != null ? rs.getString("date_source").substring(0, 10) : "—");
                    t.put("sourceType",  rs.getString("source_type"));
                    t.put("sourceLabel", nvl(rs.getString("source_label"), "—"));
                    t.put("medicaments", meds);

                    if (enCours) {
                        traitementsEnCours.add(t);
                    } else {
                        traitementsHistorique.add(t);
                    }
                }
            }
        } catch (Exception e) { e.printStackTrace(); }

        req.setAttribute("traitementsEnCours",    traitementsEnCours);
        req.setAttribute("traitementsHistorique", traitementsHistorique);

        // ── 5. Sidebar patients récents ──────────────────────────────────────
        List<Map<String,String>> sidebarPatients = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, CONCAT(p.prenom,' ',p.nom) AS nom_complet, " +
                 "       (SELECT c.diagnostic FROM consultations c " +
                 "        WHERE c.patient_id=p.id " +
                 "        ORDER BY c.date_consultation DESC LIMIT 1) AS diag " +
                 "FROM patients p " +
                 "ORDER BY p.created_at DESC LIMIT 30");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,String> sp = new LinkedHashMap<>();
                String n  = rs.getString("nom_complet");
                int    sp2 = n.indexOf(' ');
                sp.put("id",   String.valueOf(rs.getInt("id")));
                sp.put("nom",  n);
                sp.put("ini",  sp2 > 0
                    ? n.substring(0,1).toUpperCase() + n.substring(sp2+1,sp2+2).toUpperCase()
                    : n.substring(0, Math.min(2,n.length())).toUpperCase());
                sp.put("diag", nvl(rs.getString("diag"), "—"));
                sidebarPatients.add(sp);
            }
        } catch (Exception e) { e.printStackTrace(); }
        req.setAttribute("sidebarPatients", sidebarPatients);

        req.getRequestDispatcher("/WEB-INF/vues/dossier-detail.jsp").forward(req, resp);
    }

    // ── doPost : Ajout d'un antécédent médical ───────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        String patientId   = req.getParameter("patientId");
        String ajout       = req.getParameter("antecedent_ajout");

        boolean peutAjouter = "gastrologue".equals(medecinRole)
                           || "dentiste".equals(medecinRole)
                           || "secretaire".equals(medecinRole);

        if (!peutAjouter || patientId == null || ajout == null || ajout.isBlank()) {
            resp.sendRedirect("dossier-detail?id=" + patientId); return;
        }

        try (Connection conn = getConnection()) {
            String actuel = "";
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT antecedents FROM dossiers_medicaux WHERE patient_id=?")) {
                ps.setString(1, patientId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) actuel = nvl(rs.getString("antecedents"), "");
                }
            }

            String nouveau = actuel.isBlank() ? ajout.trim() : actuel.trim() + "\n— " + ajout.trim();

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE dossiers_medicaux SET antecedents=? WHERE patient_id=?")) {
                ps.setString(1, nouveau);
                ps.setString(2, patientId);
                int rows = ps.executeUpdate();
                if (rows == 0) {
                    try (PreparedStatement ps2 = conn.prepareStatement(
                            "INSERT INTO dossiers_medicaux (patient_id, antecedents) VALUES (?, ?)")) {
                        ps2.setString(1, patientId);
                        ps2.setString(2, nouveau);
                        ps2.executeUpdate();
                    }
                }
            }
            req.getSession().setAttribute("flashOk", "Antécédent ajouté.");

        } catch (Exception e) {
            req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
        }

        resp.sendRedirect("dossier-detail?id=" + patientId + "#antecedents");
    }

    // ── Helpers ──────────────────────────────────────────────────────────────
    private String initiales(String nomComplet) {
        if (nomComplet == null || nomComplet.isBlank()) return "?";
        String[] parts = nomComplet.trim().split(" ");
        StringBuilder ini = new StringBuilder();
        for (String p : parts) if (!p.isEmpty()) ini.append(p.charAt(0));
        String s = ini.toString().toUpperCase();
        return s.length() > 2 ? s.substring(0, 2) : s;
    }

    private String ini2(String prenom, String nom) {
        String a = (prenom != null && !prenom.isEmpty()) ? String.valueOf(prenom.charAt(0)).toUpperCase() : "";
        String b = (nom != null && !nom.isEmpty()) ? String.valueOf(nom.charAt(0)).toUpperCase() : "";
        return a + b;
    }

    private String dashLink(String role) {
        switch (role != null ? role : "") {
            case "gastrologue": return "dashboard-medecin";
            case "dentiste":    return "dashboard-dentiste";
            case "infirmier":   return "dashboard-infirmier";
            case "secretaire":  return "dashboard-secretaire";
            case "admin":       return "admin";
            default:            return "login";
        }
    }

    private String nvl(String val, String defaut) {
        return (val != null && !val.isEmpty()) ? val : defaut;
    }
}

