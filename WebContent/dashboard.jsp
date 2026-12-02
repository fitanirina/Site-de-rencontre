<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="fr.rencontre.model.User" %>
<%@ page import="fr.rencontre.model.Interest" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("retourUrl", ctx + "/swipe");
    List<Map<String, Object>> matchs = (List<Map<String, Object>>) request.getAttribute("matchs");

%>
<%!
    String lienContacter(String contact) {
        if (contact == null || contact.trim().isEmpty()) return "";
        String chiffres = contact.replaceAll("[^0-9+]", "");
        if (chiffres.startsWith("+")) {
            return "https://wa.me/" + chiffres.substring(1) + "?text=Salama%2C%20on%20matched%20sur%20Rencontre%20Mada%20!";
        }
        return "tel:" + chiffres;
    }
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Tableau de bord - Rencontre</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <jsp:include page="/includes/entete.jsp"/>
    <div class="container">
        <% String photoUrl = (String) request.getAttribute("photoUrl"); %>
        <%-- Hero et actions principales --%>
        <div class="dashboard-hero anim-fade">
            <div>
                <h1>Bienvenue sur votre espace Rencontre</h1>
                <p class="sous-titre">Retrouvez vos likes, ajustez vos préférences et découvrez de nouveaux profils.</p>
                <% if (photoUrl != null) { %>
                    <img src="<%= photoUrl %>" alt="Photo de profil" style="max-width:180px;border-radius:16px;margin-top:16px;display:block;">
                <% } %>
            </div>
            <div class="actions-grid">
                <a href="<%= ctx %>/swipe" class="btn btn-action">Découvrir</a>
                <a href="<%= ctx %>/profile" class="btn btn-action btn-secondary">Mon profil</a>
                <a href="<%= ctx %>/matches" class="btn btn-action btn-secondary">Mes matchs</a>
            </div>
        </div>

        <div class="dashboard-hero-enhance" style="margin-top:12px;">
            <div class="card">
                <div style="display:flex;align-items:center;gap:10px;margin-bottom:16px;">
                    <h3 style="text-align:left;margin:0;font-size:1.3rem;color:#e91e63;"> Récents matchs</h3>
                    <span style="background:linear-gradient(135deg,#ff6b9d,#e91e63);color:white;padding:4px 10px;border-radius:20px;font-weight:700;font-size:0.8rem;margin-left:auto;"></span>
                </div>
                <% java.util.List<Map<String,Object>> recentMatchs = (java.util.List<Map<String,Object>>) request.getAttribute("matchs"); %>
                <% if (recentMatchs == null || recentMatchs.isEmpty()) { %>
                    <div style="padding:20px;text-align:center;background:rgba(233,30,99,0.05);border-radius:12px;">
                        <p class="aide">Vous n'avez pas encore de match récent.</p>
                        <a href="<%= ctx %>/matches" class="btn btn-primary" style="max-width:220px;display:inline-block;margin-top:12px;">Découvrir mes matchs</a>
                    </div>
                <% } else { %>
                    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:14px;">
                        <% int c = 0; for (Map<String,Object> it : recentMatchs) { if (c++ >= 3) break; fr.rencontre.model.User mu = (fr.rencontre.model.User) it.get("user"); int sc = (Integer) it.get("score"); %>
                            <div style="background:linear-gradient(135deg,rgba(255,255,255,0.98),rgba(255,250,252,0.95));padding:14px;border-radius:14px;border:2px solid rgba(233,30,99,0.15);box-shadow:0 6px 20px rgba(0,0,0,0.08);transition:all 0.3s ease;cursor:pointer;" onmouseover="this.style.boxShadow='0 10px 30px rgba(233,30,99,0.2)';this.style.transform='translateY(-4px)';" onmouseout="this.style.boxShadow='0 6px 20px rgba(0,0,0,0.08)';this.style.transform='translateY(0)';">
                                <div style="display:flex;flex-direction:column;align-items:center;text-align:center;gap:8px;">
                                    <div class="avatar-petit" style="width:56px;height:56px;font-size:1.4rem;"><%= mu.getNom() != null && !mu.getNom().isEmpty() ? mu.getNom().substring(0,1).toUpperCase() : "?" %></div>
                                    <div>
                                        <div style="font-weight:700;font-size:0.95rem;color:#2d3436;"><%= mu.getNom() %></div>
                                        <div style="font-size:0.85rem;color:#888;"><%= mu.getVille() != null ? mu.getVille() : "—" %></div>
                                    </div>
                                    <div style="background:linear-gradient(135deg,#ff6b9d,#e91e63);color:white;padding:6px 12px;border-radius:16px;font-weight:700;font-size:0.85rem;width:100%;"><%= sc %>% compatible</div>
                                    <a href="<%= ctx %>/matches" class="btn btn-primary" style="width:auto;padding:8px 14px;font-size:0.9rem;margin-top:6px;">Voir profil</a>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>

        <div class="dashboard-grid">
            <section class="dashboard-card">
                <h2>Notifications</h2>
                <% java.util.List<User> notifications = (java.util.List<User>) request.getAttribute("notifications"); %>
                <% if (notifications == null || notifications.isEmpty()) { %>
                    <p class="aide">Personne ne vous a encore liké. Continuez à swiper !</p>
                <% } else { %>
                    <div class="notifications-list">
                        <% for (User n : notifications) { %>
                            <div class="notification-item">
                                <div>
                                    <strong><%= n.getNom() %></strong>
                                    <span><%= n.getVille() %></span>
                                </div>
                                <a href="<%= ctx %>/swipe" class="lien-rapide">Voir</a>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </section>

            <section class="dashboard-card">
                <h2>Préférences rapides</h2>
                <% User moi = (User) request.getAttribute("user"); %>
                <div class="profile-summary">
                    <div><strong>Vous</strong> : <%= moi != null ? moi.getNom() : "Utilisateur" %></div>
                    <div><strong>Ville</strong> : <%= moi != null ? moi.getVille() : "—" %></div>
                    <div><strong>Genre recherché</strong> : <%= moi != null ? String.join(", ", moi.getGenresPref()) : "—" %></div>
                    <div><strong>Age recherché</strong> : <%= moi != null ? moi.getAgeMinPref() + " - " + moi.getAgeMaxPref() : "—" %></div>
                </div>
                <form method="post" action="<%= ctx %>/matches">
                    <div class="form-group">
                        <label>Genres recherchés</label>
                        <div class="checkbox-group">
                            <% String[] genres = {"homme","femme","autre"};
                               for (String g : genres) {
                                   boolean sel = moi != null && moi.getGenresPref().contains(g);
                            %>
                            <label><input type="checkbox" name="genresPref" value="<%= g %>" <%= sel ? "checked" : "" %>><%= g.substring(0,1).toUpperCase()+g.substring(1) %></label>
                            <% } %>
                        </div>
                    </div>
                    <div class="ligne-2">
                        <div class="form-group">
                            <label>Age min</label>
                            <input type="number" name="ageMinPref" min="18" max="99" value="<%= moi != null ? moi.getAgeMinPref() : 18 %>" required>
                        </div>
                        <div class="form-group">
                            <label>Age max</label>
                            <input type="number" name="ageMaxPref" min="18" max="99" value="<%= moi != null ? moi.getAgeMaxPref() : 99 %>" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Mes centres d'intérêt</label>
                        <div class="checkbox-group">
                            <% java.util.List<fr.rencontre.model.Interest> allInterests = (java.util.List<fr.rencontre.model.Interest>) request.getAttribute("allInterests");
                               if (allInterests != null) for (fr.rencontre.model.Interest i : allInterests) {
                                   boolean checked = moi != null && moi.getInterestIds().contains(i.getId());
                            %>
                            <label><input type="checkbox" name="interests" value="<%= i.getId() %>" <%= checked ? "checked" : "" %>><%= i.getLabelAffiche() %></label>
                            <% } %>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Intérêts souhaités chez l'autre</label>
                        <div class="checkbox-group">
                            <% if (allInterests != null) for (fr.rencontre.model.Interest i : allInterests) {
                                   boolean checked = moi != null && moi.getInterestPrefIds().contains(i.getId());
                            %>
                            <label><input type="checkbox" name="interestPrefs" value="<%= i.getId() %>" <%= checked ? "checked" : "" %>><%= i.getLabelAffiche() %></label>
                            <% } %>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">Enregistrer mes préférences</button>
                </form>
            </section>
        </div>
    </div>
</body>
</html>
