package servlet;

import dao.StudentProfileDAO;
import bean.StudentBean;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/UpdateStudentProfileServlet")
@SuppressWarnings("serial")
public class StudentProfileServlet extends HttpServlet {

    private StudentProfileDAO studentDAO = new StudentProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("student") == null) {
            response.sendRedirect("s_login.html");
            return;
        }

        // Get student from session
        StudentBean student = (StudentBean) session.getAttribute("student");
        int studentId = student.getStudentId();

        // Get fresh data from DB
        StudentBean freshStudentData = studentDAO.getStudentById(studentId);

        if (freshStudentData == null) {
            request.setAttribute("message", "Student details not found!");
        } else {
            session.setAttribute("student", freshStudentData); // update session
        }

        request.setAttribute("student", freshStudentData);

        RequestDispatcher rd = request.getRequestDispatcher("studentProfile.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("student") == null) {
            response.sendRedirect("s_login.html");
            return;
        }

        // Get session student
        StudentBean sessionStudent = (StudentBean) session.getAttribute("student");
        int studentId = sessionStudent.getStudentId();
        
        // Get the field name and value from the form
        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter(fieldName);
        
        // Validate input
        if (fieldValue == null || fieldValue.trim().isEmpty()) {
            request.setAttribute("error", "Error: " + fieldName + " cannot be empty!");
            RequestDispatcher rd = request.getRequestDispatcher("studentProfile.jsp");
            rd.forward(request, response);
            return;
        }

        // Get the current student data from database
        StudentBean currentStudent = studentDAO.getStudentById(studentId);
        if (currentStudent == null) {
            request.setAttribute("error", "Student not found in database!");
            RequestDispatcher rd = request.getRequestDispatcher("studentProfile.jsp");
            rd.forward(request, response);
            return;
        }

        // Create a new bean with ALL current values, then update only the changed field
        StudentBean updatedStudent = new StudentBean();
        updatedStudent.setStudentId(studentId);
        updatedStudent.setFullName(currentStudent.getFullName());
        updatedStudent.setSemester(currentStudent.getSemester());
        updatedStudent.setAcademicYear(currentStudent.getAcademicYear());
        updatedStudent.setDepartment(currentStudent.getDepartment());
        updatedStudent.setMobileNumber(currentStudent.getMobileNumber());
        updatedStudent.setCollegeEmail(currentStudent.getCollegeEmail());
        updatedStudent.setAddress(currentStudent.getAddress());
        
        // Update only the field that was changed
        switch (fieldName) {
            case "fullName":
                updatedStudent.setFullName(fieldValue);
                break;
            case "semester":
                updatedStudent.setSemester(Integer.parseInt(fieldValue));
                break;
            case "academicYear":
                updatedStudent.setAcademicYear(Integer.parseInt(fieldValue));
                break;
            case "department":
                updatedStudent.setDepartment(fieldValue);
                break;
            case "mobileNumber":
                updatedStudent.setMobileNumber(fieldValue);
                break;
            case "collegeEmail":
                updatedStudent.setCollegeEmail(fieldValue);
                break;
            case "address":
                updatedStudent.setAddress(fieldValue);
                break;
        }

        boolean updated = studentDAO.updateStudent(updatedStudent);

        if (updated) {
            // Update session with the new data
            session.setAttribute("student", updatedStudent);
            request.setAttribute("message", fieldName + " updated successfully!");
        } else {
            request.setAttribute("error", "Error updating " + fieldName);
        }

        RequestDispatcher rd = request.getRequestDispatcher("studentProfile.jsp");
        rd.forward(request, response);
    }
}