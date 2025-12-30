<%@ page import="java.util.*, bean.StudentBean" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>${topic} Quiz</title>
    <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@300;400;500;600;700&family=Playfair+Display:wght@500;600&family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
      :root {
        /* Color Palette */
        --primary: #6C63FF;
        --primary-light: rgba(108, 99, 255, 0.1);
        --primary-dark: #5A52E0;
        --secondary: #FF6584;
        --accent: #4ECDC4;
        --text: #2E3A59;
        --text-light: #8F9BB3;
        --text-lighter: #C5CEE0;
        --border: #E4E9F2;
        --border-light: #EDF1F7;
        --bg: #F7F8FA;
        --card-bg: #FFFFFF;
        --success: #2ECC71;
        --warning: #FF9F43;
        --danger: #FF4757;
        
        /* Typography */
        /*--font-main: 'Manrope', sans-serif;
        --font-accent: 'Playfair Display', serif;
        --font-heading: 'Poppins', sans-serif;
        
        /* Animation */
        --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
      }

      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }

      body {
        font-family: var(--font-main);
        color: var(--text);
        background-color: var(--bg);
        min-height: 100vh;
        line-height: 1.6;
        overflow-x: hidden;
      }

      .quiz-app {
        display: flex;
        min-height: 100vh;
      }

      /* Static Sidebar with light color */
      .quiz-sidebar {
        width: 350px;
        background: #f5f7ff;
        color: var(--text);
        padding: 40px;
        position: fixed;
        height: 100vh;
        display: flex;
        flex-direction: column;
        border-right: 2px solid #000000;
        z-index: 10;
      }

      .quiz-brand {
        display: flex;
        align-items: center;
        gap: 15px;
        margin-bottom: 50px;
      }

      .quiz-brand-icon {
        width: 50px;
        height: 50px;
        background: var(--primary);
        color: white;
        border-radius: 12px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1.5rem;
      }

      .quiz-brand-text {
        font-family: var(--font-heading);
        font-weight: 700;
        font-size: 1.5rem;
        color: var(--primary);
      }

      /* Timer Section */
      .timer-section {
        background: white;
        border-radius: 20px;
        padding: 25px;
        margin-bottom: 40px;
        text-align: center;
        border: 1px solid var(--border-light);
        box-shadow: 0 5px 15px rgba(0,0,0,0.05);
      }

      .timer-label {
        font-family: var(--font-heading);
        font-size: 1rem;
        color: var(--text-light);
        margin-bottom: 15px;
        display: block;
      }

      .timer-display {
        font-family: 'Courier New', monospace;
        font-size: 3.5rem;
        font-weight: 700;
        color: var(--primary);
        margin-bottom: 20px;
        letter-spacing: 2px;
        display: flex;
        justify-content: center;
        align-items: center;
        min-height: 80px;
        background: var(--bg);
        border-radius: 12px;
        padding: 10px;
      }

      /* Quiz Info */
      .quiz-info-card {
        background: white;
        border-radius: 20px;
        padding: 25px;
        margin-bottom: 30px;
        border: 1px solid var(--border-light);
        box-shadow: 0 5px 15px rgba(0,0,0,0.05);
      }

      .quiz-info-title {
        font-family: var(--font-heading);
        font-size: 1.1rem;
        margin-bottom: 20px;
        color: var(--primary);
        display: flex;
        align-items: center;
        gap: 10px;
      }

      .quiz-info-item {
        display: flex;
        justify-content: space-between;
        margin-bottom: 12px;
        font-size: 0.95rem;
      }

      .quiz-info-label {
        color: var(--text-light);
      }

      .quiz-info-value {
        color: var(--text);
        font-weight: 500;
      }

      /* Main Content */
      .quiz-content {
        flex: 1;
        margin-left: 350px;
        padding: 50px;
      }

      .quiz-header {
        margin-bottom: 40px;
      }

      .quiz-title {
        font-family: var(--font-accent);
        font-size: 2.5rem;
        font-weight: 600;
        color: var(--primary);
        position: relative;
        display: inline-block;
      }

      .quiz-title::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 0;
        width: 60px;
        height: 4px;
        background: var(--secondary);
        border-radius: 2px;
      }

      /* Questions */
      .question-container {
        background: white;
        border-radius: 20px;
        padding: 35px;
        box-shadow: 0 10px 30px rgba(0,0,0,0.05);
        margin-bottom: 30px;
      }

      .question-header {
        margin-bottom: 25px;
      }

      .question-number {
        font-family: var(--font-heading);
        font-size: 1.1rem;
        color: white;
        background: var(--primary);
        padding: 8px 18px;
        border-radius: 25px;
        display: inline-block;
      }

      .question-text {
        font-family: var(--font-heading);
        font-size: 1.3rem;
        font-weight: 500;
        margin-bottom: 30px;
        line-height: 1.6;
        color: var(--text);
      }

      /* Options */
      .options-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 20px;
      }

      .option-card {
        background: var(--bg);
        border-radius: 12px;
        padding: 25px;
        cursor: pointer;
        transition: var(--transition);
        border: 2px solid var(--border-light);
        position: relative;
        overflow: hidden;
      }

      .option-card:hover {
        border-color: var(--primary-light);
      }

      .option-input {
        position: absolute;
        opacity: 0;
      }

      .option-input:checked + .option-card {
        border-color: var(--primary);
        background: var(--primary-light);
      }

      .option-input:checked + .option-card::after {
        content: '';
        position: absolute;
        top: 15px;
        right: 15px;
        width: 25px;
        height: 25px;
        background: var(--primary);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-family: 'Font Awesome 6 Free';
        font-weight: 900;
        content: '\f00c';
        font-size: 0.9rem;
      }

      .option-label {
        font-family: var(--font-main);
        font-weight: 500;
        font-size: 1.05rem;
      }

      /* Submit Section */
      .submit-section {
        background: white;
        border-radius: 20px;
        padding: 35px;
        margin-top: 40px;
        text-align: center;
        box-shadow: 0 10px 30px rgba(0,0,0,0.05);
      }

      .submit-title {
        font-family: var(--font-heading);
        font-size: 1.3rem;
        margin-bottom: 25px;
        color: var(--text);
      }

      .submit-button {
        background: var(--primary);
        color: white;
        border: none;
        padding: 18px 45px;
        border-radius: 12px;
        font-family: var(--font-heading);
        font-weight: 600;
        font-size: 1.1rem;
        cursor: pointer;
        transition: var(--transition);
        display: inline-flex;
        align-items: center;
        gap: 12px;
      }

      .submit-button:hover {
        background: var(--primary-dark);
      }

      /* Time Warning */
      .time-warning {
        background: rgba(255, 159, 67, 0.1);
        border-left: 4px solid var(--warning);
        padding: 20px;
        border-radius: 12px;
        margin-bottom: 30px;
        display: flex;
        align-items: center;
        gap: 15px;
        color: var(--text);
        font-weight: 500;
        display: none;
      }

      .time-warning.show {
        display: flex;
      }

      /* Responsive */
      @media (max-width: 1200px) {
        .quiz-sidebar {
          width: 320px;
          padding: 30px;
        }
        
        .quiz-content {
          margin-left: 320px;
          padding: 40px;
        }
      }

      @media (max-width: 992px) {
        .quiz-app {
          flex-direction: column;
        }
        
        .quiz-sidebar {
          width: 100%;
          height: auto;
          position: relative;
          padding: 30px;
          flex-direction: row;
          align-items: center;
          justify-content: space-between;
          border-right: none;
          border-bottom: 1px solid #000000;
        }
        
        .quiz-brand {
          margin-bottom: 0;
        }
        
        .timer-section {
          margin-bottom: 0;
          width: 250px;
        }
        
        .quiz-content {
          margin-left: 0;
          padding: 30px;
        }
        
        .timer-display {
          font-size: 2.8rem;
          min-height: 70px;
        }
      }

      @media (max-width: 768px) {
        .quiz-sidebar {
          flex-direction: column;
          align-items: flex-start;
          padding: 25px;
        }
        
        .quiz-brand {
          margin-bottom: 25px;
        }
        
        .timer-section {
          width: 100%;
          margin-bottom: 25px;
        }
        
        .options-grid {
          grid-template-columns: 1fr;
        }
        
        .quiz-title {
          font-size: 2rem;
        }
        
        .timer-display {
          font-size: 2.5rem;
        }
      }

      @media (max-width: 480px) {
        .quiz-content {
          padding: 20px;
        }
        
        .question-container {
          padding: 25px;
        }
        
        .quiz-title {
          font-size: 1.8rem;
        }
        
        .question-text {
          font-size: 1.15rem;
        }
        
        .timer-display {
          font-size: 2.2rem;
          min-height: 60px;
        }
      }
    </style>
