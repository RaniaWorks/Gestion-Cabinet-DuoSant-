package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;


public class AdminServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // Rôles gérables par l'admin (tous sauf admin lui-même)
    private static final List<String> ROLES_VALIDES =
        Arrays.asList("gastrologue", "dentiste", "infirmier", "secretaire");

    private Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }

    // ── Initiales à partir d'un nom complet ─────────────────────────────────
    private String initiales(String nomComplet) {
        if (nomComplet == null || nomComplet.isBlank()) return "?";
        String[] parts = nomComplet.trim().split(" ");
        StringBuilder ini = new StringBuilder();
        for (String p : parts) if (!p.isEmpty()) ini.append(p.charAt(0));
        String s = ini.toString().toUpperCase();
        return s.length() > 2 ? s.substring(0, 2) : s;
    }

    // ── Libellé français du rôle ─────────────────────────────────────────────
    private String roleFr(String role) {
        switch (role) {
            case "gastrologue": return "Gastroentérologue";
            case "dentiste":    return "Chirurgien Dentiste";
            case "infirmier":   return "Assistant(e)";
            case "secretaire":  return "Secrétaire Médicale";
            default:            return role;
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String medecinNom  = (String) req.getSession().getAttribute("medecinNom");
        String medecinRole = (String) req.getSession().getAttribute("medecinRole");

        if (medecinNom == null || !"admin".equals(medecinRole)) {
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

        // Lecture personnel
        List<Map<String,String>> personnel = new ArrayList<>();
        int cntGastro = 0, cntDentiste = 0, cntInfirmier = 0, cntSecretaire = 0;

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT id, nom, prenom, email, role, " +
                 "DATE_FORMAT(created_at,'%d/%m/%Y') AS date_creation " +
                 "FROM utilisateurs " +
                 "WHERE role IN ('gastrologue','dentiste','infirmier','secretaire') " +
                 "ORDER BY role, nom, prenom");
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                String r = rs.getString("role");
                String prenom = rs.getString("prenom");
                String nom    = rs.getString("nom");

                Map<String,String> u = new LinkedHashMap<>();
                u.put("id",         String.valueOf(rs.getInt("id")));
                u.put("nom",        nom);
                u.put("prenom",     prenom);
                u.put("nomComplet", prenom + " " + nom);
                u.put("email",      rs.getString("email"));
                u.put("role",       r);
                u.put("roleFr",     roleFr(r));
                u.put("date",       rs.getString("date_creation") != null
                                    ? rs.getString("date_creation") : "—");
                u.put("ini",        (prenom != null && !prenom.isEmpty()
                                    ? String.valueOf(prenom.charAt(0)).toUpperCase() : "") +
                                    (nom != null && !nom.isEmpty()
                                    ? String.valueOf(nom.charAt(0)).toUpperCase() : ""));
                personnel.add(u);

                switch (r) {
                    case "gastrologue": cntGastro++;     break;
                    case "dentiste":    cntDentiste++;   break;
                    case "infirmier":   cntInfirmier++;  break;
                    case "secretaire":  cntSecretaire++; break;
                }
            }
        } catch (Exception e) { /* log si besoin */ }

        req.setAttribute("personnel",     personnel);
        req.setAttribute("cntTotal",      personnel.size());
        req.setAttribute("cntGastro",     cntGastro);
        req.setAttribute("cntDentiste",   cntDentiste);
        req.setAttribute("cntInfirmier",  cntInfirmier);
        req.setAttribute("cntSecretaire", cntSecretaire);
        req.setAttribute("rolesValides",  ROLES_VALIDES);

        req.getRequestDispatcher("/WEB-INF/vues/admin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"admin".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        String action = req.getParameter("action");

        // ── CRÉER ─────────────────────────────────────────────────────────────
        if ("create".equals(action)) {
            String prenom = req.getParameter("prenom");
            String nom    = req.getParameter("nom");
            String email  = req.getParameter("email");
            String mdp    = req.getParameter("mot_de_passe");
            String role   = req.getParameter("role");

            if (isBlank(prenom) || isBlank(nom) || isBlank(email) ||
                isBlank(mdp) || isBlank(role)) {
                req.getSession().setAttribute("flashErr", "Tous les champs sont obligatoires.");

            } else if (mdp.length() < 6) {
                req.getSession().setAttribute("flashErr",
                    "Le mot de passe doit contenir au moins 6 caractères.");

            } else if (!ROLES_VALIDES.contains(role)) {
                req.getSession().setAttribute("flashErr", "Rôle invalide.");

            } else {
                try (Connection conn = getConnection()) {
                    if (emailExiste(conn, email, null)) {
                        req.getSession().setAttribute("flashErr",
                            "Cette adresse email est déjà utilisée.");
                    } else {
                        try (PreparedStatement ps = conn.prepareStatement(
                                "INSERT INTO utilisateurs (nom, prenom, email, mot_de_passe, role) " +
                                "VALUES (?, ?, ?, MD5(?), ?)")) {
                            ps.setString(1, nom);
                            ps.setString(2, prenom);
                            ps.setString(3, email);
                            ps.setString(4, mdp);
                            ps.setString(5, role);
                            ps.executeUpdate();
                            req.getSession().setAttribute("flashOk",
                                "Compte de " + prenom + " " + nom + " créé avec succès.");
                        }
                    }
                } catch (Exception e) {
                    req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
                }
            }
        }

        // ── MODIFIER ──────────────────────────────────────────────────────────
        else if ("edit".equals(action)) {
            String userId = req.getParameter("user_id");
            String prenom = req.getParameter("prenom");
            String nom    = req.getParameter("nom");
            String email  = req.getParameter("email");
            String mdp    = req.getParameter("mot_de_passe");
            String role   = req.getParameter("role");

            if (!ROLES_VALIDES.contains(role)) {
                req.getSession().setAttribute("flashErr", "Rôle invalide.");
            } else {
                try (Connection conn = getConnection()) {
                    if (emailExiste(conn, email, userId)) {
                        req.getSession().setAttribute("flashErr",
                            "Cette adresse email est déjà utilisée.");
                    } else {
                        if (!isBlank(mdp)) {
                            try (PreparedStatement ps = conn.prepareStatement(
                                    "UPDATE utilisateurs " +
                                    "SET nom=?,prenom=?,email=?,mot_de_passe=MD5(?),role=? " +
                                    "WHERE id=?")) {
                                ps.setString(1, nom);  ps.setString(2, prenom);
                                ps.setString(3, email); ps.setString(4, mdp);
                                ps.setString(5, role);  ps.setString(6, userId);
                                ps.executeUpdate();
                            }
                        } else {
                            try (PreparedStatement ps = conn.prepareStatement(
                                    "UPDATE utilisateurs " +
                                    "SET nom=?,prenom=?,email=?,role=? WHERE id=?")) {
                                ps.setString(1, nom);    ps.setString(2, prenom);
                                ps.setString(3, email);  ps.setString(4, role);
                                ps.setString(5, userId);
                                ps.executeUpdate();
                            }
                        }
                        req.getSession().setAttribute("flashOk", "Compte mis à jour.");
                    }
                } catch (Exception e) {
                    req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
                }
            }
        }

        // ── SUPPRIMER ─────────────────────────────────────────────────────────
        else if ("delete".equals(action)) {
            String userId = req.getParameter("user_id");
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "DELETE FROM utilisateurs WHERE id=? AND role != 'admin'")) {
                ps.setString(1, userId);
                int rows = ps.executeUpdate();
                req.getSession().setAttribute(rows > 0 ? "flashOk" : "flashErr",
                    rows > 0 ? "Compte supprimé." : "Compte introuvable ou non supprimable.");
            } catch (Exception e) {
                req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
            }
        }

        resp.sendRedirect("admin");
    }

    // ── Helpers ──────────────────────────────────────────────────────────────
    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }

    private boolean emailExiste(Connection conn, String email, String excludeId)
            throws SQLException {
        String sql = excludeId != null
            ? "SELECT COUNT(*) FROM utilisateurs WHERE email=? AND id<>?"
            : "SELECT COUNT(*) FROM utilisateurs WHERE email=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            if (excludeId != null) ps.setString(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}