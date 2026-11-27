<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom = (String) session.getAttribute("medecinNom");
    String initiales  = (String) request.getAttribute("initiales");

    int totalPatients      = (int) request.getAttribute("totalPatients");
    int totalConsultations = (int) request.getAttribute("totalConsultations");
    int totalExamens       = (int) request.getAttribute("totalExamens");
    int totalOrdonnances   = (int) request.getAttribute("totalOrdonnances");
    int examensEnAttente   = (int) request.getAttribute("examensEnAttente");
    int terminesJour2      = (int) request.getAttribute("terminesJour2");
    int pourcentage        = (int) request.getAttribute("pourcentage");

    List<Map<String,String>> dossiersEnvoyes = (List<Map<String,String>>) request.getAttribute("dossiersEnvoyes");
    List<Map<String,String>> patientsRecents = (List<Map<String,String>>) request.getAttribute("patientsRecents");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – Médecin</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    /* Styles modal consultation */
    .consult-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.4);z-index:300;align-items:center;justify-content:center;}
    .consult-overlay.open{display:flex;}
    .consult-box{background:var(--white);border-radius:12px;width:100%;max-width:640px;max-height:92vh;overflow-y:auto;box-shadow:0 24px 64px rgba(11,30,61,0.22);animation:consult-in 0.2s ease;}
    @keyframes consult-in{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:translateY(0)}}
    .consult-head{padding:1.25rem 1.5rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;position:sticky;top:0;background:var(--white);z-index:1;}
    .consult-title{font-family:var(--font-head);font-size:17px;font-weight:600;color:var(--navy);}
    .consult-close{width:28px;height:28px;border-radius:6px;background:var(--cream);border:none;font-size:16px;color:var(--muted);cursor:pointer;}
    .consult-body{padding:1.5rem;display:flex;flex-direction:column;gap:14px;}
    .consult-section{font-size:11px;text-transform:uppercase;letter-spacing:0.08em;color:var(--gold);font-weight:600;margin-top:4px;}
    .consult-footer{padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;align-items:center;justify-content:flex-end;gap:10px;position:sticky;bottom:0;background:var(--white);}
    .c-form-group{display:flex;flex-direction:column;gap:5px;}
    .c-label{font-size:11px;font-weight:500;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;}
    .c-input{width:100%;padding:10px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;box-sizing:border-box;}
    .c-input:focus{border-color:var(--navy);}
    .c-textarea{width:100%;padding:10px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;resize:vertical;line-height:1.6;box-sizing:border-box;}
    .c-textarea:focus{border-color:var(--navy);}
    .med-row{display:grid;grid-template-columns:1fr 110px 110px 32px;gap:8px;align-items:center;margin-bottom:6px;}
    .med-row input{padding:8px 10px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;width:100%;box-sizing:border-box;}
    .med-row input:focus{border-color:var(--navy);}
    .btn-del-med{width:28px;height:28px;border-radius:6px;background:#FFF0F0;border:1px solid #E8A8A8;color:#da3633;font-size:16px;cursor:pointer;display:flex;align-items:center;justify-content:center;flex-shrink:0;padding:0;}
    .btn-add-med{margin-top:2px;padding:8px 14px;border-radius:6px;border:1px dashed var(--cream2);background:transparent;font-size:12px;color:var(--muted);cursor:pointer;transition:all 0.2s;width:100%;text-align:left;}
    .btn-add-med:hover{border-color:var(--navy);color:var(--navy);}
    .med-header{display:grid;grid-template-columns:1fr 110px 110px 32px;gap:8px;font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-bottom:6px;}
    .btn-cancel{padding:9px 18px;border-radius:6px;border:1px solid var(--cream2);background:var(--white);font-size:13px;color:var(--muted);cursor:pointer;font-family:var(--font-body);}
    .btn-save-consult{padding:9px 20px;border-radius:6px;border:none;background:var(--navy);color:var(--white);font-size:13px;font-weight:500;cursor:pointer;font-family:var(--font-body);}
    .btn-save-consult:hover{background:var(--navy3);}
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
      <a class="dash-nav-item active" href="dashboard-medecin">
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
        <div class="dash-user-role">Gastroentérologue</div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Médecin</div>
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
          <div class="kpi-label">Patients total</div>
          <div class="kpi-val"><%= totalPatients %></div>
          <div class="kpi-trend trend-up">↑ dans la base</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Consultations</div>
          <div class="kpi-val"><%= totalConsultations %></div>
          <div class="kpi-trend trend-up">↑ aujourd'hui terminées</div>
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

      <!-- PANELS LIGNE 1 -->
      <div class="dash-grid">

        <!-- Dossiers du jour -->
        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">
              Dossiers du jour
              <% if (!dossiersEnvoyes.isEmpty()) { %>
              <span class="status-pill s-amber" style="margin-left:8px;">
                <%= dossiersEnvoyes.size() %> patient<%= dossiersEnvoyes.size() > 1 ? "s" : "" %>
              </span>
              <% } %>
            </div>
            <a class="dpanel-action" href="dossiers">Tous les dossiers →</a>
          </div>
          <div class="dpanel-body" style="padding:0;">
            <% if (dossiersEnvoyes.isEmpty()) { %>
            <div style="padding:2rem;text-align:center;color:var(--muted);font-size:13px;">
              Aucun dossier envoyé aujourd'hui.
            </div>
            <% } else { %>
            <table class="pt-table" style="width:100%">
              <thead>
                <tr>
                  <th>Patient</th>
                  <th>Motif</th>
                  <th>Heure</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                <% for (Map<String,String> d : dossiersEnvoyes) { %>
                <tr>
                  <td>
                    <span class="pt-av pt-av-b"><%= d.get("ini") %></span>
                    <%= d.get("nom") %>
                  </td>
                  <td style="max-width:180px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
                    <%= d.get("motif") %>
                  </td>
                  <td><%= d.get("heure") %></td>
                  <td style="white-space:nowrap;">
                    <%-- NOUVEAU : bouton + Consultation à la place de Terminé --%>
                    <button class="btn-gold"
                            style="font-size:11px;padding:5px 12px;cursor:pointer;border:none;font-family:var(--font-body);"
                            onclick="openConsultModal('<%= d.get("id") %>','<%= d.get("saId") %>','dashboard')">
                      + Consultation
                    </button>
                    <a href="dossier-detail?id=<%= d.get("id") %>" class="dpanel-action">Dossier →</a>
                  </td>
                </tr>
                <% } %>
              </tbody>
            </table>
            <% } %>
          </div>
        </div>

        <!-- Vue d'ensemble -->
        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">Vue d'ensemble — Aujourd'hui</div>
            <span class="dpanel-action">En temps réel</span>
          </div>
          <div class="dpanel-body">
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;margin-bottom:1.5rem;">
              <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
                <div style="font-family:var(--font-head);font-size:24px;font-weight:700;color:var(--green);">
                  <%= terminesJour2 %>
                </div>
                <div style="font-size:11px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-top:4px;">
                  Traités
                </div>
              </div>
              <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
                <div style="font-family:var(--font-head);font-size:24px;font-weight:700;color:var(--amber);">
                  <%= dossiersEnvoyes.size() %>
                </div>
                <div style="font-size:11px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-top:4px;">
                  En attente
                </div>
              </div>
            </div>
            <div style="margin-bottom:0.5rem;display:flex;justify-content:space-between;font-size:12px;color:var(--muted);">
              <span>Progression du jour</span>
              <span><%= pourcentage %>%</span>
            </div>
            <div style="background:var(--cream2);border-radius:99px;height:8px;overflow:hidden;">
              <div style="background:var(--green);height:100%;width:<%= pourcentage %>%;border-radius:99px;transition:width 0.3s;"></div>
            </div>
            <div style="margin-top:1rem;font-size:12px;color:var(--muted);text-align:center;">
              <%= terminesJour2 %> patient<%= terminesJour2 > 1 ? "s vus" : " vu" %>
              sur <%= dossiersEnvoyes.size() + terminesJour2 %> aujourd'hui
            </div>
          </div>
        </div>

      </div>

      <!-- Consultations récentes -->
      <div class="dash-panel" style="margin-top:1rem;">
        <div class="dpanel-head">
          <div class="dpanel-title">Consultations récentes</div>
          <a class="dpanel-action" href="dossiers">Voir tous →</a>
        </div>
        <div class="dpanel-body" style="padding:0;">
          <% if (patientsRecents.isEmpty()) { %>
          <div style="padding:2rem;text-align:center;color:var(--muted);font-size:13px;">
            Aucune consultation enregistrée.
          </div>
          <% } else { %>
          <table class="pt-table" style="width:100%">
            <thead>
              <tr>
                <th>Patient</th>
                <th>Diagnostic</th>
                <th>Date</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              <% for (Map<String,String> p : patientsRecents) { %>
              <tr>
                <td>
                  <span class="pt-av pt-av-b"><%= p.get("ini") %></span>
                  <%= p.get("nom") %>
                </td>
                <td><%= p.get("diag") %></td>
                <td><%= p.get("date") %></td>
                <td>
                  <a href="dossier-detail?id=<%= p.get("id") %>" class="dpanel-action">Dossier →</a>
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

<!-- ═══ MODAL NOUVELLE CONSULTATION ══════════════════════════════════════ -->
<div class="consult-overlay" id="consult-overlay" onclick="closeConsultOutside(event)">
  <div class="consult-box">
    <div class="consult-head">
      <div class="consult-title">Nouvelle consultation</div>
      <button class="consult-close" onclick="closeConsult()">✕</button>
    </div>
    <form method="post" action="consultation" id="consult-form">
      <input type="hidden" name="patientId" id="c-patient-id" value="">
      <input type="hidden" name="saId"      id="c-sa-id"      value="">
      <input type="hidden" name="referer"   id="c-referer"    value="">
      <div class="consult-body">

        <div class="consult-section">Consultation clinique</div>
        <div class="c-form-group">
          <label class="c-label">Motif</label>
          <input type="text" name="motif" class="c-input"
                 placeholder="Ex : douleurs abdominales, contrôle..." required>
        </div>
        <div class="c-form-group">
          <label class="c-label">Observations</label>
          <textarea name="observations" class="c-textarea" rows="3"
            placeholder="Examen clinique, signes observés..."></textarea>
        </div>
        <div class="c-form-group">
          <label class="c-label">Diagnostic</label>
          <textarea name="diagnostic" class="c-textarea" rows="2"
            placeholder="Diagnostic posé..."></textarea>
        </div>

        <div class="consult-section">Décision médicale</div>
        <div class="c-form-group">
          <label class="c-label">Décision médicale</label>
          <textarea name="decision" class="c-textarea" rows="2"
            placeholder="Suivi, orientation, arrêt de travail..."></textarea>
        </div>
        <div class="c-form-group">
          <label class="c-label">Acte technique réalisé</label>
          <input type="text" name="acte" class="c-input"
            placeholder="Ex : fibroscopie, biopsie, écho-endoscopie...">
        </div>

        <div class="consult-section">Médicaments prescrits</div>
        <div class="med-header">
          <span>Nom du médicament</span><span>Dosage</span><span>Durée</span><span></span>
        </div>
        <div id="med-list"></div>
        <button type="button" class="btn-add-med" onclick="addMedRow()">
          + Ajouter un médicament
        </button>

      </div>
      <div class="consult-footer">
        <button type="button" class="btn-cancel" onclick="closeConsult()">Annuler</button>
        <button type="submit" class="btn-save-consult">Enregistrer la consultation →</button>
      </div>
    </form>
  </div>
</div>

<script>
function openConsultModal(patientId, saId, referer) {
  document.getElementById('c-patient-id').value = patientId || '';
  document.getElementById('c-sa-id').value      = saId      || '';
  document.getElementById('c-referer').value    = referer   || 'dossier';
  document.getElementById('consult-form').reset();
  document.getElementById('med-list').innerHTML = '';
  document.getElementById('consult-overlay').classList.add('open');
}
function closeConsult() {
  document.getElementById('consult-overlay').classList.remove('open');
}
function closeConsultOutside(e) {
  if (e.target === document.getElementById('consult-overlay')) closeConsult();
}
function addMedRow() {
  var div = document.createElement('div');
  div.className = 'med-row';
  div.innerHTML =
    '<input type="text" name="med_nom"    placeholder="Médicament" required>' +
    '<input type="text" name="med_dosage" placeholder="Ex: 500mg">' +
    '<input type="text" name="med_duree"  placeholder="Ex: 7 jours">' +
    '<button type="button" class="btn-del-med" onclick="this.parentElement.remove()">×</button>';
  document.getElementById('med-list').appendChild(div);
}
</script>

</body>
</html>