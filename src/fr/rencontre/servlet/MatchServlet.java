package fr.rencontre.servlet;

import fr.rencontre.dao.UserDAO;
import fr.rencontre.dao.SwipeDAO;
import fr.rencontre.dao.InterestDAO;
import fr.rencontre.model.User;
import fr.rencontre.service.MatchingService;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class MatchServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final MatchingService matchingService = new MatchingService();
    private final SwipeDAO swipeDAO = new SwipeDAO();
    private final InterestDAO interestDAO = new InterestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = getUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            User moi = userDAO.findById(userId);
            List<User> matchs = userDAO.findMutualMatches(userId);

            List<Map<String, Object>> liste = new ArrayList<>();
            for (User m : matchs) {
                Map<String, Object> item = new HashMap<>();
                item.put("user", m);
                item.put("score", matchingService.scoreEnPourcentage(moi, m));
                liste.add(item);
            }

            liste.sort(Comparator.comparingInt(
                    (Map<String, Object> item) -> (Integer) item.get("score")).reversed());

            req.setAttribute("matchs", liste);
            req.setAttribute("retourUrl", req.getContextPath() + "/swipe");
            // notifications : qui m'a like
            java.util.List<Integer> likers = swipeDAO.findLikesForUser(userId);
            java.util.List<fr.rencontre.model.User> notifs = new java.util.ArrayList<>();
            for (Integer uid : likers) {
                try { fr.rencontre.model.User u = userDAO.findById(uid); if (u != null) notifs.add(u); } catch (Exception ignore) {}
            }
            req.setAttribute("notifications", notifs);
            // photo de profil si deja telechargee
            String photoUrl = findPhotoUrl(req, userId);
            req.setAttribute("photoUrl", photoUrl);
            // toutes les categories d'interets pour le formulaire
            req.setAttribute("allInterests", interestDAO.findAll());
            req.setAttribute("user", moi);

            req.getRequestDispatcher("/match.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = getUserId(req);
        if (userId == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }
        try {
            // lecture des preferences et interets depuis le tableau de bord
            String[] genres = req.getParameterValues("genresPref");
            java.util.List<String> genresPref = genres != null ? java.util.Arrays.asList(genres) : new java.util.ArrayList<>();
            int ageMin = Integer.parseInt(req.getParameter("ageMinPref"));
            int ageMax = Integer.parseInt(req.getParameter("ageMaxPref"));
            String[] interests = req.getParameterValues("interests");
            String[] interestPrefs = req.getParameterValues("interestPrefs");
            userDAO.updatePreferences(userId, genresPref, ageMin, ageMax);
            userDAO.updateInterests(userId, parseIds(interests), parseIds(interestPrefs));
            resp.sendRedirect(req.getContextPath() + "/matches");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    private java.util.List<Integer> parseIds(String[] values) {
        java.util.List<Integer> ids = new java.util.ArrayList<>();
        if (values != null) for (String v : values) ids.add(Integer.parseInt(v));
        return ids;
    }

    private String findPhotoUrl(HttpServletRequest req, Integer userId) {
        if (userId == null) return null;
        String uploads = req.getServletContext().getRealPath("/uploads/");
        java.io.File upDir = new java.io.File(uploads);
        if (upDir.exists() && upDir.isDirectory()) {
            for (String ext : new String[]{".jpg", ".jpeg", ".png", ".gif"}) {
                java.io.File f = new java.io.File(upDir, userId + ext);
                if (f.exists()) {
                    return req.getContextPath() + "/uploads/" + f.getName();
                }
            }
        }
        return null;
    }

    private Integer getUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return null;
        return (Integer) s.getAttribute("userId");
    }
}
