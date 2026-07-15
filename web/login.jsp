<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") != null) {

        Object roleObj = session.getAttribute("role");
        String role = roleObj == null ? "" : roleObj.toString();

        if ("ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/admin?action=dashboard");
            return;
        }

        if ("FARMER".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/farmer?action=dashboard");
            return;
        }

        if ("BUYER".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/buyer?action=dashboard");
            return;
        }

        if ("DELIVERY_OFFICER".equalsIgnoreCase(role)
                || "DELIVERY".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/delivery?action=dashboard");
            return;
        }

        if ("AGRI_OFFICER".equalsIgnoreCase(role)
                || "OFFICER".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/officer?action=dashboard");
            return;
        }
    }

    String errorMessage = (String) request.getAttribute("errorMessage");

    if (errorMessage == null) {
        errorMessage = request.getParameter("errorMessage");
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Login - AgriLink LK</title>

    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
          rel="stylesheet">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            min-height: 100vh;
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(
                    circle at top left,
                    rgba(34, 197, 94, 0.18),
                    transparent 35%
                ),
                radial-gradient(
                    circle at bottom right,
                    rgba(59, 130, 246, 0.14),
                    transparent 32%
                ),
                linear-gradient(
                    135deg,
                    #f0fdf4 0%,
                    #f8fafc 50%,
                    #eff6ff 100%
                );
        }

        .login-page {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }

        .login-card {
            width: 100%;
            max-width: 450px;
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid rgba(229, 231, 235, 0.9);
            border-radius: 28px;
            padding: 36px;
            box-shadow:
                0 25px 60px rgba(15, 23, 42, 0.14);
        }

        .brand-icon {
            width: 70px;
            height: 70px;
            margin: 0 auto 16px;
            border-radius: 22px;
            background:
                linear-gradient(135deg, #16a34a, #047857);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 34px;
            box-shadow:
                0 14px 30px rgba(22, 163, 74, 0.24);
        }

        .brand-title {
            text-align: center;
            color: #064e3b;
            font-size: 30px;
            font-weight: 800;
            margin-bottom: 4px;
            letter-spacing: -0.7px;
        }

        .brand-subtitle {
            text-align: center;
            color: #6b7280;
            font-size: 14px;
            line-height: 1.6;
            margin-bottom: 28px;
        }

        .form-label {
            color: #374151;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 8px;
        }

        .input-group {
            border-radius: 14px;
            transition: 0.2s ease;
        }

        .input-group-text {
            background: #f9fafb;
            border: 1px solid #d1d5db;
            border-right: none;
            color: #6b7280;
            border-radius: 14px 0 0 14px;
            padding-left: 15px;
            padding-right: 15px;
        }

        .form-control {
            border: 1px solid #d1d5db;
            padding: 13px 14px;
            font-size: 14px;
            box-shadow: none !important;
        }

        .email-input {
            border-radius: 0 14px 14px 0 !important;
        }

        .password-input {
            border-left: none;
            border-right: none;
        }

        .form-control:focus {
            border-color: #22c55e;
        }

        .input-group:focus-within {
            box-shadow:
                0 0 0 4px rgba(34, 197, 94, 0.12);
            border-radius: 14px;
        }

        .input-group:focus-within .input-group-text,
        .input-group:focus-within .form-control,
        .input-group:focus-within .password-toggle {
            border-color: #22c55e;
        }

        .password-toggle {
            background: white;
            border: 1px solid #d1d5db;
            border-left: none;
            color: #6b7280;
            border-radius: 0 14px 14px 0;
            padding: 0 15px;
            cursor: pointer;
            transition: 0.2s ease;
        }

        .password-toggle:hover {
            color: #16a34a;
            background: #f0fdf4;
        }

        .login-btn {
            width: 100%;
            border: none;
            border-radius: 14px;
            padding: 13px;
            margin-top: 8px;
            background:
                linear-gradient(135deg, #16a34a, #047857);
            color: white;
            font-size: 15px;
            font-weight: 800;
            transition: 0.2s ease;
            box-shadow:
                0 12px 24px rgba(22, 163, 74, 0.20);
        }

        .login-btn:hover {
            background:
                linear-gradient(135deg, #15803d, #065f46);
            transform: translateY(-2px);
            color: white;
            box-shadow:
                0 16px 28px rgba(22, 163, 74, 0.28);
        }

        .login-btn:active {
            transform: translateY(0);
        }

        .error-message {
            border: 1px solid #fecaca;
            background: #fef2f2;
            color: #b91c1c;
            border-radius: 14px;
            padding: 12px 14px;
            margin-bottom: 20px;
            font-size: 13px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 9px;
        }

        .register-box {
            text-align: center;
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid #e5e7eb;
            color: #6b7280;
            font-size: 14px;
        }

        .register-box a {
            color: #16a34a;
            text-decoration: none;
            font-weight: 800;
        }

        .register-box a:hover {
            color: #047857;
            text-decoration: underline;
        }

        .security-text {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            margin-top: 18px;
            color: #9ca3af;
            font-size: 11px;
        }

        @media (max-width: 576px) {

            .login-page {
                padding: 14px;
                align-items: center;
            }

            .login-card {
                padding: 26px 20px;
                border-radius: 22px;
            }

            .brand-icon {
                width: 60px;
                height: 60px;
                border-radius: 19px;
                font-size: 29px;
            }

            .brand-title {
                font-size: 26px;
            }

            .brand-subtitle {
                font-size: 13px;
                margin-bottom: 23px;
            }
        }
    </style>
</head>

<body>

<div class="login-page">

    <div class="login-card">

        <!-- Brand -->
        <div class="brand-icon">
            <i class="bi bi-leaf-fill">🌾</i>
        </div>

        <h1 class="brand-title">
            AgriLink LK
        </h1>

        <p class="brand-subtitle">
            Online Agriculture Marketplace for Farmers and Buyers
        </p>

        <!-- Error Message -->
        <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>

            <div class="error-message">
                <i class="bi bi-exclamation-circle-fill"></i>

                <span>
                    <%= errorMessage %>
                </span>
            </div>

        <% } %>

        <!-- Login Form -->
        <form action="<%= contextPath %>/login"
              method="post"
              id="loginForm">

            <!-- Email -->
            <div class="mb-4">

                <label for="email"
                       class="form-label">
                    Email Address
                </label>

                <div class="input-group">

                    <span class="input-group-text">
                        <i class="bi bi-envelope"></i>
                    </span>

                    <input type="email"
                           class="form-control email-input"
                           id="email"
                           name="email"
                           placeholder="Enter your email address"
                           autocomplete="email"
                           required>

                </div>

            </div>

            <!-- Password -->
            <div class="mb-4">

                <label for="password"
                       class="form-label">
                    Password
                </label>

                <div class="input-group">

                    <span class="input-group-text">
                        <i class="bi bi-lock"></i>
                    </span>

                    <input type="password"
                           class="form-control password-input"
                           id="password"
                           name="password"
                           placeholder="Enter your password"
                           autocomplete="current-password"
                           required>

                    <button type="button"
                            class="password-toggle"
                            id="togglePassword"
                            aria-label="Show or hide password">

                        <i class="bi bi-eye"
                           id="passwordIcon"></i>

                    </button>

                </div>

            </div>

            <!-- Login Button -->
            <button type="submit"
                    class="login-btn"
                    id="loginButton">

                <i class="bi bi-box-arrow-in-right me-1"></i>
                Login

            </button>

        </form>

        <!-- Register -->
        <div class="register-box">

            Don't have an account?

            <a href="<%= contextPath %>/register.jsp">
                Register Now
            </a>

        </div>

        <div class="security-text">
            <i class="bi bi-shield-check"></i>
            Secure access to your AgriLink LK account
        </div>

    </div>

</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    document.addEventListener("DOMContentLoaded", function () {

        const passwordInput =
                document.getElementById("password");

        const togglePassword =
                document.getElementById("togglePassword");

        const passwordIcon =
                document.getElementById("passwordIcon");

        togglePassword.addEventListener("click", function () {

            if (passwordInput.type === "password") {

                passwordInput.type = "text";

                passwordIcon.classList.remove("bi-eye");
                passwordIcon.classList.add("bi-eye-slash");

                togglePassword.setAttribute(
                        "aria-label",
                        "Hide password"
                );

            } else {

                passwordInput.type = "password";

                passwordIcon.classList.remove("bi-eye-slash");
                passwordIcon.classList.add("bi-eye");

                togglePassword.setAttribute(
                        "aria-label",
                        "Show password"
                );
            }
        });


        const loginForm =
                document.getElementById("loginForm");

        const loginButton =
                document.getElementById("loginButton");

        loginForm.addEventListener("submit", function () {

            loginButton.disabled = true;

            loginButton.innerHTML =
                    '<span class="spinner-border spinner-border-sm me-2" role="status"></span>'
                    + 'Logging in...';
        });

    });
</script>

</body>
</html>