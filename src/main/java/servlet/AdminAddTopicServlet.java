package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import dao.AdminAddTopicDAO;
import bean.StudentBean;

@WebServlet("/AddTopicServlet")
@SuppressWarnings("serial")
public class AdminAddTopicServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Get form data
        int semester = Integer.parseInt(request.getParameter("semester"));
        String branch = request.getParameter("branch");
        String subtopic = request.getParameter("sub_topic");
        String topicName = request.getParameter("topic_name");

        // Create topic object
        StudentBean topic = new StudentBean();
        topic.setSemester(semester);
        topic.setBranch(branch);
        topic.setSubTopic(subtopic);
        topic.setTopicName(topicName);

        // Insert into DB
        int topicId = AdminAddTopicDAO.insertTopic(topic);

        // Redirect to add_questions.jsp with topicId
        response.sendRedirect("a_question.jsp?topicId=" + topicId);
    }
}
