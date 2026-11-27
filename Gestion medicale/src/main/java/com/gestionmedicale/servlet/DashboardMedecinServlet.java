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

        req.setAttribute("initiales", initiales(medecinNom));

        // Flash messages
        String flashOk  = (String) req.getSession().getAttribute("flashOk");
        String flashErr = (String) req.getSession().getAttribute("flashErr");
        req.getSession().removeAttribute("flashOk");
        req.getSession().removeAttribute("flashErr");
        req.setAttribute("flashOk",  flashOk);
        req.setAttribute("flashErr", flashErr);
        
     // ── Ordonnance après consultation ou examen ───────────────────────────
        Boolean showOrd = (Boolean) req.getSession().getAttribute("showOrdonnance");
        if (Boolean.TRUE.equals(showOrd) && req.getParameter("ordonnance") != null) {
            req.setAttribute("showOrdonnance",      true);
            req.setAttribute("ordonnanceMeds",      req.getSession().getAttribute("ordonnanceMeds"));
            req.setAttribute("ordonnanceExamens",   req.getSession().getAttribute("ordonnanceExamens"));
            req.setAttribute("ordonnancePatient",   req.getSession().getAttribute("ordonnancePatient"));
            req.setAttribute("ordonnanceMedecin",   req.getSession().getAttribute("ordonnanceMedecin"));
            req.setAttribute("ordonnanceType",      req.getSession().getAttribute("ordonnanceType"));
            req.setAttribute("ordonnanceTypeExamen",req.getSession().getAttribute("ordonnanceTypeExamen"));
            req.getSession().removeAttribute("showOrdonnance");
            req.getSession().removeAttribute("ordonnanceMeds");
            req.getSession().removeAttribute("ordonnanceExamens");
            req.getSession().removeAttribute("ordonnancePatient");
            req.getSession().removeAttribute("ordonnanceMedecin");
            req.getSession().removeAttribute("ordonnanceType");
            req.getSession().removeAttribute("ordonnanceTypeExamen");
        }
        

        // ── KPIs ─────────────────────────────────────────────────────────────
        int totalPatients = 0, consultationsJour = 0, examensJour = 0,
            enAttenteJour = 0, totalOrdonnances = 0;

        try (Connection conn = getConnection()) {

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM patients");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalPatients = rs.getInt(1);
            }

            // Consultations terminées aujourd'hui
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM consultations " +
                    "WHERE DATE(date_consultation)=CURDATE() AND service='gastro'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) consultationsJour = rs.getInt(1);
            }

            // Examens réalisés aujourd'hui
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM examen " +
                    "WHERE DATE(date_examen)=CURDATE()");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) examensJour = rs.getInt(1);
            }

            // En attente maintenant (consultation + examen)
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM salle_attente " +
                    "WHERE destination='medecin' AND statut='en_attente'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) enAttenteJour = rs.getInt(1);
            }

            // Total traitements prescrits
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM traitement");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalOrdonnances = rs.getInt(1);
            }

        } catch (Exception e) { /* log */ }

        req.setAttribute("totalPatients",    totalPatients);
        req.setAttribute("consultationsJour",consultationsJour);
        req.setAttribute("examensJour",      examensJour);
        req.setAttribute("enAttenteJour",    enAttenteJour);
        req.setAttribute("totalOrdonnances", totalOrdonnances);

        // ── Liste d'attente unique (consultation + examen mélangés) ──────────
        // Le motif contient "Examen" si vient de l'infirmier → on détecte le type
        List<Map<String,String>> listeAttente = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT sa.id AS sa_id, sa.motif, sa.created_at, " +
                 "       p.id AS patient_id, p.nom, p.prenom " +
                 "FROM salle_attente sa " +
                 "JOIN patients p ON sa.patient_id = p.id " +
                 "WHERE sa.destination='medecin' AND sa.statut='en_attente' " +
                 "ORDER BY sa.created_at ASC");
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String,String> row = new LinkedHashMap<>();
                String prenom = rs.getString("prenom");
                String nom    = rs.getString("nom");
                String motif  = rs.getString("motif");
                if (motif == null) motif = "Consultation";

                // Déterminer le type : "examen" si le motif commence par "Examen"
                boolean isExamen = motif.toLowerCase().startsWith("examen");

                // Extraire le sous-type : "Examen - Coloscopie" → "Coloscopie"
                String sousType = isExamen
                    ? motif.replaceFirst("(?i)^examen\\s*-\\s*", "").trim()
                    : "Consultation";

                row.put("saId",     String.valueOf(rs.getInt("sa_id")));
                row.put("id",       String.valueOf(rs.getInt("patient_id")));
                row.put("nom",      prenom + " " + nom);
                row.put("ini",      ini2(prenom, nom));
                row.put("motif",    isExamen ? "Examen" : motif);
                row.put("heure",    rs.getString("created_at").substring(11, 16));
                row.put("type",     isExamen ? "examen" : "consultation");
                row.put("sousType", sousType);

                listeAttente.add(row);
            }
        } catch (Exception e) { /* log */ }

        req.setAttribute("listeAttente", listeAttente);

        // ── Progression du jour ───────────────────────────────────────────────
        int terminesJour = consultationsJour + examensJour;
        int totalJour    = terminesJour + enAttenteJour;
        int pourcentage  = totalJour > 0 ? (terminesJour * 100 / totalJour) : 0;
        req.setAttribute("terminesJour", terminesJour);
        req.setAttribute("totalJour",    totalJour);
        req.setAttribute("pourcentage",  pourcentage);

        // ── Dernières consultations (5 plus récentes) ─────────────────────────
        List<Map<String,String>> dernieresConsultations = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, p.nom, p.prenom, " +
                 "       c.diagnostic, c.date_consultation " +
                 "FROM consultations c " +
                 "JOIN patients p ON p.id = c.patient_id " +
                 "WHERE c.service='gastro' " +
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

        req.getRequestDispatcher("/WEB-INF/vues/dashboard-medecin.jsp")
           .forward(req, resp);
    }

    // ── doPost : pas utilisé (les formulaires ont leurs propres servlets) ─────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("dashboard-medecin");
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