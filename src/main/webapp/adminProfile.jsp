<%@ page import="bean.StudentBean" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Profile</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #3a5fce;
            --primary-dark: #2c4cb2;
            --primary-light: #e8efff;
            --secondary: #5c6bc0;
            --accent: #4285f4;
            --success: #34a853;
            --danger: #ea4335;
            --warning: #fbbc05;
            --info: #5c6bc0;
            --light: #f8f9fa;
            --dark: #1a1d21;
            --darker: #121212;
            --text-primary: #202124;
            --text-secondary: #5f6368;
            --text-light: #80868b;
            --card-bg: #ffffff;
            --card-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            --border-radius: 12px;
            --border-radius-sm: 8px;
            --transition: all 0.25s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', 'SF Pro Display', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: #f5f7fa;
            min-height: 100vh;
            padding: 20px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: var(--text-primary);
            line-height: 1.6;
            background-image: 
                radial-gradient(circle at 15% 50%, rgba(232, 239, 255, 0.5) 0%, transparent 25%),
                radial-gradient(circle at 85% 30%, rgba(232, 239, 255, 0.4) 0%, transparent 25%);
        }

        .container {
            width: 90%;
            max-width: 900px;
            background: var(--card-bg);
            padding: 40px;
            border-radius: var(--border-radius);
            box-shadow: var(--card-shadow);
            animation: fadeIn 0.6s ease-out;
            position: relative;
            overflow: hidden;
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 6px;
            background: linear-gradient(90deg, var(--primary), var(--secondary));
            border-radius: var(--border-radius) var(--border-radius) 0 0;
        }

        @keyframes fadeIn {
            from { 
                opacity: 0; 
                transform: translateY(20px); 
            }
            to { 
                opacity: 1; 
                transform: translateY(0); 
            }
        }

        h2 {
            text-align: center;
            margin-bottom: 35px;
            color: var(--primary-dark);
            font-size: 2.2rem;
            position: relative;
            padding-bottom: 15px;
            font-weight: 700;
        }

        h2::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 80px;
            height: 4px;
            background: var(--primary);
            border-radius: 2px;
        }

        h2 i {
            margin-right: 12px;
            color: var(--primary);
        }

        .form-container {
            margin-bottom: 20px;
            transition: var(--transition);
        }

        .form-container:hover {
            transform: translateY(-2px);
        }

        .form-group {
            display: flex;
            align-items: center;
            background: white;
            padding: 18px 20px;
            border-radius: var(--border-radius-sm);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
            border-left: 4px solid var(--primary);
        }

        .form-group::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(to right, rgba(58, 95, 206, 0.03), transparent);
            pointer-events: none;
        }

        .form-group:hover {
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
        }

        label {
            font-weight: 600;
            width: 200px;
            color: var(--text-primary);
            font-size: 1rem;
            display: flex;
            align-items: center;
        }

        label i {
            margin-right: 10px;
            width: 22px;
            text-align: center;
            color: var(--primary);
            font-size: 1.1rem;
        }

        input {
            flex: 1;
            padding: 12px 16px;
            border-radius: var(--border-radius-sm);
            border: 1px solid #e0e0e0;
            background: #fafafa;
            font-size: 1rem;
            transition: var(--transition);
            font-family: inherit;
        }

        input:focus {
            outline: none;
            border-color: var(--primary);
            background: #fff;
            box-shadow: 0 0 0 3px rgba(58, 95, 206, 0.15);
        }

        input:disabled {
            background: #f5f5f5;
            color: var(--text-secondary);
            cursor: not-allowed;
            border-color: #e8e8e8;
        }

        .button-group {
            display: flex;
            margin-left: 15px;
        }

        .btn {
            padding: 10px 18px;
            border: none;
            border-radius: var(--border-radius-sm);
            cursor: pointer;
            margin-left: 10px;
            font-size: 0.9rem;
            font-weight: 600;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
        }

        .btn i {
            margin-right: 6px;
            font-size: 1rem;
        }

        .btn-edit {
            background: var(--primary);
            color: white;
        }

        .btn-edit:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(58, 95, 206, 0.2);
        }

        .btn-save {
            background: var(--success);
            color: white;
            display: none;
        }

        .btn-save:hover {
            background: #2d9547;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(52, 168, 83, 0.2);
        }

        .btn-cancel {
            background: var(--danger);
            color: white;
            display: none;
            margin-left: 8px;
        }

        .btn-cancel:hover {
            background: #d93b2e;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(234, 67, 53, 0.2);
        }

        .btn-dashboard {
            background: var(--primary);
            color: white;
            padding: 12px 25px;
            margin-top: 30px;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            border-radius: 6px;
            font-weight: 600;
            transition: var(--transition);
            box-shadow: 0 3px 8px rgba(58, 95, 206, 0.2);
        }

        .btn-dashboard:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 5px 12px rgba(58, 95, 206, 0.25);
        }

        .btn-dashboard i {
            margin-right: 8px;
            transition: var(--transition);
        }

        .btn-dashboard:hover i {
            transform: translateX(-3px);
        }

        .message {
            text-align: center;
            color: var(--success);
            margin-bottom: 25px;
            font-weight: 600;
            padding: 15px;
            background: rgba(52, 168, 83, 0.1);
            border-radius: var(--border-radius-sm);
            border-left: 4px solid var(--success);
            animation: slideIn 0.5s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .message i {
            margin-right: 10px;
            font-size: 1.2rem;
        }

        .error {
            text-align: center;
            color: var(--danger);
            margin-bottom: 25px;
            font-weight: 600;
            padding: 15px;
            background: rgba(234, 67, 53, 0.1);
            border-radius: var(--border-radius-sm);
            border-left: 4px solid var(--danger);
            animation: shake 0.5s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .error i {
            margin-right: 10px;
            font-size: 1.2rem;
        }

        @keyframes slideIn {
            from { 
                opacity: 0; 
                transform: translateY(-15px); 
            }
            to { 
                opacity: 1; 
                transform: translateY(0); 
            }
        }

        @keyframes shake {
            0% { transform: translateX(0); }
            20% { transform: translateX(-8px); }
            40% { transform: translateX(8px); }
            60% { transform: translateX(-8px); }
            80% { transform: translateX(8px); }
            100% { transform: translateX(0); }
        }

        .dashboard-container {
            text-align: center;
            margin-top: 30px;
            position: relative;
        }

        .dashboard-container::before {
            content: '';
            position: absolute;
            top: -15px;
            left: 50%;
            transform: translateX(-50%);
            width: 40%;
            height: 1px;
            background: linear-gradient(to right, transparent, rgba(58, 95, 206, 0.2), transparent);
        }

        /* Responsive design */
        @media (max-width: 992px) {
            .container {
                width: 95%;
                padding: 30px;
            }
        }

        @media (max-width: 768px) {
            .container {
                padding: 25px 20px;
                width: 100%;
            }
            
            h2 {
                font-size: 1.8rem;
                margin-bottom: 25px;
            }
            
            .form-group {
                flex-direction: column;
                align-items: flex-start;
                padding: 20px;
            }
            
            label {
                width: 100%;
                margin-bottom: 12px;
                font-size: 1rem;
            }
            
            input {
                width: 100%;
                margin-bottom: 12px;
                padding: 10px 14px;
            }
            
            .button-group {
                width: 100%;
                justify-content: flex-start;
                margin-left: 0;
            }
            
            .btn {
                margin-left: 0;
                margin-right: 10px;
                padding: 9px 16px;
            }
        }

        @media (max-width: 480px) {
            .button-group {
                flex-wrap: wrap;
            }
            
            .btn {
                margin-bottom: 8px;
                width: 100%;
                justify-content: center;
            }
            
            .btn-dashboard {
                width: 100%;
                justify-content: center;
            }
        }

        /* Focus animation for input fields */
        input:focus {
            animation: input-pulse 1.5s infinite;
        }

        @keyframes input-pulse {
            0% { box-shadow: 0 0 0 0 rgba(58, 95, 206, 0.15); }
            70% { box-shadow: 0 0 0 8px rgba(58, 95, 206, 0); }
            100% { box-shadow: 0 0 0 0 rgba(58, 95, 206, 0); }
        }

        /* Loading bar for form submission */
        .form-loading {
            position: absolute;
            bottom: 0;
            left: 0;
            height: 2px;
            width: 0%;
            background: var(--primary);
            border-radius: 0 0 var(--border-radius-sm) var(--border-radius-sm);
            transition: width 0.3s ease;
        }

        form:has(button[type="submit"]:hover) .form-loading {
            width: 100%;
        }
        
        /* Subtle hover effect for form containers */
        .form-container:hover .form-group {
            transform: translateY(-2px);
        }
        
        /* Profile header with avatar */
        .profile-header {
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 30px;
        }
        
        .avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 20px;
            border: 3px solid var(--primary);
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
        }
        
        .avatar i {
            font-size: 2.5rem;
            color: var(--primary);
        }
        
        .profile-info {
            display: flex;
            flex-direction: column;
        }
        
        .profile-name {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-dark);
        }
        
        .profile-role {
            color: var(--text-secondary);
            font-size: 1rem;
        }
    </style>
