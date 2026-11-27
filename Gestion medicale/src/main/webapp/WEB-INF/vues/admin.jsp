<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String initiales   = (String) request.getAttribute("initiales");
    String flashOk     = (String) request.getAttribute("flashOk");
    String flashErr    = (String) request.getAttribute("flashErr");

    int cntTotal     = request.getAttribute("cntTotal")     != null ? (int) request.getAttribute("cntTotal")     : 0;
    int cntGastro    = request.getAttribute("cntGastro")    != null ? (int) request.getAttribute("cntGastro")    : 0;
    int cntDentiste  = request.getAttribute("cntDentiste")  != null ? (int) request.getAttribute("cntDentiste")  : 0;
    int cntInfirmier = request.getAttribute("cntInfirmier") != null ? (int) request.getAttribute("cntInfirmier") : 0;
    int cntSecretaire= request.getAttribute("cntSecretaire")!= null ? (int) request.getAttribute("cntSecretaire"): 0;

    @SuppressWarnings("unchecked")
    List<Map<String,String>> personnel = (List<Map<String,String>>) request.getAttribute("personnel");
    if (personnel == null) personnel = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DuoSanté — Administration</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    .admin-layout { display: grid; grid-template-columns: 220px 1fr; min-height: calc(100vh - 64px); }
    .admin-main   { background: var(--cream); overflow-y: auto; display: flex; flex-direction: column; }

    /* ── Topbar ─────────────────────────────────────────────── */
    .adm-topbar { background: var(--white); border-bottom: 1px solid var(--cream2); padding: 0 1.5rem; height: 58px; display: flex; align-items: center; justify-content: space-between; flex-shrink: 0; }
    .adm-title  { font-family: var(--font-head); font-size: 19px; font-weight: 600; color: var(--navy); }
    .adm-topbar-right { display: flex; align-items: center; gap: 10px; }
    .adm-search { display: flex; align-items: center; gap: 8px; background: var(--cream); border: 1px solid var(--cream2); border-radius: 6px; padding: 8px 12px; width: 220px; }
    .adm-search input { border: none; background: transparent; font-size: 13px; color: var(--navy); font-family: var(--font-body); outline: none; width: 100%; }
    .btn-add-member { background: var(--navy); color: var(--white); padding: 9px 18px; border-radius: 7px; font-size: 13px; font-weight: 500; border: none; cursor: pointer; display: flex; align-items: center; gap: 6px; font-family: var(--font-body); transition: background .2s; }
    .btn-add-member:hover { background: var(--navy3); }

    /* ── Flash ──────────────────────────────────────────────── */
    .flash-ok  { padding: 12px 1.5rem; background: #E8F6EE; border-bottom: 2px solid #A8D4BC; font-size: 13px; color: #1E5A3A; display: flex; align-items: center; gap: 8px; }
    .flash-err { padding: 12px 1.5rem; background: #FFF0F0; border-bottom: 2px solid #E8A8A8; font-size: 13px; color: #7A1E1E; display: flex; align-items: center; gap: 8px; }

    /* ── Body ───────────────────────────────────────────────── */
    .adm-body { padding: 1.5rem; flex: 1; }

    /* ── Stats KPI ──────────────────────────────────────────── */
    .adm-stats { display: grid; grid-template-columns: repeat(5, 1fr); gap: 1rem; margin-bottom: 1.5rem; }
    .adm-stat  { background: var(--white); border: 1px solid var(--cream2); border-radius: 12px; padding: 1.1rem 1.25rem; display: flex; align-items: center; gap: 12px; }
    .adm-stat-icon { width: 42px; height: 42px; border-radius: 10px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
    .icon-total { background: #EEF3FB; }
    .icon-gastro{ background: rgba(201,168,76,.15); }
    .icon-dent  { background: #E3F2FD; }
    .icon-inf   { background: #E8F6F0; }
    .icon-sec   { background: #F5E8FB; }
    .adm-stat-val   { font-family: var(--font-head); font-size: 26px; font-weight: 700; color: var(--navy); line-height: 1; }
    .adm-stat-label { font-size: 10px; color: var(--muted); text-transform: uppercase; letter-spacing: .07em; margin-top: 4px; }

    /* ── Panel cards ────────────────────────────────────────── */
    .adm-panel      { background: var(--white); border: 1px solid var(--cream2); border-radius: 12px; overflow: hidden; }
    .adm-panel-head { padding: 1rem 1.5rem; border-bottom: 1px solid var(--cream2); display: flex; align-items: center; justify-content: space-between; }
    .adm-panel-title{ font-family: var(--font-head); font-size: 15px; font-weight: 600; color: var(--navy); }
    .filter-bar     { padding: .7rem 1.5rem; border-bottom: 1px solid var(--cream2); display: flex; gap: 6px; flex-wrap: wrap; }
    .fchip { padding: 4px 14px; border-radius: 20px; font-size: 11px; cursor: pointer; border: 1px solid var(--cream2); color: var(--muted); background: transparent; transition: all .2s; font-family: var(--font-body); }
    .fchip.active { background: var(--navy); color: var(--white); border-color: var(--navy); }
    .cards-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(290px, 1fr)); gap: 1rem; padding: 1.25rem 1.5rem; }
    .empty-cards { padding: 3rem; text-align: center; color: var(--muted); font-size: 13px; }

    /* ── Staff card ─────────────────────────────────────────── */
    .staff-card { background: var(--white); border: 1px solid var(--cream2); border-radius: 12px; padding: 1.25rem; display: flex; flex-direction: column; gap: 1rem; transition: box-shadow .2s; }
    .staff-card:hover { box-shadow: 0 6px 20px rgba(11,30,61,.08); }
    .sc-top    { display: flex; align-items: flex-start; gap: 12px; }
    .sc-av     { width: 48px; height: 48px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-family: var(--font-head); font-size: 16px; font-weight: 700; flex-shrink: 0; }
    .av-gastro { background: rgba(201,168,76,.2);  color: #7A5A10; }
    .av-dent   { background: #E3F2FD;               color: #1565C0; }
    .av-inf    { background: #E8F6F0;               color: #1E5A3A; }
    .av-sec    { background: #F5E8FB;               color: #6B1E8A; }
    .sc-name   { font-family: var(--font-head); font-size: 15px; font-weight: 600; color: var(--navy); }
    .sc-role-badge { display: inline-flex; align-items: center; gap: 5px; padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 500; margin-top: 5px; }
    .rb-gastro { background: rgba(201,168,76,.15); color: #7A5A10; }
    .rb-dent   { background: #E3F2FD;              color: #1565C0; }
    .rb-inf    { background: #E8F6F0;              color: #1E5A3A; }
    .rb-sec    { background: #F5E8FB;              color: #6B1E8A; }
    .rb-dot    { width: 5px; height: 5px; border-radius: 50%; display: inline-block; }
    .sc-divider{ height: 1px; background: var(--cream2); }
    .sc-details{ display: flex; flex-direction: column; gap: 6px; }
    .sc-detail-row { display: flex; align-items: center; gap: 8px; font-size: 12px; color: var(--muted); }
    .sc-actions{ display: flex; gap: 8px; margin-top: 2px; }
    .btn-modifier  { flex: 1; padding: 8px; border-radius: 6px; font-size: 12px; font-weight: 500; background: #EEF3FB; color: var(--navy); border: 1px solid #D4E0F0; cursor: pointer; transition: all .15s; font-family: var(--font-body); }
    .btn-modifier:hover  { background: var(--navy); color: var(--white); }
    .btn-supprimer { padding: 8px 14px; border-radius: 6px; font-size: 12px; background: transparent; color: #B83232; border: 1px solid #F0D4D4; cursor: pointer; transition: all .15s; font-family: var(--font-body); }
    .btn-supprimer:hover { background: #B83232; color: var(--white); border-color: #B83232; }

    /* ── Modales ────────────────────────────────────────────── */
    .modal-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.38); z-index: 300; align-items: center; justify-content: center; }
    .modal-overlay.open { display: flex; }
    .modal-box { background: var(--white); border-radius: 14px; width: 100%; max-width: 480px; max-height: 92vh; overflow-y: auto; box-shadow: 0 24px 60px rgba(11,30,61,.2); animation: modal-in .22s ease; }
    @keyframes modal-in { from { opacity:0; transform:translateY(20px); } to { opacity:1; transform:translateY(0); } }
    .modal-head { padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--cream2); display: flex; align-items: center; gap: 10px; position: sticky; top: 0; background: var(--white); z-index: 1; }
    .modal-head-icon { width: 36px; height: 36px; border-radius: 8px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
    .mhi-create { background: rgba(201,168,76,.15); }
    .mhi-edit   { background: #E8F0FB; }
    .mhi-delete { background: #F0E8E8; }
    .modal-title { font-family: var(--font-head); font-size: 17px; font-weight: 600; color: var(--navy); flex: 1; }
    .modal-close { width: 28px; height: 28px; border-radius: 6px; background: var(--cream); border: none; font-size: 16px; color: var(--muted); cursor: pointer; }
    .modal-body  { padding: 1.5rem; display: flex; flex-direction: column; gap: 14px; }
    .modal-section-lbl { font-size: 10px; font-weight: 600; text-transform: uppercase; letter-spacing: .1em; color: var(--muted); padding-bottom: 8px; border-bottom: 1px solid var(--cream2); }
    .form-row-2  { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
    .fgm         { display: flex; flex-direction: column; gap: 6px; }
    .fgm label   { font-size: 11px; font-weight: 600; color: var(--navy); text-transform: uppercase; letter-spacing: .04em; }
    .fgm input, .fgm select { width: 100%; padding: 10px 13px; border: 1px solid var(--cream2); border-radius: 7px; font-size: 13px; color: var(--navy); font-family: var(--font-body); outline: none; box-sizing: border-box; transition: border-color .15s; }
    .fgm input:focus, .fgm select:focus { border-color: var(--navy); }
    .pw-wrap     { position: relative; }
    .pw-wrap input { padding-right: 70px; }
    .pw-toggle   { position: absolute; right: 12px; top: 50%; transform: translateY(-50%); font-size: 11px; color: var(--gold); cursor: pointer; font-weight: 500; }
    .fhint       { font-size: 11px; color: var(--muted); }
    .modal-footer{ padding: 1rem 1.5rem; border-top: 1px solid var(--cream2); display: flex; align-items: center; justify-content: flex-end; gap: 10px; position: sticky; bottom: 0; background: var(--white); }
    .btn-cancel-m  { padding: 9px 18px; border-radius: 6px; border: 1px solid var(--cream2); background: var(--white); font-size: 13px; color: var(--muted); cursor: pointer; font-family: var(--font-body); }
    .btn-ok-create { padding: 9px 20px; border-radius: 6px; border: none; background: var(--navy); color: var(--white); font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font-body); }
    .btn-ok-edit   { padding: 9px 20px; border-radius: 6px; border: none; background: #1E5A7A; color: var(--white); font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font-body); }
    .btn-ok-delete { padding: 9px 20px; border-radius: 6px; border: none; background: #B83232; color: var(--white); font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font-body); }
    .del-body  { padding: 1.5rem; text-align: center; }
    .del-icon  { width: 56px; height: 56px; background: #F0E8E8; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 1rem; }
    .del-title { font-family: var(--font-head); font-size: 18px; color: var(--navy); margin-bottom: .5rem; }
    .del-sub   { font-size: 13px; color: var(--muted); line-height: 1.7; }
    .del-warn  { margin-top: 1.25rem; padding: 10px 14px; background: #FFF0F0; border: 1px solid #F0D4D4; border-radius: 8px; font-size: 12px; color: #8A2020; text-align: left; line-height: 1.6; }
  </style>
</head>
<body>

<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">
    <img src="img/logo.png" alt="DuoSanté" style="width:75px;height:75px;object-fit:contain;">
    <div style="display:flex;flex-direction:column;line-height:1;">
      <span style="font-size:11px;color:rgba(255,255,255,.45);letter-spacing:.13em;text-transform:uppercase;font-weight:300;">Clinique Médicale</span>
      <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:23px;font-weight:600;color:#fff;">Duo<span style="color:#E8C96A;">Santé</span></span>
    </div>
  
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,.45);"><%= medecinNom %></span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,.1);color:white;">Déconnexion</a>
  </div>
</nav>

<% if (flashOk  != null) { %><div class="flash-ok">✓ <%= flashOk %></div><% } %>
<% if (flashErr != null) { %><div class="flash-err">✗ <%= flashErr %></div><% } %>

<div class="admin-layout">

  <!-- SIDEBAR -->
  <div class="dash-sidebar">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Administration</div>
      <a class="dash-nav-item active" href="admin">
        <svg width="15" height="15" viewBox="0 0 15 15" fill="none">
          <circle cx="5.5" cy="5" r="2.5" stroke="currentColor" stroke-width="1.2"/>
          <path d="M1.5 13c0-2.2 1.8-4 4-4s4 1.8 4 4" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
          <circle cx="11" cy="9.5" r="1.8" stroke="currentColor" stroke-width="1.2"/>
          <path d="M13.5 13c0-1.4-1.1-2.5-2.5-2.5" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
        </svg>
        Gestion du personnel
      </a>
    </div>
    <div class="dash-user">
      <div class="dash-user-av"><%= initiales %></div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role">Administrateur</div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="admin-main">
    <div class="adm-topbar">
      <div class="adm-title">Gestion du personnel</div>
      <div class="adm-topbar-right">
        <div class="adm-search">
          <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
            <circle cx="5.5" cy="5.5" r="4" stroke="#6B7A8D" stroke-width="1.3"/>
            <path d="M9 9l3.5 3.5" stroke="#6B7A8D" stroke-width="1.3" stroke-linecap="round"/>
          </svg>
          <input type="text" id="search-input" placeholder="Rechercher..." oninput="filterCards()">
        </div>
        <button class="btn-add-member" onclick="openModal('modal-create')">
          <svg width="12" height="12" viewBox="0 0 12 12" fill="none">
            <path d="M6 1v10M1 6h10" stroke="white" stroke-width="2" stroke-linecap="round"/>
          </svg>
          Ajouter un membre
        </button>
      </div>
    </div>

    <div class="adm-body">

      <!-- STATS KPI -->
      <div class="adm-stats">

        <div class="adm-stat">
          <div class="adm-stat-icon icon-total">
            <svg width="22" height="22" viewBox="0 0 22 22" fill="none">
              <circle cx="8" cy="7" r="3" stroke="#0B3A8A" stroke-width="1.5"/>
              <path d="M2 18c0-3 2.7-5.5 6-5.5" stroke="#0B3A8A" stroke-width="1.5" stroke-linecap="round"/>
              <circle cx="15" cy="9" r="2.5" stroke="#0B3A8A" stroke-width="1.5"/>
              <path d="M11 18c0-2.2 1.8-4 4-4s4 1.8 4 4" stroke="#0B3A8A" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
          </div>
          <div>
            <div class="adm-stat-val"><%= cntTotal %></div>
            <div class="adm-stat-label">Total personnel</div>
          </div>
        </div>

        <div class="adm-stat">
          <div class="adm-stat-icon icon-gastro">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
              <circle cx="10" cy="10" r="7" stroke="#C9A84C" stroke-width="1.5"/>
              <path d="M7 10c0-1.7.9-3 2-3s2 1.3 2 3-.9 3-2 3-2-1.3-2-3z" fill="#C9A84C" opacity=".5"/>
            </svg>
          </div>
          <div>
            <div class="adm-stat-val"><%= cntGastro %></div>
            <div class="adm-stat-label">Gastrologue(s)</div>
          </div>
        </div>

        <div class="adm-stat">
          <div class="adm-stat-icon icon-dent">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
              <path d="M6 3C4.3 3 3 4.8 3 7c0 1.5.4 3.5 1 5.5.4 1.4.8 2.5 1.5 3 .4.3.8.3 1.2 0 .4-.5.7-1.5 1-2.5.2-.8.4-1 1.3-1s1.1.2 1.3 1c.3 1 .6 2 1 2.5.4.3.8.3 1.2 0 .7-.5 1.1-1.6 1.5-3C14.6 10.5 15 8.5 15 7c0-2.2-1.3-4-3-4a3 3 0 00-2.5 1.3A3 3 0 007.5 3H6z" fill="#2E7DB8" opacity=".7"/>
            </svg>
          </div>
          <div>
            <div class="adm-stat-val"><%= cntDentiste %></div>
            <div class="adm-stat-label">Dentiste(s)</div>
          </div>
        </div>

        <div class="adm-stat">
          <div class="adm-stat-icon icon-inf">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
              <rect x="3" y="3" width="14" height="14" rx="3" stroke="#1E5A3A" stroke-width="1.5"/>
              <path d="M10 6v8M6 10h8" stroke="#1E5A3A" stroke-width="1.8" stroke-linecap="round"/>
            </svg>
          </div>
          <div>
            <div class="adm-stat-val"><%= cntInfirmier %></div>
            <div class="adm-stat-label">Assistant(e)s</div>
          </div>
        </div>

        <div class="adm-stat">
          <div class="adm-stat-icon icon-sec">
            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
              <path d="M4 16V7a2 2 0 012-2h8a2 2 0 012 2v9" stroke="#6B1E8A" stroke-width="1.5" stroke-linecap="round"/>
              <path d="M7 9h6M7 12h4" stroke="#6B1E8A" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
          </div>
          <div>
            <div class="adm-stat-val"><%= cntSecretaire %></div>
            <div class="adm-stat-label">Secrétaire(s)</div>
          </div>
        </div>

      </div><!-- /adm-stats -->

      <!-- PANEL MEMBRES -->
      <div class="adm-panel">
        <div class="adm-panel-head">
          <div class="adm-panel-title">Membres de la clinique</div>
          <span style="font-size:12px;color:var(--muted);" id="result-count"><%= cntTotal %> membre(s)</span>
        </div>
        <div class="filter-bar">
          <button class="fchip active" onclick="setFilter(this,'tous')">
            Tous (<%= cntTotal %>)
          </button>
          <button class="fchip" onclick="setFilter(this,'gastrologue')">
            🩺 Gastrologue (<%= cntGastro %>)
          </button>
          <button class="fchip" onclick="setFilter(this,'dentiste')">
            🦷 Dentiste (<%= cntDentiste %>)
          </button>
          <button class="fchip" onclick="setFilter(this,'infirmier')">
            💉 Assistant(e) (<%= cntInfirmier %>)
          </button>
          <button class="fchip" onclick="setFilter(this,'secretaire')">
            📋 Secrétaire (<%= cntSecretaire %>)
          </button>
        </div>

        <% if (personnel.isEmpty()) { %>
        <div class="empty-cards">Aucun membre enregistré.</div>
        <% } else { %>
        <div class="cards-grid" id="cards-grid">
          <%
            for (Map<String,String> u : personnel) {
              String role    = u.get("role");
              String avCls   = "gastrologue".equals(role) ? "av-gastro"
                             : "dentiste".equals(role)    ? "av-dent"
                             : "infirmier".equals(role)   ? "av-inf"
                             : "av-sec";
              String rbCls   = "gastrologue".equals(role) ? "rb-gastro"
                             : "dentiste".equals(role)    ? "rb-dent"
                             : "infirmier".equals(role)   ? "rb-inf"
                             : "rb-sec";
              String dotColor= "gastrologue".equals(role) ? "#C9A84C"
                             : "dentiste".equals(role)    ? "#2E7DB8"
                             : "infirmier".equals(role)   ? "#1E5A3A"
                             : "#6B1E8A";
              String roleLbl = u.get("roleFr") != null ? u.get("roleFr") : role;
          %>
          <div class="staff-card"
               data-role="<%= role %>"
               data-search="<%= (u.get("nomComplet") + " " + u.get("email")).toLowerCase() %>">

            <div class="sc-top">
              <div class="sc-av <%= avCls %>"><%= u.get("ini") %></div>
              <div>
                <div class="sc-name"><%= u.get("nomComplet") %></div>
                <span class="sc-role-badge <%= rbCls %>">
                  <span class="rb-dot" style="background:<%= dotColor %>;"></span>
                  <%= roleLbl %>
                </span>
              </div>
            </div>

            <div class="sc-divider"></div>

            <div class="sc-details">
              <div class="sc-detail-row">
                <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                  <rect x="1" y="2" width="11" height="9" rx="1.5" stroke="currentColor" stroke-width="1.2"/>
                  <path d="M1 4l5.5 4L12 4" stroke="currentColor" stroke-width="1.2"/>
                </svg>
                <%= u.get("email") %>
              </div>
              <div class="sc-detail-row">
                <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                  <rect x="1" y="1" width="11" height="11" rx="2" stroke="currentColor" stroke-width="1.2"/>
                  <path d="M4 1v2M9 1v2M1 5h11" stroke="currentColor" stroke-width="1.2"/>
                </svg>
                Ajouté le <%= u.get("date") %>
              </div>
              <div class="sc-detail-row">
                <svg width="13" height="13" viewBox="0 0 13 13" fill="none">
                  <circle cx="6.5" cy="6.5" r="5.5" stroke="currentColor" stroke-width="1.2"/>
                  <path d="M4 6.5l2 2 3.5-3.5" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
                </svg>
                <span style="color:var(--green);font-weight:500;">Compte actif</span>
              </div>
            </div>

            <div class="sc-actions">
              <button class="btn-modifier"
                onclick="openEdit(
                  '<%= u.get("id") %>',
                  '<%= u.get("prenom").replace("'","\\'") %>',
                  '<%= u.get("nom").replace("'","\\'") %>',
                  '<%= u.get("email") %>',
                  '<%= u.get("role") %>'
                )">✏ Modifier</button>
              <button class="btn-supprimer"
                onclick="openDelete('<%= u.get("id") %>','<%= u.get("nomComplet").replace("'","\\'") %>')">
                Supprimer
              </button>
            </div>
          </div>
          <% } %>
        </div>
        <% } %>
      </div><!-- /adm-panel -->

    </div><!-- /adm-body -->
  </div><!-- /admin-main -->
</div><!-- /admin-layout -->


<!-- ════════════════════════════════════════════════
     MODAL CRÉER
════════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-create" onclick="closeOnOutside(event,'modal-create')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-head-icon mhi-create">
        <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
          <path d="M9 2v14M2 9h14" stroke="#C9A84C" stroke-width="2" stroke-linecap="round"/>
        </svg>
      </div>
      <div class="modal-title">Ajouter un membre</div>
      <button class="modal-close" onclick="closeModal('modal-create')">✕</button>
    </div>
    <form method="post" action="admin">
      <input type="hidden" name="action" value="create">
      <div class="modal-body">
        <div class="modal-section-lbl">Identité</div>
        <div class="form-row-2">
          <div class="fgm">
            <label>Prénom *</label>
            <input type="text" name="prenom" placeholder="Ex : Karim" required>
          </div>
          <div class="fgm">
            <label>Nom *</label>
            <input type="text" name="nom" placeholder="Ex : Benali" required>
          </div>
        </div>
        <div class="fgm">
          <label>Rôle au cabinet *</label>
          <select name="role" required>
            <option value="">— Sélectionner —</option>
            <option value="gastrologue">🩺 Gastroentérologue</option>
            <option value="dentiste">🦷 Chirurgien Dentiste</option>
            <option value="infirmier">💉 Assistant(e)</option>
            <option value="secretaire">📋 Secrétaire Médicale</option>
          </select>
        </div>
        <div class="modal-section-lbl">Accès au système</div>
        <div class="fgm">
          <label>Email professionnel *</label>
          <input type="email" name="email" placeholder="prenom.nom@clinique.dz" required>
          <div class="fhint">Sera utilisé pour se connecter.</div>
        </div>
        <div class="fgm">
          <label>Mot de passe provisoire *</label>
          <div class="pw-wrap">
            <input type="password" id="c-pw" name="mot_de_passe" placeholder="Minimum 6 caractères" required>
            <span class="pw-toggle" onclick="togglePw('c-pw',this)">Afficher</span>
          </div>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel-m" onclick="closeModal('modal-create')">Annuler</button>
        <button type="submit" class="btn-ok-create">Créer le compte →</button>
      </div>
    </form>
  </div>
</div>


<!-- ════════════════════════════════════════════════
     MODAL MODIFIER
════════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-edit" onclick="closeOnOutside(event,'modal-edit')">
  <div class="modal-box">
    <div class="modal-head">
      <div class="modal-head-icon mhi-edit">
        <svg width="17" height="17" viewBox="0 0 17 17" fill="none">
          <path d="M2 15l3.5-.5L14 6a1.41 1.41 0 00-2-2L3 12.5 2 15z"
                stroke="#0B3A8A" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
      </div>
      <div class="modal-title">Modifier le membre</div>
      <button class="modal-close" onclick="closeModal('modal-edit')">✕</button>
    </div>
    <form method="post" action="admin">
      <input type="hidden" name="action"  value="edit">
      <input type="hidden" name="user_id" id="e-user-id">
      <div class="modal-body">
        <div class="modal-section-lbl">Identité</div>
        <div class="form-row-2">
          <div class="fgm">
            <label>Prénom *</label>
            <input type="text" name="prenom" id="e-prenom" required>
          </div>
          <div class="fgm">
            <label>Nom *</label>
            <input type="text" name="nom" id="e-nom" required>
          </div>
        </div>
        <div class="fgm">
          <label>Rôle</label>
          <select name="role" id="e-role">
            <option value="gastrologue">🩺 Gastroentérologue</option>
            <option value="dentiste">🦷 Chirurgien Dentiste</option>
            <option value="infirmier">💉 Assistant(e)</option>
            <option value="secretaire">📋 Secrétaire Médicale</option>
          </select>
        </div>
        <div class="modal-section-lbl">Accès au système</div>
        <div class="fgm">
          <label>Email *</label>
          <input type="email" name="email" id="e-email" required>
        </div>
        <div class="fgm">
          <label>Nouveau mot de passe
            <span style="color:var(--muted);font-weight:400;">(vide = inchangé)</span>
          </label>
          <div class="pw-wrap">
            <input type="password" id="e-pw" name="mot_de_passe" placeholder="Nouveau mot de passe...">
            <span class="pw-toggle" onclick="togglePw('e-pw',this)">Afficher</span>
          </div>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel-m" onclick="closeModal('modal-edit')">Annuler</button>
        <button type="submit" class="btn-ok-edit">Enregistrer →</button>
      </div>
    </form>
  </div>
</div>


<!-- ════════════════════════════════════════════════
     MODAL SUPPRIMER
════════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-delete" onclick="closeOnOutside(event,'modal-delete')">
  <div class="modal-box" style="max-width:420px;">
    <div class="modal-head">
      <div class="modal-head-icon mhi-delete">
        <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
          <path d="M3 5h12M8 5V3h2v2M7 8v6M11 8v6M4 5l1 10h8l1-10"
                stroke="#B83232" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
      </div>
      <div class="modal-title">Supprimer le membre</div>
      <button class="modal-close" onclick="closeModal('modal-delete')">✕</button>
    </div>
    <form method="post" action="admin">
      <input type="hidden" name="action"  value="delete">
      <input type="hidden" name="user_id" id="d-user-id">
      <div class="del-body">
        <div class="del-icon">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none">
            <path d="M12 9v5M12 16.5v.5" stroke="#B83232" stroke-width="2" stroke-linecap="round"/>
            <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"
                  stroke="#B83232" stroke-width="1.6"/>
          </svg>
        </div>
        <div class="del-title">Confirmer la suppression</div>
        <div class="del-sub">
          Vous êtes sur le point de supprimer le compte de<br>
          <strong id="d-nom" style="color:var(--navy);">—</strong>.
        </div>
        <div class="del-warn">
          ⚠ Cette action est irréversible. L'employé perdra immédiatement l'accès à la clinique.
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel-m" onclick="closeModal('modal-delete')">Annuler</button>
        <button type="submit" class="btn-ok-delete">Supprimer définitivement</button>
      </div>
    </form>
  </div>
</div>


<script>
let currentFilter = 'tous';

function setFilter(el, role) {
  document.querySelectorAll('.fchip').forEach(c => c.classList.remove('active'));
  el.classList.add('active');
  currentFilter = role;
  filterCards();
}

function filterCards() {
  const q = (document.getElementById('search-input').value || '').toLowerCase();
  let visible = 0;
  document.querySelectorAll('.staff-card').forEach(card => {
    const matchRole = currentFilter === 'tous' || card.dataset.role === currentFilter;
    const matchQ    = !q || (card.dataset.search || '').includes(q);
    const show      = matchRole && matchQ;
    card.style.display = show ? '' : 'none';
    if (show) visible++;
  });
  const rc = document.getElementById('result-count');
  if (rc) rc.textContent = visible + ' membre(s)';
}

function openModal(id)  { document.getElementById(id).classList.add('open');    }
function closeModal(id) { document.getElementById(id).classList.remove('open'); }
function closeOnOutside(e, id) {
  if (e.target === document.getElementById(id)) closeModal(id);
}

function togglePw(inputId, btn) {
  const i = document.getElementById(inputId);
  i.type = i.type === 'password' ? 'text' : 'password';
  btn.textContent = i.type === 'password' ? 'Afficher' : 'Masquer';
}

function openEdit(id, prenom, nom, email, role) {
  document.getElementById('e-user-id').value = id;
  document.getElementById('e-prenom').value  = prenom;
  document.getElementById('e-nom').value     = nom;
  document.getElementById('e-email').value   = email;
  document.getElementById('e-role').value    = role;
  document.getElementById('e-pw').value      = '';
  document.getElementById('e-pw').type       = 'password';
  document.querySelector('#modal-edit .pw-toggle').textContent = 'Afficher';
  openModal('modal-edit');
}

function openDelete(id, nom) {
  document.getElementById('d-user-id').value   = id;
  document.getElementById('d-nom').textContent = nom;
  openModal('modal-delete');
}
</script>

</body>
</html>
