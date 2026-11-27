package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class ExamenServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String medecinNom  = (String) req.getSession().getAttribute("medecinNom");
        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        String userId      = (String) req.getSession().getAttribute("userId");

        if (medecinNom == null) { resp.sendRedirect("login"); return; }

        // Seul le gastrologue peut enregistrer un examen
        if (!"gastrologue".equals(medecinRole)) {
            resp.sendRedirect("login"); return;
        }

        String patId   = req.getParameter("patientId");
        String saId    = req.getParameter("saId");
        String referer = req.getParameter("referer");

        // Champs examen
        String typeExamen    = req.getParameter("type_examen");
        String observations  = req.getParameter("observations");
        String resultats     = req.getParameter("resultats");

        // Examens demandés (à faire par l'infirmier ou labo)
        String[] examensDemandesNoms = req.getParameterValues("examen_demande");

        // Médicaments du traitement
        String[] medNoms    = req.getParameterValues("med_nom");
        String[] medDosages = req.getParameterValues("med_dosage");
        String[] medDateFin = req.getParameterValues("med_date_fin");

        if (patId == null || patId.isBlank()) {
            resp.sendRedirect("dashboard-medecin"); return;
        }

        // Données pour ordonnances imprimables
        List<Map<String,String>> medicamentsPourOrdonnance = new ArrayList<>();
        List<String> examensPourOrdonnance                 = new ArrayList<>();
        String nomPatient                                  = "";
        int examenId                                       = 0;

        try (Connection conn = getConnection()) {

            // ── Récupérer le nom du patient ───────────────────────────────────
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT CONCAT(prenom, ' ', nom) AS nom_complet FROM patients WHERE id = ?")) {
                ps.setInt(1, Integer.parseInt(patId));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) nomPatient = rs.getString("nom_complet");
                }
            }

            // ── 1. Insérer l'examen ───────────────────────────────────────────
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO examen " +
                    "(patient_id, gastrologue_id, date_examen, type_examen, observations, resultats) " +
                    "VALUES (?, ?, NOW(), ?, ?, ?)",
                    PreparedStatement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, Integer.parseInt(patId));
                ps.setInt(2, Integer.parseInt(userId));
                ps.setString(3, typeExamen   != null ? typeExamen   : "");
                ps.setString(4, observations != null ? observations : "");
                ps.setString(5, resultats    != null ? resultats    : "");
                ps.executeUpdate();

                try (ResultSet gk = ps.getGeneratedKeys()) {
                    if (gk.next()) examenId = gk.getInt(1);
                }
            }

            // ── 2. Insérer traitement + médicaments si présents ───────────────
            if (examenId > 0 && medNoms != null && medNoms.length > 0) {

                boolean auMoinsUnMed = false;
                for (String n : medNoms) {
                    if (n != null && !n.isBlank()) { auMoinsUnMed = true; break; }
                }

                if (auMoinsUnMed) {
                    // Créer le traitement lié à cet examen
                    int traitementId = 0;
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO traitement (examen_id, date_debut) VALUES (?, CURDATE())",
                            PreparedStatement.RETURN_GENERATED_KEYS)) {
                        ps.setInt(1, examenId);
                        ps.executeUpdate();
                        try (ResultSet gk = ps.getGeneratedKeys()) {
                            if (gk.next()) traitementId = gk.getInt(1);
                        }
                    }

                    // Insérer chaque médicament
                    if (traitementId > 0) {
                        for (int i = 0; i < medNoms.length; i++) {
                            String nom = medNoms[i];
                            if (nom == null || nom.isBlank()) continue;

                            String dosage  = (medDosages != null && i < medDosages.length) ? medDosages[i] : "";
                            String dateFin = (medDateFin != null && i < medDateFin.length) ? medDateFin[i] : null;

                            try (PreparedStatement ps = conn.prepareStatement(
                                    "INSERT INTO medicament (traitement_id, nom, dosage, date_fin) VALUES (?, ?, ?, ?)")) {
                                ps.setInt(1, traitementId);
                                ps.setString(2, nom);
                                ps.setString(3, dosage);
                                if (dateFin != null && !dateFin.isBlank()) {
                                    ps.setString(4, dateFin);
                                } else {
                                    ps.setNull(4, Types.DATE);
                                }
                                ps.executeUpdate();
                            }

                            // Pour ordonnance
                            Map<String,String> m = new LinkedHashMap<>();
                            m.put("nom",    nom);
                            m.put("dosage", dosage);
                            m.put("dateFin", dateFin != null ? dateFin : "");
                            medicamentsPourOrdonnance.add(m);
                        }
                    }
                }
            }

            // ── 3. Insérer les examens demandés ───────────────────────────────
            if (examenId > 0 && examensDemandesNoms != null) {
                for (String intitule : examensDemandesNoms) {
                    if (intitule == null || intitule.isBlank()) continue;
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO examen_prescrit (patient_id, medecin_id, intitule, statut, date_prescription) " +
                            "VALUES (?, ?, ?, 'demande', NOW())")) {
                        ps.setInt(1, Integer.parseInt(patId));
                        ps.setInt(2, Integer.parseInt(userId));
                        ps.setString(3, intitule);
                        ps.executeUpdate();
                    }
                    examensPourOrdonnance.add(intitule);
                }
            }

            // ── 4. Retirer de la salle d'attente ─────────────────────────────
            if (saId != null && !saId.isBlank()) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE salle_attente SET statut='termine' WHERE id=?")) {
                    ps.setInt(1, Integer.parseInt(saId));
                    ps.executeUpdate();
                }
            }

            req.getSession().setAttribute("flashOk", "Examen enregistré avec succès.");

        } catch (Exception e) {
            req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
            String dest = "dossier".equals(referer) ? "dossier-detail?id=" + patId : "dashboard-medecin";
            resp.sendRedirect(dest);
            return;
        }

        // ── 5. Stocker données ordonnance en session ──────────────────────────
        req.getSession().setAttribute("ordonnanceMeds",       medicamentsPourOrdonnance);
        req.getSession().setAttribute("ordonnanceExamens",    examensPourOrdonnance);
        req.getSession().setAttribute("ordonnancePatient",    nomPatient);
        req.getSession().setAttribute("ordonnanceMedecin",    medecinNom);
        req.getSession().setAttribute("ordonnanceService",    "gastro");
        req.getSession().setAttribute("ordonnanceType",       "examen");
        req.getSession().setAttribute("showOrdonnance",       true);
        req.getSession().setAttribute("ordonnancePatId",      patId);
        req.getSession().setAttribute("ordonnanceTypeExamen", typeExamen);

        // Redirection finale harmonisée
        if ("dossier".equals(referer)) {
            resp.sendRedirect("dossier-detail?id=" + patId + "&ordonnance=1");
        } else {
            resp.sendRedirect("dashboard-medecin?ordonnance=1");
        }
    }
}

