<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) request.getAttribute("medecinNom");
    String medecinRole = (String) request.getAttribute("medecinRole");
    String patientId   = (String) request.getAttribute("patientId");
    String initiales   = (String) request.getAttribute("initiales");
    String dashLink    = (String) request.getAttribute("dashLink");

    boolean voitGastro            = Boolean.TRUE.equals(request.getAttribute("voitGastro"));
    boolean voitDentaire          = Boolean.TRUE.equals(request.getAttribute("voitDentaire"));
    boolean voitExamens           = Boolean.TRUE.equals(request.getAttribute("voitExamens"));
    boolean peutAjouterAntecedent = Boolean.TRUE.equals(request.getAttribute("peutAjouterAntecedent"));
    boolean peutModifier          = Boolean.TRUE.equals(request.getAttribute("peutModifier"));

    // Flash
    String flashOk  = (String) request.getAttribute("flashOk");
    String flashErr = (String) request.getAttribute("flashErr");

    // Ordonnance
    boolean showOrdonnance = Boolean.TRUE.equals(request.getAttribute("showOrdonnance"));
    List<Map<String,String>> ordonnanceMeds    = (List<Map<String,String>>) request.getAttribute("ordonnanceMeds");
    List<String>             ordonnanceExamens = (List<String>)             request.getAttribute("ordonnanceExamens");
    String ordonnancePatient   = (String) request.getAttribute("ordonnancePatient");
    String ordonnanceMedecin   = (String) request.getAttribute("ordonnanceMedecin");
    String ordonnanceService   = (String) request.getAttribute("ordonnanceService");
    String ordonnanceType      = (String) request.getAttribute("ordonnanceType");
    String ordonnanceTypeExamen= (String) request.getAttribute("ordonnanceTypeExamen");
    if (ordonnanceMeds    == null) ordonnanceMeds    = new ArrayList<>();
    if (ordonnanceExamens == null) ordonnanceExamens = new ArrayList<>();

    // Patient
    Map<String,String> patient = (Map<String,String>) request.getAttribute("patient");

    // Consultations
    List<Map<String,String>> consultationsGastro   = (List<Map<String,String>>) request.getAttribute("consultationsGastro");
    List<Map<String,String>> consultationsDentaire = (List<Map<String,String>>) request.getAttribute("consultationsDentaire");
    if (consultationsGastro   == null) consultationsGastro   = new ArrayList<>();
    if (consultationsDentaire == null) consultationsDentaire = new ArrayList<>();

    // Examens
    List<Map<String,String>> examensPrescris  = (List<Map<String,String>>) request.getAttribute("examensPrescris");
    List<Map<String,String>> examensRealises  = (List<Map<String,String>>) request.getAttribute("examensRealises");
    if (examensPrescris == null) examensPrescris = new ArrayList<>();
    if (examensRealises == null) examensRealises = new ArrayList<>();

    // Traitements
    List<Map<String,Object>> traitementsEnCours    = (List<Map<String,Object>>) request.getAttribute("traitementsEnCours");
    List<Map<String,Object>> traitementsHistorique = (List<Map<String,Object>>) request.getAttribute("traitementsHistorique");
    if (traitementsEnCours    == null) traitementsEnCours    = new ArrayList<>();
    if (traitementsHistorique == null) traitementsHistorique = new ArrayList<>();

    // Sidebar
    List<Map<String,String>> sidebarPatients = (List<Map<String,String>>) request.getAttribute("sidebarPatients");
    if (sidebarPatients == null) sidebarPatients = new ArrayList<>();

    // Rôle FR
    String roleFr = "gastrologue".equals(medecinRole) ? "Gastroentérologue"
                  : "dentiste".equals(medecinRole)    ? "Chirurgien Dentiste"
                  : "infirmier".equals(medecinRole)   ? "Infirmier(e)"
                  : "secretaire".equals(medecinRole)  ? "Secrétaire Médicale"
                  : "Administrateur";

    // Total médicaments en cours
    int totalMedsEnCours = 0;
    for (Map<String,Object> t : traitementsEnCours) {
        List<Map<String,String>> meds = (List<Map<String,String>>) t.get("medicaments");
        if (meds != null) totalMedsEnCours += meds.size();
    }
    int totalConsultations = consultationsGastro.size() + consultationsDentaire.size();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté – <%= patient.get("nomComplet") %></title>
  <link rel="stylesheet" href="Style.css">
  <style>
    /* ── LAYOUT ──────────────────────────────────────────────────────────── */
    .dd-wrap{display:flex;min-height:calc(100vh - 64px);}
    .dd-sidebar{width:240px;flex-shrink:0;background:var(--navy);padding:1.5rem 0;display:flex;flex-direction:column;}
    .dd-main{flex:1;background:var(--cream);overflow-y:auto;display:flex;flex-direction:column;}

    /* ── TOPBAR ──────────────────────────────────────────────────────────── */
    .dd-topbar{background:var(--white);border-bottom:1px solid var(--cream2);padding:0 1.5rem;height:56px;display:flex;align-items:center;justify-content:space-between;flex-shrink:0;}
    .btn-retour{font-size:12px;color:var(--muted);text-decoration:none;}
    .btn-retour:hover{color:var(--navy);}
    .dd-patient-name{font-family:var(--font-head);font-size:16px;font-weight:600;color:var(--navy);}

    /* ── PATIENT HEADER ──────────────────────────────────────────────────── */
    .dd-scroll{padding:1.5rem;display:flex;flex-direction:column;gap:1.25rem;}
    .ph-card{background:var(--navy);border-radius:12px;padding:1.5rem;display:flex;align-items:flex-start;gap:1.25rem;}
    .ph-av{width:58px;height:58px;border-radius:50%;background:var(--gold);display:flex;align-items:center;justify-content:center;font-family:var(--font-head);font-size:22px;font-weight:700;color:var(--navy);flex-shrink:0;}
    .ph-name{font-family:var(--font-head);font-size:22px;color:var(--white);}
    .ph-sub{font-size:12px;color:rgba(255,255,255,0.45);margin-top:3px;}
    .ph-meta{display:flex;gap:1.5rem;margin-top:1rem;flex-wrap:wrap;}
    .ph-meta-item strong{display:block;color:var(--gold);font-size:14px;font-weight:500;}
    .ph-meta-item span{font-size:11px;color:rgba(255,255,255,0.5);}

    /* ── KPI STRIP ───────────────────────────────────────────────────────── */
    .kpi-strip{display:grid;grid-template-columns:repeat(4,1fr);gap:1rem;}
    .ks-box{background:var(--white);border-radius:10px;border:1px solid var(--cream2);padding:1rem 1.25rem;text-align:center;}
    .ks-val{font-family:var(--font-head);font-size:24px;font-weight:700;color:var(--navy);}
    .ks-label{font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-top:4px;}

    /* ── TABS ────────────────────────────────────────────────────────────── */
    .tabs-bar{background:var(--white);border-radius:10px;border:1px solid var(--cream2);display:flex;overflow:hidden;}
    .tab-btn{flex:1;padding:12px 8px;font-size:12px;font-weight:500;color:var(--muted);background:transparent;border:none;border-bottom:2px solid transparent;cursor:pointer;font-family:var(--font-body);transition:all 0.2s;text-align:center;}
    .tab-btn:hover{color:var(--navy);background:var(--cream);}
    .tab-btn.active{color:var(--navy);border-bottom-color:var(--gold);background:var(--white);}
    .tab-panel{display:none;}
    .tab-panel.active{display:block;}

    /* ── PANEL CARD ──────────────────────────────────────────────────────── */
    .panel{background:var(--white);border-radius:10px;border:1px solid var(--cream2);overflow:hidden;}
    .panel-head{padding:1rem 1.25rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;}
    .panel-title{font-weight:500;font-size:14px;color:var(--navy);}
    .panel-body{padding:1.25rem;}

    /* ── TIMELINE CONSULTATIONS ──────────────────────────────────────────── */
    .ct-item{display:flex;gap:1rem;padding:14px 0;border-bottom:1px solid var(--cream2);}
    .ct-item:last-child{border-bottom:none;}
    .ct-date{width:52px;flex-shrink:0;text-align:center;}
    .ct-day{font-family:var(--font-head);font-size:20px;font-weight:700;color:var(--navy);}
    .ct-month{font-size:10px;color:var(--muted);text-transform:uppercase;}
    .ct-line{width:1px;background:var(--cream2);}
    .ct-body{flex:1;}
    .ct-motif{font-size:13px;font-weight:500;color:var(--navy);}
    .ct-diag{font-size:12px;color:var(--navy);margin-top:4px;line-height:1.6;}
    .ct-detail{font-size:11px;color:var(--muted);margin-top:3px;}
    .ct-meta{font-size:10px;color:var(--muted);margin-top:6px;}

    /* ── EXAMENS TABLE ───────────────────────────────────────────────────── */
    .ex-table{width:100%;border-collapse:collapse;}
    .ex-table th{font-size:10px;text-transform:uppercase;letter-spacing:0.06em;color:var(--muted);padding:8px 10px;text-align:left;background:var(--cream);border-bottom:1px solid var(--cream2);}
    .ex-table td{padding:10px;border-bottom:1px solid var(--cream2);font-size:13px;color:var(--navy);}
    .ex-table tr:last-child td{border-bottom:none;}
    .zone-title{font-size:11px;text-transform:uppercase;letter-spacing:0.08em;color:var(--gold);font-weight:600;margin-bottom:12px;}

    /* ── TRAITEMENTS ─────────────────────────────────────────────────────── */
    .trt-en-cours{background:var(--cream);border-radius:8px;padding:1rem;margin-bottom:1rem;}
    .trt-med-row{display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid var(--cream2);}
    .trt-med-row:last-child{border-bottom:none;}
    .trt-dot{width:8px;height:8px;border-radius:50%;background:var(--gold);flex-shrink:0;}
    .trt-med-nom{font-size:13px;font-weight:500;color:var(--navy);flex:1;}
    .trt-med-dose{font-size:11px;color:var(--muted);}
    .trt-med-fin{font-size:11px;color:var(--green);white-space:nowrap;}
    .hist-bloc{background:var(--cream);border-radius:8px;padding:1rem;margin-bottom:10px;}
    .hist-bloc-head{display:flex;align-items:center;justify-content:space-between;margin-bottom:10px;}
    .hist-bloc-title{font-size:12px;font-weight:500;color:var(--navy);}
    .hist-bloc-src{font-size:10px;color:var(--muted);}

    /* ── ANTÉCÉDENTS ─────────────────────────────────────────────────────── */
    .ant-box{background:var(--cream);border-radius:8px;padding:12px 14px;font-size:13px;color:var(--navy);line-height:1.7;min-height:60px;}
    .allergie-warn{margin-top:10px;padding:10px 14px;background:#FFF8E7;border:1px solid #E8C97A;border-radius:6px;font-size:12px;color:#7A5A10;line-height:1.6;}
    .ant-form{margin-top:1rem;display:flex;gap:8px;}
    .ant-form textarea{flex:1;padding:9px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);resize:none;outline:none;}
    .ant-form textarea:focus{border-color:var(--navy);}

    /* ── MODAL CONSULTATION ──────────────────────────────────────────────── */
    .overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.4);z-index:400;align-items:center;justify-content:center;}
    .overlay.open{display:flex;}
    .modal-box{background:var(--white);border-radius:12px;width:100%;max-width:680px;max-height:92vh;overflow-y:auto;box-shadow:0 24px 64px rgba(11,30,61,0.22);animation:modal-in 0.2s ease;}
    @keyframes modal-in{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:translateY(0)}}
    .modal-head{padding:1.25rem 1.5rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;position:sticky;top:0;background:var(--white);z-index:1;}
    .modal-title{font-family:var(--font-head);font-size:17px;font-weight:600;color:var(--navy);}
    .modal-close{width:28px;height:28px;border-radius:6px;background:var(--cream);border:none;font-size:16px;color:var(--muted);cursor:pointer;}
    .modal-body{padding:1.5rem;display:flex;flex-direction:column;gap:14px;}
    .modal-footer{padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;justify-content:flex-end;gap:10px;position:sticky;bottom:0;background:var(--white);}
    .f-section{font-size:11px;text-transform:uppercase;letter-spacing:0.08em;color:var(--gold);font-weight:600;margin-top:4px;}
    .f-group{display:flex;flex-direction:column;gap:5px;}
    .f-label{font-size:11px;font-weight:500;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;}
    .f-input{width:100%;padding:10px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;box-sizing:border-box;}
    .f-input:focus{border-color:var(--navy);}
    .f-textarea{width:100%;padding:10px 12px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;resize:vertical;line-height:1.6;box-sizing:border-box;}
    .f-textarea:focus{border-color:var(--navy);}
    .med-header-row{display:grid;grid-template-columns:1fr 110px 120px 32px;gap:8px;font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-bottom:6px;}
    .med-row{display:grid;grid-template-columns:1fr 110px 120px 32px;gap:8px;align-items:center;margin-bottom:6px;}
    .med-row input{padding:8px 10px;border:1px solid var(--cream2);border-radius:6px;font-size:13px;color:var(--navy);font-family:var(--font-body);outline:none;width:100%;box-sizing:border-box;}
    .med-row input:focus{border-color:var(--navy);}
    .btn-del{width:28px;height:28px;border-radius:6px;background:#FFF0F0;border:1px solid #E8A8A8;color:#da3633;font-size:16px;cursor:pointer;display:flex;align-items:center;justify-content:center;padding:0;}
    .btn-add-row{padding:8px 14px;border-radius:6px;border:1px dashed var(--cream2);background:transparent;font-size:12px;color:var(--muted);cursor:pointer;width:100%;text-align:left;transition:all 0.2s;}
    .btn-add-row:hover{border-color:var(--navy);color:var(--navy);}
    .btn-cancel{padding:9px 18px;border-radius:6px;border:1px solid var(--cream2);background:var(--white);font-size:13px;color:var(--muted);cursor:pointer;font-family:var(--font-body);}
    .btn-save{padding:9px 20px;border-radius:6px;border:none;background:var(--navy);color:var(--white);font-size:13px;font-weight:500;cursor:pointer;font-family:var(--font-body);}
    .btn-save:hover{background:var(--navy3);}

    /* ── ORDONNANCE PRINT ────────────────────────────────────────────────── */
    .ordo-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:500;align-items:center;justify-content:center;}
    .ordo-overlay.open{display:flex;}
    .ordo-box{background:var(--white);border-radius:12px;width:100%;max-width:560px;max-height:92vh;overflow-y:auto;box-shadow:0 24px 64px rgba(0,0,0,0.25);}
    .ordo-actions{padding:1rem 1.5rem;border-top:1px solid var(--cream2);display:flex;justify-content:flex-end;gap:10px;}
    @media print{
      .site-nav,.dd-sidebar,.dd-topbar,.tabs-bar,.ordo-actions,.overlay,.modal-box{display:none!important;}
      .ordo-overlay{position:static!important;background:none!important;display:block!important;}
      .ordo-box{box-shadow:none!important;border-radius:0!important;max-height:none!important;}
    }
    .ordo-print{padding:2rem;}
    .ordo-header{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:2px solid var(--navy);padding-bottom:1rem;margin-bottom:1.25rem;}
    .ordo-clinic-name{font-family:var(--font-head);font-size:20px;color:var(--navy);font-weight:700;}
    .ordo-clinic-sub{font-size:11px;color:var(--muted);margin-top:3px;}
    .ordo-doc{text-align:right;font-size:12px;color:var(--navy);}
    .ordo-patient-box{background:var(--cream);border-radius:8px;padding:10px 14px;margin-bottom:1.25rem;font-size:13px;}
    .ordo-rx{font-family:var(--font-head);font-size:22px;color:var(--navy);margin-bottom:1rem;}
    .ordo-med-item{padding:8px 0;border-bottom:1px solid var(--cream2);font-size:13px;}
    .ordo-med-item:last-child{border-bottom:none;}
    .ordo-med-nom{font-weight:500;color:var(--navy);}
    .ordo-med-detail{font-size:11px;color:var(--muted);margin-top:2px;}
    .ordo-sign{margin-top:2.5rem;display:flex;justify-content:flex-end;}
    .ordo-sign-box{width:200px;border-top:1px solid var(--navy);text-align:center;padding-top:6px;font-size:11px;color:var(--muted);}

    /* ── VIDE ────────────────────────────────────────────────────────────── */
   .empty-state{text-align:center;padding:2rem;color:var(--muted);font-size:13px;}

    /* ── IMPRESSION DOSSIER MÉDICAL ─────────────────────── */
    @media print {
      body * { visibility: hidden !important; }
      #print-dossier, #print-dossier * { visibility: visible !important; }
      #print-dossier { position: fixed; inset: 0; padding: 2cm; font-family: Arial, sans-serif; }
      .no-print { display: none !important; }
    }
  </style>
