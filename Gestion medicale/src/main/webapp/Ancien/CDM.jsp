<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
 <meta charset="UTF-8">
 <title>Nouveau dossier médical</title>
   <link rel="stylesheet" href="NDM.css">
</head>

<body>

<h2>Créer un nouveau dossier patient</h2>

<div class="ligne">
 <div class="paire">
  <label>Num d'identification national :</label>
  <input type="text" >
  </div>
</div>

<div class="ligne">
<div class="paire">
        <label>Date de création du dossier :</label>
        <input type="text"  >
    </div>
</div>
<br><br>
<div class="ligne">
    <div class="paire">
        <label>Nom :</label>
        <input type="text"  placeholder="Nom">
    </div>
    <div class="paire">
        <label>Prénom :</label>
        <input type="text"  placeholder="prenom">
    </div>
</div>

<div class="ligne">
    <div class="paire">
        <label>Sexe :</label>
        <input type="text"  class="small1" placeholder="M / F">
    </div>
    <div class="paire">
        <label>Date de naissance : </label>
        <input type="text" placeholder="JJ/MM/AAAA" >
    </div>
</div>
 <div class="ligne">
    <div class="paire">
      <label>Téléphone :</label>
        <input type="text"  placeholder="Tel">
     </div>   
    <div class="paire">
        <label>Adresse :</label>
        <input type="text" placeholder="Adresse">
    </div>
 </div>   
 <div class="ligne">
        <label>Groupe sanguin :</label>
        <input type="text" class="small1"  class="small2">
 </div>

  <h2>Fiches</h2>
  
  <!-- Fiche 1 : Administrative -->
  <div class="form-card" id="fiche-1">
    <div class="fiche-header">
      <span class="badge">Fiche administrative</span>
      <span class="step">1 / 2</span>
    </div>
 
    <div class="ligne">
      <div class="pair">
        <label for="profession">Profession :</label>
        <input type="text" id="profession" placeholder="profession">
      </div>
      <div class="pair">
        <label for="num">Numéro de sécurité sociale :</label>
        <input type="text" id="num" placeholder="num">
      </div>
    </div>
     <br>
 
    <h5>Responsable légal :</h5> 
       <div class="ligne">
      <div class="pair">
        <label for="tt"> Tuteur :</label>
        <input type="text" id="tt" placeholder="tuteur">
      </div>
      <div class="pair">
        <label for="cu">curateur :</label>
        <input type="text" id="cu" placeholder="curateur">
      </div>
    </div>
    <br>
   <h5>Couverture et paiement :</h5> 
    <div class="ligne">
      <div class="pair">
        <label for="tp">Tiers payeur :</label>
        <input type="text" id="tp" placeholder="tiers payeur">
      </div>
      <div class="pair">
        <label for="ml">Mutuelle :</label>
        <input type="text" id="ml" placeholder="mutuelle">
      </div>
      <div class="pair">
        <label for="ald">ALD</label>
        <input type="text" id="ald"  class="small"  placeholder="Oui / Non">
      </div>
    </div>
 
   
 
    <div class="nav-footer">
      <span></span>
      <button onclick="goTo(2)">Suivant →</button>
    </div>
  </div>
 
  <!-- Fiche 2 : Antécédents -->
  <div class="form-card" id="fiche-2" style="display:none">
    <div class="fiche-header">
      <span class="badge badge-ant">Fiche d'antécédents</span>
      <span class="step">2 / 2</span>
    </div>
 
    
 
     <div class="ligne">
      <div class="pair">
        <label for="AP"> Antécédents personnels :</label>
        <input type="text" id="AP" >
      </div>
      <div class="pair">
        <label for="AF">Antécédents familiaux :</label>
        <input type="text" id="AF" >
      </div>
    </div>
    <div class="field">
      <label for="allergies">Allergies :</label>
      <textarea id="All" placeholder="description..."></textarea>
    </div>
 
    <div class="field">
      <label for="fr">FacteurRisque :</label>
      <textarea id="fr" placeholder="description..."></textarea>
    </div>
  
  <h5>Vaccination</h5>
    <div class="ligne">
      <div class="pair">
        <label for="nv">Nom Vaccin :</label>
        <input type="text" id="nv" placeholder="nom">
      </div>
      <div class="pair">
        <label for="dv">Date de vaccination :</label>
        <input type="text" id="dv" placeholder="JJ/MM/AAAA">
      </div>
    </div>
  <div class="field">
      <label for="pd">Prevention Depistage  :</label>
      <textarea id="pd" placeholder="description..."></textarea>
    </div>
 
    <div class="nav-footer">
      <button onclick="goTo(1)">← Précédent</button>
      <span></span>
    </div>
  </div>
  
  <div class="nav-footer1">
    <button type="button" onclick="verifierChamps()">Enregistrer</button>
</div>


<div id="messageBox" class="message-box">
    <p id="messageText"></p>
    <button onclick="fermerMessage()">OK</button>
</div>
 
  <script>
    function goTo(n) {
      document.getElementById('fiche-1').style.display = n === 1 ? 'block' : 'none';
      document.getElementById('fiche-2').style.display = n === 2 ? 'block' : 'none';
    }
    
   
    function verifierChamps() {

        let inputs = document.querySelectorAll("input, textarea");
        let vide = false;

        for (let i = 0; i < inputs.length; i++) {

            if (inputs[i].value.trim() === "") {

                vide = true;
                inputs[i].style.border = "2px solid red";

            } else {

                inputs[i].style.border = "2px solid #5b7bd5";
            }
        }

        let box = document.getElementById("messageBox");
        let text = document.getElementById("messageText");

        if (vide) {

            text.innerText = "⚠ Il y a un champ vide !";

        } else {

            text.innerText = "✔ Données enregistrées avec succès !";
        }

        box.style.display = "block";
    }

    function fermerMessage() {

        document.getElementById("messageBox").style.display = "none";
    }
    
  </script>

</body>
</html>