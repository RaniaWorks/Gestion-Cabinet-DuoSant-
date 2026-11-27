<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ClinicPro – Pédiatrie</title>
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
    <a class="nav-link active" href="pediatrie.jsp">Pédiatrie</a>
    <a class="nav-link" href="urgences.jsp">Urgences</a>
    <a class="nav-cta" href="login.jsp">Se connecter</a>
  </div>
</nav>
 
<!-- HERO -->
<div class="svc-hero" style="background:#0B2E1E;">
  <div class="svc-hero-tag">Service — Pédiatrie</div>
  <h2 class="svc-hero-title">Pédiatrie &<br>Santé de l'Enfant</h2>
  <p class="svc-hero-sub">De la naissance à l'adolescence, notre service pédiatrique assure un suivi complet et bienveillant pour chaque étape du développement de votre enfant.</p>
  <div class="svc-hero-badges">
    <span class="svc-badge">Nourrissons</span>
    <span class="svc-badge">Vaccinations</span>
    <span class="svc-badge">Bilans de croissance</span>
    <span class="svc-badge">Urgences pédiatriques</span>
  </div>
</div>
 
<!-- CONTENT -->
<div class="svc-content">
  <div class="svc-tabs">
    <div class="svc-tab active" onclick="setTab(this,'prest')">Prestations</div>
    <div class="svc-tab" onclick="setTab(this,'medecins')">Médecins</div>
    <div class="svc-tab" onclick="setTab(this,'horaires')">Horaires</div>
  </div>
 
  <!-- Prestations -->
  <div class="svc-tab-panel active" id="tab-prest">
    <div class="svc-3cols">
      <div class="svc-item"><div class="svc-item-title">Suivi nourrisson (0–2 ans)</div><div class="svc-item-desc">Visites régulières pour surveiller croissance, développement psychomoteur et nutrition.</div></div>
      <div class="svc-item"><div class="svc-item-title">Programme de vaccination</div><div class="svc-item-desc">Mise à jour du carnet vaccinal selon le calendrier national. Rappels automatiques.</div></div>
      <div class="svc-item"><div class="svc-item-title">Bilan scolaire</div><div class="svc-item-desc">Bilan de santé préscolarisation et entrée en primaire avec tests visuels et auditifs.</div></div>
      <div class="svc-item"><div class="svc-item-title">Consultations urgentes</div><div class="svc-item-desc">Prise en charge rapide des fièvres, infections ORL, problèmes respiratoires aigus.</div></div>
      <div class="svc-item"><div class="svc-item-title">Suivi maladies chroniques</div><div class="svc-item-desc">Asthme pédiatrique, diabète, épilepsie : protocoles adaptés à chaque enfant.</div></div>
      <div class="svc-item"><div class="svc-item-title">Médecine de l'adolescent</div><div class="svc-item-desc">Consultations spécialisées pour les 12–18 ans, santé mentale, nutrition, croissance.</div></div>
    </div>
  </div>
 
  <!-- Médecins -->
  <div class="svc-tab-panel" id="tab-medecins">
    <div class="medecins-grid">
      <div class="med-card">
        <div class="med-av med-av-2">NM</div>
        <div>
          <div class="med-name">Dr. Nadia Merad</div>
          <div class="med-spec">Pédiatre — Néonatologie</div>
          <div class="med-dispo"><div class="dispo-dot"></div><div class="dispo-text">Disponible cette semaine</div></div>
        </div>
      </div>
    </div>
  </div>
 
  <!-- Horaires -->
  <div class="svc-tab-panel" id="tab-horaires">
    <table class="horaires-table">
      <thead><tr><th>Jour</th><th>Horaire</th><th>Statut</th></tr></thead>
      <tbody>
        <tr><td>Dimanche – Jeudi</td><td>08h30 – 16h30</td><td class="hor-ouvert">Ouvert</td></tr>
        <tr><td>Vendredi</td><td>08h30 – 11h30</td><td class="hor-ouvert">Ouvert</td></tr>
        <tr><td>Samedi</td><td>—</td><td class="hor-ferme">Fermé</td></tr>
      </tbody>
    </table>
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
 
<script>
function setTab(el, id) {
  document.querySelectorAll('.svc-tab').forEach(t => t.classList.remove('active'));
  document.querySelectorAll('.svc-tab-panel').forEach(p => p.classList.remove('active'));
  el.classList.add('active');
  document.getElementById('tab-' + id).classList.add('active');
}
</script>
</body>
</html>