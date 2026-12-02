package fr.rencontre.servlet;

import fr.rencontre.dao.InterestDAO;
import fr.rencontre.dao.UserDAO;
import fr.rencontre.model.User;
import fr.rencontre.util.MessageErreur;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
public class ProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final InterestDAO interestDAO = new InterestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = getUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        try {
            User user = userDAO.findById(userId);
            req.setAttribute("user", user);
            // recherche d'une photo de profil dans /uploads
            String uploads = req.getServletContext().getRealPath("/uploads/");
            java.io.File upDir = new java.io.File(uploads);
            String photoUrl = null;
            if (upDir.exists() && upDir.isDirectory()) {
                for (String ext : new String[]{".jpg", ".jpeg", ".png", ".gif"}) {
                    java.io.File f = new java.io.File(upDir, userId + ext);
                    if (f.exists()) { photoUrl = req.getContextPath() + "/uploads/" + f.getName(); break; }
                }
            }
            req.setAttribute("photoUrl", photoUrl);
            req.setAttribute("retourUrl", req.getContextPath() + "/swipe");
            req.getRequestDispatcher("/profile.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = getUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        try {
            User u = userDAO.findById(userId);
            u.setNom(req.getParameter("nom"));
            u.setAge(Integer.parseInt(req.getParameter("age")));
            u.setGenre(req.getParameter("genre"));
            u.setVille(req.getParameter("ville"));
            u.setCodePostal(req.getParameter("codePostal"));
            u.setContact(req.getParameter("contact"));
            u.setBio(req.getParameter("bio"));

            // gestion simple de la photo de profil (upload dans /uploads/{userId}.ext)
            Part photo = null;
            try { photo = req.getPart("photo"); } catch (Exception ignored) {}
            if (photo != null && photo.getSize() > 0) {
                String submitted = photo.getSubmittedFileName();
                String ext = "";
                if (submitted != null && submitted.contains(".")) {
                    ext = submitted.substring(submitted.lastIndexOf('.')).toLowerCase();
                }
                String uploads = req.getServletContext().getRealPath("/uploads/");
                java.io.File upDir = new java.io.File(uploads);
                if (!upDir.exists()) upDir.mkdirs();
                java.io.File out = new java.io.File(upDir, userId + ext);
                photo.write(out.getAbsolutePath());
            }

            userDAO.updateProfil(u);
            resp.sendRedirect(req.getContextPath() + "/matches");
        } catch (Exception e) {
            req.setAttribute("erreur", MessageErreur.depuisException(e));
            doGet(req, resp);
        }
    }

    private List<Integer> parseIds(String[] values) {
        List<Integer> ids = new ArrayList<>();
        if (values != null) {
            for (String v : values) {
                ids.add(Integer.parseInt(v));
            }
        }
        return ids;
    }

    private Integer getUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return null;
        return (Integer) s.getAttribute("userId");
    }
}
