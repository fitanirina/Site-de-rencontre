<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String ctxNav = request.getContextPath();
    String userNomNav = (String) session.getAttribute("userNom");
    boolean connecte = session.getAttribute("userId") != null;
%>
<header class="nav">
    <span class="logo">Rencontre <span class="logo-mada">Mada</span></span>
    <div class="nav-liens">
        <% if (connecte) { %>
            <span class="nav-bonjour">Bienvenue, <%= userNomNav != null ? userNomNav : "ami" %></span>
            <a href="<%= ctxNav %>/swipe" title="Parcourir les profils">Découvrir</a>
            <a href="<%= ctxNav %>/matches" title="Voir mes matchs" style="background:rgba(233,30,99,0.15);font-weight:700;">Matchs</a>
            <a href="<%= ctxNav %>/profile" title="Mon profil">Profil</a>
            <a href="<%= ctxNav %>/logout" title="Se déconnecter">Déconnexion</a>
        <% } %>
    </div>
</header>
