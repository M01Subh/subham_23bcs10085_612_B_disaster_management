<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Disaster Management System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        body {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            /* Light, clean background gradient */
            background: linear-gradient(135deg, #f5f7fa 0%, #e9ecf2 100%);
            overflow: auto; /* Changed from hidden */
            position: relative;
            color: #334155; /* Default dark text color */
        }

        /* Removed the ::before and ::after pseudo-elements for the mountain background */

        .login-container {
            background: #ffffff; /* Solid white background */
            border-radius: 1rem;
            border: 1px solid #e2e8f0; /* Light gray border */
            padding: 2.5rem;
            width: 100%;
            max-width: 400px; /* Adjusted width */
            text-align: center;
            /* Soft shadow for a clean look */
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.07);
            /* Removed backdrop-filter */
            z-index: 1;
            
            animation: fadeIn 0.8s ease-out forwards;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .login-header h1 {
            font-size: 2rem;
            margin-bottom: 2rem;
            color: #1e293b; /* Dark text for header */
            font-weight: 600;
        }

        .form-group {
            margin-bottom: 1.5rem;
            position: relative;
        }

        .form-group label {
            display: none; /* Labels are not visible in the image */
        }

        .form-group input {
            width: 100%;
            padding: 0.8rem 1rem;
            padding-right: 3rem; /* Space for icon */
            background: #f8f9fa; /* Very light gray for input */
            border: 1px solid #e2e8f0; /* Light gray border */
            border-radius: 0.5rem;
            font-size: 0.95rem;
            color: #1e293b; /* Dark text for input */
            transition: all 0.3s ease;
            outline: none;
        }

        .form-group input::placeholder {
            color: #9ca3af; /* Mid-gray for placeholder */
        }

        .form-group input:focus {
            background: #ffffff;
            border-color: #4A00E0; /* Purple accent on focus */
            box-shadow: 0 0 0 3px rgba(74, 0, 224, 0.1); /* Light purple glow */
        }

        .form-group .input-icon {
            position: absolute;
            right: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: #9ca3af; /* Mid-gray for icon */
            font-size: 1rem;
        }

        .options-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            font-size: 0.85rem;
        }

        .remember-me {
            display: flex;
            align-items: center;
            color: #475569; /* Darker text */
        }

        .remember-me input[type="checkbox"] {
            margin-right: 0.5rem;
            width: 16px;
            height: 16px;
            accent-color: #8E2DE2; /* Highlight color for checkbox */
            cursor: pointer;
        }

        .forgot-password {
            color: #64748b; /* Mid-gray for link */
            text-decoration: none;
            transition: color 0.3s ease;
        }

        .forgot-password:hover {
            color: #4A00E0; /* Purple accent on hover */
        }

        .btn-login {
            width: 100%;
            padding: 0.8rem 1rem;
            /* Purple gradient for main button */
            background: linear-gradient(135deg, #4A00E0 0%, #8E2DE2 100%);
            color: #ffffff; /* White text */
            border: none;
            border-radius: 0.5rem;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-bottom: 2.5rem;
            box-shadow: 0 4px 15px rgba(74, 0, 224, 0.2); /* Shadow matches button color */
        }

        .btn-login:hover {
            /* Brighter gradient on hover */
            background: linear-gradient(135deg, #5200ff 0%, #9a3aff 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(74, 0, 224, 0.3);
        }

        .register-link {
            font-size: 0.9rem;
            color: #475569; /* Darker text */
        }

        .register-link a {
            color: #4A00E0; /* Purple accent for link */
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .register-link a:hover {
            color: #8E2DE2;
        }

        /* Responsive adjustments */
        @media (max-width: 480px) {
            .login-container {
                padding: 2rem 1.5rem;
                margin: 0 1rem;
            }
            .login-header h1 {
                font-size: 1.75rem;
            }
            .options-row {
                flex-direction: column;
                gap: 0.75rem;
                align-items: flex-start;
            }
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-header">
            <h1>LOGIN</h1>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error-message">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <form method="post" action="<%= request.getContextPath() %>/login">
            <div class="form-group">
                <label for="phone">Phone Number</label>
                <input type="text" id="phone" name="phone" placeholder="+91xxxxxxxxxx" required>
                <i class="fas fa-phone input-icon"></i>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="Enter your password" required>
                <i class="fas fa-lock input-icon"></i>
            </div>

            <div class="options-row">
                <div class="remember-me">
                    <input type="checkbox" id="remember">
                    <label for="remember">Remember me</label>
                </div>
                <a href="#" class="forgot-password">Forgot Password?</a>
            </div>

            <button type="submit" class="btn-login">Login</button>
        </form>

        <div class="register-link">
            Don't have an account? <a href="#">Register</a>
        </div>
        </form>

        
    </div>
</body>
</html>
