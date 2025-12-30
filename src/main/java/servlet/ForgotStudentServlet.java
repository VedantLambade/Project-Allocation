package servlet;

import dao.ForgotStudentDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/ForgotStudentServlet")
public class ForgotStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        ForgotStudentDAO dao = new ForgotStudentDAO();

        // Check if passwords match
        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("msg", "Passwords do not match!");
            request.getRequestDispatcher("s_forgotPass.jsp").forward(request, response);
            return;
        }

        // Check if student exists
        if (!dao.checkStudentExists(username)) {
            request.setAttribute("msg", "Student username not found!");
            request.getRequestDispatcher("s_forgotPass.jsp").forward(request, response);
            return;
        }

        // Try updating password
        boolean updated = dao.updatePassword(username, newPassword);

        if (updated) {
            request.setAttribute("msg", "Password updated successfully! Please login.");
            request.getRequestDispatcher("s_login.html").forward(request, response);
        } else {
            request.setAttribute("msg", "Password reset failed. Try again.");
            request.getRequestDispatcher("s_forgotPass.jsp").forward(request, response);
        }
    }
}
