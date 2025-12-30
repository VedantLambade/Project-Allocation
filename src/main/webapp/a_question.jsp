<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Add Question</title>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
  <link rel="stylesheet" href="a_questions.css"> <!-- Your custom CSS -->
</head>
<body>

<%
    String topicId = request.getParameter("topicId");
    if (topicId == null || topicId.isEmpty()) {
%>
    <script>alert("No topicId provided in the URL!");</script>
<%
        topicId = "0"; // fallback or safe default
    }
%>

<div class="form-container">
  <form class="question-form" action="AddQuestionServlet" method="post" onsubmit="return validateForm()">
    <div class="form-header">
      <div class="icon">
        <i class="fas fa-question-circle"></i>
      </div>
      <h2>Add New Question</h2>
    </div>

    <!-- Hidden topicId and action inputs -->
    <input type="hidden" name="topicId" id="topicId" value="<%= topicId %>">
    <input type="hidden" name="action" id="action">

    <div class="form-group">
      <label for="question_text"><i class="fas fa-question"></i> Question Text:</label>
      <i class="fas fa-align-left input-icon"></i>
      <textarea name="question_text" id="question_text" required></textarea>
    </div>

    <div class="form-group">
      <label><i class="fas fa-list-ol"></i> Options:</label>
      <div class="options-container">
        <div class="option-group">
          <span class="option-letter">A</span>
          <input type="text" name="option_a" id="option_a" placeholder="Option A" required>
        </div>
        <div class="option-group">
          <span class="option-letter">B</span>
          <input type="text" name="option_b" id="option_b" placeholder="Option B" required>
        </div>
        <div class="option-group">
          <span class="option-letter">C</span>
          <input type="text" name="option_c" id="option_c" placeholder="Option C" required>
        </div>
        <div class="option-group">
          <span class="option-letter">D</span>
          <input type="text" name="option_d" id="option_d" placeholder="Option D" required>
        </div>
      </div>
    </div>

    <div class="form-group">
      <div class="correct-option-selector">
        <label for="correct_option"><i class="fas fa-check-circle"></i> Correct Answer:</label>
        <select name="correct_option" id="correct_option" required>
          <option value="" disabled selected>Select correct option</option>
          <option value="A">Option A</option>
          <option value="B">Option B</option>
          <option value="C">Option C</option>
          <option value="D">Option D</option>
        </select>
      </div>
    </div>

    <div class="btn-group">
      <button type="submit" class="submit-btn" onclick="setAction('next')">
        <i class="fas fa-plus-circle"></i> Add Next Question
      </button>

      <button type="button" class="back-btn" onclick="window.history.back()">
        <i class="fas fa-arrow-left"></i> Back
      </button>

      <button type="submit" class="back-btn" onclick="setAction('dashboard')">
        <i class="fas fa-arrow-left"></i> Back to Dashboard
      </button>
    </div>
  </form>
</div>

<script>
  function setAction(actionType) {
    document.getElementById("action").value = actionType;

    // If the action is 'dashboard', redirect without submitting the form
    if (actionType === 'dashboard') {
      window.location.href = 'a_dashboard.jsp';
    }
  }

  function validateForm() {
    const questionText = document.getElementById('question_text').value.trim();
    const optionA = document.getElementById('option_a').value.trim();
    const optionB = document.getElementById('option_b').value.trim();
    const optionC = document.getElementById('option_c').value.trim();
    const optionD = document.getElementById('option_d').value.trim();
    const correctOption = document.getElementById('correct_option').value;

    if (!questionText || !optionA || !optionB || !optionC || !optionD || !correctOption) {
      alert('Please fill in all fields');
      return false;
    }

    return true;
  }
</script>

</body>
</html>