</head>


<body>

<!-- ═══ NAV ═══════════════════════════════════════════════════════════════ -->
<nav class="site-nav">
 <a class="nav-logo" href="dashboard-dentiste">
  <img src="img/logo.png" alt="DuoSanté">
  <div class="nav-brand">
    <span class="nav-brand-top">Clinique Médicale</span>
    <span class="nav-brand-name">Duo<span>Santé</span></span>
  </div>
</a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.4);"><%= medecinNom %> · <%= roleFr %></span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,0.1);color:white;">Déconnexion</a>
  </div>
</nav>

<div class="dd-wrap">

  <!-- ═══ SIDEBAR ═══════════════════════════════════════════════════════ -->
  <div class="dd-sidebar">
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

  <!-- ═══ MAIN ═══════════════════════════════════════════════════════════ -->
  <div class="dd-main">

    <!-- Topbar -->
    <div class="dd-topbar">
      <div style="display:flex;align-items:center;gap:1rem;">
        <a href="dossiers" class="btn-retour">← Retour à la liste</a>
        <span class="dd-patient-name"><%= patient.get("nomComplet") %></span>
      </div>
      <div style="display:flex;align-items:center;gap:8px;">
        <button class="btn-cancel" style="font-size:12px;" onclick="window.print()">🖨 Imprimer</button>
        <% if ("gastrologue".equals(medecinRole)) { %>
        <button class="btn-gold" style="font-size:12px;padding:7px 16px;cursor:pointer;border:none;font-family:var(--font-body);"
                onclick="openModal('consult-overlay')">
          + Consultation
        </button>
        <button class="btn-gold" style="font-size:12px;padding:7px 16px;cursor:pointer;border:none;font-family:var(--font-body);background:#4A9FD4;color:#fff;"
                onclick="openModal('examen-overlay')">
          + Examen
        </button>
        <% } %>
        <% if ("dentiste".equals(medecinRole)) { %>
        <button class="btn-gold" style="font-size:12px;padding:7px 16px;cursor:pointer;border:none;font-family:var(--font-body);"
                onclick="openModal('consult-overlay')">
          + Consultation
        </button>
        <% } %>
      </div>
    </div>

    <div class="dd-scroll">

      <!-- Flash -->
      <% if (flashOk != null) { %>
      <div style="background:#D4F0E2;border:1px solid #A8D4BC;border-radius:8px;padding:12px 16px;font-size:13px;color:#1E5A3A;">✓ <%= flashOk %></div>
      <% } %>
      <% if (flashErr != null) { %>
      <div style="background:#F0D4D4;border:1px solid #D4A8A8;border-radius:8px;padding:12px 16px;font-size:13px;color:#7A1010;">⚠ <%= flashErr %></div>
      <% } %>

      <!-- Patient header -->
      <div class="ph-card">
        <div class="ph-av"><%= patient.get("ini") %></div>
        <div style="flex:1;">
          <div class="ph-name"><%= patient.get("nomComplet") %></div>
          <div class="ph-sub">
            Patient #<%= patient.get("id") %> ·
            <%= "M".equals(patient.get("sexe")) ? "Homme" : "Femme" %> ·
            <%= patient.get("adresse") %>
          </div>
          <div class="ph-meta">
            <div class="ph-meta-item">
              <strong><%= patient.get("age") %></strong><span>Âge</span>
            </div>
            <div class="ph-meta-item">
              <strong><%= patient.get("groupe") %></strong><span>Groupe sanguin</span>
            </div>
            <div class="ph-meta-item">
              <strong><%= patient.get("tel") %></strong><span>Téléphone</span>
            </div>
            <div class="ph-meta-item">
              <strong style="color:<%= "Aucune".equalsIgnoreCase(patient.get("allergie")) ? "var(--gold)" : "#e89090" %>">
                <%= patient.get("allergie") %>
              </strong>
              <span>Allergie(s)</span>
            </div>
            <div class="ph-meta-item">
              <strong><%= patient.get("ddn") %></strong><span>Date de naissance</span>
            </div>
          </div>
        </div>
        <div style="display:flex;flex-direction:column;gap:6px;align-items:flex-end;">
          <span class="status-pill s-blue" style="font-size:11px;">Dossier actif</span>
          <% if (peutModifier) { %>
          <a href="dossiers?edit=<%= patientId %>" class="status-pill s-amber" style="font-size:11px;text-decoration:none;cursor:pointer;">Modifier</a>
          <% } %>
        </div>
      </div>

      <!-- KPI strip -->
      <div class="kpi-strip">
        <div class="ks-box">
          <div class="ks-val"><%= totalConsultations %></div>
          <div class="ks-label">Consultations</div>
        </div>
        <div class="ks-box">
          <div class="ks-val"><%= examensRealises.size() %></div>
          <div class="ks-label">Examens réalisés</div>
        </div>
        <div class="ks-box">
          <div class="ks-val"><%= totalMedsEnCours %></div>
          <div class="ks-label">Médicaments en cours</div>
        </div>
        <div class="ks-box">
          <div class="ks-val"><%= examensPrescris.size() %></div>
          <div class="ks-label">Examens prescrits</div>
        </div>
      </div>

      <!-- ═══ TABS ══════════════════════════════════════════════════════ -->
      <div class="tabs-bar">
        <button class="tab-btn active" onclick="switchTab('infos',this)">📋 Infos générales</button>
        <% if (voitGastro || voitDentaire) { %>
        <button class="tab-btn" onclick="switchTab('consultations',this)">🩺 Consultations</button>
        <% } %>
        <% if (voitExamens) { %>
        <button class="tab-btn" onclick="switchTab('examens',this)">🔬 Examens</button>
        <% } %>
        <button class="tab-btn" onclick="switchTab('antecedents',this)">📖 Antécédents</button>
        <button class="tab-btn" onclick="switchTab('traitements',this)">💊 Traitements</button>
      </div>

      <!-- ── TAB : INFOS GÉNÉRALES ─────────────────────────────────── -->
      <div id="tab-infos" class="tab-panel active">
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;">
          <div class="panel">
            <div class="panel-head"><span class="panel-title">Informations personnelles</span></div>
            <div class="panel-body">
              <table style="width:100%;border-collapse:collapse;">
                <% String[][] infos = {
                    {"Nom complet",   patient.get("nomComplet")},
                    {"Sexe",          "M".equals(patient.get("sexe")) ? "Masculin" : "Féminin"},
                    {"Date naissance",patient.get("ddn")},
                    {"Âge",           patient.get("age")},
                    {"Téléphone",     patient.get("tel")},
                    {"Adresse",       patient.get("adresse")}
                }; %>
                <% for (String[] inf : infos) { %>
                <tr>
                  <td style="padding:8px 0;font-size:11px;color:var(--muted);width:140px;text-transform:uppercase;letter-spacing:0.05em;border-bottom:1px solid var(--cream2);"><%= inf[0] %></td>
                  <td style="padding:8px 0;font-size:13px;color:var(--navy);border-bottom:1px solid var(--cream2);"><%= inf[1] %></td>
                </tr>
                <% } %>
              </table>
            </div>
          </div>
          <div class="panel">
            <div class="panel-head"><span class="panel-title">Informations médicales générales</span></div>
            <div class="panel-body">
              <table style="width:100%;border-collapse:collapse;">
                <tr>
                  <td style="padding:8px 0;font-size:11px;color:var(--muted);width:140px;text-transform:uppercase;letter-spacing:0.05em;border-bottom:1px solid var(--cream2);">Groupe sanguin</td>
                  <td style="padding:8px 0;font-size:13px;color:var(--navy);border-bottom:1px solid var(--cream2);font-weight:600;"><%= patient.get("groupe") %></td>
                </tr>
                <tr>
                  <td style="padding:8px 0;font-size:11px;color:var(--muted);text-transform:uppercase;letter-spacing:0.05em;">Allergies</td>
                  <td style="padding:8px 0;font-size:13px;color:<%= "Aucune".equalsIgnoreCase(patient.get("allergie")) ? "var(--green)" : "var(--red)" %>;font-weight:500;">
                    <%= patient.get("allergie") %>
                  </td>
                </tr>
              </table>
              <% if (!"Aucune".equalsIgnoreCase(patient.get("allergie")) && !"—".equals(patient.get("allergie"))) { %>
              <div class="allergie-warn">⚠ Allergie connue : <strong><%= patient.get("allergie") %></strong>. Vérifier avant toute prescription.</div>
              <% } %>
            </div>
          </div>
        </div>
      </div>

      <!-- ── TAB : CONSULTATIONS ───────────────────────────────────── -->
      <% if (voitGastro || voitDentaire) { %>
      <div id="tab-consultations" class="tab-panel">
        <% if (voitGastro && !consultationsGastro.isEmpty()) { %>
        <div class="panel" style="margin-bottom:1rem;">
          <div class="panel-head">
            <span class="panel-title">🟡 Consultations Gastroentérologie</span>
            <span style="font-size:11px;color:var(--muted);"><%= consultationsGastro.size() %> consultation(s)</span>
          </div>
          <div class="panel-body">
            <div class="consult-timeline">
              <% for (Map<String,String> c : consultationsGastro) {
                  String[] dp = c.get("date").split("/");
                  String jour = dp.length > 0 ? dp[0] : "—";
                  String mois = dp.length > 1 ? dp[1] : "—";
              %>
              <div class="ct-item">
                <div class="ct-date">
                  <div class="ct-day"><%= jour %></div>
                  <div class="ct-month"><%= mois %></div>
                </div>
                <div class="ct-line"></div>
                <div class="ct-body">
                  <div class="ct-motif"><%= c.get("motif") %></div>
                  <% if (!c.get("diag").isEmpty() && !"—".equals(c.get("diag"))) { %>
                  <div class="ct-diag"><strong>Diagnostic :</strong> <%= c.get("diag") %></div>
                  <% } %>
                  <% if (!c.get("obs").isEmpty()) { %>
                  <div class="ct-detail"><%= c.get("obs") %></div>
                  <% } %>
                  <% if (!c.get("dec").isEmpty()) { %>
                  <div class="ct-detail" style="color:var(--navy);margin-top:4px;"><strong>Décision :</strong> <%= c.get("dec") %></div>
                  <% } %>
                  <div class="ct-meta"><%= c.get("medecin") %> · <%= c.get("heure") %></div>
                </div>
              </div>
              <% } %>
            </div>
          </div>
        </div>
        <% } %>

        <% if (voitDentaire && !consultationsDentaire.isEmpty()) { %>
        <div class="panel">
          <div class="panel-head">
            <span class="panel-title">🔵 Consultations Chirurgie Dentaire</span>
            <span style="font-size:11px;color:var(--muted);"><%= consultationsDentaire.size() %> consultation(s)</span>
          </div>
          <div class="panel-body">
            <div class="consult-timeline">
              <% for (Map<String,String> c : consultationsDentaire) {
                  String[] dp = c.get("date").split("/");
                  String jour = dp.length > 0 ? dp[0] : "—";
                  String mois = dp.length > 1 ? dp[1] : "—";
              %>
              <div class="ct-item">
                <div class="ct-date">
                  <div class="ct-day"><%= jour %></div>
                  <div class="ct-month"><%= mois %></div>
                </div>
                <div class="ct-line"></div>
                <div class="ct-body">
                  <div class="ct-motif"><%= c.get("motif") %></div>
                  <% if (!c.get("diag").isEmpty() && !"—".equals(c.get("diag"))) { %>
                  <div class="ct-diag"><strong>Diagnostic :</strong> <%= c.get("diag") %></div>
                  <% } %>
                  <% if (!c.get("obs").isEmpty()) { %>
                  <div class="ct-detail"><%= c.get("obs") %></div>
                  <% } %>
                  <div class="ct-meta"><%= c.get("medecin") %> · <%= c.get("heure") %></div>
                </div>
              </div>
              <% } %>
            </div>
          </div>
        </div>
        <% } %>

        <% if (consultationsGastro.isEmpty() && consultationsDentaire.isEmpty()) { %>
        <div class="panel"><div class="panel-body"><div class="empty-state">Aucune consultation enregistrée.</div></div></div>
        <% } %>
      </div>
      <% } %>

      <!-- ── TAB : EXAMENS ─────────────────────────────────────────── -->
      <% if (voitExamens) { %>
      <div id="tab-examens" class="tab-panel">
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;">

          <!-- Zone 1 : Prescrits -->
          <div class="panel">
            <div class="panel-head"><span class="panel-title">📋 Examens prescrits</span></div>
            <div class="panel-body">
              <% if (examensPrescris.isEmpty()) { %>
              <div class="empty-state">Aucun examen prescrit.</div>
              <% } else { %>
              <table class="ex-table">
                <thead><tr><th>Date</th><th>Intitulé</th><th>Statut</th></tr></thead>
                <tbody>
                <% for (Map<String,String> ep : examensPrescris) {
                    boolean realise = "realise".equals(ep.get("statut"));
                %>
                <tr>
                  <td style="font-size:12px;color:var(--muted);"><%= ep.get("date") %></td>
                  <td><%= ep.get("intitule") %></td>
                  <td><span class="status-pill <%= realise ? "s-green" : "s-amber" %>"><%= realise ? "Réalisé" : "Demandé" %></span></td>
                </tr>
                <% } %>
                </tbody>
              </table>
              <% } %>
            </div>
          </div>

          <!-- Zone 2 : Réalisés -->
          <div class="panel">
            <div class="panel-head"><span class="panel-title">🔬 Examens réalisés</span></div>
            <div class="panel-body">
              <% if (examensRealises.isEmpty()) { %>
              <div class="empty-state">Aucun examen réalisé.</div>
              <% } else { %>
              <% for (Map<String,String> ex : examensRealises) { %>
              <div style="padding:12px 0;border-bottom:1px solid var(--cream2);">
                <div style="display:flex;justify-content:space-between;align-items:center;">
                  <span style="font-size:13px;font-weight:500;color:var(--navy);"><%= ex.get("type") %></span>
                  <span style="font-size:11px;color:var(--muted);"><%= ex.get("date") %> <%= ex.get("heure") %></span>
                </div>
                <% if (!ex.get("obs").isEmpty()) { %>
                <div style="font-size:12px;color:var(--navy);margin-top:5px;line-height:1.6;"><strong>Observations :</strong> <%= ex.get("obs") %></div>
                <% } %>
                <% if (!ex.get("res").isEmpty()) { %>
                <div style="font-size:12px;color:var(--green);margin-top:4px;"><strong>Résultats :</strong> <%= ex.get("res") %></div>
                <% } %>
                <div style="font-size:10px;color:var(--muted);margin-top:4px;"><%= ex.get("medecin") %></div>
              </div>
              <% } %>
              <% } %>
            </div>
          </div>

        </div>
      </div>
      <% } %>

      <!-- ── TAB : ANTÉCÉDENTS ─────────────────────────────────────── -->
      <div id="tab-antecedents" class="tab-panel">
        <div class="panel">
          <div class="panel-head">
            <span class="panel-title">Antécédents médicaux</span>
          </div>
          <div class="panel-body">
            <div class="ant-box"><%= patient.get("antecedents").isEmpty() || "—".equals(patient.get("antecedents")) ? "Aucun antécédent renseigné." : patient.get("antecedents") %></div>
            <% if (!"Aucune".equalsIgnoreCase(patient.get("allergie")) && !"—".equals(patient.get("allergie"))) { %>
            <div class="allergie-warn">⚠ Allergie connue : <strong><%= patient.get("allergie") %></strong>.</div>
            <% } %>
            <% if (peutAjouterAntecedent) { %>
            <form method="post" action="dossier-detail" class="ant-form" style="margin-top:1.25rem;">
              <input type="hidden" name="action" value="ajouter_antecedent">
              <input type="hidden" name="patientId" value="<%= patientId %>">
              <textarea name="antecedent" rows="2" placeholder="Ajouter un antécédent..."></textarea>
              <button type="submit" class="btn-save" style="align-self:flex-start;">Ajouter</button>
            </form>
            <% } %>
          </div>
        </div>
      </div>

      <!-- ── TAB : TRAITEMENTS ─────────────────────────────────────── -->
      <div id="tab-traitements" class="tab-panel">

        <!-- En cours -->
        <div class="panel" style="margin-bottom:1rem;">
          <div class="panel-head">
            <span class="panel-title">💊 Traitement en cours</span>
            <span class="status-pill s-green" style="font-size:11px;"><%= totalMedsEnCours %> médicament(s)</span>
          </div>
          <div class="panel-body">
            <% if (traitementsEnCours.isEmpty()) { %>
            <div class="empty-state">Aucun traitement en cours.</div>
            <% } else {
                for (Map<String,Object> t : traitementsEnCours) {
                    List<Map<String,String>> meds = (List<Map<String,String>>) t.get("medicaments");
                    if (meds == null || meds.isEmpty()) continue;
            %>
            <div class="trt-en-cours">
              <div style="font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.05em;margin-bottom:8px;">
                Depuis le <%= t.get("dateDebut") %> · <%= t.get("sourceLabel") %>
              </div>
              <% for (Map<String,String> med : meds) { %>
              <div class="trt-med-row">
                <div class="trt-dot"></div>
                <div class="trt-med-nom"><%= med.get("nom") %></div>
                <div class="trt-med-dose"><%= med.get("dosage") != null && !med.get("dosage").isEmpty() ? med.get("dosage") : "" %></div>
                <div class="trt-med-fin">
                  <% if (med.get("fin") != null && !med.get("fin").isEmpty()) { %>
                  jusqu'au <%= med.get("fin") %>
                  <% } else { %>
                  Durée indéfinie
                  <% } %>
                </div>
              </div>
              <% } %>
            </div>
            <% } } %>
          </div>
        </div>

        <!-- Historique -->
        <div class="panel">
          <div class="panel-head">
            <span class="panel-title">📋 Historique des traitements</span>
            <span style="font-size:11px;color:var(--muted);"><%= traitementsHistorique.size() %> traitement(s) passé(s)</span>
          </div>
          <div class="panel-body">
            <% if (traitementsHistorique.isEmpty()) { %>
            <div class="empty-state">Aucun historique de traitement.</div>
            <% } else {
                for (Map<String,Object> t : traitementsHistorique) {
                    List<Map<String,String>> meds = (List<Map<String,String>>) t.get("medicaments");
                    if (meds == null || meds.isEmpty()) continue;
                    String srcType = (String) t.get("sourceType");
            %>
            <div class="hist-bloc">
              <div class="hist-bloc-head">
                <span class="hist-bloc-title"><%= t.get("sourceLabel") %></span>
                <span class="hist-bloc-src">
                  <span class="status-pill <%= "consultation".equals(srcType) ? "s-blue" : "s-amber" %>" style="font-size:10px;">
                    <%= "consultation".equals(srcType) ? "Consultation" : "Examen" %>
                  </span>
                  &nbsp;<%= t.get("dateSource") %>
                </span>
              </div>
              <% for (Map<String,String> med : meds) { %>
              <div class="trt-med-row">
                <div class="trt-dot" style="background:var(--muted);"></div>
                <div class="trt-med-nom" style="color:var(--muted);"><%= med.get("nom") %></div>
                <div class="trt-med-dose"><%= med.get("dosage") != null ? med.get("dosage") : "" %></div>
                <div style="font-size:11px;color:var(--muted);">
                  <% if (med.get("fin") != null && !med.get("fin").isEmpty()) { %>
                  fin : <%= med.get("fin") %>
                  <% } %>
                </div>
              </div>
              <% } %>
            </div>
            <% } } %>
          </div>
        </div>

      </div>
      <!-- FIN TABS -->

    </div><!-- dd-scroll -->
  </div><!-- dd-main -->
