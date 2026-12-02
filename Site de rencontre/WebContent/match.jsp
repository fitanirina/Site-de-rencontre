<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.Map" %>
<%@ page import="fr.rencontre.model.User,fr.rencontre.model.Interest" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Mes matchs</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script>const ctx = '<%= request.getContextPath() %>';</script>
</head>
<body>
    <jsp:include page="/includes/fond-coeurs.jsp"/>
    <jsp:include page="/includes/entete.jsp"/>
    <div class="container">
        <div class="card anim-fade">
            <div style="display:flex;align-items:center;gap:12px;margin-bottom:20px;">
                <h2 style="margin:0;flex:1;"> Mes matchs</h2>
                <span style="background:linear-gradient(135deg,#ff6b9d,#e91e63);color:white;padding:6px 12px;border-radius:20px;font-weight:700;font-size:0.85rem;">
                    <% 
                        List<Map<String, Object>> matchsCount = (List<Map<String, Object>>) request.getAttribute("matchs");
                        int count = matchsCount != null ? matchsCount.size() : 0;
                    %>
                    <%= count %> match<%= count > 1 ? "s" : "" %>
                </span>
            </div>
            <p class="sous-titre">Vous vous êtes mutuellement likés. Contactez-les pour discuter !</p>
            <div class="etapes-match" style="margin-bottom:16px;background:rgba(233,30,99,0.05);border-left:4px solid #e91e63;">
                <p>Un match se crée quand vous aimez quelqu'un et qu'elle vous aime aussi.</p>
                <p>Vous pouvez maintenant vous contacter via WhatsApp ou téléphone.</p>
            </div>

            <%
                List<Map<String, Object>> matchs = (List<Map<String, Object>>) request.getAttribute("matchs");
                String ctx = request.getContextPath();

            %>
            <%!
                String lienContacter(String contact) {
                    if (contact == null || contact.trim().isEmpty()) return "#";
                    String chiffres = contact.replaceAll("[^0-9+]", "");
                    if (chiffres.startsWith("+")) {
                        return "https://wa.me/" + chiffres.substring(1) + "?text=Bienvenue,%2C%20on%20matched%20sur%20Rencontre%20Mada%20!";
                    }
                    return "tel:" + chiffres;
                }
            %>

            <% if (matchs == null || matchs.isEmpty()) { %>
                <div style="padding:40px 20px;text-align:center;background:linear-gradient(135deg,rgba(233,30,99,0.05),rgba(233,30,99,0.02));border-radius:14px;border:2px dashed rgba(233,30,99,0.2);">
                    <div style="font-size:3rem;margin-bottom:12px;"> </div>
                    <p style="font-size:1.1rem;color:#2d3436;margin-bottom:8px;">Aucun match pour le moment</p>
                    <p class="sous-titre">Continuez à swiper et affinez vos préférences pour trouver votre moitié !</p>
                    <a href="<%= ctx %>/swipe" class="btn btn-primary" style="max-width:240px;margin:20px auto 0;">Découvrir des profils</a>
                </div>
            <% } else { %>
                <div style="display:grid;grid-template-columns:1fr;gap:14px;margin-top:16px;">
                <% for (Map<String, Object> item : matchs) {
                    User m = (User) item.get("user");
                    int score = (Integer) item.get("score");
                    String interets = "";
                    if (m.getInterestLabels() != null) {
                        for (String lab : m.getInterestLabels()) {
                            interets += new Interest(0, lab).getLabelAffiche() + ", ";
                        }
                        if (interets.endsWith(", ")) interets = interets.substring(0, interets.length() - 2);
                    }
                    String bio = m.getBio() != null ? m.getBio() : "";
                    boolean aContact = m.aUnContact();
                %>
                    <div class="match-item match-item-detail anim-fade">
                        <div class="match-gauche" style="flex:1;">
                            <div style="display:flex;align-items:center;gap:12px;margin-bottom:8px;">
                                <div class="avatar-petit" style="width:56px;height:56px;font-size:1.4rem;"><%= m.getNom() != null && !m.getNom().isEmpty() ? m.getNom().substring(0,1).toUpperCase() : "?" %></div>
                                <div>
                                    <div class="match-nom"><%= m.getNom() %>, <%= m.getAge() %> ans</div>
                                    <div class="profil-info"><%= m.getGenre() %> • <%= m.getVille() %> (<%= m.getCodePostal() %>)</div>
                                </div>
                            </div>
                            <% if (!bio.isEmpty()) { %>
                                <p class="match-bio" style="margin-top:10px;"> <%= bio %></p>
                            <% } %>
                            <p class="match-interets" style="margin-top:8px;"><strong>Intérêts :</strong> <%= interets.isEmpty() ? "—" : interets %></p>
                        </div>
                        <div class="match-droite" style="display:flex;flex-direction:column;align-items:center;gap:10px;padding-left:16px;">
                            <div style="text-align:center;">
                                <div style="font-size:0.85rem;color:#888;margin-bottom:4px;">Compatibilité</div>
                                <span class="match-score"><%= score %>%</span>
                            </div>
                            <% if (aContact) { %>
                                <a href="<%= lienContacter(m.getContact()) %>" class="btn btn-contacter" target="_blank" rel="noopener" style="white-space:nowrap;"> Contacter</a>
                                <small class="contact-affich" style="font-size:0.8rem;"><%= m.getContact() %></small>
                            <% } else { %>
                                <small class="aide" style="text-align:center;">Pas de contact renseigné</small>
                            <% } %>
                        </div>
                    </div>
                <% } %>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>