package fr.rencontre.servlet;

import fr.rencontre.dao.UserDAO;
import fr.rencontre.model.User;
import fr.rencontre.util.MessageErreur;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("retourUrl", req.getContextPath() + "/");
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String motDePasse = req.getParameter("motDePasse");

        try {
            User user = userDAO.findByEmail(email);
            if (user != null && user.getMotDePasse().equals(motDePasse)) {
                HttpSession session = req.getSession(true);
                session.setAttribute("userId", user.getId());
                session.setAttribute("userNom", user.getNom());

                if (!user.isProfilComplete()) {
                    resp.sendRedirect(req.getContextPath() + "/profile");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/matches");
                }
                return;
            }
            req.setAttribute("erreur", "Email ou mot de passe incorrect.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("erreur", MessageErreur.depuisException(e));
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }
}
