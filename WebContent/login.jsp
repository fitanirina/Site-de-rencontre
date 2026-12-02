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
    <title>Connexion - Rencontre</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <div class="container">
        <jsp:include page="/includes/retour.jsp"/>
        <div class="card anim-fade">
            <h1>Connexion</h1>
            <p class="sous-titre">Bienvenue sur ce site de Rencontre</p>
            <% if (request.getAttribute("erreur") != null) { %>
                <div class="erreur"><%= request.getAttribute("erreur") %></div>
            <% } %>
            <form method="post" action="<%= ctx %>/login">
                <div class="form-group">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" placeholder="ex: hasina@demo.mg" required>
                </div>
                <div class="form-group">
                    <label for="motDePasse">Mot de passe</label>
                    <input type="password" id="motDePasse" name="motDePasse" required>
                </div>
                <button type="submit" class="btn btn-primary">Se connecter</button>
            </form>
            <p class="lien-centre">Pas encore de compte ? <a href="<%= ctx %>/register">S'inscrire</a></p>
            <p class="lien-centre demo-ligne">Copyright 2026 || Rencontre</p>
        </div>
    </div>
</body>
</html>
