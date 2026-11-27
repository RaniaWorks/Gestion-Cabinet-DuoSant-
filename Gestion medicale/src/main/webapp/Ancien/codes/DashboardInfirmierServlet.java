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

        // Initiales
        String[] parts = medecinNom.trim().split(" ");
        String initiales = "";
        for (String p : parts) if (!p.isEmpty()) initiales += p.charAt(0);
        if (initiales.length() > 2) initiales = initiales.substring(0, 2);
        req.setAttribute("initiales", initiales.toUpperCase());

        // KPIs
        int examensAujourdhui = 0, examensTermines = 0, resultatsAttente = 0, totalExamensMois = 0;
        try (Connection conn = getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE DATE(created_at)=CURDATE() AND destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) examensAujourdhui = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE DATE(created_at)=CURDATE() AND destination='infirmier' AND statut='termine'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) examensTermines = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) resultatsAttente = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE destination='infirmier' " +
                "AND MONTH(created_at)=MONTH(CURDATE()) AND YEAR(created_at)=YEAR(CURDATE())");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalExamensMois = rs.getInt(1);
            }
        } catch (Exception e) { }

        req.setAttribute("examensAujourdhui", examensAujourdhui);
        req.setAttribute("examensTermines", examensTermines);
        req.setAttribute("resultatsAttente", resultatsAttente);
        req.setAttribute("totalExamensMois", totalExamensMois);

        // Examens du jour
        List<Map<String,String>> examensJour = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT sa.id AS sa_id, sa.motif, sa.created_at, " +
                 "       p.id AS patient_id, p.nom, p.prenom, p.telephone, " +
                 "       dm.allergies, dm.antecedents, dm.groupe_sanguin " +
                 "FROM salle_attente sa " +
                 "JOIN patients p ON sa.patient_id = p.id " +
                 "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                 "WHERE sa.destination='infirmier' AND sa.statut='en_attente' " +
                 "AND DATE(sa.created_at) = CURDATE() " +
                 "ORDER BY sa.created_at ASC LIMIT 20");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                row.put("saId",        String.valueOf(rs.getInt("sa_id")));
                row.put("patientId",   String.valueOf(rs.getInt("patient_id")));
                row.put("nom",         rs.getString("prenom") + " " + rs.getString("nom"));
                row.put("ini",         rs.getString("prenom").substring(0,1).toUpperCase() +
                                       rs.getString("nom").substring(0,1).toUpperCase());
                row.put("tel",         rs.getString("telephone") != null ? rs.getString("telephone") : "—");
                row.put("allergies",   rs.getString("allergies") != null ? rs.getString("allergies") : "Aucune");
                row.put("antecedents", rs.getString("antecedents") != null ? rs.getString("antecedents") : "—");
                row.put("groupe",      rs.getString("groupe_sanguin") != null ? rs.getString("groupe_sanguin") : "—");
                row.put("motif",       rs.getString("motif") != null ? rs.getString("motif") : "Examen");
                row.put("heure",       rs.getString("created_at").substring(11,16));
                examensJour.add(row);
            }
        } catch (Exception e) { }
        req.setAttribute("examensJour", examensJour);

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-infirmier.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"infirmier".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        String saId = req.getParameter("sa_id");
        if (saId != null && !saId.isBlank()) {
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "UPDATE salle_attente SET statut='termine' WHERE id=?")) {
                ps.setInt(1, Integer.parseInt(saId));
                ps.executeUpdate();
            } catch (Exception e) { }
        }
        resp.sendRedirect("dashboard-infirmier");
    }
}