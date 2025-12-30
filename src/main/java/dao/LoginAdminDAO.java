package dao;

import java.sql.*;
import bean.StudentBean; // Reusing same bean
import db.DBConnection;

public class LoginAdminDAO {

    public StudentBean authenticate(String username, String password) {
        StudentBean admin = null;

        try (Connection con = DBConnection.getCon()) {
            String query = "SELECT * FROM admin_login WHERE username = ? AND password = ?";
            PreparedStatement ps = con.prepareStatement(query);
            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                admin = new StudentBean();
                admin.setAdminId(rs.getInt("admin_id"));
                admin.setFullName(rs.getString("full_name"));
                admin.setUsername(rs.getString("username"));
                admin.setPassword(rs.getString("password"));
                admin.setDesignation(rs.getString("designation"));
                admin.setDepartment(rs.getString("department"));
                admin.setMobileNumber(rs.getString("mobile_number"));
                admin.setInstitutionalEmail(rs.getString("institutional_email"));
                admin.setAddress(rs.getString("address"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return admin;
    }
}
