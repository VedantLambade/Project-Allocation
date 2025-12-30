package servlet;

import java.io.IOException;
import java.util.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.GroupAllocationDAO;
import bean.StudentBean;

@WebServlet("/GroupAllocationServlet")
public class GroupAllocationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        GroupAllocationDAO dao = new GroupAllocationDAO();

        try {
            String method = request.getParameter("method");

            if ("manual".equalsIgnoreCase(method)) {
                // Manual Allocation
                String projectIdParam = request.getParameter("projectId");
                String[] studentIds = request.getParameterValues("studentId");

                if (projectIdParam == null || projectIdParam.isEmpty() || 
                    studentIds == null || studentIds.length == 0) {
                    response.sendRedirect("allocateError.html");
                    return;
                }

                int projectId = Integer.parseInt(projectIdParam);
                List<Integer> ids = new ArrayList<>();
                for (String s : studentIds) {
                    try {
                        ids.add(Integer.parseInt(s));
                    } catch (NumberFormatException nfe) {
                        nfe.printStackTrace();
                        response.sendRedirect("allocateError.html");
                        return;
                    }
                }

                dao.manualAllocateStudents(projectId, ids);

            } else if ("auto".equalsIgnoreCase(method)) {
                // Auto Allocation
                String branch = request.getParameter("branch");
                String semesterParam = request.getParameter("semester");
                String subTopic = request.getParameter("subTopic");

                if (branch == null || semesterParam == null || subTopic == null ||
                    branch.isEmpty() || semesterParam.isEmpty() || subTopic.isEmpty()) {
                    response.sendRedirect("allocateError.html");
                    return;
                }

                int semester;
                try {
                    semester = Integer.parseInt(semesterParam);
                } catch (NumberFormatException nfe) {
                    nfe.printStackTrace();
                    response.sendRedirect("allocateError.html");
                    return;
                }

                int projectId = dao.getNextAvailableProjectId();
                if (projectId == 0) {
                    response.sendRedirect("allocateError.html");
                    return;
                }

                List<StudentBean> students = dao.getStudentsForAutoAllocation(branch, semester, subTopic);
                boolean success = dao.autoAllocateStudents(projectId, students);

                if (!success) {
                    response.sendRedirect("allocateError.html");
                    return;
                }

            } else {
                response.sendRedirect("allocateError.html");
                return;
            }

            // Success
            response.sendRedirect("allocateSuccess.html");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("allocateError.html");
        }
    }
}
