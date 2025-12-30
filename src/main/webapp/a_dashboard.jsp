<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Database connection parameters - Update these with your actual credentials
    String url = "jdbc:oracle:thin:@localhost:1521:XE";
    String user = "project";
    String password = "abcd";
    
    // Initialize variables
    int totalQuestions = 0;
    int totalStudents = 0;
    double avgScore = 0.0;
    int totalTopics = 0;
    List<Map<String, String>> studentGroups = new ArrayList<>();
    List<Map<String, String>> quizQuestions = new ArrayList<>();
    List<Map<String, String>> studentPerformance = new ArrayList<>();
    List<Map<String, String>> allStudents = new ArrayList<>();
    
    // Get filter parameters
    String semesterFilter = request.getParameter("semesterFilter");
    String performanceFilter = request.getParameter("performanceFilter");
    String groupSearch = request.getParameter("groupSearch");
    String projectSearch = request.getParameter("projectSearch");
    
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    try {
        // Load Oracle JDBC Driver
        Class.forName("oracle.jdbc.driver.OracleDriver");
        
        // Establish connection
        conn = DriverManager.getConnection(url, user, password);
        stmt = conn.createStatement();
        
        // Get total questions count (from questions table)
        rs = stmt.executeQuery("SELECT COUNT(*) AS count FROM questions");
        if (rs.next()) {
            totalQuestions = rs.getInt("count");
        }
        
        // Get total students count
        rs = stmt.executeQuery("SELECT COUNT(*) AS count FROM student_login");
        if (rs.next()) {
            totalStudents = rs.getInt("count");
        }
        
        // Get average score
        rs = stmt.executeQuery("SELECT AVG(score) AS avg FROM student_score");
        if (rs.next()) {
            avgScore = rs.getDouble("avg");
        }
        
        // Get total topics count (distinct topic_id from questions table)
        rs = stmt.executeQuery("SELECT COUNT(DISTINCT topic_id) AS count FROM questions");
        if (rs.next()) {
            totalTopics = rs.getInt("count");
        }
        
        // Get student groups data with filtering - ENHANCED QUERY
        String groupsQuery = "SELECT g.group_id, g.group_name, COUNT(pa.student_id) as student_count, " +
                           "p.project_title, p.semester, p.status " +
                           "FROM groups g " +
                           "LEFT JOIN project_allocation pa ON g.group_id = pa.group_id " +
                           "LEFT JOIN projects p ON g.project_id = p.project_id ";
        
        boolean hasGroupWhere = false;
        
        // Add semester filter if provided
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            groupsQuery += " WHERE p.semester = '" + semesterFilter + "'";
            hasGroupWhere = true;
        }
        
        // Add group search filter if provided
        if (groupSearch != null && !groupSearch.isEmpty()) {
            if (hasGroupWhere) {
                groupsQuery += " AND (g.group_name LIKE '%" + groupSearch + "%' OR p.project_title LIKE '%" + groupSearch + "%')";
            } else {
                groupsQuery += " WHERE (g.group_name LIKE '%" + groupSearch + "%' OR p.project_title LIKE '%" + groupSearch + "%')";
                hasGroupWhere = true;
            }
        }
        
        // Fixed GROUP BY - include all non-aggregated columns
        groupsQuery += " GROUP BY g.group_id, g.group_name, p.project_title, p.semester, p.status " +
                      " ORDER BY g.group_id DESC";
        
        rs = stmt.executeQuery(groupsQuery);
        while (rs.next()) {
            Map<String, String> group = new HashMap<>();
            group.put("groupId", rs.getString("group_id"));
            group.put("groupName", rs.getString("group_name"));
            group.put("studentCount", rs.getString("student_count"));
            group.put("projectTitle", rs.getString("project_title"));
            group.put("semester", rs.getString("semester"));
            group.put("status", rs.getString("status"));
            
            // Get student names for this group - SIMPLE QUERY WITHOUT LISTAGG
            String studentNamesQuery = "SELECT s.full_name " +
                                     "FROM student_login s " +
                                     "JOIN project_allocation pa ON s.student_id = pa.student_id " +
                                     "WHERE pa.group_id = " + rs.getString("group_id");
            
            Statement stmt2 = conn.createStatement();
            ResultSet rs2 = stmt2.executeQuery(studentNamesQuery);
            
            StringBuilder studentNames = new StringBuilder();
            while (rs2.next()) {
                if (studentNames.length() > 0) {
                    studentNames.append(", ");
                }
                studentNames.append(rs2.getString("full_name"));
            }
            
            if (studentNames.length() == 0) {
                group.put("studentNames", "No students assigned");
            } else {
                group.put("studentNames", studentNames.toString());
            }
            
            rs2.close();
            stmt2.close();
            
            studentGroups.add(group);
        }
        
        // Get projects data (from projects table) with enhanced filtering
        String projectsQuery = "SELECT project_id, project_title, project_description, " +
                              "sub_topic, semester, status, created_at " +
                              "FROM projects ";
        
        boolean hasProjectWhere = false;
        
        // Add project search filter if provided
        if (projectSearch != null && !projectSearch.isEmpty()) {
            projectsQuery += " WHERE (project_title LIKE '%" + projectSearch + "%' OR sub_topic LIKE '%" + projectSearch + "%')";
            hasProjectWhere = true;
        }
        
        // Add semester filter for projects too if provided
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            if (hasProjectWhere) {
                projectsQuery += " AND semester = '" + semesterFilter + "'";
            } else {
                projectsQuery += " WHERE semester = '" + semesterFilter + "'";
                hasProjectWhere = true;
            }
        }
        
        projectsQuery += " ORDER BY created_at DESC";
        
        rs = stmt.executeQuery(projectsQuery);
        while (rs.next()) {
            Map<String, String> project = new HashMap<>();
            project.put("projectId", rs.getString("project_id"));
            project.put("projectTitle", rs.getString("project_title"));
            project.put("description", rs.getString("project_description"));
            project.put("subTopic", rs.getString("sub_topic"));
            project.put("semester", rs.getString("semester"));
            project.put("status", rs.getString("status"));
            project.put("createdAt", rs.getString("created_at"));
            quizQuestions.add(project);
        }
        
        // Get student performance data with filtering
        String performanceQuery = "SELECT s.student_id, s.full_name, ss.score, ss.total_questions, " +
                                "ss.topic_id, ROUND((ss.score/ss.total_questions)*100, 2) as percentage " +
                                "FROM student_score ss " +
                                "JOIN student_login s ON ss.student_id = s.student_id ";
        
        boolean hasPerformanceWhere = false;
        
        // Add performance filter if provided
        if (performanceFilter != null && !performanceFilter.isEmpty()) {
            performanceQuery += " WHERE ";
            hasPerformanceWhere = true;
            switch(performanceFilter) {
                case "high":
                    performanceQuery += "(ss.score/ss.total_questions)*100 >= 80";
                    break;
                case "medium":
                    performanceQuery += "(ss.score/ss.total_questions)*100 BETWEEN 50 AND 79";
                    break;
                case "low":
                    performanceQuery += "(ss.score/ss.total_questions)*100 < 50";
                    break;
            }
        }
        
        // Add semester filter to performance if provided
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            if (hasPerformanceWhere) {
                performanceQuery += " AND s.semester = '" + semesterFilter + "'";
            } else {
                performanceQuery += " WHERE s.semester = '" + semesterFilter + "'";
            }
        }
        
        performanceQuery += " ORDER BY percentage DESC";
        
        rs = stmt.executeQuery(performanceQuery);
        while (rs.next()) {
            Map<String, String> performance = new HashMap<>();
            performance.put("studentId", rs.getString("student_id"));
            performance.put("fullName", rs.getString("full_name"));
            performance.put("score", rs.getString("score"));
            performance.put("totalQuestions", rs.getString("total_questions"));
            performance.put("topicId", rs.getString("topic_id"));
            performance.put("percentage", rs.getString("percentage"));
            studentPerformance.add(performance);
        }
        
        // Get all students data
        String studentsQuery = "SELECT student_id, full_name, username, semester, department, college_email, created_date " +
                              "FROM student_login ";
        
        // Add semester filter to students if provided
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            studentsQuery += " WHERE semester = '" + semesterFilter + "' ";
        }
        
        studentsQuery += "ORDER BY created_date DESC";
        
        rs = stmt.executeQuery(studentsQuery);
        while (rs.next()) {
            Map<String, String> student = new HashMap<>();
            student.put("studentId", rs.getString("student_id"));
            student.put("fullName", rs.getString("full_name"));
            student.put("username", rs.getString("username"));
            student.put("semester", rs.getString("semester"));
            student.put("department", rs.getString("department"));
            student.put("email", rs.getString("college_email"));
            student.put("registrationDate", rs.getString("created_date"));
            allStudents.add(student);
        }
        
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        // Close resources
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (stmt != null) stmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <style>
        :root {
            --primary: #667eea;
            --primary-light: rgba(102, 126, 234, 0.15);
            --primary-dark: #5a6fd8;
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            --secondary: #f093fb;
            --secondary-light: rgba(240, 147, 251, 0.1);
            --success: #4facfe;
            --warning: #f6d365;
            --danger: #f5576c;
            --text: #2d3748;
            --text-light: #718096;
            --border: #e2e8f0;
            --bg: #ffffff;
            --bg-light: #f7fafc;
            --sidebar-bg: #2d3748;
            --sidebar-text: #f7fafc;
            --sidebar-active: #667eea;
            --radius: 16px;
            --radius-sm: 10px;
            --shadow: 0 10px 25px rgba(0, 0, 0, 0.05), 0 5px 10px rgba(0, 0, 0, 0.1);
            --shadow-hover: 0 20px 40px rgba(0, 0, 0, 0.1), 0 10px 15px rgba(0, 0, 0, 0.1);
            --transition: all 0.4s cubic-bezier(0.25, 0.8, 0.25, 1);
            --transition-fast: all 0.2s ease;
            --glass: rgba(255, 255, 255, 0.95);
            --glass-border: rgba(255, 255, 255, 0.2);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
        }

        body {
            background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
            color: var(--text);
            min-height: 100vh;
            display: flex;
            line-height: 1.7;
            overflow-x: hidden;
        }

        /* Glass morphism effect */
        .glass {
            background: var(--glass);
            backdrop-filter: blur(20px);
            border: 1px solid var(--glass-border);
        }

        /* Sidebar Styles */
        .sidebar {
            width: 300px;
            background: var(--sidebar-bg);
            color: var(--sidebar-text);
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            padding: 2rem 1.5rem;
            display: flex;
            flex-direction: column;
            transition: var(--transition);
            z-index: 1000;
            box-shadow: 10px 0 30px rgba(0, 0, 0, 0.2);
            border-right: 1px solid rgba(255, 255, 255, 0.1);
        }

        .sidebar-header {
            display: flex;
            align-items: center;
            margin-bottom: 3rem;
            padding-bottom: 1.5rem;
            border-bottom: 2px solid rgba(255, 255, 255, 0.1);
        }

        .sidebar-header .logo {
            font-size: 2.2rem;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-right: 1rem;
            transition: var(--transition);
        }

        .sidebar-header h2 {
            font-size: 1.5rem;
            font-weight: 700;
            letter-spacing: 0.5px;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .sidebar-menu {
            flex-grow: 1;
            overflow-y: auto;
            scrollbar-width: thin;
            scrollbar-color: var(--primary) transparent;
        }

        .sidebar-menu::-webkit-scrollbar {
            width: 6px;
        }

        .sidebar-menu::-webkit-scrollbar-thumb {
            background: var(--primary-gradient);
            border-radius: 3px;
        }

        .menu-item {
            display: flex;
            align-items: center;
            padding: 1rem 1.25rem;
            margin-bottom: 0.75rem;
            border-radius: var(--radius-sm);
            color: var(--sidebar-text);
            text-decoration: none;
            transition: var(--transition);
            position: relative;
            border: 1px solid transparent;
        }

        .menu-item i {
            width: 28px;
            margin-right: 1rem;
            font-size: 1.2rem;
            text-align: center;
            transition: var(--transition);
        }

        .menu-item:hover {
            background: rgba(255, 255, 255, 0.1);
            transform: translateX(8px);
            border-color: rgba(255, 255, 255, 0.2);
        }

        .menu-item:hover i {
            transform: scale(1.1);
            color: var(--primary);
        }

        .menu-item.active {
            background: var(--primary);
            color: white;
            font-weight: 600;
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
            transform: translateX(8px);
        }

        .menu-item.active:hover {
            background: var(--primary-dark);
            transform: translateX(8px) scale(1.02);
        }

        .menu-item.active i {
            color: white;
            transform: scale(1.1);
        }

        .menu-item.has-submenu::after {
            content: '\f078';
            font-family: 'Font Awesome 6 Free';
            font-weight: 900;
            font-size: 0.8rem;
            margin-left: auto;
            transition: var(--transition);
        }

        .menu-item.has-submenu.active::after {
            content: '\f077';
            color: white;
        }

        .submenu {
            padding-left: 1rem;
            margin-top: 0.5rem;
            display: none;
            border-left: 2px solid rgba(255, 255, 255, 0.1);
        }

        .submenu.active {
            display: block;
            animation: slideDown 0.3s ease-out;
        }

        .submenu-item {
            display: block;
            padding: 0.75rem 1rem;
            margin-bottom: 0.5rem;
            border-radius: var(--radius-sm);
            color: var(--sidebar-text);
            text-decoration: none;
            font-size: 0.9rem;
            transition: var(--transition);
            opacity: 0.8;
            position: relative;
        }

        .submenu-item:hover {
            background: rgba(255, 255, 255, 0.05);
            opacity: 1;
            transform: translateX(5px);
            color: var(--primary);
        }

        .submenu-item.active {
            color: var(--primary);
            opacity: 1;
            font-weight: 500;
        }

        .submenu-item.active::before {
            content: '';
            position: absolute;
            left: -0.5rem;
            top: 50%;
            transform: translateY(-50%);
            width: 4px;
            height: 60%;
            background: var(--primary);
            border-radius: 2px;
        }

        .sidebar-footer {
            padding-top: 1.5rem;
            border-top: 2px solid rgba(255, 255, 255, 0.1);
        }

        .user-profile {
            display: flex;
            align-items: center;
            padding: 1rem;
            border-radius: var(--radius-sm);
            transition: var(--transition);
            cursor: pointer;
            border: 1px solid transparent;
        }

        .user-profile:hover {
            background: rgba(255, 255, 255, 0.1);
            border-color: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }

        .user-avatar {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            background: var(--primary-gradient);
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 1rem;
            font-weight: 700;
            color: white;
            flex-shrink: 0;
            font-size: 1.1rem;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
        }

        .user-info {
            flex-grow: 1;
            min-width: 0;
        }

        .user-name {
            font-size: 1rem;
            font-weight: 600;
            margin-bottom: 0.2rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .user-role {
            font-size: 0.8rem;
            opacity: 0.8;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .logout-btn {
            background: none;
            border: none;
            color: var(--sidebar-text);
            font-size: 1.2rem;
            cursor: pointer;
            opacity: 0.7;
            transition: var(--transition);
            flex-shrink: 0;
            padding: 0.5rem;
            border-radius: 50%;
        }

        .logout-btn:hover {
            opacity: 1;
            color: var(--danger);
            transform: scale(1.1);
            background: rgba(245, 87, 108, 0.1);
        }

        /* Main Content Styles */
        .main-content {
            flex-grow: 1;
            margin-left: 300px;
            padding: 2.5rem;
            transition: var(--transition);
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 3rem;
            flex-wrap: wrap;
            gap: 1.5rem;
        }

        .page-title {
            font-size: 2.2rem;
            font-weight: 800;
            color: var(--text);
            display: flex;
            align-items: center;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .page-title i {
            margin-right: 1rem;
            font-size: 1.8rem;
        }

        .search-bar {
            position: relative;
            width: 350px;
            min-width: 250px;
        }

        .search-bar input {
            width: 100%;
            padding: 1rem 1.5rem 1rem 3rem;
            border: 2px solid transparent;
            border-radius: var(--radius);
            font-size: 1rem;
            transition: var(--transition);
            background: var(--glass);
            box-shadow: var(--shadow);
            backdrop-filter: blur(10px);
        }

        .search-bar input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px var(--primary-light), var(--shadow);
            transform: translateY(-2px);
        }

        .search-bar i {
            position: absolute;
            left: 1.25rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-light);
            pointer-events: none;
            font-size: 1.1rem;
        }

        /* Stats Cards */
        .stats-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 2rem;
            margin-bottom: 3rem;
        }

        .stat-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 2rem;
            box-shadow: var(--shadow);
            transition: var(--transition);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.03) 0%, rgba(118, 75, 162, 0.03) 100%);
            z-index: 0;
        }

        .stat-card:hover {
            transform: translateY(-8px) scale(1.02);
            box-shadow: var(--shadow-hover);
        }

        .stat-card.secondary {
            border-left: 4px solid var(--secondary);
        }

        .stat-card.success {
            border-left: 4px solid var(--success);
        }

        .stat-card.warning {
            border-left: 4px solid var(--warning);
        }

        .stat-card.primary {
            border-left: 4px solid var(--primary);
        }

        .stat-icon {
            width: 70px;
            height: 70px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 1.5rem;
            font-size: 1.8rem;
            color: white;
            background: var(--primary-gradient);
            position: relative;
            z-index: 1;
            flex-shrink: 0;
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
        }

        .stat-card.secondary .stat-icon {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }

        .stat-card.success .stat-icon {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }

        .stat-card.warning .stat-icon {
            background: linear-gradient(135deg, #f6d365 0%, #fda085 100%);
        }

        .stat-info {
            position: relative;
            z-index: 1;
        }

        .stat-info h3 {
            font-size: 2rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: var(--text);
        }

        .stat-info p {
            color: var(--text-light);
            font-size: 1rem;
            font-weight: 500;
        }

        /* Table Styles */
        .table-container {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 2rem;
            box-shadow: var(--shadow);
            margin-bottom: 2.5rem;
            transition: var(--transition);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
        }

        .table-container:hover {
            box-shadow: var(--shadow-hover);
            transform: translateY(-5px);
        }

        .table-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 2px solid var(--border);
        }

        .table-title {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--text);
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .table-title i {
            font-size: 1.3rem;
            color: var(--primary);
        }

        .table-actions {
            display: flex;
            gap: 1rem;
            align-items: center;
        }

        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: var(--radius-sm);
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.75rem;
            font-size: 0.95rem;
            text-decoration: none;
        }

        .btn-primary {
            background: var(--primary-gradient);
            color: white;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.4);
        }

        .btn-secondary {
            background: var(--glass);
            color: var(--primary);
            border: 2px solid var(--primary);
            backdrop-filter: blur(10px);
        }

        .btn-secondary:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
        }

        .table-responsive {
            overflow-x: auto;
            border-radius: var(--radius);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }

        th, td {
            padding: 1.25rem;
            text-align: left;
            border-bottom: 1px solid var(--border);
            transition: var(--transition);
        }

        th {
            background: var(--bg-light);
            color: var(--text-light);
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.85rem;
            letter-spacing: 0.5px;
            position: sticky;
            top: 0;
            backdrop-filter: blur(10px);
        }

        tr {
            transition: var(--transition);
        }

        tr:hover {
            background: var(--bg-light);
            transform: scale(1.01);
        }

        .status {
            display: inline-flex;
            align-items: center;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status::before {
            content: '';
            width: 8px;
            height: 8px;
            border-radius: 50%;
            margin-right: 0.5rem;
        }

        .status.active {
            background: rgba(79, 172, 254, 0.1);
            color: var(--success);
        }

        .status.active::before {
            background: var(--success);
        }

        .status.inactive {
            background: rgba(245, 87, 108, 0.1);
            color: var(--danger);
        }

        .status.inactive::before {
            background: var(--danger);
        }

        .status.pending {
            background: rgba(246, 211, 101, 0.1);
            color: #e67e22;
        }

        .status.pending::before {
            background: #e67e22;
        }

        .progress-bar-container {
            background: var(--bg-light);
            border-radius: 10px;
            height: 10px;
            width: 100%;
            overflow: hidden;
        }

        .progress-bar-fill {
            height: 100%;
            border-radius: 10px;
            transition: width 0.8s ease;
        }

        /* Student Names Styles */
        .student-names {
            max-width: 300px;
            font-size: 0.9rem;
            color: var(--text-light);
            line-height: 1.5;
        }

        .student-names:hover {
            color: var(--text);
        }

        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 3rem;
        }

        .action-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 2rem;
            box-shadow: var(--shadow);
            transition: var(--transition);
            text-align: center;
            cursor: pointer;
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
        }

        .action-card:hover {
            transform: translateY(-8px) scale(1.05);
            box-shadow: var(--shadow-hover);
        }

        .action-card i {
            font-size: 2.5rem;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 1rem;
            transition: var(--transition);
        }

        .action-card:hover i {
            transform: scale(1.2);
        }

        .action-card h3 {
            font-size: 1.2rem;
            margin-bottom: 0.75rem;
            color: var(--text);
            font-weight: 600;
        }

        .action-card p {
            color: var(--text-light);
            font-size: 0.9rem;
            line-height: 1.6;
        }

        /* Enhanced Filter Section */
        .filter-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-bottom: 1.5rem;
            background: var(--glass);
            padding: 1.5rem;
            border-radius: var(--radius);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
            box-shadow: var(--shadow);
        }

        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }

        .filter-label {
            font-size: 0.9rem;
            color: var(--text);
            font-weight: 600;
            white-space: nowrap;
        }

        .filter-select, .filter-input {
            padding: 0.75rem 1rem;
            border: 2px solid var(--border);
            border-radius: var(--radius-sm);
            background: var(--bg);
            color: var(--text);
            font-size: 0.9rem;
            transition: var(--transition);
            width: 100%;
        }

        .filter-select:focus, .filter-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px var(--primary-light);
        }

        .filter-actions {
            display: flex;
            gap: 1rem;
            align-items: end;
        }

        /* Responsive Adjustments */
        @media (max-width: 1200px) {
            .sidebar {
                width: 280px;
                padding: 1.5rem;
            }
            
            .main-content {
                margin-left: 280px;
            }
        }

        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
            }
            
            .sidebar.active {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .menu-toggle {
                display: block;
            }
            
            .stats-container {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 768px) {
            .stats-container {
                grid-template-columns: 1fr;
            }
            
            .header {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .search-bar {
                width: 100%;
            }
            
            .quick-actions {
                grid-template-columns: 1fr;
            }
            
            .student-names {
                max-width: 200px;
                font-size: 0.85rem;
            }
            
            .filter-section {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 576px) {
            .main-content {
                padding: 1.5rem 1rem;
            }
            
            .student-names {
                max-width: 150px;
            }
        }

        /* Animations */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @keyframes slideIn {
            from { opacity: 0; transform: translateX(-30px); }
            to { opacity: 1; transform: translateX(0); }
        }

        .menu-toggle {
            display: none;
            background: none;
            border: none;
            font-size: 1.5rem;
            color: var(--text);
            cursor: pointer;
            margin-right: 1rem;
            padding: 0.5rem;
            border-radius: var(--radius-sm);
            transition: var(--transition);
        }

        .menu-toggle:hover {
            background: var(--primary-light);
            color: var(--primary);
        }

        @media (max-width: 992px) {
            .menu-toggle {
                display: block;
            }
        }

        /* Floating elements */
        .floating {
            animation: float 6s ease-in-out infinite;
        }

        @keyframes float {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
        }

        /* Loading animation */
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid rgba(255,255,255,.3);
            border-radius: 50%;
            border-top-color: #fff;
            animation: spin 1s ease-in-out infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="sidebar-header">
            <div class="logo">
                <i class="fas fa-graduation-cap floating"></i>
            </div>
            <h2>QuizMaster</h2>
        </div>
        <nav class="sidebar-menu">
    <a href="a_dashboard.jsp" class="menu-item active">
        <i class="fas fa-tachometer-alt"></i> <span>Dashboard</span>
    </a>

    <a href="adminProfile.jsp" class="menu-item">
        <i class="fas fa-user"></i> <span>View Profile</span>
    </a>

    <a href="a_project.jsp" class="menu-item">
        <i class="fas fa-plus-circle"></i> <span>Add Project</span>
    </a>

    <a href="a_addTopic.html" class="menu-item">
        <i class="fas fa-question-circle"></i> <span>Add Topics & Questions</span>
    </a>

    <!-- Student Groups (same page, unchanged) -->
    

    <a href="allocateProjects.jsp" class="menu-item">
        <i class="fas fa-tasks"></i> <span>Allocate Projects</span>
    </a>
</nav>
        <div class="sidebar-footer">
            <div class="user-profile">
                <div class="user-avatar">AD</div>
                <div class="user-info">
                    <div class="user-name">Admin User</div>
                    <div class="user-role">Administrator</div>
                </div>
         <button class="logout-btn" onclick="location.href='<%=request.getContextPath()%>/adminLogout'">
           <i class="fas fa-sign-out-alt"></i>
         </button>
            </div>
        </div>
    </aside>

    <!-- Main Content -->
    <main class="main-content">
        <div class="header">
            <button class="menu-toggle"><i class="fas fa-bars"></i></button>
            <h1 class="page-title"><i class="fas fa-tachometer-alt"></i> Dashboard Overview</h1>
            <div class="search-bar">
                <i class="fas fa-search"></i>
                <input type="text" placeholder="Search students, projects..." id="searchInput">
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-container">
            <div class="stat-card primary">
                <div class="stat-icon"><i class="fas fa-book"></i></div>
                <div class="stat-info">
                    <h3><%= totalQuestions %></h3>
                    <p>Total Questions</p>
                </div>
            </div>
            <div class="stat-card secondary">
                <div class="stat-icon"><i class="fas fa-users"></i></div>
                <div class="stat-info">
                    <h3><%= totalStudents %></h3>
                    <p>Registered Students</p>
                </div>
            </div>
            <div class="stat-card success">
                <div class="stat-icon"><i class="fas fa-chart-line"></i></div>
                <div class="stat-info">
                    <h3><%= String.format("%.1f", avgScore) %>%</h3>
                    <p>Average Score</p>
                </div>
            </div>
            <div class="stat-card warning">
                <div class="stat-icon"><i class="fas fa-tags"></i></div>
                <div class="stat-info">
                    <h3><%= totalTopics %></h3>
                    <p>Topics Available</p>
                </div>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="quick-actions">
            <div class="action-card" onclick="location.href='a_project.jsp'">
                <i class="fas fa-plus-circle"></i>
                <h3>Add New Project</h3>
                <p>Create a new project assignment</p>
            </div>
            
            <div class="action-card" onclick="location.href='a_addTopic.html'">
                <i class="fas fa-plus-circle"></i>
                <h3>Add Topics & Questions</h3>
                <p>Add topics along with questions for semesters</p>
            </div>
            
            <div class="action-card" onclick="location.href='allocateProjects.jsp'">
                <i class="fas fa-tasks"></i>
                <h3>Allocate Projects</h3>
                <p>Assign projects to student groups</p>
            </div>
            <div class="action-card" onclick="location.href='adminProfile.jsp'">
                <i class="fas fa-user-cog"></i>
                <h3>Manage Profile</h3>
                <p>Update your admin profile</p>
            </div>
        </div>

        <!-- Student Groups Table -->
        <div class="table-container">
            <div class="table-header">
                <h2 class="table-title"><i class="fas fa-users"></i> Student Groups</h2>
            </div>
            
            <!-- Enhanced Filter Section for Groups -->
            <div class="filter-section" id="groupFilters" style="display: none;">
                <form method="get" action="a_dashboard.jsp" id="groupFilterForm">
                    <input type="hidden" name="performanceFilter" value="<%= performanceFilter != null ? performanceFilter : "" %>">
                    <input type="hidden" name="projectSearch" value="<%= projectSearch != null ? projectSearch : "" %>">
                    
                    <div class="filter-group">
                        <label class="filter-label">Filter by Semester:</label>
                        <select name="semesterFilter" class="filter-select">
                            <option value="">All Semesters</option>
                            <option value="1" <%= "1".equals(semesterFilter) ? "selected" : "" %>>Semester 1</option>
                            <option value="2" <%= "2".equals(semesterFilter) ? "selected" : "" %>>Semester 2</option>
                            <option value="3" <%= "3".equals(semesterFilter) ? "selected" : "" %>>Semester 3</option>
                            <option value="4" <%= "4".equals(semesterFilter) ? "selected" : "" %>>Semester 4</option>
                            <option value="5" <%= "5".equals(semesterFilter) ? "selected" : "" %>>Semester 5</option>
                            <option value="6" <%= "6".equals(semesterFilter) ? "selected" : "" %>>Semester 6</option>
                            <option value="7" <%= "7".equals(semesterFilter) ? "selected" : "" %>>Semester 7</option>
                            <option value="8" <%= "8".equals(semesterFilter) ? "selected" : "" %>>Semester 8</option>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Search Groups/Projects:</label>
                        <input type="text" name="groupSearch" class="filter-input" placeholder="Search group or project..." value="<%= groupSearch != null ? groupSearch : "" %>">
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Actions:</label>
                        <div class="filter-actions">
                                <button type="button" class="btn btn-secondary" onclick="clearGroupFilters()">
                                <i class="fas fa-times"></i> Clear
                            </button>
                        </div>
                    </div>
                </form>
            </div>
            
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Group Name</th>
                            <th>Project</th>
                            <th>Semester</th>
                            <th>Students</th>
                            <th>Student Names</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, String> group : studentGroups) { %>
                        <tr>
                            <td><strong><%= group.get("groupName") %></strong></td>
                            <td><%= group.get("projectTitle") != null ? group.get("projectTitle") : "Not assigned" %></td>
                            <td><span class="status <%= "Active".equals(group.get("status")) ? "active" : "inactive" %>"><%= group.get("semester") != null ? group.get("semester") : "N/A" %></span></td>
                            <td><strong><%= group.get("studentCount") %></strong></td>
                            <td>
                                <div class="student-names" title="<%= group.get("studentNames") != null ? group.get("studentNames") : "No students assigned" %>">
                                    <%= group.get("studentNames") != null ? group.get("studentNames") : "No students" %>
                                </div>
                            </td>
                            <td>
                                <span class="status <%= "Active".equals(group.get("status")) ? "active" : "inactive" %>">
                                    <%= group.get("status") != null ? group.get("status") : "Inactive" %>
                                </span>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Projects Table -->
        <div class="table-container">
            <div class="table-header">
                <h2 class="table-title"><i class="fas fa-project-diagram"></i> Projects</h2>
                <div class="table-actions">
                    <button class="btn btn-primary" onclick="location.href='a_project.jsp'">
                        <i class="fas fa-plus"></i> Add Project
                    </button>
                </div>
            </div>
            
            <!-- Enhanced Filter Section for Projects -->
            <div class="filter-section" id="projectFilters" style="display: none;">
                <form method="get" action="a_dashboard.jsp" id="projectFilterForm">
                    <input type="hidden" name="semesterFilter" value="<%= semesterFilter != null ? semesterFilter : "" %>">
                    <input type="hidden" name="performanceFilter" value="<%= performanceFilter != null ? performanceFilter : "" %>">
                    <input type="hidden" name="groupSearch" value="<%= groupSearch != null ? groupSearch : "" %>">
                    
                    <div class="filter-group">
                        <label class="filter-label">Search Projects:</label>
                        <input type="text" name="projectSearch" class="filter-input" placeholder="Search project title or subtopic..." value="<%= projectSearch != null ? projectSearch : "" %>">
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Filter by Semester:</label>
                        <select name="semesterFilter" class="filter-select">
                            <option value="">All Semesters</option>
                            <option value="1" <%= "1".equals(semesterFilter) ? "selected" : "" %>>Semester 1</option>
                            <option value="2" <%= "2".equals(semesterFilter) ? "selected" : "" %>>Semester 2</option>
                            <option value="3" <%= "3".equals(semesterFilter) ? "selected" : "" %>>Semester 3</option>
                            <option value="4" <%= "4".equals(semesterFilter) ? "selected" : "" %>>Semester 4</option>
                            <option value="5" <%= "5".equals(semesterFilter) ? "selected" : "" %>>Semester 5</option>
                            <option value="6" <%= "6".equals(semesterFilter) ? "selected" : "" %>>Semester 6</option>
                            <option value="7" <%= "7".equals(semesterFilter) ? "selected" : "" %>>Semester 7</option>
                            <option value="8" <%= "8".equals(semesterFilter) ? "selected" : "" %>>Semester 8</option>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Actions:</label>
                        <div class="filter-actions">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-search"></i> Apply Filters
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="clearProjectFilters()">
                                <i class="fas fa-times"></i> Clear
                            </button>
                        </div>
                    </div>
                </form>
            </div>
            
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Project Title</th>
                            <th>Subtopic</th>
                            <th>Semester</th>
                            <th>Status</th>
                            <th>Created</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, String> project : quizQuestions) { %>
                        <tr>
                            <td><strong><%= project.get("projectTitle") %></strong></td>
                            <td><%= project.get("subTopic") %></td>
                            <td><span class="status <%= "Active".equals(project.get("status")) ? "active" : "pending" %>"><%= project.get("semester") %></span></td>
                            <td>
                                <span class="status <%= "Active".equals(project.get("status")) ? "active" : "pending" %>">
                                    <%= project.get("status") != null ? project.get("status") : "Pending" %>
                                </span>
                            </td>
                            <td><%= project.get("createdAt") != null ? project.get("createdAt").substring(0, 10) : "N/A" %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Student Performance Table -->
        <div class="table-container">
            <div class="table-header">
                <h2 class="table-title"><i class="fas fa-chart-line"></i> Student Performance</h2>
                
            </div>
            
            <!-- Enhanced Filter Section for Performance -->
            <div class="filter-section" id="performanceFilters" style="display: none;">
                <form method="get" action="a_dashboard.jsp" id="performanceFilterForm">
                    <input type="hidden" name="semesterFilter" value="<%= semesterFilter != null ? semesterFilter : "" %>">
                    <input type="hidden" name="groupSearch" value="<%= groupSearch != null ? groupSearch : "" %>">
                    <input type="hidden" name="projectSearch" value="<%= projectSearch != null ? projectSearch : "" %>">
                    
                    <div class="filter-group">
                        <label class="filter-label">Filter by Semester:</label>
                        <select name="semesterFilter" class="filter-select">
                            <option value="">All Semesters</option>
                            <option value="1" <%= "1".equals(semesterFilter) ? "selected" : "" %>>Semester 1</option>
                            <option value="2" <%= "2".equals(semesterFilter) ? "selected" : "" %>>Semester 2</option>
                            <option value="3" <%= "3".equals(semesterFilter) ? "selected" : "" %>>Semester 3</option>
                            <option value="4" <%= "4".equals(semesterFilter) ? "selected" : "" %>>Semester 4</option>
                            <option value="5" <%= "5".equals(semesterFilter) ? "selected" : "" %>>Semester 5</option>
                            <option value="6" <%= "6".equals(semesterFilter) ? "selected" : "" %>>Semester 6</option>
                            <option value="7" <%= "7".equals(semesterFilter) ? "selected" : "" %>>Semester 7</option>
                            <option value="8" <%= "8".equals(semesterFilter) ? "selected" : "" %>>Semester 8</option>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Filter by Performance:</label>
                        <select name="performanceFilter" class="filter-select">
                            <option value="">All Performance</option>
                            <option value="high" <%= "high".equals(performanceFilter) ? "selected" : "" %>>High (80%+)</option>
                            <option value="medium" <%= "medium".equals(performanceFilter) ? "selected" : "" %>>Medium (50-79%)</option>
                            <option value="low" <%= "low".equals(performanceFilter) ? "selected" : "" %>>Low (Below 50%)</option>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Actions:</label>
                        <div class="filter-actions">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-search"></i> Apply Filters
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="clearPerformanceFilters()">
                                <i class="fas fa-times"></i> Clear
                            </button>
                        </div>
                    </div>
                </form>
            </div>
            
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Student ID</th>
                            <th>Full Name</th>
                            <th>Score</th>
                            <th>Total Questions</th>
                            <th>Topic ID</th>
                            <th>Percentage</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, String> performance : studentPerformance) { %>
                        <tr>
                            <td><strong><%= performance.get("studentId") %></strong></td>
                            <td><%= performance.get("fullName") %></td>
                            <td><strong><%= performance.get("score") %></strong></td>
                            <td><%= performance.get("totalQuestions") %></td>
                            <td><span class="status active"><%= performance.get("topicId") %></span></td>
                            <td>
                                <div class="progress-bar-container">
                                    <div class="progress-bar-fill" style="width: <%= performance.get("percentage") %>%; background: 
                                        <%= Double.parseDouble(performance.get("percentage")) >= 80 ? "linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)" : 
                                           Double.parseDouble(performance.get("percentage")) >= 50 ? "linear-gradient(135deg, #f6d365 0%, #fda085 100%)" : "linear-gradient(135deg, #f093fb 0%, #f5576c 100%)" %>">
                                    </div>
                                </div>
                                <strong style="color: 
                                    <%= Double.parseDouble(performance.get("percentage")) >= 80 ? "var(--success)" : 
                                       Double.parseDouble(performance.get("percentage")) >= 50 ? "#e67e22" : "var(--danger)" %>">
                                    <%= performance.get("percentage") %>%
                                </strong>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        
        <!-- Students Table (Added) -->
        <div class="table-container">
            <div class="table-header">
                <h2 class="table-title"><i class="fas fa-user-graduate"></i> Students</h2>
            </div>
            
            <!-- Filter Section for Students -->
            <div class="filter-section" id="studentFilters" style="display: none;">
                <form method="get" action="a_dashboard.jsp" id="studentFilterForm">
                    <input type="hidden" name="performanceFilter" value="<%= performanceFilter != null ? performanceFilter : "" %>">
                    <input type="hidden" name="groupSearch" value="<%= groupSearch != null ? groupSearch : "" %>">
                    <input type="hidden" name="projectSearch" value="<%= projectSearch != null ? projectSearch : "" %>">
                    
                    <div class="filter-group">
                        <label class="filter-label">Filter by Semester:</label>
                        <select name="semesterFilter" class="filter-select">
                            <option value="">All Semesters</option>
                            <option value="1" <%= "1".equals(semesterFilter) ? "selected" : "" %>>Semester 1</option>
                            <option value="2" <%= "2".equals(semesterFilter) ? "selected" : "" %>>Semester 2</option>
                            <option value="3" <%= "3".equals(semesterFilter) ? "selected" : "" %>>Semester 3</option>
                            <option value="4" <%= "4".equals(semesterFilter) ? "selected" : "" %>>Semester 4</option>
                            <option value="5" <%= "5".equals(semesterFilter) ? "selected" : "" %>>Semester 5</option>
                            <option value="6" <%= "6".equals(semesterFilter) ? "selected" : "" %>>Semester 6</option>
                            <option value="7" <%= "7".equals(semesterFilter) ? "selected" : "" %>>Semester 7</option>
                            <option value="8" <%= "8".equals(semesterFilter) ? "selected" : "" %>>Semester 8</option>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Actions:</label>
                        <div class="filter-actions">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-search"></i> Apply Filters
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="clearStudentFilters()">
                                <i class="fas fa-times"></i> Clear
                            </button>
                        </div>
                    </div>
                </form>
            </div>
            
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Student ID</th>
                            <th>Full Name</th>
                            <th>Username</th>
                            <th>Semester</th>
                            <th>Department</th>
                            <th>Email</th>
                            <th>Registration Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, String> student : allStudents) { %>
                        <tr>
                            <td><strong><%= student.get("studentId") %></strong></td>
                            <td><%= student.get("fullName") %></td>
                            <td><%= student.get("username") %></td>
                            <td><span class="status active"><%= student.get("semester") %></span></td>
                            <td><%= student.get("department") %></td>
                            <td><%= student.get("email") %></td>
                            <td><%= student.get("registrationDate") != null ? student.get("registrationDate").substring(0, 10) : "N/A" %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

    <script>
        // Sidebar toggle functionality
        document.querySelector('.menu-toggle').addEventListener('click', function () {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // Menu item active state management
        const menuItems = document.querySelectorAll('.menu-item');
        const submenuItems = document.querySelectorAll('.submenu-item');
        
        menuItems.forEach(item => {
            item.addEventListener('click', function(e) {
                if (this.classList.contains('has-submenu')) {
                    e.preventDefault();
                    const submenu = this.nextElementSibling;
                    submenu.classList.toggle('active');
                }
                
                menuItems.forEach(i => i.classList.remove('active'));
                this.classList.add('active');
            });
        });
        
        submenuItems.forEach(item => {
            item.addEventListener('click', function(e) {
                e.preventDefault();
                submenuItems.forEach(i => i.classList.remove('active'));
                this.classList.add('active');
            });
        });

        // Enhanced search functionality
        document.getElementById('searchInput').addEventListener('keyup', function(e) {
            if (e.key === 'Enter') {
                const searchTerm = this.value.toLowerCase();
                const rows = document.querySelectorAll('tbody tr');
                let hasResults = false;
                
                rows.forEach(row => {
                    const text = row.textContent.toLowerCase();
                    if (text.includes(searchTerm)) {
                        row.style.display = '';
                        hasResults = true;
                        // Add highlight effect
                        row.style.animation = 'fadeIn 0.5s ease';
                    } else {
                        row.style.display = 'none';
                    }
                });
                
                // Show no results message
                const tables = document.querySelectorAll('.table-responsive');
                tables.forEach(table => {
                    let existingMessage = table.querySelector('.no-results');
                    if (existingMessage) existingMessage.remove();
                    
                    const visibleRows = table.querySelectorAll('tbody tr[style=""]');
                    if (visibleRows.length === 0 && searchTerm) {
                        const message = document.createElement('div');
                        message.className = 'no-results';
                        message.innerHTML = `<div style="text-align: center; padding: 2rem; color: var(--text-light);">
                            <i class="fas fa-search" style="font-size: 3rem; margin-bottom: 1rem; opacity: 0.5;"></i>
                            <h3>No results found for "${searchTerm}"</h3>
                            <p>Try adjusting your search terms</p>
                        </div>`;
                        table.querySelector('tbody').appendChild(message);
                    }
                });
            }
        });

        // Enhanced filter toggle functionality
        document.getElementById('showGroupFilters').addEventListener('click', function() {
            const groupFilters = document.getElementById('groupFilters');
            const isVisible = groupFilters.style.display !== 'none';
            
            // Close other filters
            document.getElementById('projectFilters').style.display = 'none';
            document.getElementById('performanceFilters').style.display = 'none';
            document.getElementById('studentFilters').style.display = 'none';
            
            groupFilters.style.display = isVisible ? 'none' : 'grid';
            this.classList.toggle('active', !isVisible);
        });

        document.getElementById('showProjectFilters').addEventListener('click', function() {
            const projectFilters = document.getElementById('projectFilters');
            const isVisible = projectFilters.style.display !== 'none';
            
            // Close other filters
            document.getElementById('groupFilters').style.display = 'none';
            document.getElementById('performanceFilters').style.display = 'none';
            document.getElementById('studentFilters').style.display = 'none';
            
            projectFilters.style.display = isVisible ? 'none' : 'grid';
            this.classList.toggle('active', !isVisible);
        });

        document.getElementById('showPerformanceFilters').addEventListener('click', function() {
            const performanceFilters = document.getElementById('performanceFilters');
            const isVisible = performanceFilters.style.display !== 'none';
            
            // Close other filters
            document.getElementById('groupFilters').style.display = 'none';
            document.getElementById('projectFilters').style.display = 'none';
            document.getElementById('studentFilters').style.display = 'none';
            
            performanceFilters.style.display = isVisible ? 'none' : 'grid';
            this.classList.toggle('active', !isVisible);
        });

        document.getElementById('showStudentFilters').addEventListener('click', function() {
            const studentFilters = document.getElementById('studentFilters');
            const isVisible = studentFilters.style.display !== 'none';
            
            // Close other filters
            document.getElementById('groupFilters').style.display = 'none';
            document.getElementById('projectFilters').style.display = 'none';
            document.getElementById('performanceFilters').style.display = 'none';
            
            studentFilters.style.display = isVisible ? 'none' : 'grid';
            this.classList.toggle('active', !isVisible);
        });

        // Sidebar filter links
        document.getElementById('filterBySemester').addEventListener('click', function(e) {
            e.preventDefault();
            // Show all filter sections to find semester filter
            document.getElementById('groupFilters').style.display = 'grid';
            document.getElementById('projectFilters').style.display = 'grid';
            document.getElementById('performanceFilters').style.display = 'grid';
            document.getElementById('studentFilters').style.display = 'grid';
            
            // Scroll to the first filter section
            document.querySelector('.filter-section').scrollIntoView({ behavior: 'smooth' });
        });

        document.getElementById('filterByPerformance').addEventListener('click', function(e) {
            e.preventDefault();
            document.getElementById('performanceFilters').style.display = 'grid';
            document.getElementById('performanceFilters').scrollIntoView({ behavior: 'smooth' });
        });

        // Enhanced filter clearing functions
        function clearGroupFilters() {
            document.querySelector('#groupFilterForm [name="semesterFilter"]').value = '';
            document.querySelector('#groupFilterForm [name="groupSearch"]').value = '';
            document.getElementById('groupFilterForm').submit();
        }

        function clearProjectFilters() {
            document.querySelector('#projectFilterForm [name="projectSearch"]').value = '';
            document.querySelector('#projectFilterForm [name="semesterFilter"]').value = '';
            document.getElementById('projectFilterForm').submit();
        }

        function clearPerformanceFilters() {
            document.querySelector('#performanceFilterForm [name="performanceFilter"]').value = '';
            document.querySelector('#performanceFilterForm [name="semesterFilter"]').value = '';
            document.getElementById('performanceFilterForm').submit();
        }

        function clearStudentFilters() {
            document.querySelector('#studentFilterForm [name="semesterFilter"]').value = '';
            document.getElementById('studentFilterForm').submit();
        }

        function clearAllFilters() {
            window.location.href = 'a_dashboard.jsp';
        }

        // Add loading states to buttons
        document.addEventListener('DOMContentLoaded', function() {
            const buttons = document.querySelectorAll('.btn');
            buttons.forEach(btn => {
                btn.addEventListener('click', function(e) {
                    if (this.type === 'submit' || this.onclick) {
                        const originalText = this.innerHTML;
                        this.innerHTML = '<div class="loading"></div> Loading...';
                        this.disabled = true;
                        
                        setTimeout(() => {
                            this.innerHTML = originalText;
                            this.disabled = false;
                        }, 1500);
                    }
                });
            });
        });

        // Add intersection observer for animations
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };

        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.style.animation = `fadeIn 0.6s ease forwards`;
                    entry.target.style.opacity = '1';
                }
            });
        }, observerOptions);

        // Observe all table rows and cards
        document.querySelectorAll('.stat-card, .action-card, tbody tr').forEach(el => {
            el.style.opacity = '0';
            observer.observe(el);
        });
    </script>
</body>
</html>