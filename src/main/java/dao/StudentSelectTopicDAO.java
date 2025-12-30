package dao;

import java.sql.*;
import java.util.*;

import bean.StudentBean;
import db.DBConnection;
import jakarta.servlet.http.HttpServletRequest;

public class StudentSelectTopicDAO {

    public List<StudentBean> getQuestions(String semester, String branch, String topicName, HttpServletRequest request) {
        List<StudentBean> questionList = new ArrayList<>();

        try (Connection conn = DBConnection.getCon()) {
            // Step 1: Get topic_id from topic name
            String topicQuery = "SELECT topic_id FROM topics WHERE sub_topic = ? AND semester = ? AND branch = ?";
            PreparedStatement ps1 = conn.prepareStatement(topicQuery);
            ps1.setString(1, topicName);
            ps1.setString(2, semester);
            ps1.setString(3, branch);

            ResultSet rs1 = ps1.executeQuery();
            int topicId = -1;
            if (rs1.next()) {
                topicId = rs1.getInt("topic_id");
                request.setAttribute("topicId", topicId); // Make it available for later use
            } else {
                return questionList; // No topic found
            }

            // Step 2: Fetch questions using topic_id
            String questionQuery = "SELECT * FROM questions WHERE topic_id = ?";
            PreparedStatement ps2 = conn.prepareStatement(questionQuery);
            ps2.setInt(1, topicId);

            ResultSet rs2 = ps2.executeQuery();
            while (rs2.next()) {
                StudentBean sb = new StudentBean();
                sb.setQuestionId(rs2.getInt("question_id"));
                sb.setQuestionText(rs2.getString("question_text"));
                sb.setOptionA(rs2.getString("option_a"));
                sb.setOptionB(rs2.getString("option_b"));
                sb.setOptionC(rs2.getString("option_c"));
                sb.setOptionD(rs2.getString("option_d"));
                sb.setCorrectOption(rs2.getString("correct_option"));
                questionList.add(sb);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return questionList;
    }
}
