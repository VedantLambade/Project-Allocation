package servlet;

import bean.StudentBean;
import dao.AdminProjectDAO; // Your DAO for saving project
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/AdminProjectServlet")
public class AdminProjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1️⃣ Get session and check if admin is logged in
        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("admin") == null) {
            response.sendRedirect("a_login.jsp"); // redirect to login if not logged in
            return;
        }

        // 2️⃣ Get adminId from session (from StudentBean)
        StudentBean admin = (StudentBean) session.getAttribute("admin");
        int adminId = admin.getAdminId(); // make sure getAdminId() exists

        // 3️⃣ Get form parameters
        String title = request.getParameter("projectTitle");
        String description = request.getParameter("projectDescription");
        String subTopic = request.getParameter("subTopic");
        String semesterStr = request.getParameter("semester");
        String department = request.getParameter("department");

        int semester = 0;
        try {
            semester = Integer.parseInt(semesterStr);
        } catch(NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("error", "Invalid semester value");
            RequestDispatcher rd = request.getRequestDispatcher("add_project.jsp");
            rd.forward(request, response);
            return;
        }

        // 4️⃣ Create project object
        StudentBean project = new StudentBean();
        project.setProjectTitle(title);
        project.setProjectDescription(description);
        project.setSubTopic(subTopic);
        project.setSemester(semester);
        project.setAdminId(adminId);
        project.setDepartment(department);// link project to admin

        // 5️⃣ Save project using DAO
        AdminProjectDAO dao = new AdminProjectDAO();
        boolean success = dao.addProject(project, adminId);

        // 6️⃣ Redirect or show message
        if(success) {
            response.sendRedirect("a_dashboard.jsp?msg=Project added successfully");
        } else {
            request.setAttribute("error", "Failed to add project");
            RequestDispatcher rd = request.getRequestDispatcher("a_project.jsp");
            rd.forward(request, response);
        }
    }
}