</div><!-- dd-wrap -->


<!-- ═══ MODAL CONSULTATION ════════════════════════════════════════════════ -->
<div class="overlay" id="consult-overlay" onclick="closeOutside(event,'consult-overlay')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">Nouvelle consultation</div>
      <button class="modal-close" onclick="closeModal('consult-overlay')">✕</button>
    </div>
    <form method="post" action="consultation">
      <input type="hidden" name="patientId" value="<%= patientId %>">
      <input type="hidden" name="saId"      value="">
      <input type="hidden" name="referer"   value="dossier">
      <div class="modal-body">
        <div class="f-section">Consultation clinique</div>
        <div class="f-group">
          <label class="f-label">Motif *</label>
          <input type="text" name="motif" class="f-input" placeholder="Ex : douleurs abdominales, contrôle..." required>
        </div>
        <div class="f-group">
          <label class="f-label">Observations</label>
          <textarea name="observations" class="f-textarea" rows="3" placeholder="Examen clinique, signes observés..."></textarea>
        </div>
        <div class="f-group">
          <label class="f-label">Diagnostic</label>
          <textarea name="diagnostic" class="f-textarea" rows="2" placeholder="Diagnostic posé..."></textarea>
        </div>
        <div class="f-section">Décision médicale</div>
        <div class="f-group">
          <label class="f-label">Décision</label>
          <textarea name="decision" class="f-textarea" rows="2" placeholder="Suivi, orientation..."></textarea>
        </div>
        <div class="f-group">
          <label class="f-label">Acte technique réalisé</label>
          <input type="text" name="acte" class="f-input" placeholder="Ex : fibroscopie, biopsie...">
        </div>
        <div class="f-section">Médicaments prescrits</div>
        <div class="med-header-row"><span>Médicament</span><span>Dosage</span><span>Date fin</span><span></span></div>
        <div id="consult-med-list"></div>
        <button type="button" class="btn-add-row" onclick="addMedRow('consult-med-list')">+ Ajouter un médicament</button>
        <% if ("gastrologue".equals(medecinRole)) { %>
        <div class="f-section">Examens à prescrire</div>
        <div id="consult-ex-list"></div>
        <button type="button" class="btn-add-row" onclick="addExRow('consult-ex-list')">+ Ajouter un examen</button>
        <% } %>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal('consult-overlay')">Annuler</button>
        <button type="submit" class="btn-save">Enregistrer →</button>
      </div>
    </form>
  </div>
