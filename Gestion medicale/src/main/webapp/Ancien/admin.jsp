<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ClinicPro â Administration Â· Comptes utilisateurs</title>
  <link rel="stylesheet" href="Style.css">
  <style>

    .admin-layout {
      display: grid;
      grid-template-columns: 220px 1fr;
      min-height: calc(100vh - 64px);
    }

    .dash-sidebar { padding: 1.5rem 0; }

    .admin-main {
      background: var(--cream);
      overflow-y: auto;
    }

    .admin-topbar {
      background: var(--white);
      border-bottom: 1px solid var(--cream2);
      padding: 0 1.5rem;
      height: 56px;
      display: flex;
      align-items: center;
      justify-content: space-between;
    }

    .admin-page-title {
      font-family: var(--font-head);
      font-size: 18px;
      color: var(--navy);
      font-weight: 600;
    }

    .admin-body { padding: 1.5rem; }

    .admin-stats {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: 1rem;
      margin-bottom: 1.5rem;
    }

    .admin-stat {
      background: var(--white);
      border: 1px solid var(--cream2);
      border-radius: 10px;
      padding: 1.25rem;
      display: flex;
      align-items: center;
      gap: 1rem;
    }

    .admin-stat-icon {
      width: 42px;
      height: 42px;
      border-radius: 10px;
      display: flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
    }

    .asi-blue  { background: #E8F0FB; }
    .asi-green { background: #E8F6F0; }
    .asi-gold  { background: rgba(201,168,76,0.12); }
    .asi-red   { background: #F0E8E8; }

    .admin-stat-val {
      font-family: var(--font-head);
      font-size: 24px;
      font-weight: 700;
      color: var(--navy);
      line-height: 1;
    }

    .admin-stat-label {
      font-size: 11px;
      color: var(--muted);
      text-transform: uppercase;
      letter-spacing: 0.06em;
      margin-top: 4px;
    }

    .admin-panel {
      background: var(--white);
      border: 1px solid var(--cream2);
      border-radius: 10px;
      overflow: hidden;
    }

    .admin-panel-head {
      padding: 1rem 1.25rem;
      border-bottom: 1px solid var(--cream2);
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 1rem;
    }

    .admin-panel-title {
      font-weight: 600;
      font-size: 15px;
      color: var(--navy);
      font-family: var(--font-head);
    }

    .admin-panel-controls {
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .admin-search {
      display: flex;
      align-items: center;
      gap: 8px;
      background: var(--cream);
      border: 1px solid var(--cream2);
      border-radius: 6px;
      padding: 7px 12px;
      width: 220px;
    }

    .admin-search input {
      border: none;
      background: transparent;
      font-size: 13px;
      color: var(--navy);
      font-family: var(--font-body);
      outline: none;
      width: 100%;
    }

    .admin-search input::placeholder { color: var(--muted); }

    .role-filter-bar {
      padding: 0.75rem 1.25rem;
      border-bottom: 1px solid var(--cream2);
      display: flex;
      gap: 6px;
      align-items: center;
    }

    .role-chip {
      padding: 4px 14px;
      border-radius: 20px;
      font-size: 11px;
      cursor: pointer;
      border: 1px solid var(--cream2);
      color: var(--muted);
      background: transparent;
      transition: all 0.2s;
      font-family: var(--font-body);
    }

    .role-chip.active {
      background: var(--navy);
      color: var(--white);
      border-color: var(--navy);
    }

    .role-chip-count {
      display: inline-block;
      margin-left: 4px;
      background: rgba(0,0,0,0.12);
      border-radius: 10px;
      padding: 1px 6px;
      font-size: 10px;
    }

    .users-table {
      width: 100%;
      border-collapse: collapse;
    }

    .users-table thead th {
      padding: 10px 1.25rem;
      text-align: left;
      font-size: 10px;
      font-weight: 600;
      color: var(--muted);
      text-transform: uppercase;
      letter-spacing: 0.07em;
      background: var(--cream);
      border-bottom: 1px solid var(--cream2);
    }

    .users-table tbody tr {
      border-bottom: 1px solid var(--cream2);
      transition: background 0.15s;
    }

    .users-table tbody tr:last-child { border-bottom: none; }
    .users-table tbody tr:hover { background: var(--cream); }

    .users-table tbody td {
      padding: 13px 1.25rem;
      font-size: 13px;
      color: var(--navy);
      vertical-align: middle;
    }

    .user-cell {
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .user-av {
      width: 36px;
      height: 36px;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 12px;
      font-weight: 700;
      flex-shrink: 0;
    }

    .uav-med  { background: #E8F0FB; color: #0B1E3D; }
    .uav-sec  { background: #E8F6F0; color: #1E5A3A; }
    .uav-adm  { background: rgba(201,168,76,0.18); color: #7A5A10; }

    .user-name  { font-size: 13px; font-weight: 500; color: var(--navy); }
    .user-id    { font-size: 11px; color: var(--muted); margin-top: 1px; font-family: monospace; letter-spacing: 0.04em; }

    .role-badge {
      display: inline-flex;
      align-items: center;
      gap: 5px;
      padding: 3px 10px;
      border-radius: 20px;
      font-size: 11px;
      font-weight: 500;
    }

    .rb-med  { background: #E8F0FB; color: #0B3A8A; }
    .rb-sec  { background: #E8F6F0; color: #0E5A3A; }
    .rb-adm  { background: rgba(201,168,76,0.15); color: #7A5A10; }

    .rb-dot { width: 5px; height: 5px; border-radius: 50%; }
    .rb-med .rb-dot { background: #0B3A8A; }
    .rb-sec .rb-dot { background: #0E5A3A; }
    .rb-adm .rb-dot { background: #C9A84C; }

    .user-actions { display: flex; align-items: center; gap: 6px; }

    .btn-edit {
      padding: 5px 14px;
      border-radius: 5px;
      font-size: 12px;
      font-weight: 500;
      background: #EEF3FB;
      color: var(--navy);
      border: 1px solid #D4E0F0;
      cursor: pointer;
      transition: all 0.15s;
      font-family: var(--font-body);
    }

    .btn-edit:hover { background: var(--navy); color: var(--white); }

    .btn-del {
      padding: 5px 10px;
      border-radius: 5px;
      font-size: 12px;
      background: transparent;
      color: #B83232;
      border: 1px solid #F0D4D4;
      cursor: pointer;
      transition: all 0.15s;
      font-family: var(--font-body);
    }

    .btn-del:hover { background: #B83232; color: var(--white); border-color: #B83232; }

    .td-muted { color: var(--muted); font-size: 12px; }

    .empty-state {
      padding: 3rem;
      text-align: center;
      color: var(--muted);
      font-size: 13px;
    }

    .modal-overlay {
      display: none;
      position: fixed;
      inset: 0;
      background: rgba(0,0,0,0.35);
      z-index: 300;
      align-items: center;
      justify-content: center;
    }

    .modal-overlay.open { display: flex; }

    .modal-box {
      background: var(--white);
      border-radius: 14px;
      width: 100%;
      max-width: 480px;
      box-shadow: 0 24px 60px rgba(11,30,61,0.2);
      overflow: hidden;
      animation: modal-in 0.22s ease;
    }

    @keyframes modal-in {
      from { opacity: 0; transform: translateY(20px) scale(0.98); }
      to   { opacity: 1; transform: translateY(0) scale(1); }
    }

    .modal-head {
      padding: 1.25rem 1.5rem;
      border-bottom: 1px solid var(--cream2);
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .modal-head-icon {
      width: 36px;
      height: 36px;
      border-radius: 8px;
      display: flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
    }

    .mhi-create { background: rgba(201,168,76,0.15); }
    .mhi-edit   { background: #E8F0FB; }
    .mhi-delete { background: #F0E8E8; }

    .modal-title {
      font-family: var(--font-head);
      font-size: 17px;
      font-weight: 600;
      color: var(--navy);
      flex: 1;
    }

    .modal-close {
      width: 28px;
      height: 28px;
      border-radius: 6px;
      background: var(--cream);
      border: none;
      font-size: 16px;
      color: var(--muted);
      cursor: pointer;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: background 0.15s;
    }

    .modal-close:hover { background: var(--cream2); }

    .modal-body { padding: 1.5rem; display: flex; flex-direction: column; gap: 14px; }

    .form-row-2 {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 14px;
    }

    .form-group-m { display: flex; flex-direction: column; gap: 6px; }

    .form-group-m label {
      font-size: 11px;
      font-weight: 600;
      color: var(--navy);
      text-transform: uppercase;
      letter-spacing: 0.04em;
    }

    .form-select {
      width: 100%;
      padding: 11px 14px;
      border: 1px solid var(--cream2);
      border-radius: 6px;
      background: var(--white);
      font-size: 14px;
      color: var(--navy);
      font-family: var(--font-body);
      outline: none;
      transition: border 0.2s;
      cursor: pointer;
    }

    .form-select:focus { border-color: var(--navy); }

    .pw-wrap { position: relative; }
    .pw-wrap .form-input { padding-right: 70px; }

    .pw-toggle {
      position: absolute;
      right: 12px;
      top: 50%;
      transform: translateY(-50%);
      font-size: 11px;
      color: var(--gold);
      cursor: pointer;
      font-weight: 500;
      user-select: none;
    }

    .pw-toggle:hover { color: var(--navy); }

    .id-preview {
      padding: 10px 14px;
      background: var(--cream);
      border: 1px solid var(--cream2);
      border-radius: 6px;
      font-size: 13px;
      font-family: monospace;
      color: var(--navy);
      letter-spacing: 0.06em;
      min-height: 42px;
      display: flex;
      align-items: center;
    }

    .id-preview .preview-placeholder { color: var(--muted); font-family: var(--font-body); }

    .form-hint-m { font-size: 11px; color: var(--muted); margin-top: 2px; }

    .modal-section-label {
      font-size: 10px;
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: 0.1em;
      color: var(--muted);
      padding-bottom: 8px;
      border-bottom: 1px solid var(--cream2);
    }

    .modal-footer {
      padding: 1rem 1.5rem;
      border-top: 1px solid var(--cream2);
      display: flex;
      align-items: center;
      justify-content: flex-end;
      gap: 10px;
    }

    .btn-cancel {
      padding: 9px 18px;
      border-radius: 6px;
      border: 1px solid var(--cream2);
      background: var(--white);
      font-size: 13px;
      color: var(--muted);
      cursor: pointer;
      font-family: var(--font-body);
      transition: all 0.15s;
    }

    .btn-cancel:hover { background: var(--cream); }

    .btn-confirm-create {
      padding: 9px 20px;
      border-radius: 6px;
      border: none;
      background: var(--navy);
      color: var(--white);
      font-size: 13px;
      font-weight: 500;
      cursor: pointer;
      font-family: var(--font-body);
      transition: background 0.2s;
    }

    .btn-confirm-create:hover { background: var(--navy3); }

    .btn-confirm-edit {
      padding: 9px 20px;
      border-radius: 6px;
      border: none;
      background: #1E5A7A;
      color: var(--white);
      font-size: 13px;
      font-weight: 500;
      cursor: pointer;
      font-family: var(--font-body);
      transition: background 0.2s;
    }

    .btn-confirm-edit:hover { background: #174a66; }

    .btn-confirm-delete {
      padding: 9px 20px;
      border-radius: 6px;
      border: none;
      background: #B83232;
      color: var(--white);
      font-size: 13px;
      font-weight: 500;
      cursor: pointer;
      font-family: var(--font-body);
      transition: background 0.2s;
    }

    .btn-confirm-delete:hover { background: #8A2020; }

    .delete-confirm-body {
      padding: 1.5rem;
      text-align: center;
    }

    .delete-confirm-icon {
      width: 56px;
      height: 56px;
      background: #F0E8E8;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      margin: 0 auto 1rem;
    }

    .delete-confirm-title {
      font-family: var(--font-head);
      font-size: 18px;
      color: var(--navy);
      margin-bottom: 0.5rem;
    }

    .delete-confirm-sub {
      font-size: 13px;
      color: var(--muted);
      line-height: 1.7;
    }

    .delete-confirm-sub strong { color: var(--navy); }

    .delete-warn {
      margin-top: 1.25rem;
      padding: 10px 14px;
      background: #FFF0F0;
      border: 1px solid #F0D4D4;
      border-radius: 8px;
      font-size: 12px;
      color: #8A2020;
      text-align: left;
      line-height: 1.6;
    }

    .toast-container {
      position: fixed;
      bottom: 1.5rem;
      right: 1.5rem;
      z-index: 500;
      display: flex;
      flex-direction: column;
      gap: 8px;
    }

    .toast {
      display: flex;
      align-items: center;
      gap: 10px;
      padding: 12px 16px;
      border-radius: 8px;
      font-size: 13px;
      font-weight: 500;
      box-shadow: 0 6px 24px rgba(0,0,0,0.12);
      animation: toast-in 0.25s ease;
      min-width: 260px;
    }

    @keyframes toast-in {
      from { opacity: 0; transform: translateX(20px); }
      to   { opacity: 1; transform: translateX(0); }
    }

    .toast-success { background: var(--navy); color: var(--white); }
    .toast-error   { background: #B83232; color: var(--white); }
    .toast-info    { background: #1E5A7A; color: var(--white); }

    .toast-icon {
      width: 20px;
      height: 20px;
      border-radius: 50%;
      background: rgba(255,255,255,0.2);
      display: flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
    }

  </style>
</head>
<body>

<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">
    <div class="nav-logo-mark">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
        <path d="M9 2v14M2 9h14" stroke="#0B1E3D" stroke-width="2.5" stroke-linecap="round"/>
      </svg>
    </div>
    ClinicPro
  </a>
  <div class="nav-links">
    <a class="nav-link" href="dashboard.jsp">Tableau de bord</a>
    <a class="nav-link" href="dossiers.jsp">Dossiers</a>
    <span style="font-size:12px;color:rgba(255,255,255,0.4);">Admin Â· SystÃ¨me</span>
    <a class="nav-cta" href="index.jsp" style="background:rgba(255,255,255,0.1);color:white;">DÃ©connexion</a>
  </div>
</nav>

<!-- LAYOUT -->
<div class="admin-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Principal</div>
      <a class="dash-nav-item" href="dashboard.jsp">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><rect x="1" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.8"/><rect x="8.5" y="1" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/><rect x="1" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/><rect x="8.5" y="8.5" width="5.5" height="5.5" rx="1" fill="currentColor" opacity="0.5"/></svg>
        Tableau de bord
      </a>
      <a class="dash-nav-item" href="dossiers.jsp">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><rect x="1" y="1" width="13" height="13" rx="2" stroke="currentColor" stroke-width="1.2"/><path d="M4 5h7M4 8h5M4 11h3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
        Dossiers patients
      </a>
      <div class="dash-nav-label">Administration</div>
      <div class="dash-nav-item active">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><circle cx="5.5" cy="5" r="2.5" stroke="currentColor" stroke-width="1.2"/><path d="M1.5 13c0-2.2 1.8-4 4-4" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/><circle cx="11" cy="9.5" r="1.8" stroke="currentColor" stroke-width="1.2"/><path d="M11 7.7v-.2M11 11.3v.2M9.2 8.7l-.15-.15M12.95 10.45l.15.15M9.2 10.45l-.15.15M12.95 8.7l.15-.15" stroke="currentColor" stroke-width="1.1" stroke-linecap="round"/></svg>
        Comptes utilisateurs
      </div>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><path d="M2 11L5 7l2.5 2.5L11 4l2 2" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        Statistiques
      </div>
      <div class="dash-nav-item">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none"><circle cx="7.5" cy="7.5" r="6" stroke="currentColor" stroke-width="1.2"/><path d="M7.5 4.5v3.5l2 2" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
        Journaux d'activitÃ©
      </div>
    </div>
    <div class="dash-user">
      <div class="dash-user-av">AD</div>
      <div>
        <div class="dash-user-name">Administrateur</div>
        <div class="dash-user-role">AccÃ¨s complet</div>
      </div>
      <a class="dash-logout" href="index.jsp">â»</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="admin-main">
    <div class="admin-topbar">
      <div class="admin-page-title">Gestion des comptes</div>
      <div style="display:flex;align-items:center;gap:10px;">
        <div class="admin-search">
          <svg width="13" height="13" viewBox="0 0 13 13" fill="none"><circle cx="5.5" cy="5.5" r="4" stroke="currentColor" stroke-width="1.2"/><path d="M9 9l3 3" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>
          <input type="text" id="search-input" placeholder="Nom, identifiant..." oninput="renderTable()">
        </div>
        <button class="btn-gold" style="font-size:12px;padding:8px 16px;display:flex;align-items:center;gap:6px;" onclick="openCreate()">
          <svg width="12" height="12" viewBox="0 0 12 12" fill="none"><path d="M6 1v10M1 6h10" stroke="#0B1E3D" stroke-width="2" stroke-linecap="round"/></svg>
          CrÃ©er un compte
        </button>
      </div>
    </div>

    <div class="admin-body">

      <!-- STATS -->
      <div class="admin-stats">
        <div class="admin-stat">
          <div class="admin-stat-icon asi-blue">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none"><circle cx="10" cy="7" r="4" stroke="#0B3A8A" stroke-width="1.5"/><path d="M3 18c0-3.86 3.13-7 7-7s7 3.14 7 7" stroke="#0B3A8A" stroke-width="1.5" stroke-linecap="round"/></svg>
          </div>
          <div>
            <div class="admin-stat-val" id="count-total">0</div>
            <div class="admin-stat-label">Comptes total</div>
          </div>
        </div>
        <div class="admin-stat">
          <div class="admin-stat-icon asi-blue">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none"><path d="M7 10c0-1.66 1.34-3 3-3s3 1.34 3 3" stroke="#0B3A8A" stroke-width="1.5" stroke-linecap="round"/><rect x="4" y="10" width="12" height="8" rx="1.5" stroke="#0B3A8A" stroke-width="1.5"/></svg>
          </div>
          <div>
            <div class="admin-stat-val" id="count-med">0</div>
            <div class="admin-stat-label">MÃ©decins</div>
          </div>
        </div>
        <div class="admin-stat">
          <div class="admin-stat-icon asi-green">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none"><rect x="3" y="3" width="14" height="14" rx="2" stroke="#1E5A3A" stroke-width="1.5"/><path d="M7 8h6M7 11h4" stroke="#1E5A3A" stroke-width="1.5" stroke-linecap="round"/></svg>
          </div>
          <div>
            <div class="admin-stat-val" id="count-sec">0</div>
            <div class="admin-stat-label">SecrÃ©taires</div>
          </div>
        </div>
        <div class="admin-stat">
          <div class="admin-stat-icon asi-gold">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none"><circle cx="10" cy="10" r="3" stroke="#7A5A10" stroke-width="1.5"/><path d="M10 4v1M10 15v1M4 10h1M15 10h1M5.64 5.64l.71.71M13.65 13.65l.71.71M5.64 14.36l.71-.71M13.65 6.35l.71-.71" stroke="#7A5A10" stroke-width="1.4" stroke-linecap="round"/></svg>
          </div>
          <div>
            <div class="admin-stat-val" id="count-adm">0</div>
            <div class="admin-stat-label">Administrateurs</div>
          </div>
        </div>
      </div>

      <!-- PANEL TABLEAU -->
      <div class="admin-panel">
        <div class="admin-panel-head">
          <div class="admin-panel-title">Utilisateurs enregistrÃ©s</div>
          <div class="admin-panel-controls">
            <span style="font-size:12px;color:var(--muted);" id="result-count"></span>
          </div>
        </div>
        <div class="role-filter-bar">
          <button class="role-chip active" onclick="setRoleFilter(this,'tous')">Tous <span class="role-chip-count" id="chip-tous">0</span></button>
          <button class="role-chip" onclick="setRoleFilter(this,'MÃ©decin')">MÃ©decin <span class="role-chip-count" id="chip-med">0</span></button>
          <button class="role-chip" onclick="setRoleFilter(this,'SecrÃ©taire')">SecrÃ©taire <span class="role-chip-count" id="chip-sec">0</span></button>
          <button class="role-chip" onclick="setRoleFilter(this,'Admin')">Admin <span class="role-chip-count" id="chip-adm">0</span></button>
        </div>
        <table class="users-table">
          <thead>
            <tr>
              <th>Utilisateur</th>
              <th>RÃ´le</th>
              <th>Service</th>
              <th>CrÃ©Ã© le</th>
              <th>Statut</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody id="users-tbody"></tbody>
        </table>
        <div id="empty-state" class="empty-state" style="display:none;">
          Aucun utilisateur trouvÃ©.
        </div>
      </div>

    </div>
  </div>
</div>

<!-- MODAL CRÃER -->
<div class="modal-overlay" id="modal-create" onclick="closeOnOutside(event,'modal-create')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-head-icon mhi-create">
        <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><path d="M9 2v14M2 9h14" stroke="#C9A84C" stroke-width="2" stroke-linecap="round"/></svg>
      </div>
      <div class="modal-title">CrÃ©er un compte utilisateur</div>
      <button class="modal-close" onclick="closeModal('modal-create')">â</button>
    </div>
    <div class="modal-body">
      <div class="modal-section-label">Informations personnelles</div>
      <div class="form-row-2">
        <div class="form-group-m">
          <label>PrÃ©nom</label>
          <input type="text" class="form-input" id="c-prenom" placeholder="ex : Samir" oninput="genId()">
        </div>
        <div class="form-group-m">
          <label>Nom</label>
          <input type="text" class="form-input" id="c-nom" placeholder="ex : Khalil" oninput="genId()">
        </div>
      </div>
      <div class="form-row-2">
        <div class="form-group-m">
          <label>RÃ´le</label>
          <select class="form-select" id="c-role" onchange="genId()">
            <option value="">SÃ©lectionner...</option>
            <option value="MÃ©decin">MÃ©decin</option>
            <option value="SecrÃ©taire">SecrÃ©taire</option>
            <option value="Admin">Admin</option>
          </select>
        </div>
        <div class="form-group-m">
          <label>Service</label>
          <select class="form-select" id="c-service">
            <option value="â">â</option>
            <option value="Cardiologie">Cardiologie</option>
            <option value="PÃ©diatrie">PÃ©diatrie</option>
            <option value="Urgences">Urgences</option>
            <option value="Administration">Administration</option>
          </select>
        </div>
      </div>
      <div class="modal-section-label">Identifiants de connexion</div>
      <div class="form-group-m">
        <label>Identifiant gÃ©nÃ©rÃ© automatiquement</label>
        <div class="id-preview" id="c-id-preview"><span class="preview-placeholder">Renseignez nom, prÃ©nom et rÃ´leâ¦</span></div>
        <div class="form-hint-m">Format : MED-XXXXX Â· SEC-XXXXX Â· ADM-XXXXX</div>
      </div>
      <div class="form-group-m">
        <label>Mot de passe</label>
        <div class="pw-wrap">
          <input type="password" class="form-input" id="c-pw" placeholder="Minimum 6 caractÃ¨res">
          <span class="pw-toggle" onclick="togglePw('c-pw',this)">Afficher</span>
        </div>
        <div class="form-hint-m">Sera communiquÃ© Ã  l'utilisateur Ã  la crÃ©ation.</div>
      </div>
    </div>
    <div class="modal-footer">
      <button class="btn-cancel" onclick="closeModal('modal-create')">Annuler</button>
      <button class="btn-confirm-create" onclick="createUser()">CrÃ©er le compte â</button>
    </div>
  </div>
</div>

<!-- MODAL MODIFIER -->
<div class="modal-overlay" id="modal-edit" onclick="closeOnOutside(event,'modal-edit')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-head-icon mhi-edit">
        <svg width="17" height="17" viewBox="0 0 17 17" fill="none"><path d="M2 15l3.5-.5L14 6a1.41 1.41 0 00-2-2L3 12.5 2 15z" stroke="#0B3A8A" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </div>
      <div class="modal-title">Modifier le compte</div>
      <button class="modal-close" onclick="closeModal('modal-edit')">â</button>
    </div>
    <div class="modal-body">
      <div class="modal-section-label">Informations du compte</div>
      <input type="hidden" id="e-idx">
      <div class="form-row-2">
        <div class="form-group-m">
          <label>PrÃ©nom</label>
          <input type="text" class="form-input" id="e-prenom" oninput="updateEditId()">
        </div>
        <div class="form-group-m">
          <label>Nom</label>
          <input type="text" class="form-input" id="e-nom" oninput="updateEditId()">
        </div>
      </div>
      <div class="form-row-2">
        <div class="form-group-m">
          <label>RÃ´le</label>
          <select class="form-select" id="e-role" onchange="updateEditId()">
            <option value="MÃ©decin">MÃ©decin</option>
            <option value="SecrÃ©taire">SecrÃ©taire</option>
            <option value="Admin">Admin</option>
          </select>
        </div>
        <div class="form-group-m">
          <label>Service</label>
          <select class="form-select" id="e-service">
            <option value="â">â</option>
            <option value="Cardiologie">Cardiologie</option>
            <option value="PÃ©diatrie">PÃ©diatrie</option>
            <option value="Urgences">Urgences</option>
            <option value="Administration">Administration</option>
          </select>
        </div>
      </div>
      <div class="modal-section-label">Identifiant</div>
      <div class="form-group-m">
        <label>Identifiant (modifiable manuellement)</label>
        <input type="text" class="form-input" id="e-id" style="font-family:monospace;letter-spacing:0.06em;" placeholder="ex : MED-00142">
        <div class="form-hint-m">Laisser l'identifiant auto ou saisir un identifiant personnalisÃ©.</div>
      </div>
      <div class="modal-section-label">SÃ©curitÃ©</div>
      <div class="form-group-m">
        <label>Nouveau mot de passe <span style="color:var(--muted);font-weight:400;">(laisser vide = inchangÃ©)</span></label>
        <div class="pw-wrap">
          <input type="password" class="form-input" id="e-pw" placeholder="Nouveau mot de passeâ¦">
          <span class="pw-toggle" onclick="togglePw('e-pw',this)">Afficher</span>
        </div>
      </div>
    </div>
    <div class="modal-footer">
      <button class="btn-cancel" onclick="closeModal('modal-edit')">Annuler</button>
      <button class="btn-confirm-edit" onclick="saveEdit()">Enregistrer les modifications â</button>
    </div>
  </div>
</div>

<!-- MODAL SUPPRIMER -->
<div class="modal-overlay" id="modal-delete" onclick="closeOnOutside(event,'modal-delete')">
  <div class="modal-box" style="max-width:420px;">
    <div class="modal-head">
      <div class="modal-head-icon mhi-delete">
        <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><path d="M3 5h12M8 5V3h2v2M7 8v6M11 8v6M4 5l1 10h8l1-10" stroke="#B83232" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </div>
      <div class="modal-title">Supprimer le compte</div>
      <button class="modal-close" onclick="closeModal('modal-delete')">â</button>
    </div>
    <div class="delete-confirm-body">
      <div class="delete-confirm-icon">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none"><path d="M12 9v5M12 16.5v.5" stroke="#B83232" stroke-width="2" stroke-linecap="round"/><path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" stroke="#B83232" stroke-width="1.6"/></svg>
      </div>
      <div class="delete-confirm-title">Confirmer la suppression</div>
      <div class="delete-confirm-sub">
        Vous Ãªtes sur le point de supprimer le compte de<br>
        <strong id="del-name">â</strong> (<span id="del-id" style="font-family:monospace;font-size:12px;">â</span>).
      </div>
      <div class="delete-warn">
        â ï¸ Cette action est irrÃ©versible. L'utilisateur perdra immÃ©diatement l'accÃ¨s Ã  ClinicPro.
      </div>
    </div>
    <div class="modal-footer">
      <button class="btn-cancel" onclick="closeModal('modal-delete')">Annuler</button>
      <button class="btn-confirm-delete" onclick="confirmDelete()">Supprimer dÃ©finitivement</button>
    </div>
  </div>
</div>

<!-- TOAST -->
<div class="toast-container" id="toast-container"></div>

<script>
  let users = [
    { id:'MED-00142', prenom:'Samir',   nom:'Khalil',   role:'MÃ©decin',    service:'Cardiologie',    createdAt:'12/01/2026', actif:true  },
    { id:'MED-00198', prenom:'Nadia',   nom:'Merad',    role:'MÃ©decin',    service:'PÃ©diatrie',      createdAt:'15/01/2026', actif:true  },
    { id:'MED-00217', prenom:'Karim',   nom:'Aissou',   role:'MÃ©decin',    service:'Urgences',       createdAt:'20/01/2026', actif:true  },
    { id:'SEC-00304', prenom:'Yasmine', nom:'Boudjema', role:'SecrÃ©taire', service:'Cardiologie',    createdAt:'02/02/2026', actif:true  },
    { id:'SEC-00312', prenom:'Imane',   nom:'Rahmani',  role:'SecrÃ©taire', service:'PÃ©diatrie',      createdAt:'05/02/2026', actif:false },
    { id:'ADM-00001', prenom:'Admin',   nom:'SystÃ¨me',  role:'Admin',      service:'Administration', createdAt:'01/01/2026', actif:true  },
  ];

  let deleteIdx = null;
  let roleFilter = 'tous';

  function ini(p, n) { return ((p[0]||'')+(n[0]||'')).toUpperCase(); }
  function avClass(r) { return r==='MÃ©decin'?'uav-med':r==='SecrÃ©taire'?'uav-sec':'uav-adm'; }
  function roleClass(r) { return r==='MÃ©decin'?'rb-med':r==='SecrÃ©taire'?'rb-sec':'rb-adm'; }

  function genIdAuto(prenom, nom, role) {
    if (!prenom||!nom||!role) return null;
    const prefix = role==='MÃ©decin'?'MED':role==='SecrÃ©taire'?'SEC':'ADM';
    const nums = users.filter(u=>u.id.startsWith(prefix)).map(u=>parseInt(u.id.split('-')[1])||0);
    const next = (Math.max(0,...nums)+1).toString().padStart(5,'0');
    return ${prefix}-${next};
  }

  function renderTable() {
    const q = (document.getElementById('search-input').value||'').toLowerCase();
    const tbody = document.getElementById('users-tbody');
    const empty = document.getElementById('empty-state');

    const filtered = users.filter((u,idx)=>{
      u._idx=idx;
      const mr = roleFilter==='tous'||u.role===roleFilter;
      const mq = !q||u.nom.toLowerCase().includes(q)||u.prenom.toLowerCase().includes(q)||u.id.toLowerCase().includes(q)||u.service.toLowerCase().includes(q);
      return mr&&mq;
    });

    const total=users.length, medN=users.filter(u=>u.role==='MÃ©decin').length,
          secN=users.filter(u=>u.role==='SecrÃ©taire').length, admN=users.filter(u=>u.role==='Admin').length;

    document.getElementById('count-total').textContent=total;
    document.getElementById('count-med').textContent=medN;
    document.getElementById('count-sec').textContent=secN;
    document.getElementById('count-adm').textContent=admN;
    document.getElementById('chip-tous').textContent=total;
    document.getElementById('chip-med').textContent=medN;
    document.getElementById('chip-sec').textContent=secN;
    document.getElementById('chip-adm').textContent=admN;
    document.getElementById('result-count').textContent=filtered.length===users.length?${total} comptes:${filtered.length} rÃ©sultat${filtered.length>1?'s':''};

    if(filtered.length===0){ tbody.innerHTML=''; empty.style.display='block'; return; }
    empty.style.display='none';

    tbody.innerHTML=filtered.map(u=>`
      <tr>
        <td><div class="user-cell"><div class="user-av ${avClass(u.role)}">${ini(u.prenom,u.nom)}</div><div><div class="user-name">${u.prenom} ${u.nom}</div><div class="user-id">${u.id}</div></div></div></td>
        <td><span class="role-badge ${roleClass(u.role)}"><span class="rb-dot"></span>${u.role}</span></td>
        <td class="td-muted">${u.service}</td>
        <td class="td-muted">${u.createdAt}</td>
        <td><span class="status-pill ${u.actif?'s-green':'s-red'}">${u.actif?'Actif':'Inactif'}</span></td>
        <td><div class="user-actions"><button class="btn-edit" onclick="openEdit(${u._idx})">Modifier</button><button class="btn-del" onclick="openDelete(${u._idx})">Supprimer</button></div></td>
      </tr>
    `).join('');
  }

  function setRoleFilter(el,role){
    document.querySelectorAll('.role-chip').forEach(c=>c.classList.remove('active'));
    el.classList.add('active'); roleFilter=role; renderTable();
  }

  function closeOnOutside(e,id){ if(e.target===document.getElementById(id)) closeModal(id); }
  function closeModal(id){ document.getElementById(id).classList.remove('open'); }

  function togglePw(inputId,btn){
    const i=document.getElementById(inputId);
    i.type=i.type==='password'?'text':'password';
    btn.textContent=i.type==='password'?'Afficher':'Masquer';
  }

  function openCreate(){
    ['c-prenom','c-nom','c-pw'].forEach(id=>document.getElementById(id).value='');
    document.getElementById('c-role').value='';
    document.getElementById('c-service').value='â';
    document.getElementById('c-pw').type='password';
    document.querySelector('#modal-create .pw-toggle').textContent='Afficher';
    document.getElementById('c-id-preview').innerHTML='<span class="preview-placeholder">Renseignez nom, prÃ©nom et rÃ´leâ¦</span>';
    document.getElementById('modal-create').classList.add('open');
  }

  function genId(){
    const p=document.getElementById('c-prenom').value.trim(),
          n=document.getElementById('c-nom').value.trim(),
          r=document.getElementById('c-role').value,
          preview=document.getElementById('c-id-preview');
    if(p&&n&&r) preview.textContent=genIdAuto(p,n,r);
    else preview.innerHTML='<span class="preview-placeholder">Renseignez nom, prÃ©nom et rÃ´leâ¦</span>';
  }

  function createUser(){
    const prenom=document.getElementById('c-prenom').value.trim(),
          nom=document.getElementById('c-nom').value.trim(),
          role=document.getElementById('c-role').value,
          service=document.getElementById('c-service').value,
          pw=document.getElementById('c-pw').value;
    if(!prenom||!nom||!role||!pw){ toast('Veuillez remplir tous les champs obligatoires.','error'); return; }
    if(pw.length<6){ toast('Le mot de passe doit contenir au moins 6 caractÃ¨res.','error'); return; }
    const newId=genIdAuto(prenom,nom,role);
    const today=new Date();
    const d=${String(today.getDate()).padStart(2,'0')}/${String(today.getMonth()+1).padStart(2,'0')}/${today.getFullYear()};
    users.push({id:newId,prenom,nom,role,service,createdAt:d,actif:true});
    closeModal('modal-create'); renderTable();
    toast(Compte ${newId} crÃ©Ã© avec succÃ¨s.,'success');
  }

  function openEdit(idx){
    const u=users[idx];
    document.getElementById('e-idx').value=idx;
    document.getElementById('e-prenom').value=u.prenom;
    document.getElementById('e-nom').value=u.nom;
    document.getElementById('e-role').value=u.role;
    document.getElementById('e-service').value=u.service;
    document.getElementById('e-id').value=u.id;
    document.getElementById('e-pw').value='';
    document.getElementById('e-pw').type='password';
    document.querySelector('#modal-edit .pw-toggle').textContent='Afficher';
    document.getElementById('modal-edit').classList.add('open');
  }

  function updateEditId(){
    const p=document.getElementById('e-prenom').value.trim(),
          n=document.getElementById('e-nom').value.trim(),
          r=document.getElementById('e-role').value;
    if(p&&n&&r) document.getElementById('e-id').placeholder=genIdAuto(p,n,r)||'';
  }

  function saveEdit(){
    const idx=parseInt(document.getElementById('e-idx').value),
          prenom=document.getElementById('e-prenom').value.trim(),
          nom=document.getElementById('e-nom').value.trim(),
          role=document.getElementById('e-role').value,
          service=document.getElementById('e-service').value,
          newId=document.getElementById('e-id').value.trim(),
          pw=document.getElementById('e-pw').value;
    if(!prenom||!nom||!role||!newId){ toast('Veuillez remplir tous les champs obligatoires.','error'); return; }
    if(users.some((u,i)=>i!==idx&&u.id===newId)){ toast('Cet identifiant est dÃ©jÃ  utilisÃ©.','error'); return; }
    if(pw&&pw.length<6){ toast('Le mot de passe doit contenir au moins 6 caractÃ¨res.','error'); return; }
    users[idx]={...users[idx],prenom,nom,role,service,id:newId};
    closeModal('modal-edit'); renderTable();
    toast(Compte de ${prenom} ${nom} mis Ã  jour.,'info');
  }

  function openDelete(idx){
    deleteIdx=idx;
    const u=users[idx];
    document.getElementById('del-name').textContent=${u.prenom} ${u.nom};
    document.getElementById('del-id').textContent=u.id;
    document.getElementById('modal-delete').classList.add('open');
  }

  function confirmDelete(){
    if(deleteIdx===null) return;
    const u=users[deleteIdx];
    users.splice(deleteIdx,1);
    deleteIdx=null;
    closeModal('modal-delete'); renderTable();
    toast(Compte ${u.id} supprimÃ©.,'error');
  }

  function toast(msg,type='success'){
    const icons={success:'<path d="M4 8l3 3 6-6" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>',error:'<path d="M6 6l6 6M12 6l-6 6" stroke="white" stroke-width="1.5" stroke-linecap="round"/>',info:'<circle cx="8" cy="8" r="1" fill="white"/><path d="M8 10v4" stroke="white" stroke-width="1.5" stroke-linecap="round"/>'};
    const c=document.getElementById('toast-container'),el=document.createElement('div');
    el.className=toast toast-${type};
    el.innerHTML=<div class="toast-icon"><svg width="16" height="16" viewBox="0 0 16 16" fill="none">${icons[type]}</svg></div>${msg};
    c.appendChild(el);
    setTimeout(()=>{ el.style.opacity='0'; el.style.transform='translateX(20px)'; el.style.transition='all 0.3s'; setTimeout(()=>el.remove(),300); },3200);
  }

  renderTable();
</script>

</body>
</html>