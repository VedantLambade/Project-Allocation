package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import bean.StudentBean;
import db.DBConnection;

public class AdminProjectDAO {

    public boolean addProject(StudentBean project, int adminId) {
        boolean success = false;
        String query = "INSERT INTO projects (project_id, project_title, project_description, sub_topic, semester, admin_id, department, status) " +
                       "VALUES (project_seq.NEXTVAL, ?, ?, ?, ?, ?, ?, 'Available')";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, project.getProjectTitle());
            ps.setString(2, project.getProjectDescription());
            ps.setString(3, project.getSubTopic());
            ps.setInt(4, project.getSemester());
            ps.setInt(5, adminId);
            ps.setString(6, project.getDepartment());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                success = true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return success;
    }
}