</head>
<body>
    <div class="quiz-app">
        <!-- Sidebar -->
        <div class="quiz-sidebar">
            <div class="quiz-brand">
                <div class="quiz-brand-icon">
                    <i class="fas fa-graduation-cap"></i>
                </div>
                <div class="quiz-brand-text">QuizMaster</div>
            </div>
            <div class="timer-section">
                <span class="timer-label">TIME REMAINING</span>
                <div class="timer-display" id="quiz-timer">10:00</div>
            </div>
            <div class="quiz-info-card">
                <div class="quiz-info-title">
                    <i class="fas fa-info-circle"></i>
                    QUIZ INFORMATION
                </div>
                <div class="quiz-info-item">
                    <span class="quiz-info-label">Topic:</span>
                    <span class="quiz-info-value">${topic}</span>
                </div>
                <div class="quiz-info-item">
                    <span class="quiz-info-label">Branch:</span>
                    <span class="quiz-info-value">${branch}</span>
                </div>
                <div class="quiz-info-item">
                    <span class="quiz-info-label">Semester:</span>
                    <span class="quiz-info-value">${semester}</span>
                </div>
                <div class="quiz-info-item">
                    <span class="quiz-info-label">Questions:</span>
                    <span class="quiz-info-value"><%= ((List<StudentBean>) request.getAttribute("questions")).size() %></span>
                </div>
            </div>
        </div>

        <!-- Main Quiz Content -->
        <div class="quiz-content">
            <div class="quiz-header">
                <h1 class="quiz-title">${topic} Quiz</h1>
            </div>
            <div class="time-warning" id="time-warning">
                <i class="fas fa-exclamation-triangle"></i>
                <span>Time is running out! Please submit your answers soon.</span>
            </div>

            <form action="SubmitQuizServlet" method="post" id="quiz-form">
                <!-- ✅ Include topicId -->
                <input type="hidden" name="topicId" value="${topicId}">

                <%
                    List<StudentBean> questions = (List<StudentBean>) request.getAttribute("questions");
                    int count = 1;
                    for (StudentBean q : questions) {
                %>
                <div class="question-container">
                    <div class="question-header">
                        <div class="question-number">Question <%= count %></div>
                    </div>
                    <div class="question-text"><%= q.getQuestionText() %></div>
                    <div class="options-grid">
                        <input type="radio" name="q<%= q.getQuestionId() %>" id="q<%= q.getQuestionId() %>_a" value="A" required class="option-input">
                        <label for="q<%= q.getQuestionId() %>_a" class="option-card">
                            <div class="option-label"><%= q.getOptionA() %></div>
                        </label>
                        <input type="radio" name="q<%= q.getQuestionId() %>" id="q<%= q.getQuestionId() %>_b" value="B" class="option-input">
                        <label for="q<%= q.getQuestionId() %>_b" class="option-card">
                            <div class="option-label"><%= q.getOptionB() %></div>
                        </label>
                        <input type="radio" name="q<%= q.getQuestionId() %>" id="q<%= q.getQuestionId() %>_c" value="C" class="option-input">
                        <label for="q<%= q.getQuestionId() %>_c" class="option-card">
                            <div class="option-label"><%= q.getOptionC() %></div>
                        </label>
                        <input type="radio" name="q<%= q.getQuestionId() %>" id="q<%= q.getQuestionId() %>_d" value="D" class="option-input">
                        <label for="q<%= q.getQuestionId() %>_d" class="option-card">
                            <div class="option-label"><%= q.getOptionD() %></div>
                        </label>
                    </div>
                    <input type="hidden" name="questionIds" value="<%= q.getQuestionId() %>">
                </div>
                <% count++; } %>

                <div class="submit-section">
                    <div class="submit-title">Ready to submit your answers?</div>
                    <button type="submit" class="submit-button">
                        <i class="fas fa-paper-plane"></i> Submit Quiz
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
    document.addEventListener('DOMContentLoaded', function() {
        const quizForm = document.getElementById('quiz-form');
        const timerDisplay = document.getElementById('quiz-timer');
        const timeWarning = document.getElementById('time-warning');
        let timeLeft = 600;
        const formatTime = (seconds) => {
            const mins = Math.floor(seconds / 60);
            const secs = Math.floor(seconds % 60);
            return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
        };
        timerDisplay.textContent = formatTime(timeLeft);
        const timer = setInterval(() => {
            timeLeft--;
            timerDisplay.textContent = formatTime(timeLeft);
            if (timeLeft <= 120) {
                timeWarning.classList.add('show');
                timerDisplay.style.color = 'var(--warning)';
            }
            if (timeLeft <= 60) {
                timerDisplay.style.color = 'var(--danger)';
            }
            if (timeLeft <= 0) {
                clearInterval(timer);
                timerDisplay.textContent = "00:00";
                quizForm.submit();
            }
        }, 1000);
        quizForm.addEventListener('submit', function(e) {
            if (timeLeft <= 0) {
                e.preventDefault();
            }
        });
    });
    </script>
</body>
</html>