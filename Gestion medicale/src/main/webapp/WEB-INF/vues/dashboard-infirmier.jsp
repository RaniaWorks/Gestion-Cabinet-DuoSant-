<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %><%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String initiales   = (String) request.getAttribute("initiales");

    int enAttenteAujourdhui  = (Integer) request.getAttribute("enAttenteAujourdhui");
    int transferesAujourdhui = (Integer) request.getAttribute("transferesAujourdhui");
    int enAttenteTotal       = (Integer) request.getAttribute("enAttenteTotal");
    int totalMois            = (Integer) request.getAttribute("totalMois");
    
    String flashOk  = (String) request.getAttribute("flashOk");
    String flashErr = (String) request.getAttribute("flashErr");

    List<Map<String,String>> patientsEnAttente =
        (List<Map<String,String>>) request.getAttribute("patientsEnAttente");
    if (patientsEnAttente == null) patientsEnAttente = new ArrayList<>();
%><!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté – Assistant(e)</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    .examen-type-pill {
      display: inline-block;
      padding: 3px 10px; border-radius: 4px;
      font-size: 10px; font-weight: 600;
      text-transform: uppercase; letter-spacing: 0.05em;
    }
    .et-fibro  { background: #E8F0FB; color: #0B3D91; }
    .et-colo   { background: #E8F6F0; color: #1E5A3A; }
    .et-autre  { background: #FBF0E8; color: #5A2A0B; }

    /* Ligne dépliable infos médicales */
    .detail-row { background: var(--cream); }
    .detail-inner {
      padding: 12px 1.5rem;
      display: flex; gap: 2rem; flex-wrap: wrap;
    }
    .detail-item strong {
      display: block; font-size: 11px;
      color: var(--navy); font-weight: 600;
      margin-bottom: 3px; text-transform: uppercase;
      letter-spacing: 0.05em;
    }
    .detail-item span { font-size: 12px; color: var(--muted); }

    /* Bouton transférer */
    .btn-transferer {
      padding: 7px 16px; border-radius: 5px;
      font-size: 12px; font-weight: 600;
      background: #0B1E3D; color: white;
      border: none; cursor: pointer;
      transition: background 0.2s;
      display: flex; align-items: center; gap: 6px;
    }
    .btn-transferer:hover { background: var(--navy3); }

    .btn-toggle-detail {
      padding: 5px 10px; border-radius: 5px;
      font-size: 11px; font-weight: 500;
      background: var(--cream); color: var(--muted);
      border: 1px solid var(--cream2); cursor: pointer;
      transition: all 0.15s;
    }
    .btn-toggle-detail:hover { background: var(--cream2); color: var(--navy); }

    .empty-state {
      padding: 3rem; text-align: center;
      color: var(--muted); font-size: 14px;
    }

    /* Alerte médicale allergies */
    .allergie-pill {
      display: inline-block;
      background: #FFF0F0; color: #B83232;
      border: 1px solid #E8C0C0;
      border-radius: 4px; padding: 2px 8px;
      font-size: 11px; font-weight: 600;
    }
 
  </style>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600&display=swap" rel="stylesheet">
</head>
<body>

<!-- ── Navbar ──────────────────────────────────────────────────────────── -->
<nav class="site-nav">
  <a class="nav-logo" href="dashboard-infirmier">
    <img src="${pageContext.request.contextPath}/img/logo.png" alt="DuoSanté" style="width:75px;height:75px;object-fit:contain;">
    <div style="display:flex;flex-direction:column;line-height:1;">
      <span style="font-size:11px;color:rgba(255,255,255,.45);letter-spacing:.13em;text-transform:uppercase;font-weight:300;">Clinique Médicale</span>
      <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:23px;font-weight:600;color:#fff;">Duo<span style="color:#E8C96A;">Santé</span></span>
    </div>
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.45);">
      <%= medecinNom %> · Assistant(e)
    </span>
    <a class="nav-cta" href="logout"
       style="background:rgba(255,255,255,0.1);color:white;border:1px solid rgba(255,255,255,0.15);">
      Déconnexion
    </a>
  </div>
</nav>

<div class="dash-layout">

  <!-- ── Sidebar ──────────────────────────────────────────────────────── -->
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
     
    </div>
    <div class="dash-user">
      <div class="dash-user-av"><%= initiales %></div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role">Assistant(e)</div>
      </div>
      <a class="dash-logout" href="logout" title="Déconnexion">↩</a>
    </div>
  </div>

  <!-- ── Contenu principal ────────────────────────────────────────────── -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Assistant(e)</div>
      <a href="dashboard-infirmier"
         style="font-size:12px;color:var(--muted);text-decoration:none;
                padding:6px 12px;border-radius:5px;border:1px solid var(--cream2);
                background:var(--white);">
        ↻ Actualiser
      </a>
    </div>

    <div class="dash-body">

      <!-- Flash messages -->
      <% if (flashOk != null) { %>
      <div style="display:flex;align-items:center;gap:10px;padding:10px 16px;
                  background:#E8F6F0;border:1px solid #A8D8C0;border-radius:8px;
                  margin-bottom:1rem;font-size:13px;color:#1E5A3A;">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
          <circle cx="7" cy="7" r="6" stroke="#1E7A5A" stroke-width="1.2"/>
          <path d="M4 7l2 2 4-4" stroke="#1E7A5A" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
        <%= flashOk %>
      </div>
      <% } %>
      <% if (flashErr != null) { %>
      <div style="display:flex;align-items:center;gap:10px;padding:10px 16px;
                  background:#FFF0F0;border:1px solid #E8A8A8;border-radius:8px;
                  margin-bottom:1rem;font-size:13px;color:#7A1E1E;">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
          <circle cx="7" cy="7" r="6" stroke="#C0504D" stroke-width="1.2"/>
          <path d="M7 4v3.5M7 9v.5" stroke="#C0504D" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
        <%= flashErr %>
      </div>
      <% } %>

      <!-- ── KPIs ────────────────────────────────────────────────────── -->
      <div class="kpi-grid">
        <div class="kpi">
          <div class="kpi-label">En attente aujourd'hui</div>
          <div class="kpi-val" style="<%= enAttenteAujourdhui > 0 ? "color:#B87A1E;" : "" %>">
            <%= enAttenteAujourdhui %>
          </div>
          <div class="kpi-trend <%= enAttenteAujourdhui > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteAujourdhui > 0 ? "↓ à préparer" : "✓ aucun" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Transférés au gastro</div>
          <div class="kpi-val" style="color:#1E7A5A;"><%= transferesAujourdhui %></div>
          <div class="kpi-trend trend-up">↑ aujourd'hui</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Total en attente</div>
          <div class="kpi-val"><%= enAttenteTotal %></div>
          <div class="kpi-trend <%= enAttenteTotal > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteTotal > 0 ? "↓ file globale" : "✓ à jour" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Passages ce mois</div>
          <div class="kpi-val"><%= totalMois %></div>
          <div class="kpi-trend trend-up">↑ total mensuel</div>
        </div>
      </div>

      <!-- ── Patients en attente ─────────────────────────────────────── -->
      <div class="dash-panel" id="attente">
        <div class="dpanel-head">
          <div class="dpanel-title">
            Patients à préparer pour examen
            <% if (!patientsEnAttente.isEmpty()) { %>
            <span class="status-pill s-amber" style="margin-left:8px;">
              <%= patientsEnAttente.size() %>
              patient<%= patientsEnAttente.size() > 1 ? "s" : "" %>
            </span>
            <% } %>
          </div>
          <a class="dpanel-action" href="dossiers">Tous les dossiers →</a>
        </div>

        <% if (patientsEnAttente.isEmpty()) { %>
        <div class="empty-state">
          <svg width="48" height="48" viewBox="0 0 48 48" fill="none"
               style="margin:0 auto 1rem;display:block;opacity:0.25;">
            <circle cx="24" cy="24" r="22" stroke="var(--muted)" stroke-width="2"/>
            <path d="M24 14v10l6 6" stroke="var(--muted)" stroke-width="2" stroke-linecap="round"/>
          </svg>
          Aucun patient en attente pour le moment.<br>
          <span style="font-size:12px;">La liste s'actualise à chaque arrivée.</span>
        </div>
        <% } else { %>
        <div class="dpanel-body" style="padding:0;">
          <table class="pt-table" style="width:100%;">
            <thead>
              <tr>
                <th style="width:36px;"></th>
                <th>Patient</th>
                <th>Téléphone</th>
                <th>Groupe</th>
                <th>Type d'examen</th>
                <th>Heure arrivée</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
            <% int idx = 0;
               for (Map<String,String> p : patientsEnAttente) {
                 String motifLower = p.get("motif").toLowerCase();
                 String exType = motifLower.contains("fibro") || motifLower.contains("fogd")
                                 ? "Fibroscopie (FOGD)"
                                 : motifLower.contains("colo")               ? "Coloscopie"
                                 : motifLower.contains("echo") || motifLower.contains("écho") ? "Échographie"
                                 : motifLower.contains("scan")               ? "Scanner"
                                 : motifLower.contains("biop")               ? "Biopsie"
                                 : p.get("motif");
                 String exCls  = (exType.toLowerCase().contains("fibro") || exType.toLowerCase().contains("fogd")) ? "et-fibro"
                               : exType.toLowerCase().contains("colo")  ? "et-colo" : "et-autre";
                 boolean hasAllergie = !"Aucune".equals(p.get("allergies"))
                                    && !p.get("allergies").isEmpty();
                 idx++;
            %>
            <!-- Ligne principale -->
            <tr>
              <td style="text-align:center;">
                <!-- Numéro d'ordre -->
                <span style="font-size:11px;font-weight:700;color:var(--muted);">
                  #<%= idx %>
                </span>
              </td>
              <td>
                <div style="display:flex;align-items:center;gap:8px;">
                  <span class="pt-av pt-av-b"><%= p.get("ini") %></span>
                  <div>
                    <a href="dossier-detail?id=<%= p.get("patientId") %>"
                       style="color:var(--navy);font-weight:500;text-decoration:none;
                              font-size:13px;">
                      <%= p.get("nom") %>
                    </a>
                    <% if (hasAllergie) { %>
                    <div style="margin-top:2px;">
                      <span class="allergie-pill">⚠ <%= p.get("allergies") %></span>
                    </div>
                    <% } %>
                  </div>
                </div>
              </td>
              <td style="color:var(--muted);font-size:12px;"><%= p.get("tel") %></td>
              <td>
                <% if (!"—".equals(p.get("groupe"))) { %>
                <span class="status-pill s-blue"><%= p.get("groupe") %></span>
                <% } else { %>
                <span style="color:var(--muted);">—</span>
                <% } %>
              </td>
              <td>
                <span class="examen-type-pill <%= exCls %>"><%= exType %></span>
              </td>
              <td style="font-weight:500;color:var(--navy);">
                <%= p.get("heure") %>
              </td>
              <td>
                <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;">
                  <!-- Voir dossier -->
                  <a class="btn-toggle-detail" href="dossier-detail?id=<%= p.get("patientId") %>">
                    📋 Dossier
                  </a>
                  <!-- Infos médicales dépliables -->
                  <button class="btn-toggle-detail"
                          onclick="toggleDetail('<%= p.get("saId") %>')">
                    ℹ Infos
                  </button>
                  <!-- Transférer au gastrologue -->
                  <form method="post" action="dashboard-infirmier" style="margin:0;"
                        onsubmit="return confirm('Transférer <%= p.get("nom").replace("'","\\'") %> au gastroentérologue ?')">
                    <input type="hidden" name="action" value="transferer_gastrologue">
                    <input type="hidden" name="sa_id"  value="<%= p.get("saId") %>">
                    <button type="submit" class="btn-transferer">
                      <svg width="12" height="12" viewBox="0 0 12 12" fill="none">
                        <path d="M2 6h8M7 3l3 3-3 3" stroke="white" stroke-width="1.4"
                              stroke-linecap="round" stroke-linejoin="round"/>
                      </svg>
                      Transférer au gastro
                    </button>
                  </form>
                </div>
              </td>
            </tr>

            <!-- Ligne dépliable : infos médicales ─────────────────── -->
            <tr class="detail-row" id="detail-<%= p.get("saId") %>"
                style="display:none;">
              <td colspan="7" style="padding:0;">
                <div class="detail-inner">
                  <div class="detail-item">
                    <strong>Motif complet</strong>
                    <span><%= p.get("motif") %></span>
                  </div>
                  <div class="detail-item">
                    <strong>Groupe sanguin</strong>
                    <span><%= p.get("groupe") %></span>
                  </div>
                  <div class="detail-item">
                    <strong>Allergies</strong>
                    <span>
                      <% if (hasAllergie) { %>
                      <span class="allergie-pill">⚠ <%= p.get("allergies") %></span>
                      <% } else { %>Aucune<% } %>
                    </span>
                  </div>
                  <div class="detail-item">
                    <strong>Antécédents</strong>
                    <span><%= p.get("antecedents") %></span>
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

      <!-- Légende types d'examens -->
      <div style="display:flex;gap:10px;margin-top:0.75rem;flex-wrap:wrap;align-items:center;">
       
        <span style="font-size:11px;color:var(--muted);margin-left:1rem;">
          · Cliquez sur "Infos" pour afficher les données médicales du patient
        </span>
      </div>

    </div><!-- /.dash-body -->
  </div><!-- /.dash-main -->
</div><!-- /.dash-layout -->

<script>
function toggleDetail(saId) {
  const row = document.getElementById('detail-' + saId);
  if (!row) return;
  row.style.display = row.style.display === 'none' ? 'table-row' : 'none';
}
</script>

</body>
</html>
