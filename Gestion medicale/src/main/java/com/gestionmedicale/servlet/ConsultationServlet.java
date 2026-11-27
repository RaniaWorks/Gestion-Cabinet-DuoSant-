package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class ConsultationServlet extends HttpServlet {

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

        if (medecinNom == null) { resp.sendRedirect("login"); return; }

        // Seul gastrologue et dentiste peuvent enregistrer une consultation
        if (!"gastrologue".equals(medecinRole) && !"dentiste".equals(medecinRole)) {
            resp.sendRedirect("login"); return;
        }

       // String userId  = (String) req.getSession().getAttribute("userId");
        
     // Déterminer l'ID fixe du médecin selon son rôle
        int idMedecinFixe = "dentiste".equals(medecinRole) ? 2 : 1;
        String patId   = req.getParameter("patientId");
        String saId    = req.getParameter("saId");
        String referer = req.getParameter("referer");

        // Champs consultation
        String motif        = req.getParameter("motif");
        String observations = req.getParameter("observations");
        String diagnostic   = req.getParameter("diagnostic");
        String decision     = req.getParameter("decision");
        String acte         = req.getParameter("acte");

        // Service selon le rôle
        String service = "dentiste".equals(medecinRole) ? "dentaire" : "gastro";

        // Examens prescrits (liste séparée par virgule ou tableau)
        String[] examensPrescris = req.getParameterValues("examen_prescrit");

        // Médicaments du traitement
        String[] medNoms    = req.getParameterValues("med_nom");
        String[] medDosages = req.getParameterValues("med_dosage");
        String[] medDateFin = req.getParameterValues("med_date_fin");

        if (patId == null || patId.isBlank()) {
            resp.sendRedirect("dossiers"); return;
        }

        // Données à passer pour l'ordonnance imprimable
        List<Map<String,String>> medicamentsPourOrdonnance   = new ArrayList<>();
        List<String>             examensPourOrdonnance       = new ArrayList<>();
        String                   nomPatientPourOrdonnance    = "";
        int                      consultId                   = 0;

        try (Connection conn = getConnection()) {

            // ── Récupérer le nom du patient ───────────────────────────────────
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT CONCAT(prenom,' ',nom) AS nom_complet FROM patients WHERE id=?")) {
                ps.setInt(1, Integer.parseInt(patId));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) nomPatientPourOrdonnance = rs.getString("nom_complet");
                }
            }

            // ── 1. Insérer la consultation ────────────────────────────────────
         // ── 1. Insérer la consultation dynamiquement grâce au rôle ────────────────────────────────────
            String sqlConsultation =
            	    "INSERT INTO consultations " +
            	    "(patient_id, medecin_id, service, date_consultation, motif, observations, diagnostic, " +
            	    " decisions_medicales, actes_techniques_realises) " +
            	    "VALUES (?, (SELECT id FROM utilisateurs WHERE role = ? LIMIT 1), ?, NOW(), ?, ?, ?, ?, ?)";

            try (PreparedStatement ps = conn.prepareStatement(sqlConsultation, PreparedStatement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, Integer.parseInt(patId));
                ps.setString(2, medecinRole); // <-- ICI : MySQL va chercher l'ID correspondant au rôle ("dentiste" ou "gastrologue")
                ps.setString(3, service);
                ps.setString(4, motif);
                ps.setString(5, observations);
                ps.setString(6, diagnostic);
                ps.setString(7, decision != null ? decision : "");
                ps.setString(8, acte     != null ? acte     : "");
              
                ps.executeUpdate();

                try (ResultSet gk = ps.getGeneratedKeys()) {
                    if (gk.next()) consultId = gk.getInt(1);
                }
            }

            // ── 2. Insérer traitement + médicaments si présents ───────────────
            if (consultId > 0 && medNoms != null && medNoms.length > 0) {

                // Vérifier qu'il y a au moins un médicament non vide
                boolean auMoinsUnMed = false;
                for (String n : medNoms) {
                    if (n != null && !n.isBlank()) { auMoinsUnMed = true; break; }
                }

                if (auMoinsUnMed) {
                    // Créer le traitement lié à cette consultation
                    int traitementId = 0;
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO traitement (consultation_id, date_debut) " +
                            "VALUES (?, CURDATE())",
                            PreparedStatement.RETURN_GENERATED_KEYS)) {
                        ps.setInt(1, consultId);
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

                            String dosage  = (medDosages != null && i < medDosages.length)
                                             ? medDosages[i] : "";
                            String dateFin = (medDateFin != null && i < medDateFin.length)
                                             ? medDateFin[i] : null;

                            try (PreparedStatement ps = conn.prepareStatement(
                                    "INSERT INTO medicament " +
                                    "(traitement_id, nom, dosage, date_fin) " +
                                    "VALUES (?, ?, ?, ?)")) {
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

                            // Pour l'ordonnance
                            Map<String,String> m = new LinkedHashMap<>();
                            m.put("nom",     nom);
                            m.put("dosage",  dosage);
                            m.put("dateFin", dateFin != null ? dateFin : "");
                            medicamentsPourOrdonnance.add(m);
                        }
                    }
                }
            }

            // ── 3. Insérer examens prescrits si présents ──────────────────────
         // ── 3. Insérer examens prescrits dynamiquement grâce au rôle ──────────────────────
            if (consultId > 0 && examensPrescris != null) {
                String sqlExamen = "INSERT INTO examen_prescrit (patient_id, medecin_id, consultation_id, intitule, statut) " +
                                   "VALUES (?, (SELECT id FROM utilisateurs WHERE role = ? LIMIT 1), ?, ?, 'demande')";
                                   
                for (String intitule : examensPrescris) {
                    if (intitule == null || intitule.isBlank()) continue;
                    try (PreparedStatement ps = conn.prepareStatement(sqlExamen)) {
                        ps.setInt(1, Integer.parseInt(patId));
                        ps.setString(2, medecinRole); // <-- ICI AUSSI : On utilise le rôle
                        ps.setInt(3, consultId);
                        ps.setString(4, intitule);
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

            req.getSession().setAttribute("flashOk",
                "Consultation enregistrée avec succès.");

        } catch (Exception e) {
        	e.printStackTrace();////
            req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
            // Rediriger sans ordonnance en cas d'erreur
            String dest = "gastrologue".equals(medecinRole)
                ? "dashboard-medecin" : "dashboard-dentiste";
            if ("dossier".equals(referer)) dest = "dossier-detail?id=" + patId;
            resp.sendRedirect(dest);
            return;
        }

        // ── 5. Stocker les données d'ordonnance en session pour affichage ─────
        // La JSP dashboard les lira et affichera la modale d'impression
        req.getSession().setAttribute("ordonnanceMeds",    medicamentsPourOrdonnance);
        req.getSession().setAttribute("ordonnanceExamens", examensPourOrdonnance);
        req.getSession().setAttribute("ordonnancePatient", nomPatientPourOrdonnance);
        req.getSession().setAttribute("ordonnanceMedecin", medecinNom);
        
        req.getSession().setAttribute("ordonnanceType", "consultation");
        req.getSession().setAttribute("showOrdonnance",    true);
        req.getSession().setAttribute("ordonnancePatId",   patId);

        // Redirection
        String dashDest = "gastrologue".equals(medecinRole)
            ? "dashboard-medecin" : "dashboard-dentiste";

        if ("dossier".equals(referer)) {
            resp.sendRedirect("dossier-detail?id=" + patId + "&ordonnance=1");
        } else {
            resp.sendRedirect(dashDest + "?ordonnance=1");
        }
    }
}