</div>

<!-- ═══ MODAL EXAMEN ══════════════════════════════════════════════════════ -->
<div class="overlay" id="examen-overlay" onclick="closeOutside(event,'examen-overlay')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-title">Nouvel examen</div>
      <button class="modal-close" onclick="closeModal('examen-overlay')">✕</button>
    </div>
    <form method="post" action="examen">
      <input type="hidden" name="patientId" value="<%= patientId %>">
      <input type="hidden" name="saId"      value="">
      <input type="hidden" name="referer"   value="dossier">
      <div class="modal-body">
        <div class="f-section">Détails de l'examen</div>
        <div class="f-group">
          <label class="f-label">Type d'examen *</label>
          <input type="text" name="type_examen" class="f-input" placeholder="Ex : Fibroscopie, Coloscopie, Écho..." required>
        </div>
        <div class="f-group">
          <label class="f-label">Observations</label>
          <textarea name="observations" class="f-textarea" rows="3" placeholder="Observations durant l'examen..."></textarea>
        </div>
        <div class="f-group">
          <label class="f-label">Résultats</label>
          <textarea name="resultats" class="f-textarea" rows="3" placeholder="Résultats et conclusions..."></textarea>
        </div>
        <div class="f-section">Médicaments prescrits</div>
        <div class="med-header-row"><span>Médicament</span><span>Dosage</span><span>Date fin</span><span></span></div>
        <div id="examen-med-list"></div>
        <button type="button" class="btn-add-row" onclick="addMedRow('examen-med-list')">+ Ajouter un médicament</button>
        <div class="f-section">Examens complémentaires demandés</div>
        <div id="examen-ex-list"></div>
        <button type="button" class="btn-add-row" onclick="addExRow('examen-ex-list')">+ Ajouter un examen demandé</button>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeModal('examen-overlay')">Annuler</button>
        <button type="submit" class="btn-save" style="background:#4A9FD4;">Enregistrer →</button>
      </div>
    </form>
  </div>
