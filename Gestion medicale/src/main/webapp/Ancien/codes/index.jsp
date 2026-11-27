<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cabinet Dr. Benali – Gastroentérologie</title>
  <link rel="stylesheet" href="Style.css">
  <style>
    /* ── HERO ── */
    .hero{background:var(--navy);min-height:520px;display:flex;align-items:center;padding:4rem 2.5rem;position:relative;overflow:hidden;}
    
    .hero-content{position:relative;z-index:1;max-width:600px;}
    .hero-tag{font-size:11px;letter-spacing:0.14em;text-transform:uppercase;color:var(--gold);font-weight:500;margin-bottom:1rem;}
    .hero-title{font-family:var(--font-head);font-size:44px;color:var(--white);line-height:1.22;margin-bottom:1.25rem;}
    .hero-title em{color:var(--gold);font-style:normal;}
    .hero-sub{font-size:15px;color:rgba(255,255,255,0.6);line-height:1.8;margin-bottom:2rem;max-width:480px;}
    .hero-actions{display:flex;gap:12px;flex-wrap:wrap;}
    /* ── INFO STRIP ── */
    .info-strip{background:var(--gold);display:grid;grid-template-columns:1fr 1fr 1fr;padding:0;}
    .info-item{padding:1.25rem 2rem;border-right:1px solid rgba(11,30,61,0.15);display:flex;align-items:center;gap:14px;}
    .info-item:last-child{border-right:none;}
    .info-icon{width:38px;height:38px;background:rgba(11,30,61,0.12);border-radius:8px;display:flex;align-items:center;justify-content:center;flex-shrink:0;}
    .info-label{font-size:11px;color:rgba(11,30,61,0.6);text-transform:uppercase;letter-spacing:0.07em;}
    .info-val{font-size:15px;font-weight:600;color:var(--navy);margin-top:1px;}
    /* ── SERVICES GRID ── */
    .services-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:1.25rem;margin-top:2rem;}
    .service-card{background:var(--white);border-radius:12px;border:1px solid var(--cream2);padding:1.75rem;transition:box-shadow 0.2s;}
    .service-card:hover{box-shadow:0 8px 24px rgba(11,30,61,0.08);}
    .sc-icon{width:44px;height:44px;border-radius:10px;background:#EEF3FB;display:flex;align-items:center;justify-content:center;margin-bottom:1rem;}
    .sc-title{font-family:var(--font-head);font-size:16px;font-weight:600;color:var(--navy);margin-bottom:0.5rem;}
    .sc-desc{font-size:13px;color:var(--muted);line-height:1.7;}
    /* ── PARCOURS ── */
    .parcours-steps{display:grid;grid-template-columns:repeat(4,1fr);gap:1rem;margin-top:2rem;position:relative;}
    .parcours-steps::before{content:'';position:absolute;top:28px;left:calc(12.5% + 20px);right:calc(12.5% + 20px);height:1px;background:var(--cream2);}
    .step-card{text-align:center;padding:1.5rem 1rem;}
    .step-num{width:40px;height:40px;background:var(--navy);color:var(--white);border-radius:50%;display:flex;align-items:center;justify-content:center;font-family:var(--font-head);font-size:16px;font-weight:700;margin:0 auto 1rem;position:relative;z-index:1;}
    .step-title{font-weight:500;font-size:14px;color:var(--navy);margin-bottom:6px;}
    .step-desc{font-size:12px;color:var(--muted);line-height:1.6;}
    /* ── STAFF ── */
    .staff-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:1.25rem;margin-top:2rem;}
    .staff-card{background:var(--white);border-radius:12px;border:1px solid var(--cream2);padding:1.75rem;text-align:center;}
    .staff-av{width:64px;height:64px;border-radius:50%;margin:0 auto 1rem;display:flex;align-items:center;justify-content:center;font-family:var(--font-head);font-size:22px;font-weight:700;}
    .staff-name{font-family:var(--font-head);font-size:16px;font-weight:600;color:var(--navy);}
    .staff-role{font-size:12px;color:var(--gold);font-weight:500;margin-top:3px;text-transform:uppercase;letter-spacing:0.06em;}
    .staff-desc{font-size:12px;color:var(--muted);margin-top:8px;line-height:1.6;}
    /* ── EXAMENS ── */
    .examens-list{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:1.5rem;}
    .examen-item{display:flex;align-items:flex-start;gap:12px;padding:14px;background:var(--white);border-radius:8px;border:1px solid var(--cream2);}
    .ex-dot{width:8px;height:8px;background:var(--gold);border-radius:50%;margin-top:4px;flex-shrink:0;}
    .ex-title{font-size:13px;font-weight:500;color:var(--navy);}
    .ex-desc{font-size:11px;color:var(--muted);margin-top:2px;line-height:1.6;}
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
    <a class="nav-link active" href="index.jsp">Accueil</a>
    <a class="nav-link" href="#examens">Examens</a>
    
    <a class="nav-link" href="#parcours">Parcours patient</a>
    <a class="nav-link" href="#equipe">Équipe</a>
    <a class="nav-cta" href="login">Espace pro</a>
  </div>
