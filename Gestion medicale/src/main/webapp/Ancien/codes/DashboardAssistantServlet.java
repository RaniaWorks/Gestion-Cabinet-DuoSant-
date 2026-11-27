package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class DashboardAssistantServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Sécurité
        String medecinNom  = (String) req.getSession().getAttribute("medecinNom");
        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (medecinNom == null || !"assistant".equals(medecinRole)) {
            resp.sendRedirect("login");
            return;
        }

        // Initiales
        String[] parts = medecinNom.trim().split(" ");
        String initiales = "";
        for (String p : parts) if (!p.isEmpty()) initiales += p.charAt(0);
        if (initiales.length() > 2) initiales = initiales.substring(0, 2);
        req.setAttribute("initiales", initiales.toUpperCase());

        // KPIs
        int totalAujourdhui = 0, enAttenteM = 0, enAttenteI = 0, terminesJour = 0;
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
                if (rs.next()) enAttenteM = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE DATE(created_at)=CURDATE() AND destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteI = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE DATE(created_at)=CURDATE() AND statut='termine'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) terminesJour = rs.getInt(1);
            }
        } catch (Exception e) { }

        req.setAttribute("totalAujourdhui", totalAujourdhui);
        req.setAttribute("enAttenteM", enAttenteM);
        req.setAttribute("enAttenteI", enAttenteI);
        req.setAttribute("terminesJour", terminesJour);

        // Salle d'attente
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
                row.put("saId",      String.valueOf(rs.getInt("sa_id")));
                row.put("patientId", String.valueOf(rs.getInt("patient_id")));
                row.put("nom",       rs.getString("prenom") + " " + rs.getString("nom"));
                row.put("ini",       rs.getString("prenom").substring(0,1).toUpperCase() +
                                     rs.getString("nom").substring(0,1).toUpperCase());
                row.put("tel",       rs.getString("telephone") != null ? rs.getString("telephone") : "—");
                row.put("motif",     rs.getString("motif") != null ? rs.getString("motif") : "—");
                row.put("dest",      rs.getString("destination"));
                row.put("heure",     rs.getString("created_at").substring(11,16));
                salleAttente.add(row);
            }
        } catch (Exception e) { }
        req.setAttribute("salleAttente", salleAttente);

        // Recherche patient
        String searchQ = req.getParameter("search");
        List<Map<String,String>> searchResults = new ArrayList<>();
        if (searchQ != null && !searchQ.isBlank()) {
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "SELECT p.id, p.nom, p.prenom, p.telephone, " +
                     "       dm.groupe_sanguin, dm.allergies " +
                     "FROM patients p " +
                     "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                     "WHERE p.nom LIKE ? OR p.prenom LIKE ? OR p.telephone LIKE ? LIMIT 10")) {
                String like = "%" + searchQ + "%";
                ps.setString(1, like); ps.setString(2, like); ps.setString(3, like);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String,String> row = new LinkedHashMap<>();
                        row.put("id",       String.valueOf(rs.getInt("id")));
                        row.put("nom",      rs.getString("prenom") + " " + rs.getString("nom"));
                        row.put("ini",      rs.getString("prenom").substring(0,1).toUpperCase() +
                                            rs.getString("nom").substring(0,1).toUpperCase());
                        row.put("tel",      rs.getString("telephone") != null ? rs.getString("telephone") : "—");
                        row.put("groupe",   rs.getString("groupe_sanguin") != null ? rs.getString("groupe_sanguin") : "—");
                        row.put("allergie", rs.getString("allergies") != null ? rs.getString("allergies") : "Aucune");
                        searchResults.add(row);
                    }
                }
            } catch (Exception e) { }
        }
        req.setAttribute("searchQ", searchQ);
        req.setAttribute("searchResults", searchResults);

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-assistant.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Sécurité
        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"assistant".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        String action    = req.getParameter("action");
        String patientId = req.getParameter("patient_id");
        String motif     = req.getParameter("motif");

        if (patientId != null && !patientId.isBlank()) {
            try (Connection conn = getConnection()) {
                if ("envoyer_medecin".equals(action)) {
                    try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO salle_attente (patient_id, motif, destination, statut) " +
                        "VALUES (?, ?, 'medecin', 'en_attente')")) {
                        ps.setInt(1, Integer.parseInt(patientId));
                        ps.setString(2, motif != null ? motif : "Consultation");
                        ps.executeUpdate();
                    }
                } else if ("envoyer_infirmier".equals(action)) {
                    try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO salle_attente (patient_id, motif, destination, statut) " +
                        "VALUES (?, ?, 'infirmier', 'en_attente')")) {
                        ps.setInt(1, Integer.parseInt(patientId));
                        ps.setString(2, motif != null ? motif : "Examen");
                        ps.executeUpdate();
                    }
                } else if ("terminer".equals(action)) {
                    String saId = req.getParameter("sa_id");
                    if (saId != null) {
                        try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE salle_attente SET statut='termine' WHERE id=?")) {
                            ps.setInt(1, Integer.parseInt(saId));
                            ps.executeUpdate();
                        }
                    }
                }
            } catch (Exception e) {
                req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
            }
        }
        resp.sendRedirect("dashboard-assistant");
    }
}