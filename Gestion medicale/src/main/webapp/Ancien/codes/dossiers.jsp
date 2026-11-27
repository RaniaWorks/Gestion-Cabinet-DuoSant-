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

    String flashOk  = (String) session.getAttribute("flashOk");
    String flashErr = (String) session.getAttribute("flashErr");
    session.removeAttribute("flashOk");
    session.removeAttribute("flashErr");

    List<Map<String,String>> patients = (List<Map<String,String>>) request.getAttribute("patients");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – Dossiers médicaux</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/Style.css">
  <style>
    .dash-main{overflow-y:auto;display:flex;flex-direction:column;}
    .dossiers-page{padding:0;flex:1;display:flex;flex-direction:column;}
    .dos-topbar{background:var(--white);border-bottom:1px solid var(--cream2);padding:0 1.5rem;height:60px;display:flex;align-items:center;justify-content:space-between;flex-shrink:0;}
    .dos-topbar-title{font-family:var(--font-head);font-size:20px;font-weight:600;color:var(--navy);}
    .dos-topbar-right{display:flex;align-items:center;gap:10px;}
    .dos-search-box{display:flex;align-items:center;gap:8px;background:var(--cream);border:1px solid var(--cream2);border-radius:6px;padding:8px 14px;width:260px;}
    .dos-search-box input{border:none;background:transparent;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;width:100%;}
    .btn-nouveau{background:var(--navy);color:var(--white);padding:8px 18px;border-radius:6px;font-size:13px;font-weight:500;border:none;cursor:pointer;display:flex;align-items:center;gap:6px;transition:background 0.2s;}
    .btn-nouveau:hover{background:var(--navy3);}
    .dos-filters-bar{background:var(--white);border-bottom:1px solid var(--cream2);padding:0 1.5rem;height:44px;display:flex;align-items:center;gap:6px;flex-shrink:0;}
    .dos-filters-bar .dfilter{padding:4px 14px;border-radius:20px;font-size:12px;cursor:pointer;border:1px solid var(--cream2);color:var(--muted);background:transparent;transition:all 0.2s;text-decoration:none;display:inline-block;}
    .dos-filters-bar .dfilter.active{background:var(--navy);color:var(--white);border-color:var(--navy);}
    .dos-stats-row{display:grid;grid-template-columns:1fr 1fr;border-bottom:1px solid var(--cream2);background:var(--white);flex-shrink:0;}
    .dos-stat-cell{padding:14px 1.5rem;border-right:1px solid var(--cream2);}
    .dos-stat-cell:last-child{border-right:none;}
    .dsc-label{font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.07em;margin-bottom:4px;}
    .dsc-val{font-family:var(--font-head);font-size:22px;font-weight:700;color:var(--navy);}
    .dos-table-wrap{flex:1;overflow-y:auto;background:var(--white);}
    .dos-table{width:100%;border-collapse:collapse;}
    .dos-table thead th{padding:10px 1.25rem;text-align:left;font-size:10px;font-weight:600;color:var(--muted);text-transform:uppercase;letter-spacing:0.07em;background:var(--cream);border-bottom:1px solid var(--cream2);position:sticky;top:0;}
    .dos-table tbody tr{border-bottom:1px solid var(--cream2);cursor:pointer;transition:background 0.15s;}
    .dos-table tbody tr:hover{background:var(--cream);}
    .dos-table tbody td{padding:13px 1.25rem;font-size:13px;color:var(--navy);vertical-align:middle;}
    .dos-patient-cell{display:flex;align-items:center;gap:10px;}
    .dos-av{width:34px;height:34px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:12px;font-weight:700;flex-shrink:0;}
    .av-b{background:#E8F0FB;color:#0B1E3D;}.av-g{background:#E8F6F0;color:#1E5A3A;}
    .av-a{background:#FBF0E8;color:#5A2A0B;}.av-p{background:#F0E8FB;color:#3A1E5A;}.av-t{background:#E1F5EE;color:#085041;}
    .dos-pt-name{font-size:13px;font-weight:500;color:var(--navy);}
    .dos-pt-id{font-size:11px;color:var(--muted);margin-top:1px;}
    .dos-td-muted{color:var(--muted);}
    .dos-pagination{background:var(--white);border-top:1px solid var(--cream2);padding:12px 1.5rem;display:flex;align-items:center;justify-content:space-between;flex-shrink:0;}
    .modal-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.35);z-index:200;align-items:center;justify-content:center;}
    .modal-overlay.open{display:flex;}
    .modal-box{background:var(--white);border-radius:12px;width:100%;max-width:560px;box-shadow:0 20px 60px rgba(11,30,61,0.18);overflow:hidden;animation:modal-in 0.2s ease;max-height:90vh;overflow-y:auto;}
    @keyframes modal-in{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:translateY(0)}}
    .modal-head{padding:1.25rem 1.5rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;position:sticky;top:0;background:var(--white);z-index:1;}
    .modal-title{font-family:var(--font-head);font-size:17px;font-weight:600;color:var(--navy);}
    .modal-close{width:28px;height:28px;border-radius:6px;background:var(--cream);border:none;font-size:16px;color:var(--muted);cursor:pointer;}
    .modal-body{padding:1.5rem;display:flex;flex-direction:column;gap:14px;}
    .modal-section{font-size:11px;text-transform:uppercase;letter-spacing:0.08em;color:var(--gold);font-weight:500;}
    .form-row{display:grid;grid-template-columns:1fr 1fr;gap:14px;}
    .modal-footer{padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;align-items:center;justify-content:flex-end;gap:10px;position:sticky;bottom:0;background:var(--white);}
    .btn-cancel{padding:9px 18px;border-radius:6px;border:1px solid var(--cream2);background:var(--white);font-size:13px;color:var(--muted);cursor:pointer;}
    .btn-creer{padding:9px 20px;border-radius:6px;border:none;background:var(--navy);color:var(--white);font-size:13px;font-weight:500;cursor:pointer;}
    .form-select{width:100%;padding:11px 14px;border:1px solid var(--cream2);border-radius:6px;font-size:14px;color:var(--navy);font-family:var(--font-body);outline:none;cursor:pointer;}
    .alert-success{padding:10px 14px;background:#E8F6EE;border:1px solid #A8D4BC;border-radius:6px;color:#1E5A3A;font-size:13px;margin:10px 1.5rem;}
    .alert-error{padding:10px 14px;background:#FFF0F0;border:1px solid #E8A8A8;border-radius:6px;color:#7A1E1E;font-size:13px;margin:10px 1.5rem;}
  </style>
</head>
<body>

<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">
    <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
      <circle cx="10" cy="10" r="9" stroke="#C9A84C" stroke-width="1.5"/>
      <path d="M10 5v10M6 8c0-1.1.9-2 2-2h4a2 2 0 010 4H8a2 2 0 000 4h4" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
    </svg>
    Cabinet Gastro
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.4);"><%= medecinNom %></span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,0.1);color:white;">Déconnexion</a>
  </div>
</nav>

<% if (flashOk  != null) { %><div class="alert-success">✓ <%= flashOk %></div><% } %>
<% if (flashErr != null) { %><div class="alert-error">✗ <%= flashErr %></div><% } %>

<div class="dash-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Principal</div>
      <a class="dash-nav-item" href="<%= dashLink %>">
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
      <% if ("gastrologue".equals(medecinRole)) { %>
      <a class="dash-nav-item" href="consultation.jsp">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <path d="M3 2h9a1 1 0 011 1v10a1 1 0 01-1 1H3a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" stroke-width="1.2"/>
          <path d="M5 6h5M5 9h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Consultations
      </a>
      <a class="dash-nav-item" href="dossiers?filtre=ordonnances">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <path d="M3 2h9a1 1 0 011 1v10a1 1 0 01-1 1H3a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" stroke-width="1.2"/>
          <path d="M5 5h5M5 8h5M5 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Ordonnances
      </a>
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
    <div class="dossiers-page">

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
          <% if ("assistant".equals(medecinRole) || "gastrologue".equals(medecinRole)) { %>
          <button class="btn-nouveau" onclick="openNewModal()">
            <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
              <path d="M6.5 1v11M1 6.5h11" stroke="white" stroke-width="1.8" stroke-linecap="round"/>
            </svg>
            Nouveau dossier
          </button>
          <% } %>
        </div>
      </div>

      <div class="dos-filters-bar">
        <a class="dfilter <%= "tous".equals(filtre) ? "active" : "" %>" href="dossiers?filtre=tous">Tous</a>
        <a class="dfilter <%= "consultation".equals(filtre) ? "active" : "" %>" href="dossiers?filtre=consultation">Avec consultations</a>
      </div>

      <div class="dos-stats-row">
        <div class="dos-stat-cell">
          <div class="dsc-label">Total dossiers</div>
          <div class="dsc-val"><%= statTotal %></div>
        </div>
        <div class="dos-stat-cell">
          <div class="dsc-label">Nouveaux (mois)</div>
          <div class="dsc-val"><%= statNouv %></div>
        </div>
      </div>

      <div class="dos-table-wrap">
        <table class="dos-table">
          <thead>
            <tr>
              <th>Patient</th>
              <th>Date de naissance</th>
              <th>Téléphone</th>
              <th>Dernier diagnostic</th>
              <th>Créé le</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <% if (patients.isEmpty()) { %>
            <tr>
              <td colspan="6" style="text-align:center;color:var(--muted);padding:2rem;">
                Aucun dossier trouvé
              </td>
            </tr>
            <% } %>
            <% for (Map<String,String> p : patients) {
                   int idNum = 0;
                   try { idNum = Integer.parseInt(p.get("id")); } catch(Exception e2) {}
                   String[] avCls = {"av-b","av-g","av-a","av-p","av-t"};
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
              <td class="dos-td-muted"><%= p.get("ddn") %></td>
              <td class="dos-td-muted"><%= p.get("tel") %></td>
              <td><%= p.get("diag") %></td>
              <td class="dos-td-muted"><%= p.get("date") %></td>
              <td onclick="event.stopPropagation()">
                <div class="action-menu-wrap">
                  <button class="btn-three-dots" onclick="toggleMenu(this, event)">⋯</button>
                  <div class="action-dropdown">
                    <a href="dossier-detail?id=<%= p.get("id") %>">
                      <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                        <circle cx="6.5" cy="6.5" r="5.5" stroke="currentColor" stroke-width="1.2"/>
                        <path d="M6.5 4v5M4 6.5h5" stroke="currentColor" stroke-width="1.2"/>
                      </svg>
                      Ouvrir
                    </a>
                    <a href="#"
                       data-id="<%= p.get("id") %>"
                       data-nom="<%= p.get("nom_seul") %>"
                       data-prenom="<%= p.get("prenom_seul") %>"
                       data-sexe="<%= p.get("sexe") %>"
                       data-ddn="<%= p.get("ddn") %>"
                       data-tel="<%= p.get("tel") %>"
                       data-adresse="<%= p.get("adresse") %>"
                       data-groupe="<%= p.get("groupe") %>"
                       data-allergies="<%= p.get("allergies") %>"
                       data-antecedents="<%= p.get("antecedents") %>"
                       onclick="openEditModal(this); event.stopPropagation(); return false;">
                      <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                        <path d="M1 12l2-.5L11 3a1 1 0 00-1.5-1.5L1.5 10 1 12z" stroke="currentColor" stroke-width="1.2"/>
                      </svg>
                      Modifier
                    </a>
                    <% if ("gastrologue".equals(medecinRole)) { %>
                    <a href="consultation?patient_id=<%= p.get("id") %>">
                      <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                        <rect x="1" y="1" width="11" height="11" rx="2" stroke="currentColor" stroke-width="1.2"/>
                        <path d="M4 6.5h5M6.5 4v5" stroke="currentColor" stroke-width="1.2"/>
                      </svg>
                      Nouvelle consultation
                    </a>
                    <% } %>
                    <a href="dossier-detail?id=<%= p.get("id") %>&amp;print=1" target="_blank">
                      <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                        <path d="M3 4V1h7v3" stroke="currentColor" stroke-width="1.2"/>
                        <rect x="1" y="4" width="11" height="6" rx="1" stroke="currentColor" stroke-width="1.2"/>
                        <path d="M3 7h7M3 9h4" stroke="currentColor" stroke-width="1.2"/>
                      </svg>
                      Imprimer
                    </a>
                  </div>
                </div>
              </td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>

      <div class="dos-pagination">
        <div style="font-size:12px;color:var(--muted);">
          Affichage de <%= patients.size() %> dossier(s) sur <%= statTotal %>
        </div>
      </div>

    </div>
  </div>
</div>

<!-- MODAL CRÉER / MODIFIER DOSSIER -->
<div class="modal-overlay" id="modal-overlay" onclick="closeModalOutside(event)">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">Créer un nouveau dossier patient</div>
      <button class="modal-close" onclick="closeModal()">✕</button>
    </div>
    <form method="post" action="dossiers" id="modal-form">
      <input type="hidden" name="patientId" id="modal-patient-id" value="">
      <div class="modal-body">
        <div class="modal-section">Identité du patient</div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Nom</label>
            <input type="text" name="nom" class="form-input" placeholder="Nom de famille" required>
          </div>
          <div class="form-group">
            <label class="form-label">Prénom</label>
            <input type="text" name="prenom" class="form-input" placeholder="Prénom" required>
          </div>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Date de naissance</label>
            <input type="date" name="ddn" class="form-input">
          </div>
          <div class="form-group">
            <label class="form-label">Sexe</label>
            <select name="sexe" class="form-select">
              <option value="M">Masculin</option>
              <option value="F">Féminin</option>
            </select>
          </div>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Téléphone</label>
            <input type="text" name="telephone" class="form-input" placeholder="06XXXXXXXX">
          </div>
          <div class="form-group">
            <label class="form-label">Adresse</label>
            <input type="text" name="adresse" class="form-input" placeholder="Ville, commune...">
          </div>
        </div>
        <div class="modal-section">Informations médicales</div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Groupe sanguin</label>
            <select name="groupe" class="form-select">
              <option value="">—</option>
              <option value="A+">A+</option><option value="A-">A-</option>
              <option value="B+">B+</option><option value="B-">B-</option>
              <option value="AB+">AB+</option><option value="AB-">AB-</option>
              <option value="O+">O+</option><option value="O-">O-</option>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">Motif de venue</label>
            <select name="motif" class="form-select">
              <option value="consultation">Consultation</option>
              <option value="fibroscopie">Fibroscopie (FOGD)</option>
              <option value="coloscopie">Coloscopie</option>
              <option value="resultats">Récupération résultats</option>
            </select>
          </div>
        </div>
        <div class="form-group">
          <label class="form-label">Allergies connues</label>
          <input type="text" name="allergies" class="form-input" placeholder="Ex : pénicilline, latex...">
        </div>
        <div class="form-group">
          <label class="form-label">Antécédents médicaux</label>
          <textarea name="antecedents" class="form-input" rows="3"
            placeholder="Antécédents digestifs, chirurgicaux..."
            style="resize:vertical;line-height:1.6;"></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal()">Annuler</button>
        <button type="submit" class="btn-creer">Créer le dossier →</button>
      </div>
    </form>
  </div>
</div>

<script>
function openModal()  { document.getElementById('modal-overlay').classList.add('open'); }
function closeModal() { document.getElementById('modal-overlay').classList.remove('open'); }
function closeModalOutside(e) {
  if (e.target === document.getElementById('modal-overlay')) closeModal();
}

/* ── Nouveau dossier : reset puis ouvre ── */
function openNewModal() {
  document.getElementById('modal-patient-id').value = '';
  document.getElementById('modal-form').reset();
  document.querySelector('.modal-title').textContent = 'Créer un nouveau dossier patient';
  document.querySelector('.btn-creer').textContent   = 'Créer le dossier →';
  openModal();
}

/* ── Modifier : remplit les champs depuis data-* puis ouvre ── */
function openEditModal(el) {
  var d = el.dataset;
  document.getElementById('modal-patient-id').value  = d.id;
  document.querySelector('[name=nom]').value          = d.nom        || '';
  document.querySelector('[name=prenom]').value       = d.prenom     || '';
  document.querySelector('[name=sexe]').value         = d.sexe       || 'M';
  document.querySelector('[name=ddn]').value          = (d.ddn && d.ddn !== '—')  ? d.ddn : '';
  document.querySelector('[name=telephone]').value    = (d.tel && d.tel !== '—')  ? d.tel : '';
  document.querySelector('[name=adresse]').value      = d.adresse    || '';
  document.querySelector('[name=groupe]').value       = d.groupe     || '';
  document.querySelector('[name=allergies]').value    = d.allergies  || '';
  document.querySelector('[name=antecedents]').value  = d.antecedents || '';
  document.querySelector('.modal-title').textContent  = 'Modifier le dossier patient';
  document.querySelector('.btn-creer').textContent    = 'Enregistrer les modifications →';
  openModal();
}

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
</script>

<% if (flashOk != null) { %>
<script>window.addEventListener('load', function(){ closeModal(); });</script>
<% } %>

</body>
</html>