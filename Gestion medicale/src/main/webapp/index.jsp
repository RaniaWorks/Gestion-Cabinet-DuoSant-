<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Clinique DuoSanté — Gastroentérologie &amp; Chirurgie Dentaire</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,400;0,600;0,700;1,400&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    :root {
      --navy:  #0B1E3D;
      --navy2: #122850;
      --blue:  #2E7DB8;
      --gold:  #C9A84C;
      --gold2: #E8C96A;
      --white: #FFFFFF;
      --cream: #F7F4EF;
      --cream2:#EDE8DF;
      --muted: #6B7A8D;
      --font-serif: 'Cormorant Garamond', Georgia, serif;
      --font-body:  'DM Sans', sans-serif;
    }
    html { scroll-behavior: smooth; }
    body { font-family: var(--font-body); background: var(--white); color: var(--navy); overflow-x: hidden; }

    /* NAV */
    .nav {
      position: fixed; top: 0; left: 0; right: 0; z-index: 100;
      display: flex; align-items: center; justify-content: space-between;
      padding: 0 2.5rem; height: 72px;
      background: rgba(11,30,61,0.96);
      backdrop-filter: blur(12px);
      border-bottom: 1px solid rgba(201,168,76,.18);
      transition: background .3s;
    }
    .nav-logo { display: flex; align-items: center; gap: 12px; text-decoration: none; }
      .nav-logo img { width: 75px; height: 75px; object-fit: contain; }{ width: 42px; height: 42px; object-fit: contain; }
    .nav-brand { display: flex; flex-direction: column; line-height: 1; }
    .nav-brand-top  { font-size: 11px; color: rgba(255,255,255,.45); letter-spacing: .12em; text-transform: uppercase; font-weight: 300; }
    .nav-brand-name { font-family: var(--font-serif); font-size: 23px; color: var(--white); font-weight: 600; }
    .nav-brand-name span { color: var(--gold2); }
    .nav-links-inner { display: flex; align-items: center; gap: 4px; }
    .nav-link { font-size: 13px; color: rgba(255,255,255,.6); text-decoration: none; padding: 6px 14px; border-radius: 6px; transition: all .2s; }
    .nav-link:hover { color: var(--white); background: rgba(255,255,255,.06); }
    .nav-link.active { color: var(--gold2); }
    .nav-cta { margin-left: 8px; padding: 9px 20px; border-radius: 7px; background: var(--gold); color: var(--navy); font-size: 13px; font-weight: 600; text-decoration: none; transition: all .2s; }
    .nav-cta:hover { background: var(--gold2); transform: translateY(-1px); }

    /* HERO */
    .hero {
      min-height: 100vh;
      background: var(--navy);
      display: grid; grid-template-columns: 1fr 1fr;
      align-items: center;
      position: relative; overflow: hidden;
      padding-top: 72px;
    }
    .hero::before {
      content: '';
      position: absolute; inset: 0;
      background-image: linear-gradient(rgba(201,168,76,.04) 1px, transparent 1px),
                        linear-gradient(90deg, rgba(201,168,76,.04) 1px, transparent 1px);
      background-size: 60px 60px;
      pointer-events: none;
    }
    .hero-glow {
      position: absolute; width: 600px; height: 600px; border-radius: 50%;
      background: radial-gradient(circle, rgba(46,125,184,.18) 0%, transparent 70%);
      top: 50%; left: 50%; transform: translate(-50%, -50%);
      pointer-events: none;
    }
    .hero-left {
      padding: 5rem 3rem 5rem 7vw;
      position: relative; z-index: 1;
      animation: fadeUp .9s ease both;
    }
    .hero-tag {
      display: inline-flex; align-items: center; gap: 8px;
      font-size: 11px; letter-spacing: .15em; text-transform: uppercase;
      color: var(--gold); font-weight: 500; margin-bottom: 1.5rem;
    }
    .hero-tag::before { content: ''; width: 24px; height: 1px; background: var(--gold); }
    .hero-h1 { font-family: var(--font-serif); font-size: clamp(36px, 4.5vw, 58px); color: var(--white); line-height: 1.2; font-weight: 700; margin-bottom: 1.5rem; }
    .hero-h1 em { color: var(--gold2); font-style: normal; display: block; }
    .hero-sub { font-size: 15px; color: rgba(255,255,255,.55); line-height: 1.85; max-width: 430px; margin-bottom: 2.5rem; font-weight: 300; }
    .hero-actions { display: flex; gap: 12px; flex-wrap: wrap; }
    .btn-primary { padding: 14px 28px; border-radius: 8px; background: var(--gold); color: var(--navy); font-size: 14px; font-weight: 600; text-decoration: none; transition: all .25s; border: none; cursor: pointer; font-family: var(--font-body); }
    .btn-primary:hover { background: var(--gold2); transform: translateY(-2px); box-shadow: 0 8px 24px rgba(201,168,76,.3); }
    .btn-outline { padding: 14px 28px; border-radius: 8px; border: 1px solid rgba(255,255,255,.2); color: var(--white); font-size: 14px; text-decoration: none; transition: all .25s; font-family: var(--font-body); }
    .btn-outline:hover { border-color: var(--gold); color: var(--gold); }

    .hero-right {
      display: flex; align-items: center; justify-content: center;
      padding: 5rem 6vw 5rem 2rem;
      position: relative; z-index: 1;
      animation: fadeIn 1.2s ease both;
    }
    .hero-logo-wrap { position: relative; display: flex; align-items: center; justify-content: center; }
    .hero-logo-ring  { position: absolute; width: 420px; height: 420px; border-radius: 50%; border: 1px solid rgba(201,168,76,.12); animation: spin 40s linear infinite; }
    .hero-logo-ring2 { position: absolute; width: 340px; height: 340px; border-radius: 50%; border: 1px dashed rgba(46,125,184,.15); animation: spin 28s linear infinite reverse; }
    .hero-logo-img { width: 240px; height: 240px; object-fit: contain; filter: drop-shadow(0 20px 60px rgba(201,168,76,.35)); animation: float 6s ease-in-out infinite; }

    .hero-badge {
      position: absolute; background: rgba(255,255,255,.06); backdrop-filter: blur(8px);
      border: 1px solid rgba(201,168,76,.2); border-radius: 10px;
      padding: 10px 14px; display: flex; align-items: center; gap: 10px;
    }
    .hb-gastro  { top: 16%; left: -6%; animation: fadeUp .9s ease .3s both; }
    .hb-dentaire{ bottom: 18%; right: -4%; animation: fadeUp .9s ease .5s both; }
    .hb-icon { width: 34px; height: 34px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 17px; flex-shrink: 0; }
    .hb-icon-g { background: rgba(201,168,76,.15); }
    .hb-icon-d { background: rgba(46,125,184,.15); }
    .hb-label { font-size: 10px; color: rgba(255,255,255,.5); text-transform: uppercase; letter-spacing: .08em; }
    .hb-val   { font-size: 13px; font-weight: 600; color: var(--white); margin-top: 1px; }

    /* BANDE */
    .band { background: var(--gold); display: grid; grid-template-columns: repeat(3,1fr); }
    .band-item { padding: 1.25rem 2rem; border-right: 1px solid rgba(11,30,61,.12); display: flex; align-items: center; gap: 14px; }
    .band-item:last-child { border-right: none; }
    .band-icon { width: 36px; height: 36px; border-radius: 8px; background: rgba(11,30,61,.1); display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
    .band-label { font-size: 10px; color: rgba(11,30,61,.55); text-transform: uppercase; letter-spacing: .08em; }
    .band-val   { font-size: 15px; font-weight: 600; color: var(--navy); margin-top: 2px; }

    /* SECTIONS */
    .section { padding: 5rem 7vw; }
    .section-alt  { background: var(--cream); }
    .section-dark { background: var(--navy); }
    .s-tag { display: inline-flex; align-items: center; gap: 8px; font-size: 11px; letter-spacing: .14em; text-transform: uppercase; color: var(--gold); font-weight: 500; margin-bottom: .75rem; }
    .s-tag::before { content:''; width:20px; height:1px; background:var(--gold); }
    .s-title { font-family: var(--font-serif); font-size: clamp(26px, 3.5vw, 40px); font-weight: 700; color: var(--navy); margin-bottom: .75rem; }
    .s-title-light { color: var(--white); }
    .s-sub { font-size: 14px; color: var(--muted); line-height: 1.8; max-width: 560px; margin-bottom: 2.5rem; font-weight: 300; }
    .s-sub-light { color: rgba(255,255,255,.5); }

    /* SERVICES */
    .services-split { display: grid; grid-template-columns: 1fr 1fr; gap: 2px; background: var(--cream2); border-radius: 16px; overflow: hidden; }
    .service-bloc { background: var(--white); padding: 2.5rem; display: flex; flex-direction: column; gap: 1.5rem; }
    .service-bloc-head { display: flex; align-items: center; gap: 14px; }
    .service-bloc-icon { width: 50px; height: 50px; border-radius: 12px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; font-size: 22px; }
    .sbi-gastro { background: rgba(201,168,76,.12); }
    .sbi-dent   { background: rgba(46,125,184,.1); }
    .service-bloc-title { font-family: var(--font-serif); font-size: 22px; font-weight: 700; color: var(--navy); }
    .service-bloc-title span { display: block; font-size: 10px; font-family: var(--font-body); font-weight: 400; color: var(--muted); text-transform: uppercase; letter-spacing: .1em; margin-bottom: 2px; }
    .service-list { display: flex; flex-direction: column; gap: 10px; }
    .service-item { display: flex; align-items: flex-start; gap: 12px; padding: 12px; border-radius: 8px; background: var(--cream); }
    .si-dot { width: 7px; height: 7px; border-radius: 50%; flex-shrink: 0; margin-top: 4px; }
    .si-dot-g { background: var(--gold); }
    .si-dot-b { background: var(--blue); }
    .si-title { font-size: 13px; font-weight: 500; color: var(--navy); }
    .si-desc  { font-size: 11px; color: var(--muted); margin-top: 2px; line-height: 1.6; }

    /* PARCOURS */
    .parcours { display: grid; grid-template-columns: repeat(4,1fr); gap: 0; position: relative; }
    .parcours::before { content:''; position:absolute; top:32px; left:10%; right:10%; height:1px; background:linear-gradient(90deg, var(--gold) 0%, var(--blue) 100%); opacity:.3; }
    .step { text-align: center; padding: 1.5rem 1.25rem; }
    .step-num { width: 44px; height: 44px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-family: var(--font-serif); font-size: 18px; font-weight: 700; margin: 0 auto 1rem; position: relative; z-index: 1; border: 2px solid; }
    .sn-1 { background: rgba(201,168,76,.1); color: var(--gold); border-color: rgba(201,168,76,.3); }
    .sn-2 { background: rgba(46,125,184,.1); color: var(--blue); border-color: rgba(46,125,184,.3); }
    .sn-3 { background: rgba(201,168,76,.1); color: var(--gold); border-color: rgba(201,168,76,.3); }
    .sn-4 { background: rgba(30,122,90,.1); color: #1E7A5A; border-color: rgba(30,122,90,.3); }
    .step-title { font-size: 14px; font-weight: 500; color: var(--white); margin-bottom: 6px; }
    .step-desc  { font-size: 12px; color: rgba(255,255,255,.45); line-height: 1.7; font-weight: 300; }

    /* ÉQUIPE */
    .team-grid { display: grid; grid-template-columns: repeat(3,1fr); gap: 1.5rem; }
    .team-card { background: var(--white); border: 1px solid var(--cream2); border-radius: 16px; padding: 2rem 1.5rem; text-align: center; transition: transform .2s, box-shadow .2s; }
    .team-card:hover { transform: translateY(-4px); box-shadow: 0 16px 40px rgba(11,30,61,.1); }
    .team-av { width: 64px; height: 64px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-family: var(--font-serif); font-size: 22px; font-weight: 700; margin: 0 auto 1.25rem; }
    .team-name { font-family: var(--font-serif); font-size: 18px; font-weight: 600; color: var(--navy); }
    .team-role { font-size: 10px; text-transform: uppercase; letter-spacing: .1em; font-weight: 500; margin: 6px 0 10px; display: inline-block; padding: 3px 10px; border-radius: 10px; }
    .tr-gastro { color: #7A5A10; background: rgba(201,168,76,.12); }
    .tr-dent   { color: #1565C0; background: rgba(46,125,184,.1); }
    .tr-inf    { color: #1E5A3A; background: rgba(30,90,58,.1); }
    .tr-sec    { color: #6B1E8A; background: rgba(107,30,138,.08); }
    .team-desc { font-size: 12px; color: var(--muted); line-height: 1.7; font-weight: 300; }

    /* FOOTER */
    .contact-band { background: var(--gold); display: grid; grid-template-columns: repeat(3,1fr); }
    .cb-item { padding: 1.25rem 2rem; border-right: 1px solid rgba(11,30,61,.1); display: flex; align-items: center; gap: 12px; }
    .cb-item:last-child { border-right: none; }
    .cb-label { font-size: 10px; color: rgba(11,30,61,.5); text-transform: uppercase; letter-spacing: .08em; }
    .cb-val   { font-size: 14px; font-weight: 600; color: var(--navy); margin-top: 2px; }
    .footer { background: var(--navy); padding: 1.25rem 7vw; display: flex; align-items: center; justify-content: space-between; border-top: 1px solid rgba(201,168,76,.1); }
    .footer-logo { display: flex; align-items: center; gap: 10px; }
    .footer-logo img { width: 28px; height: 28px; object-fit: contain; opacity: .8; }
    .footer-brand { font-family: var(--font-serif); font-size: 15px; color: rgba(255,255,255,.5); }
    .footer-brand span { color: var(--gold2); }
    .footer-copy { font-size: 11px; color: rgba(255,255,255,.3); }
    .footer-links { display: flex; gap: 16px; }
    .footer-link { font-size: 11px; color: rgba(255,255,255,.4); text-decoration: none; transition: color .2s; }
    .footer-link:hover { color: var(--gold); }

    /* ANIMATIONS */
    @keyframes fadeUp { from { opacity: 0; transform: translateY(28px); } to { opacity: 1; transform: translateY(0); } }
    @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
    @keyframes spin   { to { transform: rotate(360deg); } }
    @keyframes float  { 0%,100% { transform: translateY(0); } 50% { transform: translateY(-14px); } }
    .reveal { opacity: 0; transform: translateY(30px); transition: opacity .7s ease, transform .7s ease; }
    .reveal.visible { opacity: 1; transform: translateY(0); }
  </style>
</head>
<body>

<!-- NAV -->
<nav class="nav" id="main-nav">
  <a class="nav-logo" href="index.jsp">
    <img src="img/logo.png" alt="DuoSanté">
    <div class="nav-brand">
      <span class="nav-brand-top">Clinique Médicale</span>
      <span class="nav-brand-name">Duo<span>Santé</span></span>
    </div>
  </a>
  <div class="nav-links-inner">
    <a class="nav-link active" href="#accueil">Accueil</a>
    <a class="nav-link" href="#services">Services</a>
    <a class="nav-link" href="#parcours">Parcours patient</a>
    <a class="nav-link" href="#equipe">Équipe</a>
    <a class="nav-cta" href="login">Espace pro →</a>
  </div>
</nav>


<!-- HERO -->
<section class="hero" id="accueil">
  <div class="hero-glow"></div>
  <div class="hero-left">
    <div class="hero-tag">Gastroentérologie &amp; Chirurgie Dentaire · Blida</div>
    <h1 class="hero-h1">
      Deux spécialités,
      <em>un seul dossier</em>
      patient unifié.
    </h1>
    <p class="hero-sub">
      La Clinique DuoSanté réunit gastroentérologie et chirurgie dentaire sous un même toit,
      avec un système de suivi médical intégré pour une prise en charge complète et coordonnée.
    </p>
    <div class="hero-actions">
      <a class="btn-primary" href="#services">Nos services</a>
      <a class="btn-outline" href="#parcours">Parcours patient</a>
    </div>
  </div>

  <div class="hero-right">
    <div class="hero-logo-wrap">
      <div class="hero-logo-ring"></div>
      <div class="hero-logo-ring2"></div>
      <img class="hero-logo-img" src="img/logo.png" alt="Clinique DuoSanté">
      <div class="hero-badge hb-gastro">
        <div class="hb-icon hb-icon-g">🩺</div>
        <div>
          <div class="hb-label">Service</div>
          <div class="hb-val">Gastroentérologie</div>
        </div>
      </div>
      <div class="hero-badge hb-dentaire">
        <div class="hb-icon hb-icon-d">🦷</div>
        <div>
          <div class="hb-label">Service</div>
          <div class="hb-val">Chirurgie Dentaire</div>
        </div>
      </div>
    </div>
  </div>
</section>


<!-- BANDE INFOS -->
<div class="band">
  <div class="band-item">
    <div class="band-icon">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
        <path d="M9 2v14M2 9h14" stroke="#0B1E3D" stroke-width="2" stroke-linecap="round"/>
      </svg>
    </div>
    <div><div class="band-label">Téléphone</div><div class="band-val">025 XX XX XX</div></div>
  </div>
  <div class="band-item">
    <div class="band-icon">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
        <rect x="2" y="3" width="14" height="12" rx="1.5" stroke="#0B1E3D" stroke-width="1.5"/>
        <path d="M6 1v4M12 1v4M2 8h14" stroke="#0B1E3D" stroke-width="1.5"/>
      </svg>
    </div>
    <div><div class="band-label">Horaires</div><div class="band-val">Dim – Jeu : 8h – 17h</div></div>
  </div>
  <div class="band-item">
    <div class="band-icon">
      <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
        <circle cx="9" cy="7" r="3.5" stroke="#0B1E3D" stroke-width="1.5"/>
        <path d="M3 17c0-3.3 2.7-6 6-6s6 2.7 6 6" stroke="#0B1E3D" stroke-width="1.5" stroke-linecap="round"/>
      </svg>
    </div>
    <div><div class="band-label">Adresse</div><div class="band-val">Blida, Algérie</div></div>
  </div>
</div>


<!-- SERVICES -->
<section class="section" id="services">
  <div class="s-tag">Nos spécialités</div>
  <h2 class="s-title">Deux services d'excellence</h2>
  <p class="s-sub">Chaque service dispose de ses propres consultants et protocoles, mais partage un dossier patient unique pour une coordination optimale.</p>
  <div class="services-split reveal">
    <div class="service-bloc">
      <div class="service-bloc-head">
        <div class="service-bloc-icon sbi-gastro">🩺</div>
        <div class="service-bloc-title"><span>Service</span>Gastroentérologie</div>
      </div>
      <div class="service-list">
        <div class="service-item"><div class="si-dot si-dot-g"></div><div><div class="si-title">Fibroscopie œsogastroduodénale (FOGD)</div><div class="si-desc">Exploration de l'œsophage, de l'estomac et du duodénum. Sous prémédication si nécessaire.</div></div></div>
        <div class="service-item"><div class="si-dot si-dot-g"></div><div><div class="si-title">Coloscopie totale</div><div class="si-desc">Exploration du côlon jusqu'au cæcum. Biopsies et polypectomie si indiqué.</div></div></div>
        <div class="service-item"><div class="si-dot si-dot-g"></div><div><div class="si-title">Consultation gastroentérologique</div><div class="si-desc">Diagnostic, prescription, suivi des pathologies digestives chroniques (RGO, gastrite, MICI…).</div></div></div>
        <div class="service-item"><div class="si-dot si-dot-g"></div><div><div class="si-title">Biopsies &amp; résultats anatomopathologiques</div><div class="si-desc">Prélèvements tissulaires avec remise de compte-rendu commenté.</div></div></div>
      </div>
    </div>
    <div class="service-bloc">
      <div class="service-bloc-head">
        <div class="service-bloc-icon sbi-dent">🦷</div>
        <div class="service-bloc-title"><span>Service</span>Chirurgie Dentaire</div>
      </div>
      <div class="service-list">
        <div class="service-item"><div class="si-dot si-dot-b"></div><div><div class="si-title">Consultation dentaire</div><div class="si-desc">Bilan bucco-dentaire complet, diagnostic et plan de traitement personnalisé.</div></div></div>
        <div class="service-item"><div class="si-dot si-dot-b"></div><div><div class="si-title">Soins conservateurs</div><div class="si-desc">Obturations, soins canalaires (dévitalisations), traitement des caries.</div></div></div>
        <div class="service-item"><div class="si-dot si-dot-b"></div><div><div class="si-title">Chirurgie buccale</div><div class="si-desc">Extractions simples et complexes, avulsions des dents de sagesse.</div></div></div>
        <div class="service-item"><div class="si-dot si-dot-b"></div><div><div class="si-title">Détartrage &amp; hygiène</div><div class="si-desc">Détartrage ultrasonique, polissage et conseils d'hygiène bucco-dentaire.</div></div></div>
      </div>
    </div>
  </div>
</section>


<!-- PARCOURS PATIENT -->
<section class="section section-dark" id="parcours">
  <div class="s-tag">Comment ça fonctionne</div>
  <h2 class="s-title s-title-light">Parcours du patient</h2>
  <p class="s-sub s-sub-light">De l'accueil jusqu'à l'ordonnance, chaque étape est coordonnée et tracée dans votre dossier unifié.</p>
  <div class="parcours reveal">
    <div class="step">
      <div class="step-num sn-1">1</div>
      <div class="step-title">Accueil &amp; dossier</div>
      <div class="step-desc">La secrétaire médicale crée ou retrouve votre dossier unique valable pour les deux services.</div>
    </div>
    <div class="step">
      <div class="step-num sn-2">2</div>
      <div class="step-title">Orientation</div>
      <div class="step-desc">Envoi vers le gastrologue, le dentiste, ou l'infirmier pour préparation à l'examen.</div>
    </div>
    <div class="step">
      <div class="step-num sn-3">3</div>
      <div class="step-title">Consultation / Examen</div>
      <div class="step-desc">Le médecin consulte votre dossier complet et saisit son diagnostic en temps réel.</div>
    </div>
    <div class="step">
      <div class="step-num sn-4">4</div>
      <div class="step-title">Ordonnance &amp; suivi</div>
      <div class="step-desc">Ordonnance imprimée immédiatement. Traitement et historique archivés dans votre dossier.</div>
    </div>
  </div>
</section>


<!-- ÉQUIPE -->
<section class="section section-alt" id="equipe">
  <div class="s-tag">Notre équipe</div>
  <h2 class="s-title">Le personnel de la clinique</h2>
  <p class="s-sub">Des professionnels dévoués qui travaillent ensemble pour votre santé.</p>
  <div class="team-grid reveal">
    <div class="team-card">
      <div class="team-av" style="background:rgba(201,168,76,.12);color:#7A5A10;">KB</div>
      <div class="team-name">Dr. Karim Benali</div>
      <span class="team-role tr-gastro">Gastroentérologue</span>
      <p class="team-desc">Spécialiste en pathologies digestives, endoscopie interventionnelle et suivi des maladies chroniques du tube digestif.</p>
    </div>
    <div class="team-card">
      <div class="team-av" style="background:rgba(46,125,184,.1);color:#1565C0;">DM</div>
      <div class="team-name">Dr. Dalila Messaoudi</div>
      <span class="team-role tr-dent">Chirurgien Dentiste</span>
      <p class="team-desc">Spécialiste en chirurgie buccale et soins conservateurs, avec une approche douce et personnalisée.</p>
    </div>
    <div class="team-card">
      <div class="team-av" style="background:rgba(30,90,58,.1);color:#1E5A3A;">SM</div>
      <div class="team-name">Sara Mammeri</div>
      <span class="team-role tr-inf">Infirmière</span>
      <p class="team-desc">Prépare les patients pour les examens endoscopiques et assiste le médecin tout au long des explorations.</p>
    </div>
    <div class="team-card" style="grid-column:1/-1;max-width:340px;margin:0 auto;">
      <div class="team-av" style="background:rgba(107,30,138,.08);color:#6B1E8A;">LA</div>
      <div class="team-name">Lynda Aït</div>
      <span class="team-role tr-sec">Secrétaire Médicale</span>
      <p class="team-desc">Gère l'accueil, crée et maintient les dossiers patients, coordonne les flux entre les deux services.</p>
    </div>
  </div>
</section>


<!-- FOOTER -->
<div class="contact-band">
  <div class="cb-item"><div style="font-size:20px;">📍</div><div><div class="cb-label">Adresse</div><div class="cb-val">Blida, Algérie</div></div></div>
  <div class="cb-item"><div style="font-size:20px;">📞</div><div><div class="cb-label">Téléphone</div><div class="cb-val">025 XX XX XX</div></div></div>
  <div class="cb-item"><div style="font-size:20px;">🕐</div><div><div class="cb-label">Horaires</div><div class="cb-val">Dim – Jeu 8h–17h · Ven 8h–12h</div></div></div>
</div>

<footer class="footer">
  <div class="footer-logo">
    <img src="img/logo.png" alt="logo">
    <div class="footer-brand">Clinique Duo<span>Santé</span></div>
  </div>
  <div class="footer-copy">© 2026 Clinique DuoSanté · Gastroentérologie &amp; Chirurgie Dentaire · Blida</div>
  <div class="footer-links">
    <a class="footer-link" href="#">Mentions légales</a>
    <a class="footer-link" href="#">Confidentialité</a>
    <a class="footer-link" href="login">Espace pro</a>
  </div>
</footer>

<script>
const observer = new IntersectionObserver((entries) => {
  entries.forEach(e => { if (e.isIntersecting) { e.target.classList.add('visible'); observer.unobserve(e.target); } });
}, { threshold: 0.12 });
document.querySelectorAll('.reveal').forEach(el => observer.observe(el));

window.addEventListener('scroll', () => {
  document.getElementById('main-nav').style.background =
    window.scrollY > 60 ? 'rgba(11,30,61,.99)' : 'rgba(11,30,61,.96)';
});

document.querySelectorAll('a[href^="#"]').forEach(a => {
  a.addEventListener('click', e => {
    e.preventDefault();
    const t = document.querySelector(a.getAttribute('href'));
    if (t) t.scrollIntoView({ behavior: 'smooth' });
    document.querySelectorAll('.nav-link').forEach(l => l.classList.remove('active'));
    if (a.classList.contains('nav-link')) a.classList.add('active');
  });
});
</script>
</body>
</html>
