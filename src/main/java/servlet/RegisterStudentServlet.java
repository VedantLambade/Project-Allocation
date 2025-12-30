package servlet;

import bean.StudentBean;
import dao.RegisterStudentDAO;

import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/RegisterStudentServlet")
public class RegisterStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        // Get form data
        String fullName = req.getParameter("name");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        int semester = Integer.parseInt(req.getParameter("semester"));
        int academicYear = Integer.parseInt(req.getParameter("year"));
        String department = req.getParameter("department");
        String mobile = req.getParameter("mobile");
        String email = req.getParameter("email");
        String address = req.getParameter("address");

        // Bean setup
        StudentBean student = new StudentBean();
        student.setFullName(fullName);
        student.setUsername(username);
        student.setPassword(password);
        student.setSemester(semester);
        student.setAcademicYear(academicYear);
        student.setDepartment(department);
        student.setMobileNumber(mobile);
        student.setCollegeEmail(email);
        student.setAddress(address);

        // Call DAO
        RegisterStudentDAO dao = new RegisterStudentDAO();
        boolean registered = dao.registerStudent(student);

        if (registered) {
            res.sendRedirect("s_login.html");
        } else {
            req.setAttribute("error", "Registration failed. Try again!");
            RequestDispatcher rd = req.getRequestDispatcher("s_register.jsp");
            rd.forward(req, res);
        }
    }
}
