<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Clinique DuoSanté – Connexion</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,400;0,600;0,700;1,400&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/Style.css">
  <style>
  /* ── Navbar — identique à index.jsp ─────────────────────── */
  .nav {
    position: fixed; top: 0; left: 0; right: 0; z-index: 100;
    display: flex; align-items: center; justify-content: space-between;
    padding: 0 2.5rem; height: 72px;
    background: rgba(11,30,61,0.96);
    backdrop-filter: blur(12px);
    border-bottom: 1px solid rgba(201,168,76,.18);
  }
  .nav-logo {
    display: flex; align-items: center; gap: 12px; text-decoration: none;
  }
  .nav-brand { display: flex; flex-direction: column; line-height: 1; }
  .nav-brand-top {
    font-size: 10px; color: rgba(255,255,255,.45);
    letter-spacing: .12em; text-transform: uppercase; font-weight: 300;
  }
  .nav-brand-name {
    font-family: 'Cormorant Garamond', Georgia, serif;
    font-size: 20px; color: #fff; font-weight: 600;
  }
  .nav-brand-name span { color: #E8C96A; }
  .nav-links-inner { display: flex; align-items: center; gap: 4px; }
  .nav-link {
     font-size: 13px; color: rgba(255,255,255,.6); text-decoration: none; padding: 6px 14px; border-radius: 6px; transition: all .2s;
  }
  .nav-link:hover { color: #fff; background: rgba(255,255,255,.06); }
  .nav-cta {
    margin-left: 8px; padding: 9px 20px; border-radius: 7px;
    background: #C9A84C; color: #0B1E3D; font-size: 13px;
    font-weight: 600; text-decoration: none; transition: all .2s;
  }
  .nav-cta:hover { background: #E8C96A; transform: translateY(-1px); }
  .nav-cta.active { background: #E8C96A; }

  /* Décaler le contenu sous la navbar fixe */
  body { padding-top: 72px; }

  /* ── Layout login ─────────────────────────────────────── */
    .login-page {
      min-height: calc(100vh - 64px);
      display: grid;
      grid-template-columns: 1fr 1fr;
    }

    /* ── Panneau gauche ───────────────────────────────────── */
    .login-left {
      background: var(--navy);
      padding: 3rem;
      display: flex;
      flex-direction: column;
      justify-content: center;
      position: relative;
      overflow: hidden;
    }
    .login-left::before {
      content: '';
      position: absolute;
      bottom: -120px; left: -120px;
      width: 400px; height: 400px;
      border: 1px solid rgba(201,168,76,0.1);
      border-radius: 50%;
    }
    .login-left::after {
      content: '';
      position: absolute;
      top: -60px; right: -60px;
      width: 220px; height: 220px;
      border: 1px solid rgba(201,168,76,0.07);
      border-radius: 50%;
    }

    /* Logo DuoSanté dans le panneau gauche */
    .login-brand {
      position: relative;
      z-index: 1;
      display: flex;
      align-items: center;
      gap: 14px;
      margin-bottom: 2.5rem;
    }
    .login-brand-logo {
      width: 64px;
      height: 64px;
      border-radius: 50%;
      overflow: hidden;
      flex-shrink: 0;
      background: #fff;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .login-brand-logo img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .login-brand-text .clinic-sub  { font-size: 11px; letter-spacing: 0.14em; text-transform: uppercase; color: rgba(255,255,255,0.45); }
    .login-brand-text .clinic-name { font-family: var(--font-head); font-size: 26px; color: var(--white); line-height: 1.1; }
    .login-brand-text .clinic-name span { color: var(--gold); }

    /* Texte de présentation */
    .login-illustration { position: relative; z-index: 1; }
    .login-ilu-tag   { font-size: 11px; letter-spacing: 0.12em; text-transform: uppercase; color: var(--gold); margin-bottom: 1rem; }
    .login-ilu-title { font-family: var(--font-head); font-size: 28px; color: var(--white); line-height: 1.4; margin-bottom: 1rem; }
    .login-ilu-title em { color: var(--gold); font-style: normal; }
    .login-ilu-sub   { font-size: 13px; color: rgba(255,255,255,0.5); line-height: 1.8; margin-bottom: 2rem; }

    /* Services badges */
    .login-services {
      display: flex;
      gap: 10px;
      margin-bottom: 2rem;
      flex-wrap: wrap;
    }
    .svc-badge-blue {
      background: rgba(26,47,85,0.6);
      border: 1px solid rgba(255,255,255,0.15);
      border-radius: 20px;
      padding: 6px 14px;
      font-size: 12px;
      color: rgba(255,255,255,0.8);
      display: flex;
      align-items: center;
      gap: 7px;
    }
    .svc-dot {
      width: 8px; height: 8px;
      border-radius: 50%;
      flex-shrink: 0;
    }
    .svc-dot-gastro  { background: var(--gold); }
    .svc-dot-dentaire { background: #5B9BD5; }

    /* Features */
    .login-features { display: flex; flex-direction: column; gap: 0.75rem; }
    .login-feat     { display: flex; align-items: center; gap: 12px; font-size: 13px; color: rgba(255,255,255,0.6); }
    .feat-check {
      width: 20px; height: 20px;
      background: rgba(201,168,76,0.15);
      border: 1px solid rgba(201,168,76,0.35);
      border-radius: 4px;
      display: flex; align-items: center; justify-content: center;
      flex-shrink: 0;
    }

    /* ── Panneau droit ────────────────────────────────────── */
    .login-right {
      background: var(--cream);
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 3rem;
    }
    .login-form-box { width: 100%; max-width: 380px; }

    .login-title { font-family: var(--font-head); font-size: 26px; color: var(--navy); margin-bottom: 0.4rem; }
    .login-sub   { font-size: 13px; color: var(--muted); margin-bottom: 2rem; line-height: 1.6; }

    /* Onglets rôles */
    .role-tabs {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 6px;
      background: var(--white);
      border: 1px solid var(--cream2);
      border-radius: 8px;
      padding: 4px;
      margin-bottom: 1.75rem;
    }
    .role-tab {
      text-align: center;
      padding: 8px 4px;
      border-radius: 6px;
      font-size: 11px;
      cursor: pointer;
      color: var(--muted);
      transition: all 0.2s;
      line-height: 1.4;
    }
    .role-tab.active {
      background: var(--navy);
      color: var(--white);
      font-weight: 500;
    }
    .role-tab .role-icon { font-size: 14px; display: block; margin-bottom: 2px; }

    /* Champ mot de passe avec toggle */
    .form-input-icon { position: relative; }
    .form-input-icon input { padding-right: 70px; }
    .input-suffix {
      position: absolute;
      right: 12px; top: 50%;
      transform: translateY(-50%);
      font-size: 11px;
      color: var(--muted);
      cursor: pointer;
      user-select: none;
    }
    .input-suffix:hover { color: var(--navy); }

    /* Bouton connexion */
    .btn-login {
      width: 100%;
      background: var(--navy);
      color: var(--white);
      padding: 13px;
      border-radius: 6px;
      font-size: 14px;
      font-weight: 500;
      cursor: pointer;
      border: none;
      font-family: var(--font-body);
      transition: background 0.2s;
      letter-spacing: 0.03em;
      margin-top: 0.5rem;
    }
    .btn-login:hover { background: var(--navy3); }

    .login-divider {
      display: flex;
      align-items: center;
      gap: 12px;
      margin: 1.25rem 0;
    }
    .divider-line { flex: 1; height: 1px; background: var(--cream2); }
    .divider-text { font-size: 11px; color: var(--muted); }

    .forgot { text-align: center; font-size: 12px; color: var(--muted); }
    .forgot span { color: var(--navy); cursor: pointer; font-weight: 500; }

    /* Alertes */
    .login-alert {
      display: flex; align-items: flex-start; gap: 10px;
      padding: 10px 14px;
      background: #FFF8E7;
      border: 1px solid #E8C97A;
      border-radius: 6px;
      margin-bottom: 1.25rem;
      font-size: 12px; color: #7A5A10; line-height: 1.6;
    }
    .login-error {
      display: flex; align-items: flex-start; gap: 10px;
      padding: 10px 14px;
      background: #FFF0F0;
      border: 1px solid #E8A8A8;
      border-radius: 6px;
      margin-bottom: 1.25rem;
      font-size: 12px; color: #7A1E1E; line-height: 1.6;
    }

    /* Animation erreur */
    @keyframes shake {
      0%,100% { transform: translateX(0); }
      25%      { transform: translateX(-8px); }
      75%      { transform: translateX(8px); }
    }
    .shake { animation: shake 0.3s; }
  
  /* ── NAV — copie exacte index.jsp ─────────────────────────────────── */
  :root {
    --font-serif: 'Cormorant Garamond', Georgia, serif;
    --gold:  #C9A84C;
    --gold2: #E8C96A;
    --white: #FFFFFF;
    --navy:  #0B1E3D;
  }
  .nav {
    position: fixed; top: 0; left: 0; right: 0; z-index: 1000;
    display: flex; align-items: center; justify-content: space-between;
    padding: 0 2.5rem; height: 72px;
    background: rgba(11,30,61,0.96);
    backdrop-filter: blur(12px);
    border-bottom: 1px solid rgba(201,168,76,.18);
    transition: background .3s;
  }
  .nav-logo { display: flex; align-items: center; gap: 12px; text-decoration: none; }
  .nav-logo img { width: 75px; height: 75px; object-fit: contain; }
  .nav-brand { display: flex; flex-direction: column; line-height: 1; }
  .nav-brand-top  { font-size: 10px; color: rgba(255,255,255,.45); letter-spacing: .12em; text-transform: uppercase; font-weight: 300; }
  .nav-brand-name { font-family: var(--font-serif); font-size: 20px; color: var(--white); font-weight: 600; }
  .nav-brand-name span { color: var(--gold2); }
  .nav-links-inner { display: flex; align-items: center; gap: 4px; }
  .nav-link { font-size: 13px !important; color: rgba(255,255,255,.6) !important; text-decoration: none !important; padding: 6px 14px; border-radius: 6px; transition: all .2s; text-transform: none !important; letter-spacing: normal !important; font-weight: 400 !important; }
  .nav-link:hover { color: var(--white) !important; background: rgba(255,255,255,.06); }
  .nav-link.active { color: var(--gold2) !important; }
  .nav-cta { margin-left: 8px; padding: 9px 20px; border-radius: 7px; background: var(--gold); color: var(--navy) !important; font-size: 13px !important; font-weight: 600 !important; text-decoration: none !important; transition: all .2s; text-transform: none !important; letter-spacing: normal !important; }
  .nav-cta:hover { background: var(--gold2); transform: translateY(-1px); }
  body { padding-top: 72px; }
  /* ──────────────────────────────────────────────────────────────────── */

  </style>
</head>
<body>

<!-- ── Navbar ──────────────────────────────────────────────────────────── -->
<nav class="nav" id="main-nav">
  <a class="nav-logo" href="${pageContext.request.contextPath}/index.jsp">
    <img src="${pageContext.request.contextPath}/img/logo.png" alt="DuoSanté">
    <div class="nav-brand">
      <span class="nav-brand-top">Clinique Médicale</span>
      <span class="nav-brand-name">Duo<span>Santé</span></span>
    </div>
  </a>
  <div class="nav-links-inner">
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#accueil">Accueil</a>
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#services">Services</a>
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#parcours">Parcours patient</a>
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#equipe">Équipe</a>
    <a class="nav-cta active" href="${pageContext.request.contextPath}/login">Espace pro →</a>
  </div>
</nav>

<!-- ── Page login ──────────────────────────────────────────────────────── -->
<div class="login-page">

  <!-- Panneau gauche : présentation -->
  <div class="login-left">

    <!-- Branding -->
    <div class="login-brand">
      <div class="login-brand-text">
        <div class="clinic-sub">Espace Professionnel</div>
        <div class="clinic-name">Clinique <span>Duo</span>Santé</div>
      </div>
    </div>

    <div class="login-illustration">
      <div class="login-ilu-tag">Système de gestion médicale</div>
      <h2 class="login-ilu-title">
        Deux spécialités,<br>
        <em>un seul dossier</em><br>
        patient unifié.
      </h2>
      <p class="login-ilu-sub">
        Gérez consultations, examens, traitements et ordonnances
        pour la gastroentérologie et la chirurgie dentaire depuis
        une interface unifiée et sécurisée.
      </p>

      <!-- Badges services -->
      <div class="login-services">
        <div class="svc-badge-blue">
          <span class="svc-dot svc-dot-gastro"></span>
          Gastroentérologie
        </div>
        <div class="svc-badge-blue">
          <span class="svc-dot svc-dot-dentaire"></span>
          Chirurgie Dentaire
        </div>
      </div>

      <!-- Features -->
      <div class="login-features">
        <div class="login-feat">
          <div class="feat-check">
            <svg width="10" height="8" viewBox="0 0 10 8" fill="none">
              <path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
          </div>
          Dossier médical unique partagé entre services
        </div>
        <div class="login-feat">
          <div class="feat-check">
            <svg width="10" height="8" viewBox="0 0 10 8" fill="none">
              <path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
          </div>
          Consultations, examens et traitements en temps réel
        </div>
        <div class="login-feat">
          <div class="feat-check">
            <svg width="10" height="8" viewBox="0 0 10 8" fill="none">
              <path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
          </div>
          Ordonnances imprimables générées automatiquement
        </div>
        <div class="login-feat">
          <div class="feat-check">
            <svg width="10" height="8" viewBox="0 0 10 8" fill="none">
              <path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
          </div>
          Accès sécurisé et cloisonné par rôle
        </div>
      </div>
    </div>
  </div>

  <!-- Panneau droit : formulaire -->
  <div class="login-right">
    <div class="login-form-box" id="login-box">

      <div class="login-title">Connexion</div>
      <p class="login-sub">Identifiez-vous avec votre adresse email professionnelle.</p>

     
      <!-- Message d'erreur -->
      <% if (request.getAttribute("loginError") != null) { %>
      <div class="login-error">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
          <circle cx="7" cy="7" r="6" stroke="#E8A8A8" stroke-width="1.2"/>
          <path d="M7 4v3.5M7 9.5v.5" stroke="#C0504D" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
        <%= request.getAttribute("loginError") %>
      </div>
      <% } %>

      <!-- Info -->
      <div class="login-alert">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
          <circle cx="7" cy="7" r="6" stroke="#C9A84C" stroke-width="1.2"/>
          <path d="M7 4v3.5M7 9.5v.5" stroke="#C9A84C" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
        Utilisez votre adresse email professionnelle. Contactez l'administrateur si vous avez perdu vos accès.
      </div>

      <!-- Formulaire -->
      <form method="post" action="${pageContext.request.contextPath}/login" id="login-form">
        <div class="form-group">
          <label class="form-label">Email professionnel</label>
          <input class="form-input" type="email" name="identifiant"
                 placeholder="ex : prenom.nom@duosante.dz" autocomplete="email">
        </div>
        <div class="form-group">
          <label class="form-label">Mot de passe</label>
          <div class="form-input-icon">
            <input class="form-input" type="password" name="mot_de_passe"
                   id="login-pw" placeholder="••••••••" autocomplete="current-password">
            <span class="input-suffix" id="pw-toggle" onclick="togglePw()">Afficher</span>
          </div>
        </div>
        <button type="submit" class="btn-login">
          Accéder à l'espace professionnel →
        </button>
      </form>

      <div class="login-divider">
        <div class="divider-line"></div>
        <div class="divider-text">besoin d'aide ?</div>
        <div class="divider-line"></div>
      </div>
      <div class="forgot">
        Identifiants oubliés ?
        <span>Contacter l'administrateur ↗</span>
      </div>

    </div>
  </div>
</div>

<script>
// Toggle password visibility
function togglePw() {
  const i  = document.getElementById('login-pw');
  const lbl = document.getElementById('pw-toggle');
  if (i.type === 'password') {
    i.type = 'text';
    lbl.textContent = 'Masquer';
  } else {
    i.type = 'password';
    lbl.textContent = 'Afficher';
  }
}

// Onglets rôles (visuels uniquement)
document.querySelectorAll('.role-tab').forEach(tab => {
  tab.addEventListener('click', () => {
    document.querySelectorAll('.role-tab').forEach(t => t.classList.remove('active'));
    tab.classList.add('active');
  });
});

// Animation shake si erreur
<% if (request.getAttribute("loginError") != null) { %>
window.addEventListener('load', () => {
  const box = document.getElementById('login-box');
  box.classList.add('shake');
  setTimeout(() => box.classList.remove('shake'), 350);
});
<% } %>
</script>
</body>
</html>
