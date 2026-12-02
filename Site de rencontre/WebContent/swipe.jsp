<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    String ctx = request.getContextPath();
    List<Map<String, Object>> profils = (List<Map<String, Object>>) request.getAttribute("profils");
    int nbProfils = request.getAttribute("nbProfils") != null ? (Integer) request.getAttribute("nbProfils") : 0;
    int filtreAgeMin = (Integer) request.getAttribute("filtreAgeMin");
    int filtreAgeMax = (Integer) request.getAttribute("filtreAgeMax");
    int filtreDist = (Integer) request.getAttribute("filtreDistanceKm");
    String filtreTri = (String) request.getAttribute("filtreTri");
    if (filtreTri == null) filtreTri = "score";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Decouvrir - Rencontre</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <jsp:include page="/includes/entete.jsp"/>

    <div class="container container-large">
        <jsp:include page="/includes/retour.jsp"/>

        <div class="card anim-fade encadre-amour">
            <h1>Decouvrir les profils</h1>
            <div class="etapes-match">
                <p><strong>1.</strong> Parcourez tous les profils ci-dessous</p>
                <p><strong>2.</strong> Cliquez sur<span class="coeur-texte">J'aime</span> sur ceux qui vous plaisent</p>
                <p><strong>3.</strong> Si la personne vous aime aussi, c'est un <strong>match</strong> !</p>
            </div>
        </div>

        <div class="card filtres-card anim-fade">
            <h2 class="section-titre">Filtres et tri</h2>
            <form method="post" action="<%= ctx %>/swipe">
                <input type="hidden" name="action" value="filtres">
                <div class="ligne-3">
                    <div class="form-group">
                        <label>Age min</label>
                        <input type="number" name="filtreAgeMin" min="18" max="99" value="<%= filtreAgeMin %>">
                    </div>
                    <div class="form-group">
                        <label>Age max</label>
                        <input type="number" name="filtreAgeMax" min="18" max="99" value="<%= filtreAgeMax %>">
                    </div>
                    <div class="form-group">
                        <label>Distance max (km)</label>
                        <input type="number" name="filtreDistanceKm" min="5" max="800" value="<%= filtreDist %>">
                    </div>
                </div>
                <div class="form-group">
                    <label>Trier par</label>
                    <select name="filtreTri">
                        <option value="score" <%= "score".equals(filtreTri) ? "selected" : "" %>>Compatibilite (preferences + interets)</option>
                        <option value="distance" <%= "distance".equals(filtreTri) ? "selected" : "" %>>Distance</option>
                        <option value="genre" <%= "genre".equals(filtreTri) ? "selected" : "" %>>Genre recherche puis score</option>
                    </select>
                </div>
                <button type="submit" class="btn btn-secondary btn-petit">Appliquer</button>
            </form>
            <p class="aide"><%= nbProfils %> profil(s) disponible(s) — villes et contacts</p>
        </div>

        <% if (profils == null || profils.isEmpty()) { %>
            <div class="card message-vide">
                <p>Aucun profil ne correspond a vos filtres.</p>
                <a href="<%= ctx %>/matches" class="btn btn-primary">Voir mes matchs</a>
            </div>
        <% } else {
            int __idx = 0;
            for (Map<String, Object> p : profils) {
                int id = (Integer) p.get("id");
                String nom = (String) p.get("nom");
                int age = (Integer) p.get("age");
                String genre = (String) p.get("genre");
                String ville = (String) p.get("ville");
                String cp = (String) p.get("codePostal");
                String bio = (String) p.get("bio");
                int score = (Integer) p.get("score");
                int dist = (Integer) p.get("distance");
                boolean genreOk = (Boolean) p.get("genreOk");
                String interets = (String) p.get("interets");
                String initiale = nom != null && !nom.isEmpty() ? nom.substring(0, 1).toUpperCase() : "?";
        %>
        <div class="card profil-ligne anim-fade" id="profil-<%= id %>" data-id="<%= id %>" data-idx="<%= __idx %>" style='<%= __idx > 0 ? "display:none;" : "" %>'>
            <div class="profil-ligne-entete">
                <div class="avatar-petit"><%= initiale %></div>
                <div>
                    <div class="profil-nom"><%= nom %>, <%= age %> ans</div>
                    <div class="profil-info"><%= genre %> &middot; <%= ville %> (<%= cp %>)</div>
                    <% if (genreOk) { %>
                        <span class="badge badge-genre">Genre recherche</span>
                    <% } %>
                </div>
                <span class="match-score"><%= score %>%</span>
            </div>
            <% if (bio != null && !bio.isEmpty()) { %>
                <p class="profil-bio"><%= bio %></p>
            <% } %>
            <p class="match-interets"><strong>Interets :</strong> <%= interets %></p>
            <p class="profil-distance">A environ <%= dist %> km</p>
            <div class="barre-fond barre-petite">
                <div class="barre-remplissage" style="width:<%= score %>%"></div>
            </div>
            <div class="boutons-ligne">
                <button type="button" class="btn-swipe btn-non btn-petit-swipe" onclick="swiper(<%= id %>, false)">&#10005; Passer</button>
                <button type="button" class="btn-swipe btn-oui btn-petit-swipe" onclick="swiper(<%= id %>, true)">&#10084; J'aime</button>
            </div>
            <div style="margin-top:10px;display:flex;gap:8px;flex-wrap:wrap;">
                <button class="btn btn-secondary btn-petit" onclick="voirProfil(<%= id %>)">Voir le profil</button>
            </div>
        </div>
        <% __idx++; }
        } %>
        <div style="text-align:center;margin-top:12px;display:flex;gap:12px;flex-wrap:wrap;justify-content:center;">
            <button class="btn btn-secondary" onclick="prevProfile()">Précédent</button>
            <button class="btn btn-secondary" onclick="nextProfile()">Suivant</button>
        </div>
    </div>

    <div id="overlayMatch" class="overlay-match">
        <div class="match-popup anim-pop">
            <div class="confetti">&#10084;</div>
            <h2>C'est un match !</h2>
            <p id="matchMsg">Vous vous plaisez mutuellement.</p>
            <div class="score" id="matchScore">0%</div>
            <div id="zoneContact" style="display:none;margin:12px 0;">
                <a id="lienContacter" href="#" class="btn btn-contacter">Contacter</a>
            </div>
            <button type="button" class="btn btn-primary" onclick="fermerMatch()">Continuer</button>
            <a href="<%= ctx %>/matches" class="btn btn-secondary" style="margin-top:8px;">Mes matchs</a>
        </div>
    </div>

    <div id="toast" class="toast"></div>

    <script>
        const ctx = '<%= ctx %>';

        function lienContact(tel) {
            const chiffres = tel.replace(/[^0-9+]/g, '');
            if (chiffres.startsWith('+')) {
                return 'https://wa.me/' + chiffres.replace('+', '') + '?text=Bienvenue%2C%20match%20sur%20Rencontre%20Mada';
            }
            return 'tel:' + chiffres;
        }

        function afficherToast(msg) {
            const t = document.getElementById('toast');
            t.textContent = msg;
            t.classList.add('visible');
            setTimeout(() => t.classList.remove('visible'), 3500);
        }

        function swiper(id, liked) {
            const formData = new URLSearchParams();
            formData.append('swipedId', id);
            formData.append('liked', liked);

            fetch(ctx + '/swipe', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: formData.toString()
            })
            .then(r => r.json())
            .then(data => {
                const carte = document.getElementById('profil-' + id);
                if (carte) {
                    carte.style.opacity = '0';
                    setTimeout(() => carte.remove(), 300);
                }
                if (data.match) {
                    document.getElementById('matchScore').textContent = data.score + '%';
                    document.getElementById('matchMsg').textContent = data.message || 'Match mutuel !';
                    const zone = document.getElementById('zoneContact');
                    const lien = document.getElementById('lienContacter');
                    if (data.contact && data.contact.length > 0) {
                        lien.href = lienContact(data.contact);
                        lien.textContent = 'Contacter : ' + data.contact;
                        zone.style.display = 'block';
                    } else {
                        zone.style.display = 'none';
                    }
                    document.getElementById('overlayMatch').classList.add('visible');
                } else if (data.message) {
                    afficherToast(data.message);
                }
            });
        }

        function fermerMatch() {
            document.getElementById('overlayMatch').classList.remove('visible');
        }

        let currentIdx = 0;
        const cards = document.querySelectorAll('.profil-ligne');
        function showAt(i) {
            if (!cards || cards.length === 0) return;
            if (i < 0) i = cards.length - 1;
            if (i >= cards.length) i = 0;
            currentIdx = i;
            cards.forEach(c => c.style.display = 'none');
            const el = Array.from(cards).find(c => parseInt(c.getAttribute('data-idx')) === i);
            if (el) el.style.display = 'block';
        }
        function nextProfile() { showAt(currentIdx + 1); }
        function prevProfile() { showAt(currentIdx - 1); }
        function voirProfil(id) {
            const el = document.getElementById('profil-' + id);
            if (!el) return;
            const nom = el.querySelector('.profil-nom') ? el.querySelector('.profil-nom').textContent : '';
            const bio = el.querySelector('.profil-bio') ? el.querySelector('.profil-bio').textContent : '';
            alert(nom + '\n\n' + bio);
        }

        showAt(0);
    </script>
</body>
</html>

