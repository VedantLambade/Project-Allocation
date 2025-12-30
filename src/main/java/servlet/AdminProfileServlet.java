package servlet;

import dao.AdminProfileDAO;
import bean.StudentBean;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/UpdateAdminProfileServlet")
@SuppressWarnings("serial")
public class AdminProfileServlet extends HttpServlet {

    private AdminProfileDAO adminDAO = new AdminProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            response.sendRedirect("a_login.html");
            return;
        }

        // Get admin from session
        StudentBean admin = (StudentBean) session.getAttribute("admin");
        int adminId = admin.getAdminId();

        // Get fresh data from DB
        StudentBean freshAdminData = adminDAO.getAdminById(adminId);

        if (freshAdminData == null) {
            request.setAttribute("message", "Admin details not found!");
        } else {
            session.setAttribute("admin", freshAdminData); // update session
        }

        request.setAttribute("admin", freshAdminData);

        RequestDispatcher rd = request.getRequestDispatcher("adminProfile.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            response.sendRedirect("a_login.html");
            return;
        }

        // Get session admin
        StudentBean sessionAdmin = (StudentBean) session.getAttribute("admin");
        int adminId = sessionAdmin.getAdminId();
        
        // Get the field name and value from the form
        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter(fieldName);
        
        // Validate input
        if (fieldValue == null || fieldValue.trim().isEmpty()) {
            request.setAttribute("error", "Error: " + fieldName + " cannot be empty!");
            RequestDispatcher rd = request.getRequestDispatcher("adminProfile.jsp");
            rd.forward(request, response);
            return;
        }

        // Get the current admin data from database
        StudentBean currentAdmin = adminDAO.getAdminById(adminId);
        if (currentAdmin == null) {
            request.setAttribute("error", "Admin not found in database!");
            RequestDispatcher rd = request.getRequestDispatcher("adminProfile.jsp");
            rd.forward(request, response);
            return;
        }

        // Create a new bean with ALL current values, then update only the changed field
        StudentBean updatedAdmin = new StudentBean();
        updatedAdmin.setAdminId(adminId);
        updatedAdmin.setFullName(currentAdmin.getFullName());
        updatedAdmin.setDesignation(currentAdmin.getDesignation());
        updatedAdmin.setDepartment(currentAdmin.getDepartment());
        updatedAdmin.setMobileNumber(currentAdmin.getMobileNumber());
        updatedAdmin.setInstitutionalEmail(currentAdmin.getInstitutionalEmail());
        updatedAdmin.setAddress(currentAdmin.getAddress());
        
        // Update only the field that was changed
        switch (fieldName) {
            case "fullName":
                updatedAdmin.setFullName(fieldValue);
                break;
            case "designation":
                updatedAdmin.setDesignation(fieldValue);
                break;
            case "department":
                updatedAdmin.setDepartment(fieldValue);
                break;
            case "mobileNumber":
                updatedAdmin.setMobileNumber(fieldValue);
                break;
            case "institutionalEmail":
                updatedAdmin.setInstitutionalEmail(fieldValue);
                break;
            case "address":
                updatedAdmin.setAddress(fieldValue);
                break;
        }

        boolean updated = adminDAO.updateAdmin(updatedAdmin);

        if (updated) {
            // Update session with the new data
            session.setAttribute("admin", updatedAdmin);
            request.setAttribute("message", fieldName + " updated successfully!");
        } else {
            request.setAttribute("error", "Error updating " + fieldName);
        }

        RequestDispatcher rd = request.getRequestDispatcher("adminProfile.jsp");
        rd.forward(request, response);
    }
}