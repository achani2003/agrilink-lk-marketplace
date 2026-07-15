<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String contextPath = request.getContextPath();

    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");

    Object emailObj = request.getAttribute("email");
    String email = emailObj == null ? "" : emailObj.toString();

    Object resetCodeObj = request.getAttribute("resetCodeForTesting");
    String resetCodeForTesting = resetCodeObj == null ? "" : resetCodeObj.toString();
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reset Password - AgriLink LK</title>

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

        .reset-container {
            width: 100%;
            max-width: 430px;
            padding: 20px;
        }

        .reset-card {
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
            margin-bottom: 22px;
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

        .email-box {
            background: #f1f8e9;
            color: #2e7d32;
            padding: 10px 12px;
            border-radius: 8px;
            font-size: 14px;
            margin-bottom: 18px;
            text-align: center;
            border: 1px solid #c8e6c9;
        }

        .test-code-box {
            background: #fff8e1;
            color: #8a6d00;
            padding: 10px 12px;
            border-radius: 8px;
            font-size: 14px;
            margin-bottom: 18px;
            text-align: center;
            border: 1px solid #ffe082;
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
            margin-bottom: 17px;
        }

        label {
            display: block;
            font-size: 14px;
            color: #333;
            margin-bottom: 8px;
            font-weight: bold;
        }

        input {
            width: 100%;
            padding: 13px 14px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
            outline: none;
        }

        input:focus {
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

<div class="reset-container">

    <div class="reset-card">

        <div class="logo">
            <h1>AgriLink LK</h1>
            <p>Online Agriculture Marketplace</p>
        </div>

        <div class="title">
            <h2>Reset Password</h2>
            <p>Enter the reset code and create your new password.</p>
        </div>

        <% if (email != null && !email.trim().isEmpty()) { %>
            <div class="email-box">
                Account: <strong><%= email %></strong>
            </div>
        <% } %>

        <% if (resetCodeForTesting != null && !resetCodeForTesting.trim().isEmpty()) { %>
            <div class="test-code-box">
                Reset Code: <strong><%= resetCodeForTesting %></strong>
            </div>
        <% } %>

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

            <input type="hidden" name="action" value="resetPassword">

            <div class="form-group">
                <label>Reset Code</label>
                <input type="text"
                       name="resetCode"
                       placeholder="Enter 6 digit reset code"
                       maxlength="6"
                       required>
            </div>

            <div class="form-group">
                <label>New Password</label>
                <input type="password"
                       name="newPassword"
                       placeholder="Enter new password"
                       minlength="5"
                       required>
            </div>

            <div class="form-group">
                <label>Confirm Password</label>
                <input type="password"
                       name="confirmPassword"
                       placeholder="Confirm new password"
                       minlength="5"
                       required>
            </div>

            <button type="submit" class="btn">
                Reset Password
            </button>

        </form>

        <div class="links">
            Remember your password?
            <a href="<%= contextPath %>/login">Login</a>
        </div>

        <div class="back-link">
            <a href="<%= contextPath %>/forgot-password">← Request New Code</a>
        </div>

    </div>

</div>

</body>
</html>