package fr.rencontre.servlet;

import fr.rencontre.dao.SwipeDAO;
import fr.rencontre.dao.UserDAO;
import fr.rencontre.model.CandidatScore;
import fr.rencontre.model.Interest;
import fr.rencontre.model.User;
import fr.rencontre.service.MatchingService;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Decouvrir : affiche TOUS les profils non swipes, tries.
 * Like -> enregistre ; si l'autre vous a deja like -> match mutuel.
 */
public class SwipeServlet extends HttpServlet {

    private static final String FILTRE_AGE_MIN = "filtreAgeMin";
    private static final String FILTRE_AGE_MAX = "filtreAgeMax";
    private static final String FILTRE_DISTANCE = "filtreDistanceKm";
    private static final String FILTRE_TRI = "filtreTri";

    private final UserDAO userDAO = new UserDAO();
    private final SwipeDAO swipeDAO = new SwipeDAO();
    private final MatchingService matchingService = new MatchingService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = getUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            User moi = userDAO.findById(userId);
            if (!moi.isProfilComplete()) {
                resp.sendRedirect(req.getContextPath() + "/profile");
                return;
            }

            initialiserFiltresSession(req);
            int ageMin = getFiltreSession(req, FILTRE_AGE_MIN, 18);
            int ageMax = getFiltreSession(req, FILTRE_AGE_MAX, 99);
            int distMax = getFiltreSession(req, FILTRE_DISTANCE, 200);
            String tri = getTriSession(req);

            List<User> candidats = userDAO.findCandidatsFiltres(userId, ageMin, ageMax);
            List<CandidatScore> scores = matchingService.preparerCandidats(moi, candidats, distMax);
            matchingService.trier(scores, tri);

            List<Map<String, Object>> profilsAffichage = new ArrayList<>();
            for (CandidatScore cs : scores) {
                User c = cs.getUser();
                Map<String, Object> ligne = new HashMap<>();
                ligne.put("id", c.getId());
                ligne.put("nom", c.getNom());
                ligne.put("age", c.getAge());
                ligne.put("genre", c.getGenre());
                ligne.put("ville", c.getVille());
                ligne.put("codePostal", c.getCodePostal());
                ligne.put("bio", c.getBio() != null ? c.getBio() : "");
                ligne.put("score", cs.getScorePourcent());
                ligne.put("distance", (int) Math.round(cs.getDistanceKm()));
                ligne.put("genreOk", cs.isGenreCorrespond());
                ligne.put("interets", labelsInterets(c));
                profilsAffichage.add(ligne);
            }

            req.setAttribute("profils", profilsAffichage);
            req.setAttribute("nbProfils", profilsAffichage.size());
            req.setAttribute("filtreAgeMin", ageMin);
            req.setAttribute("filtreAgeMax", ageMax);
            req.setAttribute("filtreDistanceKm", distMax);
            req.setAttribute("filtreTri", tri);
            req.setAttribute("retourUrl", req.getContextPath() + "/profile");
            req.getRequestDispatcher("/swipe.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = getUserId(req);
        if (userId == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        if ("filtres".equals(req.getParameter("action"))) {
            sauverFiltres(req);
            resp.sendRedirect(req.getContextPath() + "/swipe");
            return;
        }

        int swipedId = Integer.parseInt(req.getParameter("swipedId"));
        boolean liked = Boolean.parseBoolean(req.getParameter("liked"));

        resp.setContentType("application/json;charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        try (PrintWriter out = resp.getWriter()) {
            swipeDAO.enregistrerSwipe(userId, swipedId, liked);

            boolean match = false;
            int scorePct = 0;
            String contact = "";
            String message = liked
                    ? "Like envoye ! Si cette personne vous aime aussi, vous aurez un match."
                    : "Profil passe.";

            if (liked) {
                boolean autreALike = swipeDAO.aDejaLike(swipedId, userId);
                User moi = userDAO.findById(userId);
                User autre = userDAO.findById(swipedId);
                scorePct = matchingService.scoreEnPourcentage(moi, autre);
                match = autreALike;
                if (match) {
                    message = "C'est un match ! Cette personne vous avait deja like.";
                    if (autre.aUnContact()) {
                        contact = autre.getContact();
                    }
                }
            }

            out.print("{");
            out.print("\"ok\":true,");
            out.print("\"match\":" + match + ",");
            out.print("\"score\":" + scorePct + ",");
            out.print("\"contact\":\"" + echapper(contact) + "\",");
            out.print("\"message\":\"" + echapper(message) + "\"");
            out.print("}");
        } catch (Exception e) {
            resp.setStatus(500);
            try (PrintWriter out = resp.getWriter()) {
                out.print("{\"ok\":false,\"erreur\":\"" + echapper(e.getMessage()) + "\"}");
            }
        }
    }

    private String labelsInterets(User u) {
        StringBuilder sb = new StringBuilder();
        if (u.getInterestLabels() != null) {
            for (String lab : u.getInterestLabels()) {
                if (sb.length() > 0) sb.append(", ");
                sb.append(new Interest(0, lab).getLabelAffiche());
            }
        }
        return sb.toString();
    }

    private void sauverFiltres(HttpServletRequest req) {
        HttpSession session = req.getSession();
        session.setAttribute(FILTRE_AGE_MIN, parseInt(req.getParameter("filtreAgeMin"), 18));
        session.setAttribute(FILTRE_AGE_MAX, parseInt(req.getParameter("filtreAgeMax"), 99));
        session.setAttribute(FILTRE_DISTANCE, parseInt(req.getParameter("filtreDistanceKm"), 200));
        String tri = req.getParameter("filtreTri");
        if (tri == null || tri.isEmpty()) {
            tri = MatchingService.TRI_SCORE;
        }
        session.setAttribute(FILTRE_TRI, tri);
    }

    private void initialiserFiltresSession(HttpServletRequest req) {
        HttpSession session = req.getSession();
        if (session.getAttribute(FILTRE_AGE_MIN) == null) {
            session.setAttribute(FILTRE_AGE_MIN, 18);
            session.setAttribute(FILTRE_AGE_MAX, 45);
            session.setAttribute(FILTRE_DISTANCE, 200);
            session.setAttribute(FILTRE_TRI, MatchingService.TRI_SCORE);
        }
    }

    private String getTriSession(HttpServletRequest req) {
        Object o = req.getSession().getAttribute(FILTRE_TRI);
        if (o instanceof String) {
            return (String) o;
        }
        return MatchingService.TRI_SCORE;
    }

    private int parseInt(String val, int defaut) {
        try {
            return Integer.parseInt(val);
        } catch (Exception e) {
            return defaut;
        }
    }

    private int getFiltreSession(HttpServletRequest req, String cle, int defaut) {
        Object o = req.getSession().getAttribute(cle);
        if (o instanceof Integer) {
            return (Integer) o;
        }
        return defaut;
    }

    private String echapper(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\n", " ").replace("\r", "");
    }

    private Integer getUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return null;
        return (Integer) s.getAttribute("userId");
    }
}
