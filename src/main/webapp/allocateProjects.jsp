<%@ page import="dao.GroupAllocationDAO, bean.StudentBean, java.util.List" %>
<!DOCTYPE html>
<html>
<head>
    <title>Project Allocation</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #4a6bff;
            --primary-light: rgba(74, 107, 255, 0.15);
            --primary-dark: #3a56cc;
            --primary-gradient: linear-gradient(135deg, #4a6bff 0%, #38b6ff 100%);
            --secondary: #ff6b6b;
            --secondary-light: rgba(255, 107, 107, 0.15);
            --accent: #4ecdc4;
            --success: #1dd1a1;
            --warning: #feca57;
            --danger: #ff6b6b;
            --text: #2d3436;
            --text-light: #636e72;
            --border: #e0e6ed;
            --bg: #ffffff;
            --bg-light: #f8f9fa;
            --radius: 16px;
            --radius-sm: 10px;
            --shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
            --shadow-hover: 0 15px 40px rgba(0, 0, 0, 0.12);
            --transition: all 0.3s ease;
            --transition-fast: all 0.2s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
        }

        body {
            background-color: #f5f7ff;
            color: var(--text);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .container {
            width: 100%;
            max-width: 1150px;
            background: var(--bg);
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            padding: 3rem;
            border: 1px solid var(--border);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 6px;
            background: var(--primary-gradient);
        }

        h2 {
            color: var(--primary);
            font-size: 2.2rem;
            margin-bottom: 2.2rem;
            font-weight: 700;
            text-align: center;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 1rem;
        }

        h2 i {
            font-size: 1.8rem;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .button-group {
            display: flex;
            gap: 1.2rem;
            margin-bottom: 2.5rem;
            justify-content: center;
            flex-wrap: wrap;
        }

        .tab-button {
            padding: 1rem 2rem;
            background: var(--bg-light);
            color: var(--text);
            border: 2px solid var(--border);
            border-radius: var(--radius-sm);
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 0.7rem;
        }

        .tab-button:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-hover);
            border-color: var(--primary);
            color: var(--primary);
        }

        .tab-button.active {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
            box-shadow: 0 8px 20px rgba(74, 107, 255, 0.3);
        }

        .section {
            display: none;
            animation: fadeIn 0.5s ease-out;
        }

        .section.active {
            display: block;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(15px); }
            to { opacity: 1; transform: translateY(0); }
        }

        form {
            background: var(--bg-light);
            border-radius: var(--radius);
            padding: 2.5rem;
            margin-top: 1.5rem;
            border: 1px solid var(--border);
        }

        .form-group {
            margin-bottom: 1.8rem;
            position: relative;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.8rem;
            color: var(--text);
            font-weight: 600;
            font-size: 1rem;
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }

        .form-group label i {
            color: var(--primary);
            width: 24px;
            height: 24px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--primary-light);
            border-radius: 50%;
            padding: 5px;
        }

        .form-group select, 
        .form-group input {
            width: 100%;
            padding: 1rem 1rem 1rem 3.5rem;
            border: 2px solid var(--border);
            border-radius: var(--radius-sm);
            font-size: 1rem;
            transition: var(--transition);
            background-color: var(--bg);
            box-shadow: 0 3px 8px rgba(0, 0, 0, 0.04);
        }

        .form-group select:focus,
        .form-group input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px var(--primary-light);
        }

        .input-icon {
            position: absolute;
            left: 1rem;
            top: 3.2rem;
            color: var(--text-light);
            transition: var(--transition-fast);
            font-size: 1.2rem;
        }

        .form-group select:focus ~ .input-icon,
        .form-group input:focus ~ .input-icon {
            color: var(--primary);
        }

        .form-group select {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' fill='%23636e72' viewBox='0 0 16 16'%3E%3Cpath d='M8 12L2 6h12L8 12z'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 1rem center;
            background-size: 16px;
        }

        .student-list {
            max-height: 380px;
            overflow-y: auto;
            border: 2px solid var(--border);
            border-radius: var(--radius-sm);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            background: var(--bg);
        }

        .student-list::-webkit-scrollbar {
            width: 8px;
        }

        .student-list::-webkit-scrollbar-track {
            background: var(--bg-light);
            border-radius: 4px;
        }

        .student-list::-webkit-scrollbar-thumb {
            background: var(--primary);
            border-radius: 4px;
        }

        .student-item {
            padding: 1rem;
            border-bottom: 1px solid var(--border);
            transition: var(--transition-fast);
            display: flex;
            align-items: center;
            border-radius: var(--radius-sm);
            margin-bottom: 0.7rem;
        }

        .student-item:last-child {
            border-bottom: none;
            margin-bottom: 0;
        }

        .student-item:hover {
            background: var(--primary-light);
            transform: translateX(5px);
        }

        .student-item input[type="checkbox"] {
            margin-right: 1.2rem;
            width: 20px;
            height: 20px;
            accent-color: var(--primary);
            cursor: pointer;
            flex-shrink: 0;
        }

        .student-info {
            flex: 1;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 0.6rem;
        }

        .student-info span {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.9rem;
            padding: 0.3rem 0.7rem;
            background: rgba(74, 107, 255, 0.05);
            border-radius: 5px;
        }

        .student-info strong {
            color: var(--primary);
            font-weight: 600;
        }

        .selection-counter {
            position: sticky;
            top: 0;
            background: var(--primary-light);
            padding: 0.7rem 1rem;
            border-radius: var(--radius-sm);
            margin-bottom: 1rem;
            text-align: center;
            font-weight: 600;
            color: var(--primary);
            border: 2px dashed var(--primary);
            z-index: 5;
        }

        .submit-btn {
            padding: 1.2rem 2.5rem;
            background: var(--primary-gradient);
            color: white;
            border: none;
            border-radius: var(--radius-sm);
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.8rem;
            margin-top: 1.5rem;
            box-shadow: 0 8px 20px rgba(74, 107, 255, 0.3);
            width: 100%;
        }

        .submit-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(74, 107, 255, 0.4);
        }

        .selection-limit {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
            padding: 0.7rem 1rem;
            background: linear-gradient(to right, #1dd1a1, #4ecdc4);
            color: white;
            border-radius: var(--radius-sm);
            font-weight: 600;
        }

        /* Responsive adjustments */
        @media (max-width: 992px) {
            .container {
                padding: 2.5rem;
            }
            
            .student-info {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 768px) {
            .container {
                padding: 2rem;
            }
            
            h2 {
                font-size: 1.8rem;
            }
            
            .button-group {
                flex-direction: column;
                align-items: center;
            }
            
            .tab-button {
                width: 100%;
                justify-content: center;
            }
            
            form {
                padding: 2rem 1.5rem;
            }
            
            .student-item {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .student-item input[type="checkbox"] {
                margin-bottom: 0.7rem;
                margin-right: 0;
            }
            
            .student-info {
                grid-template-columns: 1fr;
                width: 100%;
            }
        }

        @media (max-width: 576px) {
            body {
                padding: 15px;
            }
            
            .container {
                padding: 1.5rem;
            }
            
            h2 {
                font-size: 1.6rem;
            }
            
            form {
                padding: 1.5rem 1rem;
            }
            
            .form-group select, 
            .form-group input {
                padding: 0.9rem 0.9rem 0.9rem 3rem;
            }
            
            .input-icon {
                left: 0.9rem;
                top: 2.9rem;
            }
            
            .submit-btn {
                padding: 1rem 2rem;
            }
        }
    </style>

    <script>
        // Subtopic mapping
        const subtopics = {
            "Computer Engineering": ["Java", "Machine Learning", "Python", "Database", "Full Stack"],
            "Electrical Engineering": ["Circuit Theory", "Power Systems", "Digital Logic", "Control Systems", "Machines"],
            "Mechanical Engineering": ["Thermodynamics", "Fluid Mechanics", "Design", "CAD/CAM", "Manufacturing"],
            "Civil Engineering": ["Surveying", "Structures", "Water Resources", "Geotech", "Construction"],
            "Electronics Engineering": ["Signals", "Embedded Systems", "Microprocessors", "VLSI", "Analog Electronics"]
        };

        function updateSubtopics() {
            const branchSelect = document.getElementById("branch");
            const subTopicSelect = document.getElementById("subTopic");
            const branch = branchSelect.value;

            // Clear existing options
            subTopicSelect.innerHTML = '<option value="" disabled selected>Select Sub-topic</option>';

            // Add new options based on branch
            if (subtopics[branch]) {
                subtopics[branch].forEach(sub => {
                    const option = document.createElement("option");
                    option.value = sub;
                    option.textContent = sub;
                    subTopicSelect.appendChild(option);
                });
            }
        }
        
        function showManual() {
            document.getElementById('manualSection').classList.add('active');
            document.getElementById('autoSection').classList.remove('active');
            
            // Update button states
            document.querySelector('[onclick="showManual()"]').classList.add('active');
            document.querySelector('[onclick="showAuto()"]').classList.remove('active');
            
            // Update selection counter
            updateSelectionCounter();
        }
        
        function showAuto() {
            document.getElementById('manualSection').classList.remove('active');
            document.getElementById('autoSection').classList.add('active');
            
            // Update button states
            document.querySelector('[onclick="showManual()"]').classList.remove('active');
            document.querySelector('[onclick="showAuto()"]').classList.add('active');
            
            // Initialize the subtopics dropdown
            updateSubtopics();
        }

        function updateSelectionCounter() {
            const checkedCount = document.querySelectorAll('#manualSection input[type="checkbox"]:checked').length;
            const counterElement = document.getElementById('selectionCounter');
            if (counterElement) {
                counterElement.textContent = `${checkedCount}/4 students selected`;
                
                // Change color based on selection count
                if (checkedCount === 0) {
                    counterElement.style.background = 'linear-gradient(to right, #ff6b6b, #ff9e6b)';
                    counterElement.style.borderColor = '#ff6b6b';
                } else if (checkedCount < 4) {
                    counterElement.style.background = 'linear-gradient(to right, #feca57, #ff9f43)';
                    counterElement.style.borderColor = '#feca57';
                } else {
                    counterElement.style.background = 'linear-gradient(to right, #1dd1a1, #4ecdc4)';
                    counterElement.style.borderColor = '#1dd1a1';
                }
            }
        }

        function limitSelection(checkbox) {
            const checkedCount = document.querySelectorAll('#manualSection input[type="checkbox"]:checked').length;
            
            if (checkbox.checked && checkedCount > 4) {
                alert("You can select maximum 4 students only!");
                checkbox.checked = false;
                return false;
            }
            
            // Update selection counter
            updateSelectionCounter();
            return true;
        }

        function validateManualForm(form) {
            const checkedCount = document.querySelectorAll('#manualSection input[type="checkbox"]:checked').length;
            if (checkedCount < 1) {
                alert("Please select at least 1 student.");
                return false;
            }
            if (checkedCount > 4) {
                alert("You can select maximum 4 students only!");
                return false;
            }
            return true;
        }
        
        // Initialize the page with manual section active
        window.onload = function() {
            showManual();
            
            // Add selection counter to manual section
            const studentList = document.querySelector('#manualSection .student-list');
            const counterDiv = document.createElement('div');
            counterDiv.id = 'selectionCounter';
            counterDiv.className = 'selection-counter';
            counterDiv.innerHTML = '<i class="fas fa-users"></i> <span>0/4 students selected</span>';
            studentList.parentNode.insertBefore(counterDiv, studentList);
            
            // Add event listeners to all checkboxes for selection limiting
            const checkboxes = document.querySelectorAll('#manualSection input[type="checkbox"]');
            checkboxes.forEach(checkbox => {
                checkbox.addEventListener('click', function() {
                    limitSelection(this);
                });
            });
        };
    </script>
</head>
<body>
    <div class="container">
        <h2><i class="fas fa-project-diagram"></i> Project Allocation</h2>

        <div class="button-group">
            <button type="button" class="tab-button" onclick="showManual()">
                <i class="fas fa-hand-pointer"></i> Manual Allocation
            </button>
            <button type="button" class="tab-button" onclick="showAuto()">
                <i class="fas fa-cogs"></i> Automatic Allocation
            </button>
        </div>

        <!-- MANUAL Allocation -->
        <div id="manualSection" class="section">
            <form action="GroupAllocationServlet" method="post" onsubmit="return validateManualForm(this)">
                <input type="hidden" name="method" value="manual">

                <div class="form-group">
                    <label for="projectId"><i class="fas fa-project-diagram"></i> Select Project</label>
                    <i class="fas fa-list input-icon"></i>
                    <select name="projectId" id="projectId" required>
                        <%
                            GroupAllocationDAO dao = new GroupAllocationDAO();
                            List<StudentBean> projects = dao.getAllProjects();
                            for (StudentBean p : projects) {
                        %>
                            <option value="<%=p.getProjectId()%>">
                                <%=p.getProjectTitle()%>
                                <% if(p.getSubTopic()!=null){ %>
                                    - <%=p.getSubTopic()%>
                                <% } %>
                            </option>
                        <%
                            }
                        %>
                    </select>
                </div>

                <div class="form-group">
                    <label><i class="fas fa-users"></i> Select Students (1-4 members)</label>
                    <div class="student-list">
                    <%
                        List<StudentBean> students = dao.getAllStudents();
                        for (StudentBean s : students) {
                    %>
                        <div class="student-item">
                            <input type="checkbox" name="studentId" value="<%=s.getStudentId()%>">
                            <div class="student-info">
                                <span><strong>Name:</strong> <%=s.getFullName()%></span>
                                <span><strong>Sem:</strong> <%=s.getSemester()%></span>
                                <span><strong>Dept:</strong> <%=s.getDepartment()%></span>
                                <span><strong>Sub-Topic:</strong> <%=s.getSubTopic()%></span>
                                <span><strong>Score:</strong> <%=s.getScore()%></span>
                            </div>
                        </div>
                    <%
                        }
                    %>
                    </div>
                </div>

                <button type="submit" class="submit-btn">
                    <i class="fas fa-plus-circle"></i> Allocate Manually
                </button>
            </form>
        </div>

        <!-- AUTOMATIC Allocation -->
        <div id="autoSection" class="section">
            <form action="GroupAllocationServlet" method="post">
                <input type="hidden" name="method" value="auto">

                <div class="form-group">
                    <label for="branch"><i class="fas fa-university"></i> Branch</label>
                    <i class="fas fa-building input-icon"></i>
                    <select name="branch" id="branch" required onchange="updateSubtopics()">
                        <option value="" disabled selected>Select Department</option>
                        <option value="Computer Engineering">Computer Engineering</option>
                        <option value="Electrical Engineering">Electrical Engineering</option>
                        <option value="Mechanical Engineering">Mechanical Engineering</option>
                        <option value="Civil Engineering">Civil Engineering</option>
                        <option value="Electronics Engineering">Electronics Engineering</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="semester"><i class="fas fa-calendar-alt"></i> Semester</label>
                    <i class="fas fa-list input-icon"></i>
                    <select name="semester" id="semester" required>
                        <option value="" disabled selected>Select Semester</option>
                        <option value="1">Semester 1</option>
                        <option value="2">Semester 2</option>
                        <option value="3">Semester 3</option>
                        <option value="4">Semester 4</option>
                        <option value="5">Semester 5</option>
                        <option value="6">Semester 6</option>
                        <option value="7">Semester 7</option>
                        <option value="8">Semester 8</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="subTopic"><i class="fas fa-tags"></i> Sub-Topic</label>
                    <i class="fas fa-tag input-icon"></i>
                    <select name="subTopic" id="subTopic" required>
                        <option value="" disabled selected>Select Sub-topic</option>
                    </select>
                </div>

                <button type="submit" class="submit-btn">
                    <i class="fas fa-cogs"></i> Allocate Automatically
                </button>
            </form>
        </div>
    </div>
</body>
</html>