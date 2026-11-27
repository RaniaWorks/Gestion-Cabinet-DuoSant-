<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String medecinNom  = (String) session.getAttribute("medecinNom");
    String medecinRole = (String) session.getAttribute("medecinRole");
    String patientId   = (String) request.getAttribute("patientId");
    String dpIni       = (String) request.getAttribute("dpIni");

    Map<String,String> patient               = (Map<String,String>)       request.getAttribute("patient");
    List<Map<String,String>> consultations   = (List<Map<String,String>>) request.getAttribute("consultations");
    List<Map<String,String>> ordonnances     = (List<Map<String,String>>) request.getAttribute("ordonnances");
    List<Map<String,String>> examens         = (List<Map<String,String>>) request.getAttribute("examens");
    List<Map<String,String>> sidebarPatients = (List<Map<String,String>>) request.getAttribute("sidebarPatients");

    String[] avColors     = {"#E8F0FB","#E8F6F0","#FBF0E8","#F0E8FB","#E1F5EE"};
    String[] avTextColors = {"#0B1E3D","#1E5A3A","#5A2A0B","#3A1E5A","#085041"};

    int idNum = 0;
    try { idNum = Integer.parseInt(patient.get("id")); } catch(Exception e2) {}
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – <%= patient.get("nom") %></title>
  <link rel="stylesheet" href="Style.css">
  <style>
    .detail-layout{display:grid;grid-template-columns:280px 1fr;min-height:calc(100vh - 64px);flex:1;min-width:0;}
    .detail-sidebar{background:var(--white);border-right:1px solid var(--cream2);display:flex;flex-direction:column;overflow:hidden;}
    .sidebar-search{padding:10px;border-bottom:1px solid var(--cream2);}
    .sidebar-search input{width:100%;padding:8px 10px;border:1px solid var(--cream2);border-radius:6px;background:var(--cream);font-size:12px;color:var(--navy);font-family:var(--font-body);outline:none;}
    .sidebar-list{flex:1;overflow-y:auto;}
    .sidebar-item{padding:12px 10px;cursor:pointer;border-bottom:1px solid var(--cream2);display:flex;align-items:center;gap:8px;transition:background 0.15s;text-decoration:none;}
    .sidebar-item:hover{background:var(--cream);}
    .sidebar-item.active{background:#EEF3FB;border-left:3px solid var(--navy);}
    .si-av{width:34px;height:34px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:700;flex-shrink:0;background:#E8F0FB;color:#0B1E3D;}
    .si-name{font-size:13px;font-weight:500;color:var(--navy);overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
    .si-diag{font-size:11px;color:var(--muted);overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
    .detail-main{background:var(--cream);overflow-y:auto;display:flex;flex-direction:column;}
    .detail-topbar{background:var(--white);border-bottom:1px solid var(--cream2);padding:0 1.5rem;height:56px;display:flex;align-items:center;justify-content:space-between;flex-shrink:0;}
    .detail-topbar-left{display:flex;align-items:center;gap:1rem;}
    .btn-retour{font-size:12px;color:var(--muted);text-decoration:none;transition:color 0.2s;}
    .btn-retour:hover{color:var(--navy);}
    .detail-patient-name{font-family:var(--font-head);font-size:16px;font-weight:600;color:var(--navy);}
    .detail-topbar-right{display:flex;align-items:center;gap:8px;}
    .btn-print{padding:7px 14px;border-radius:5px;border:1px solid var(--cream2);background:var(--white);font-size:12px;color:var(--muted);cursor:pointer;font-family:var(--font-body);}
    .detail-scroll{flex:1;padding:1.5rem;display:flex;flex-direction:column;gap:1rem;}
    .patient-header{background:var(--navy);border-radius:12px;padding:1.5rem;display:flex;align-items:flex-start;gap:1.25rem;}
    .ph-av{width:56px;height:56px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-family:var(--font-head);font-size:20px;font-weight:700;flex-shrink:0;background:var(--gold);color:var(--navy);}
    .ph-name{font-family:var(--font-head);font-size:22px;color:var(--white);}
    .ph-id{font-size:12px;color:rgba(255,255,255,0.45);margin-top:3px;}
    .ph-meta{display:flex;gap:1.5rem;margin-top:1rem;flex-wrap:wrap;}
    .ph-meta-item{font-size:12px;color:rgba(255,255,255,0.55);}
    .ph-meta-item strong{display:block;color:var(--gold);font-size:14px;font-weight:500;}
    .ph-status{margin-left:auto;text-align:right;display:flex;flex-direction:column;gap:6px;}
    .info-quick{display:grid;grid-template-columns:repeat(4,1fr);gap:1rem;}
    .iq-box{background:var(--white);border-radius:10px;border:1px solid var(--cream2);padding:1rem 1.25rem;text-align:center;}
    .iq-val{font-family:var(--font-head);font-size:20px;font-weight:700;color:var(--navy);}
    .iq-label{font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:0.06em;margin-top:4px;}
    .detail-dos-grid{display:grid;grid-template-columns:1fr 1fr;gap:1rem;}
    .dos-panel{background:var(--white);border-radius:10px;border:1px solid var(--cream2);}
    .dos-panel-head{padding:1rem 1.25rem;border-bottom:1px solid var(--cream2);display:flex;align-items:center;justify-content:space-between;}
    .dos-panel-title{font-weight:500;font-size:14px;color:var(--navy);}
    .dos-panel-body{padding:1rem 1.25rem;}
    .examens-table{width:100%;border-collapse:collapse;}
    .examens-table th{font-size:10px;text-transform:uppercase;letter-spacing:0.06em;color:var(--muted);padding:6px 10px;text-align:left;background:var(--cream);font-weight:500;border-bottom:1px solid var(--cream2);}
    .examens-table td{padding:10px;border-bottom:1px solid var(--cream2);font-size:13px;color:var(--navy);}
    .examens-table tr:last-child td{border-bottom:none;}
    .allergie-warn{margin-top:12px;padding:10px 14px;background:#FFF8E7;border:1px solid #E8C97A;border-radius:6px;font-size:12px;color:#7A5A10;line-height:1.6;}
    .antecedents-box{padding:12px 14px;background:var(--cream);border-radius:8px;font-size:13px;color:var(--navy);line-height:1.7;}
    /* Modal consultation */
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
      <path d="M10 5v10M6 8c0-1.1.9-2 2-2h4a2 2 0 010 4H8a2 2 0 000 4h4" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
    </svg>
    Cabinet Gastro
  </a>
  <div class="nav-links">
    <span style="font-size:12px;color:rgba(255,255,255,0.4);"><%= medecinNom %></span>
    <a class="nav-cta" href="logout.jsp" style="background:rgba(255,255,255,0.1);color:white;">Déconnexion</a>
  </div>
</nav>

<div style="display:flex;min-height:calc(100vh - 64px);">

  <!-- NAV SIDEBAR -->
  <div class="dash-sidebar" style="flex-shrink:0;">
    <div class="dash-nav-section">
      <div class="dash-nav-label">Principal</div>
      <a class="dash-nav-item" href="dashboard-medecin">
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
      <div class="dash-user-av"><%= dpIni %></div>
      <div>
        <div class="dash-user-name"><%= medecinNom %></div>
        <div class="dash-user-role">Gastroentérologue</div>
      </div>
      <a class="dash-logout" href="logout.jsp">↩</a>
    </div>
  </div>

  <!-- DETAIL LAYOUT -->
  <div style="flex:1;display:flex;flex-direction:column;overflow-y:auto;background:var(--cream);">

    <!-- CONTENU PATIENT -->
    <div class="detail-main">
      <div class="detail-topbar">
        <div class="detail-topbar-left">
          <a href="dossiers" class="btn-retour">← Retour à la liste</a>
          <div class="detail-patient-name"><%= patient.get("nom") %></div>
        </div>
        <div class="detail-topbar-right">
          <button class="btn-print" onclick="window.print()">Imprimer</button>
          <% if ("gastrologue".equals(medecinRole)) { %>
          <%-- NOUVEAU : bouton ouvre le modal au lieu de naviguer vers nouvelle-consultation.jsp --%>
          <button class="btn-gold"
                  onclick="openConsultModal('<%= patientId %>', '', 'dossier')"
                  style="font-size:12px;padding:7px 16px;cursor:pointer;border:none;font-family:var(--font-body);">
            + Consultation
          </button>
          <% } %>
          <% if ("infirmier".equals(medecinRole)) { %>
          <a class="btn-gold" href="nouvel-examen.jsp?patient_id=<%= patientId %>"
             style="font-size:12px;padding:7px 16px;">+ Examen</a>
          <% } %>
        </div>
      </div>

      <div class="detail-scroll">

        <!-- EN-TÊTE PATIENT -->
        <div class="patient-header">
          <div class="ph-av"><%= patient.get("ini") %></div>
          <div style="flex:1;">
            <div class="ph-name"><%= patient.get("nom") %></div>
            <div class="ph-id">
              Patient #<%= patient.get("id") %> ·
              <%= "M".equals(patient.get("sexe")) ? "Homme" : "Femme" %> ·
              <%= patient.get("adresse") %>
            </div>
            <div class="ph-meta">
              <div class="ph-meta-item">
                <strong><%= patient.get("age") %> ans</strong><span>Âge</span>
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
            </div>
          </div>
          <div class="ph-status">
            <span class="status-pill s-blue" style="font-size:11px;">Dossier actif</span>
            <span style="font-size:11px;color:rgba(255,255,255,0.4);margin-top:4px;">#<%= patientId %></span>
          </div>
        </div>

        <!-- STATS RAPIDES -->
        <div class="info-quick">
          <div class="iq-box">
            <div class="iq-val"><%= consultations.size() %></div>
            <div class="iq-label">Consultations</div>
          </div>
          <div class="iq-box">
            <div class="iq-val"><%= examens.size() %></div>
            <div class="iq-label">Examens</div>
          </div>
          <div class="iq-box">
            <div class="iq-val"><%= ordonnances.size() %></div>
            <div class="iq-label">Médicaments prescrits</div>
          </div>
          <div class="iq-box">
            <%
              long enAttente = examens.stream()
                  .filter(e -> "en_attente".equals(e.get("statut"))).count();
            %>
            <div class="iq-val" style="color:<%= enAttente > 0 ? "var(--amber)" : "var(--green)" %>">
              <%= enAttente %>
            </div>
            <div class="iq-label">Résultats en attente</div>
          </div>
        </div>

        <!-- PANELS -->
        <div class="detail-dos-grid">

          <!-- Antécédents -->
          <div class="dos-panel">
            <div class="dos-panel-head">
              <div class="dos-panel-title">Antécédents médicaux</div>
            </div>
            <div class="dos-panel-body">
              <div class="antecedents-box"><%= patient.get("antecedents") %></div>
              <% if (!"Aucune".equalsIgnoreCase(patient.get("allergie")) && !"—".equals(patient.get("allergie"))) { %>
              <div class="allergie-warn">
                ⚠ Allergie connue : <strong><%= patient.get("allergie") %></strong>.
                Vérifier avant toute prescription.
              </div>
              <% } %>
            </div>
          </div>

          <!-- Médicaments -->
          <div class="dos-panel">
            <div class="dos-panel-head">
              <div class="dos-panel-title">Médicaments prescrits</div>
            </div>
            <div class="dos-panel-body">
              <div class="ordo-list">
                <% if (ordonnances.isEmpty()) { %>
                <div style="color:var(--muted);font-size:13px;">Aucune prescription enregistrée.</div>
                <% } %>
                <% for (Map<String,String> o : ordonnances) { %>
                <div class="ordo-item">
                  <div class="ordo-dot"></div>
                  <div>
                    <div class="ordo-name"><%= o.get("med") %></div>
                    <div class="ordo-dose">
                      <%= o.get("dose") %>
                      <%= !o.get("duree").isEmpty() ? " · " + o.get("duree") : "" %>
                    </div>
                    <% if (!o.get("instruct").isEmpty()) { %>
                    <div style="font-size:11px;color:var(--muted);margin-top:2px;"><%= o.get("instruct") %></div>
                    <% } %>
                  </div>
                </div>
                <% } %>
              </div>
            </div>
          </div>

          <!-- Historique consultations -->
          <div class="dos-panel">
            <div class="dos-panel-head">
              <div class="dos-panel-title">Historique des consultations</div>
            </div>
            <div class="dos-panel-body">
              <div class="consult-timeline">
                <% if (consultations.isEmpty()) { %>
                <div style="color:var(--muted);font-size:13px;">Aucune consultation enregistrée.</div>
                <% } %>
                <% for (Map<String,String> c : consultations) { %>
                <div class="consult-item">
                  <div class="consult-date-col">
                    <div class="consult-day"><%= c.get("jour") %></div>
                    <div class="consult-month"><%= c.get("mois") %></div>
                  </div>
                  <div class="consult-line"></div>
                  <div class="consult-body">
                    <div class="consult-type"><%= c.get("motif") %></div>
                    <div class="consult-med"><%= c.get("med") %></div>
                    <div class="consult-note"><strong>Diagnostic :</strong> <%= c.get("diag") %></div>
                    <% if (!c.get("obs").isEmpty()) { %>
                    <div class="consult-note" style="margin-top:4px;"><%= c.get("obs") %></div>
                    <% } %>
                  </div>
                </div>
                <% } %>
              </div>
            </div>
          </div>

          <!-- Examens -->
          <div class="dos-panel">
            <div class="dos-panel-head">
              <div class="dos-panel-title">Examens endoscopiques</div>
            </div>
            <div class="dos-panel-body">
              <% if (examens.isEmpty()) { %>
              <div style="color:var(--muted);font-size:13px;">Aucun examen enregistré.</div>
              <% } else { %>
              <table class="examens-table">
                <thead>
                  <tr><th>Date</th><th>Type d'examen</th><th>Statut</th></tr>
                </thead>
                <tbody>
                  <% for (Map<String,String> ex : examens) {
                         String st = ex.get("statut");
                         String sc = "en_attente".equals(st)        ? "s-amber" :
                                     "termine".equals(st)           ? "s-blue"  :
                                     "resultats_arrives".equals(st) ? "s-green" : "s-amber";
                         String sl = "en_attente".equals(st)        ? "En attente" :
                                     "termine".equals(st)           ? "Examen terminé" :
                                     "resultats_arrives".equals(st) ? "Résultats reçus" : "—";
                  %>
                  <tr>
                    <td style="color:var(--muted);font-size:12px;"><%= ex.get("date") %></td>
                    <td><%= ex.get("motif") %></td>
                    <td><span class="status-pill <%= sc %>"><%= sl %></span></td>
                  </tr>
                  <% } %>
                </tbody>
              </table>
              <% } %>
              <% if ("assistant".equals(medecinRole)) { %>
              <div style="margin-top:12px;padding:10px 14px;background:#E8F6EE;border:1px solid #A8D4BC;border-radius:6px;font-size:12px;color:#1E5A3A;">
                Pour notifier le patient, appelez le <strong><%= patient.get("tel") %></strong>.
              </div>
              <% } %>
            </div>
          </div>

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