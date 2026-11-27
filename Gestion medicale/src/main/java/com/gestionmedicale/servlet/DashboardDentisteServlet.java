package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;

public class DashboardDentisteServlet extends HttpServlet {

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

        if (medecinNom == null || !"dentiste".equals(medecinRole)) {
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

        // Ordonnance après consultation
        Boolean showOrd = (Boolean) req.getSession().getAttribute("showOrdonnance");
        if (Boolean.TRUE.equals(showOrd) && req.getParameter("ordonnance") != null) {
            req.setAttribute("showOrdonnance",    true);
            req.setAttribute("ordonnanceMeds",    req.getSession().getAttribute("ordonnanceMeds"));
            req.setAttribute("ordonnancePatient", req.getSession().getAttribute("ordonnancePatient"));
            req.setAttribute("ordonnanceMedecin", req.getSession().getAttribute("ordonnanceMedecin"));
            req.getSession().removeAttribute("showOrdonnance");
            req.getSession().removeAttribute("ordonnanceMeds");
            req.getSession().removeAttribute("ordonnancePatient");
            req.getSession().removeAttribute("ordonnanceMedecin");
        }

        // ── KPIs ─────────────────────────────────────────────────────────────
        int totalPatients = 0, consultationsJour = 0,
            enAttenteJour = 0, consultationsMois = 0;

        try (Connection conn = getConnection()) {

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM patients");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalPatients = rs.getInt(1);
            }

            // Consultations dentaires terminées aujourd'hui
            // Table : consultations | colonnes : date_consultation, service
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM consultations " +
                    "WHERE DATE(date_consultation)=CURDATE() AND service='dentaire'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) consultationsJour = rs.getInt(1);
            }

            // En attente pour le dentiste
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE destination='dentiste' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteJour = rs.getInt(1);
            }

            // Consultations dentaires ce mois
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM consultations " +
                    "WHERE service='dentaire' " +
                    "AND MONTH(date_consultation)=MONTH(CURDATE()) " +
                    "AND YEAR(date_consultation)=YEAR(CURDATE())");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) consultationsMois = rs.getInt(1);
            }

        } catch (Exception e) { /* log */ }

        req.setAttribute("totalPatients",     totalPatients);
        req.setAttribute("consultationsJour", consultationsJour);
        req.setAttribute("enAttenteJour",     enAttenteJour);
        req.setAttribute("consultationsMois", consultationsMois);

        // Progression du jour
        int totalJour   = consultationsJour + enAttenteJour;
        int pourcentage = totalJour > 0 ? (consultationsJour * 100 / totalJour) : 0;
        req.setAttribute("totalJour",   totalJour);
        req.setAttribute("pourcentage", pourcentage);

        // ── Liste d'attente ───────────────────────────────────────────────────
        List<Map<String,String>> listeAttente = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT sa.id AS sa_id, sa.motif, sa.created_at, " +
                 "       p.id AS patient_id, p.nom, p.prenom " +
                 "FROM salle_attente sa " +
                 "JOIN patients p ON sa.patient_id = p.id " +
                 "WHERE sa.destination='dentiste' AND sa.statut='en_attente' " +
                 "ORDER BY sa.created_at ASC");
             ResultSet rs = ps.executeQuery()) {

            int ordre = 1;
            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                String prenom = rs.getString("prenom");
                String nom    = rs.getString("nom");
                row.put("saId",  String.valueOf(rs.getInt("sa_id")));
                row.put("id",    String.valueOf(rs.getInt("patient_id")));
                row.put("nom",   prenom + " " + nom);
                row.put("ini",   ini2(prenom, nom));
                row.put("motif", nvl(rs.getString("motif"), "Consultation dentaire"));
                row.put("heure", rs.getString("created_at").substring(11, 16));
                row.put("ordre", String.valueOf(ordre++));
                listeAttente.add(row);
            }
        } catch (Exception e) { /* log */ }

        req.setAttribute("listeAttente", listeAttente);

        // ── Dernières consultations dentaires (5 récentes) ────────────────────
        List<Map<String,String>> dernieresConsultations = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, p.nom, p.prenom, " +
                 "       c.diagnostic, c.date_consultation " +
                 "FROM consultations c " +
                 "JOIN patients p ON p.id = c.patient_id " +
                 "WHERE c.service='dentaire' " +
                 "ORDER BY c.date_consultation DESC LIMIT 5");
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                String prenom = rs.getString("prenom");
                String nom    = rs.getString("nom");
                row.put("id",   String.valueOf(rs.getInt("id")));
                row.put("nom",  prenom + " " + nom);
                row.put("ini",  ini2(prenom, nom));
                row.put("diag", nvl(rs.getString("diagnostic"), "—"));
                String d = rs.getString("date_consultation");
                row.put("date", d != null ? d.substring(0, 10) : "—");
                dernieresConsultations.add(row);
            }
        } catch (Exception e) { /* log */ }

        req.setAttribute("dernieresConsultations", dernieresConsultations);

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-dentiste.jsp")
           .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("dashboard-dentiste");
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
                   ? String.valueOf(nom.charAt(0)).toUpperCase() : "";
        return a + b;
    }

    private String nvl(String val, String defaut) {
        return (val != null && !val.isEmpty()) ? val : defaut;
    }
}