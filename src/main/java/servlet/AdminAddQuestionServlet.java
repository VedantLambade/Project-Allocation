package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import dao.AdminAddQuestionDAO;
import bean.StudentBean;

@SuppressWarnings("serial")
@WebServlet("/AddQuestionServlet")
public class AdminAddQuestionServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            int topicId = Integer.parseInt(request.getParameter("topicId"));
            String questionText = request.getParameter("question_text");
            String optionA = request.getParameter("option_a");
            String optionB = request.getParameter("option_b");
            String optionC = request.getParameter("option_c");
            String optionD = request.getParameter("option_d");
            String correctOption = request.getParameter("correct_option");

            StudentBean question = new StudentBean();
            question.setTopicId(topicId);
            question.setQuestionText(questionText);
            question.setOptionA(optionA);
            question.setOptionB(optionB);
            question.setOptionC(optionC);
            question.setOptionD(optionD);
            question.setCorrectOption(correctOption);

            boolean inserted = AdminAddQuestionDAO.insertQuestion(question);

            String action = request.getParameter("action");

            if ("next".equals(action)) {
                response.sendRedirect("a_question.jsp?topicId=" + topicId);
            } else if ("dashboard".equals(action)) {
                response.sendRedirect("a_dashboard.jsp"); 
            } else {
                response.sendRedirect("a_question.jsp?topicId=" + topicId + "&error=invalidAction");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("a_question.jsp?error=exception");
        }
    }
}
