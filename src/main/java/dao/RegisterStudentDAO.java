package dao;

import java.sql.*;
import bean.StudentBean;
import db.DBConnection;

public class RegisterStudentDAO {

    public boolean registerStudent(StudentBean student) {
        boolean success = false;

        try (Connection con = DBConnection.getCon()) {
            String query = "INSERT INTO student_login (student_id, full_name, username, password, semester, academic_year, department, mobile_number, college_email, address, created_date, created_timestamp) " +
                           "VALUES (student_id_seq.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATE, SYSTIMESTAMP)";
            PreparedStatement ps = con.prepareStatement(query);

            ps.setString(1, student.getFullName());
            ps.setString(2, student.getUsername());
            ps.setString(3, student.getPassword());
            ps.setInt(4, student.getSemester());
            ps.setInt(5, student.getAcademicYear());
            ps.setString(6, student.getDepartment());
            ps.setString(7, student.getMobileNumber());
            ps.setString(8, student.getCollegeEmail());
            ps.setString(9, student.getAddress());

            int rows = ps.executeUpdate();
            success = rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }
}
