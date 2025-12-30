<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="jakarta.servlet.http.*, jakarta.servlet.*" %>
<%@ page session="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quiz Submitted Successfully!</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #6C63FF;
            --primary-light: rgba(108, 99, 255, 0.2);
            --primary-dark: #5A52E0;
            --secondary: #FF6584;
            --accent: #4ECDC4;
            --success: #2ECC71;
            --text: #2E3A59;
            --text-light: #8F9BB3;
            --card-bg: rgba(255, 255, 255, 0.95);
            --transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }
        
        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #6C63FF 0%, #4ECDC4 100%);
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
            color: var(--text);
            position: relative;
            overflow: hidden;
        }
        
        /* Animated background elements */
        .floating-shapes {
            position: absolute;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
            z-index: -1;
        }
        
        .shape {
            position: absolute;
            border-radius: 50%;
            opacity: 0.3;
            animation: float 15s infinite linear;
        }
        
        .shape:nth-child(1) {
            width: 80px;
            height: 80px;
            background: var(--primary);
            top: 10%;
            left: 20%;
            animation-delay: 0s;
            animation-duration: 25s;
        }
        
        .shape:nth-child(2) {
            width: 120px;
            height: 120px;
            background: var(--secondary);
            top: 70%;
            left: 80%;
            animation-delay: -5s;
            animation-duration: 20s;
        }
        
        .shape:nth-child(3) {
            width: 60px;
            height: 60px;
            background: var(--accent);
            top: 60%;
            left: 10%;
            animation-delay: -10s;
            animation-duration: 30s;
        }
        
        .shape:nth-child(4) {
            width: 100px;
            height: 100px;
            background: var(--success);
            top: 20%;
            left: 70%;
            animation-delay: -7s;
            animation-duration: 22s;
        }
        
        /* Confetti container */
        #confetti-canvas {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: -1;
        }
        
        .thankyou-container {
            position: relative;
            width: 100%;
            max-width: 600px;
            perspective: 1000px;
        }
        
        .thankyou-box {
            background: var(--card-bg);
            padding: 50px 40px;
            border-radius: 24px;
            text-align: center;
            box-shadow: 
                0 25px 50px rgba(0, 0, 0, 0.15),
                0 0 0 1px rgba(255, 255, 255, 0.3);
            backdrop-filter: blur(12px);
            width: 100%;
            position: relative;
            overflow: hidden;
            animation: cardAppear 0.8s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards;
            transform-style: preserve-3d;
            opacity: 0;
            transform: translateY(50px) rotateX(15deg);
        }
        
        .thankyou-box::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: linear-gradient(
                45deg,
                transparent, 
                rgba(255, 255, 255, 0.15), 
                transparent
            );
            transform: rotate(45deg);
            animation: shimmer 6s infinite linear;
            z-index: 0;
        }
        
        .thankyou-box > * {
            position: relative;
            z-index: 2;
        }
        
        .icon-container {
            width: 120px;
            height: 120px;
            margin: 0 auto 25px;
            position: relative;
            animation: iconBounce 1s 0.5s both;
        }
        
        .icon-circle {
            position: absolute;
            width: 100%;
            height: 100%;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 50px;
            color: var(--primary);
            box-shadow: 0 10px 30px rgba(108, 99, 255, 0.25);
            animation: pulse 2s infinite;
        }
        
        .icon-circle::after {
            content: '';
            position: absolute;
            width: 130%;
            height: 130%;
            border-radius: 50%;
            border: 2px solid var(--primary);
            opacity: 0.3;
            animation: ripple 2s infinite;
        }
        
        .thankyou-box h1 {
            color: var(--primary);
            margin-bottom: 20px;
            font-size: 2.8rem;
            font-weight: 800;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            animation: textReveal 0.8s 0.7s both;
        }
        
        .thankyou-box p {
            font-size: 1.3rem;
            margin: 15px 0;
            color: var(--text);
            animation: textReveal 0.8s 0.9s both;
        }
        
        .score-display {
            display: inline-flex;
            align-items: center;
            background: var(--primary-light);
            padding: 15px 30px;
            border-radius: 50px;
            margin: 25px 0;
            font-weight: 700;
            color: var(--primary);
            font-size: 1.4rem;
            animation: scoreReveal 0.8s 1.1s both;
            box-shadow: 0 8px 20px rgba(108, 99, 255, 0.2);
            position: relative;
            overflow: hidden;
        }
        
        .score-display::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.5), transparent);
            transform: translateX(-100%);
        }
        
        .score-display.animate::before {
            animation: shine 1.5s infinite;
        }
        
        .dashboard-btn {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            border: none;
            padding: 18px 40px;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 600;
            font-size: 1.2rem;
            display: inline-flex;
            align-items: center;
            gap: 12px;
            margin-top: 30px;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 
                0 12px 25px rgba(108, 99, 255, 0.35),
                0 0 0 1px rgba(255, 255, 255, 0.2) inset;
            position: relative;
            overflow: hidden;
            animation: buttonReveal 0.8s 1.3s both;
            transform: translateY(20px);
            opacity: 0;
        }
        
        .dashboard-btn:hover {
            transform: translateY(-5px);
            box-shadow: 
                0 18px 30px rgba(108, 99, 255, 0.45),
                0 0 0 1px rgba(255, 255, 255, 0.2) inset;
        }
        
        .dashboard-btn:active {
            transform: translateY(0);
        }
        
        .dashboard-btn::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.3), transparent);
            transform: translateX(-100%);
        }
        
        .dashboard-btn:hover::after {
            animation: shine 1.5s infinite;
        }
        
        .celebration-text {
            position: absolute;
            font-size: 10rem;
            font-weight: 800;
            color: rgba(255, 255, 255, 0.03);
            z-index: -1;
            user-select: none;
        }
        
        .celebration-text:nth-child(1) {
            top: -40px;
            left: -30px;
            transform: rotate(-15deg);
        }
        
        .celebration-text:nth-child(2) {
            bottom: -30px;
            right: -20px;
            transform: rotate(10deg);
        }
        
        /* Animations */
        @keyframes cardAppear {
            to {
                opacity: 1;
                transform: translateY(0) rotateX(0);
            }
        }
        
        @keyframes iconBounce {
            0% {
                transform: scale(0);
                opacity: 0;
            }
            50% {
                transform: scale(1.2);
            }
            70% {
                transform: scale(0.9);
            }
            100% {
                transform: scale(1);
                opacity: 1;
            }
        }
        
        @keyframes pulse {
            0% {
                box-shadow: 0 0 0 0 rgba(108, 99, 255, 0.4);
            }
            70% {
                box-shadow: 0 0 0 20px rgba(108, 99, 255, 0);
            }
            100% {
                box-shadow: 0 0 0 0 rgba(108, 99, 255, 0);
            }
        }
        
        @keyframes ripple {
            0% {
                transform: scale(1);
                opacity: 0.5;
            }
            100% {
                transform: scale(1.5);
                opacity: 0;
            }
        }
        
        @keyframes textReveal {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        @keyframes scoreReveal {
            0% {
                opacity: 0;
                transform: scale(0.8) rotate(-10deg);
            }
            50% {
                transform: scale(1.1) rotate(5deg);
            }
            100% {
                opacity: 1;
                transform: scale(1) rotate(0);
            }
        }
        
        @keyframes buttonReveal {
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        @keyframes float {
            0% {
                transform: translateY(0) rotate(0deg);
            }
            50% {
                transform: translateY(-20px) rotate(10deg);
            }
            100% {
                transform: translateY(0) rotate(0deg);
            }
        }
        
        @keyframes shimmer {
            0% { transform: translateX(-100%) rotate(45deg); }
            100% { transform: translateX(100%) rotate(45deg); }
        }
        
        @keyframes shine {
            0% { transform: translateX(-100%); }
            20% { transform: translateX(100%); }
            100% { transform: translateX(100%); }
        }
        
        /* Responsive adjustments */
        @media (max-width: 600px) {
            .thankyou-box {
                padding: 40px 25px;
            }
            
            .icon-container {
                width: 100px;
                height: 100px;
            }
            
            .icon-circle {
                font-size: 40px;
            }
            
            .thankyou-box h1 {
                font-size: 2.2rem;
            }
            
            .thankyou-box p {
                font-size: 1.1rem;
            }
            
            .score-display {
                font-size: 1.2rem;
                padding: 12px 25px;
            }
            
            .dashboard-btn {
                padding: 15px 30px;
                font-size: 1.1rem;
            }
            
            .celebration-text {
                font-size: 7rem;
            }
        }
    </style>
</head>
<body>
    <div class="floating-shapes">
        <div class="shape"></div>
        <div class="shape"></div>
        <div class="shape"></div>
        <div class="shape"></div>
    </div>
    
    <canvas id="confetti-canvas"></canvas>
    
    <div class="thankyou-container">
        <div class="thankyou-box">
            <span class="celebration-text">SUCCESS</span>
            <span class="celebration-text">WELL DONE</span>
            
            <div class="icon-container">
                <div class="icon-circle">
                    <i class="fas fa-trophy"></i>
                </div>
            </div>
            
            <h1>Congratulations, ${sessionScope.studentName}!</h1>
            <p>Your quiz has been submitted successfully.</p>
            
            <div class="score-display">
                <strong>Score: ${sessionScope.quizScore} / ${sessionScope.totalQuestions}</strong>
            </div>
            
            <a href="s_dashboard.jsp" class="dashboard-btn">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Add animation to score display
            const scoreDisplay = document.querySelector('.score-display');
            setTimeout(() => {
                scoreDisplay.classList.add('animate');
            }, 1500);
            
            // Simple confetti effect
            const confettiCanvas = document.getElementById('confetti-canvas');
            const ctx = confettiCanvas.getContext('2d');
            confettiCanvas.width = window.innerWidth;
            confettiCanvas.height = window.innerHeight;
            
            const confettiParticles = [];
            const colors = ['#6C63FF', '#4ECDC4', '#FF6584', '#2ECC71', '#FF9F43'];
            
            // Create confetti particles
            for (let i = 0; i < 150; i++) {
                confettiParticles.push({
                    x: Math.random() * confettiCanvas.width,
                    y: -Math.random() * confettiCanvas.height,
                    size: Math.random() * 8 + 2,
                    speed: Math.random() * 3 + 2,
                    color: colors[Math.floor(Math.random() * colors.length)],
                    rotation: Math.random() * 360,
                    rotationSpeed: Math.random() * 5 - 2.5
                });
            }
            
            // Draw confetti
            function drawConfetti() {
                ctx.clearRect(0, 0, confettiCanvas.width, confettiCanvas.height);
                
                confettiParticles.forEach(particle => {
                    ctx.save();
                    ctx.translate(particle.x, particle.y);
                    ctx.rotate(particle.rotation * Math.PI / 180);
                    
                    ctx.fillStyle = particle.color;
                    ctx.fillRect(-particle.size / 2, -particle.size / 2, particle.size, particle.size);
                    
                    ctx.restore();
                    
                    particle.y += particle.speed;
                    particle.rotation += particle.rotationSpeed;
                    
                    if (particle.y > confettiCanvas.height) {
                        particle.y = -particle.size;
                        particle.x = Math.random() * confettiCanvas.width;
                    }
                });
                
                requestAnimationFrame(drawConfetti);
            }
            
            drawConfetti();
            
            // Handle window resize
            window.addEventListener('resize', function() {
                confettiCanvas.width = window.innerWidth;
                confettiCanvas.height = window.innerHeight;
            });
        });
    </script>
</body>
</html>