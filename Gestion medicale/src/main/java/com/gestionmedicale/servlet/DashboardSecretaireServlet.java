package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;

public class DashboardSecretaireServlet extends HttpServlet {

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

        if (medecinNom == null || !"secretaire".equals(medecinRole)) {
            resp.sendRedirect("login"); return;
        }

        // Initiales
        req.setAttribute("initiales", initiales(medecinNom));

        // Flash messages
        String flashOk  = (String) req.getSession().getAttribute("flashOk");
        String flashErr = (String) req.getSession().getAttribute("flashErr");
        req.getSession().removeAttribute("flashOk");
        req.getSession().removeAttribute("flashErr");
        req.setAttribute("flashOk",  flashOk);
        req.setAttribute("flashErr", flashErr);

        // ── KPIs ─────────────────────────────────────────────────────────────
        int totalAujourdhui = 0, enAttenteGastro = 0,
            enAttenteDentiste = 0, enAttenteInfirmier = 0, terminesJour = 0;

        try (Connection conn = getConnection()) {

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente WHERE DATE(created_at)=CURDATE()");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalAujourdhui = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE DATE(created_at)=CURDATE() AND destination='medecin' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteGastro = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE DATE(created_at)=CURDATE() AND destination='dentiste' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteDentiste = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE DATE(created_at)=CURDATE() AND destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteInfirmier = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE DATE(created_at)=CURDATE() AND statut='termine'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) terminesJour = rs.getInt(1);
            }

        } catch (Exception e) { /* log */ }

        req.setAttribute("totalAujourdhui",   totalAujourdhui);
        req.setAttribute("enAttenteGastro",   enAttenteGastro);
        req.setAttribute("enAttenteDentiste", enAttenteDentiste);
        req.setAttribute("enAttenteInfirmier",enAttenteInfirmier);
        req.setAttribute("terminesJour",      terminesJour);

        // ── Salle d'attente du jour ───────────────────────────────────────────
        List<Map<String,String>> salleAttente = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT sa.id AS sa_id, sa.motif, sa.destination, sa.statut, sa.created_at, " +
                 "       p.id AS patient_id, p.nom, p.prenom, p.telephone " +
                 "FROM salle_attente sa " +
                 "JOIN patients p ON sa.patient_id = p.id " +
                 "WHERE DATE(sa.created_at) = CURDATE() AND sa.statut='en_attente' " +
                 "ORDER BY sa.created_at ASC");
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                String prenom = rs.getString("prenom");
                String nom    = rs.getString("nom");
                row.put("saId",      String.valueOf(rs.getInt("sa_id")));
                row.put("patientId", String.valueOf(rs.getInt("patient_id")));
                row.put("nom",       prenom + " " + nom);
                row.put("ini",       ini2(prenom, nom));
                row.put("tel",       rs.getString("telephone") != null ? rs.getString("telephone") : "—");
                row.put("motif",     rs.getString("motif")     != null ? rs.getString("motif")     : "—");
                row.put("dest",      rs.getString("destination"));
                row.put("destFr",    destFr(rs.getString("destination")));
                row.put("heure",     rs.getString("created_at").substring(11, 16));
                salleAttente.add(row);
            }
        } catch (Exception e) { /* log */ }
        req.setAttribute("salleAttente", salleAttente);

        // ── Recherche patient ─────────────────────────────────────────────────
        String searchQ = req.getParameter("search");
        List<Map<String,String>> searchResults = new ArrayList<>();

        if (searchQ != null && !searchQ.isBlank()) {
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "SELECT p.id, p.nom, p.prenom, p.telephone, " +
                     "       dm.groupe_sanguin, dm.allergies " +
                     "FROM patients p " +
                     "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                     "WHERE p.nom LIKE ? OR p.prenom LIKE ? OR p.telephone LIKE ? " +
                     "LIMIT 10")) {
                String like = "%" + searchQ + "%";
                ps.setString(1, like); ps.setString(2, like); ps.setString(3, like);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String,String> row = new LinkedHashMap<>();
                        String prenom = rs.getString("prenom");
                        String nom    = rs.getString("nom");
                        row.put("id",       String.valueOf(rs.getInt("id")));
                        row.put("nom",      prenom + " " + nom);
                        row.put("ini",      ini2(prenom, nom));
                        row.put("tel",      rs.getString("telephone")    != null ? rs.getString("telephone")    : "—");
                        row.put("groupe",   rs.getString("groupe_sanguin")!= null ? rs.getString("groupe_sanguin"): "—");
                        row.put("allergie", rs.getString("allergies")    != null ? rs.getString("allergies")    : "Aucune");
                        searchResults.add(row);
                    }
                }
            } catch (Exception e) { /* log */ }
        }

        req.setAttribute("searchQ",       searchQ);
        req.setAttribute("searchResults", searchResults);

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-secretaire.jsp")
           .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"secretaire".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        String action    = req.getParameter("action");
        String patientId = req.getParameter("patient_id");
        String motif     = req.getParameter("motif");

        if (patientId == null || patientId.isBlank()) {
            resp.sendRedirect("dashboard-secretaire"); return;
        }

        try (Connection conn = getConnection()) {

            switch (action != null ? action : "") {

                // ── Envoyer chez le gastrologue (consultation) ────────────────
                case "envoyer_gastrologue":
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO salle_attente " +
                            "(patient_id, motif, destination, statut) " +
                            "VALUES (?, ?, 'medecin', 'en_attente')")) {
                        ps.setInt(1, Integer.parseInt(patientId));
                        ps.setString(2, motif != null ? motif : "Consultation gastro");
                        ps.executeUpdate();
                    }
                    req.getSession().setAttribute("flashOk",
                        "Patient envoyé chez le gastroentérologue.");
                    break;

                // ── Envoyer chez le dentiste ──────────────────────────────────
                case "envoyer_dentiste":
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO salle_attente " +
                            "(patient_id, motif, destination, statut) " +
                            "VALUES (?, ?, 'dentiste', 'en_attente')")) {
                        ps.setInt(1, Integer.parseInt(patientId));
                        ps.setString(2, motif != null ? motif : "Consultation dentaire");
                        ps.executeUpdate();
                    }
                    req.getSession().setAttribute("flashOk",
                        "Patient envoyé chez le dentiste.");
                    break;

                // ── Envoyer chez l'infirmier (examen gastro) ──────────────────
                case "envoyer_infirmier":
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO salle_attente " +
                            "(patient_id, motif, destination, statut) " +
                            "VALUES (?, ?, 'infirmier', 'en_attente')")) {
                        ps.setInt(1, Integer.parseInt(patientId));
                        ps.setString(2, motif != null ? motif : "Examen gastro");
                        ps.executeUpdate();
                    }
                    req.getSession().setAttribute("flashOk",
                        "Patient envoyé chez l'Assistant.");
                    break;

                // ── Annuler un passage en salle d'attente ─────────────────────
                case "annuler":
                    String saId = req.getParameter("sa_id");
                    if (saId != null && !saId.isBlank()) {
                        try (PreparedStatement ps = conn.prepareStatement(
                                "UPDATE salle_attente SET statut='annule' WHERE id=?")) {
                            ps.setInt(1, Integer.parseInt(saId));
                            ps.executeUpdate();
                        }
                        req.getSession().setAttribute("flashOk", "Entrée annulée.");
                    }
                    break;

                default:
                    req.getSession().setAttribute("flashErr", "Action inconnue.");
            }

        } catch (Exception e) {
            req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
        }

        resp.sendRedirect("dashboard-secretaire");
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
        String b = (nom    != null && !nom.isEmpty())
                   ? String.valueOf(nom.charAt(0)).toUpperCase()    : "";
        return a + b;
    }

    private String destFr(String dest) {
        if (dest == null) return "—";
        switch (dest) {
            case "medecin":   return "Gastroentérologue";
            case "dentiste":  return "Dentiste";
            case "infirmier": return "Assistant";
            default:          return dest;
        }
    }
}