</div>

<!-- ═══ MODAL ORDONNANCE MÉDICAMENTS ═════════════════════════════════════ -->
<div class="ordo-overlay" id="ordo-meds-overlay">
  <div class="ordo-box">
    <div class="ordo-print" id="ordo-meds-print">
      <div class="ordo-header">
        <div>
          <div class="ordo-clinic-name"><span style="color:#C9A84C;">Duo</span><span style="color:#4A9FD4;">Santé</span></div>
          <div class="ordo-clinic-sub">Clinique Médicale Spécialisée</div>
        </div>
        <div class="ordo-doc">
          <strong><%= ordonnanceMedecin != null ? ordonnanceMedecin : medecinNom %></strong><br>
          <%= "dentaire".equals(ordonnanceService) ? "Chirurgien Dentiste" : "Gastroentérologue" %><br>
          <span style="color:var(--muted);font-size:11px;" id="ordo-date-meds"></span>
        </div>
      </div>
      <div class="ordo-patient-box">
        <strong>Patient :</strong> <%= ordonnancePatient != null ? ordonnancePatient : patient.get("nomComplet") %> ·
        <%= "M".equals(patient.get("sexe")) ? "Homme" : "Femme" %> · <%= patient.get("age") %>
      </div>
      <div class="ordo-rx">℞</div>
      <% if (!ordonnanceMeds.isEmpty()) {
          for (Map<String,String> med : ordonnanceMeds) { %>
      <div class="ordo-med-item">
        <div class="ordo-med-nom"><%= med.get("nom") %></div>
        <div class="ordo-med-detail">
          <%= med.get("dosage") != null && !med.get("dosage").isEmpty() ? "Dosage : " + med.get("dosage") : "" %>
          <%= med.get("dateFin") != null && !med.get("dateFin").isEmpty() ? " · Jusqu'au " + med.get("dateFin") : "" %>
        </div>
      </div>
      <% } } else { %>
      <div class="ordo-med-item" style="color:var(--muted);">Aucun médicament prescrit.</div>
      <% } %>
      <div class="ordo-sign">
        <div class="ordo-sign-box">Signature et cachet du médecin</div>
      </div>
    </div>
    <div class="ordo-actions">
      <button class="btn-cancel" onclick="closeOrdo('ordo-meds-overlay')">Fermer</button>
      <button class="btn-save" onclick="printOrdo('ordo-meds-print')">🖨 Imprimer</button>
    </div>
  </div>
