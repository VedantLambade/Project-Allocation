package servlet;

import bean.StudentBean;
import dao.RegisterAdminDAO;

import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/RegisterAdminServlet")
public class RegisterAdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        // Get form data
        String fullName = req.getParameter("name");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String designation = req.getParameter("designation");
        String department = req.getParameter("department");
        String mobile = req.getParameter("mobile");
        String email = req.getParameter("email");
        String address = req.getParameter("address");

        // Bean setup
        StudentBean admin = new StudentBean();
        admin.setFullName(fullName);
        admin.setUsername(username);
        admin.setPassword(password);
        admin.setDesignation(designation);
        admin.setDepartment(department);
        admin.setMobileNumber(mobile);
        admin.setInstitutionalEmail(email);
        admin.setAddress(address);

        // Call DAO
        RegisterAdminDAO dao = new RegisterAdminDAO();
        boolean registered = dao.registerAdmin(admin);

        if (registered) {
            res.sendRedirect("a_login.html");
        } else {
            req.setAttribute("error", "Registration failed. Try again!");
            RequestDispatcher rd = req.getRequestDispatcher("a_register.jsp");
            rd.forward(req, res);
        }
    }
}
