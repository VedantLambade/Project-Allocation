package servlet;

import dao.ForgotAdminDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/ForgotAdminServlet")
public class ForgotAdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {

        String username = request.getParameter("username");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        ForgotAdminDAO dao = new ForgotAdminDAO();

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("msg", "Passwords do not match!");
            request.getRequestDispatcher("a_forgotPass.jsp").forward(request, response);
            return;
        }

        if (!dao.checkAdminExists(username)) {
            request.setAttribute("msg", "Admin username not found!");
            request.getRequestDispatcher("a_forgotPass.jsp").forward(request, response);
            return;
        }

        boolean updated = dao.updatePassword(username, newPassword);

        if (updated) {
            request.setAttribute("msg", "Password updated successfully! Please login.");
            request.getRequestDispatcher("a_login.html").forward(request, response);
        } else {
            request.setAttribute("msg", "Password reset failed. Try again.");
            request.getRequestDispatcher("a_forgotPass.jsp").forward(request, response);
        }
    }
}