</nav>

<!-- HERO -->
<div class="hero">
  <div class="hero-content">
    <div class="hero-tag">Cabinet de Gastroentérologie – Blida</div>
    <h1 class="hero-title">Dr. Benali<br><em>Gastroentérologue</em></h1>
    <p class="hero-sub">Consultation, fibroscopie, coloscopie et suivi digestif dans un cabinet spécialisé. Prise en charge complète sur rendez-vous ou sur lettre d'orientation.</p>
   
  </div>
</div>

<!-- INFO STRIP -->
<div class="info-strip">
  <div class="info-item">
    <div class="info-icon">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><path d="M9 2v14M2 9h14" stroke="#0B1E3D" stroke-width="2" stroke-linecap="round"/></svg>
    </div>
    <div>
      <div class="info-label">Téléphone</div>
      <div class="info-val">025 XX XX XX</div>
    </div>
  </div>
  <div class="info-item">
    <div class="info-icon">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><rect x="2" y="4" width="14" height="12" rx="1.5" stroke="#0B1E3D" stroke-width="1.5"/><path d="M6 2v4M12 2v4M2 8h14" stroke="#0B1E3D" stroke-width="1.5"/></svg>
    </div>
    <div>
      <div class="info-label">Horaires</div>
      <div class="info-val">Dim – Jeu : 8h – 17h</div>
    </div>
  </div>
  <div class="info-item">
    <div class="info-icon">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><circle cx="9" cy="8" r="4" stroke="#0B1E3D" stroke-width="1.5"/><path d="M3 16c0-2.8 2.7-5 6-5s6 2.2 6 5" stroke="#0B1E3D" stroke-width="1.5" stroke-linecap="round"/></svg>
    </div>
    <div>
      <div class="info-label">Adresse</div>
      <div class="info-val">Blida, Algérie</div>
    </div>
  </div>
</div>

<!-- SERVICES -->
<div class="section" id="examens">
  <div class="section-tag">Ce que nous faisons</div>
  <h2 class="section-title">Examens &amp; Prestations</h2>
  <p class="section-sub">Notre cabinet réalise l'ensemble des explorations endoscopiques digestives dans un environnement stérile et sécurisé.</p>
  <div class="examens-list">
    <div class="examen-item">
      <div class="ex-dot"></div>
      <div>
        <div class="ex-title">Fibroscopie œsogastroduodénale (FOGD)</div>
        <div class="ex-desc">Exploration de l'œsophage, de l'estomac et du duodénum. À jeun, sous prémédication si nécessaire.</div>
      </div>
    </div>
    <div class="examen-item">
      <div class="ex-dot"></div>
      <div>
        <div class="ex-title">Coloscopie totale</div>
        <div class="ex-desc">Exploration du côlon jusqu'au cæcum. Préparation colique la veille. Biopsies et polypectomie si indiqué.</div>
      </div>
    </div>
    <div class="examen-item">
      <div class="ex-dot"></div>
      <div>
        <div class="ex-title">Rectosigmoïdoscopie</div>
        <div class="ex-desc">Exploration courte du rectum et du côlon sigmoïde. Rapide, sans anesthésie générale.</div>
      </div>
    </div>
    <div class="examen-item">
      <div class="ex-dot"></div>
      <div>
        <div class="ex-title">Biopsies digestives</div>
        <div class="ex-desc">Prélèvements tissulaires pour analyse anatomopathologique, envoi au laboratoire partenaire.</div>
      </div>
    </div>
    <div class="examen-item">
      <div class="ex-dot"></div>
      <div>
        <div class="ex-title">Consultation gastroentérologique</div>
        <div class="ex-desc">Diagnostic, prescription médicamenteuse, suivi de pathologies digestives chroniques (RGO, gastrite, MICI…).</div>
      </div>
    </div>
    <div class="examen-item">
      <div class="ex-dot"></div>
      <div>
        <div class="ex-title">Suivi post-examen &amp; résultats</div>
        <div class="ex-desc">Remise des comptes rendus anatomopathologiques avec explication détaillée par le médecin.</div>
      </div>
    </div>
  </div>
