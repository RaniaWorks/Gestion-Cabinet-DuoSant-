<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String initiales   = (String) request.getAttribute("initiales");

    int totalPatients     = request.getAttribute("totalPatients")     != null ? (int) request.getAttribute("totalPatients")     : 0;
    int consultationsJour = request.getAttribute("consultationsJour") != null ? (int) request.getAttribute("consultationsJour") : 0;
    int enAttenteJour     = request.getAttribute("enAttenteJour")     != null ? (int) request.getAttribute("enAttenteJour")     : 0;
    int consultationsMois = request.getAttribute("consultationsMois") != null ? (int) request.getAttribute("consultationsMois") : 0;
    int totalJour         = request.getAttribute("totalJour")         != null ? (int) request.getAttribute("totalJour")         : 0;
    int pourcentage       = request.getAttribute("pourcentage")       != null ? (int) request.getAttribute("pourcentage")       : 0;

    @SuppressWarnings("unchecked")
    List<Map<String,String>> listeAttente           = (List<Map<String,String>>) request.getAttribute("listeAttente");
    @SuppressWarnings("unchecked")
    List<Map<String,String>> dernieresConsultations = (List<Map<String,String>>) request.getAttribute("dernieresConsultations");
    if (listeAttente          == null) listeAttente          = new ArrayList<>();
    if (dernieresConsultations == null) dernieresConsultations = new ArrayList<>();

    String flashOk  = (String) request.getAttribute("flashOk");
    String flashErr = (String) request.getAttribute("flashErr");

    // Ordonnance
    boolean showOrdonnance = Boolean.TRUE.equals(request.getAttribute("showOrdonnance"));
    @SuppressWarnings("unchecked")
    List<Map<String,String>> ordMeds = (List<Map<String,String>>) request.getAttribute("ordonnanceMeds");
    String ordPatient = (String) request.getAttribute("ordonnancePatient");
    String ordMedecin = (String) request.getAttribute("ordonnanceMedecin");
    if (ordMeds == null) ordMeds = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté — Chirurgie Dentaire</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    /* ── Modal consultation ───────────────────────────────────────────── */
    .modal-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.4);z-index:300;align-items:center;justify-content:center;}
    .modal-overlay.open{display:flex;}
    .modal-box{background:var(--white);border-radius:12px;width:100%;max-width:660px;max-height:92vh;overflow-y:auto;box-shadow:0 24px 64px rgba(11,30,61,0.22);animation:modal-in .2s ease;}
    @keyframes modal-in{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:translateY(0)}}
    .modal-head{padding:1.25rem 1.5rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;position:sticky;top:0;background:var(--white);z-index:1;}
    .modal-title{font-family:var(--font-head);font-size:17px;font-weight:600;color:var(--navy);}
    .modal-badge{padding:3px 10px;border-radius:20px;font-size:11px;font-weight:600;margin-left:10px;background:#E3F2FD;color:#1565C0;}
    .modal-close{width:28px;height:28px;border-radius:6px;background:var(--cream);border:none;font-size:16px;color:var(--muted);cursor:pointer;}
    .modal-body{padding:1.5rem;display:flex;flex-direction:column;gap:14px;}
    .modal-footer{padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;align-items:center;justify-content:flex-end;gap:10px;position:sticky;bottom:0;background:var(--white);}
    .m-section{font-size:11px;text-transform:uppercase;letter-spacing:0.08em;color:#2E7DB8;font-weight:600;margin-top:4px;}
    .m-group{display:flex;flex-direction:column;gap:5px;}
    .m-label{font-size:11px;font-weight:500;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;}
    .m-input{width:100%;padding:10px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;box-sizing:border-box;}
    .m-input:focus{border-color:#2E7DB8;}
    .m-textarea{width:100%;padding:10px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;resize:vertical;line-height:1.6;box-sizing:border-box;}
    .m-textarea:focus{border-color:#2E7DB8;}
    .med-header{display:grid;grid-template-columns:1fr 130px 150px 32px;gap:8px;font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-bottom:4px;}
    .med-row{display:grid;grid-template-columns:1fr 130px 150px 32px;gap:8px;align-items:center;margin-bottom:6px;}
    .med-row input{padding:8px 10px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;width:100%;box-sizing:border-box;}
    .med-row input:focus{border-color:#2E7DB8;}
    .btn-del-med{width:28px;height:28px;border-radius:6px;background:#FFF0F0;border:1px solid #E8A8A8;color:#da3633;font-size:16px;cursor:pointer;display:flex;align-items:center;justify-content:center;flex-shrink:0;padding:0;}
    .btn-add-med{margin-top:4px;padding:8px 14px;border-radius:6px;border:1px dashed var(--cream2);background:transparent;font-size:12px;color:var(--muted);cursor:pointer;transition:all .2s;width:100%;text-align:left;}
    .btn-add-med:hover{border-color:#2E7DB8;color:#2E7DB8;}
    .btn-cancel{padding:9px 18px;border-radius:6px;border:1px solid var(--cream2);background:var(--white);font-size:13px;color:var(--muted);cursor:pointer;font-family:var(--font-body);}
    .btn-save-dent{padding:9px 22px;border-radius:6px;border:none;background:#2E7DB8;color:var(--white);font-size:13px;font-weight:500;cursor:pointer;font-family:var(--font-body);}
    .btn-save-dent:hover{background:#1c5e8a;}
    .type-badge-dent{padding:3px 10px;border-radius:4px;font-size:10px;font-weight:600;text-transform:uppercase;background:#E3F2FD;color:#1565C0;}
    /* Ordonnance */
    .ord-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:400;align-items:center;justify-content:center;}
    .ord-overlay.open{display:flex;}
    .ord-box{background:white;border-radius:10px;width:520px;max-height:90vh;overflow-y:auto;box-shadow:0 20px 60px rgba(0,0,0,0.25);}
    .ord-head{padding:1rem 1.5rem;border-bottom:1px solid #eee;display:flex;justify-content:space-between;align-items:center;}
    .ord-body{padding:1.5rem;}
    @media print{body>*:not(#print-ord){display:none !important;}#print-ord{display:block !important;position:static;}}
  </style>
</head>
<body>

<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="dashboard-dentiste">
    <img src="img/logo.png" alt="DuoSanté" style="width:75px;height:75px;object-fit:contain;">
    <div style="display:flex;flex-direction:column;line-height:1;">
      <span style="font-size:11px;color:rgba(255,255,255,.45);letter-spacing:.13em;text-transform:uppercase;font-weight:300;">Clinique Médicale</span>
      <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:23px;font-weight:600;color:#fff;">Duo<span style="color:#E8C96A;">Santé</span></span>
    </div>
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.45);">Dr. <%= medecinNom %> · Chirurgie Dentaire</span>
    <a class="nav-cta" href="logout" style="background:rgba(255,255,255,0.1);color:white;border:1px solid rgba(255,255,255,0.15);">Déconnexion</a>
  </div>
</nav>

<div class="dash-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Principal</div>
      <a class="dash-nav-item active" href="dashboard-dentiste">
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
      <div class="dash-user-av" style="background:rgba(46,125,184,0.25);color:#7EC8F0;"><%= initiales %></div>
      <div>
        <div class="dash-user-name">Dr. <%= medecinNom %></div>
        <div class="dash-user-role">Chirurgien Dentiste</div>
      </div>
    </div>
  </div>

  <!-- MAIN -->
  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Chirurgie Dentaire</div>
      <a href="dashboard-dentiste" style="font-size:12px;color:var(--muted);text-decoration:none;padding:6px 12px;border-radius:5px;border:1px solid var(--cream2);background:var(--white);">↻ Actualiser</a>
    </div>

    <div class="dash-body">

      <!-- Flash -->
      <% if (flashOk != null) { %>
      <div style="display:flex;align-items:center;gap:10px;padding:10px 16px;background:#E8F6F0;border:1px solid #A8D8C0;border-radius:8px;margin-bottom:1rem;font-size:13px;color:#1E5A3A;">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none"><circle cx="7" cy="7" r="6" stroke="#1E7A5A" stroke-width="1.2"/><path d="M4 7l2 2 4-4" stroke="#1E7A5A" stroke-width="1.4" stroke-linecap="round"/></svg>
        <%= flashOk %>
      </div>
      <% } %>
      <% if (flashErr != null) { %>
      <div style="display:flex;align-items:center;gap:10px;padding:10px 16px;background:#FFF0F0;border:1px solid #E8A8A8;border-radius:8px;margin-bottom:1rem;font-size:13px;color:#7A1E1E;">
        ✕ <%= flashErr %>
      </div>
      <% } %>

      <!-- KPIs -->
      <div class="kpi-grid">
        <div class="kpi">
          <div class="kpi-label">Patients total</div>
          <div class="kpi-val"><%= totalPatients %></div>
          <div class="kpi-trend trend-up">↑ dans la base</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Consultations</div>
          <div class="kpi-val" style="color:#2E7DB8;"><%= consultationsJour %></div>
          <div class="kpi-trend trend-up">↑ aujourd'hui</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">En attente</div>
          <div class="kpi-val" style="<%= enAttenteJour > 0 ? "color:#B87A1E;" : "" %>"><%= enAttenteJour %></div>
          <div class="kpi-trend <%= enAttenteJour > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteJour > 0 ? "↓ à traiter" : "✓ aucun" %>
          </div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Consultations ce mois</div>
          <div class="kpi-val"><%= consultationsMois %></div>
          <div class="kpi-trend trend-up">↑ ce mois-ci</div>
        </div>
      </div>

      <!-- GRILLE PRINCIPALE : liste d'attente + vue d'ensemble (même layout que gastro) -->
      <div class="dash-grid" id="attente">

        <!-- Liste d'attente -->
        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">
              Patients du jour
              <% if (!listeAttente.isEmpty()) { %>
              <span class="status-pill s-blue" style="margin-left:8px;"><%= listeAttente.size() %></span>
              <% } %>
            </div>
            <a class="dpanel-action" href="dossiers">Dossiers →</a>
          </div>
          <div class="dpanel-body" style="padding:0;">
            <% if (listeAttente.isEmpty()) { %>
            <div style="padding:2.5rem;text-align:center;color:var(--muted);font-size:13px;">
              <div style="font-size:32px;margin-bottom:8px;">🦷</div>
              Aucun patient en attente.
            </div>
            <% } else { %>
            <table class="pt-table" style="width:100%;">
              <thead>
                <tr>
                  <th>#</th>
                  <th>Patient</th>
                  <th>Motif</th>
                  <th>Heure</th>
                  <th>Type</th>
                  <th>Action</th>
                </tr>
              </thead>
              <tbody>
              <% int idx = 0; for (Map<String,String> d : listeAttente) { idx++; %>
              <tr>
                <td style="font-size:11px;font-weight:700;color:var(--muted);">#<%= idx %></td>
                <td>
                  <div style="display:flex;align-items:center;gap:8px;">
                    <span class="pt-av" style="background:#E3F2FD;color:#1565C0;"><%= d.get("ini") %></span>
                    <a href="dossier-detail?id=<%= d.get("id") %>" style="color:var(--navy);font-weight:500;text-decoration:none;font-size:13px;"><%= d.get("nom") %></a>
                  </div>
                </td>
                <td style="color:var(--muted);font-size:12px;max-width:140px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;"><%= d.get("motif") %></td>
                <td style="font-weight:500;color:var(--navy);"><%= d.get("heure") %></td>
                <td><span class="type-badge-dent">Consultation</span></td>
                <td style="white-space:nowrap;">
                  <button class="btn-save-dent"
                          style="font-size:11px;padding:5px 12px;cursor:pointer;border:none;font-family:var(--font-body);border-radius:4px;"
                          onclick="openConsultModal('<%= d.get("id") %>','<%= d.get("saId") %>','<%= d.get("nom").replace("'","\\'") %>')">
                    + Consultation
                  </button>
                  <a href="dossier-detail?id=<%= d.get("id") %>" class="dpanel-action" style="margin-left:6px;">Dossier →</a>
                </td>
              </tr>
              <% } %>
              </tbody>
            </table>
            <% } %>
          </div>
        </div>

        <!-- Vue d'ensemble (colonne droite — même que gastro) -->
        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">Vue d'ensemble — Aujourd'hui</div>
            <span class="dpanel-action" style="cursor:default;">Temps réel</span>
          </div>
          <div class="dpanel-body">
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;margin-bottom:1.5rem;">
              <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
                <div style="font-family:var(--font-head);font-size:28px;font-weight:700;color:var(--green);"><%= consultationsJour %></div>
                <div style="font-size:11px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-top:4px;">Traités</div>
              </div>
              <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
                <div style="font-family:var(--font-head);font-size:28px;font-weight:700;color:#2E7DB8;"><%= enAttenteJour %></div>
                <div style="font-size:11px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-top:4px;">En attente</div>
              </div>
            </div>
            <div style="margin-bottom:6px;display:flex;justify-content:space-between;font-size:12px;color:var(--muted);">
              <span>Progression du jour</span>
              <span style="font-weight:600;color:var(--navy);"><%= pourcentage %>%</span>
            </div>
            <div style="background:var(--cream2);border-radius:99px;height:8px;overflow:hidden;">
              <div style="background:#2E7DB8;height:100%;width:<%= pourcentage %>%;border-radius:99px;transition:width 0.3s;"></div>
            </div>
            <div style="margin-top:1rem;font-size:12px;color:var(--muted);text-align:center;">
              <%= consultationsJour %> patient<%= consultationsJour > 1 ? "s vus" : " vu" %>
              sur <%= totalJour %> aujourd'hui
              · <span style="color:#2E7DB8;"><%= consultationsJour %> consult.</span>
            </div>
          </div>
        </div>

      </div><!-- /dash-grid -->

      <!-- Consultations récentes (pleine largeur, comme gastro) -->
      <div class="dash-panel" style="margin-top:1rem;">
        <div class="dpanel-head">
          <div class="dpanel-title">Consultations récentes</div>
          <a class="dpanel-action" href="dossiers">Voir tous →</a>
        </div>
        <div class="dpanel-body" style="padding:0;">
          <% if (dernieresConsultations.isEmpty()) { %>
          <div style="padding:2rem;text-align:center;color:var(--muted);font-size:13px;">Aucune consultation enregistrée.</div>
          <% } else { %>
          <table class="pt-table" style="width:100%;">
            <thead>
              <tr><th>Patient</th><th>Diagnostic</th><th>Date</th><th></th></tr>
            </thead>
            <tbody>
              <% for (Map<String,String> p : dernieresConsultations) { %>
              <tr>
                <td>
                  <div style="display:flex;align-items:center;gap:8px;">
                    <span class="pt-av" style="background:#E3F2FD;color:#1565C0;"><%= p.get("ini") %></span>
                    <span style="font-weight:500;color:var(--navy);"><%= p.get("nom") %></span>
                  </div>
                </td>
                <td style="color:var(--muted);font-size:12px;max-width:200px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;"><%= p.get("diag") %></td>
                <td style="color:var(--muted);font-size:12px;"><%= p.get("date") %></td>
                <td><a href="dossier-detail?id=<%= p.get("id") %>" class="dpanel-action">Dossier →</a></td>
              </tr>
              <% } %>
            </tbody>
          </table>
          <% } %>
        </div>
      </div>

    </div><!-- /dash-body -->
  </div><!-- /dash-main -->
</div><!-- /dash-layout -->


<!-- ═══ MODAL CONSULTATION ════════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-consult" onclick="closeOutside(event,'modal-consult')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">
        Nouvelle consultation — <span id="c-patient-name" style="color:#2E7DB8;"></span>
        <span class="modal-badge">🦷 Dentaire</span>
      </div>
      <button class="modal-close" onclick="closeModal('modal-consult')">✕</button>
    </div>
    <form method="post" action="consultation" id="form-consult">
      <input type="hidden" name="patientId" id="c-patient-id">
      <input type="hidden" name="saId"      id="c-sa-id">
      <input type="hidden" name="referer"   id="c-referer" value="dashboard">
      <div class="modal-body">
        <div class="m-section">Consultation clinique</div>
        <div class="m-group">
          <label class="m-label">Motif *</label>
          <input type="text" name="motif" class="m-input" placeholder="Ex : douleur dentaire, carie, détartrage..." required>
        </div>
        <div class="m-group">
          <label class="m-label">Observations</label>
          <textarea name="observations" class="m-textarea" rows="3" placeholder="Examen clinique, état bucco-dentaire..."></textarea>
        </div>
        <div class="m-group">
          <label class="m-label">Diagnostic</label>
          <textarea name="diagnostic" class="m-textarea" rows="2" placeholder="Diagnostic posé..."></textarea>
        </div>
        <div class="m-section">Décision médicale</div>
        <div class="m-group">
          <label class="m-label">Décision</label>
          <textarea name="decision" class="m-textarea" rows="2" placeholder="Suivi, extraction, obturation..."></textarea>
        </div>
        <div class="m-group">
          <label class="m-label">Acte technique réalisé</label>
          <input type="text" name="acte" class="m-input" placeholder="Ex : détartrage, extraction, soin canalaire...">
        </div>
        <div class="m-section">Traitement prescrit</div>
        <div class="med-header">
          <span>Médicament</span><span>Dosage</span><span>Date de fin</span><span></span>
        </div>
        <div id="c-med-list"></div>
        <button type="button" class="btn-add-med" onclick="addMedRow('c-med-list')">+ Ajouter un médicament</button>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal('modal-consult')">Annuler</button>
        <button type="submit" class="btn-save-dent">Enregistrer & Retirer</button>
      </div>
    </form>
  </div>
</div>


<!-- ═══ MODAL ORDONNANCE ════════════════════════════════════════════════════ -->
<% if (showOrdonnance && !ordMeds.isEmpty()) { %>
<div class="ord-overlay open" id="ord-overlay">
  <div class="ord-box">
    <div class="ord-head">
      <strong style="font-family:var(--font-head);color:var(--navy);">Ordonnance médicale</strong>
      <div style="display:flex;gap:8px;">
        <button onclick="printOrdoDent()" style="padding:7px 14px;border-radius:6px;background:#2E7DB8;color:white;border:none;cursor:pointer;font-size:12px;">🖨 Imprimer</button>
        <button onclick="document.getElementById('ord-overlay').classList.remove('open')"
                style="padding:7px 14px;border-radius:6px;background:var(--cream);border:none;cursor:pointer;font-size:12px;">Fermer</button>
      </div>
    </div>
    <div class="ord-body" id="print-ord">
      <div style="border-bottom:2px solid #2E7DB8;padding-bottom:12px;margin-bottom:16px;">
        <div style="font-family:var(--font-head);font-size:18px;font-weight:700;color:#2E7DB8;">Clinique DuoSanté</div>
        <div style="font-size:12px;color:var(--muted);">Chirurgie Dentaire</div>
        <div style="font-size:12px;color:var(--navy);margin-top:4px;">Dr. <%= ordMedecin %></div>
      </div>
      <div style="background:var(--cream);border-radius:6px;padding:10px 14px;margin-bottom:16px;font-size:13px;">
        <strong>Patient :</strong> <%= ordPatient %><br>
        <strong>Date :</strong> <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(new java.util.Date()) %>
      </div>
      <div style="font-size:12px;font-weight:600;text-transform:uppercase;letter-spacing:0.08em;color:#2E7DB8;margin-bottom:10px;">Prescription</div>
      <% int numMed = 1; for (Map<String,String> m : ordMeds) { %>
      <div style="padding:10px 0;border-bottom:1px solid var(--cream2);font-size:13px;">
        <strong><%= numMed++ %>. <%= m.get("nom") %></strong>
        <% if (m.get("dosage") != null && !m.get("dosage").isEmpty()) { %> — <%= m.get("dosage") %><% } %>
        <% if (m.get("dateFin") != null && !m.get("dateFin").isEmpty()) { %>
          <span style="color:var(--muted);font-size:12px;"> (jusqu'au <%= m.get("dateFin") %>)</span>
        <% } %>
      </div>
      <% } %>
      <div style="margin-top:2rem;display:flex;justify-content:flex-end;">
        <div style="width:160px;text-align:center;">
          <div style="height:50px;border-bottom:1px solid #ccc;margin-bottom:6px;"></div>
          <div style="font-size:11px;color:var(--muted);">Signature &amp; Cachet</div>
        </div>
      </div>
    </div>
  </div>
</div>
<% } %>


<script>
function openConsultModal(patientId, saId, patientNom) {
  document.getElementById('c-patient-id').value  = patientId || '';
  document.getElementById('c-sa-id').value        = saId      || '';
  document.getElementById('c-patient-name').textContent = patientNom || '';
  document.getElementById('c-med-list').innerHTML = '';
  document.getElementById('form-consult').querySelectorAll('input:not([type=hidden]),textarea').forEach(function(el){ el.value=''; });
  document.getElementById('modal-consult').classList.add('open');
}
function closeModal(id) { document.getElementById(id).classList.remove('open'); }
function closeOutside(e, id) { if (e.target.id === id) closeModal(id); }
function addMedRow(containerId) {
  var div = document.createElement('div');
  div.className = 'med-row';
  div.innerHTML =
    '<input type="text" name="med_nom"     placeholder="Médicament" required>' +
    '<input type="text" name="med_dosage"  placeholder="Ex: 500mg">' +
    '<input type="date" name="med_date_fin">' +
    '<button type="button" class="btn-del-med" onclick="this.parentElement.remove()">×</button>';
  document.getElementById(containerId).appendChild(div);
}
function printOrdoDent() {
	  var content = document.getElementById('print-ord').innerHTML;
	  var w = window.open('', '', 'width=700,height=900');
	  w.document.write('<html><head><title>Ordonnance</title><style>');
	  w.document.write('body{font-family:Arial,sans-serif;padding:2rem;color:#0B1E3D;}');
	  w.document.write('strong{font-weight:600;}');
	  w.document.write('</style></head><body>');
	  w.document.write(content);
	  w.document.write('</body></html>');
	  w.document.close();
	  w.focus();
	  setTimeout(function(){ w.print(); }, 300);
	}
</script>

</body>
</html>
