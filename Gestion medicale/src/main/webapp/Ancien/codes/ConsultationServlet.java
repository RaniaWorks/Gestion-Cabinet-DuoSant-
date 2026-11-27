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

        String medecinNom = (String) req.getSession().getAttribute("medecinNom");
        if (medecinNom == null) { resp.sendRedirect("login"); return; }

        String userId  = (String) req.getSession().getAttribute("userId");
        String patId   = req.getParameter("patientId");
        String saId    = req.getParameter("saId");
        String referer = req.getParameter("referer");

        String motif        = req.getParameter("motif");
        String observations = req.getParameter("observations");
        String diagnostic   = req.getParameter("diagnostic");
        String decision     = req.getParameter("decision");
        String acte         = req.getParameter("acte");

        String[] medNoms    = req.getParameterValues("med_nom");
        String[] medDosages = req.getParameterValues("med_dosage");
        String[] medDurees  = req.getParameterValues("med_duree");

        if (patId == null || patId.isBlank()) {
            resp.sendRedirect("dossiers"); return;
        }

        try (Connection conn = getConnection()) {

            // ── 1. Insérer dans la table "consultation" ──────────────────
            int consultId = 0;
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO consultation " +
                    "(id_patient, id_m, date_de_consultation, motif_consultation, " +
                    " observations, diagnostic, decisions_medicales, actes_techniques_realises) " +
                    "VALUES (?, ?, NOW(), ?, ?, ?, ?, ?)",
                    PreparedStatement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, Integer.parseInt(patId));
                ps.setString(2, userId);
                ps.setString(3, motif);
                ps.setString(4, observations);
                ps.setString(5, diagnostic);
                ps.setString(6, decision);
                ps.setString(7, acte);
                ps.executeUpdate();

                try (ResultSet gk = ps.getGeneratedKeys()) {
                    if (gk.next()) consultId = gk.getInt(1);  // = id_cons généré
                }
            }

            // ── 2. Insérer les médicaments (ordonnances) ─────────────────
            if (consultId > 0 && medNoms != null) {
                for (int i = 0; i < medNoms.length; i++) {
                    String nom = medNoms[i];
                    if (nom == null || nom.isBlank()) continue;
                    String dosage = (medDosages != null && i < medDosages.length) ? medDosages[i] : "";
                    String duree  = (medDurees  != null && i < medDurees.length)  ? medDurees[i]  : "";
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO ordonnances " +
                            "(consultation_id, medicament, dosage, duree, instructions) " +
                            "VALUES (?, ?, ?, ?, '')")) {
                        ps.setInt(1, consultId);
                        ps.setString(2, nom);
                        ps.setString(3, dosage);
                        ps.setString(4, duree);
                        ps.executeUpdate();
                    }
                }
            }

            // ── 3. Marquer comme terminé dans salle_attente ──────────────
            if (saId != null && !saId.isBlank()) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE salle_attente SET statut='termine' WHERE id=?")) {
                    ps.setInt(1, Integer.parseInt(saId));
                    ps.executeUpdate();
                }
            }

            req.getSession().setAttribute("flashOk", "Consultation enregistrée avec succès.");

        } catch (Exception e) {
            req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
        }

        if ("dashboard".equals(referer)) {
            resp.sendRedirect("dashboard-medecin");
        } else {
            resp.sendRedirect("dossier-detail?id=" + patId);
        }
    }
}