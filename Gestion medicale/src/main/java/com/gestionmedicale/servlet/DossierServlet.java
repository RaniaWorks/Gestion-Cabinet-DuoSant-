package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class DossierServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }

    private static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("\"", "&quot;")
                .replace("<", "&lt;").replace(">", "&gt;");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        String medecinNom  = (String) req.getSession().getAttribute("medecinNom");
        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (medecinNom == null) { resp.sendRedirect("login"); return; }

        // Initiales
        req.setAttribute("initiales", initiales(medecinNom));

        // Rôle + lien dashboard
        req.setAttribute("roleFr",   roleFr(medecinRole));
        req.setAttribute("dashLink", dashLink(medecinRole));

        // Secrétaire peut créer/modifier, les autres seulement consulter
        req.setAttribute("peutModifier", "secretaire".equals(medecinRole));

        // Flash messages
        String flashOk  = (String) req.getSession().getAttribute("flashOk");
        String flashErr = (String) req.getSession().getAttribute("flashErr");
        req.getSession().removeAttribute("flashOk");
        req.getSession().removeAttribute("flashErr");
        req.setAttribute("flashOk",  flashOk);
        req.setAttribute("flashErr", flashErr);

        // Filtres
        String filtre = req.getParameter("filtre");
        String q      = req.getParameter("q");
        if (filtre == null) filtre = "tous";
        if (q      == null) q      = "";
        req.setAttribute("filtre", filtre);
        req.setAttribute("q", q);

        // ── Stats ─────────────────────────────────────────────────────────────
        String statTotal = "0", statNouv = "0";
        try (Connection conn = getConnection()) {
            try (Statement st = conn.createStatement();
                 ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM patients")) {
                if (rs.next()) statTotal = String.valueOf(rs.getInt(1));
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM patients " +
                    "WHERE MONTH(created_at)=MONTH(CURDATE()) " +
                    "AND YEAR(created_at)=YEAR(CURDATE())");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) statNouv = String.valueOf(rs.getInt(1));
            }
        } catch (Exception e) { /* log */ }

        req.setAttribute("statTotal", statTotal);
        req.setAttribute("statNouv",  statNouv);

        // ── Liste patients ────────────────────────────────────────────────────
        List<Map<String,String>> patients = new ArrayList<>();
        try (Connection conn = getConnection()) {

            StringBuilder sql = new StringBuilder(
                "SELECT p.id, " +
                "       CONCAT(p.prenom,' ',p.nom) AS nom_complet, " +
                "       p.nom AS nom_seul, p.prenom AS prenom_seul, " +
                "       p.sexe, p.adresse, p.telephone, p.date_naissance, " +
                "       DATE_FORMAT(p.created_at,'%d/%m/%Y') AS date_creation, " +
                "       (SELECT c.diagnostic FROM consultations c " +
                "        WHERE c.patient_id=p.id " +
                "        ORDER BY c.date_consultation DESC LIMIT 1) AS dernier_diag, " +
                "       dm.groupe_sanguin, dm.allergies, dm.antecedents " +
                "FROM patients p " +
                "LEFT JOIN dossiers_medicaux dm ON dm.patient_id = p.id " +
                "WHERE 1=1 ");

            if (!q.isBlank()) {
                sql.append("AND (p.nom LIKE ? OR p.prenom LIKE ? OR p.telephone LIKE ?) ");
            }
            if ("consultation".equals(filtre)) {
                sql.append("AND EXISTS(" +
                    "SELECT 1 FROM consultations c WHERE c.id_patient=p.id) ");
            }
            sql.append("ORDER BY p.created_at DESC LIMIT 50");

            try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
                if (!q.isBlank()) {
                    String like = "%" + q + "%";
                    ps.setString(1, like);
                    ps.setString(2, like);
                    ps.setString(3, like);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String,String> p = new LinkedHashMap<>();
                        String nom = rs.getString("nom_complet");
                        int sp = nom.indexOf(' ');

                        p.put("id",          String.valueOf(rs.getInt("id")));
                        p.put("nom",         nom);
                        p.put("ini",         sp > 0
                            ? nom.substring(0,1).toUpperCase() +
                              nom.substring(sp+1, sp+2).toUpperCase()
                            : nom.substring(0, Math.min(2, nom.length())).toUpperCase());
                        p.put("tel",         nvl(rs.getString("telephone"),      "—"));
                        p.put("ddn",         nvl(rs.getString("date_naissance"), "—"));
                        p.put("diag",        nvl(rs.getString("dernier_diag"),   "—"));
                        p.put("date",        nvl(rs.getString("date_creation"),  "—"));
                        // Champs pour modal édition (secrétaire)
                        p.put("nom_seul",    esc(rs.getString("nom_seul")));
                        p.put("prenom_seul", esc(rs.getString("prenom_seul")));
                        p.put("sexe",        nvl(rs.getString("sexe"), "M"));
                        p.put("adresse",     esc(rs.getString("adresse")));
                        p.put("groupe",      esc(rs.getString("groupe_sanguin")));
                        p.put("allergies",   esc(rs.getString("allergies")));
                        p.put("antecedents", esc(rs.getString("antecedents")));
                        patients.add(p);
                    }
                }
            }
        } catch (Exception e) { /* log */ }

        req.setAttribute("patients", patients);
        req.getRequestDispatcher("/WEB-INF/vues/dossiers.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");

        // SEULE LA SECRÉTAIRE peut créer ou modifier un dossier
        if (!"secretaire".equals(medecinRole)) {
            req.getSession().setAttribute("flashErr",
                "Seule la secrétaire médicale peut créer ou modifier un dossier.");
            resp.sendRedirect("dossiers");
            return;
        }

        String nom         = req.getParameter("nom");
        String prenom      = req.getParameter("prenom");
        String sexe        = req.getParameter("sexe");
        String ddn         = req.getParameter("ddn");
        String telephone   = req.getParameter("telephone");
        String adresse     = req.getParameter("adresse");
        String groupe      = req.getParameter("groupe");
        String allergies   = req.getParameter("allergies");
        String antecedents = req.getParameter("antecedents");

        if (nom == null || nom.isBlank() || prenom == null || prenom.isBlank()) {
            req.getSession().setAttribute("flashErr",
                "Le nom et le prénom sont obligatoires.");
            resp.sendRedirect("dossiers");
            return;
        }

        String patientId = req.getParameter("patientId");

        // ── MISE À JOUR ───────────────────────────────────────────────────────
        if (patientId != null && !patientId.isBlank()) {
            try (Connection conn = getConnection()) {

                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE patients " +
                        "SET nom=?, prenom=?, sexe=?, date_naissance=?, " +
                        "    telephone=?, adresse=? " +
                        "WHERE id=?")) {
                    ps.setString(1, nom);
                    ps.setString(2, prenom);
                    ps.setString(3, sexe != null ? sexe : "M");
                    ps.setString(4, ddn != null && !ddn.isBlank() ? ddn : null);
                    ps.setString(5, telephone);
                    ps.setString(6, adresse);
                    ps.setInt(7, Integer.parseInt(patientId));
                    ps.executeUpdate();
                }

                // Mise à jour dossier médical
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE dossiers_medicaux " +
                        "SET antecedents=?, allergies=?, groupe_sanguin=? " +
                        "WHERE patient_id=?")) {
                    ps.setString(1, antecedents);
                    ps.setString(2, allergies);
                    ps.setString(3, groupe);
                    ps.setInt(4, Integer.parseInt(patientId));
                    int rows = ps.executeUpdate();

                    // Créer si n'existe pas encore
                    if (rows == 0) {
                        try (PreparedStatement ps2 = conn.prepareStatement(
                                "INSERT INTO dossiers_medicaux " +
                                "(patient_id, antecedents, allergies, groupe_sanguin) " +
                                "VALUES (?, ?, ?, ?)")) {
                            ps2.setInt(1, Integer.parseInt(patientId));
                            ps2.setString(2, antecedents);
                            ps2.setString(3, allergies);
                            ps2.setString(4, groupe);
                            ps2.executeUpdate();
                        }
                    }
                }

                req.getSession().setAttribute("flashOk",
                    "Dossier modifié avec succès.");

            } catch (Exception e) {
                req.getSession().setAttribute("flashErr",
                    "Erreur modification : " + e.getMessage());
            }
            resp.sendRedirect("dossiers");
            return;
        }

        // ── CRÉATION ─────────────────────────────────────────────────────────
        try (Connection conn = getConnection()) {

            int newId = 0;
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO patients " +
                    "(nom, prenom, sexe, date_naissance, telephone, adresse, email) " +
                    "VALUES (?, ?, ?, ?, ?, ?, '')",
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, nom);
                ps.setString(2, prenom);
                ps.setString(3, sexe != null ? sexe : "M");
                ps.setString(4, ddn != null && !ddn.isBlank() ? ddn : null);
                ps.setString(5, telephone);
                ps.setString(6, adresse);
                ps.executeUpdate();
                try (ResultSet gk = ps.getGeneratedKeys()) {
                    if (gk.next()) newId = gk.getInt(1);
                }
            }

            if (newId > 0) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO dossiers_medicaux " +
                        "(patient_id, antecedents, allergies, groupe_sanguin) " +
                        "VALUES (?, ?, ?, ?)")) {
                    ps.setInt(1, newId);
                    ps.setString(2, antecedents);
                    ps.setString(3, allergies);
                    ps.setString(4, groupe);
                    ps.executeUpdate();
                }
                req.getSession().setAttribute("flashOk",
                    "Dossier créé avec succès (Patient #" + newId + ").");
            }

        } catch (Exception e) {
            req.getSession().setAttribute("flashErr",
                "Erreur création : " + e.getMessage());
        }

        resp.sendRedirect("dossiers");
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

    private String roleFr(String role) {
        switch (role != null ? role : "") {
            case "gastrologue": return "Gastroentérologue";
            case "dentiste":    return "Chirurgien Dentiste";
            case "infirmier":   return "Infirmier(e)";
            case "secretaire":  return "Secrétaire Médicale";
            case "admin":       return "Administrateur";
            default:            return role;
        }
    }

    private String dashLink(String role) {
        switch (role != null ? role : "") {
            case "gastrologue": return "dashboard-medecin";
            case "dentiste":    return "dashboard-dentiste";
            case "infirmier":   return "dashboard-infirmier";
            case "secretaire":  return "dashboard-secretaire";
            case "admin":       return "admin";
            default:            return "login";
        }
    }

    private String nvl(String val, String defaut) {
        return (val != null && !val.isEmpty()) ? val : defaut;
    }
}