</head>
<body>
<%
    StudentBean admin = (StudentBean) session.getAttribute("admin");
    if (admin == null) {
        response.sendRedirect("a_login.html");
        return;
    }
    
    String message = (String) request.getAttribute("message");
    String error = (String) request.getAttribute("error");
%>

<div class="container">
    <div class="profile-header">
        <div class="avatar">
            <i class="fas fa-user-cog"></i>
        </div>
        <div class="profile-info">
            <div class="profile-name"><%= admin.getFullName() != null ? admin.getFullName() : "Administrator" %></div>
            <div class="profile-role"><%= admin.getDesignation() != null ? admin.getDesignation() : "System Administrator" %></div>
        </div>
    </div>
    
    <h2><i class="fas fa-user-edit"></i> Profile Settings</h2>
    
    <% if (message != null) { %>
        <div class="message"><i class="fas fa-check-circle"></i> <%= message %></div>
    <% } %>
    
    <% if (error != null) { %>
        <div class="error"><i class="fas fa-exclamation-circle"></i> <%= error %></div>
    <% } %>

    <!-- Full Name Form -->
    <form action="UpdateAdminProfileServlet" method="post" class="form-container">
        <input type="hidden" name="adminId" value="<%= admin.getAdminId() %>">
        <input type="hidden" name="fieldName" value="fullName">
        
        <div class="form-group">
            <label><i class="fas fa-signature"></i> Full Name</label>
            <input type="text" id="fullName" name="fullName" value="<%= admin.getFullName() != null ? admin.getFullName() : "" %>" disabled>
            <div class="button-group">
                <button type="button" id="fullName_edit" class="btn btn-edit"><i class="fas fa-edit"></i> Edit</button>
                <button type="submit" id="fullName_save" class="btn btn-save"><i class="fas fa-save"></i> Save</button>
                <button type="button" id="fullName_cancel" class="btn btn-cancel"><i class="fas fa-times"></i> Cancel</button>
            </div>
            <div class="form-loading"></div>
        </div>
    </form>

    <!-- Designation Form -->
    <form action="UpdateAdminProfileServlet" method="post" class="form-container">
        <input type="hidden" name="adminId" value="<%= admin.getAdminId() %>">
        <input type="hidden" name="fieldName" value="designation">
        
        <div class="form-group">
            <label><i class="fas fa-briefcase"></i> Designation</label>
            <input type="text" id="designation" name="designation" value="<%= admin.getDesignation() != null ? admin.getDesignation() : "" %>" disabled>
            <div class="button-group">
                <button type="button" id="designation_edit" class="btn btn-edit"><i class="fas fa-edit"></i> Edit</button>
                <button type="submit" id="designation_save" class="btn btn-save"><i class="fas fa-save"></i> Save</button>
                <button type="button" id="designation_cancel" class="btn btn-cancel"><i class="fas fa-times"></i> Cancel</button>
            </div>
            <div class="form-loading"></div>
        </div>
    </form>

    <!-- Department Form -->
    <form action="UpdateAdminProfileServlet" method="post" class="form-container">
        <input type="hidden" name="adminId" value="<%= admin.getAdminId() %>">
        <input type="hidden" name="fieldName" value="department">
        
        <div class="form-group">
            <label><i class="fas fa-building"></i> Department</label>
            <input type="text" id="department" name="department" value="<%= admin.getDepartment() != null ? admin.getDepartment() : "" %>" disabled>
            <div class="button-group">
                <button type="button" id="department_edit" class="btn btn-edit"><i class="fas fa-edit"></i> Edit</button>
                <button type="submit" id="department_save" class="btn btn-save"><i class="fas fa-save"></i> Save</button>
                <button type="button" id="department_cancel" class="btn btn-cancel"><i class="fas fa-times"></i> Cancel</button>
            </div>
            <div class="form-loading"></div>
        </div>
    </form>

    <!-- Mobile Number Form -->
    <form action="UpdateAdminProfileServlet" method="post" class="form-container">
        <input type="hidden" name="adminId" value="<%= admin.getAdminId() %>">
        <input type="hidden" name="fieldName" value="mobileNumber">
        
        <div class="form-group">
            <label><i class="fas fa-mobile-alt"></i> Mobile Number</label>
            <input type="text" id="mobileNumber" name="mobileNumber" value="<%= admin.getMobileNumber() != null ? admin.getMobileNumber() : "" %>" disabled>
            <div class="button-group">
                <button type="button" id="mobileNumber_edit" class="btn btn-edit"><i class="fas fa-edit"></i> Edit</button>
                <button type="submit" id="mobileNumber_save" class="btn btn-save"><i class="fas fa-save"></i> Save</button>
                <button type="button" id="mobileNumber_cancel" class="btn btn-cancel"><i class="fas fa-times"></i> Cancel</button>
            </div>
            <div class="form-loading"></div>
        </div>
    </form>

    <!-- Institutional Email Form -->
    <form action="UpdateAdminProfileServlet" method="post" class="form-container">
        <input type="hidden" name="adminId" value="<%= admin.getAdminId() %>">
        <input type="hidden" name="fieldName" value="institutionalEmail">
        
        <div class="form-group">
            <label><i class="fas fa-envelope"></i> Institutional Email</label>
            <input type="email" id="institutionalEmail" name="institutionalEmail" value="<%= admin.getInstitutionalEmail() != null ? admin.getInstitutionalEmail() : "" %>" disabled>
            <div class="button-group">
                <button type="button" id="institutionalEmail_edit" class="btn btn-edit"><i class="fas fa-edit"></i> Edit</button>
                <button type="submit" id="institutionalEmail_save" class="btn btn-save"><i class="fas fa-save"></i> Save</button>
                <button type="button" id="institutionalEmail_cancel" class="btn btn-cancel"><i class="fas fa-times"></i> Cancel</button>
            </div>
            <div class="form-loading"></div>
        </div>
    </form>

    <!-- Address Form -->
    <form action="UpdateAdminProfileServlet" method="post" class="form-container">
        <input type="hidden" name="adminId" value="<%= admin.getAdminId() %>">
        <input type="hidden" name="fieldName" value="address">
        
        <div class="form-group">
            <label><i class="fas fa-map-marker-alt"></i> Address</label>
            <input type="text" id="address" name="address" value="<%= admin.getAddress() != null ? admin.getAddress() : "" %>" disabled>
            <div class="button-group">
                <button type="button" id="address_edit" class="btn btn-edit"><i class="fas fa-edit"></i> Edit</button>
                <button type="submit" id="address_save" class="btn btn-save"><i class="fas fa-save"></i> Save</button>
                <button type="button" id="address_cancel" class="btn btn-cancel"><i class="fas fa-times"></i> Cancel</button>
            </div>
            <div class="form-loading"></div>
        </div>
    </form>

    <div class="dashboard-container">
        <a href="a_dashboard.jsp" class="btn-dashboard"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
    </div>