</div>

<!-- ═══ MODAL ORDONNANCE EXAMENS ══════════════════════════════════════════ -->
<div class="ordo-overlay" id="ordo-exams-overlay">
  <div class="ordo-box">
    <div class="ordo-print" id="ordo-exams-print">
      <div class="ordo-header">
        <div>
          <div class="ordo-clinic-name"><span style="color:#C9A84C;">Duo</span><span style="color:#4A9FD4;">Santé</span></div>
          <div class="ordo-clinic-sub">Clinique Médicale Spécialisée</div>
        </div>
        <div class="ordo-doc">
          <strong><%= ordonnanceMedecin != null ? ordonnanceMedecin : medecinNom %></strong><br>
          Gastroentérologue<br>
          <span style="color:var(--muted);font-size:11px;" id="ordo-date-exams"></span>
        </div>
      </div>
      <div class="ordo-patient-box">
        <strong>Patient :</strong> <%= ordonnancePatient != null ? ordonnancePatient : patient.get("nomComplet") %> ·
        <%= "M".equals(patient.get("sexe")) ? "Homme" : "Femme" %> · <%= patient.get("age") %>
      </div>
      <div class="ordo-rx" style="font-size:15px;font-weight:600;color:var(--navy);margin-bottom:1rem;">Examens complémentaires demandés</div>
      <% if (!ordonnanceExamens.isEmpty()) {
          int exNum = 1;
          for (String exName : ordonnanceExamens) { %>
      <div class="ordo-med-item">
        <div class="ordo-med-nom"><%= exNum++ %>. <%= exName %></div>
      </div>
      <% } } else { %>
      <div class="ordo-med-item" style="color:var(--muted);">Aucun examen demandé.</div>
      <% } %>
      <div class="ordo-sign">
        <div class="ordo-sign-box">Signature et cachet du médecin</div>
      </div>
    </div>
    <div class="ordo-actions">
      <button class="btn-cancel" onclick="closeOrdo('ordo-exams-overlay')">Fermer</button>
      <button class="btn-save" onclick="printOrdo('ordo-exams-print')">🖨 Imprimer</button>
    </div>
  </div>
