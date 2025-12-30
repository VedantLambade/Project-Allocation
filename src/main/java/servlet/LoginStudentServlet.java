package servlet;

import dao.LoginStudentDAO;
import bean.StudentBean;

import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/StudentLoginServlet")
public class LoginStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        LoginStudentDAO dao = new LoginStudentDAO();
        StudentBean student = dao.authenticate(username, password);

        if (student != null) {
            HttpSession session = req.getSession();
            
            // Store full student object in session
            session.setAttribute("student", student);
            
            // Also store student_id directly for easier access
            session.setAttribute("studentId", student.getStudentId());
            System.out.println(student.getStudentId());

            res.sendRedirect("s_dashboard.jsp");
        } else {
            req.setAttribute("error", "Invalid username or password");
            RequestDispatcher rd = req.getRequestDispatcher("s_login.html");
            rd.forward(req, res);
        }
    }
}
