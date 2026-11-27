<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom = (String) session.getAttribute("medecinNom");
    String initiales  = (String) request.getAttribute("initiales");

    int examensAujourdhui = (int) request.getAttribute("examensAujourdhui");
    int examensTermines   = (int) request.getAttribute("examensTermines");
    int resultatsAttente  = (int) request.getAttribute("resultatsAttente");
    int totalExamensMois  = (int) request.getAttribute("totalExamensMois");

    List<Map<String,String>> examensJour = (List<Map<String,String>>) request.getAttribute("examensJour");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – Infirmier</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    .examen-type-pill{display:inline-block;padding:3px 10px;border-radius:4px;font-size:10px;font-weight:600;text-transform:uppercase;letter-spacing:0.05em;}
    .et-fibro{background:#E8F0FB;color:#0B3D91;}
    .et-colo{background:#E8F6F0;color:#1E5A3A;}
    .et-autre{background:#FBF0E8;color:#5A2A0B;}
    .patient-detail-card{background:var(--cream);border-radius:8px;padding:10px 14px;margin-top:6px;font-size:12px;color:var(--muted);display:none;}
    .patient-detail-card.open{display:block;}
    .pdc-row{display:flex;gap:1.5rem;flex-wrap:wrap;margin-top:4px;}
    .pdc-item strong{display:block;color:var(--navy);font-size:11px;font-weight:500;}
    .btn-terminer{padding:6px 14px;border-radius:5px;font-size:12px;font-weight:500;background:var(--green);color:white;border:none;cursor:pointer;transition:opacity 0.2s;}
    .btn-terminer:hover{opacity:0.85;}
    .btn-detail{padding:5px 12px;border-radius:5px;font-size:12px;font-weight:500;background:#EEF3FB;color:var(--navy);border:1px solid #D4E0F0;cursor:pointer;transition:all 0.15s;}
    .btn-detail:hover{background:var(--navy);color:white;}
    .empty-state{padding:3rem;text-align:center;color:var(--muted);font-size:14px;}
    .empty-icon{font-size:2.5rem;margin-bottom:0.75rem;opacity:0.3;}
  </style>
</head>
<body>

<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">
    <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
      <circle cx="10" cy="10" r="9" stroke="#C9A84C" stroke-width="1.5"/>
      <path d="M10 5v10M6 8c0-1.1.9-2 2-2h4a2 2 0 010 4H8a2 2 0 000 4h4"
            stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
    </svg>
    Cabinet Gastro
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.4);"><%= medecinNom %></span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,0.1);color:white;">Déconnexion</a>
  </div>
</nav>

<div class="dash-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Principal</div>
      <a class="dash-nav-item active" href="dashboard-infirmier">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <rect x="1" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.8"/>
          <rect x="8.5" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/>
          <rect x="1" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/>
          <rect x="8.5" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/>
        </svg>
        Tableau de bord
      </a>
      <a class="dash-nav-item" href="dossiers">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <rect x="1" y="1" width="13" height="13" rx="2" stroke="currentColor" stroke-width="1.2"/>
          <path d="M4 5h7M4 8h5M4 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Dossiers patients
      </a>
      <div class="dash-nav-label">Examens</div>
      <a class="dash-nav-item" href="dashboard-infirmier#examens">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <circle cx="7.5" cy="7.5" r="6" stroke="currentColor" stroke-width="1.2"/>
          <path d="M7.5 4.5v3l2 2" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Examens du jour
        <% if (examensAujourdhui > 0) { %>
        <span class="status-pill s-amber" style="margin-left:auto;font-size:10px;">
          <%= examensAujourdhui %>
        </span>
        <% } %>
      </a>
      <a class="dash-nav-item" href="dossiers?filtre=resultats_attente">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <path d="M3 2h9a1 1 0 011 1v10a1 1 0 01-1 1H3a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" stroke-width="1.2"/>
          <path d="M5 5h5M5 8h5M5 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Résultats en attente
        <% if (resultatsAttente > 0) { %>
        <span class="status-pill s-red" style="margin-left:auto;font-size:10px;">
          <%= resultatsAttente %>
        </span>
        <% } %>
      </a>
    </div>
    <div class="dash-user">
      <div class="dash-user-av"><%= initiales %></div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role">Infirmier(e)</div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Infirmier(e)</div>
      <div class="dash-search">
        <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
          <circle cx="5.5" cy="5.5" r="4" stroke="currentColor" stroke-width="1.2"/>
          <path d="M9 9l3 3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Rechercher...
      </div>
    </div>

    <div class="dash-body">

      <!-- KPIs -->
      <div class="kpi-grid">
        <div class="kpi">
          <div class="kpi-label">Examens aujourd'hui</div>
          <div class="kpi-val"><%= examensAujourdhui %></div>
          <div class="kpi-trend <%= examensAujourdhui > 0 ? "trend-down" : "trend-up" %>">
            <%= examensAujourdhui > 0 ? "↓ à effectuer" : "✓ aucun prévu" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Terminés aujourd'hui</div>
          <div class="kpi-val"><%= examensTermines %></div>
          <div class="kpi-trend trend-up">↑ examens faits</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Résultats en attente</div>
          <div class="kpi-val"><%= resultatsAttente %></div>
          <div class="kpi-trend <%= resultatsAttente > 0 ? "trend-down" : "trend-up" %>">
            <%= resultatsAttente > 0 ? "↓ labo en cours" : "✓ à jour" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Examens ce mois</div>
          <div class="kpi-val"><%= totalExamensMois %></div>
          <div class="kpi-trend trend-up">↑ total mensuel</div>
        </div>
      </div>

      <!-- Examens du jour -->
      <div class="dash-panel" id="examens">
        <div class="dpanel-head">
          <div class="dpanel-title">
            Patients à examiner aujourd'hui
            <% if (!examensJour.isEmpty()) { %>
            <span class="status-pill s-amber" style="margin-left:8px;">
              <%= examensJour.size() %> patient<%= examensJour.size() > 1 ? "s" : "" %>
            </span>
            <% } %>
          </div>
          <a class="dpanel-action" href="dossiers">Tous les dossiers →</a>
        </div>

        <% if (examensJour.isEmpty()) { %>
        <div class="empty-state">
          <div class="empty-icon">
            <svg width="40" height="40" viewBox="0 0 40 40" fill="none">
              <circle cx="20" cy="20" r="18" stroke="var(--cream2)" stroke-width="2"/>
              <path d="M20 12v8l5 5" stroke="var(--muted)" stroke-width="2" stroke-linecap="round"/>
            </svg>
          </div>
          Aucun examen prévu aujourd'hui.
        </div>
        <% } else { %>
        <div class="dpanel-body" style="padding:0;">
          <table class="pt-table" style="width:100%">
            <thead>
              <tr>
                <th>Patient</th>
                <th>Téléphone</th>
                <th>Groupe sanguin</th>
                <th>Type d'examen</th>
                <th>Heure</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <% for (Map<String,String> ex : examensJour) {
                 String motif  = ex.get("motif").toLowerCase();
                 String exType = motif.contains("fibro") || motif.contains("fogd") ? "Fibroscopie" :
                                 motif.contains("colo") ? "Coloscopie" : "Examen";
                 String exCls  = "Fibroscopie".equals(exType) ? "et-fibro" :
                                 "Coloscopie".equals(exType)  ? "et-colo"  : "et-autre";
              %>
              <tr>
                <td>
                  <span class="pt-av pt-av-b"><%= ex.get("ini") %></span>
                  <a href="dossier-detail?id=<%= ex.get("patientId") %>"
                     style="color:var(--navy);font-weight:500;text-decoration:none;">
                    <%= ex.get("nom") %>
                  </a>
                </td>
                <td style="color:var(--muted);"><%= ex.get("tel") %></td>
                <td style="color:var(--muted);">
                  <% if (!"—".equals(ex.get("groupe"))) { %>
                  <span class="status-pill s-blue"><%= ex.get("groupe") %></span>
                  <% } else { %>—<% } %>
                </td>
                <td><span class="examen-type-pill <%= exCls %>"><%= exType %></span></td>
                <td style="font-weight:500;"><%= ex.get("heure") %></td>
                <td>
                  <div style="display:flex;gap:6px;align-items:center;">
                    <a class="btn-detail" href="dossier-detail?id=<%= ex.get("patientId") %>">Dossier</a>
                    <form method="post" action="dashboard-infirmier" style="display:inline;"
                          onsubmit="return confirm('Confirmer : examen de <%= ex.get("nom") %> terminé ?')">
                      <input type="hidden" name="sa_id" value="<%= ex.get("saId") %>">
                      <button type="submit" class="btn-terminer">✓ Terminé</button>
                    </form>
                  </div>
                </td>
              </tr>
              <!-- Détail médical dépliable -->
              <tr id="detail-<%= ex.get("saId") %>" style="display:none;">
                <td colspan="6" style="padding:0 1.25rem 12px;">
                  <div class="patient-detail-card open">
                    <div class="pdc-row">
                      <div class="pdc-item">
                        <strong>Allergies</strong>
                        <%= ex.get("allergies") %>
                      </div>
                      <div class="pdc-item">
                        <strong>Antécédents</strong>
                        <%= ex.get("antecedents") %>
                      </div>
                      <div class="pdc-item">
                        <strong>Motif complet</strong>
                        <%= ex.get("motif") %>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>
              <% } %>
            </tbody>
          </table>
        </div>
        <% } %>
      </div>

      <!-- Légende -->
      <div style="display:flex;gap:10px;margin-top:0.75rem;flex-wrap:wrap;">
        <span style="font-size:11px;color:var(--muted);">Types d'examens :</span>
        <span class="examen-type-pill et-fibro">Fibroscopie (FOGD)</span>
        <span class="examen-type-pill et-colo">Coloscopie</span>
        <span class="examen-type-pill et-autre">Autre examen</span>
      </div>

    </div>
  </div>
</div>

<script>
function toggleDetail(id) {
  const row = document.getElementById('detail-' + id);
  if (row) row.style.display = row.style.display === 'none' ? 'table-row' : 'none';
}
</script>

</body>
</html>