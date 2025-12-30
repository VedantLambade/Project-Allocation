package dao;

import java.sql.*;
import bean.StudentBean;
import db.DBConnection;

public class RegisterAdminDAO {

    public boolean registerAdmin(StudentBean admin) {
        boolean success = false;

        try (Connection con = DBConnection.getCon()) {
            String query = "INSERT INTO admin_login (admin_id, full_name, username, password, designation, department, mobile_number, institutional_email, address, created_date, created_timestamp) " +
                           "VALUES (admin_seq.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATE, SYSTIMESTAMP)";
            PreparedStatement ps = con.prepareStatement(query);

            ps.setString(1, admin.getFullName());
            ps.setString(2, admin.getUsername());
            ps.setString(3, admin.getPassword());
            ps.setString(4, admin.getDesignation());
            ps.setString(5, admin.getDepartment());
            ps.setString(6, admin.getMobileNumber());
            ps.setString(7, admin.getInstitutionalEmail());
            ps.setString(8, admin.getAddress());

            int rows = ps.executeUpdate();
            success = rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }
}
