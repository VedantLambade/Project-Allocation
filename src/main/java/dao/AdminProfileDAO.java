package dao;

import java.sql.*;
import bean.StudentBean;
import db.DBConnection;

public class AdminProfileDAO {

    // Fetch admin details by ID
    public StudentBean getAdminById(int adminId) {
        StudentBean admin = null;
        try (Connection con = DBConnection.getCon()) {
            String sql = "SELECT * FROM ADMIN_Login WHERE ADMIN_ID = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, adminId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                admin = new StudentBean();
                admin.setAdminId(rs.getInt("ADMIN_ID"));
                admin.setFullName(rs.getString("FULL_NAME"));
                admin.setDesignation(rs.getString("DESIGNATION"));
                admin.setDepartment(rs.getString("DEPARTMENT"));
                admin.setMobileNumber(rs.getString("MOBILE_NUMBER"));
                admin.setInstitutionalEmail(rs.getString("INSTITUTIONAL_EMAIL"));
                admin.setAddress(rs.getString("ADDRESS"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return admin;
    }

    // Update admin details
    public boolean updateAdmin(StudentBean admin) {
        boolean updated = false;
        try (Connection con = DBConnection.getCon()) {
            String sql = "UPDATE ADMIN_Login SET FULL_NAME=?, DESIGNATION=?, DEPARTMENT=?, MOBILE_NUMBER=?, INSTITUTIONAL_EMAIL=?, ADDRESS=? WHERE ADMIN_ID=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, admin.getFullName());
            ps.setString(2, admin.getDesignation());
            ps.setString(3, admin.getDepartment());
            ps.setString(4, admin.getMobileNumber());
            ps.setString(5, admin.getInstitutionalEmail());
            ps.setString(6, admin.getAddress());
            ps.setInt(7, admin.getAdminId());

            updated = ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return updated;
    }
}