package dao;

import java.sql.*;
import java.util.*;
import bean.StudentBean;
import db.DBConnection;

public class GroupAllocationDAO {

    // Fetch all students not yet allocated
    public List<StudentBean> getAllStudents() {
        List<StudentBean> list = new ArrayList<>();
        String sql = "SELECT s.STUDENT_ID, s.FULL_NAME, s.SEMESTER, s.DEPARTMENT, " +
                     "NVL(sc.SCORE, 0) AS SCORE, t.SUB_TOPIC " +
                     "FROM student_login s " +
                     "LEFT JOIN student_score sc ON s.STUDENT_ID = sc.STUDENT_ID " +
                     "LEFT JOIN topics t ON sc.TOPIC_ID = t.TOPIC_ID " +
                     "WHERE s.STUDENT_ID NOT IN (SELECT student_id FROM project_allocation) " +
                     "ORDER BY s.FULL_NAME";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                StudentBean s = new StudentBean();
                s.setStudentId(rs.getInt("STUDENT_ID"));
                s.setFullName(rs.getString("FULL_NAME"));
                s.setSemester(rs.getInt("SEMESTER"));
                s.setDepartment(rs.getString("DEPARTMENT"));
                s.setScore(rs.getInt("SCORE"));
                s.setSubTopic(rs.getString("SUB_TOPIC"));
                list.add(s);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Fetch available projects
    public List<StudentBean> getAllProjects() {
        List<StudentBean> list = new ArrayList<>();
        String sql = "SELECT * FROM projects WHERE status='Available'";
        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                StudentBean p = new StudentBean();
                p.setProjectId(rs.getInt("PROJECT_ID"));
                p.setProjectTitle(rs.getString("PROJECT_TITLE"));
                list.add(p);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 🔹 Get next available projectId automatically for auto allocation
    public int getNextAvailableProjectId() {
        int projectId = 0;
        String sql = "SELECT PROJECT_ID FROM projects WHERE status='Available' AND ROWNUM = 1";
        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                projectId = rs.getInt("PROJECT_ID");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return projectId;
    }

    // Get students for automatic allocation (limit to 4 max)
    public List<StudentBean> getStudentsForAutoAllocation(String branch, int semester, String subTopic) {
        List<StudentBean> list = new ArrayList<>();
        String sql = "SELECT * FROM ( " +
                     "  SELECT s.STUDENT_ID, s.FULL_NAME, s.SEMESTER, s.DEPARTMENT, NVL(sc.SCORE,0) AS SCORE, " +
                     "         ROW_NUMBER() OVER (ORDER BY NVL(sc.SCORE,0) DESC) AS rn " +
                     "  FROM student_login s " +
                     "  LEFT JOIN student_score sc ON s.STUDENT_ID = sc.STUDENT_ID " +
                     "  LEFT JOIN topics t ON sc.TOPIC_ID = t.TOPIC_ID " +
                     "  WHERE s.SEMESTER = ? " +
                     "    AND s.DEPARTMENT = ? " +
                     "    AND NVL(t.SUB_TOPIC,'NA') = ? " +
                     "    AND s.STUDENT_ID NOT IN (SELECT student_id FROM project_allocation) " +
                     ") WHERE rn <= 4";

        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, semester);
            ps.setString(2, branch);
            ps.setString(3, subTopic);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    StudentBean s = new StudentBean();
                    s.setStudentId(rs.getInt("STUDENT_ID"));
                    s.setFullName(rs.getString("FULL_NAME"));
                    s.setDepartment(rs.getString("DEPARTMENT"));
                    s.setSemester(rs.getInt("SEMESTER"));
                    s.setScore(rs.getInt("SCORE"));
                    list.add(s);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    // Insert group and return groupId
    public int insertGroup(int projectId) {
        int groupId = 0;
        String seqSql = "SELECT GROUP_SEQ.NEXTVAL FROM dual";
        String insertSql = "INSERT INTO groups (group_id, project_id, group_name, created_at) VALUES (?, ?, ?, SYSTIMESTAMP)";
        try (Connection con = DBConnection.getCon();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(seqSql)) {

            if (rs.next()) {
                groupId = rs.getInt(1);
            }

            try (PreparedStatement ps = con.prepareStatement(insertSql)) {
                ps.setInt(1, groupId);
                ps.setInt(2, projectId);
                ps.setString(3, "Group-" + groupId);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = con.prepareStatement("UPDATE projects SET status='Allocated' WHERE project_id=?")) {
                ps.setInt(1, projectId);
                ps.executeUpdate();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return groupId;
    }

    // Insert allocation for one student
    public void insertAllocation(int studentId, int projectId, int groupId) {
        String sql = "INSERT INTO project_allocation (allocation_id, student_id, project_id, allocated_at, group_id) " +
                     "VALUES (ASSIGN_SEQ.NEXTVAL, ?, ?, SYSTIMESTAMP, ?)";
        try (Connection con = DBConnection.getCon();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);
            ps.setInt(2, projectId);
            ps.setInt(3, groupId);
            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // Manual allocation
    public boolean manualAllocateStudents(int projectId, List<Integer> studentIds) {
        if (studentIds == null || studentIds.isEmpty()) return false;
        int groupId = insertGroup(projectId);
        for (Integer sid : studentIds) {
            insertAllocation(sid, projectId, groupId);
        }
        return true;
    }

    // Automatic allocation
    public boolean autoAllocateStudents(int projectId, List<StudentBean> students) {
        if (students == null || students.isEmpty()) {
            System.err.println("⚠️ No students found for auto allocation.");
            return false;
        }

        int groupId = insertGroup(projectId);
        for (StudentBean s : students) {
            try {
                insertAllocation(s.getStudentId(), projectId, groupId);
            } catch (Exception e) {
                e.printStackTrace();
                System.err.println("❌ Failed to allocate studentId=" + s.getStudentId());
                return false;
            }
        }
        return true;
    }
}