</div>

<!-- PARCOURS PATIENT -->
<div class="section" style="background:var(--cream2);" id="parcours">
  <div class="section-tag">Comment ça marche</div>
  <h2 class="section-title">Parcours du patient</h2>
  <p class="section-sub">De l'arrivée au cabinet jusqu'à la remise des résultats, chaque étape est organisée et coordonnée par notre équipe.</p>
  <div class="parcours-steps">
    <div class="step-card">
      <div class="step-num">1</div>
      <div class="step-title">Accueil &amp; dossier</div>
      <div class="step-desc">L'assistante médicale vérifie l'existence d'un dossier ou le crée si le patient est nouveau.</div>
    </div>
    <div class="step-card">
      <div class="step-num">2</div>
      <div class="step-title">Consultation ou examen</div>
      <div class="step-desc">Le dossier est envoyé au médecin pour consultation, ou à l'infirmier pour réaliser l'examen prescrit.</div>
    </div>
    <div class="step-card">
      <div class="step-num">3</div>
      <div class="step-title">Envoi au laboratoire</div>
      <div class="step-desc">Les échantillons sont acheminés manuellement au laboratoire partenaire pour analyse.</div>
    </div>
    <div class="step-card">
      <div class="step-num">4</div>
      <div class="step-title">Remise des résultats</div>
      <div class="step-desc">Le patient est contacté dès réception des résultats. Il vient les récupérer avec un compte rendu médical.</div>
    </div>
  </div>
</div>

<!-- ÉQUIPE -->
<div class="section" id="equipe">
  <div class="section-tag">Notre équipe</div>
  <h2 class="section-title">Le personnel du cabinet</h2>
  <div class="staff-grid">
    <div class="staff-card">
      <div class="staff-av" style="background:#E8F0FB;color:#0B1E3D;">KB</div>
      <div class="staff-name">Dr. Karim Benali</div>
      <div class="staff-role">Gastroentérologue</div>
      <div class="staff-desc">Spécialiste en pathologies digestives, endoscopie interventionnelle et suivi des maladies chroniques du tube digestif.</div>
    </div>
    <div class="staff-card">
      <div class="staff-av" style="background:#E8F6F0;color:#1E5A3A;">SM</div>
      <div class="staff-name">Sara Mammeri</div>
      <div class="staff-role">Infirmière</div>
      <div class="staff-desc">Réalise la préparation du patient et assiste le médecin lors des explorations endoscopiques.</div>
    </div>
    <div class="staff-card">
      <div class="staff-av" style="background:#FBF0E8;color:#5A2A0B;">LA</div>
      <div class="staff-name">Lynda Aït</div>
      <div class="staff-role">Assistante médicale</div>
      <div class="staff-desc">Gère l'accueil, les dossiers médicaux, les appels patients et la coordination administrative du cabinet.</div>
    </div>
  </div>
</div>

<!-- FOOTER -->
<div class="contact-strip">
  <div class="contact-item"><div class="contact-label">Adresse</div><div class="contact-val">Blida, Algérie</div></div>
  <div class="contact-item"><div class="contact-label">Téléphone</div><div class="contact-val">025 XX XX XX</div></div>
  <div class="contact-item"><div class="contact-label">Horaires</div><div class="contact-val">Dim – Jeu 8h–17h · Ven 8h–12h</div></div>
</div>
<div class="footer">
  <div class="footer-copy">© 2026 Cabinet Dr. Benali – Gastroentérologie · Tous droits réservés</div>
  <div class="footer-links">
    <a class="footer-link" href="#">Mentions légales</a>
    <a class="footer-link" href="#">Confidentialité</a>
    <a class="footer-link" href="login">Espace pro</a>
  </div>
</div>

</body>
</html>