</div>

<script>
// ── Tabs ──────────────────────────────────────────────────────────────────
function switchTab(name, btn) {
  document.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
  var panel = document.getElementById('tab-' + name);
  if (panel) panel.classList.add('active');
  if (btn) btn.classList.add('active');
}

// ── Modals ────────────────────────────────────────────────────────────────
function openModal(id) { document.getElementById(id).classList.add('open'); }
function closeModal(id) { document.getElementById(id).classList.remove('open'); }
function closeOutside(e, id) { if (e.target.id === id) closeModal(id); }

// ── Médicaments ───────────────────────────────────────────────────────────
function addMedRow(containerId) {
  var div = document.createElement('div');
  div.className = 'med-row';
  div.innerHTML =
    '<input type="text"  name="med_nom"     placeholder="Médicament" required>' +
    '<input type="text"  name="med_dosage"  placeholder="Ex: 500mg">' +
    '<input type="date"  name="med_date_fin">' +
    '<button type="button" class="btn-del" onclick="this.parentElement.remove()">×</button>';
  document.getElementById(containerId).appendChild(div);
}

// ── Examens prescrits ─────────────────────────────────────────────────────
function addExRow(containerId) {
  var div = document.createElement('div');
  div.style.cssText = 'display:flex;gap:8px;margin-bottom:6px;';
  div.innerHTML =
    '<input type="text" name="examen_prescrit" placeholder="Ex : Prise de sang, Échographie..." class="f-input" style="flex:1;" required>' +
    '<button type="button" class="btn-del" onclick="this.parentElement.remove()">×</button>';
  document.getElementById(containerId).appendChild(div);
}

// ── Ordonnances ───────────────────────────────────────────────────────────
function closeOrdo(id) { document.getElementById(id).classList.remove('open'); }
function printOrdo(printId) {
  var content = document.getElementById(printId).innerHTML;
  var w = window.open('','','width=700,height=900');
  w.document.write('<html><head><title>Ordonnance</title>');
  w.document.write('<style>body{font-family:sans-serif;padding:2rem;} .ordo-header{display:flex;justify-content:space-between;border-bottom:2px solid #0B1E3D;padding-bottom:1rem;margin-bottom:1.25rem;} .ordo-clinic-name{font-size:20px;font-weight:bold;color:#0B1E3D;} .ordo-patient-box{background:#F8F6F1;padding:10px 14px;border-radius:6px;margin-bottom:1.25rem;font-size:13px;} .ordo-rx{font-size:22px;color:#0B1E3D;margin-bottom:1rem;} .ordo-med-item{padding:8px 0;border-bottom:1px solid #EDE9E0;font-size:13px;} .ordo-med-nom{font-weight:500;} .ordo-med-detail{font-size:11px;color:#6B7A8D;margin-top:2px;} .ordo-sign{margin-top:2.5rem;display:flex;justify-content:flex-end;} .ordo-sign-box{width:200px;border-top:1px solid #0B1E3D;text-align:center;padding-top:6px;font-size:11px;color:#6B7A8D;}</style>');
  w.document.write('</head><body>' + content + '</body></html>');
  w.document.close();
  w.print();
}

