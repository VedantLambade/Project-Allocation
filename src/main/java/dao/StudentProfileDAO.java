package dao;

import java.sql.*;
import bean.StudentBean;
import db.DBConnection;

public class StudentProfileDAO {

    // Fetch student details by ID
    public StudentBean getStudentById(int studentId) {
        StudentBean student = null;
        try (Connection con = DBConnection.getCon()) {
            String sql = "SELECT * FROM Student_Login WHERE STUDENT_ID = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, studentId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                student = new StudentBean();
                student.setStudentId(rs.getInt("STUDENT_ID"));
                student.setFullName(rs.getString("FULL_NAME"));
                student.setSemester(rs.getInt("SEMESTER"));
                student.setAcademicYear(rs.getInt("ACADEMIC_YEAR"));
                student.setDepartment(rs.getString("DEPARTMENT"));
                student.setMobileNumber(rs.getString("MOBILE_NUMBER"));
                student.setCollegeEmail(rs.getString("COLLEGE_EMAIL"));
                student.setAddress(rs.getString("ADDRESS"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return student;
    }

    // Update student details
    public boolean updateStudent(StudentBean student) {
        boolean updated = false;
        try (Connection con = DBConnection.getCon()) {
            String sql = "UPDATE Student_Login SET FULL_NAME=?, SEMESTER=?, ACADEMIC_YEAR=?, DEPARTMENT=?, MOBILE_NUMBER=?, COLLEGE_EMAIL=?, ADDRESS=? WHERE STUDENT_ID=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, student.getFullName());
            ps.setInt(2, student.getSemester());
            ps.setInt(3, student.getAcademicYear());
            ps.setString(4, student.getDepartment());
            ps.setString(5, student.getMobileNumber());
            ps.setString(6, student.getCollegeEmail());
            ps.setString(7, student.getAddress());
            ps.setInt(8, student.getStudentId());

            updated = ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return updated;
    }
}