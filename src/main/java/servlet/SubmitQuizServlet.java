package servlet;

import dao.SubmitQuizDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

@WebServlet("/SubmitQuizServlet")
@SuppressWarnings("serial")
public class SubmitQuizServlet extends HttpServlet {

    @SuppressWarnings("unused")
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false); // false to avoid creating new session

        Integer studentId = session.getAttribute("studentId") != null ? (Integer) session.getAttribute("studentId") : Integer.parseInt(request.getParameter("studentId"));

        Integer topicId = session.getAttribute("topicId") != null ? (Integer) session.getAttribute("topicId") : Integer.parseInt(request.getParameter("topicId"));

        if (studentId == null || topicId == null) {
            response.sendRedirect("s_login.html");
            return;
        }

        // Collect answers from form
        Map<Integer, String> studentAnswers = new HashMap<>();
        String[] questionIds = request.getParameterValues("questionIds");

        for (String qidStr : questionIds) {
            int qid = Integer.parseInt(qidStr);
            String selectedOption = request.getParameter("q" + qid);
            studentAnswers.put(qid, selectedOption);
        }

        // Score calculation now directly uses question IDs
        int score = SubmitQuizDAO.calculateScore(studentAnswers);
        int totalQuestions = questionIds.length;

        if (!SubmitQuizDAO.hasStudentAttempted(studentId, topicId)) {
            SubmitQuizDAO.storeScore(studentId, topicId, score, totalQuestions);
        }

        session.setAttribute("quizScore", score);
        session.setAttribute("totalQuestions", totalQuestions);

        response.sendRedirect("thankyou.jsp");
    }
}