// ── Date courante dans ordonnances ────────────────────────────────────────
var today = new Date().toLocaleDateString('fr-FR');
var d1 = document.getElementById('ordo-date-meds');
var d2 = document.getElementById('ordo-date-exams');
if (d1) d1.textContent = 'Le ' + today;
if (d2) d2.textContent = 'Le ' + today;

// ── Afficher ordonnance auto si redirigé depuis consultation/examen ───────
<% if (showOrdonnance) {
    boolean hasMeds  = !ordonnanceMeds.isEmpty();
    boolean hasExams = !ordonnanceExamens.isEmpty();
    if (hasMeds) { %>
window.addEventListener('load', function() {
  document.getElementById('ordo-meds-overlay').classList.add('open');
});
<% }
    if (hasExams && "examen".equals(ordonnanceType)) { %>
window.addEventListener('load', function() {
  setTimeout(function(){
    document.getElementById('ordo-exams-overlay').classList.add('open');
  }, 300);
});
<% } } %>
</script>

<!-- ═══ DOSSIER IMPRIMABLE ══════════════════════════════════════════════ -->
<div id="print-dossier" style="display:none;">
  <div style="display:flex;justify-content:space-between;border-bottom:2px solid #0B1E3D;padding-bottom:12px;margin-bottom:20px;">
    <div>
      <div style="font-size:20px;font-weight:700;color:#0B1E3D;">Clinique DuoSanté</div>
      <div style="font-size:12px;color:#6B7A8D;">Dossier Médical Patient</div>
    </div>
    <div style="text-align:right;font-size:12px;color:#6B7A8D;">
      Date d'impression : <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(new java.util.Date()) %>
    </div>
  </div>

  <div style="background:#F8F6F1;border-radius:6px;padding:14px 18px;margin-bottom:20px;">
    <div style="font-size:16px;font-weight:700;color:#0B1E3D;margin-bottom:8px;"><%= patient.get("nomComplet") %></div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;font-size:12px;">
      <div><strong>Sexe :</strong> <%= "M".equals(patient.get("sexe")) ? "Homme" : "Femme" %></div>
      <div><strong>Date de naissance :</strong> <%= patient.get("ddn") %></div>
      <div><strong>Âge :</strong> <%= patient.get("age") %> ans</div>
      <div><strong>Téléphone :</strong> <%= patient.get("tel") %></div>
      <div><strong>Adresse :</strong> <%= patient.get("adresse") %></div>
      <div><strong>Groupe sanguin :</strong> <%= patient.get("groupe") %></div>
      <div><strong>Allergies :</strong> <span style="color:#B83232;"><%= patient.get("allergie") %></span></div>
      <div><strong>Antécédents :</strong> <%= patient.get("antecedents") != null ? patient.get("antecedents") : "—" %></div>
    </div>
  </div>

  <% if (!consultationsGastro.isEmpty()) { %>
  <div style="margin-bottom:16px;">
    <div style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.08em;color:#0B1E3D;margin-bottom:8px;border-bottom:1px solid #EDE9E0;padding-bottom:4px;">Consultations Gastroentérologie</div>
    <% for(Map<String,String> c : consultationsGastro) { %>
    <div style="padding:8px 0;border-bottom:1px dashed #EDE9E0;font-size:12px;">
      <div style="display:flex;justify-content:space-between;">
        <strong><%= c.get("date") %></strong>
        <span style="color:#6B7A8D;">Dr. <%= c.get("medecin") %></span>
      </div>
      <div><strong>Motif :</strong> <%= c.get("motif") %></div>
      <% if(c.get("diagnostic") != null && !c.get("diagnostic").isEmpty()) { %>
      <div><strong>Diagnostic :</strong> <%= c.get("diagnostic") %></div>
      <% } %>
    </div>
    <% } %>
  </div>
  <% } %>

  <% if (!consultationsDentaire.isEmpty()) { %>
  <div style="margin-bottom:16px;">
    <div style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.08em;color:#0B1E3D;margin-bottom:8px;border-bottom:1px solid #EDE9E0;padding-bottom:4px;">Consultations Dentaires</div>
    <% for(Map<String,String> c : consultationsDentaire) { %>
    <div style="padding:8px 0;border-bottom:1px dashed #EDE9E0;font-size:12px;">
      <div style="display:flex;justify-content:space-between;">
        <strong><%= c.get("date") %></strong>
        <span style="color:#6B7A8D;">Dr. <%= c.get("medecin") %></span>
      </div>
      <div><strong>Motif :</strong> <%= c.get("motif") %></div>
      <% if(c.get("diagnostic") != null && !c.get("diagnostic").isEmpty()) { %>
      <div><strong>Diagnostic :</strong> <%= c.get("diagnostic") %></div>
      <% } %>
    </div>
    <% } %>
  </div>
  <% } %>

  <% if (!examensRealises.isEmpty()) { %>
  <div style="margin-bottom:16px;">
    <div style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.08em;color:#0B1E3D;margin-bottom:8px;border-bottom:1px solid #EDE9E0;padding-bottom:4px;">Examens Réalisés</div>
    <% for(Map<String,String> e : examensRealises) { %>
    <div style="padding:8px 0;border-bottom:1px dashed #EDE9E0;font-size:12px;">
      <div style="display:flex;justify-content:space-between;">
        <strong><%= e.get("type") %></strong>
        <span style="color:#6B7A8D;"><%= e.get("date") %></span>
      </div>
      <% if(e.get("resultats") != null && !e.get("resultats").isEmpty()) { %>
      <div><strong>Résultats :</strong> <%= e.get("resultats") %></div>
      <% } %>
    </div>
    <% } %>
  </div>
  <% } %>

  <% if (!traitementsEnCours.isEmpty()) { %>
  <div style="margin-bottom:16px;">
    <div style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.08em;color:#0B1E3D;margin-bottom:8px;border-bottom:1px solid #EDE9E0;padding-bottom:4px;">Traitements en cours</div>
    <% for(Map<String,Object> t : traitementsEnCours) {
       List<Map<String,String>> meds = (List<Map<String,String>>) t.get("medicaments");
       if (meds != null) { for(Map<String,String> m : meds) { %>
    <div style="padding:6px 0;border-bottom:1px dashed #EDE9E0;font-size:12px;">
      <strong><%= m.get("nom") %></strong> — <%= m.get("dosage") %>
      <% if(m.get("dateFin") != null && !m.get("dateFin").isEmpty()) { %>
       (jusqu'au <%= m.get("dateFin") %>)
      <% } %>
    </div>
    <% } } } %>
  </div>
  <% } %>

  <div style="margin-top:3rem;display:flex;justify-content:flex-end;">
    <div style="width:200px;text-align:center;border-top:1px solid #0B1E3D;padding-top:6px;font-size:11px;color:#6B7A8D;">
      Cachet et Signature du Praticien
    </div>
  </div>
</div>

</body>
</html>
