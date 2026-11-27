package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class DossierDetailServlet extends HttpServlet {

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
        if (medecinNom == null) { resp.sendRedirect("login"); return; }

        String patientId = req.getParameter("id");
        if (patientId == null || patientId.isBlank()) {
            resp.sendRedirect("dossiers"); return;
        }

        // Initiales
        String[] dpParts = medecinNom.trim().split(" ");
        String dpIni = "";
        for (String pt : dpParts) if (!pt.isEmpty()) dpIni += pt.charAt(0);
        if (dpIni.length() > 2) dpIni = dpIni.substring(0, 2);
        req.setAttribute("dpIni", dpIni.toUpperCase());

        // Patient
        Map<String,String> patient = null;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, p.nom, p.prenom, p.sexe, p.telephone, p.adresse, " +
                 "       TIMESTAMPDIFF(YEAR, p.date_naissance, CURDATE()) AS age, " +
                 "       dm.groupe_sanguin, dm.allergies, dm.antecedents " +
                 "FROM patients p " +
                 "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                 "WHERE p.id = ?")) {
            ps.setString(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    patient = new LinkedHashMap<>();
                    patient.put("id",          String.valueOf(rs.getInt("id")));
                    patient.put("nom",         rs.getString("prenom") + " " + rs.getString("nom"));
                    patient.put("sexe",        rs.getString("sexe"));
                    patient.put("tel",         rs.getString("telephone") != null ? rs.getString("telephone") : "—");
                    patient.put("adresse",     rs.getString("adresse") != null ? rs.getString("adresse") : "—");
                    patient.put("age",         rs.getString("age") != null ? rs.getString("age") : "—");
                    patient.put("groupe",      rs.getString("groupe_sanguin") != null ? rs.getString("groupe_sanguin") : "—");
                    patient.put("allergie",    rs.getString("allergies") != null ? rs.getString("allergies") : "Aucune");
                    patient.put("antecedents", rs.getString("antecedents") != null ? rs.getString("antecedents") : "—");
                    String nom2 = patient.get("nom");
                    int sp = nom2.indexOf(' ');
                    patient.put("ini", sp > 0 ?
                        nom2.substring(0,1).toUpperCase() + nom2.substring(sp+1,sp+2).toUpperCase() :
                        nom2.substring(0, Math.min(2, nom2.length())).toUpperCase());
                }
            }
        } catch (Exception e) {}

        if (patient == null) { resp.sendRedirect("dossiers"); return; }
        req.setAttribute("patient", patient);

        // Consultations
        List<Map<String,String>> consultations = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT DATE_FORMAT(c.date_consultation,'%d') AS jour, " +
                 "       DATE_FORMAT(c.date_consultation,'%b %Y') AS mois, " +
                 "       c.motif, c.diagnostic, c.observations, u.prenom, u.nom AS nom_med " +
                 "FROM consultations c " +
                 "JOIN utilisateurs u ON u.id = c.medecin_id " +
                 "WHERE c.patient_id = ? ORDER BY c.date_consultation DESC")) {
            ps.setString(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,String> c = new LinkedHashMap<>();
                    c.put("jour",  rs.getString("jour"));
                    c.put("mois",  rs.getString("mois"));
                    c.put("motif", rs.getString("motif") != null ? rs.getString("motif") : "—");
                    c.put("diag",  rs.getString("diagnostic") != null ? rs.getString("diagnostic") : "—");
                    c.put("obs",   rs.getString("observations") != null ? rs.getString("observations") : "");
                    c.put("med",   "Dr. " + rs.getString("prenom") + " " + rs.getString("nom_med"));
                    consultations.add(c);
                }
            }
        } catch (Exception e) {}
        req.setAttribute("consultations", consultations);

        // Ordonnances
        List<Map<String,String>> ordonnances = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT o.medicament, o.dosage, o.duree, o.instructions " +
                 "FROM ordonnances o " +
                 "JOIN consultations c ON c.id = o.consultation_id " +
                 "WHERE c.patient_id = ? ORDER BY o.id DESC LIMIT 10")) {
            ps.setString(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,String> o = new LinkedHashMap<>();
                    o.put("med",      rs.getString("medicament"));
                    o.put("dose",     rs.getString("dosage") != null ? rs.getString("dosage") : "");
                    o.put("duree",    rs.getString("duree") != null ? rs.getString("duree") : "");
                    o.put("instruct", rs.getString("instructions") != null ? rs.getString("instructions") : "");
                    ordonnances.add(o);
                }
            }
        } catch (Exception e) {}
        req.setAttribute("ordonnances", ordonnances);

        // Examens
        List<Map<String,String>> examens = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT DATE_FORMAT(sa.created_at,'%d/%m/%Y a %H:%i') AS date_fmt, " +
                 "       sa.motif, sa.statut " +
                 "FROM salle_attente sa " +
                 "WHERE sa.patient_id = ? AND sa.destination='infirmier' " +
                 "ORDER BY sa.created_at DESC")) {
            ps.setString(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,String> ex = new LinkedHashMap<>();
                    ex.put("date",   rs.getString("date_fmt"));
                    ex.put("motif",  rs.getString("motif") != null ? rs.getString("motif") : "Examen");
                    ex.put("statut", rs.getString("statut"));
                    examens.add(ex);
                }
            }
        } catch (Exception e) {}
        req.setAttribute("examens", examens);

        // Sidebar patients
        List<Map<String,String>> sidebarPatients = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT p.id, CONCAT(p.prenom,' ',p.nom) AS nom_complet, " +
                 "       (SELECT c.diagnostic FROM consultations c WHERE c.patient_id=p.id " +
                 "        ORDER BY c.date_consultation DESC LIMIT 1) AS diag " +
                 "FROM patients p ORDER BY p.created_at DESC LIMIT 30");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,String> sp = new LinkedHashMap<>();
                String n = rs.getString("nom_complet");
                int sp2 = n.indexOf(' ');
                sp.put("id",   String.valueOf(rs.getInt("id")));
                sp.put("nom",  n);
                sp.put("ini",  sp2 > 0 ?
                    n.substring(0,1).toUpperCase() + n.substring(sp2+1,sp2+2).toUpperCase() :
                    n.substring(0, Math.min(2, n.length())).toUpperCase());
                sp.put("diag", rs.getString("diag") != null ? rs.getString("diag") : "—");
                sidebarPatients.add(sp);
            }
        } catch (Exception e) {}
        req.setAttribute("sidebarPatients", sidebarPatients);
        req.setAttribute("patientId", patientId);

        req.getRequestDispatcher("/WEB-INF/vues/dossier-detail.jsp").forward(req, resp);
    }
}