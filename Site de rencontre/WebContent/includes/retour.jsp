<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String retourUrl = (String) request.getAttribute("retourUrl");
    if (retourUrl == null || retourUrl.isEmpty()) {
        retourUrl = request.getContextPath() + "/";
    }
%>
<a href="<%= retourUrl %>" class="btn-retour">&#8592; Retour</a>
