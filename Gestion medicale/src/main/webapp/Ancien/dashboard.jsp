<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, javax.sql.DataSource, javax.naming.*" %>
<%!
    Connection getConnection() throws Exception {
        Context ctx = new InitialContext();
        DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/clinicDB");
        return ds.getConnection();
    }
%>
<%
    /* ── Protection session ── */
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String medecinRole = (String) session.getAttribute("medecinRole");

    if (medecinNom == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    /* ── Initiales avatar ── */
    String[] parts = medecinNom.trim().split(" ");
    String initiales = "";
    for (String p : parts) if (!p.isEmpty()) initiales += p.charAt(0);
    if (initiales.length() > 2) initiales = initiales.substring(0, 2);
    initiales = initiales.toUpperCase();

    /* ── Statistiques BDD ── */
    int totalPatients      = 0;
    int totalConsultations = 0;
    int totalExamens       = 0;  // rendez_vous de type examen
    int totalOrdonnances   = 0;
    int examensEnAttente   = 0;  // résultats pas encore rendus

    try (Connection conn = getConnection()) {
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM patients");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalPatients = rs.getInt(1);
        }
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM consultations");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalConsultations = rs.getInt(1);
        }
        /* Rendez-vous planifiés/confirmés (examens à venir) */
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM rendez_vous WHERE statut='planifie' OR statut='confirme'");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalExamens = rs.getInt(1);
        }
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM ordonnances");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalOrdonnances = rs.getInt(1);
        }
        /* Examens dont résultats non encore remis (statut 'planifie' = en attente labo) */
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM rendez_vous WHERE statut='planifie'");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) examensEnAttente = rs.getInt(1);
        }
    } catch (Exception e) {
        application.log("dashboard.jsp – stats: " + e.getMessage());
    }

    /* ── Patients récents ── */
    java.util.List<java.util.Map<String,String>> patientsRecents = new java.util.ArrayList<>();
    try (Connection conn = getConnection();
         PreparedStatement ps = conn.prepareStatement(
             "SELECT p.id, p.nom, p.prenom, p.sexe, " +
             "       c.diagnostic, c.date_consultation " +
             "FROM patients p " +
             "LEFT JOIN consultations c ON c.patient_id = p.id " +
             "ORDER BY c.date_consultation DESC LIMIT 6");
         ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            java.util.Map<String,String> row = new java.util.LinkedHashMap<>();
            row.put("id",   String.valueOf(rs.getInt("id")));
            row.put("nom",  rs.getString("prenom") + " " + rs.getString("nom"));
            row.put("ini",  rs.getString("prenom").substring(0,1).toUpperCase() +
                            rs.getString("nom").substring(0,1).toUpperCase());
            row.put("diag", rs.getString("diagnostic") != null ? rs.getString("diagnostic") : "—");
            row.put("date", rs.getString("date_consultation") != null ?
                            rs.getString("date_consultation").substring(0,10) : "—");
            patientsRecents.add(row);
        }
    } catch (Exception e) {
        application.log("dashboard.jsp – patients: " + e.getMessage());
    }

    /* ── Rendez-vous du jour ── */
    java.util.List<java.util.Map<String,String>> rdvAujourdhui = new java.util.ArrayList<>();
    try (Connection conn = getConnection();
         PreparedStatement ps = conn.prepareStatement(
             "SELECT r.date_rdv, r.motif, r.statut, p.nom, p.prenom " +
             "FROM rendez_vous r " +
             "JOIN patients p ON r.patient_id = p.id " +
             "WHERE DATE(r.date_rdv) = CURDATE() " +
             "ORDER BY r.date_rdv LIMIT 6");
         ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            java.util.Map<String,String> row = new java.util.LinkedHashMap<>();
            row.put("heure",  rs.getString("date_rdv").substring(11,16));
            row.put("nom",    rs.getString("prenom") + " " + rs.getString("nom"));
            row.put("motif",  rs.getString("motif") != null ? rs.getString("motif") : "Consultation");
            row.put("statut", rs.getString("statut"));
            rdvAujourdhui.add(row);
        }
    } catch (Exception e) {
        application.log("dashboard.jsp – rdv: " + e.getMessage());
    }

    /* ── Libellé rôle français ── */
    String roleFr = "gastrologue".equals(medecinRole) ? "Gastroentérologue" :
                    "infirmier".equals(medecinRole)   ? "Infirmier(e)" : "Assistant(e) médical(e)";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – Tableau de bord</title>
  <link rel="stylesheet" href="Style.css">
