<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String medecinRole = (String) session.getAttribute("medecinRole");
    String initiales   = (String) request.getAttribute("initiales");
    String roleFr      = (String) request.getAttribute("roleFr");
    String dashLink    = (String) request.getAttribute("dashLink");
    String filtre      = (String) request.getAttribute("filtre");
    String q           = (String) request.getAttribute("q");
    String statTotal   = (String) request.getAttribute("statTotal");
    String statNouv    = (String) request.getAttribute("statNouv");
    boolean peutModifier = Boolean.TRUE.equals(request.getAttribute("peutModifier"));

    if (filtre == null) filtre = "tous";
    if (q      == null) q      = "";

    String flashOk  = (String) request.getAttribute("flashOk");
    String flashErr = (String) request.getAttribute("flashErr");

    @SuppressWarnings("unchecked")
    List<Map<String,String>> patients = (List<Map<String,String>>) request.getAttribute("patients");
    if (patients == null) patients = new ArrayList<>();

    // Couleur accent selon le rôle
    String accentColor = "dentiste".equals(medecinRole) ? "#2E7DB8" : "var(--navy)";
    String accentLight = "dentiste".equals(medecinRole) ? "#E3F2FD"  : "var(--cream)";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté — Dossiers médicaux</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="Style.css">
  <style>
    .dash-main { overflow-y: auto; display: flex; flex-direction: column; }
    .dossiers-page { padding: 0; flex: 1; display: flex; flex-direction: column; min-height: 0; }

    /* ── Topbar ─────────────────────────────────────────────────────── */
    .dos-topbar { background: var(--white); border-bottom: 1px solid var(--cream2); padding: 0 1.5rem; height: 60px; display: flex; align-items: center; justify-content: space-between; flex-shrink: 0; }
    .dos-topbar-title { font-family: var(--font-head); font-size: 20px; font-weight: 600; color: var(--navy); }
    .dos-topbar-right { display: flex; align-items: center; gap: 10px; }
    .dos-search-box { display: flex; align-items: center; gap: 8px; background: var(--cream); border: 1px solid var(--cream2); border-radius: 6px; padding: 8px 14px; width: 260px; }
    .dos-search-box input { border: none; background: transparent; font-size: 13px; color: var(--navy); font-family: var(--font-body); outline: none; width: 100%; }
    .btn-nouveau { background: var(--navy); color: var(--white); padding: 8px 18px; border-radius: 6px; font-size: 13px; font-weight: 500; border: none; cursor: pointer; display: flex; align-items: center; gap: 6px; transition: background .2s; text-decoration: none; }
    .btn-nouveau:hover { background: var(--navy3); }

    /* ── Filtres ─────────────────────────────────────────────────────── */
    .dos-filters-bar { background: var(--white); border-bottom: 1px solid var(--cream2); padding: 0 1.5rem; height: 44px; display: flex; align-items: center; gap: 6px; flex-shrink: 0; }
    .dfilter { padding: 4px 14px; border-radius: 20px; font-size: 12px; cursor: pointer; border: 1px solid var(--cream2); color: var(--muted); background: transparent; transition: all .2s; text-decoration: none; display: inline-block; }
    .dfilter.active { background: var(--navy); color: var(--white); border-color: var(--navy); }

    /* ── Stats ───────────────────────────────────────────────────────── */
    .dos-stats-row { display: grid; grid-template-columns: 1fr 1fr; border-bottom: 1px solid var(--cream2); background: var(--white); flex-shrink: 0; }
    .dos-stat-cell { padding: 14px 1.5rem; border-right: 1px solid var(--cream2); }
    .dos-stat-cell:last-child { border-right: none; }
    .dsc-label { font-size: 10px; color: var(--muted); text-transform: uppercase; letter-spacing: .07em; margin-bottom: 4px; }
    .dsc-val { font-family: var(--font-head); font-size: 22px; font-weight: 700; color: var(--navy); }

    /* ── Table ───────────────────────────────────────────────────────── */
    .dos-table-wrap { flex: 1; overflow-y: auto; background: var(--white); }
    .dos-table { width: 100%; border-collapse: collapse; }
    .dos-table thead th { padding: 10px 1.25rem; text-align: left; font-size: 10px; font-weight: 600; color: var(--muted); text-transform: uppercase; letter-spacing: .07em; background: var(--cream); border-bottom: 1px solid var(--cream2); position: sticky; top: 0; z-index: 1; }
    .dos-table tbody tr { border-bottom: 1px solid var(--cream2); cursor: pointer; transition: background .15s; }
    .dos-table tbody tr:hover { background: var(--cream); }
    .dos-table tbody td { padding: 13px 1.25rem; font-size: 13px; color: var(--navy); vertical-align: middle; }
    .dos-patient-cell { display: flex; align-items: center; gap: 10px; }
    .dos-av { width: 34px; height: 34px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; flex-shrink: 0; }
    .av-b { background: #E8F0FB; color: #0B1E3D; } .av-g { background: #E8F6F0; color: #1E5A3A; }
    .av-a { background: #FBF0E8; color: #5A2A0B; } .av-p { background: #F0E8FB; color: #3A1E5A; }
    .av-t { background: #E1F5EE; color: #085041; }
    .dos-pt-name { font-size: 13px; font-weight: 500; color: var(--navy); }
    .dos-pt-id   { font-size: 11px; color: var(--muted); margin-top: 1px; }
    .dos-td-muted { color: var(--muted); }

    /* ── Badge service ───────────────────────────────────────────────── */
    .svc-badge-g { background: #FBF0D4; color: #7A5010; padding: 2px 8px; border-radius: 10px; font-size: 10px; font-weight: 500; }
    .svc-badge-d { background: #E3F2FD; color: #1565C0; padding: 2px 8px; border-radius: 10px; font-size: 10px; font-weight: 500; }

    /* ── Pagination ──────────────────────────────────────────────────── */
    .dos-pagination { background: var(--white); border-top: 1px solid var(--cream2); padding: 12px 1.5rem; display: flex; align-items: center; justify-content: space-between; flex-shrink: 0; }

    /* ── Actions menu ────────────────────────────────────────────────── */
    .action-menu-wrap { position: relative; display: inline-block; }
    .btn-three-dots { background: transparent; border: 1px solid var(--cream2); border-radius: 6px; width: 28px; height: 28px; font-size: 16px; color: var(--muted); cursor: pointer; display: flex; align-items: center; justify-content: center; transition: all .15s; }
    .btn-three-dots:hover { background: var(--cream); border-color: var(--muted); }
    .action-dropdown { display: none; position: absolute; right: 0; top: 32px; background: var(--white); border: 1px solid var(--cream2); border-radius: 8px; box-shadow: 0 8px 24px rgba(11,30,61,.12); min-width: 170px; z-index: 100; overflow: hidden; }
    .action-dropdown.open { display: block; }
    .action-dropdown a { display: flex; align-items: center; gap: 8px; padding: 9px 14px; font-size: 12px; color: var(--navy); text-decoration: none; transition: background .15s; }
    .action-dropdown a:hover { background: var(--cream); }
    .action-dropdown a.danger { color: var(--red); }
    .action-dropdown .sep { height: 1px; background: var(--cream2); margin: 4px 0; }

    /* ── Flash alerts ────────────────────────────────────────────────── */
    .alert-ok  { padding: 10px 16px; background: #E8F6EE; border: 1px solid #A8D4BC; border-radius: 7px; color: #1E5A3A; font-size: 13px; margin: 10px 1.5rem; }
    .alert-err { padding: 10px 16px; background: #FFF0F0; border: 1px solid #E8A8A8; border-radius: 7px; color: #7A1E1E; font-size: 13px; margin: 10px 1.5rem; }

    /* ── Modal ───────────────────────────────────────────────────────── */
    .modal-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.38); z-index: 200; align-items: center; justify-content: center; }
    .modal-overlay.open { display: flex; }
    .modal-box { background: var(--white); border-radius: 12px; width: 100%; max-width: 560px; max-height: 90vh; overflow-y: auto; box-shadow: 0 20px 60px rgba(11,30,61,.2); animation: min .22s ease; }
    @keyframes min { from { opacity: 0; transform: translateY(16px); } to { opacity: 1; transform: translateY(0); } }
    .modal-head { padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--cream2); display: flex; align-items: center; justify-content: space-between; position: sticky; top: 0; background: var(--white); z-index: 1; }
    .modal-title { font-family: var(--font-head); font-size: 17px; font-weight: 600; color: var(--navy); }
    .modal-close { width: 28px; height: 28px; border-radius: 6px; background: var(--cream); border: none; font-size: 16px; color: var(--muted); cursor: pointer; }
    .modal-body { padding: 1.5rem; display: flex; flex-direction: column; gap: 14px; }
    .modal-section { font-size: 10px; text-transform: uppercase; letter-spacing: .1em; color: var(--gold); font-weight: 600; padding-bottom: 4px; border-bottom: 1px solid var(--cream2); margin-top: 4px; }
    .modal-footer { padding: 1rem 1.5rem; border-top: 1px solid var(--cream2); display: flex; align-items: center; justify-content: flex-end; gap: 10px; position: sticky; bottom: 0; background: var(--white); }
    .form-row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
    .fg { display: flex; flex-direction: column; gap: 5px; }
    .fg label { font-size: 11px; font-weight: 500; color: var(--muted); text-transform: uppercase; letter-spacing: .06em; }
    .fg input, .fg select, .fg textarea { width: 100%; padding: 9px 12px; border: 1px solid var(--cream2); border-radius: 7px; font-size: 13px; color: var(--navy); font-family: var(--font-body); outline: none; box-sizing: border-box; transition: border-color .15s; }
    .fg input:focus, .fg select:focus, .fg textarea:focus { border-color: var(--navy); }
    .fg textarea { resize: vertical; line-height: 1.6; }
    .btn-cancel { padding: 9px 18px; border-radius: 6px; border: 1px solid var(--cream2); background: var(--white); font-size: 13px; color: var(--muted); cursor: pointer; font-family: var(--font-body); }
    .btn-creer  { padding: 9px 22px; border-radius: 6px; border: none; background: var(--navy); color: var(--white); font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font-body); }
    .btn-creer:hover { background: var(--navy3); }

    /* ── Vide state ──────────────────────────────────────────────────── */
    .empty-state { padding: 3rem; text-align: center; color: var(--muted); font-size: 13px; }
    .empty-state-icon { font-size: 36px; margin-bottom: 10px; }
  </style>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600&display=swap" rel="stylesheet">
</head>
<body>

<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">

    <img src="${pageContext.request.contextPath}/img/logo.png" alt="DuoSanté" style="width:75px;height:75px;object-fit:contain;">
    <div style="display:flex;flex-direction:column;line-height:1;">
      <span style="font-size:11px;color:rgba(255,255,255,.45);letter-spacing:.13em;text-transform:uppercase;font-weight:300;">Clinique Médicale</span>
      <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:23px;font-weight:600;color:#fff;">Duo<span style="color:#E8C96A;">Santé</span></span>
    </div>
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.45);">
      <%= "gastrologue".equals(medecinRole) ? "Dr." : "dentiste".equals(medecinRole) ? "Dr." : "" %>
      <%= medecinNom %>
    </span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,0.1);color:white;">Déconnexion</a>
  </div>
</nav>

<div class="dash-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Navigation</div>
     <a class="dash-nav-item" href="<%= dashLink != null ? dashLink : "#" %>">
  <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
    <rect x="1" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.8"/>
    <rect x="8.5" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/>
    <rect x="1" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/>
    <rect x="8.5" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/>
  </svg>
  Tableau de bord
</a>
      <a class="dash-nav-item active" href="dossiers">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <rect x="1" y="1" width="13" height="13" rx="2" stroke="currentColor" stroke-width="1.2"/>
          <path d="M4 5h7M4 8h5M4 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Dossiers patients
      </a>
    </div>
    <div class="dash-user">
      <div class="dash-user-av"
           style="<%= "dentiste".equals(medecinRole) ? "background:rgba(46,125,184,0.2);color:#7EC8F0;" : "" %>">
        <%= initiales %>
      </div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role"><%= roleFr != null ? roleFr : "" %></div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="dash-main">
    <div class="dossiers-page">

      <!-- Topbar -->
      <div class="dos-topbar">
        <div class="dos-topbar-title">Dossiers médicaux</div>
        <div class="dos-topbar-right">
          <form method="get" action="dossiers" style="display:flex;">
            <input type="hidden" name="filtre" value="<%= filtre %>">
            <div class="dos-search-box">
              <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
                <circle cx="5.5" cy="5.5" r="4" stroke="#6B7A8D" stroke-width="1.3"/>
                <path d="M9 9l3.5 3.5" stroke="#6B7A8D" stroke-width="1.3" stroke-linecap="round"/>
              </svg>
              <input type="text" name="q" value="<%= q %>" placeholder="Nom, téléphone...">
            </div>
          </form>
          <% if (peutModifier) { %>
          <button class="btn-nouveau" onclick="openNewModal()">
            <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
              <path d="M6.5 1v11M1 6.5h11" stroke="white" stroke-width="1.8" stroke-linecap="round"/>
            </svg>
            Nouveau dossier
          </button>
          <% } %>
        </div>
      </div>

      <!-- Filtres -->
      <div class="dos-filters-bar">
        <a class="dfilter <%= "tous".equals(filtre) ? "active" : "" %>" href="dossiers?filtre=tous">Tous</a>
        <a class="dfilter <%= "consultation".equals(filtre) ? "active" : "" %>" href="dossiers?filtre=consultation">Avec consultations</a>
      </div>

      <!-- Flash -->
      <% if (flashOk  != null) { %><div class="alert-ok">✓ <%= flashOk %></div><% } %>
      <% if (flashErr != null) { %><div class="alert-err">✗ <%= flashErr %></div><% } %>

      <!-- Stats -->
      <div class="dos-stats-row">
        <div class="dos-stat-cell">
          <div class="dsc-label">Total dossiers</div>
          <div class="dsc-val"><%= statTotal != null ? statTotal : "0" %></div>
        </div>
        <div class="dos-stat-cell">
          <div class="dsc-label">Nouveaux ce mois</div>
          <div class="dsc-val"><%= statNouv != null ? statNouv : "0" %></div>
        </div>
      </div>

      <!-- Table -->
      <div class="dos-table-wrap">
        <table class="dos-table">
          <thead>
            <tr>
              <th>Patient</th>
              <th>Naissance</th>
              <th>Téléphone</th>
              <th>Dernier diagnostic</th>
              <th>Créé le</th>
              <th style="width:50px;"></th>
            </tr>
          </thead>
          <tbody>
            <% if (patients.isEmpty()) { %>
            <tr>
              <td colspan="6">
                <div class="empty-state">
                  <div class="empty-state-icon">📂</div>
                  Aucun dossier trouvé<% if (!q.isEmpty()) { %> pour « <%= q %> »<% } %>
                </div>
              </td>
            </tr>
            <% } %>
            <%
              String[] avCls = {"av-b","av-g","av-a","av-p","av-t"};
              for (Map<String,String> p : patients) {
                int idNum = 0;
                try { idNum = Integer.parseInt(p.get("id")); } catch(Exception ignored) {}
                String avCl = avCls[idNum % avCls.length];
            %>
            <tr onclick="window.location='dossier-detail?id=<%= p.get("id") %>'">
              <td>
                <div class="dos-patient-cell">
                  <div class="dos-av <%= avCl %>"><%= p.get("ini") %></div>
                  <div>
                    <div class="dos-pt-name"><%= p.get("nom") %></div>
                    <div class="dos-pt-id">#<%= p.get("id") %></div>
                  </div>
                </div>
              </td>
              <td class="dos-td-muted"><%= p.get("ddn") != null ? p.get("ddn") : "—" %></td>
              <td class="dos-td-muted"><%= p.get("tel") != null ? p.get("tel") : "—" %></td>
              <td style="max-width:200px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
                <%= p.get("diag") != null ? p.get("diag") : "—" %>
              </td>
              <td class="dos-td-muted"><%= p.get("date") != null ? p.get("date") : "—" %></td>
              <td onclick="event.stopPropagation()">
                <div class="action-menu-wrap">
                  <button class="btn-three-dots" onclick="toggleMenu(this,event)">⋯</button>
                  <div class="action-dropdown">

                    <!-- Ouvrir : tout le monde -->
                    <a href="dossier-detail?id=<%= p.get("id") %>">
                      <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                        <circle cx="6.5" cy="6.5" r="5.5" stroke="currentColor" stroke-width="1.2"/>
                        <path d="M4.5 6.5h4M6.5 4.5v4" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
                      </svg>
                      Ouvrir le dossier
                    </a>

                    <!-- Modifier : secrétaire uniquement -->
                    <% if (peutModifier) { %>
                    <div class="sep"></div>
                    <a href="#"
                       data-id="<%= p.get("id") %>"
                       data-nom="<%= p.get("nom_seul") != null ? p.get("nom_seul") : "" %>"
                       data-prenom="<%= p.get("prenom_seul") != null ? p.get("prenom_seul") : "" %>"
                       data-sexe="<%= p.get("sexe") != null ? p.get("sexe") : "M" %>"
                       data-ddn="<%= p.get("ddn") != null ? p.get("ddn") : "" %>"
                       data-tel="<%= p.get("tel") != null ? p.get("tel") : "" %>"
                       data-adresse="<%= p.get("adresse") != null ? p.get("adresse") : "" %>"
                       data-groupe="<%= p.get("groupe") != null ? p.get("groupe") : "" %>"
                       data-allergies="<%= p.get("allergies") != null ? p.get("allergies") : "" %>"
                       data-antecedents="<%= p.get("antecedents") != null ? p.get("antecedents") : "" %>"
                       onclick="openEditModal(this); event.stopPropagation(); return false;">
                      <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                        <path d="M1 12l2-.5L11 3a1 1 0 00-1.5-1.5L1.5 10 1 12z" stroke="currentColor" stroke-width="1.2"/>
                      </svg>
                      Modifier
                    </a>
                    <% } %>

                  </div>
                </div>
              </td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>

      <!-- Pagination info -->
      <div class="dos-pagination">
        <div style="font-size:12px;color:var(--muted);">
          <%= patients.size() %> dossier<%= patients.size() > 1 ? "s" : "" %> affiché<%= patients.size() > 1 ? "s" : "" %>
          <% if (statTotal != null) { %> sur <%= statTotal %> au total<% } %>
        </div>
        <% if (!q.isEmpty()) { %>
        <a href="dossiers" style="font-size:12px;color:var(--muted);text-decoration:none;">✕ Effacer la recherche</a>
        <% } %>
      </div>

    </div><!-- /dossiers-page -->
  </div><!-- /dash-main -->
</div><!-- /dash-layout -->


<!-- ═══════════════════════════════════════════════════════════════════════
     MODAL CRÉER / MODIFIER DOSSIER  (visible secrétaire uniquement)
════════════════════════════════════════════════════════════════════════ -->
<% if (peutModifier) { %>
<div class="modal-overlay" id="modal-overlay" onclick="closeModalOutside(event)">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title" id="modal-title-txt">Créer un nouveau dossier patient</div>
      <button class="modal-close" onclick="closeModal()">✕</button>
    </div>

    <form method="post" action="dossiers" id="modal-form">
      <input type="hidden" name="patientId" id="modal-patient-id" value="">

      <div class="modal-body">

        <div class="modal-section">Identité du patient</div>

        <div class="form-row2">
          <div class="fg">
            <label>Nom *</label>
            <input type="text" name="nom" id="f-nom" placeholder="Nom de famille" required>
          </div>
          <div class="fg">
            <label>Prénom *</label>
            <input type="text" name="prenom" id="f-prenom" placeholder="Prénom" required>
          </div>
        </div>

        <div class="form-row2">
          <div class="fg">
            <label>Date de naissance</label>
            <input type="date" name="ddn" id="f-ddn">
          </div>
          <div class="fg">
            <label>Sexe</label>
            <select name="sexe" id="f-sexe">
              <option value="M">Masculin</option>
              <option value="F">Féminin</option>
            </select>
          </div>
        </div>

        <div class="form-row2">
          <div class="fg">
            <label>Téléphone</label>
            <input type="text" name="telephone" id="f-tel" placeholder="0X XX XX XX XX">
          </div>
          <div class="fg">
            <label>Adresse</label>
            <input type="text" name="adresse" id="f-adresse" placeholder="Ville, commune...">
          </div>
        </div>

        <div class="modal-section">Informations médicales</div>

        <div class="form-row2">
          <div class="fg">
            <label>Groupe sanguin</label>
            <select name="groupe" id="f-groupe">
              <option value="">— Inconnu —</option>
              <option value="A+">A+</option>  <option value="A-">A-</option>
              <option value="B+">B+</option>  <option value="B-">B-</option>
              <option value="AB+">AB+</option><option value="AB-">AB-</option>
              <option value="O+">O+</option>  <option value="O-">O-</option>
            </select>
          </div>
          <div class="fg">
            <label>Allergies connues</label>
            <input type="text" name="allergies" id="f-allergies" placeholder="Ex : pénicilline, latex...">
          </div>
        </div>

        <div class="fg">
          <label>Antécédents médicaux</label>
          <textarea name="antecedents" id="f-antecedents" rows="3"
            placeholder="Antécédents médicaux, chirurgicaux, familiaux..."></textarea>
        </div>

      </div><!-- /modal-body -->

      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal()">Annuler</button>
        <button type="submit" class="btn-creer" id="btn-submit-txt">Créer le dossier →</button>
      </div>
    </form>
  </div>
</div>
<% } %>


<script>
/* ── Modal helpers ───────────────────────────────────────────── */
function openModal()  { document.getElementById('modal-overlay').classList.add('open'); }
function closeModal() { document.getElementById('modal-overlay').classList.remove('open'); }
function closeModalOutside(e) {
  if (e.target === document.getElementById('modal-overlay')) closeModal();
}

function openNewModal() {
  document.getElementById('modal-patient-id').value = '';
  document.getElementById('modal-form').reset();
  document.getElementById('modal-title-txt').textContent = 'Créer un nouveau dossier patient';
  document.getElementById('btn-submit-txt').textContent  = 'Créer le dossier →';
  openModal();
}

function openEditModal(el) {
  var d = el.dataset;
  document.getElementById('modal-patient-id').value = d.id;
  document.getElementById('f-nom').value        = d.nom        || '';
  document.getElementById('f-prenom').value     = d.prenom     || '';
  document.getElementById('f-sexe').value       = d.sexe       || 'M';
  document.getElementById('f-ddn').value        = (d.ddn  && d.ddn  !== '—') ? d.ddn  : '';
  document.getElementById('f-tel').value        = (d.tel  && d.tel  !== '—') ? d.tel  : '';
  document.getElementById('f-adresse').value    = d.adresse    || '';
  document.getElementById('f-groupe').value     = d.groupe     || '';
  document.getElementById('f-allergies').value  = d.allergies  || '';
  document.getElementById('f-antecedents').value= d.antecedents|| '';
  document.getElementById('modal-title-txt').textContent = 'Modifier le dossier patient';
  document.getElementById('btn-submit-txt').textContent  = 'Enregistrer les modifications →';
  openModal();
}

/* ── Action dropdown ─────────────────────────────────────────── */
function toggleMenu(btn, event) {
  event.stopPropagation();
  document.querySelectorAll('.action-dropdown.open').forEach(function(d) {
    if (d !== btn.nextElementSibling) d.classList.remove('open');
  });
  btn.nextElementSibling.classList.toggle('open');
}
document.addEventListener('click', function() {
  document.querySelectorAll('.action-dropdown.open')
          .forEach(function(d) { d.classList.remove('open'); });
});

/* ── Fermer modal auto après succès ──────────────────────────── */
<% if (flashOk != null) { %>
window.addEventListener('load', function() { closeModal && closeModal(); });
<% } %>
</script>

</body>
</html>
