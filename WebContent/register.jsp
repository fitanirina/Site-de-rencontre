<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("retourUrl", ctx + "/");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Inscription - Rencontre Mada</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <div class="container">
        <jsp:include page="/includes/retour.jsp"/>
        <div class="card anim-fade">
            <h1>Inscription</h1>
            <p class="sous-titre">Rejoignez la communaute malgache</p>
            <% if (request.getAttribute("erreur") != null) { %>
                <div class="erreur"><%= request.getAttribute("erreur") %></div>
            <% } %>
            <form method="post" action="<%= ctx %>/register">
                <div class="form-group">
                    <label for="nom">Prenom / Pseudo</label>
                    <input type="text" id="nom" name="nom" placeholder="ex: Hasina" required>
                </div>
                <div class="form-group">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" placeholder="ex: vous@email.mg" required>
                </div>
                <div class="form-group">
                    <label for="motDePasse">Mot de passe</label>
                    <input type="password" id="motDePasse" name="motDePasse" required minlength="4">
                </div>
                <button type="submit" class="btn btn-primary">Creer mon compte</button>
            </form>
            <p class="lien-centre">Deja inscrit ? <a href="<%= ctx %>/login">Se connecter</a></p>
        </div>
    </div>
</body>
</html>
