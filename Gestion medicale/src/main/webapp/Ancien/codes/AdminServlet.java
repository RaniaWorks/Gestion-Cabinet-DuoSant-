package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.naming.*;
import javax.sql.DataSource;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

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

        // ← CHANGEMENT 1 : vérifie role=admin
        if (medecinNom == null) { resp.sendRedirect("login"); return; }
        if (!"admin".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        // Initiales
        String[] parts = medecinNom.trim().split(" ");
        String initiales = "";
        for (String p : parts) if (!p.isEmpty()) initiales += p.charAt(0);
        if (initiales.length() > 2) initiales = initiales.substring(0, 2);
        req.setAttribute("initiales", initiales.toUpperCase());

        // Flash messages
        String flashOk  = (String) req.getSession().getAttribute("flashOk");
        String flashErr = (String) req.getSession().getAttribute("flashErr");
        req.getSession().removeAttribute("flashOk");
        req.getSession().removeAttribute("flashErr");
        req.setAttribute("flashOk", flashOk);
        req.setAttribute("flashErr", flashErr);

        // Lecture personnel — CHANGEMENT 2 : inclut gastrologue
        List<Map<String,String>> personnel = new ArrayList<>();
        int cntInfirmier = 0, cntAssistant = 0, cntMedecin = 0;

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT id, nom, prenom, email, role, " +
                 "DATE_FORMAT(created_at,'%d/%m/%Y') AS date_creation " +
                 "FROM utilisateurs " +
                 "WHERE role IN ('gastrologue','infirmier','assistant') " +
                 "ORDER BY role, nom, prenom");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,String> u = new LinkedHashMap<>();
                u.put("id",         String.valueOf(rs.getInt("id")));
                u.put("nom",        rs.getString("nom"));
                u.put("prenom",     rs.getString("prenom"));
                u.put("nomComplet", rs.getString("prenom") + " " + rs.getString("nom"));
                u.put("email",      rs.getString("email"));
                u.put("role",       rs.getString("role"));
                u.put("date",       rs.getString("date_creation") != null ? rs.getString("date_creation") : "—");
                String n  = rs.getString("prenom");
                String nm = rs.getString("nom");
                u.put("ini", (n!=null&&!n.isEmpty() ? String.valueOf(n.charAt(0)).toUpperCase() : "") +
                             (nm!=null&&!nm.isEmpty() ? String.valueOf(nm.charAt(0)).toUpperCase() : ""));
                personnel.add(u);
                if ("infirmier".equals(rs.getString("role")))   cntInfirmier++;
                if ("assistant".equals(rs.getString("role")))   cntAssistant++;
                if ("gastrologue".equals(rs.getString("role"))) cntMedecin++;
            }
        } catch (Exception e) {}

        req.setAttribute("personnel",    personnel);
        req.setAttribute("cntTotal",     personnel.size());
        req.setAttribute("cntInfirmier", cntInfirmier);
        req.setAttribute("cntAssistant", cntAssistant);
        req.setAttribute("cntMedecin",   cntMedecin);

        // ← CHANGEMENT 3 : pointe vers admin.jsp
        req.getRequestDispatcher("/WEB-INF/vues/admin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String medecinRole = (String) req.getSession().getAttribute("medecinRole");
        if (!"admin".equals(medecinRole)) { resp.sendRedirect("login"); return; }

        String action = req.getParameter("action");

        // CRÉER
        if ("create".equals(action)) {
            String prenom = req.getParameter("prenom");
            String nom    = req.getParameter("nom");
            String email  = req.getParameter("email");
            String mdp    = req.getParameter("mot_de_passe");
            String role   = req.getParameter("role");

            if (prenom==null||prenom.isBlank()||nom==null||nom.isBlank()||
                email==null||email.isBlank()||mdp==null||mdp.isBlank()||role==null||role.isBlank()) {
                req.getSession().setAttribute("flashErr", "Tous les champs sont obligatoires.");
            } else if (mdp.length() < 6) {
                req.getSession().setAttribute("flashErr", "Le mot de passe doit contenir au moins 6 caractères.");
            } else if (!"infirmier".equals(role) && !"assistant".equals(role) && !"gastrologue".equals(role)) {
                req.getSession().setAttribute("flashErr", "Rôle invalide.");
            } else {
                try (Connection conn = getConnection()) {
                    boolean emailExiste = false;
                    try (PreparedStatement ps = conn.prepareStatement(
                            "SELECT COUNT(*) FROM utilisateurs WHERE email=?")) {
                        ps.setString(1, email);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next() && rs.getInt(1) > 0) emailExiste = true;
                        }
                    }
                    if (emailExiste) {
                        req.getSession().setAttribute("flashErr", "Cette adresse email est déjà utilisée.");
                    } else {
                        try (PreparedStatement ps = conn.prepareStatement(
                                "INSERT INTO utilisateurs (nom, prenom, email, mot_de_passe, role) " +
                                "VALUES (?, ?, ?, MD5(?), ?)")) {
                            ps.setString(1, nom); ps.setString(2, prenom);
                            ps.setString(3, email); ps.setString(4, mdp); ps.setString(5, role);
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

        // MODIFIER
        else if ("edit".equals(action)) {
            String userId = req.getParameter("user_id");
            String prenom = req.getParameter("prenom");
            String nom    = req.getParameter("nom");
            String email  = req.getParameter("email");
            String mdp    = req.getParameter("mot_de_passe");
            String role   = req.getParameter("role");

            try (Connection conn = getConnection()) {
                boolean emailPris = false;
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(*) FROM utilisateurs WHERE email=? AND id<>?")) {
                    ps.setString(1, email); ps.setString(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) emailPris = true;
                    }
                }
                if (emailPris) {
                    req.getSession().setAttribute("flashErr", "Cette adresse email est déjà utilisée.");
                } else {
                    if (mdp != null && !mdp.isBlank()) {
                        try (PreparedStatement ps = conn.prepareStatement(
                                "UPDATE utilisateurs SET nom=?,prenom=?,email=?,mot_de_passe=MD5(?),role=? WHERE id=?")) {
                            ps.setString(1,nom); ps.setString(2,prenom); ps.setString(3,email);
                            ps.setString(4,mdp); ps.setString(5,role);  ps.setString(6,userId);
                            ps.executeUpdate();
                        }
                    } else {
                        try (PreparedStatement ps = conn.prepareStatement(
                                "UPDATE utilisateurs SET nom=?,prenom=?,email=?,role=? WHERE id=?")) {
                            ps.setString(1,nom); ps.setString(2,prenom);
                            ps.setString(3,email); ps.setString(4,role); ps.setString(5,userId);
                            ps.executeUpdate();
                        }
                    }
                    req.getSession().setAttribute("flashOk", "Compte mis à jour.");
                }
            } catch (Exception e) {
                req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
            }
        }

        // SUPPRIMER
        else if ("delete".equals(action)) {
            String userId = req.getParameter("user_id");
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "DELETE FROM utilisateurs WHERE id=? AND role != 'admin'")) {
                ps.setString(1, userId);
                int rows = ps.executeUpdate();
                req.getSession().setAttribute("flashOk",
                    rows > 0 ? "Compte supprimé." : "Compte introuvable.");
            } catch (Exception e) {
                req.getSession().setAttribute("flashErr", "Erreur : " + e.getMessage());
            }
        }

        resp.sendRedirect("admin");
    }
}