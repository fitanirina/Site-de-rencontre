<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String ctx = request.getContextPath();
    if (userId != null) {
        response.sendRedirect(ctx + "/swipe");
        return;
    }
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Rencontre - L'amour a Madagascar</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body class="page-accueil">
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <div class="accueil-hero anim-fade">
        <div class="badge-mada">&#10084; Madagascar</div>
        <h1>Rencontre <span class="titre-mada"></span></h1>
        <p class="slogan">L'amour commence par un regard... Trouvez la personne qui vous correspond pres de chez vous.</p>
        <p class="slogan-sub">Likez des profils — si c'est reciproque, c'est un match !</p>
        <div class="accueil-btns">
            <a class="btn btn-glow" href="<%= ctx %>/login">Se connecter</a>
            <a class="btn btn-outline" href="<%= ctx %>/register">Creer un compte</a>
        </div>
        <div class="accueil-demo">
            <p>Plus de 1000 personnes ont déjà trouvées leurs âmes soeurs<strong>Pourquoi pas vous?</strong></p>
            <p><strong></strong> Testez  <strong></strong> · <strong></strong></p>
            <p><strong></strong> · <strong></strong> · etc.</p>
        </div>
    </div>
</body>
</html>
