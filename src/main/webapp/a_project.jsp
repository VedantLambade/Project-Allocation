<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="bean.StudentBean" %>
<%
   // StudentBean admin = (StudentBean) session.getAttribute("admin");
   // if (admin == null) {
       // response.sendRedirect("a_login.jsp");
       // return;
    //}
    
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Add Project</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
  <style>
    :root {
      --primary: #4361ee;
      --primary-light: rgba(67, 97, 238, 0.15);
      --primary-dark: #3a56d4;
      --primary-gradient: linear-gradient(135deg, #4361ee 0%, #3a0ca3 100%);
      --text: #2b2d42;
      --text-light: #6c757d;
      --border: #e0e0e0;
      --bg: #ffffff;
      --bg-light: #f8f9fa;
      --radius: 12px;
      --radius-sm: 8px;
      --shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
      --shadow-hover: 0 15px 40px rgba(0, 0, 0, 0.15);
      --transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
      --transition-fast: all 0.15s ease;
    }

    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
      font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
    }

    body {
      background-color: var(--bg-light);
      color: var(--text);
      min-height: 100vh;
      display: flex;
      justify-content: center;
      align-items: center;
      padding: 20px;
      background-image: 
        radial-gradient(circle at 10% 20%, rgba(67, 97, 238, 0.08) 0%, transparent 25%),
        radial-gradient(circle at 90% 80%, rgba(67, 97, 238, 0.08) 0%, transparent 25%);
      background-size: 80px 80px;
      background-attachment: fixed;
    }

    .form-container {
      width: 100%;
      max-width: 500px;
      animation: fadeIn 0.5s ease-out;
    }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(20px); }
      to { opacity: 1; transform: translateY(0); }
    }

    .project-form {
      background: var(--bg);
      border-radius: var(--radius);
      box-shadow: var(--shadow);
      padding: 2.5rem;
      border: 1px solid var(--border);
      transition: var(--transition);
      position: relative;
      overflow: hidden;
    }

    .project-form::before {
      content: '';
      position: absolute;
      top: 0;
      left: 0;
      width: 100%;
      height: 5px;
      background: var(--primary-gradient);
    }

    .project-form:hover {
      box-shadow: var(--shadow-hover);
      transform: translateY(-5px);
    }

    .form-header {
      text-align: center;
      margin-bottom: 2rem;
    }

    .form-header .icon {
      font-size: 2.8rem;
      color: var(--primary);
      margin-bottom: 1rem;
      transition: var(--transition);
      display: inline-block;
    }

    .form-header .icon:hover {
      transform: scale(1.1);
    }

    .form-header h2 {
      color: var(--primary);
      font-size: 1.8rem;
      margin-bottom: 0.5rem;
      font-weight: 700;
      letter-spacing: -0.5px;
    }

    .form-group {
      margin-bottom: 1.5rem;
      position: relative;
    }

    .form-group label {
      display: block;
      margin-bottom: 0.5rem;
      color: var(--text);
      font-weight: 500;
      font-size: 0.95rem;
      transition: var(--transition-fast);
    }

    .form-group label i {
      margin-right: 0.5rem;
      color: var(--primary);
      width: 20px;
      transition: var(--transition-fast);
    }

    .form-group select, 
    .form-group input,
    .form-group textarea {
      width: 100%;
      padding: 0.9rem 1rem 0.9rem 2.8rem;
      border: 1px solid var(--border);
      border-radius: var(--radius-sm);
      font-size: 0.95rem;
      transition: var(--transition);
      background-color: var(--bg-light);
      box-shadow: inset 0 1px 3px rgba(0, 0, 0, 0.05);
    }

    .form-group textarea {
      resize: vertical;
      min-height: 120px;
      padding: 1rem;
      font-family: 'Poppins', sans-serif;
      line-height: 1.5;
    }

    .form-group select:focus,
    .form-group input:focus,
    .form-group textarea:focus {
      outline: none;
      border-color: var(--primary);
      box-shadow: 0 0 0 3px var(--primary-light), inset 0 1px 3px rgba(0, 0, 0, 0.05);
      background-color: var(--bg);
    }

    .input-icon {
      position: absolute;
      left: 1rem;
      top: 2.6rem;
      color: var(--text-light);
      transition: var(--transition-fast);
    }

    .form-group select:focus ~ .input-icon,
    .form-group input:focus ~ .input-icon,
    .form-group textarea:focus ~ .input-icon {
      color: var(--primary);
    }

    .form-group textarea ~ .input-icon {
      top: 2.8rem;
    }

    .submit-btn {
      width: 100%;
      padding: 1rem;
      background: var(--primary-gradient);
      color: white;
      border: none;
      border-radius: var(--radius-sm);
      font-size: 1rem;
      font-weight: 600;
      cursor: pointer;
      transition: var(--transition);
      margin-top: 0.5rem;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 0.75rem;
      letter-spacing: 0.5px;
      box-shadow: 0 4px 6px rgba(67, 97, 238, 0.2);
    }

    .submit-btn:hover {
      background: linear-gradient(135deg, #4361ee 0%, #3a0ca3 80%);
      transform: translateY(-2px);
      box-shadow: 0 6px 12px rgba(67, 97, 238, 0.3);
    }

    .submit-btn:active {
      transform: translateY(0);
      box-shadow: 0 2px 4px rgba(67, 97, 238, 0.2);
    }

    .back-btn {
      width: 100%;
      padding: 1rem;
      background: var(--bg-light);
      color: var(--text);
      border: 1px solid var(--border);
      border-radius: var(--radius-sm);
      font-size: 1rem;
      font-weight: 600;
      cursor: pointer;
      transition: var(--transition);
      margin-top: 1rem;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 0.75rem;
      letter-spacing: 0.5px;
    }

    .back-btn:hover {
      background: #e9ecef;
      transform: translateY(-2px);
      box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
    }

    .back-btn:active {
      transform: translateY(0);
      box-shadow: none;
    }

    .back-btn i {
      color: var(--text-light);
    }

    .btn-group {
      display: flex;
      flex-direction: column;
    }

    /* Messages */
    .message {
      padding: 1rem 1.25rem;
      border-radius: var(--radius-sm);
      margin-bottom: 1.5rem;
      display: flex;
      align-items: center;
      gap: 0.75rem;
      font-weight: 500;
      animation: slideIn 0.3s ease-out;
    }

    @keyframes slideIn {
      from { opacity: 0; transform: translateX(-10px); }
      to { opacity: 1; transform: translateX(0); }
    }

    .message.success {
      background: rgba(67, 97, 238, 0.1);
      border: 1px solid rgba(67, 97, 238, 0.2);
      color: var(--primary);
    }

    .message.error {
      background: rgba(220, 53, 69, 0.1);
      border: 1px solid rgba(220, 53, 69, 0.2);
      color: #dc3545;
    }

    .message i {
      font-size: 1.1rem;
    }

    @media (max-width: 600px) {
      .project-form {
        padding: 2rem 1.5rem;
      }
      
      .form-header .icon {
        font-size: 2.5rem;
      }
      
      .form-header h2 {
        font-size: 1.6rem;
      }
    }
  </style>
</head>
<body>

  <div class="form-container">
    <form class="project-form" action="AdminProjectServlet" method="post">
      <div class="form-header">
        <div class="icon">
          <i class="fas fa-project-diagram"></i>
        </div>
        <h2>Add New Project</h2>
      </div>

      <% if (msg != null) { %>
      <div class="message success">
        <i class="fas fa-check-circle"></i>
        <span><%= msg %></span>
      </div>
      <% } %>
      
      <% if (error != null) { %>
      <div class="message error">
        <i class="fas fa-exclamation-circle"></i>
        <span><%= error %></span>
      </div>
      <% } %>

      <div class="form-group">
        <label for="projectTitle">
          <i class="fas fa-heading"></i> Project Title:
        </label>
        <i class="fas fa-pen input-icon"></i>
        <input type="text" name="projectTitle" id="projectTitle" placeholder="Enter project title" required>
      </div>

      <div class="form-group">
        <label for="projectDescription">
          <i class="fas fa-align-left"></i> Project Description:
        </label>
        <i class="fas fa-file-alt input-icon"></i>
        <textarea name="projectDescription" id="projectDescription" placeholder="    Enter project description" required></textarea>
      </div>

      <div class="form-group">
        <label for="department">
          <i class="fas fa-university"></i> Select Department:
        </label>
        <i class="fas fa-building input-icon"></i>
        <select name="department" id="department" required onchange="updateSubtopics()">
          <option value="" disabled selected>Select department</option>
          <option value="Computer Engineering">Computer Engineering</option>
          <option value="Electrical Engineering">Electrical Engineering</option>
          <option value="Mechanical Engineering">Mechanical Engineering</option>
          <option value="Civil Engineering">Civil Engineering</option>
          <option value="Electronics Engineering">Electronics Engineering</option>
          <option value="Information Technology">Information Technology</option>
        </select>
      </div>

      <div class="form-group">
        <label for="subTopic">
          <i class="fas fa-tags"></i> Select Sub-Topic:
        </label>
        <i class="fas fa-tag input-icon"></i>
        <select name="subTopic" id="subTopic" required disabled>
          <option value="" disabled selected>Select department first</option>
        </select>
      </div>

      <div class="form-group">
        <label for="semester">
          <i class="fas fa-calendar-alt"></i> Select Semester:
        </label>
        <i class="fas fa-list input-icon"></i>
        <select name="semester" id="semester" required>
          <option value="" disabled selected>Select semester</option>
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

      <div class="btn-group">
        <button type="submit" class="submit-btn">
          <i class="fas fa-plus-circle"></i> Add Project
        </button>
        <button type="button" class="back-btn" onclick="window.history.back()">
          <i class="fas fa-arrow-left"></i> Back
        </button>
      </div>
    </form>
  </div>

  <script>
    // Subtopic mapping
    const subtopics = {
      "Computer Engineering": ["Java", "Machine Learning", "Python", "Database", "Full Stack"],
      "Electrical Engineering": ["Circuit Theory", "Power Systems", "Digital Logic", "Control Systems", "Machines"],
      "Mechanical Engineering": ["Thermodynamics", "Fluid Mechanics", "Design", "CAD/CAM", "Manufacturing"],
      "Civil Engineering": ["Surveying", "Structures", "Water Resources", "Geotech", "Construction"],
      "Electronics Engineering": ["Signals", "Embedded Systems", "Microprocessors", "VLSI", "Analog Electronics"],
      "Information Technology": ["Web Development", "Mobile Apps", "Networking", "Cybersecurity", "Cloud Computing"]
    };

    function updateSubtopics() {
      const departmentSelect = document.getElementById("department");
      const subTopicSelect = document.getElementById("subTopic");
      const department = departmentSelect.value;

      // Clear and re-populate subtopics
      subTopicSelect.innerHTML = '<option value="" disabled selected>Select sub-topic</option>';

      if (subtopics[department]) {
        subtopics[department].forEach(sub => {
          const option = document.createElement("option");
          option.value = sub;
          option.textContent = sub;
          subTopicSelect.appendChild(option);
        });
        // Enable the sub-topic select
        subTopicSelect.disabled = false;
      } else {
        // If no subtopics for the selected department, disable and show message
        subTopicSelect.innerHTML = '<option value="" disabled selected>No subtopics available</option>';
        subTopicSelect.disabled = true;
      }
    }

    // Form validation
    document.querySelector('.project-form').addEventListener('submit', function(e) {
      const submitBtn = this.querySelector('.submit-btn');
      const originalContent = submitBtn.innerHTML;
      
      // Show loading state
      submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Adding...';
      submitBtn.disabled = true;
      
      // Simple form validation
      const requiredFields = this.querySelectorAll('[required]');
      let isValid = true;
      
      requiredFields.forEach(field => {
        if (!field.value.trim() || (field.tagName === 'SELECT' && field.value === '')) {
          isValid = false;
          field.style.borderColor = '#dc3545';
          field.style.boxShadow = '0 0 0 3px rgba(220, 53, 69, 0.1), inset 0 1px 3px rgba(0, 0, 0, 0.05)';
          
          // Add shake animation
          field.style.animation = 'shake 0.5s';
          setTimeout(() => {
            field.style.animation = '';
          }, 500);
        } else {
          field.style.borderColor = '';
          field.style.boxShadow = '';
        }
      });
      
      // Check if subTopic is disabled but required
      const subTopicSelect = document.getElementById("subTopic");
      if (subTopicSelect.disabled) {
        // If subTopic is disabled, remove the required attribute temporarily
        subTopicSelect.removeAttribute('required');
      }
      
      if (!isValid) {
        e.preventDefault();
        submitBtn.innerHTML = originalContent;
        submitBtn.disabled = false;
        
        // Show error message
        showMessage('Please fill in all required fields', 'error');
      }
      
      // Re-enable button after 5 seconds if still disabled (in case of error)
      setTimeout(() => {
        if (submitBtn.disabled) {
          submitBtn.innerHTML = originalContent;
          submitBtn.disabled = false;
        }
      }, 5000);
    });

    function showMessage(text, type) {
      // Remove existing validation message
      const existingMsg = document.querySelector('.message.validation-error');
      if (existingMsg) existingMsg.remove();
      
      // Create new message
      const messageDiv = document.createElement('div');
      messageDiv.className = 'message ' + type + ' validation-error';
      
      // Use string concatenation instead of template literal with EL expressions
      var iconClass = type === 'error' ? 'exclamation-circle' : 'check-circle';
      messageDiv.innerHTML = '<i class="fas fa-' + iconClass + '"></i><span>' + text + '</span>';
      
      // Insert after header
      const formHeader = document.querySelector('.form-header');
      const existingSuccess = document.querySelector('.message.success');
      const existingError = document.querySelector('.message.error');
      
      if (existingSuccess || existingError) {
        // Insert after existing message
        (existingSuccess || existingError).parentNode.insertBefore(messageDiv, (existingSuccess || existingError).nextSibling);
      } else {
        // Insert after header
        formHeader.parentNode.insertBefore(messageDiv, formHeader.nextSibling);
      }
      
      // Auto remove after 5 seconds
      setTimeout(() => {
        if (messageDiv.parentNode) {
          messageDiv.style.opacity = '0';
          messageDiv.style.transform = 'translateY(-10px)';
          setTimeout(() => {
            if (messageDiv.parentNode) {
              messageDiv.parentNode.removeChild(messageDiv);
            }
          }, 300);
        }
      }, 5000);
    }

    // Add shake animation
    const styleSheet = document.createElement('style');
    styleSheet.textContent = `
      @keyframes shake {
        0%, 100% { transform: translateX(0); }
        10%, 30%, 50%, 70%, 90% { transform: translateX(-5px); }
        20%, 40%, 60%, 80% { transform: translateX(5px); }
      }
      
      .fa-spin {
        animation: spin 1s linear infinite;
      }
      
      @keyframes spin {
        0% { transform: rotate(0deg); }
        100% { transform: rotate(360deg); }
      }
    `;
    document.head.appendChild(styleSheet);

    // Clear validation on input
    document.querySelectorAll('.project-form [required]').forEach(input => {
      input.addEventListener('input', function() {
        this.style.borderColor = '';
        this.style.boxShadow = '';
      });
    });

    // Clear validation on select change
    document.querySelectorAll('.project-form select').forEach(select => {
      select.addEventListener('change', function() {
        this.style.borderColor = '';
        this.style.boxShadow = '';
      });
    });
  </script>

</body>
</html>