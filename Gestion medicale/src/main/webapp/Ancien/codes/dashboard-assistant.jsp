<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom = (String) session.getAttribute("medecinNom");
    String initiales  = (String) request.getAttribute("initiales");

    int totalAujourdhui = (int) request.getAttribute("totalAujourdhui");
    int enAttenteM      = (int) request.getAttribute("enAttenteM");
    int enAttenteI      = (int) request.getAttribute("enAttenteI");
    int terminesJour    = (int) request.getAttribute("terminesJour");

    List<Map<String,String>> salleAttente  = (List<Map<String,String>>) request.getAttribute("salleAttente");
    List<Map<String,String>> searchResults = (List<Map<String,String>>) request.getAttribute("searchResults");
    String searchQ = (String) request.getAttribute("searchQ");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – Assistante</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    .send-card{background:var(--white);border:1px solid var(--cream2);border-radius:10px;padding:1.25rem;display:flex;align-items:center;gap:14px;transition:box-shadow 0.2s;}
    .send-card:hover{box-shadow:0 4px 16px rgba(11,30,61,0.08);}
    .send-av{width:42px;height:42px;border-radius:50%;background:#E8F0FB;color:#0B1E3D;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:14px;flex-shrink:0;}
    .send-info{flex:1;}
    .send-name{font-weight:500;color:var(--navy);font-size:14px;}
    .send-tel{font-size:12px;color:var(--muted);margin-top:2px;}
    .send-actions{display:flex;gap:6px;flex-wrap:wrap;}
    .btn-env-med{padding:6px 14px;border-radius:5px;font-size:12px;font-weight:500;background:#0B1E3D;color:white;border:none;cursor:pointer;}
    .btn-env-med:hover{background:#132444;}
    .btn-env-inf{padding:6px 14px;border-radius:5px;font-size:12px;font-weight:500;background:#1E7A5A;color:white;border:none;cursor:pointer;}
    .btn-env-inf:hover{background:#165c44;}
    .dest-badge-m{background:#EEF3FB;color:#0B3D91;padding:3px 10px;border-radius:4px;font-size:11px;font-weight:600;}
    .dest-badge-i{background:#E8F6F0;color:#1E5A3A;padding:3px 10px;border-radius:4px;font-size:11px;font-weight:600;}
    .search-result-card{background:var(--white);border:1px solid var(--cream2);border-radius:8px;padding:1rem 1.25rem;display:flex;align-items:center;gap:12px;margin-bottom:8px;}
    .modal-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.35);z-index:200;align-items:center;justify-content:center;}
    .modal-overlay.open{display:flex;}
    .modal-box{background:var(--white);border-radius:12px;width:100%;max-width:440px;box-shadow:0 20px 60px rgba(11,30,61,0.18);overflow:hidden;animation:modal-in 0.2s ease;}
    @keyframes modal-in{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:translateY(0)}}
    .modal-head{padding:1.25rem 1.5rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;}
    .modal-title{font-family:var(--font-head);font-size:16px;font-weight:600;color:var(--navy);}
    .modal-close{width:28px;height:28px;border-radius:6px;background:var(--cream);border:none;font-size:16px;color:var(--muted);cursor:pointer;}
    .modal-body{padding:1.5rem;display:flex;flex-direction:column;gap:12px;}
    .modal-footer{padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;gap:10px;justify-content:flex-end;}
    .btn-cancel{padding:8px 16px;border-radius:6px;border:1px solid var(--cream2);background:var(--white);font-size:13px;color:var(--muted);cursor:pointer;font-family:var(--font-body);}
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
      <a class="dash-nav-item active" href="dashboard-assistant">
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
      <div class="dash-nav-label">Actions</div>
      <a class="dash-nav-item" href="dossiers">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <path d="M7.5 1v13M1 7.5h13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
        </svg>
        Nouveau dossier
      </a>
    </div>
    <div class="dash-user">
      <div class="dash-user-av"><%= initiales %></div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role">Assistant(e) médical(e)</div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Assistante</div>
    </div>

    <div class="dash-body">

      <!-- KPIs -->
      <div class="kpi-grid">
        <div class="kpi">
          <div class="kpi-label">Patients aujourd'hui</div>
          <div class="kpi-val"><%= totalAujourdhui %></div>
          <div class="kpi-trend trend-up">↑ total du jour</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">En attente médecin</div>
          <div class="kpi-val"><%= enAttenteM %></div>
          <div class="kpi-trend <%= enAttenteM > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteM > 0 ? "↓ en salle d'attente" : "✓ aucun" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">En attente infirmier</div>
          <div class="kpi-val"><%= enAttenteI %></div>
          <div class="kpi-trend <%= enAttenteI > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteI > 0 ? "↓ en salle d'attente" : "✓ aucun" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Terminés aujourd'hui</div>
          <div class="kpi-val"><%= terminesJour %></div>
          <div class="kpi-trend trend-up">↑ consultations/examens</div>
        </div>
      </div>

      <!-- Recherche + Envoi -->
      <div class="dash-panel" style="margin-bottom:1rem;">
        <div class="dpanel-head">
          <div class="dpanel-title">Enregistrer l'arrivée d'un patient</div>
        </div>
        <div class="dpanel-body">
          <form method="get" action="dashboard-assistant" style="display:flex;gap:10px;margin-bottom:1rem;">
            <input type="text" name="search" class="form-input"
                   placeholder="Rechercher par nom ou téléphone..."
                   value="<%= searchQ != null ? searchQ : "" %>"
                   style="max-width:400px;">
            <button type="submit" class="btn-gold" style="padding:10px 20px;font-size:13px;">
              Rechercher
            </button>
            <a href="dossiers" class="btn-outline"
               style="padding:10px 20px;font-size:13px;background:var(--navy);color:white;border-radius:4px;text-decoration:none;">
              + Nouveau dossier
            </a>
          </form>

          <% if (searchQ != null && !searchQ.isBlank()) { %>
            <% if (searchResults.isEmpty()) { %>
            <div style="color:var(--muted);font-size:13px;padding:1rem;background:var(--cream);border-radius:8px;">
              Aucun patient trouvé pour "<%= searchQ %>".
              <a href="dossiers" style="color:var(--gold);font-weight:500;">Créer un nouveau dossier →</a>
            </div>
            <% } else { %>
            <div style="font-size:12px;color:var(--muted);margin-bottom:8px;">
              <%= searchResults.size() %> patient(s) trouvé(s)
            </div>
            <% for (Map<String,String> sr : searchResults) { %>
            <div class="search-result-card">
              <div class="send-av"><%= sr.get("ini") %></div>
              <div class="send-info">
                <div class="send-name"><%= sr.get("nom") %></div>
                <div class="send-tel">
                  <%= sr.get("tel") %> ·
                  Groupe : <%= sr.get("groupe") %> ·
                  Allergie : <%= sr.get("allergie") %>
                </div>
              </div>
              <div class="send-actions">
                <button class="btn-env-med"
                  onclick="openEnvoi('<%= sr.get("id") %>','<%= sr.get("nom").replace("'","\\'") %>','medecin')">
                  → Médecin
                </button>
                <button class="btn-env-inf"
                  onclick="openEnvoi('<%= sr.get("id") %>','<%= sr.get("nom").replace("'","\\'") %>','infirmier')">
                  → Infirmier
                </button>
                <a href="dossier-detail?id=<%= sr.get("id") %>" class="btn-detail" style="padding:6px 12px;">Dossier</a>
              </div>
            </div>
            <% } %>
            <% } %>
          <% } %>
        </div>
      </div>

      <!-- Salle d'attente -->
      <div class="dash-panel">
        <div class="dpanel-head">
          <div class="dpanel-title">
            Salle d'attente — aujourd'hui
            <% if (!salleAttente.isEmpty()) { %>
            <span class="status-pill s-amber" style="margin-left:8px;">
              <%= salleAttente.size() %> patient<%= salleAttente.size() > 1 ? "s" : "" %>
            </span>
            <% } %>
          </div>
        </div>
        <div class="dpanel-body" style="padding:0;">
          <% if (salleAttente.isEmpty()) { %>
          <div style="padding:2rem;text-align:center;color:var(--muted);font-size:13px;">
            Aucun patient en salle d'attente.
          </div>
          <% } else { %>
          <table class="pt-table" style="width:100%">
            <thead>
              <tr>
                <th>Patient</th>
                <th>Téléphone</th>
                <th>Motif</th>
                <th>Heure d'arrivée</th>
                <th>Destination</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <% for (Map<String,String> sa : salleAttente) {
                 boolean isMed = "medecin".equals(sa.get("dest"));
              %>
              <tr>
                <td>
                  <span class="pt-av pt-av-b"><%= sa.get("ini") %></span>
                  <a href="dossier-detail?id=<%= sa.get("patientId") %>"
                     style="color:var(--navy);font-weight:500;text-decoration:none;">
                    <%= sa.get("nom") %>
                  </a>
                </td>
                <td style="color:var(--muted);"><%= sa.get("tel") %></td>
                <td style="color:var(--muted);font-size:12px;"><%= sa.get("motif") %></td>
                <td style="font-weight:500;color:var(--navy);"><%= sa.get("heure") %></td>
                <td>
                  <span class="<%= isMed ? "dest-badge-m" : "dest-badge-i" %>">
                    <%= isMed ? "Médecin" : "Infirmier(e)" %>
                  </span>
                </td>
                <td>
                  <a href="dossier-detail?id=<%= sa.get("patientId") %>" class="btn-detail">Dossier</a>
                </td>
              </tr>
              <% } %>
            </tbody>
          </table>
          <% } %>
        </div>
      </div>

    </div>
  </div>
</div>

<!-- MODAL ENVOI -->
<div class="modal-overlay" id="modal-envoi" onclick="closeModalOutside(event)">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title" id="modal-envoi-title">Envoyer le dossier</div>
      <button class="modal-close" onclick="closeModal()">✕</button>
    </div>
    <form method="post" action="dashboard-assistant">
      <input type="hidden" name="patient_id" id="envoi-patient-id">
      <input type="hidden" name="action"     id="envoi-action">
      <div class="modal-body">
        <div class="form-group">
          <label class="form-label">Motif de venue</label>
          <select name="motif" class="form-input" style="cursor:pointer;">
            <option value="Consultation">Consultation</option>
            <option value="Fibroscopie FOGD">Fibroscopie (FOGD)</option>
            <option value="Coloscopie">Coloscopie</option>
            <option value="Suivi">Suivi</option>
            <option value="Résultats">Récupération résultats</option>
            <option value="Autre">Autre</option>
          </select>
        </div>
        <div id="modal-dest-info" style="padding:10px 14px;border-radius:6px;font-size:13px;"></div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal()">Annuler</button>
        <button type="submit" class="btn-gold" style="padding:9px 20px;font-size:13px;">
          Confirmer l'envoi
        </button>
      </div>
    </form>
  </div>
</div>

<script>
function openEnvoi(patientId, nom, dest) {
  document.getElementById('envoi-patient-id').value = patientId;
  document.getElementById('envoi-action').value = dest === 'medecin' ? 'envoyer_medecin' : 'envoyer_infirmier';
  document.getElementById('modal-envoi-title').textContent =
    'Envoyer ' + nom + (dest === 'medecin' ? ' → Médecin' : ' → Infirmier(e)');
  const info = document.getElementById('modal-dest-info');
  if (dest === 'medecin') {
    info.style.background = '#EEF3FB';
    info.style.color = '#0B3D91';
    info.textContent = '→ Le dossier apparaîtra dans la liste du médecin.';
  } else {
    info.style.background = '#E8F6F0';
    info.style.color = '#1E5A3A';
    info.textContent = "→ Le dossier apparaîtra dans la liste de l'infirmier(e).";
  }
  document.getElementById('modal-envoi').classList.add('open');
}
function closeModal() {
  document.getElementById('modal-envoi').classList.remove('open');
}
function closeModalOutside(e) {
  if (e.target === document.getElementById('modal-envoi')) closeModal();
}
</script>

</body>
</html>