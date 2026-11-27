package com.gestionmedicale.servlet;

import javax.servlet.*;
import javax.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import javax.naming.*;
import javax.sql.DataSource;


public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }

    // ── doGet : afficher la page login ──────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Si déjà connecté → rediriger vers le bon dashboard
        String role = (String) req.getSession().getAttribute("medecinRole");
        if (role != null) {
            redirectByRole(role, resp);
            return;
        }

        req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
    }

    // ── doPost : vérifier email + mot de passe ───────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String identifiant = req.getParameter("identifiant");
        String motDePasse  = req.getParameter("mot_de_passe");

        // Champs vides
        if (identifiant == null || identifiant.isBlank() ||
            motDePasse  == null || motDePasse.isBlank()) {
            req.setAttribute("loginError", "Veuillez remplir tous les champs.");
            req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
            return;
        }

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT id, nom, prenom, role " +
                 "FROM utilisateurs " +
                 "WHERE email = ? AND mot_de_passe = MD5(?) LIMIT 1")) {

            ps.setString(1, identifiant);
            ps.setString(2, motDePasse);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String role = rs.getString("role");

                    // Sauvegarder dans la session
                    req.getSession().setAttribute("userId",      rs.getString("id"));
                    req.getSession().setAttribute("medecinNom",  rs.getString("prenom") + " " + rs.getString("nom"));
                    req.getSession().setAttribute("medecinRole", role);

                    redirectByRole(role, resp);

                } else {
                    req.setAttribute("loginError", "Email ou mot de passe incorrect.");
                    req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
                }
            }

        } catch (Exception e) {
            req.setAttribute("loginError", "Erreur de connexion au serveur.");
            req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
        }
    }

    // ── Utilitaire : redirection selon le rôle ──────────────────────────────
    private void redirectByRole(String role, HttpServletResponse resp)
            throws IOException {
        switch (role) {
            case "gastrologue":  resp.sendRedirect("dashboard-medecin");     break;
            case "dentiste":     resp.sendRedirect("dashboard-dentiste");    break;
            case "infirmier":    resp.sendRedirect("dashboard-infirmier");   break;
            case "secretaire":   resp.sendRedirect("dashboard-secretaire");  break;
            case "admin":        resp.sendRedirect("admin");                 break;
            default:             resp.sendRedirect("login");                 break;
        }
    }
}