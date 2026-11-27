package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;

public class DashboardMedecinServlet extends HttpServlet {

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
        if (medecinNom == null || !"gastrologue".equals(medecinRole)) {
            resp.sendRedirect("login"); return;
        }

        // Initiales
        String[] parts = medecinNom.trim().split(" ");
        String initiales = "";
        for (String p : parts) if (!p.isEmpty()) initiales += p.charAt(0);
        if (initiales.length() > 2) initiales = initiales.substring(0, 2);
        req.setAttribute("initiales", initiales.toUpperCase());

        // KPIs
        int totalPatients = 0, totalConsultations = 0, totalExamens = 0,
            totalOrdonnances = 0, examensEnAttente = 0;
        try (Connection conn = getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM patients");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalPatients = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE DATE(created_at)=CURDATE() AND destination='medecin' AND statut='termine'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalConsultations = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente " +
                "WHERE DATE(created_at)=CURDATE() AND destination='infirmier' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalExamens = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM ordonnances");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalOrdonnances = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM salle_attente WHERE statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) examensEnAttente = rs.getInt(1);
            }
        } catch (Exception e) { }

        req.setAttribute("totalPatients", totalPatients);
        req.setAttribute("totalConsultations", totalConsultations);
        req.setAttribute("totalExamens", totalExamens);
        req.setAttribute("totalOrdonnances", totalOrdonnances);
        req.setAttribute("examensEnAttente", examensEnAttente);

        // Dossiers du jour
        List<Map<String,String>> dossiersEnvoyes = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT sa.id AS sa_id, sa.motif, sa.created_at, " +
                 "       p.id AS patient_id, p.nom, p.prenom " +
                 "FROM salle_attente sa " +
                 "JOIN patients p ON sa.patient_id = p.id " +
                 "WHERE sa.destination='medecin' AND sa.statut='en_attente' " +
                 "AND DATE(sa.created_at)=CURDATE() " +
                 "ORDER BY sa.created_at ASC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                row.put("saId",  String.valueOf(rs.getInt("sa_id")));
                row.put("id",    String.valueOf(rs.getInt("patient_id")));
                row.put("nom",   rs.getString("prenom") + " " + rs.getString("nom"));
                row.put("ini",   rs.getString("prenom").substring(0,1).toUpperCase() +
                                 rs.getString("nom").substring(0,1).toUpperCase());
                row.put("motif", rs.getString("motif") != null ? rs.getString("motif") : "Consultation");
                row.put("heure", rs.getString("created_at").substring(11,16));
                dossiersEnvoyes.add(row);
            }
        } catch (Exception e) { }
        req.setAttribute("dossiersEnvoyes", dossiersEnvoyes);

        // Terminés aujourd'hui
        int terminesJour2 = 0;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT COUNT(*) FROM salle_attente " +
                 "WHERE DATE(created_at)=CURDATE() AND destination='medecin' AND statut='termine'");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) terminesJour2 = rs.getInt(1);
        } catch (Exception e) { }
        int totalJour = dossiersEnvoyes.size();
        int pourcentage = (totalJour + terminesJour2) > 0
            ? (terminesJour2 * 100 / (totalJour + terminesJour2)) : 0;
        req.setAttribute("terminesJour2", terminesJour2);
        req.setAttribute("pourcentage", pourcentage);

        // Patients récents
        List<Map<String,String>> patientsRecents = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, p.nom, p.prenom, c.diagnostic, c.date_consultation " +
                 "FROM patients p " +
                 "LEFT JOIN consultations c ON c.patient_id = p.id " +
                 "ORDER BY c.date_consultation DESC LIMIT 6");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                row.put("id",   String.valueOf(rs.getInt("id")));
                row.put("nom",  rs.getString("prenom") + " " + rs.getString("nom"));
                row.put("ini",  rs.getString("prenom").substring(0,1).toUpperCase() +
                                rs.getString("nom").substring(0,1).toUpperCase());
                row.put("diag", rs.getString("diagnostic") != null ? rs.getString("diagnostic") : "—");
                row.put("date", rs.getString("date_consultation") != null ?
                                rs.getString("date_consultation").substring(0,10) : "—");
                patientsRecents.add(row);
            }
        } catch (Exception e) { }
        req.setAttribute("patientsRecents", patientsRecents);

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-medecin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"gastrologue".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        String saId = req.getParameter("sa_id");
        if (saId != null) {
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "UPDATE salle_attente SET statut='termine' WHERE id=?")) {
                ps.setInt(1, Integer.parseInt(saId));
                ps.executeUpdate();
            } catch (Exception e) { }
        }
        resp.sendRedirect("dashboard-medecin");
    }
}