</head>
<body>

<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">
    <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
      <circle cx="10" cy="10" r="9" stroke="#C9A84C" stroke-width="1.5"/>
      <path d="M10 5v10M6 8c0-1.1.9-2 2-2h4a2 2 0 010 4H8a2 2 0 000 4h4" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
    </svg>
    Cabinet Gastro
  </a>
  <div class="nav-links">
    <a class="nav-link active" href="dashboard.jsp">Tableau de bord</a>
    <a class="nav-link" href="dossiers.jsp">Dossiers</a>
    <span style="font-size:12px;color:rgba(255,255,255,0.4);"><%= medecinNom %></span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,0.1);color:white;">Déconnexion</a>
  </div>
</nav>

<div class="dash-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Principal</div>

      <a class="dash-nav-item active" href="dashboard.jsp">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><rect x="1" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.8"/><rect x="8.5" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/><rect x="1" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/><rect x="8.5" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/></svg>
        Tableau de bord
      </a>

      <a class="dash-nav-item" href="dossiers.jsp">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><rect x="1" y="1" width="13" height="13" rx="2" stroke="currentColor" stroke-width="1.2"/><path d="M4 5h7M4 8h5M4 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
        Dossiers patients
      </a>

      <% /* Médecin : accès consultations + ordonnances */
         if ("gastrologue".equals(medecinRole)) { %>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><path d="M3 2h9a1 1 0 011 1v10a1 1 0 01-1 1H3a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" stroke-width="1.2"/><path d="M5 6h5M5 9h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
        Consultations
      </div>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><path d="M3 2h9a1 1 0 011 1v10a1 1 0 01-1 1H3a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" stroke-width="1.2"/><path d="M5 5h5M5 8h5M5 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
        Ordonnances
      </div>
      <% } %>

      <% /* Infirmier : accès examens */
         if ("infirmier".equals(medecinRole)) { %>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><circle cx="7.5" cy="7.5" r="6" stroke="currentColor" stroke-width="1.2"/><path d="M7.5 4.5v3l2 2" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
        Examens du jour
      </div>
      <% } %>

      <% /* Assistant : accès RDV + résultats */
         if ("assistant".equals(medecinRole)) { %>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><rect x="1" y="3" width="13" height="11" rx="1.5" stroke="currentColor" stroke-width="1.2"/><path d="M5 1v4M10 1v4M1 7h13" stroke="currentColor" stroke-width="1.2"/></svg>
        Rendez-vous
      </div>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><path d="M2 12c0-2.8 2.4-5 5.5-5S13 9.2 13 12" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/><circle cx="7.5" cy="5" r="3" stroke="currentColor" stroke-width="1.2"/></svg>
        Appels patients
      </div>
      <% } %>

      <% if ("gastrologue".equals(medecinRole)) { %>
      <div class="dash-nav-label">Administration</div>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><path d="M2 12c0-2.8 2.4-5 5.5-5S13 9.2 13 12" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/><circle cx="7.5" cy="5" r="3" stroke="currentColor" stroke-width="1.2"/></svg>
        Personnel
      </div>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><path d="M2 11L5 7l2.5 2.5L11 4l2 2" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        Statistiques
      </div>
      <% } %>
    </div>

    <div class="dash-user">
      <div class="dash-user-av"><%= initiales %></div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role"><%= roleFr %></div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord</div>
      <div style="display:flex;align-items:center;gap:10px;">
        <div class="dash-search">
          <svg width="13" height="13" viewBox="0 0 13 13" fill="none"><circle cx="5.5" cy="5.5" r="4" stroke="currentColor" stroke-width="1.2"/><path d="M9 9l3 3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
          Rechercher...
        </div>
        <% if ("assistant".equals(medecinRole) || "gastrologue".equals(medecinRole)) { %>
        <a class="btn-gold" href="dossiers.jsp" style="font-size:12px;padding:8px 16px;">+ Nouveau dossier</a>
        <% } %>
      </div>
    </div>

    <div class="dash-body">

      <!-- KPIs -->
      <div class="kpi-grid">
        <div class="kpi">
          <div class="kpi-label">Patients total</div>
          <div class="kpi-val"><%= totalPatients %></div>
          <div class="kpi-trend trend-up">↑ dans la base</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Consultations</div>
          <div class="kpi-val"><%= totalConsultations %></div>
          <div class="kpi-trend trend-up">↑ total enregistrées</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Examens planifiés</div>
          <div class="kpi-val"><%= totalExamens %></div>
          <div class="kpi-trend trend-up">↑ fibroscopies / coloscopies</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Résultats en attente</div>
          <div class="kpi-val"><%= examensEnAttente %></div>
          <div class="kpi-trend <%= examensEnAttente > 0 ? "trend-down" : "trend-up" %>">
            <%= examensEnAttente > 0 ? "↓ labo en cours" : "✓ à jour" %>
          </div>
        </div>
      </div>

      <!-- PANELS -->
      <div class="dash-grid">

        <!-- Patients récents -->
        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">Patients récents</div>
            <a class="dpanel-action" href="dossiers.jsp">Voir tous →</a>
          </div>
          <div class="dpanel-body" style="padding:0;">
            <% if (patientsRecents.isEmpty()) { %>
            <div style="padding:2rem;text-align:center;color:var(--muted);font-size:13px;">Aucun patient enregistré.</div>
            <% } else { %>
            <table class="pt-table" style="width:100%">
              <thead>
                <tr>
                  <th>Patient</th>
                  <th>Motif / Diagnostic</th>
                  <th>Dernière visite</th>
                </tr>
              </thead>
              <tbody>
                <% for (java.util.Map<String,String> p : patientsRecents) { %>
                <tr style="cursor:pointer" onclick="window.location='dossiers.jsp'">
                  <td>
                    <span class="pt-av pt-av-b"><%= p.get("ini") %></span>
                    <%= p.get("nom") %>
                  </td>
                  <td><%= p.get("diag") %></td>
                  <td><%= p.get("date") %></td>
                </tr>
                <% } %>
              </tbody>
            </table>
            <% } %>
          </div>
        </div>

        <!-- Agenda du jour -->
        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">Agenda du jour</div>
            <span class="dpanel-action">Aujourd'hui</span>
          </div>
          <div class="dpanel-body">
            <% if (rdvAujourdhui.isEmpty()) { %>
            <div style="text-align:center;color:var(--muted);font-size:13px;padding:1rem;">Aucun rendez-vous aujourd'hui.</div>
            <% } else { %>
            <div class="rdv-list">
              <% for (java.util.Map<String,String> rdv : rdvAujourdhui) {
                 String statutClass = "planifie".equals(rdv.get("statut")) ? "s-amber" :
                                      "confirme".equals(rdv.get("statut")) ? "s-green" :
                                      "termine".equals(rdv.get("statut"))  ? "s-blue"  : "s-red";
                 String statutLabel = "planifie".equals(rdv.get("statut")) ? "Planifié" :
                                      "confirme".equals(rdv.get("statut")) ? "Confirmé" :
                                      "termine".equals(rdv.get("statut"))  ? "Terminé"  : "Annulé";
              %>
              <div class="rdv-item">
                <div class="rdv-time"><%= rdv.get("heure") %></div>
                <div class="rdv-bar" style="background:var(--gold);"></div>
                <div class="rdv-info">
                  <div class="rdv-name"><%= rdv.get("nom") %></div>
                  <div class="rdv-type"><%= rdv.get("motif") %></div>
                </div>
                <span class="status-pill <%= statutClass %>"><%= statutLabel %></span>
              </div>
              <% } %>
            </div>
            <% } %>
          </div>
        </div>

      </div>
    </div>
  </div>
</div>

</body>
</html>
