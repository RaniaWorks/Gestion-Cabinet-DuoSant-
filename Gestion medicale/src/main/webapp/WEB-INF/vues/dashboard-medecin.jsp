<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String initiales   = (String) request.getAttribute("initiales");

    int totalPatients     = (Integer) request.getAttribute("totalPatients");
    int consultationsJour = (Integer) request.getAttribute("consultationsJour");
    int examensJour       = (Integer) request.getAttribute("examensJour");
    int enAttenteJour     = (Integer) request.getAttribute("enAttenteJour");
    int totalOrdonnances  = (Integer) request.getAttribute("totalOrdonnances");
    int terminesJour      = (Integer) request.getAttribute("terminesJour");
    int totalJour         = (Integer) request.getAttribute("totalJour");
    int pourcentage       = (Integer) request.getAttribute("pourcentage");

    String flashOk  = (String) request.getAttribute("flashOk");
    String flashErr = (String) request.getAttribute("flashErr");

    List<Map<String,String>> listeAttente          = (List<Map<String,String>>) request.getAttribute("listeAttente");
    List<Map<String,String>> dernieresConsultations = (List<Map<String,String>>) request.getAttribute("dernieresConsultations");
    if (listeAttente          == null) listeAttente          = new ArrayList<>();
    if (dernieresConsultations == null) dernieresConsultations = new ArrayList<>();

    // Gestion du pop-up d'impression automatique après soumission
    boolean showOrdonnance = Boolean.TRUE.equals(request.getAttribute("showOrdonnance"));
    List<Map<String,String>> ordMeds    = showOrdonnance ? (List<Map<String,String>>) request.getAttribute("ordonnanceMeds")    : null;
    List<String>             ordExamens = showOrdonnance ? (List<String>)             request.getAttribute("ordonnanceExamens") : null;
    String ordPatient    = showOrdonnance ? (String) request.getAttribute("ordonnancePatient")    : "";
    String ordMedecin    = showOrdonnance ? (String) request.getAttribute("ordonnanceMedecin")    : "";
    String ordType       = showOrdonnance ? (String) request.getAttribute("ordonnanceType")       : "";
    String ordTypeExamen = showOrdonnance ? (String) request.getAttribute("ordonnanceTypeExamen") : "";
    if (ordMeds    == null) ordMeds    = new ArrayList<>();
    if (ordExamens == null) ordExamens = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté – Gastroentérologue</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    /* ── Modales ──────────────────────────────────────────── */
    .modal-overlay {
      display: none; position: fixed; inset: 0;
      background: rgba(0,0,0,0.4); z-index: 300;
      align-items: center; justify-content: center;
    }
    .modal-overlay.open { display: flex; }
    .modal-box {
      background: var(--white); border-radius: 12px;
      width: 100%; max-width: 660px; max-height: 92vh;
      overflow-y: auto;
      box-shadow: 0 24px 64px rgba(11,30,61,0.22);
      animation: modal-in 0.2s ease;
    }
    @keyframes modal-in {
      from { opacity:0; transform: translateY(14px); }
      to   { opacity:1; transform: translateY(0); }
    }
    .modal-head {
      padding: 1.25rem 1.5rem;
      border-bottom: 1px solid var(--cream2);
      display: flex; align-items: center; justify-content: space-between;
      position: sticky; top: 0; background: var(--white); z-index: 1;
    }
    .modal-title { font-family: var(--font-head); font-size: 17px; font-weight: 600; color: var(--navy); }
    .modal-badge {
      padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 600;
      margin-left: 10px;
    }
    .badge-consult { background: #EEF3FB; color: #0B3D91; }
    .badge-examen  { background: #E8F6F0; color: #1E5A3A; }
    .modal-close {
      width: 28px; height: 28px; border-radius: 6px;
      background: var(--cream); border: none; font-size: 16px;
      color: var(--muted); cursor: pointer;
    }
    .modal-body   { padding: 1.5rem; display: flex; flex-direction: column; gap: 14px; }
    .modal-footer {
      padding: 1rem 1.5rem; border-top: 1px solid var(--cream2);
      display: flex; align-items: center; justify-content: flex-end; gap: 10px;
      position: sticky; bottom: 0; background: var(--white);
    }
    .m-section {
      font-size: 11px; text-transform: uppercase;
      letter-spacing: 0.08em; color: var(--gold); font-weight: 600; margin-top: 4px;
    }
    .m-group { display: flex; flex-direction: column; gap: 5px; }
    .m-label {
      font-size: 11px; font-weight: 500;
      color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em;
    }
    .m-input {
      width: 100%; padding: 10px 12px;
      border: 1px solid var(--cream2); border-radius: 6px;
      font-size: 13px; color: var(--navy); font-family: var(--font-body);
      outline: none; box-sizing: border-box;
    }
    .m-input:focus  { border-color: var(--navy); }
    .m-textarea {
      width: 100%; padding: 10px 12px;
      border: 1px solid var(--cream2); border-radius: 6px;
      font-size: 13px; color: var(--navy); font-family: var(--font-body);
      outline: none; resize: vertical; line-height: 1.6; box-sizing: border-box;
    }
    .m-textarea:focus { border-color: var(--navy); }

    /* Lignes médicaments */
    .med-header {
      display: grid; grid-template-columns: 1fr 130px 150px 32px;
      gap: 8px; font-size: 10px; color: var(--muted);
      text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 4px;
    }
    .med-row {
      display: grid; grid-template-columns: 1fr 130px 150px 32px;
      gap: 8px; align-items: center; margin-bottom: 6px;
    }
    .med-row input {
      padding: 8px 10px; border: 1px solid var(--cream2);
      border-radius: 6px; font-size: 13px; color: var(--navy);
      font-family: var(--font-body); outline: none;
      width: 100%; box-sizing: border-box;
    }
    .med-row input:focus { border-color: var(--navy); }
    .btn-del-med {
      width: 28px; height: 28px; border-radius: 6px;
      background: #FFF0F0; border: 1px solid #E8A8A8;
      color: #da3633; font-size: 16px; cursor: pointer;
      display: flex; align-items: center; justify-content: center;
      flex-shrink: 0; padding: 0;
    }
    .btn-add-med {
      margin-top: 4px; padding: 8px 14px; border-radius: 6px;
      border: 1px dashed var(--cream2); background: transparent;
      font-size: 12px; color: var(--muted); cursor: pointer;
      transition: all 0.2s; width: 100%; text-align: left;
    }
    .btn-add-med:hover { border-color: var(--navy); color: var(--navy); }

    /* Lignes examens prescrits */
    .exam-row {
      display: grid; grid-template-columns: 1fr 32px;
      gap: 8px; align-items: center; margin-bottom: 6px;
    }
    .exam-row input {
      padding: 8px 10px; border: 1px solid var(--cream2);
      border-radius: 6px; font-size: 13px; color: var(--navy);
      font-family: var(--font-body); outline: none;
      width: 100%; box-sizing: border-box;
    }
    .exam-row input:focus { border-color: var(--navy); }

    .btn-cancel {
      padding: 9px 18px; border-radius: 6px;
      border: 1px solid var(--cream2); background: var(--white);
      font-size: 13px; color: var(--muted); cursor: pointer; font-family: var(--font-body);
    }
    .btn-save {
      padding: 9px 22px; border-radius: 6px; border: none;
      background: var(--navy); color: var(--white);
      font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font-body);
    }
    .btn-save:hover { background: var(--navy3); }

    /* Type badge dans liste d'attente */
    .type-badge {
      padding: 3px 10px; border-radius: 4px;
      font-size: 10px; font-weight: 600; text-transform: uppercase;
    }
    .type-consult { background: #EEF3FB; color: #0B3D91; }
    .type-examen  { background: #E8F6F0; color: #1E5A3A; }

    /* ── Ordonnance impression ─────────────────────────────── */
    .print-overlay {
      display: none; position: fixed; inset: 0;
      background: rgba(0,0,0,0.5); z-index: 400;
      align-items: center; justify-content: center;
    }
    .print-overlay.open { display: flex; }
    .print-box {
      background: white; border-radius: 8px;
      width: 100%; max-width: 680px; max-height: 90vh;
      overflow-y: auto; padding: 2rem;
      box-shadow: 0 24px 64px rgba(0,0,0,0.3);
    }
    .print-actions {
      display: flex; gap: 10px; justify-content: flex-end;
      margin-bottom: 1.5rem;
    }
    .btn-print {
      padding: 9px 20px; border-radius: 6px;
      background: var(--navy); color: white; border: none;
      font-size: 13px; font-weight: 500; cursor: pointer;
    }
    .btn-close-print {
      padding: 9px 16px; border-radius: 6px;
      border: 1px solid var(--cream2); background: white;
      font-size: 13px; color: var(--muted); cursor: pointer;
    }

    /* Template ordonnance */
    @media print {
      body * { visibility: hidden !important; }
      #ordonnance-print, #ordonnance-print * { visibility: visible !important; }
      #ordonnance-print { position: fixed; inset: 0; padding: 2cm; }
      .print-actions { display: none !important; }
    }
    .ord-header {
      display: flex; justify-content: space-between;
      border-bottom: 2px solid #0B1E3D; padding-bottom: 1rem; margin-bottom: 1.5rem;
    }
    .ord-clinic-name { font-size: 20px; font-weight: 700; color: #0B1E3D; }
    .ord-clinic-sub  { font-size: 12px; color: #6B7A8D; margin-top: 4px; }
    .ord-doc-name    { font-size: 14px; font-weight: 600; color: #0B1E3D; text-align: right; }
    .ord-doc-spec    { font-size: 12px; color: #6B7A8D; text-align: right; }
    .ord-patient-box {
      background: #F8F6F1; border-radius: 6px;
      padding: 12px 16px; margin-bottom: 1.5rem;
      display: flex; gap: 2rem;
    }
    .ord-patient-field strong { display: block; font-size: 10px; color: #6B7A8D; text-transform: uppercase; letter-spacing: 0.06em; }
    .ord-patient-field span   { font-size: 13px; color: #0B1E3D; font-weight: 500; }
    .ord-rx { font-size: 28px; font-weight: 700; color: #0B1E3D; margin-bottom: 1rem; }
    .ord-med-item {
      display: flex; align-items: flex-start; gap: 12px;
      padding: 10px 0; border-bottom: 1px dashed #EDE9E0;
    }
    .ord-med-num {
      width: 24px; height: 24px; border-radius: 50%;
      background: #0B1E3D; color: white;
      font-size: 11px; font-weight: 700;
      display: flex; align-items: center; justify-content: center;
      flex-shrink: 0; margin-top: 1px;
    }
    .ord-med-name   { font-size: 14px; font-weight: 600; color: #0B1E3D; }
    .ord-med-detail { font-size: 12px; color: #6B7A8D; margin-top: 2px; }
    .ord-examen-item {
      display: flex; align-items: center; gap: 10px;
      padding: 8px 0; border-bottom: 1px dashed #EDE9E0;
    }
    .ord-examen-bullet {
      width: 8px; height: 8px; border-radius: 50%;
      background: #C9A84C; flex-shrink: 0;
    }
    .ord-signature {
      margin-top: 3rem; display: flex; justify-content: flex-end;
    }
    .ord-sign-box {
      width: 200px; border: 1px solid #EDE9E0;
      border-radius: 6px; padding: 1rem; text-align: center;
    }
    .ord-sign-label { font-size: 11px; color: #6B7A8D; margin-bottom: 2.5rem; }
    .ord-sign-line  { border-top: 1px solid #0B1E3D; padding-top: 6px; font-size: 12px; font-weight: 500; }
  </style>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600&display=swap" rel="stylesheet">
</head>
<body>

<nav class="site-nav">
  <a class="nav-logo" href="dashboard-medecin">
    <img src="img/logo.png" alt="DuoSanté" style="width:75px;height:75px;object-fit:contain;">
    <div style="display:flex;flex-direction:column;line-height:1;">
      <span style="font-size:11px;color:rgba(255,255,255,.45);letter-spacing:.13em;text-transform:uppercase;font-weight:300;">Clinique Médicale</span>
      <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:23px;font-weight:600;color:#fff;">Duo<span style="color:#E8C96A;">Santé</span></span>
    </div>
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.45);">
      Dr. <%= medecinNom %> · Gastroentérologie
    </span>
    <a class="nav-cta" href="logout"
       style="background:rgba(255,255,255,0.1);color:white;border:1px solid rgba(255,255,255,0.15);">
      Déconnexion
    </a>
  </div>
</nav>

<div class="dash-layout">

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
        <div class="dash-user-name">Dr. <%= medecinNom %></div>
        <div class="dash-user-role">Gastroentérologue</div>
      </div>
    </div>
  </div>

  <div class="dash-main">
    <div class="dash-topbar">
      <div class="dash-page-title">Tableau de bord — Gastroentérologie</div>
      <a href="dashboard-medecin"
         style="font-size:12px;color:var(--muted);text-decoration:none;
                padding:6px 12px;border-radius:5px;border:1px solid var(--cream2);
                background:var(--white);">
        ↻ Actualiser
      </a>
    </div>

    <div class="dash-body">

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

      <div class="kpi-grid">
        <div class="kpi">
          <div class="kpi-label">Patients total</div>
          <div class="kpi-val"><%= totalPatients %></div>
          <div class="kpi-trend trend-up">↑ dans la base</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Consultations</div>
          <div class="kpi-val" style="color:#0B3D91;"><%= consultationsJour %></div>
          <div class="kpi-trend trend-up">↑ aujourd'hui</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">Examens réalisés</div>
          <div class="kpi-val" style="color:#1E7A5A;"><%= examensJour %></div>
          <div class="kpi-trend trend-up">↑ aujourd'hui</div>
        </div>
        <div class="kpi">
          <div class="kpi-label">En attente</div>
          <div class="kpi-val" style="<%= enAttenteJour > 0 ? "color:#B87A1E;" : "" %>">
            <%= enAttenteJour %>
          </div>
          <div class="kpi-trend <%= enAttenteJour > 0 ? "trend-down" : "trend-up" %>">
            <%= enAttenteJour > 0 ? "↓ à traiter" : "✓ aucun" %>
          </div>
        </div>
      </div>

      <div class="dash-grid" id="attente">

        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">
              Patients du jour
              <% if (!listeAttente.isEmpty()) { %>
              <span class="status-pill s-amber" style="margin-left:8px;">
                <%= listeAttente.size() %>
              </span>
              <% } %>
            </div>
            <a class="dpanel-action" href="dossiers">Dossiers →</a>
          </div>
          <div class="dpanel-body" style="padding:0;">
            <% if (listeAttente.isEmpty()) { %>
            <div style="padding:2.5rem;text-align:center;color:var(--muted);font-size:13px;">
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
              <% int idx = 0;
                 for (Map<String,String> d : listeAttente) {
                   boolean isExamen = "examen".equals(d.get("type"));
                   idx++;
              %>
              <tr>
                <td style="font-size:11px;font-weight:700;color:var(--muted);">#<%= idx %></td>
                <td>
                  <div style="display:flex;align-items:center;gap:8px;">
                    <span class="pt-av pt-av-b"><%= d.get("ini") %></span>
                    <a href="dossier-detail?id=<%= d.get("id") %>"
                       style="color:var(--navy);font-weight:500;text-decoration:none;font-size:13px;">
                      <%= d.get("nom") %>
                    </a>
                  </div>
                </td>
                <td style="color:var(--muted);font-size:12px;max-width:140px;
                           white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
                  <%= d.get("motif") %>
                </td>
                <td style="font-weight:500;color:var(--navy);"><%= d.get("heure") %></td>
                <td>
                  <span class="type-badge <%= isExamen ? "type-examen" : "type-consult" %>">
                    <%= (d.get("sousType") != null && !d.get("sousType").isEmpty())
                        ? d.get("sousType").toUpperCase()
                        : (isExamen ? "EXAMEN" : "CONSULTATION") %>
                  </span>
                </td>
                <td style="white-space:nowrap;">
                  <% if (isExamen) { %>
                  <button class="btn-gold"
                          style="font-size:11px;padding:5px 12px;cursor:pointer;
                                 border:none;font-family:var(--font-body);
                                 background:#1E7A5A; color:white; border-radius:4px;"
                          onclick="openExamenModal('<%= d.get("id") %>','<%= d.get("saId") %>','<%= d.get("nom").replace("'","\\'") %>')">
                    + Examen
                  </button>
                  <% } else { %>
                  <button class="btn-gold"
                          style="font-size:11px;padding:5px 12px;cursor:pointer;
                                 border:none;font-family:var(--font-body); border-radius:4px;"
                          onclick="openConsultModal('<%= d.get("id") %>','<%= d.get("saId") %>','<%= d.get("nom").replace("'","\\'") %>')">
                    + Consultation
                  </button>
                  <% } %>
                  <a href="dossier-detail?id=<%= d.get("id") %>"
                     class="dpanel-action" style="margin-left:6px;">Dossier →</a>
                </td>
              </tr>
              <% } %>
              </tbody>
            </table>
            <% } %>
          </div>
        </div>

        <div class="dash-panel">
          <div class="dpanel-head">
            <div class="dpanel-title">Vue d'ensemble — Aujourd'hui</div>
            <span class="dpanel-action" style="cursor:default;">Temps réel</span>
          </div>
          <div class="dpanel-body">
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;margin-bottom:1.5rem;">
              <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
                <div style="font-family:var(--font-head);font-size:28px;font-weight:700;color:var(--green);">
                  <%= terminesJour %>
                </div>
                <div style="font-size:11px;color:var(--muted);text-transform:uppercase;
                            letter-spacing:0.06em;margin-top:4px;">Traités</div>
              </div>
              <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
                <div style="font-family:var(--font-head);font-size:28px;font-weight:700;color:var(--amber);">
                  <%= enAttenteJour %>
                </div>
                <div style="font-size:11px;color:var(--muted);text-transform:uppercase;
                            letter-spacing:0.06em;margin-top:4px;">En attente</div>
              </div>
            </div>
            <div style="margin-bottom:6px;display:flex;justify-content:space-between;
                        font-size:12px;color:var(--muted);">
              <span>Progression du jour</span>
              <span style="font-weight:600;color:var(--navy);"><%= pourcentage %>%</span>
            </div>
            <div style="background:var(--cream2);border-radius:99px;height:8px;overflow:hidden;">
              <div style="background:var(--green);height:100%;width:<%= pourcentage %>%;
                          border-radius:99px;transition:width 0.3s;"></div>
            </div>
            <div style="margin-top:1rem;font-size:12px;color:var(--muted);text-align:center;">
              <%= terminesJour %> patient<%= terminesJour > 1 ? "s vus" : " vu" %>
              sur <%= totalJour %> aujourd'hui
              · <span style="color:var(--gold);">
                <%= consultationsJour %> consult.
              </span>
              + <span style="color:#1E7A5A;">
                <%= examensJour %> examen<%= examensJour > 1 ? "s" : "" %>
              </span>
            </div>
          </div>
        </div>
      </div>

      <div class="dash-panel" style="margin-top:1rem;">
        <div class="dpanel-head">
          <div class="dpanel-title">Consultations récentes</div>
          <a class="dpanel-action" href="dossiers">Voir tous →</a>
        </div>
        <div class="dpanel-body" style="padding:0;">
          <% if (dernieresConsultations.isEmpty()) { %>
          <div style="padding:2rem;text-align:center;color:var(--muted);font-size:13px;">
            Aucune consultation enregistrée.
          </div>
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
                    <span class="pt-av pt-av-b"><%= p.get("ini") %></span>
                    <span style="font-weight:500;color:var(--navy);"><%= p.get("nom") %></span>
                  </div>
                </td>
                <td style="color:var(--muted);font-size:12px;max-width:200px;
                           white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
                  <%= p.get("diag") %>
                </td>
                <td style="color:var(--muted);font-size:12px;"><%= p.get("date") %></td>
                <td>
                  <a href="dossier-detail?id=<%= p.get("id") %>" class="dpanel-action">
                    Dossier →
                  </a>
                </td>
              </tr>
              <% } %>
            </tbody>
          </table>
          <% } %>
        </div>
      </div>

    </div></div></div><div class="modal-overlay" id="modal-consult" onclick="closeOutside(event,'modal-consult')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">
        Nouvelle consultation — <span id="c-patient-name" style="color:var(--gold)"></span>
        <span class="modal-badge badge-consult">Gastro</span>
      </div>
      <button class="modal-close" onclick="closeModal('modal-consult')">✕</button>
    </div>
    <form method="post" action="consultation" id="form-consult">
      <input type="hidden" name="patientId" id="c-patient-id">
      <input type="hidden" name="saId"      id="c-sa-id">
      <input type="hidden" name="referer"   id="c-referer" value="dashboard">
      <div class="modal-body">
        <div class="m-section">Informations cliniques</div>
        <div class="m-group">
          <label class="m-label">Motif *</label>
          <input type="text" name="motif" class="m-input" placeholder="Ex : douleurs abdominales, suivi..." required>
        </div>
        <div class="m-group">
          <label class="m-label">Observations</label>
          <textarea name="observations" class="m-textarea" rows="3" placeholder="Examen clinique, signes observés…"></textarea>
        </div>
        <div class="m-group">
          <label class="m-label">Diagnostic</label>
          <textarea name="diagnostic" class="m-textarea" rows="2" placeholder="Diagnostic posé…"></textarea>
        </div>
        <div class="m-section">Décision médicale</div>
        <div class="m-group">
          <label class="m-label">Décision</label>
          <textarea name="decision" class="m-textarea" rows="2" placeholder="Suivi, orientation, arrêt de travail…"></textarea>
        </div>
        <div class="m-group">
          <label class="m-label">Acte technique réalisé</label>
          <input type="text" name="acte" class="m-input" placeholder="Ex : fibroscopie, biopsie, écho-endoscopie…">
        </div>
        
        <div class="m-section">Traitement prescrit</div>
        <div class="med-header">
          <span>Médicament</span><span>Dosage</span><span>Date de fin</span><span></span>
        </div>
        <div id="c-med-list"></div>
        <button type="button" class="btn-add-med" onclick="addMedRow('c-med-list')">
          + Ajouter un médicament
        </button>
        
        <div class="m-section" style="margin-top:8px;">Examens prescrits</div>
        <div id="c-exam-list"></div>
        <button type="button" class="btn-add-med" onclick="addExamRow('c-exam-list')">
          + Demander un examen externe
        </button>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal('modal-consult')">Annuler</button>
        <button type="submit" class="btn-save">Enregistrer & Retirer</button>
      </div>
    </form>
  </div>
</div>


<div class="modal-overlay" id="modal-examen" onclick="closeOutside(event,'modal-examen')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">
        Compte-rendu d'examen — <span id="e-patient-name" style="color:var(--gold)"></span>
        <span class="modal-badge badge-examen">Gastro</span>
      </div>
      <button class="modal-close" onclick="closeModal('modal-examen')">✕</button>
    </div>
    <form method="post" action="examen" id="form-examen">
      <input type="hidden" name="patientId" id="e-patient-id">
      <input type="hidden" name="saId"      id="e-sa-id">
      <input type="hidden" name="referer"   id="e-referer" value="dashboard">
      <div class="modal-body">
        <div class="m-section">Informations examen</div>
        <div class="m-group">
          <label class="m-label">Type d'examen *</label>
          <select name="type_examen" class="m-input" style="cursor:pointer;" required>
            <option value="">-- Choisir --</option>
            <option value="Fibroscopie (FOGD)">Fibroscopie (FOGD)</option>
            <option value="Coloscopie">Coloscopie</option>
            <option value="Écho-endoscopie">Écho-endoscopie</option>
            <option value="Biopsie">Biopsie</option>
            <option value="Manométrie">Manométrie</option>
            <option value="Autre">Autre</option>
          </select>
        </div>
        <div class="m-group">
          <label class="m-label">Observations</label>
          <textarea name="observations" class="m-textarea" rows="3" placeholder="Déroulement, préparation, notes…"></textarea>
        </div>
        <div class="m-group">
          <label class="m-label">Résultats</label>
          <textarea name="resultats" class="m-textarea" rows="3" placeholder="Résultats de l'examen, conclusions…"></textarea>
        </div>
        
        <div class="m-section">Traitement consécutif (Optionnel)</div>
        <div class="med-header">
          <span>Médicament</span><span>Dosage</span><span>Date de fin</span><span></span>
        </div>
        <div id="e-med-list"></div>
        <button type="button" class="btn-add-med" onclick="addMedRow('e-med-list')">
          + Ajouter un médicament
        </button>
        <div class="m-section" style="margin-top:8px;">Examens complémentaires demandés</div>
<div id="e-exam-list"></div>
<button type="button" class="btn-add-med" onclick="addExamDemRow('e-exam-list')">
  + Demander un examen complémentaire
</button>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal('modal-examen')">Annuler</button>
        <button type="submit" class="btn-save" style="background:#1E7A5A;">Enregistrer l'examen</button>
      </div>
    </form>
  </div>
</div>


<div class="print-overlay <% if(showOrdonnance){ %>open<% } %>" id="modal-print">
  <div class="print-box">
    <div class="print-actions">
      <button class="btn-close-print" onclick="closePrintModal()">Fermer</button>
      <button class="btn-print" onclick="window.print()">🖨️ Imprimer l'ordonnance</button>
    </div>
    
    <div id="ordonnance-print">
      <div class="ord-header">
        <div>
          <div class="ord-clinic-name">Clinique DuoSanté</div>
          <div class="ord-clinic-sub">Service Gastroentérologie & Hépatologie</div>
        </div>
        <div>
          <div class="ord-doc-name">Dr. <%= ordMedecin %></div>
          <div class="ord-doc-spec">Spécialiste en Gastroentérologie</div>
        </div>
      </div>
      
      <div class="ord-patient-box">
        <div class="ord-patient-field">
          <strong>Patient</strong>
          <span><%= ordPatient %></span>
        </div>
        <div class="ord-patient-field">
          <strong>Date d'émission</strong>
          <span><%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(new java.util.Date()) %></span>
        </div>
        <div class="ord-patient-field">
          <strong>Type</strong>
          <span>Ordonnance de <%= ordType %></span>
        </div>
      </div>
      
      <div class="ord-rx">Rx</div>
      
      <div style="min-height: 220px;">
       <% if (!ordExamens.isEmpty()) { %>
  <div style="font-size: 13px; font-weight: 600; color: #0B1E3D; margin-bottom: 10px;">
    Examens complémentaires demandés :
  </div>
  <% for(String ex : ordExamens) { %>
    <div class="ord-examen-item">
      <div class="ord-examen-bullet"></div>
      <div class="ord-med-name"><%= ex %></div>
    </div>
  <% } %>
<% } %>

<% if (!ordMeds.isEmpty()) { %>
  <div style="font-size: 13px; font-weight: 600; color: #0B1E3D; margin-bottom: 10px; margin-top: 16px;">
    Traitement prescrit :
  </div>
  <% int mIdx = 1; for(Map<String,String> m : ordMeds) { %>
    <div class="ord-med-item">
      <div class="ord-med-num"><%= mIdx++ %></div>
      <div>
        <div class="ord-med-name"><%= m.get("nom") %></div>
        <div class="ord-text-detail">Dosage : <%= m.get("dosage") %> — Jusqu'au : <%= m.get("dateFin") %></div>
      </div>
    </div>
  <% } %>
<% } %>
      </div>
      
      <div class="ord-signature">
        <div class="ord-sign-box">
          <div class="ord-sign-label">Cachet et Signature du Praticien</div>
          <div class="ord-sign-line">Dr. <%= ordMedecin %></div>
        </div>
      </div>
    </div>
  </div>
</div>


<script>
  function openConsultModal(patientId, saId, patientNom) {
    document.getElementById('c-patient-id').value = patientId;
    document.getElementById('c-sa-id').value = saId;
    document.getElementById('c-patient-name').innerText = patientNom;
    document.getElementById('c-med-list').innerHTML = '';
    document.getElementById('c-exam-list').innerHTML = '';
    document.getElementById('modal-consult').classList.add('open');
  }

  function openExamenModal(patientId, saId, patientNom) {
    document.getElementById('e-patient-id').value = patientId;
    document.getElementById('e-sa-id').value = saId;
    document.getElementById('e-patient-name').innerText = patientNom;
    document.getElementById('e-med-list').innerHTML = '';
    document.getElementById('modal-examen').classList.add('open');
    document.getElementById('e-exam-list').innerHTML = '';
  }

  function closeModal(id) {
    document.getElementById(id).classList.remove('open');
  }

  function closeOutside(e, id) {
    if(e.target === document.getElementById(id)) closeModal(id);
  }

  function closePrintModal() {
    document.getElementById('modal-print').classList.remove('open');
  }

  function addMedRow(containerId) {
    const container = document.getElementById(containerId);
    const div = document.createElement('div');
    div.className = 'med-row';
    div.innerHTML = `
      <input type="text" name="med_nom" placeholder="Ex: Inexium 40mg" required>
      <input type="text" name="med_dosage" placeholder="Ex: 1 cp / jour" required>
      <input type="date" name="med_date_fin" required>
      <button type="button" class="btn-del-med" onclick="this.parentElement.remove()">✕</button>
    `;
    container.appendChild(div);
  }

  function addExamRow(containerId) {
    const container = document.getElementById(containerId);
    const div = document.createElement('div');
    div.className = 'exam-row';
    div.innerHTML = `
    	<input type="text" name="examen_prescrit" placeholder="Ex: Héli-kit, Bilan Hépatique complet..." required>      <button type="button" class="btn-del-med" onclick="this.parentElement.remove()">✕</button>
    `;
    container.appendChild(div);
  }

  // Lancement automatique du gestionnaire d'impression système si une ordonnance vient d'être générée
  window.addEventListener('DOMContentLoaded', () => {
    
  });
  function addExamDemRow(containerId) {
	  const container = document.getElementById(containerId);
	  const div = document.createElement('div');
	  div.className = 'exam-row';
	  div.innerHTML = `
	    <input type="text" name="examen_demande" placeholder="Ex: Héli-kit, Bilan Hépatique...">
	    <button type="button" class="btn-del-med" onclick="this.parentElement.remove()">✕</button>
	  `;
	  container.appendChild(div);
	}
</script>

</body>
</html>