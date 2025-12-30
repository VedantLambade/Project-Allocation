package dao;

import java.sql.*;
import java.util.Map;
import db.DBConnection;

public class SubmitQuizDAO {

    // 🔹 NEW: Check if student already attempted ANY test
    public static boolean hasStudentAttempted(int studentId) {
        boolean attempted = false;
        String sql = "SELECT 1 FROM student_score WHERE student_id = ?";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) attempted = true; // If student has ANY record in student_score

        } catch (Exception e) {
            e.printStackTrace();
        }

        return attempted;
    }

    // OLD: Check if student attempted the SAME topic (keep this if needed elsewhere)
    public static boolean hasStudentAttempted(int studentId, int topicId) {
        boolean attempted = false;
        String sql = "SELECT 1 FROM student_score WHERE student_id = ? AND topic_id = ?";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);
            ps.setInt(2, topicId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) attempted = true;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return attempted;
    }

    // Calculate score using question_id directly
    public static int calculateScore(Map<Integer, String> studentAnswers) {
        int score = 0;

        String sql = "SELECT question_id, correct_option FROM questions WHERE question_id = ?";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql)) {

            for (Map.Entry<Integer, String> entry : studentAnswers.entrySet()) {
                int qid = entry.getKey();
                String selectedOption = entry.getValue();

                ps.setInt(1, qid);
                ResultSet rs = ps.executeQuery();

                if (rs.next()) {
                    String correct = rs.getString("correct_option");
                    if (selectedOption != null && selectedOption.equalsIgnoreCase(correct)) {
                        score++;
                    }
                }

                rs.close(); // Important: Close before next iteration
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return score;
    }

    // Store score in DB
    public static void storeScore(int studentId, int topicId, int score, int totalQuestions) {
        String sql = "INSERT INTO student_score (score_id, student_id, topic_id, score, total_questions, attempted_on) " +
                "VALUES (score_seq.NEXTVAL, ?, ?, ?, ?, CURRENT_TIMESTAMP)";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);
            ps.setInt(2, topicId);
            ps.setInt(3, score);
            ps.setInt(4, totalQuestions);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
