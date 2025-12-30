package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import db.DBConnection;

public class ForgotStudentDAO {

    public boolean checkStudentExists(String username) {
        boolean exists = false;

        try (Connection con = DBConnection.getCon()) {
            String query = "SELECT * FROM student_login WHERE username = ?";
            PreparedStatement ps = con.prepareStatement(query);
            ps.setString(1, username);

            ResultSet rs = ps.executeQuery();
            exists = rs.next();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return exists;
    }

    public boolean updatePassword(String username, String newPassword) {
        boolean success = false;

        try (Connection con = DBConnection.getCon()) {
            String query = "UPDATE student_login SET password = ? WHERE username = ?";
            PreparedStatement ps = con.prepareStatement(query);
            ps.setString(1, newPassword);
            ps.setString(2, username);

            int rowsAffected = ps.executeUpdate();
            success = (rowsAffected > 0);
        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }
}
