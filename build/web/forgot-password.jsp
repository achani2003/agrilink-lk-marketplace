<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String contextPath = request.getContextPath();

    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");

    String email = request.getParameter("email");
    if (email == null) {
        email = "";
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (successMessage == null && "sent".equals(success)) {
        successMessage = "Password reset instructions have been sent successfully.";
    }

    if (errorMessage == null) {
        if ("empty".equals(error)) {
            errorMessage = "Please enter your email address.";
        } else if ("invalid_email".equals(error)) {
            errorMessage = "Please enter a valid email address.";
        } else if ("not_found".equals(error)) {
            errorMessage = "No account found with this email address.";
        } else if ("failed".equals(error)) {
            errorMessage = "Password reset failed. Please try again.";
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Forgot Password - AgriLink LK</title>

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            min-height: 100vh;
            background: linear-gradient(135deg, #e8f5e9, #ffffff);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .forgot-container {
            width: 100%;
            max-width: 420px;
            padding: 20px;
        }

        .forgot-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.12);
        }

        .logo {
            text-align: center;
            margin-bottom: 20px;
        }

        .logo h1 {
            margin: 0;
            color: #2e7d32;
            font-size: 30px;
            font-weight: bold;
        }

        .logo p {
            margin: 6px 0 0;
            color: #666;
            font-size: 14px;
        }

        .title {
            text-align: center;
            margin-bottom: 24px;
        }

        .title h2 {
            margin: 0;
            color: #222;
            font-size: 24px;
        }

        .title p {
            margin: 8px 0 0;
            color: #666;
            font-size: 14px;
            line-height: 1.5;
        }

        .alert {
            padding: 12px 14px;
            border-radius: 8px;
            font-size: 14px;
            margin-bottom: 18px;
        }

        .alert-error {
            background: #ffebee;
            color: #c62828;
            border: 1px solid #ffcdd2;
        }

        .alert-success {
            background: #e8f5e9;
            color: #2e7d32;
            border: 1px solid #c8e6c9;
        }

        .form-group {
            margin-bottom: 18px;
        }

        label {
            display: block;
            font-size: 14px;
            color: #333;
            margin-bottom: 8px;
            font-weight: bold;
        }

        input[type="email"] {
            width: 100%;
            padding: 13px 14px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
            outline: none;
        }

        input[type="email"]:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.12);
        }

        .btn {
            width: 100%;
            padding: 13px;
            border: none;
            border-radius: 8px;
            background: #2e7d32;
            color: #ffffff;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
        }

        .btn:hover {
            background: #256428;
        }

        .links {
            text-align: center;
            margin-top: 22px;
            font-size: 14px;
        }

        .links a {
            color: #2e7d32;
            text-decoration: none;
            font-weight: bold;
        }

        .links a:hover {
            text-decoration: underline;
        }

        .back-link {
            margin-top: 14px;
            text-align: center;
        }

        .back-link a {
            color: #555;
            font-size: 14px;
            text-decoration: none;
        }

        .back-link a:hover {
            color: #2e7d32;
        }
    </style>
</head>

<body>

<div class="forgot-container">

    <div class="forgot-card">

        <div class="logo">
            <h1>AgriLink LK</h1>
            <p>Online Agriculture Marketplace</p>
        </div>

        <div class="title">
            <h2>Forgot Password?</h2>
            <p>Enter your registered email address. We will help you reset your password.</p>
        </div>

        <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
            <div class="alert alert-error">
                <%= errorMessage %>
            </div>
        <% } %>

        <% if (successMessage != null && !successMessage.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <%= successMessage %>
            </div>
        <% } %>

        <form action="<%= contextPath %>/forgot-password" method="post">

            <div class="form-group">
                <label>Email Address</label>
                <input type="email"
                       name="email"
                       value="<%= email %>"
                       placeholder="Enter your registered email"
                       required>
            </div>

            <button type="submit" class="btn">
                Send Reset Request
            </button>

        </form>

        <div class="links">
            Remember your password?
            <a href="<%= contextPath %>/login">Login</a>
        </div>

        <div class="back-link">
            <a href="<%= contextPath %>/index.jsp">← Back to Home</a>
        </div>

    </div>

</div>

</body>
</html>