<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String initiales   = (String) request.getAttribute("initiales");

    int totalAujourdhui    = (Integer) request.getAttribute("totalAujourdhui");
    int enAttenteGastro    = (Integer) request.getAttribute("enAttenteGastro");
    int enAttenteDentiste  = (Integer) request.getAttribute("enAttenteDentiste");
    int enAttenteInfirmier = (Integer) request.getAttribute("enAttenteInfirmier");
    int terminesJour       = (Integer) request.getAttribute("terminesJour");

    String flashOk  = (String) request.getAttribute("flashOk");
    String flashErr = (String) request.getAttribute("flashErr");

    List<Map<String,String>> salleAttente  = (List<Map<String,String>>) request.getAttribute("salleAttente");
    List<Map<String,String>> searchResults = (List<Map<String,String>>) request.getAttribute("searchResults");
    String searchQ = (String) request.getAttribute("searchQ");
    if (salleAttente  == null) salleAttente  = new ArrayList<>();
    if (searchResults == null) searchResults = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté – Secrétaire Médicale</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    /* ── Cartes résultat recherche ──────────────────────── */
    .search-result-card {
      background: var(--white);
      border: 1px solid var(--cream2);
      border-radius: 8px;
      padding: 1rem 1.25rem;
      display: flex;
      align-items: center;
      gap: 12px;
      margin-bottom: 8px;
      transition: box-shadow 0.2s;
    }
    .search-result-card:hover { box-shadow: 0 4px 14px rgba(11,30,61,0.08); }

    .send-av {
      width: 42px; height: 42px;
      border-radius: 50%;
      background: #E8F0FB;
      color: #0B1E3D;
      display: flex; align-items: center; justify-content: center;
      font-weight: 700; font-size: 14px;
      flex-shrink: 0;
    }
    .send-info { flex: 1; min-width: 0; }
    .send-name { font-weight: 500; color: var(--navy); font-size: 14px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .send-tel  { font-size: 12px; color: var(--muted); margin-top: 2px; }
    .send-actions { display: flex; gap: 6px; flex-wrap: wrap; align-items: center; }

    /* Boutons d'envoi */
    .btn-env {
      padding: 6px 13px;
      border-radius: 5px;
      font-size: 12px;
      font-weight: 500;
      border: none;
      cursor: pointer;
      white-space: nowrap;
      transition: opacity 0.2s;
    }
    .btn-env:hover { opacity: 0.85; }
    .btn-env-gastro   { background: #0B1E3D; color: white; }
    .btn-env-dentiste { background: #1a5fa8; color: white; }
    .btn-env-inf      { background: #1E7A5A; color: white; }

    /* Badges destination */
    .dest-badge {
      padding: 3px 10px;
      border-radius: 4px;
      font-size: 11px;
      font-weight: 600;
    }
    .dest-gastro   { background: #EEF3FB; color: #0B3D91; }
    .dest-dentiste { background: #E8F0FC; color: #1a5fa8; }
    .dest-inf      { background: #E8F6F0; color: #1E5A3A; }

    /* Modale */
    .modal-overlay {
      display: none; position: fixed; inset: 0;
      background: rgba(0,0,0,0.35); z-index: 200;
      align-items: center; justify-content: center;
    }
    .modal-overlay.open { display: flex; }
    .modal-box {
      background: var(--white); border-radius: 12px;
      width: 100%; max-width: 460px;
      box-shadow: 0 20px 60px rgba(11,30,61,0.18);
      overflow: hidden;
      animation: modal-in 0.2s ease;
    }
    @keyframes modal-in {
      from { opacity: 0; transform: translateY(14px); }
      to   { opacity: 1; transform: translateY(0); }
    }
    .modal-head {
      padding: 1.25rem 1.5rem;
      border-bottom: 1px solid var(--cream2);
      display: flex; align-items: center; justify-content: space-between;
    }
    .modal-title { font-family: var(--font-head); font-size: 16px; font-weight: 600; color: var(--navy); }
    .modal-close {
      width: 28px; height: 28px; border-radius: 6px;
      background: var(--cream); border: none; font-size: 16px;
      color: var(--muted); cursor: pointer;
    }
    .modal-body   { padding: 1.5rem; display: flex; flex-direction: column; gap: 12px; }
    .modal-footer {
      padding: 1rem 1.5rem;
      border-top: 1px solid var(--cream2);
      display: flex; gap: 10px; justify-content: flex-end;
    }
    .btn-cancel {
      padding: 8px 16px; border-radius: 6px;
      border: 1px solid var(--cream2); background: var(--white);
      font-size: 13px; color: var(--muted);
      cursor: pointer; font-family: var(--font-body);
    }
    .modal-dest-info {
      padding: 10px 14px; border-radius: 6px; font-size: 13px;
    }
    .modal-box { background:var(--white);border-radius:12px;width:100%;max-width:560px;max-height:90vh;overflow-y:auto;box-shadow:0 20px 60px rgba(11,30,61,.2); }
.modal-head { padding:1.25rem 1.5rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between; }
.modal-title { font-family:var(--font-head);font-size:17px;font-weight:600;color:var(--navy); }
.modal-close { width:28px;height:28px;border-radius:6px;background:var(--cream);border:none;font-size:16px;color:var(--muted);cursor:pointer; }
.modal-body { padding:1.5rem;display:flex;flex-direction:column;gap:14px; }
.modal-section { font-size:10px;text-transform:uppercase;letter-spacing:.1em;color:var(--gold);font-weight:600;padding-bottom:4px;border-bottom:1px solid var(--cream2);margin-top:4px; }
.modal-footer { padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;align-items:center;justify-content:flex-end;gap:10px; }
.form-row2 { display:grid;grid-template-columns:1fr 1fr;gap:14px; }
.fg { display:flex;flex-direction:column;gap:5px; }
.fg label { font-size:11px;font-weight:500;color:var(--muted);text-transform:uppercase;letter-spacing:.06em; }
.fg input,.fg select,.fg textarea { width:100%;padding:9px 12px;border:1px solid var(--cream2);border-radius:7px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;box-sizing:border-box; }
.fg input:focus,.fg select:focus,.fg textarea:focus { border-color:var(--navy); }
.fg textarea { resize:vertical;line-height:1.6; }
  </style>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600&display=swap" rel="stylesheet">
</head>
<body>

<!-- ── Navbar ──────────────────────────────────────────────────────────── -->
<nav class="site-nav">
  <a class="nav-logo" href="dashboard-secretaire">
    <img src="${pageContext.request.contextPath}/img/logo.png" alt="DuoSanté" style="width:75px;height:75px;object-fit:contain;">
    <div style="display:flex;flex-direction:column;line-height:1;">
      <span style="font-size:11px;color:rgba(255,255,255,.45);letter-spacing:.13em;text-transform:uppercase;font-weight:300;">Clinique Médicale</span>
      <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:23px;font-weight:600;color:#fff;">Duo<span style="color:#E8C96A;">Santé</span></span>
    </div>
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.45);">
      <%= medecinNom %> · Secrétaire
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
      <a class="dash-nav-item active" href="dashboard-secretaire">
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
        <div class="dash-user-role">Secrétaire Médicale</div>
      </div>
      <a class="dash-logout" href="logout" title="Déconnexion">↩</a>
    </div>
  </div>

  <!-- ── Contenu principal ────────────────────────────────────────────── -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Secrétaire Médicale</div>
      <div style="font-size:12px;color:var(--muted);">
        <%
          java.time.LocalDate today = java.time.LocalDate.now();
          java.time.format.DateTimeFormatter fmt =
            java.time.format.DateTimeFormatter.ofPattern("EEEE dd MMMM yyyy",
              java.util.Locale.FRENCH);
        %>
        <%= today.format(fmt).substring(0,1).toUpperCase() + today.format(fmt).substring(1) %>
      </div>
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
          <div class="kpi-label">Total aujourd'hui</div>
          <div class="kpi-val"><%= totalAujourdhui %></div>
          <div class="kpi-trend trend-up">↑ passages enregistrés</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Attente Gastro</div>
          <div class="kpi-val" style="color:#0B3D91;"><%= enAttenteGastro %></div>
          <div class="kpi-trend <%= enAttenteGastro > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteGastro > 0 ? "↓ en attente" : "✓ aucun" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Attente Dentiste</div>
          <div class="kpi-val" style="color:#1a5fa8;"><%= enAttenteDentiste %></div>
          <div class="kpi-trend <%= enAttenteDentiste > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteDentiste > 0 ? "↓ en attente" : "✓ aucun" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Attente Infirmier</div>
          <div class="kpi-val" style="color:#1E7A5A;"><%= enAttenteInfirmier %></div>
          <div class="kpi-trend <%= enAttenteInfirmier > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteInfirmier > 0 ? "↓ en attente" : "✓ aucun" %>
          </div>
        </div>
      </div>

      <!-- ── Recherche + Envoi ──────────────────────────────────────── -->
      <div class="dash-panel" style="margin-bottom:1.25rem;">
        <div class="dpanel-head">
          <div class="dpanel-title">Enregistrer l'arrivée d'un patient</div>
        </div>
        <div class="dpanel-body">

          <form method="get" action="dashboard-secretaire"
                style="display:flex;gap:10px;margin-bottom:1rem;flex-wrap:wrap;">
            <input type="text" name="search" class="form-input"
                   placeholder="Rechercher par nom, prénom ou téléphone…"
                   value="<%= searchQ != null ? searchQ : "" %>"
                   style="flex:1;min-width:220px;">
            <button type="submit" class="btn-gold" style="padding:10px 20px;font-size:13px;">
              🔍 Rechercher
            </button>
           <button type="button" onclick="openNewModal()" class="btn-gold"
        style="padding:10px 20px;font-size:13px;background:var(--navy);
               color:white;border:none;border-radius:4px;cursor:pointer;">
  + Nouveau dossier
</button>
          </form>

          <!-- Résultats de recherche -->
          <% if (searchQ != null && !searchQ.isBlank()) { %>
            <% if (searchResults.isEmpty()) { %>
            <div style="color:var(--muted);font-size:13px;padding:1.25rem;
                        background:var(--cream);border-radius:8px;text-align:center;">
              Aucun patient trouvé pour "<%= searchQ %>".
              <a href="dossiers" style="color:var(--gold);font-weight:500;margin-left:6px;">
                Créer un nouveau dossier →
              </a>
            </div>
            <% } else { %>
            <div style="font-size:12px;color:var(--muted);margin-bottom:10px;">
              <%= searchResults.size() %> patient(s) trouvé(s) pour
              "<strong><%= searchQ %></strong>"
            </div>
            <% for (Map<String,String> sr : searchResults) { %>
            <div class="search-result-card">
              <div class="send-av"><%= sr.get("ini") %></div>
              <div class="send-info">
                <div class="send-name"><%= sr.get("nom") %></div>
                <div class="send-tel">
                  📞 <%= sr.get("tel") %> &nbsp;·&nbsp;
                  🩸 <%= sr.get("groupe") %> &nbsp;·&nbsp;
                  ⚠ <%= sr.get("allergie") %>
                </div>
              </div>
              <div class="send-actions">
                <!-- Bouton Gastro -->
                <button class="btn-env btn-env-gastro"
                  onclick="openEnvoi('<%= sr.get("id") %>',
                           '<%= sr.get("nom").replace("'","\\'") %>',
                           'gastrologue')">
                  🔵 Gastro
                </button>
                <!-- Bouton Dentiste -->
                <button class="btn-env btn-env-dentiste"
                  onclick="openEnvoi('<%= sr.get("id") %>',
                           '<%= sr.get("nom").replace("'","\\'") %>',
                           'dentiste')">
                  🦷 Dentiste
                </button>
                <!-- Bouton Infirmier -->
                <button class="btn-env btn-env-inf"
                  onclick="openEnvoi('<%= sr.get("id") %>',
                           '<%= sr.get("nom").replace("'","\\'") %>',
                           'infirmier')">
                  💉 Assistant
                </button>
                <!-- Dossier -->
                <a href="dossier-detail?id=<%= sr.get("id") %>"
                   class="btn-detail" style="padding:6px 12px;">Dossier</a>
              </div>
            </div>
            <% } %>
            <% } %>
          <% } else { %>
          <div style="font-size:13px;color:var(--muted);
                      padding:1rem;background:var(--cream);border-radius:8px;">
            Tapez le nom, prénom ou numéro de téléphone du patient pour rechercher.
          </div>
          <% } %>
        </div>
      </div>

      <!-- ── Salle d'attente du jour ─────────────────────────────────── -->
      <div class="dash-panel">
        <div class="dpanel-head">
          <div class="dpanel-title">
            Salle d'attente — aujourd'hui
            <% if (!salleAttente.isEmpty()) { %>
            <span class="status-pill s-amber" style="margin-left:8px;">
              <%= salleAttente.size() %> en attente
            </span>
            <% } %>
          </div>
          <a href="dashboard-secretaire" class="btn-detail" style="padding:6px 14px;font-size:12px;">
            ↻ Actualiser
          </a>
        </div>
        <div class="dpanel-body" style="padding:0;">
          <% if (salleAttente.isEmpty()) { %>
          <div style="padding:2.5rem;text-align:center;color:var(--muted);font-size:13px;">
            Aucun patient en salle d'attente pour le moment.
          </div>
          <% } else { %>
          <table class="pt-table" style="width:100%;">
            <thead>
              <tr>
                <th>Patient</th>
                <th>Téléphone</th>
                <th>Motif</th>
                <th>Heure</th>
                <th>Destination</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <% for (Map<String,String> sa : salleAttente) {
                 String dest = sa.get("dest");
                 String badgeClass = "medecin".equals(dest)   ? "dest-gastro"
                                   : "dentiste".equals(dest)  ? "dest-dentiste"
                                                               : "dest-inf";
              %>
              <tr>
                <td>
                  <div style="display:flex;align-items:center;gap:8px;">
                    <span class="pt-av pt-av-b"><%= sa.get("ini") %></span>
                    <a href="dossier-detail?id=<%= sa.get("patientId") %>"
                       style="color:var(--navy);font-weight:500;text-decoration:none;">
                      <%= sa.get("nom") %>
                    </a>
                  </div>
                </td>
                <td style="color:var(--muted);font-size:12px;"><%= sa.get("tel") %></td>
                <td style="color:var(--muted);font-size:12px;max-width:160px;">
                  <%= sa.get("motif") %>
                </td>
                <td style="font-weight:500;color:var(--navy);"><%= sa.get("heure") %></td>
                <td>
                  <span class="dest-badge <%= badgeClass %>">
                    <%= sa.get("destFr") %>
                  </span>
                </td>
                <td>
                  <div style="display:flex;gap:6px;">
                    <a href="dossier-detail?id=<%= sa.get("patientId") %>"
                       class="btn-detail" style="padding:5px 12px;">Dossier</a>
                    <!-- Annuler le passage -->
                    <form method="post" action="dashboard-secretaire" style="margin:0;">
                      <input type="hidden" name="action"     value="annuler">
                      <input type="hidden" name="patient_id" value="<%= sa.get("patientId") %>">
                      <input type="hidden" name="sa_id"      value="<%= sa.get("saId") %>">
                      <button type="submit"
                              onclick="return confirm('Annuler ce passage ?')"
                              style="padding:5px 10px;border-radius:4px;font-size:11px;
                                     border:1px solid #E8A8A8;background:#FFF0F0;
                                     color:#7A1E1E;cursor:pointer;">
                        ✕
                      </button>
                    </form>
                  </div>
                </td>
              </tr>
              <% } %>
            </tbody>
          </table>
          <% } %>
        </div>
      </div>

    </div><!-- /.dash-body -->
  </div><!-- /.dash-main -->
</div><!-- /.dash-layout -->

<!-- ── Modale d'envoi ──────────────────────────────────────────────────── -->
<div class="modal-overlay" id="modal-envoi" onclick="closeModalOutside(event)">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title" id="modal-title">Envoyer le dossier</div>
<button class="modal-close" onclick="closeEnvoiModal()">✕</button>
    </div>
    <form method="post" action="dashboard-secretaire">
      <input type="hidden" name="patient_id" id="envoi-patient-id">
      <input type="hidden" name="action"     id="envoi-action">
      <div class="modal-body">

        <!-- Info destination -->
        <div class="modal-dest-info" id="modal-dest-info"></div>

        <!-- Motif -->
        <div class="form-group" style="margin:0;">
          <label class="form-label">Motif de venue</label>
          <select name="motif" id="modal-motif" class="form-input" style="cursor:pointer;">
            <!-- Options remplies dynamiquement selon la destination -->
          </select>
        </div>

      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeEnvoiModal()">Annuler</button>
        <button type="submit" class="btn-gold" style="padding:9px 22px;font-size:13px;">
          Confirmer l'envoi →
        </button>
      </div>
    </form>
  </div>
</div>

<!-- ═══ MODAL CRÉER DOSSIER ═══════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-overlay" onclick="if(event.target===this)closeNewModal()">  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">Créer un nouveau dossier patient</div>
      <button class="modal-close" onclick="closeModal()">✕</button>
    </div>
    <form method="post" action="dossiers" id="modal-form">
      <input type="hidden" name="patientId" id="modal-patient-id" value="">
      <div class="modal-body">
        <div class="modal-section">Identité du patient</div>
        <div class="form-row2">
          <div class="fg"><label>Nom *</label>
            <input type="text" name="nom" id="f-nom" placeholder="Nom de famille" required></div>
          <div class="fg"><label>Prénom *</label>
            <input type="text" name="prenom" id="f-prenom" placeholder="Prénom" required></div>
        </div>
        <div class="form-row2">
          <div class="fg"><label>Date de naissance</label>
            <input type="date" name="ddn" id="f-ddn"></div>
          <div class="fg"><label>Sexe</label>
            <select name="sexe" id="f-sexe">
              <option value="M">Masculin</option>
              <option value="F">Féminin</option>
            </select></div>
        </div>
        <div class="form-row2">
          <div class="fg"><label>Téléphone</label>
            <input type="text" name="telephone" id="f-tel" placeholder="0X XX XX XX XX"></div>
          <div class="fg"><label>Adresse</label>
            <input type="text" name="adresse" id="f-adresse" placeholder="Ville, commune..."></div>
        </div>
        <div class="modal-section">Informations médicales</div>
        <div class="form-row2">
          <div class="fg"><label>Groupe sanguin</label>
            <select name="groupe" id="f-groupe">
              <option value="">— Inconnu —</option>
              <option value="A+">A+</option>  <option value="A-">A-</option>
              <option value="B+">B+</option>  <option value="B-">B-</option>
              <option value="AB+">AB+</option><option value="AB-">AB-</option>
              <option value="O+">O+</option>  <option value="O-">O-</option>
            </select></div>
          <div class="fg"><label>Allergies connues</label>
            <input type="text" name="allergies" id="f-allergies" placeholder="Ex : pénicilline, latex..."></div>
        </div>
        <div class="fg"><label>Antécédents médicaux</label>
          <textarea name="antecedents" id="f-antecedents" rows="3"
            placeholder="Antécédents médicaux, chirurgicaux, familiaux..."></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal()">Annuler</button>
        <button type="submit" class="btn-gold" style="padding:9px 22px;font-size:13px;">Créer le dossier →</button>
      </div>
    </form>
  </div>
</div>


<script>
const MOTIFS = {
  gastrologue: [
	  'Consultation gastro',
	  'Résultats examens'
	],
  dentiste: [
    'Consultation dentaire',
    'Détartrage',
    'Extraction dentaire',
    'Soin carie',
    'Prothèse dentaire',
    'Contrôle',
    'Autre'
  ],
  infirmier: [
    'Fibroscopie FOGD',
    'Coloscopie',
    'Échographie abdominale',
    'Scanner abdominal',
    'Biopsie',
    'Autre examen'
  ]
};

const DEST_COLORS = {
  gastrologue: { bg: '#EEF3FB', color: '#0B3D91', label: 'Gastroentérologue' },
  dentiste:    { bg: '#E8F0FC', color: '#1a5fa8', label: 'Chirurgien Dentiste' },
  infirmier:   { bg: '#E8F6F0', color: '#1E5A3A', label: "Assistant(e)" }
};

const ACTIONS = {
  gastrologue: 'envoyer_gastrologue',
  dentiste:    'envoyer_dentiste',
  infirmier:   'envoyer_infirmier'
};

function openEnvoi(patientId, nom, dest) {
  // Patient id + action
  document.getElementById('envoi-patient-id').value = patientId;
  document.getElementById('envoi-action').value     = ACTIONS[dest];

  // Titre
  document.getElementById('modal-title').textContent =
    nom + '  →  ' + DEST_COLORS[dest].label;

  // Info couleur destination
  const info = document.getElementById('modal-dest-info');
  info.style.background = DEST_COLORS[dest].bg;
  info.style.color      = DEST_COLORS[dest].color;
  info.textContent      = '→ Le dossier apparaîtra dans la liste de ' +
                          DEST_COLORS[dest].label + '.';

  // Remplir les motifs selon destination
  const sel = document.getElementById('modal-motif');
  sel.innerHTML = '';
  MOTIFS[dest].forEach(m => {
    const opt = document.createElement('option');
    opt.value = m; opt.textContent = m;
    sel.appendChild(opt);
  });

  document.getElementById('modal-envoi').classList.add('open');
}

function closeEnvoiModal() {
	  document.getElementById('modal-envoi').classList.remove('open');
	}
function closeModalOutside(e) {
	  if (e.target === document.getElementById('modal-envoi')) closeEnvoiModal();
	}
function openNewModal() {
	  document.getElementById('modal-form').reset();
	  document.getElementById('modal-patient-id').value = '';
	  document.getElementById('modal-overlay').classList.add('open');
	}
function closeNewModal() {
	  document.getElementById('modal-overlay').classList.remove('open');
	}
</script>

</body>
</html>
