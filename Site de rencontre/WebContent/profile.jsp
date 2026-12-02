<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="fr.rencontre.model.User" %>
<%
    User user = (User) request.getAttribute("user");
    String ctx = request.getContextPath();
    String retour = (String) request.getAttribute("retourUrl");
    if (retour == null) retour = ctx + "/swipe";
    request.setAttribute("retourUrl", retour);
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Mon profil - Rencontre</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <jsp:include page="/includes/entete.jsp"/>
    <div class="container">
        <jsp:include page="/includes/retour.jsp"/>
        <div class="card anim-fade">
            <h1>Mon profil</h1>
            <p class="sous-titre">Completez votre profil pour un meilleur matching.</p>
            <% String photoUrl = (String) request.getAttribute("photoUrl");
               if (photoUrl != null) { %>
                <img src="<%= photoUrl %>" alt="Photo de profil" style="max-width:260px;border-radius:12px;display:block;margin:18px 0;">
            <% } %>

            <% if (request.getAttribute("erreur") != null) { %>
                <div class="erreur"><%= request.getAttribute("erreur") %></div>
            <% } %>

            <form method="post" action="<%= ctx %>/profile" enctype="multipart/form-data">
                <div class="form-group">
                    <label for="nom">Nom / Pseudo</label>
                    <input type="text" id="nom" name="nom" value="<%= user.getNom() %>" required>
                </div>

                <div class="form-group">
                    <label for="age">Age</label>
                    <input type="number" id="age" name="age" min="18" max="99" value="<%= user.getAge() %>" required>
                </div>

                <div class="form-group">
                    <label for="genre">Genre</label>
                    <select id="genre" name="genre" required>
                        <option value="homme" <%= "homme".equals(user.getGenre()) ? "selected" : "" %>>Homme</option>
                        <option value="femme" <%= "femme".equals(user.getGenre()) ? "selected" : "" %>>Femme</option>
                        <option value="autre" <%= "autre".equals(user.getGenre()) ? "selected" : "" %>>Autre</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="ville">Ville</label>
                    <input type="text" id="ville" name="ville" list="villes-mada"
                           value="<%= user.getVille() != null ? user.getVille() : "Antananarivo" %>" required>
                    <datalist id="villes-mada">
                        <option value="Antananarivo">
                        <option value="Toamasina">
                        <option value="Mahajanga">
                        <option value="Fianarantsoa">
                        <option value="Toliara">
                        <option value="Antsiranana">
                        <option value="Antsirabe">
                    </datalist>
                </div>

                <div class="form-group">
                    <label for="codePostal">Code region (ex: 101=Tana, 201=Toamasina)</label>
                    <input type="text" id="codePostal" name="codePostal"
                           value="<%= user.getCodePostal() != null ? user.getCodePostal() : "101" %>"
                           required pattern="[0-9]{3}" maxlength="3" placeholder="101">
                </div>

                <div class="form-group">
                    <label for="contact">Contact (telephone / WhatsApp)</label>
                    <input type="text" id="contact" name="contact"
                           value="<%= user.getContact() != null ? user.getContact() : "" %>"
                           placeholder="+261 34 00 000 00">
                    <small class="aide">Visible apres un match mutuel.</small>
                </div>

                <div class="form-group">
                    <label for="bio">Ecrivez ici votre Bio(max 300 caracteres)</label>
                    <textarea id="bio" name="bio" rows="3" maxlength="300"
                              placeholder="Presentez-vous en quelques mots..."><%= user.getBio() != null ? user.getBio() : "" %></textarea>
                </div>

                <h2 class="section-titre">Photo de profil</h2>
                <div class="form-group">
                    <input type="file" name="photo" accept="image/*">
                    <small class="aide">Optionnel — jpeg/png/gif. Taille max 5MB.</small>
                </div>

                <button type="submit" class="btn btn-primary">Enregistrer et decouvrir</button>
            </form>
        </div>
    </div>
</body>
</html>
