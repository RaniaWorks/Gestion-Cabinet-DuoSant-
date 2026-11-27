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

    // ── doGet : afficher la page login 
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Si déjà connecté → rediriger directement vers le bon dashboard
        String role = (String) req.getSession().getAttribute("medecinRole");
        if (role != null) {
            if ("gastrologue".equals(role))   resp.sendRedirect("dashboard-medecin");
            else if ("infirmier".equals(role)) resp.sendRedirect("dashboard-infirmier");
            else if ("assistant".equals(role)) resp.sendRedirect("dashboard-assistant");
            else if ("admin".equals(role))         resp.sendRedirect("admin");
            return;
        }

        // Sinon afficher la page login
        req.getRequestDispatcher("/WEB-INF/vues/login.jsp")
           .forward(req, resp);
    }

    // ── doPost : vérifier email + mot de passe ──
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // 1. Récupérer les champs du formulaire
        String identifiant = req.getParameter("identifiant");
        String motDePasse  = req.getParameter("mot_de_passe");

        // 2. Vérifier que les champs ne sont pas vides
        if (identifiant == null || identifiant.isBlank() ||
            motDePasse  == null || motDePasse.isBlank()) {

            req.setAttribute("loginError", "Veuillez remplir tous les champs.");
            req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
            return;
        }

        // 3. Vérifier dans la base de données
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT id, nom, prenom, role " +
                 "FROM utilisateurs " +
                 "WHERE email = ? AND mot_de_passe = MD5(?) LIMIT 1")) {

            ps.setString(1, identifiant);
            ps.setString(2, motDePasse);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    // Connexion réussie → sauvegarder dans la session
                    String role = rs.getString("role");
                    req.getSession().setAttribute("userId",      rs.getString("id"));
                    req.getSession().setAttribute("medecinNom",  rs.getString("prenom") + " " + rs.getString("nom"));
                    req.getSession().setAttribute("medecinRole", role);

                    // Rediriger vers le bon dashboard selon le rôle
                    if ("gastrologue".equals(role))        resp.sendRedirect("dashboard-medecin");
                    else if ("infirmier".equals(role))     resp.sendRedirect("dashboard-infirmier");
                    else if ("assistant".equals(role))     resp.sendRedirect("dashboard-assistant");
                    else if ("admin".equals(role))         resp.sendRedirect("admin");
                    else                                   resp.sendRedirect("dashboard");

                } else {
                    // ❌ Mauvais identifiants → retour login avec erreur
                    req.setAttribute("loginError", "Email ou mot de passe incorrect.");
                    req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
                }
            }

        } catch (Exception e) {
            req.setAttribute("loginError", "Erreur de connexion au serveur.");
            req.getRequestDispatcher("/WEB-INF/vues/login.jsp").forward(req, resp);
        }
    }
}