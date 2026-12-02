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

public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("retourUrl", req.getContextPath() + "/");
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String motDePasse = req.getParameter("motDePasse");
        String nom = req.getParameter("nom");

        try {
            if (userDAO.findByEmail(email) != null) {
                req.setAttribute("erreur", "Cet email est déjà utilisé.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            User u = new User();
            u.setEmail(email);
            u.setMotDePasse(motDePasse);
            u.setNom(nom);
            userDAO.insert(u);

            HttpSession session = req.getSession(true);
            session.setAttribute("userId", u.getId());
            session.setAttribute("userNom", u.getNom());

            resp.sendRedirect(req.getContextPath() + "/profile");
        } catch (Exception e) {
            req.setAttribute("erreur", MessageErreur.depuisException(e));
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }
}
