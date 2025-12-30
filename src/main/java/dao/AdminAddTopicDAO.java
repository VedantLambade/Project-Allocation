package dao;

import java.sql.*;
import db.DBConnection;
import bean.StudentBean;

public class AdminAddTopicDAO {

    public static int insertTopic(StudentBean topic) {
        int topicId = -1;

        String getNextValSQL = "SELECT topic_seq.NEXTVAL FROM dual";
        String insertSQL = "INSERT INTO topics (topic_id, topic_name, branch, semester, sub_topic) VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getCon()) {

            // Step 1: Get next value from sequence
            PreparedStatement getSeq = con.prepareStatement(getNextValSQL);
            ResultSet rs = getSeq.executeQuery();

            if (rs.next()) {
                topicId = rs.getInt(1);
            }

            // Step 2: Insert topic using that topicId
            PreparedStatement ps = con.prepareStatement(insertSQL);
            ps.setInt(1, topicId);
            ps.setString(2, topic.getTopicName());
            ps.setString(3, topic.getBranch());
            ps.setInt(4, topic.getSemester());
            ps.setString(5, topic.getSubTopic());

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return topicId;
    }
}
