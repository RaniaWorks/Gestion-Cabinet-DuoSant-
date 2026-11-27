<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Gastro – Connexion</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/Style.css">
  <style>
    .login-page{min-height:calc(100vh - 64px);display:grid;grid-template-columns:1fr 1fr;}
    .login-left{background:var(--navy);padding:3rem;display:flex;flex-direction:column;justify-content:center;position:relative;overflow:hidden;}
    .login-left::before{content:'';position:absolute;bottom:-120px;left:-120px;width:400px;height:400px;border:1px solid rgba(201,168,76,0.1);border-radius:50%;}
    .login-left::after{content:'';position:absolute;top:-60px;right:-60px;width:220px;height:220px;border:1px solid rgba(201,168,76,0.07);border-radius:50%;}
    .login-illustration{position:relative;z-index:1;}
    .login-ilu-tag{font-size:11px;letter-spacing:0.12em;text-transform:uppercase;color:var(--gold);margin-bottom:1rem;}
    .login-ilu-title{font-family:var(--font-head);font-size:34px;color:var(--white);line-height:1.3;margin-bottom:1rem;}
    .login-ilu-title em{color:var(--gold);font-style:normal;}
    .login-ilu-sub{font-size:14px;color:rgba(255,255,255,0.55);line-height:1.8;margin-bottom:2.5rem;}
    .login-features{display:flex;flex-direction:column;gap:0.875rem;}
    .login-feat{display:flex;align-items:center;gap:12px;font-size:13px;color:rgba(255,255,255,0.65);}
    .feat-check{width:20px;height:20px;background:rgba(201,168,76,0.2);border:1px solid rgba(201,168,76,0.4);border-radius:4px;display:flex;align-items:center;justify-content:center;flex-shrink:0;}
    .login-right{background:var(--cream);display:flex;align-items:center;justify-content:center;padding:3rem;}
    .login-form-box{width:100%;max-width:360px;}
    .login-title{font-family:var(--font-head);font-size:26px;color:var(--navy);margin-bottom:0.5rem;}
    .login-sub{font-size:13px;color:var(--muted);margin-bottom:2rem;line-height:1.6;}
    .role-tabs{display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px;background:var(--white);border:1px solid var(--cream2);border-radius:8px;padding:4px;margin-bottom:1.75rem;}
    .role-tab{text-align:center;padding:8px 4px;border-radius:6px;font-size:12px;cursor:pointer;color:var(--muted);transition:all 0.2s;}
    .role-tab.active{background:var(--navy);color:var(--white);font-weight:500;}
    .form-input-icon{position:relative;}
    .form-input-icon input{padding-right:60px;}
    .input-suffix{position:absolute;right:12px;top:50%;transform:translateY(-50%);font-size:11px;color:var(--muted);cursor:pointer;}
    .btn-login{width:100%;background:var(--navy);color:var(--white);padding:13px;border-radius:6px;font-size:14px;font-weight:500;cursor:pointer;border:none;font-family:var(--font-body);transition:background 0.2s;letter-spacing:0.03em;margin-top:0.5rem;}
    .btn-login:hover{background:var(--navy3);}
    .login-divider{display:flex;align-items:center;gap:12px;margin:1.25rem 0;}
    .divider-line{flex:1;height:1px;background:var(--cream2);}
    .divider-text{font-size:11px;color:var(--muted);}
    .forgot{text-align:center;font-size:12px;color:var(--muted);}
    .forgot span{color:var(--navy);cursor:pointer;font-weight:500;}
    .login-alert{display:flex;align-items:flex-start;gap:10px;padding:10px 14px;background:#FFF8E7;border:1px solid #E8C97A;border-radius:6px;margin-bottom:1.25rem;font-size:12px;color:#7A5A10;line-height:1.6;}
    .login-error{display:flex;align-items:flex-start;gap:10px;padding:10px 14px;background:#FFF0F0;border:1px solid #E8A8A8;border-radius:6px;margin-bottom:1.25rem;font-size:12px;color:#7A1E1E;line-height:1.6;}
    @keyframes shake{0%,100%{transform:translateX(0)}25%{transform:translateX(-8px)}75%{transform:translateX(8px)}}
    .shake{animation:shake 0.3s;}
  </style>
</head>
<body>

<nav class="site-nav">
  <a class="nav-logo" href="${pageContext.request.contextPath}/index.jsp">
    <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
      <circle cx="10" cy="10" r="9" stroke="#C9A84C" stroke-width="1.5"/>
      <path d="M10 5v10M6 8c0-1.1.9-2 2-2h4a2 2 0 010 4H8a2 2 0 000 4h4" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/>
    </svg>
    Cabinet Gastro
  </a>
  <div class="nav-links">
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp">Accueil</a>
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#examens">Examens</a>
    <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#equipe">Équipe</a>
    <a class="nav-cta active" href="${pageContext.request.contextPath}/login">Se connecter</a>
  </div>
</nav>

<div class="login-page">
  <div class="login-left">
    <div class="login-illustration">
      <div class="login-ilu-tag">Espace professionnel sécurisé</div>
      <h2 class="login-ilu-title">Cabinet<br>Dr. Benali<br><em>Gastroentérologie</em></h2>
      <p class="login-ilu-sub">Gérez les dossiers patients, consultations, examens endoscopiques et résultats depuis une interface unifiée.</p>
      <div class="login-features">
        <div class="login-feat">
          <div class="feat-check"><svg width="10" height="8" viewBox="0 0 10 8" fill="none"><path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/></svg></div>
          Dossiers médicaux patients en temps réel
        </div>
        <div class="login-feat">
          <div class="feat-check"><svg width="10" height="8" viewBox="0 0 10 8" fill="none"><path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/></svg></div>
          Suivi des consultations et ordonnances
        </div>
        <div class="login-feat">
          <div class="feat-check"><svg width="10" height="8" viewBox="0 0 10 8" fill="none"><path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/></svg></div>
          Gestion des examens endoscopiques
        </div>
        <div class="login-feat">
          <div class="feat-check"><svg width="10" height="8" viewBox="0 0 10 8" fill="none"><path d="M1 4l3 3 5-6" stroke="#C9A84C" stroke-width="1.5" stroke-linecap="round"/></svg></div>
          Suivi des résultats de laboratoire
        </div>
      </div>
    </div>
  </div>

  <div class="login-right">
    <div class="login-form-box" id="login-box">
      <div class="login-title">Connexion</div>
      <p class="login-sub">Identifiez-vous avec votre adresse email professionnelle.</p>

      <div class="role-tabs">
        <div class="role-tab active" onclick="setRole(this)">Gastrologue</div>
        <div class="role-tab" onclick="setRole(this)">Infirmier(e)</div>
        <div class="role-tab" onclick="setRole(this)">Assistant(e)</div>
      </div>

      <% if (request.getAttribute("loginError") != null) { %>
      <div class="login-error">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none"><circle cx="7" cy="7" r="6" stroke="#E8A8A8" stroke-width="1.2"/><path d="M7 4v4M7 9.5v.5" stroke="#E8A8A8" stroke-width="1.2" stroke-linecap="round"/></svg>
        <%= request.getAttribute("loginError") %>
      </div>
      <% } %>

      <div class="login-alert">
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none"><circle cx="7" cy="7" r="6" stroke="#C9A84C" stroke-width="1.2"/><path d="M7 4v4M7 9.5v.5" stroke="#C9A84C" stroke-width="1.2" stroke-linecap="round"/></svg>
        Utilisez votre adresse email professionnelle. Contactez le Dr. Benali si vous avez perdu vos accès.
      </div>

      <form method="post" action="${pageContext.request.contextPath}/login" id="login-form">
        <div class="form-group">
          <label class="form-label">Email professionnel</label>
          <input class="form-input" type="email" name="identifiant"
                 placeholder="ex : karim.benali@cabinet-gastro.dz">
        </div>
        <div class="form-group">
          <label class="form-label">Mot de passe</label>
          <div class="form-input-icon">
            <input class="form-input" type="password" name="mot_de_passe"
                   id="login-pw" placeholder="••••••••">
            <span class="input-suffix" onclick="togglePw()">Afficher</span>
          </div>
        </div>
        <button type="submit" class="btn-login">Accéder à l'espace professionnel</button>
      </form>

      <div class="login-divider"><div class="divider-line"></div><div class="divider-text">ou</div><div class="divider-line"></div></div>
      <div class="forgot">Identifiants oubliés ? <span>Contacter le Dr. Benali ↗</span></div>
    </div>
  </div>
</div>

<script>
function setRole(el) {
  document.querySelectorAll('.role-tab').forEach(t => t.classList.remove('active'));
  el.classList.add('active');
}
function togglePw() {
  const i = document.getElementById('login-pw');
  i.type = i.type === 'password' ? 'text' : 'password';
}
<% if (request.getAttribute("loginError") != null) { %>
window.addEventListener('load', () => {
  const box = document.getElementById('login-box');
  box.classList.add('shake');
  setTimeout(() => box.classList.remove('shake'), 300);
});
<% } %>
</script>
</body>
</html>