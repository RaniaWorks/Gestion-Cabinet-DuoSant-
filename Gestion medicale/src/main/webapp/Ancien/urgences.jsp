<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ClinicPro – Urgences</title>
  <link rel="stylesheet" href="Style.css">
</head>
<body>
 
<!-- NAV -->
<nav class="site-nav">
  <a class="nav-logo" href="index.jsp">
    <div class="nav-logo-mark">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><path d="M9 2v14M2 9h14" stroke="#0B1E3D" stroke-width="2.5" stroke-linecap="round"/></svg>
    </div>
    ClinicPro
  </a>
  <div class="nav-links">
    <a class="nav-link" href="index.jsp">Accueil</a>
    <a class="nav-link" href="cardiologie.jsp">Cardiologie</a>
    <a class="nav-link" href="pediatrie.jsp">Pédiatrie</a>
    <a class="nav-link active" href="urgences.jsp">Urgences</a>
    <a class="nav-cta" href="login.jsp">Se connecter</a>
  </div>
</nav>
 
<!-- HERO -->
<div class="svc-hero" style="background:#2E0B0B;">
  <div class="svc-hero-tag">Service — Urgences</div>
  <h2 class="svc-hero-title">Urgences Médicales<br>24h/24 · 7j/7</h2>
  <p class="svc-hero-sub">Notre service des urgences est opérationnel en permanence pour toute situation nécessitant une prise en charge immédiate : trauma, malaise, détresse respiratoire ou autre urgence vitale.</p>
  <div class="svc-hero-badges">
    <span class="svc-badge" style="border-color:rgba(200,80,80,0.4);color:#e89090;background:rgba(200,80,80,0.15);">Ouvert 24h/24</span>
    <span class="svc-badge">Traumatologie</span>
    <span class="svc-badge">Soins intensifs</span>
    <span class="svc-badge">Réanimation</span>
  </div>
</div>
 
<!-- CONTENT -->
<div class="svc-content">
  <div class="svc-3cols" style="margin-top:0;">
    <div class="svc-item" style="border-left:3px solid var(--red);">
      <div class="svc-item-title">Triage à l'arrivée</div>
      <div class="svc-item-desc">Classification rapide selon l'urgence (P1 critique, P2 urgent, P3 semi-urgent) pour prioriser les soins.</div>
    </div>
    <div class="svc-item" style="border-left:3px solid var(--amber);">
      <div class="svc-item-title">Salle de déchocage</div>
      <div class="svc-item-desc">Espace dédié à la prise en charge immédiate des urgences vitales avec équipe spécialisée.</div>
    </div>
    <div class="svc-item" style="border-left:3px solid var(--green);">
      <div class="svc-item-title">Orientation & hospitalisation</div>
      <div class="svc-item-desc">Après stabilisation, orientation vers le service adapté ou retour à domicile avec ordonnance.</div>
    </div>
  </div>
 
  <div style="margin-top:1.5rem;padding:1.5rem;background:var(--white);border-radius:10px;border:1px solid var(--cream2);">
    <div style="font-weight:500;font-size:14px;color:var(--navy);margin-bottom:1rem;">Numéros d'urgence</div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:1rem;">
      <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
        <div style="font-family:var(--font-head);font-size:22px;color:#B83232;font-weight:700;">021 XX XX</div>
        <div style="font-size:11px;color:var(--muted);margin-top:4px;">Urgences clinique</div>
      </div>
      <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
        <div style="font-family:var(--font-head);font-size:22px;color:#B83232;font-weight:700;">14</div>
        <div style="font-size:11px;color:var(--muted);margin-top:4px;">SAMU national</div>
      </div>
      <div style="text-align:center;padding:1rem;background:var(--cream);border-radius:8px;">
        <div style="font-family:var(--font-head);font-size:22px;color:#B83232;font-weight:700;">1021</div>
        <div style="font-size:11px;color:var(--muted);margin-top:4px;">Protection civile</div>
      </div>
    </div>
  </div>
</div>
 
<!-- FOOTER -->
<div class="contact-strip">
  <div class="contact-item"><div class="contact-label">Adresse</div><div class="contact-val">12 Rue Ibn Khaldoun, Alger</div></div>
  <div class="contact-item"><div class="contact-label">Téléphone urgences</div><div class="contact-val">021 XX XX XX</div></div>
  <div class="contact-item"><div class="contact-label">Horaires</div><div class="contact-val">Urgences 24h/24 · Consult. 8h–18h</div></div>
</div>
<div class="footer">
  <div class="footer-copy">© 2026 ClinicPro · Tous droits réservés</div>
  <div class="footer-links">
    <a class="footer-link" href="#">Mentions légales</a>
    <a class="footer-link" href="#">Confidentialité</a>
    <a class="footer-link" href="login.jsp">Espace pro</a>
  </div>
</div>
 
</body>
</html>