</div>

<script>
    // Add event listeners to all edit buttons
    document.querySelectorAll('.btn-edit').forEach(button => {
        button.addEventListener('click', function() {
            const fieldId = this.id.replace('_edit', '');
            enableField(fieldId);
        });
    });

    // Add event listeners to all cancel buttons
    document.querySelectorAll('.btn-cancel').forEach(button => {
        button.addEventListener('click', function() {
            const fieldId = this.id.replace('_cancel', '');
            cancelEdit(fieldId);
        });
    });

    function enableField(fieldId) {
        const input = document.getElementById(fieldId);
        const saveBtn = document.getElementById(fieldId + "_save");
        const editBtn = document.getElementById(fieldId + "_edit");
        const cancelBtn = document.getElementById(fieldId + "_cancel");

        input.disabled = false;
        saveBtn.style.display = "inline-block";
        cancelBtn.style.display = "inline-block";
        editBtn.style.display = "none";
        input.focus();
    }
    
    function cancelEdit(fieldId) {
        const input = document.getElementById(fieldId);
        const saveBtn = document.getElementById(fieldId + "_save");
        const editBtn = document.getElementById(fieldId + "_edit");
        const cancelBtn = document.getElementById(fieldId + "_cancel");

        input.disabled = true;
        saveBtn.style.display = "none";
        cancelBtn.style.display = "none";
        editBtn.style.display = "inline-block";
        
        // Reset to original value
        input.value = input.defaultValue;
    }
</script>
</body>
</html>