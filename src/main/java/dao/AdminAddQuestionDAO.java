package dao;

import java.sql.*;
import db.DBConnection;
import bean.StudentBean;

public class AdminAddQuestionDAO {

    public static boolean insertQuestion(StudentBean question) {
        boolean status = false;

        String getNextIdSQL = "SELECT question_seq.NEXTVAL FROM dual";
        String insertSQL = "INSERT INTO questions (question_id, topic_id, question_text, option_a, option_b, option_c, option_d, correct_option) "
                         + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getCon();
             PreparedStatement getSeq = con.prepareStatement(getNextIdSQL);
             ResultSet rs = getSeq.executeQuery()) {

            int questionId = -1;
            if (rs.next()) {
                questionId = rs.getInt(1);
            }

            PreparedStatement ps = con.prepareStatement(insertSQL);
            ps.setInt(1, questionId);
            ps.setInt(2, question.getTopicId());
            ps.setString(3, question.getQuestionText());
            ps.setString(4, question.getOptionA());
            ps.setString(5, question.getOptionB());
            ps.setString(6, question.getOptionC());
            ps.setString(7, question.getOptionD());
            ps.setString(8, question.getCorrectOption());

            int rows = ps.executeUpdate();
            status = rows > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return status;
    }
}
