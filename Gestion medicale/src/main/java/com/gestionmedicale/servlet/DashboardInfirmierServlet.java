package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class DashboardInfirmierServlet extends HttpServlet {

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

        if (medecinNom == null || !"infirmier".equals(medecinRole)) {
            resp.sendRedirect("login"); return;
        }

        req.setAttribute("initiales", initiales(medecinNom));

        // Flash messages
        String flashOk  = (String) req.getSession().getAttribute("flashOk");
        String flashErr = (String) req.getSession().getAttribute("flashErr");
        req.getSession().removeAttribute("flashOk");
        req.getSession().removeAttribute("flashErr");
        req.setAttribute("flashOk",  flashOk);
        req.setAttribute("flashErr", flashErr);

        // ── KPIs ─────────────────────────────────────────────────────────────
        int enAttenteAujourdhui = 0, transferesAujourdhui = 0,
            totalMois = 0, enAttenteTotal = 0;

        try (Connection conn = getConnection()) {

            // Patients en attente aujourd'hui (destination infirmier)
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE DATE(created_at)=CURDATE() " +
                    "AND destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteAujourdhui = rs.getInt(1);
            }

            // Transférés au gastrologue aujourd'hui (statut='termine' = clôturé côté infirmier)
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE DATE(created_at)=CURDATE() " +
                    "AND destination='infirmier' AND statut='termine'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) transferesAujourdhui = rs.getInt(1);
            }

            // Total ce mois
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE destination='infirmier' " +
                    "AND MONTH(created_at)=MONTH(CURDATE()) " +
                    "AND YEAR(created_at)=YEAR(CURDATE())");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalMois = rs.getInt(1);
            }

            // Total en attente (tous jours)
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteTotal = rs.getInt(1);
            }

        } catch (Exception e) { /* log */ }

        req.setAttribute("enAttenteAujourdhui", enAttenteAujourdhui);
        req.setAttribute("transferesAujourdhui", transferesAujourdhui);
        req.setAttribute("totalMois",   totalMois);
        req.setAttribute("enAttenteTotal", enAttenteTotal);

        // ── Liste des patients en attente d'examen ────────────────────────────
        List<Map<String,String>> patientsEnAttente = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT sa.id AS sa_id, sa.motif, sa.created_at, " +
                 "       p.id AS patient_id, p.nom, p.prenom, p.telephone, " +
                 "       dm.allergies, dm.antecedents, dm.groupe_sanguin " +
                 "FROM salle_attente sa " +
                 "JOIN patients p ON sa.patient_id = p.id " +
                 "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                 "WHERE sa.destination='infirmier' AND sa.statut='en_attente' " +
                 "ORDER BY sa.created_at ASC " +
                 "LIMIT 30");
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                String prenom = rs.getString("prenom");
                String nom    = rs.getString("nom");

                row.put("saId",        String.valueOf(rs.getInt("sa_id")));
                row.put("patientId",   String.valueOf(rs.getInt("patient_id")));
                row.put("nom",         prenom + " " + nom);
                row.put("ini",         ini2(prenom, nom));
                row.put("tel",         nvl(rs.getString("telephone"),   "—"));
                row.put("allergies",   nvl(rs.getString("allergies"),   "Aucune"));
                row.put("antecedents", nvl(rs.getString("antecedents"), "—"));
                row.put("groupe",      nvl(rs.getString("groupe_sanguin"), "—"));
                row.put("motif",       nvl(rs.getString("motif"),       "Examen"));
                row.put("heure",       rs.getString("created_at").substring(11, 16));
                patientsEnAttente.add(row);
            }
        } catch (Exception e) { /* log */ }

        req.setAttribute("patientsEnAttente", patientsEnAttente);

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-infirmier.jsp")
           .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"infirmier".equals(medecinRole)) {
            resp.sendRedirect("login"); return;
        }

        String action = req.getParameter("action");
        String saId   = req.getParameter("sa_id");

        if (saId == null || saId.isBlank()) {
            resp.sendRedirect("dashboard-infirmier"); return;
        }

        try (Connection conn = getConnection()) {

            // ── Transférer au gastrologue ─────────────────────────────────────
            // 1) Marquer l'entrée infirmier comme "transfere"
            // 2) Créer une nouvelle entrée pour le gastrologue
            if ("transferer_gastrologue".equals(action)) {

                // Récupérer les infos de la ligne salle_attente
                int patientId = 0;
                String motif  = "Examen gastro";

                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT patient_id, motif FROM salle_attente WHERE id=?")) {
                    ps.setInt(1, Integer.parseInt(saId));
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            patientId = rs.getInt("patient_id");
                            motif     = rs.getString("motif") != null
                                        ? rs.getString("motif") : "Examen gastro";
                        }
                    }
                }

                if (patientId > 0) {
                    // Marquer comme terminé côté infirmier
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE salle_attente SET statut='termine' WHERE id=?")) {
                        ps.setInt(1, Integer.parseInt(saId));
                        ps.executeUpdate();
                    }

                    // Préfixer le motif avec "Examen - " pour que le gastrologue
                    // détecte automatiquement le type et affiche le bon bouton
                    String motifGastro = motif.toLowerCase().startsWith("examen")
                                        ? motif
                                        : "Examen - " + motif;

                    // Créer une nouvelle entrée pour le gastrologue
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO salle_attente " +
                            "(patient_id, motif, destination, statut) " +
                            "VALUES (?, ?, 'medecin', 'en_attente')")) {
                        ps.setInt(1, patientId);
                        ps.setString(2, motifGastro);
                        ps.executeUpdate();
                    }

                    req.getSession().setAttribute("flashOk",
                        "Patient transféré au gastroentérologue.");
                } else {
                    req.getSession().setAttribute("flashErr",
                        "Patient introuvable.");
                }
            }

        } catch (Exception e) {
            req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
        }

        resp.sendRedirect("dashboard-infirmier");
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
        String a = (prenom != null && !prenom.isEmpty())
                   ? String.valueOf(prenom.charAt(0)).toUpperCase() : "";
        String b = (nom != null && !nom.isEmpty())
                   ? String.valueOf(nom.charAt(0)).toUpperCase()    : "";
        return a + b;
    }

    private String nvl(String val, String defaut) {
        return (val != null && !val.isEmpty()) ? val : defaut;
    }
}