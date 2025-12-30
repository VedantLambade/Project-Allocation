package dao;

import java.sql.*;
import bean.StudentBean;
import db.DBConnection;

public class LoginStudentDAO {

    public StudentBean authenticate(String username, String password) {
        StudentBean student = null;

        try (Connection con = DBConnection.getCon()) {
            String query = "SELECT * FROM student_login WHERE username = ? AND password = ?";
            PreparedStatement ps = con.prepareStatement(query);
            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                student = new StudentBean();
                student.setStudentId(rs.getInt("student_id"));
                student.setFullName(rs.getString("full_name"));
                student.setUsername(rs.getString("username"));
                student.setPassword(rs.getString("password"));
                student.setSemester(rs.getInt("semester"));
                student.setAcademicYear(rs.getInt("academic_year"));
                student.setDepartment(rs.getString("department"));
                student.setMobileNumber(rs.getString("mobile_number"));
                student.setCollegeEmail(rs.getString("college_email"));
                student.setAddress(rs.getString("address"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return student;
    }
}
