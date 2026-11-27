<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ClinicPro – Cardiologie</title>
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
    <a class="nav-link active" href="cardiologie.jsp">Cardiologie</a>
    <a class="nav-link" href="pediatrie.jsp">Pédiatrie</a>
    <a class="nav-link" href="urgences.jsp">Urgences</a>
    <a class="nav-cta" href="login.jsp">Se connecter</a>
  </div>
</nav>
 
<!-- HERO -->
<div class="svc-hero">
  <div class="svc-hero-tag">Service — Cardiologie</div>
  <h2 class="svc-hero-title">Cardiologie &<br>Maladies Cardiovasculaires</h2>
  <p class="svc-hero-sub">Notre service de cardiologie prend en charge l'ensemble des pathologies cardiaques et vasculaires, du diagnostic à la rééducation, avec des équipements de dernière génération.</p>
  <div class="svc-hero-badges">
    <span class="svc-badge">ECG & Holter</span>
    <span class="svc-badge">Échocardiographie</span>
    <span class="svc-badge">Test d'effort</span>
    <span class="svc-badge">Consultations urgentes</span>
  </div>
</div>
 
<!-- CONTENT -->
<div class="svc-content">
  <div class="svc-tabs">
    <div class="svc-tab active" onclick="setTab(this,'prestations')">Prestations</div>
    <div class="svc-tab" onclick="setTab(this,'medecins')">Médecins</div>
    <div class="svc-tab" onclick="setTab(this,'horaires')">Horaires</div>
  </div>
 
  <!-- Prestations -->
  <div class="svc-tab-panel active" id="tab-prestations">
    <div class="svc-3cols">
      <div class="svc-item"><div class="svc-item-title">Électrocardiogramme (ECG)</div><div class="svc-item-desc">Enregistrement de l'activité électrique du cœur pour détecter arythmies et anomalies.</div></div>
      <div class="svc-item"><div class="svc-item-title">Échocardiographie</div><div class="svc-item-desc">Imagerie par ultrasons pour visualiser la structure et le fonctionnement du cœur.</div></div>
      <div class="svc-item"><div class="svc-item-title">Holter ECG 24h</div><div class="svc-item-desc">Surveillance continue du rythme cardiaque sur 24 heures en ambulatoire.</div></div>
      <div class="svc-item"><div class="svc-item-title">Test d'effort</div><div class="svc-item-desc">Évaluation des capacités cardio-vasculaires à l'effort sur tapis roulant ou vélo.</div></div>
      <div class="svc-item"><div class="svc-item-title">Consultation hypertension</div><div class="svc-item-desc">Bilan complet et mise sous traitement pour l'hypertension artérielle.</div></div>
      <div class="svc-item"><div class="svc-item-title">Suivi insuffisance cardiaque</div><div class="svc-item-desc">Protocole de suivi régulier et ajustement thérapeutique personnalisé.</div></div>
    </div>
  </div>
 
  <!-- Médecins -->
  <div class="svc-tab-panel" id="tab-medecins">
    <div class="medecins-grid">
      <div class="med-card">
        <div class="med-av med-av-1">SK</div>
        <div>
          <div class="med-name">Dr. Samir Khalil</div>
          <div class="med-spec">Cardiologue interventionnel</div>
          <div class="med-dispo"><div class="dispo-dot"></div><div class="dispo-text">Disponible cette semaine</div></div>
        </div>
      </div>
      <div class="med-card">
        <div class="med-av med-av-2">LB</div>
        <div>
          <div class="med-name">Dr. Leila Bensalem</div>
          <div class="med-spec">Cardiologue — Rythmologie</div>
          <div class="med-dispo"><div class="dispo-dot"></div><div class="dispo-text">Consultations lundi & mercredi</div></div>
        </div>
      </div>
    </div>
  </div>
 
  <!-- Horaires -->
  <div class="svc-tab-panel" id="tab-horaires">
    <table class="horaires-table">
      <thead><tr><th>Jour</th><th>Horaire</th><th>Statut</th></tr></thead>
      <tbody>
        <tr><td>Dimanche – Jeudi</td><td>08h00 – 17h00</td><td class="hor-ouvert">Ouvert</td></tr>
        <tr><td>Vendredi</td><td>08h00 – 12h00</td><td class="hor-ouvert">Ouvert</td></tr>
        <tr><td>Samedi</td><td>—</td><td class="hor-ferme">Fermé</td></tr>
      </tbody>
    </table>
  </div>
</div>
 
<!-- FOOTER -->
<div class="contact-strip">
  <div class="contact-item"><div class="contact-label">Adresse</div><div class="contact-val">12 Rue Ibn Khaldoun, Alger</div></div>
  <div class="contact-item"><div class="contact-label">T�l�phone urgences</div><div class="contact-val">021 XX XX XX</div></div>
  <div class="contact-item"><div class="contact-label">Horaires</div><div class="contact-val">Urgences 24h/24 · Consult. 8h–18h</div></div>
</div>
<div class="footer">
  <div class="footer-copy">© 2026 ClinicPro · Tous droits réservés</div>
  <div class="footer-links">
    <a class="footer-link" href="#">Mentions l�gales</a>
    <a class="footer-link" href="#">Confidentialit�</a>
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