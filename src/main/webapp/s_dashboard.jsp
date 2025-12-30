<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Database connection parameters
    String url = "jdbc:oracle:thin:@localhost:1521:XE";
    String user = "project";
    String password = "abcd";
    
    // Get student ID from session
    Integer studentId = (Integer) session.getAttribute("studentId");
    
    if (studentId == null) {
        response.sendRedirect("s_login.html");
        return;
    }
    
    // Initialize variables
    String fullName = "";
    String semester = "";
    String department = "";
    String email = "";
    int completedQuizzes = 0;
    double averageScore = 0.0;
    int totalQuestionsAttempted = 0;
    int topicsCovered = 0;
    List<Map<String, String>> quizHistory = new ArrayList<>();
    List<Map<String, String>> availableQuizzes = new ArrayList<>();
    List<Map<String, String>> performanceByTopic = new ArrayList<>();
    List<Map<String, String>> studentGroups = new ArrayList<>();
    
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    try {
        // Load Oracle JDBC Driver
        Class.forName("oracle.jdbc.driver.OracleDriver");
        
        // Establish connection
        conn = DriverManager.getConnection(url, user, password);
        stmt = conn.createStatement();
        
        // Get student information
        String studentQuery = "SELECT full_name, semester, department, college_email FROM student_login WHERE student_id = " + studentId;
        rs = stmt.executeQuery(studentQuery);
        if (rs.next()) {
            fullName = rs.getString("full_name");
            semester = rs.getString("semester");
            department = rs.getString("department");
            email = rs.getString("college_email");
        }
        
        // Get completed quizzes count - count distinct topics attempted
        String completedQuery = "SELECT COUNT(DISTINCT topic_id) as count FROM student_score WHERE student_id = " + studentId;
        rs = stmt.executeQuery(completedQuery);
        if (rs.next()) {
            completedQuizzes = rs.getInt("count");
        }
        
        // Get average score - handle NULL/zero cases
        String avgScoreQuery = "SELECT AVG(CASE WHEN total_questions > 0 THEN (score/total_questions)*100 END) as avg_score FROM student_score WHERE student_id = " + studentId;
        rs = stmt.executeQuery(avgScoreQuery);
        if (rs.next()) {
            averageScore = rs.getDouble("avg_score");
            if (rs.wasNull()) {
                averageScore = 0.0;
            }
        }
        
        // Get total questions attempted
        String questionsQuery = "SELECT COALESCE(SUM(total_questions), 0) as total FROM student_score WHERE student_id = " + studentId;
        rs = stmt.executeQuery(questionsQuery);
        if (rs.next()) {
            totalQuestionsAttempted = rs.getInt("total");
        }
        
        // Get topics covered (distinct topics from student_score)
        String topicsQuery = "SELECT COUNT(DISTINCT topic_id) as topics FROM student_score WHERE student_id = " + studentId;
        rs = stmt.executeQuery(topicsQuery);
        if (rs.next()) {
            topicsCovered = rs.getInt("topics");
        }
        
        // Get quiz history - use ATTEMPTED_ON not attempt_date
        String historyQuery = "SELECT ss.score_id, ss.topic_id, ss.score, ss.total_questions, " +
                            "ROUND(CASE WHEN ss.total_questions > 0 THEN (ss.score/ss.total_questions)*100 ELSE 0 END, 2) as percentage, " +
                            "ss.attempted_on, t.topic_name " +
                            "FROM student_score ss " +
                            "LEFT JOIN topics t ON ss.topic_id = t.topic_id " +
                            "WHERE ss.student_id = " + studentId + " " +
                            "ORDER BY ss.attempted_on DESC";
        
        rs = stmt.executeQuery(historyQuery);
        while (rs.next()) {
            Map<String, String> history = new HashMap<>();
            history.put("scoreId", rs.getString("score_id"));
            history.put("topicId", rs.getString("topic_id"));
            history.put("topicName", rs.getString("topic_name") != null ? rs.getString("topic_name") : "Unknown Topic");
            history.put("score", rs.getString("score"));
            history.put("totalQuestions", rs.getString("total_questions"));
            history.put("percentage", rs.getString("percentage"));
            history.put("attemptedOn", rs.getString("attempted_on"));
            quizHistory.add(history);
        }
        
        // Get available quizzes (topics for student's semester that haven't been attempted)
        String quizzesQuery = "SELECT t.topic_id, t.topic_name, t.sub_topic, " +
                            "(SELECT COUNT(*) FROM questions q WHERE q.topic_id = t.topic_id) as question_count " +
                            "FROM topics t " +
                            "WHERE t.semester = '" + semester + "' " +
                            "AND t.topic_id NOT IN (SELECT topic_id FROM student_score WHERE student_id = " + studentId + ") " +
                            "ORDER BY t.topic_name";
        
        rs = stmt.executeQuery(quizzesQuery);
        while (rs.next()) {
            Map<String, String> quiz = new HashMap<>();
            quiz.put("topicId", rs.getString("topic_id"));
            quiz.put("topicName", rs.getString("topic_name"));
            quiz.put("subTopic", rs.getString("sub_topic"));
            quiz.put("questionCount", rs.getString("question_count"));
            availableQuizzes.add(quiz);
        }
        
        // Get performance by topic
        String performanceQuery = "SELECT ss.topic_id, t.topic_name, " +
                                "ROUND(AVG(CASE WHEN ss.total_questions > 0 THEN (ss.score/ss.total_questions)*100 ELSE 0 END), 1) as avg_percentage, " +
                                "COUNT(ss.score_id) as attempts " +
                                "FROM student_score ss " +
                                "LEFT JOIN topics t ON ss.topic_id = t.topic_id " +
                                "WHERE ss.student_id = " + studentId + " " +
                                "GROUP BY ss.topic_id, t.topic_name " +
                                "ORDER BY avg_percentage DESC";
        
        rs = stmt.executeQuery(performanceQuery);
        while (rs.next()) {
            Map<String, String> performance = new HashMap<>();
            performance.put("topicId", rs.getString("topic_id"));
            performance.put("topicName", rs.getString("topic_name") != null ? rs.getString("topic_name") : "Topic " + rs.getString("topic_id"));
            performance.put("avgPercentage", rs.getString("avg_percentage"));
            performance.put("attempts", rs.getString("attempts"));
            performanceByTopic.add(performance);
        }
        
        // Get student groups
        String groupsQuery = "SELECT g.group_id, g.group_name, p.project_title, p.status " +
                           "FROM groups g " +
                           "JOIN project_allocation pa ON g.group_id = pa.group_id " +
                           "LEFT JOIN projects p ON g.project_id = p.project_id " +
                           "WHERE pa.student_id = " + studentId;
        
        rs = stmt.executeQuery(groupsQuery);
        while (rs.next()) {
            Map<String, String> group = new HashMap<>();
            group.put("groupId", rs.getString("group_id"));
            group.put("groupName", rs.getString("group_name"));
            group.put("projectTitle", rs.getString("project_title"));
            group.put("status", rs.getString("status"));
            studentGroups.add(group);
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
    <title>Student Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <style>
        :root {
            --primary: #00b4d8;
            --primary-light: rgba(0, 180, 216, 0.15);
            --primary-dark: #0096c7;
            --primary-gradient: linear-gradient(135deg, #00b4d8 0%, #0077b6 100%);
            --secondary: #48cae4;
            --secondary-light: rgba(72, 202, 228, 0.1);
            --success: #4cc9f0;
            --warning: #ffd166;
            --danger: #ef476f;
            --text: #2b2d42;
            --text-light: #8d99ae;
            --border: #edf2f4;
            --bg: #ffffff;
            --bg-light: #f8f9fa;
            --sidebar-bg: #2b2d42;
            --sidebar-text: #f8f9fa;
            --sidebar-active: #00b4d8;
            --radius: 16px;
            --radius-sm: 10px;
            --shadow: 0 10px 25px rgba(0, 0, 0, 0.05), 0 5px 10px rgba(0, 0, 0, 0.1);
            --shadow-hover: 0 20px 40px rgba(0, 0, 0, 0.1), 0 10px 15px rgba(0, 0, 0, 0.1);
            --transition: all 0.4s cubic-bezier(0.25, 0.8, 0.25, 1);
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

        .glass {
            background: var(--glass);
            backdrop-filter: blur(20px);
            border: 1px solid var(--glass-border);
        }

        /* Sidebar Styles */
        .sidebar {
            width: 280px;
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
            box-shadow: 0 8px 25px rgba(0, 180, 216, 0.3);
            transform: translateX(8px);
        }

        .menu-item.active i {
            color: white;
            transform: scale(1.1);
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
            font-size: 1.1rem;
            box-shadow: 0 4px 15px rgba(0, 180, 216, 0.4);
        }

        .user-info {
            flex-grow: 1;
        }

        .user-name {
            font-size: 1rem;
            font-weight: 600;
            margin-bottom: 0.2rem;
        }

        .user-role {
            font-size: 0.8rem;
            opacity: 0.8;
        }

        .logout-btn {
            background: none;
            border: none;
            color: var(--sidebar-text);
            font-size: 1.2rem;
            cursor: pointer;
            opacity: 0.7;
            transition: var(--transition);
            padding: 0.5rem;
            border-radius: 50%;
        }

        .logout-btn:hover {
            opacity: 1;
            color: var(--danger);
            transform: scale(1.1);
            background: rgba(245, 87, 108, 0.1);
        }

        /* Main Content */
        .main-content {
            flex-grow: 1;
            margin-left: 280px;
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

        /* Dashboard Section */
        .dashboard-section {
            display: grid;
            gap: 2rem;
        }

        .welcome-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 2.5rem;
            box-shadow: var(--shadow);
            display: flex;
            align-items: center;
            gap: 2.5rem;
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
            margin-bottom: 2rem;
        }

        .welcome-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            background: var(--primary-gradient);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            color: white;
            flex-shrink: 0;
            box-shadow: 0 10px 30px rgba(0, 180, 216, 0.3);
        }

        .welcome-content {
            flex: 1;
        }

        .welcome-title {
            font-size: 2rem;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 0.5rem;
        }

        .welcome-subtitle {
            color: var(--text-light);
            margin-bottom: 2rem;
            font-size: 1.1rem;
        }

        .dashboard-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
        }

        .stat-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            transition: var(--transition);
            border-left: 4px solid var(--primary);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
        }

        .stat-card:hover {
            transform: translateY(-8px) scale(1.02);
            box-shadow: var(--shadow-hover);
        }

        .stat-title {
            font-size: 0.9rem;
            color: var(--text-light);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .stat-title i {
            color: var(--primary);
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text);
            margin-bottom: 0.25rem;
        }

        .stat-change {
            font-size: 0.8rem;
            color: var(--success);
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }

        .stat-change.negative {
            color: var(--danger);
        }

        /* Quiz Card */
        .quiz-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 2.5rem;
            box-shadow: var(--shadow);
            text-align: center;
            margin: 0 auto;
            max-width: 800px;
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
            margin-top: 2rem;
        }

        .quiz-icon {
            width: 100px;
            height: 100px;
            margin: 0 auto 1.5rem;
            border-radius: 50%;
            background: var(--primary-gradient);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            color: white;
            box-shadow: 0 10px 30px rgba(0, 180, 216, 0.3);
        }

        .quiz-title {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 1rem;
        }

        .quiz-description {
            color: var(--text-light);
            font-size: 1.1rem;
            margin-bottom: 2rem;
            line-height: 1.6;
        }

        .btn-start-quiz {
            padding: 1rem 2rem;
            border-radius: var(--radius-sm);
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.75rem;
            font-size: 1.1rem;
            background: var(--primary);
            color: white;
            margin-top: 1rem;
        }

        .btn-start-quiz:hover {
            background: var(--primary-dark);
            transform: translateY(-3px);
            box-shadow: var(--shadow-hover);
        }

        /* Table Styles */
        .table-container {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 2rem;
            box-shadow: var(--shadow);
            margin-bottom: 2.5rem;
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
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
        }

        th {
            background: var(--bg-light);
            color: var(--text-light);
            font-weight: 600;
            font-size: 0.85rem;
            letter-spacing: 0.5px;
        }

        tr:hover {
            background: var(--bg-light);
            transform: scale(1.01);
            transition: var(--transition);
        }

        /* Status Styles */
        .status {
            display: inline-flex;
            align-items: center;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .status.active {
            background: rgba(76, 201, 240, 0.1);
            color: #4cc9f0;
        }

        .status.inactive {
            background: rgba(239, 71, 111, 0.1);
            color: #ef476f;
        }

        /* Performance Cards */
        .topics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 1.5rem;
        }

        .topic-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 1.5rem;
            display: flex;
            align-items: center;
            transition: var(--transition);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(10px);
        }

        .topic-card:hover {
            border-color: var(--primary);
            transform: translateY(-5px);
            box-shadow: var(--shadow-hover);
        }

        .topic-icon {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 1.5rem;
            color: var(--primary);
            font-size: 1.2rem;
        }

        .topic-info {
            flex: 1;
        }

        .topic-name {
            font-weight: 600;
            color: var(--text);
            margin-bottom: 0.5rem;
        }

        .topic-percentage {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--success);
        }

        /* Profile Info */
        .profile-info {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .info-card {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 1.5rem;
            border: 1px solid var(--glass-border);
        }

        .info-label {
            font-size: 0.9rem;
            color: var(--text-light);
            margin-bottom: 0.5rem;
        }

        .info-value {
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--text);
        }

        /* Responsive */
        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
            }
            
            .sidebar.active {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
                padding: 1.5rem;
            }
            
            .welcome-card {
                flex-direction: column;
                text-align: center;
            }
            
            .dashboard-stats {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .header {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .table-container {
                padding: 1rem;
            }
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
        }

        @media (max-width: 992px) {
            .menu-toggle {
                display: block;
            }
        }

        .hidden {
            display: none;
        }

        /* Performance colors */
        .performance-high {
            color: #4cc9f0;
        }

        .performance-medium {
            color: #ffd166;
        }

        .performance-low {
            color: #ef476f;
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

        .btn-outline {
            background: transparent;
            color: var(--primary);
            border: 2px solid var(--primary);
        }

        .btn-outline:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="sidebar-header">
            <div class="logo">
                <i class="fas fa-graduation-cap"></i>
            </div>
            <h2>QuizMaster</h2>
        </div>
        <nav class="sidebar-menu">
            <a href="#" class="menu-item active" data-section="dashboard">
                <i class="fas fa-tachometer-alt"></i> <span>Dashboard</span>
            </a>
            <a href="studentProfile.jsp" class="menu-item" data-section="profile">
                <i class="fas fa-user"></i> <span>View Profile</span>
            </a>
            <a href="#" class="menu-item" data-section="results">
                <i class="fas fa-chart-bar"></i> <span>View Results</span>
            </a>
            <a href="#" class="menu-item" data-section="quizzes">
                <i class="fas fa-question-circle"></i> <span>Available Quizzes</span>
            </a>
            <a href="#" class="menu-item" data-section="history">
                <i class="fas fa-history"></i> <span>Quiz History</span>
            </a>
            <a href="#" class="menu-item" data-section="groups">
                <i class="fas fa-users"></i> <span>My Groups</span>
            </a>
        </nav>
        <div class="sidebar-footer">
            <div class="user-profile">
                <div class="user-avatar"><%= fullName.substring(0, 2).toUpperCase() %></div>
                <div class="user-info">
                    <div class="user-name"><%= fullName %></div>
                    <div class="user-role"><%= department %> - Sem <%= semester %></div>
                </div>
                <button class="logout-btn" onclick="location.href='<%=request.getContextPath()%>/studentLogout'">
                    <i class="fas fa-sign-out-alt"></i>
                </button>
            </div>
        </div>
    </aside>

    <!-- Main Content -->
    <main class="main-content">
        <div class="header">
            <button class="menu-toggle"><i class="fas fa-bars"></i></button>
            <h1 class="page-title"><i class="fas fa-tachometer-alt"></i> Dashboard</h1>
        </div>

        <!-- Dashboard Section -->
        <div class="dashboard-section" id="dashboardSection">
            <div class="welcome-card">
                <div class="welcome-avatar"><%= fullName.substring(0, 2).toUpperCase() %></div>
                <div class="welcome-content">
                    <h2 class="welcome-title">Welcome back, <%= fullName.split(" ")[0] %>!</h2>
                    <p class="welcome-subtitle">Here's what's happening with your learning journey today</p>
                    <div class="dashboard-stats">
                        <div class="stat-card">
                            <div class="stat-title"><i class="fas fa-check-circle"></i> Completed Quizzes</div>
                            <div class="stat-value"><%= completedQuizzes %></div>
                            <div class="stat-change">
                                <% if (completedQuizzes > 0) { %>
                                <i class="fas fa-arrow-up"></i> Great progress!
                                <% } else { %>
                                Start your first quiz!
                                <% } %>
                            </div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-title"><i class="fas fa-star"></i> Average Score</div>
                            <div class="stat-value"><%= String.format("%.1f", averageScore) %>%</div>
                            <div class="stat-change">
                                <% if (averageScore >= 70) { %>
                                <i class="fas fa-arrow-up"></i> Excellent performance!
                                <% } else if (averageScore > 0) { %>
                                Keep practicing!
                                <% } else { %>
                                Take a quiz to see your score
                                <% } %>
                            </div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-title"><i class="fas fa-question"></i> Questions Attempted</div>
                            <div class="stat-value"><%= totalQuestionsAttempted %></div>
                            <div class="stat-change">
                                <i class="fas fa-book"></i> Learning in progress
                            </div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-title"><i class="fas fa-book"></i> Topics Covered</div>
                            <div class="stat-value"><%= topicsCovered %></div>
                            <div class="stat-change">
                                <i class="fas fa-graduation-cap"></i> <%= semester %>th Semester
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="quiz-card">
                <div class="quiz-icon">
                    <i class="fas fa-question-circle"></i>
                </div>
                <h2 class="quiz-title">Ready to Take a Quiz?</h2>
                <p class="quiz-description">
                    Select a quiz to test your knowledge. Your performance will help allocate 
                    appropriate projects and learning paths tailored to your skill level.
                </p>
                <button class="btn-start-quiz" onclick="window.location.href='s_selectTopic.html'">
                    <i class="fas fa-play"></i> Start New Quiz
                </button>
            </div>
        </div>

        <!-- Profile Section -->
        <div class="profile-section hidden" id="profileSection">
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-user"></i> Student Profile</h2>
                </div>
                <div class="profile-info">
                    <div class="info-card">
                        <div class="info-label">Full Name</div>
                        <div class="info-value"><%= fullName %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Semester</div>
                        <div class="info-value"><%= semester %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Department</div>
                        <div class="info-value"><%= department %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Email</div>
                        <div class="info-value"><%= email %></div>
                    </div>
                </div>
                
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-chart-pie"></i> Learning Statistics</h2>
                </div>
                <div class="dashboard-stats">
                    <div class="stat-card">
                        <div class="stat-title"><i class="fas fa-question"></i> Total Questions Attempted</div>
                        <div class="stat-value"><%= totalQuestionsAttempted %></div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-title"><i class="fas fa-book"></i> Topics Covered</div>
                        <div class="stat-value"><%= topicsCovered %></div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-title"><i class="fas fa-percentage"></i> Average Score</div>
                        <div class="stat-value"><%= String.format("%.1f", averageScore) %>%</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-title"><i class="fas fa-check-circle"></i> Completed Quizzes</div>
                        <div class="stat-value"><%= completedQuizzes %></div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Results Section -->
        <div class="profile-section hidden" id="resultsSection">
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-chart-line"></i> Performance Overview</h2>
                </div>
                <div class="dashboard-stats">
                    <div class="stat-card">
                        <div class="stat-title"><i class="fas fa-chart-line"></i> Your Average Score</div>
                        <div class="stat-value"><%= String.format("%.1f", averageScore) %>%</div>
                        <div class="stat-change">
                            <% if (averageScore >= 80) { %>
                            <span class="performance-high">Excellent!</span>
                            <% } else if (averageScore >= 60) { %>
                            <span class="performance-medium">Good work!</span>
                            <% } else if (averageScore > 0) { %>
                            <span class="performance-low">Keep improving!</span>
                            <% } else { %>
                            Take a quiz to get started
                            <% } %>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-title"><i class="fas fa-trophy"></i> Quiz Completion</div>
                        <div class="stat-value"><%= completedQuizzes %></div>
                        <div class="stat-change">
                            <%= availableQuizzes.size() %> quizzes available
                        </div>
                    </div>
                </div>
                
                <% if (!performanceByTopic.isEmpty()) { %>
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-chart-pie"></i> Performance by Topic</h2>
                </div>
                <div class="topics-grid">
                    <% for (Map<String, String> performance : performanceByTopic) { 
                        double percentage = Double.parseDouble(performance.get("avgPercentage"));
                        String performanceClass = percentage >= 80 ? "performance-high" : 
                                                percentage >= 60 ? "performance-medium" : "performance-low";
                    %>
                    <div class="topic-card">
                        <div class="topic-icon">
                            <i class="fas fa-book"></i>
                        </div>
                        <div class="topic-info">
                            <div class="topic-name"><%= performance.get("topicName") %></div>
                            <div class="topic-percentage <%= performanceClass %>"><%= performance.get("avgPercentage") %>%</div>
                            <div class="stat-change"><%= performance.get("attempts") %> attempt(s)</div>
                        </div>
                    </div>
                    <% } %>
                </div>
                <% } %>
            </div>
        </div>

        <!-- Available Quizzes Section -->
        <div class="profile-section hidden" id="quizzesSection">
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-question-circle"></i> Available Quizzes</h2>
                    <button class="btn btn-outline" onclick="window.location.href='s_selectTopic.html'">
                        <i class="fas fa-play"></i> Start Quiz
                    </button>
                </div>
                
                <% if (!availableQuizzes.isEmpty()) { %>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Topic Name</th>
                                <th>Subtopic</th>
                                <th>Questions</th>
                                <th>Semester</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, String> quiz : availableQuizzes) { %>
                            <tr>
                                <td><strong><%= quiz.get("topicName") %></strong></td>
                                <td><%= quiz.get("subTopic") %></td>
                                <td><%= quiz.get("questionCount") %></td>
                                <td><span class="status active"><%= semester %></span></td>
                                <td>
                                    <button class="btn btn-outline" onclick="startQuiz(<%= quiz.get("topicId") %>)">
                                        <i class="fas fa-play"></i> Start
                                    </button>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div style="text-align: center; padding: 3rem; color: var(--text-light);">
                    <i class="fas fa-check-circle" style="font-size: 3rem; margin-bottom: 1rem; color: var(--success);"></i>
                    <h3>All quizzes completed!</h3>
                    <p>You have attempted all available quizzes for your semester.</p>
                </div>
                <% } %>
            </div>
        </div>

        <!-- Quiz History Section -->
        <div class="profile-section hidden" id="historySection">
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-history"></i> Quiz History</h2>
                </div>
                
                <% if (!quizHistory.isEmpty()) { %>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Score ID</th>
                                <th>Topic</th>
                                <th>Score</th>
                                <th>Questions</th>
                                <th>Percentage</th>
                                <th>Date</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, String> history : quizHistory) { 
                                double percentage = Double.parseDouble(history.get("percentage"));
                                String performanceClass = percentage >= 80 ? "performance-high" : 
                                                        percentage >= 60 ? "performance-medium" : "performance-low";
                            %>
                            <tr>
                                <td><strong>#<%= history.get("scoreId") %></strong></td>
                                <td><%= history.get("topicName") %></td>
                                <td><strong><%= history.get("score") %>/<%= history.get("totalQuestions") %></strong></td>
                                <td><%= history.get("totalQuestions") %></td>
                                <td>
                                    <span class="<%= performanceClass %>" style="font-weight: 600;">
                                        <%= history.get("percentage") %>%
                                    </span>
                                </td>
                                <td><%= history.get("attemptedOn") != null ? history.get("attemptedOn").substring(0, 10) : "N/A" %></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div style="text-align: center; padding: 3rem; color: var(--text-light);">
                    <i class="fas fa-history" style="font-size: 3rem; margin-bottom: 1rem; opacity: 0.5;"></i>
                    <h3>No quiz history yet</h3>
                    <p>Take your first quiz to see your history here.</p>
                    <button class="btn-start-quiz" onclick="window.location.href='s_selectTopic.html'" style="margin-top: 1rem;">
                        <i class="fas fa-play"></i> Start Your First Quiz
                    </button>
                </div>
                <% } %>
            </div>
        </div>

        <!-- Groups Section -->
        <div class="profile-section hidden" id="groupsSection">
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title"><i class="fas fa-users"></i> My Groups</h2>
                </div>
                
                <% if (!studentGroups.isEmpty()) { %>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Group Name</th>
                                <th>Project</th>
                                <th>Status</th>
                                <th>Group ID</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, String> group : studentGroups) { %>
                            <tr>
                                <td><strong><%= group.get("groupName") %></strong></td>
                                <td><%= group.get("projectTitle") != null ? group.get("projectTitle") : "Not assigned" %></td>
                                <td>
                                    <span class="status <%= "Active".equals(group.get("status")) ? "active" : "inactive" %>">
                                        <%= group.get("status") != null ? group.get("status") : "Pending" %>
                                    </span>
                                </td>
                                <td><%= group.get("groupId") %></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div style="text-align: center; padding: 3rem; color: var(--text-light);">
                    <i class="fas fa-users" style="font-size: 3rem; margin-bottom: 1rem; opacity: 0.5;"></i>
                    <h3>No groups assigned yet</h3>
                    <p>You haven't been assigned to any project groups.</p>
                </div>
                <% } %>
            </div>
        </div>
    </main>

    <script>
        // Sidebar toggle
        document.querySelector('.menu-toggle').addEventListener('click', function () {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // Menu navigation
        const menuItems = document.querySelectorAll('.menu-item');
        const sections = document.querySelectorAll('.profile-section, .dashboard-section');
        
        menuItems.forEach(item => {
            item.addEventListener('click', function(e) {
                if (this.getAttribute('href') && this.getAttribute('href') !== '#') {
                    return; // Allow navigation to external pages
                }
                e.preventDefault();
                
                // Remove active class from all menu items
                menuItems.forEach(i => i.classList.remove('active'));
                
                // Add active class to clicked item
                this.classList.add('active');
                
                // Get which section to show
                const section = this.getAttribute('data-section');
                showSection(section);
            });
        });

        function showSection(section) {
            // Hide all sections
            sections.forEach(el => {
                el.classList.add('hidden');
            });
            
            // Update page title
            const pageTitle = document.querySelector('.page-title');
            
            // Show the selected section
            if (section === 'dashboard') {
                document.getElementById('dashboardSection').classList.remove('hidden');
                pageTitle.innerHTML = '<i class="fas fa-tachometer-alt"></i> Dashboard';
            } 
            else if (section === 'profile') {
                // Already handled by link to studentProfile.jsp
                return;
            }
            else if (section === 'results') {
                document.getElementById('resultsSection').classList.remove('hidden');
                pageTitle.innerHTML = '<i class="fas fa-chart-bar"></i> View Results';
            }
            else if (section === 'quizzes') {
                document.getElementById('quizzesSection').classList.remove('hidden');
                pageTitle.innerHTML = '<i class="fas fa-question-circle"></i> Available Quizzes';
            }
            else if (section === 'history') {
                document.getElementById('historySection').classList.remove('hidden');
                pageTitle.innerHTML = '<i class="fas fa-history"></i> Quiz History';
            }
            else if (section === 'groups') {
                document.getElementById('groupsSection').classList.remove('hidden');
                pageTitle.innerHTML = '<i class="fas fa-users"></i> My Groups';
            }
        }

        function startQuiz(topicId) {
            // Store topic ID in session and redirect to quiz page
            window.location.href = 's_selectTopic.html?topicId=' + topicId;
        }

        // Logout confirmation
        document.querySelector('.logout-btn').addEventListener('click', function(e) {
            if(!confirm('Are you sure you want to log out?')) {
                e.preventDefault();
            }
        });
    </script>
</body>
</html>