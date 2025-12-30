package servlet;

import dao.StudentSelectTopicDAO;
import dao.SubmitQuizDAO;
import bean.StudentBean;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/StartAssessmentServlet")
public class StudentSelectTopicServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Integer studentId = (Integer) session.getAttribute("studentId");

        String semester = request.getParameter("semester");
        String branch = request.getParameter("branch");
        String topic = request.getParameter("topic");

        // ✅ If student already attempted ANY test → block
        if (studentId != null && SubmitQuizDAO.hasStudentAttempted(studentId)) {
            RequestDispatcher rd = request.getRequestDispatcher("alreadydone.jsp");
            rd.forward(request, response);
            return;
        }

        // ✅ Otherwise fetch questions
        StudentSelectTopicDAO dao = new StudentSelectTopicDAO();
        List<StudentBean> questionList = dao.getQuestions(semester, branch, topic, request);

        request.setAttribute("questions", questionList);
        request.setAttribute("semester", semester);
        request.setAttribute("branch", branch);
        request.setAttribute("topic", topic);

        RequestDispatcher rd = request.getRequestDispatcher("s_quiz.jsp");
        rd.forward(request, response);
    }
}
