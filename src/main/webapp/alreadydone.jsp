<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="jakarta.servlet.http.*, jakarta.servlet.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page session="true" %>
<!DOCTYPE html>
<html>
<head>
    <title>Already Completed</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #6C63FF;
            --primary-light: rgba(108, 99, 255, 0.2);
            --primary-dark: #5A52E0;
            --secondary: #FF6584;
            --accent: #4ECDC4;
            --text: #2E3A59;
            --text-light: #8F9BB3;
            --card-bg: rgba(255, 255, 255, 0.97);
            --transition: all 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            --neon-glow: 0 0 10px rgba(108, 99, 255, 0.7), 0 0 20px rgba(108, 99, 255, 0.5), 0 0 30px rgba(108, 99, 255, 0.3);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }
        
        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #1a1a40 0%, #270082 30%, #6C63FF 70%, #4ECDC4 100%);
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
            color: var(--text);
            position: relative;
            overflow: hidden;
        }
        
        /* Particle background */
        #particles-js {
            position: absolute;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
            z-index: 0;
        }
        
        /* Glowing orbs */
        .orb {
            position: absolute;
            border-radius: 50%;
            filter: blur(60px);
            opacity: 0.5;
            z-index: 0;
            animation: float 15s infinite ease-in-out;
        }
        
        .orb-1 {
            width: 300px;
            height: 300px;
            background: var(--primary);
            top: 10%;
            left: 10%;
            animation-delay: 0s;
            animation-duration: 25s;
        }
        
        .orb-2 {
            width: 400px;
            height: 400px;
            background: var(--secondary);
            top: 60%;
            left: 70%;
            animation-delay: -5s;
            animation-duration: 20s;
        }
        
        .orb-3 {
            width: 250px;
            height: 250px;
            background: var(--accent);
            top: 70%;
            left: 20%;
            animation-delay: -10s;
            animation-duration: 30s;
        }
        
        .already-done-container {
            position: relative;
            width: 100%;
            max-width: 600px;
            perspective: 1000px;
            z-index: 10;
        }
        
        .already-done-box {
            background: var(--card-bg);
            padding: 60px 50px;
            border-radius: 30px;
            text-align: center;
            box-shadow: 
                0 25px 50px rgba(0, 0, 0, 0.25),
                0 0 0 1px rgba(255, 255, 255, 0.15),
                var(--neon-glow);
            backdrop-filter: blur(15px);
            width: 100%;
            position: relative;
            overflow: hidden;
            animation: cardAppear 1s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards;
            transform-style: preserve-3d;
            opacity: 0;
            transform: translateY(50px) rotateX(15deg);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .already-done-box::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: linear-gradient(
                45deg,
                transparent, 
                rgba(255, 255, 255, 0.1), 
                transparent
            );
            transform: rotate(45deg);
            animation: shimmer 8s infinite linear;
            z-index: 1;
        }
        
        .already-done-box > * {
            position: relative;
            z-index: 2;
        }
        
        .icon-container {
            width: 150px;
            height: 150px;
            margin: 0 auto 30px;
            position: relative;
            animation: iconBounce 1.2s 0.6s both;
        }
        
        .icon-circle {
            position: absolute;
            width: 100%;
            height: 100%;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 60px;
            color: white;
            box-shadow: 
                0 15px 35px rgba(108, 99, 255, 0.4),
                var(--neon-glow);
            animation: pulse 3s infinite;
            z-index: 2;
        }
        
        .icon-circle::before {
            content: '';
            position: absolute;
            width: 120%;
            height: 120%;
            border-radius: 50%;
            border: 2px solid rgba(255, 255, 255, 0.3);
            animation: ripple 3s infinite;
            z-index: -1;
        }
        
        .icon-circle::after {
            content: '';
            position: absolute;
            width: 140%;
            height: 140%;
            border-radius: 50%;
            border: 1px solid rgba(255, 255, 255, 0.1);
            animation: ripple 4s infinite;
            animation-delay: 0.5s;
            z-index: -2;
        }
        
        .already-done-box h1 {
            color: var(--primary);
            margin-bottom: 20px;
            font-size: 3.2rem;
            font-weight: 900;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            animation: textReveal 0.8s 0.8s both;
            background: linear-gradient(135deg, var(--primary) 0%, var(--accent) 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            letter-spacing: 1px;
        }
        
        .already-done-box p {
            font-size: 1.4rem;
            margin: 20px 0;
            color: var(--text);
            animation: textReveal 0.8s 1s both;
            font-weight: 500;
            line-height: 1.6;
        }
        
        .action-buttons {
            display: flex;
            gap: 20px;
            justify-content: center;
            margin-top: 40px;
            flex-wrap: wrap;
            animation: buttonReveal 0.8s 1.4s both;
            transform: translateY(20px);
            opacity: 0;
        }
        
        .action-btn {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            border: none;
            padding: 18px 35px;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 600;
            font-size: 1.2rem;
            display: inline-flex;
            align-items: center;
            gap: 12px;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 
                0 12px 25px rgba(108, 99, 255, 0.35),
                0 0 0 1px rgba(255, 255, 255, 0.2) inset;
            position: relative;
            overflow: hidden;
            letter-spacing: 0.5px;
        }
        
        .action-btn:hover {
            transform: translateY(-5px) scale(1.05);
            box-shadow: 
                0 18px 30px rgba(108, 99, 255, 0.5),
                0 0 0 1px rgba(255, 255, 255, 0.2) inset,
                var(--neon-glow);
        }
        
        .action-btn:active {
            transform: translateY(0) scale(1);
        }
        
        .action-btn::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.4), transparent);
            transform: translateX(-100%);
        }
        
        .action-btn:hover::after {
            animation: shine 1.5s infinite;
        }
        
        .floating-elements {
            position: absolute;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
            pointer-events: none;
            z-index: 1;
        }
        
        .floating-element {
            position: absolute;
            font-size: 2rem;
            opacity: 0.7;
            animation: floatElement 20s infinite linear;
            color: var(--primary);
            text-shadow: var(--neon-glow);
        }
        
        .floating-element:nth-child(1) {
            top: 10%;
            left: 15%;
            animation-delay: 0s;
            animation-duration: 25s;
        }
        
        .floating-element:nth-child(2) {
            top: 70%;
            left: 80%;
            animation-delay: -5s;
            animation-duration: 20s;
        }
        
        .floating-element:nth-child(3) {
            top: 60%;
            left: 10%;
            animation-delay: -10s;
            animation-duration: 30s;
        }
        
        .floating-element:nth-child(4) {
            top: 20%;
            left: 70%;
            animation-delay: -7s;
            animation-duration: 22s;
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
                transform: scale(0) rotate(-180deg);
                opacity: 0;
            }
            50% {
                transform: scale(1.2) rotate(10deg);
            }
            70% {
                transform: scale(0.9) rotate(-5deg);
            }
            100% {
                transform: scale(1) rotate(0);
                opacity: 1;
            }
        }
        
        @keyframes pulse {
            0% {
                box-shadow: 
                    0 15px 35px rgba(108, 99, 255, 0.4),
                    0 0 0 0 rgba(108, 99, 255, 0.5);
            }
            70% {
                box-shadow: 
                    0 15px 35px rgba(108, 99, 255, 0.4),
                    0 0 0 30px rgba(108, 99, 255, 0);
            }
            100% {
                box-shadow: 
                    0 15px 35px rgba(108, 99, 255, 0.4),
                    0 0 0 0 rgba(108, 99, 255, 0);
            }
        }
        
        @keyframes ripple {
            0% {
                transform: scale(1);
                opacity: 0.8;
            }
            100% {
                transform: scale(1.5);
                opacity: 0;
            }
        }
        
        @keyframes textReveal {
            from {
                opacity: 0;
                transform: translateY(30px);
                filter: blur(10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
                filter: blur(0);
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
                transform: translateY(0) rotate(0deg) scale(1);
            }
            33% {
                transform: translateY(-30px) rotate(5deg) scale(1.05);
            }
            66% {
                transform: translateY(20px) rotate(-5deg) scale(0.95);
            }
            100% {
                transform: translateY(0) rotate(0deg) scale(1);
            }
        }
        
        @keyframes floatElement {
            0% {
                transform: translateY(0) rotate(0deg);
            }
            25% {
                transform: translateY(-30px) rotate(10deg);
            }
            50% {
                transform: translateY(0) rotate(20deg);
            }
            75% {
                transform: translateY(30px) rotate(10deg);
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
        @media (max-width: 768px) {
            .already-done-box {
                padding: 40px 30px;
            }
            
            .icon-container {
                width: 120px;
                height: 120px;
            }
            
            .icon-circle {
                font-size: 50px;
            }
            
            .already-done-box h1 {
                font-size: 2.5rem;
            }
            
            .already-done-box p {
                font-size: 1.2rem;
            }
            
            .action-buttons {
                flex-direction: column;
                align-items: center;
            }
            
            .action-btn {
                width: 100%;
                justify-content: center;
            }
        }
        
        @media (max-width: 480px) {
            .already-done-box {
                padding: 30px 20px;
            }
            
            .icon-container {
                width: 100px;
                height: 100px;
            }
            
            .icon-circle {
                font-size: 40px;
            }
            
            .already-done-box h1 {
                font-size: 2rem;
            }
            
            .already-done-box p {
                font-size: 1.1rem;
            }
            
            .action-btn {
                padding: 15px 25px;
                font-size: 1rem;
            }
        }
    </style>
</head>
<body>
    <div id="particles-js"></div>
    
    <div class="orb orb-1"></div>
    <div class="orb orb-2"></div>
    <div class="orb orb-3"></div>
    
    <div class="already-done-container">
        <div class="already-done-box">
            <div class="floating-elements">
                <div class="floating-element">✓</div>
                <div class="floating-element">✔</div>
                <div class="floating-element">✅</div>
                <div class="floating-element">✓</div>
            </div>
            
            <div class="icon-container">
                <div class="icon-circle">
                    <i class="fas fa-check-double"></i>
                </div>
            </div>
            
            <h1>Already Completed!</h1>
            <p>You've successfully completed this activity.</p>
            <p>No further action is required.</p>
            
            <div class="action-buttons">
                <a href="s_dashboard.jsp" class="action-btn">
                    <i class="fas fa-home"></i> Back to Dashboard
                </a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/particles.js/2.0.0/particles.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Initialize particles.js
            particlesJS('particles-js', {
                particles: {
                    number: { value: 80, density: { enable: true, value_area: 800 } },
                    color: { value: "#6C63FF" },
                    shape: { type: "circle" },
                    opacity: { value: 0.5, random: true },
                    size: { value: 3, random: true },
                    line_linked: {
                        enable: true,
                        distance: 150,
                        color: "#6C63FF",
                        opacity: 0.4,
                        width: 1
                    },
                    move: {
                        enable: true,
                        speed: 2,
                        direction: "none",
                        random: true,
                        straight: false,
                        out_mode: "out",
                        bounce: false
                    }
                },
                interactivity: {
                    detect_on: "canvas",
                    events: {
                        onhover: { enable: true, mode: "repulse" },
                        onclick: { enable: true, mode: "push" },
                        resize: true
                    }
                },
                retina_detect: true
            });
        });
    </script>
</body>
</html>