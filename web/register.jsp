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
    String successMessage = (String) request.getAttribute("successMessage");

    String selectedAccountType = request.getParameter("accountType");
    String oldFullName = request.getParameter("fullName");
    String oldEmail = request.getParameter("email");
    String oldPhone = request.getParameter("phone");
    String oldDistrict = request.getParameter("district");
    String oldCity = request.getParameter("city");
    String oldAddress = request.getParameter("addressLine");
    String oldFarmName = request.getParameter("farmName");
    String oldNic = request.getParameter("nic");
    String oldFarmDescription = request.getParameter("farmDescription");

    if (selectedAccountType == null) selectedAccountType = "";
    if (oldFullName == null) oldFullName = "";
    if (oldEmail == null) oldEmail = "";
    if (oldPhone == null) oldPhone = "";
    if (oldDistrict == null) oldDistrict = "";
    if (oldCity == null) oldCity = "";
    if (oldAddress == null) oldAddress = "";
    if (oldFarmName == null) oldFarmName = "";
    if (oldNic == null) oldNic = "";
    if (oldFarmDescription == null) oldFarmDescription = "";
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Register - AgriLink LK</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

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
                    transparent 32%
                ),

                radial-gradient(
                    circle at bottom right,
                    rgba(59, 130, 246, 0.13),
                    transparent 30%
                ),

                linear-gradient(
                    135deg,
                    #f0fdf4 0%,
                    #f8fafc 50%,
                    #eff6ff 100%
                );
        }

        .register-page {
            min-height: 100vh;
            padding: 35px 16px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .register-card {
            width: 100%;
            max-width: 850px;

            background: rgba(255, 255, 255, 0.97);

            border: 1px solid rgba(229, 231, 235, 0.9);

            border-radius: 30px;

            padding: 38px;

            box-shadow:
                0 25px 65px rgba(15, 23, 42, 0.14);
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

        .register-title {
            text-align: center;

            color: #064e3b;

            font-size: 30px;

            font-weight: 850;

            margin-bottom: 5px;

            letter-spacing: -0.7px;
        }

        .register-subtitle {
            text-align: center;

            color: #6b7280;

            font-size: 14px;

            line-height: 1.6;

            margin-bottom: 30px;
        }

        .section-heading {
            display: flex;
            align-items: center;
            gap: 10px;

            margin-bottom: 18px;

            color: #166534;

            font-size: 17px;

            font-weight: 800;
        }

        .section-icon {
            width: 38px;
            height: 38px;

            border-radius: 13px;

            background: #dcfce7;

            color: #166534;

            display: flex;
            align-items: center;
            justify-content: center;

            font-size: 18px;
        }

        .form-label {
            color: #374151;

            font-size: 13px;

            font-weight: 750;

            margin-bottom: 8px;
        }

        .input-group {
            border-radius: 14px;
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

        .form-control,
        .form-select {
            border: 1px solid #d1d5db;

            border-radius: 14px;

            padding: 12px 14px;

            font-size: 14px;

            box-shadow: none !important;
        }

        .input-group .form-control,
        .input-group .form-select {
            border-left: none;
        }

        .normal-input {
            border-radius: 0 14px 14px 0 !important;
        }

        .password-input {
            border-radius: 0 !important;

            border-left: none;

            border-right: none;
        }

        .form-control:focus,
        .form-select:focus {
            border-color: #22c55e;

            box-shadow:
                0 0 0 4px rgba(34, 197, 94, 0.12) !important;
        }

        .input-group:focus-within {
            border-radius: 14px;

            box-shadow:
                0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .input-group:focus-within .input-group-text,
        .input-group:focus-within .form-control,
        .input-group:focus-within .password-toggle {
            border-color: #22c55e;
        }

        textarea.form-control {
            min-height: 95px;

            resize: vertical;
        }

        .password-toggle {
            background: white;

            border: 1px solid #d1d5db;

            border-left: none;

            color: #6b7280;

            border-radius: 0 14px 14px 0;

            padding-left: 15px;
            padding-right: 15px;

            cursor: pointer;

            transition: 0.2s ease;
        }

        .password-toggle:hover {
            color: #16a34a;

            background: #f0fdf4;
        }

        .farmer-section {
            display: none;

            background:
                linear-gradient(
                    135deg,
                    #f0fdf4,
                    #f8fffb
                );

            border: 1px solid #bbf7d0;

            border-radius: 22px;

            padding: 22px;

            margin-top: 10px;

            margin-bottom: 24px;
        }

        .farmer-section.show {
            display: block;

            animation: fadeIn 0.3s ease;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-8px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .message {
            padding: 13px 15px;

            border-radius: 14px;

            margin-bottom: 22px;

            font-size: 13px;

            font-weight: 650;

            display: flex;
            align-items: center;
            gap: 9px;
        }

        .error-message {
            background: #fef2f2;

            color: #b91c1c;

            border: 1px solid #fecaca;
        }

        .success-message {
            background: #f0fdf4;

            color: #166534;

            border: 1px solid #bbf7d0;
        }

        .password-message {
            display: none;

            margin-top: 7px;

            font-size: 12px;

            font-weight: 650;
        }

        .password-message.match {
            display: block;

            color: #15803d;
        }

        .password-message.not-match {
            display: block;

            color: #dc2626;
        }

        .register-btn {
            width: 100%;

            border: none;

            border-radius: 14px;

            padding: 14px;

            margin-top: 8px;

            background:
                linear-gradient(135deg, #16a34a, #047857);

            color: white;

            font-size: 15px;

            font-weight: 800;

            cursor: pointer;

            transition: 0.2s ease;

            box-shadow:
                0 12px 24px rgba(22, 163, 74, 0.20);
        }

        .register-btn:hover {
            background:
                linear-gradient(135deg, #15803d, #065f46);

            transform: translateY(-2px);

            color: white;

            box-shadow:
                0 16px 28px rgba(22, 163, 74, 0.28);
        }

        .register-btn:disabled {
            opacity: 0.7;

            cursor: not-allowed;

            transform: none;
        }

        .login-link {
            text-align: center;

            margin-top: 25px;

            padding-top: 21px;

            border-top: 1px solid #e5e7eb;

            color: #6b7280;

            font-size: 14px;
        }

        .login-link a {
            color: #16a34a;

            text-decoration: none;

            font-weight: 800;
        }

        .login-link a:hover {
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

        @media (max-width: 768px) {

            .register-page {
                padding: 20px 12px;
            }

            .register-card {
                padding: 28px 20px;

                border-radius: 24px;
            }

            .register-title {
                font-size: 27px;
            }

            .farmer-section {
                padding: 18px;
            }
        }

        @media (max-width: 480px) {

            .register-card {
                padding: 24px 16px;
            }

            .brand-icon {
                width: 60px;
                height: 60px;

                font-size: 29px;

                border-radius: 19px;
            }

            .register-title {
                font-size: 24px;
            }

            .register-subtitle {
                font-size: 13px;
            }
        }
    </style>
</head>

<body>

<div class="register-page">

    <div class="register-card">

        <div class="brand-icon">
            <i class="bi bi-person-plus-fill"></i>
        </div>

        <h1 class="register-title">
            Create Account
        </h1>

        <p class="register-subtitle">
            Join AgriLink LK as a Buyer or Farmer
        </p>


        <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>

            <div class="message error-message">

                <i class="bi bi-exclamation-circle-fill"></i>

                <span>
                    <%= errorMessage %>
                </span>

            </div>

        <% } %>


        <% if (successMessage != null && !successMessage.trim().isEmpty()) { %>

            <div class="message success-message">

                <i class="bi bi-check-circle-fill"></i>

                <span>
                    <%= successMessage %>
                </span>

            </div>

        <% } %>


        <form action="<%= contextPath %>/register"
              method="post"
              id="registerForm">


            <!-- Account Type -->

            <div class="section-heading">

                <div class="section-icon">
                    <i class="bi bi-person-badge"></i>
                </div>

                Account Type

            </div>


            <div class="mb-4">

                <label for="accountType"
                       class="form-label">
                    Register As
                </label>

                <select name="accountType"
                        id="accountType"
                        class="form-select"
                        required>

                    <option value="">
                        -- Select Account Type --
                    </option>

                    <option value="BUYER"
                        <%= "BUYER".equalsIgnoreCase(selectedAccountType)
                                ? "selected"
                                : "" %>>
                        Buyer
                    </option>

                    <option value="FARMER"
                        <%= "FARMER".equalsIgnoreCase(selectedAccountType)
                                ? "selected"
                                : "" %>>
                        Farmer
                    </option>

                </select>

            </div>


            <!-- Personal Information -->

            <div class="section-heading">

                <div class="section-icon">
                    <i class="bi bi-person"></i>
                </div>

                Personal Information

            </div>


            <div class="row">


                <!-- Full Name -->

                <div class="col-md-6 mb-4">

                    <label for="fullName"
                           class="form-label">
                        Full Name
                    </label>

                    <div class="input-group">

                        <span class="input-group-text">
                            <i class="bi bi-person"></i>
                        </span>

                        <input type="text"
                               class="form-control normal-input"
                               id="fullName"
                               name="fullName"
                               value="<%= oldFullName %>"
                               placeholder="Enter full name"
                               autocomplete="name"
                               required>

                    </div>

                </div>


                <!-- Email -->

                <div class="col-md-6 mb-4">

                    <label for="email"
                           class="form-label">
                        Email Address
                    </label>

                    <div class="input-group">

                        <span class="input-group-text">
                            <i class="bi bi-envelope"></i>
                        </span>

                        <input type="email"
                               class="form-control normal-input"
                               id="email"
                               name="email"
                               value="<%= oldEmail %>"
                               placeholder="Enter email address"
                               autocomplete="email"
                               required>

                    </div>

                </div>


                <!-- Phone -->

                <div class="col-md-6 mb-4">

                    <label for="phone"
                           class="form-label">
                        Phone Number
                    </label>

                    <div class="input-group">

                        <span class="input-group-text">
                            <i class="bi bi-telephone"></i>
                        </span>

                        <input type="text"
                               class="form-control normal-input"
                               id="phone"
                               name="phone"
                               value="<%= oldPhone %>"
                               placeholder="Enter phone number"
                               autocomplete="tel"
                               required>

                    </div>

                </div>


                <!-- District -->

                <div class="col-md-6 mb-4">

                    <label for="district"
                           class="form-label">
                        District
                    </label>

                    <div class="input-group">

                        <span class="input-group-text">
                            <i class="bi bi-geo-alt"></i>
                        </span>

                        <input type="text"
                               class="form-control normal-input"
                               id="district"
                               name="district"
                               value="<%= oldDistrict %>"
                               placeholder="Enter district"
                               required>

                    </div>

                </div>


                <!-- City -->

                <div class="col-md-6 mb-4">

                    <label for="city"
                           class="form-label">
                        City
                    </label>

                    <div class="input-group">

                        <span class="input-group-text">
                            <i class="bi bi-buildings"></i>
                        </span>

                        <input type="text"
                               class="form-control normal-input"
                               id="city"
                               name="city"
                               value="<%= oldCity %>"
                               placeholder="Enter city"
                               required>

                    </div>

                </div>


                <!-- Address -->

                <div class="col-md-6 mb-4">

                    <label for="addressLine"
                           class="form-label">
                        Address
                    </label>

                    <textarea class="form-control"
                              id="addressLine"
                              name="addressLine"
                              placeholder="Enter your full address"
                              required><%= oldAddress %></textarea>

                </div>

            </div>


            <!-- Password Section -->

            <div class="section-heading">

                <div class="section-icon">
                    <i class="bi bi-shield-lock"></i>
                </div>

                Account Security

            </div>


            <div class="row">


                <!-- Password -->

                <div class="col-md-6 mb-4">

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
                               placeholder="Enter password"
                               autocomplete="new-password"
                               required>

                        <button type="button"
                                class="password-toggle"
                                id="togglePassword"
                                aria-label="Show password">

                            <i class="bi bi-eye"
                               id="passwordIcon"></i>

                        </button>

                    </div>

                </div>


                <!-- Confirm Password -->

                <div class="col-md-6 mb-4">

                    <label for="confirmPassword"
                           class="form-label">
                        Confirm Password
                    </label>

                    <div class="input-group">

                        <span class="input-group-text">
                            <i class="bi bi-lock-fill"></i>
                        </span>

                        <input type="password"
                               class="form-control password-input"
                               id="confirmPassword"
                               name="confirmPassword"
                               placeholder="Confirm password"
                               autocomplete="new-password"
                               required>

                        <button type="button"
                                class="password-toggle"
                                id="toggleConfirmPassword"
                                aria-label="Show confirm password">

                            <i class="bi bi-eye"
                               id="confirmPasswordIcon"></i>

                        </button>

                    </div>

                    <div class="password-message"
                         id="passwordMessage">
                    </div>

                </div>

            </div>


            <!-- Farmer Section -->

            <div class="farmer-section"
                 id="farmerSection">

                <div class="section-heading">

                    <div class="section-icon">
                        <i class="bi bi-tree"></i>
                    </div>

                    Farmer Details

                </div>


                <div class="row">


                    <!-- Farm Name -->

                    <div class="col-md-6 mb-4">

                        <label for="farmName"
                               class="form-label">
                            Farm Name
                        </label>

                        <div class="input-group">

                            <span class="input-group-text">
                                <i class="bi bi-house-heart"></i>
                            </span>

                            <input type="text"
                                   class="form-control normal-input"
                                   name="farmName"
                                   id="farmName"
                                   value="<%= oldFarmName %>"
                                   placeholder="Enter farm name">

                        </div>

                    </div>


                    <!-- NIC -->

                    <div class="col-md-6 mb-4">

                        <label for="nic"
                               class="form-label">
                            NIC Number
                        </label>

                        <div class="input-group">

                            <span class="input-group-text">
                                <i class="bi bi-person-vcard"></i>
                            </span>

                            <input type="text"
                                   class="form-control normal-input"
                                   name="nic"
                                   id="nic"
                                   value="<%= oldNic %>"
                                   placeholder="Enter NIC number">

                        </div>

                    </div>


                    <!-- Farm Description -->

                    <div class="col-12 mb-2">

                        <label for="farmDescription"
                               class="form-label">
                            Farm Description
                        </label>

                        <textarea class="form-control"
                                  name="farmDescription"
                                  id="farmDescription"
                                  placeholder="Describe your farm"><%= oldFarmDescription %></textarea>

                    </div>

                </div>

            </div>


            <!-- Register Button -->

            <button type="submit"
                    class="register-btn"
                    id="registerButton">

                <i class="bi bi-person-check-fill me-1"></i>

                Create Account

            </button>

        </form>


        <div class="login-link">

            Already have an account?

            <a href="<%= contextPath %>/login">
                Login Now
            </a>

        </div>


        <div class="security-text">

            <i class="bi bi-shield-check"></i>

            Your information is used securely within AgriLink LK

        </div>

    </div>

</div>


<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>


<script>
    document.addEventListener("DOMContentLoaded", function () {

        const accountType =
                document.getElementById("accountType");

        const farmerSection =
                document.getElementById("farmerSection");

        const farmName =
                document.getElementById("farmName");

        const nic =
                document.getElementById("nic");

        const farmDescription =
                document.getElementById("farmDescription");


        function toggleFarmerFields() {

            if (accountType.value === "FARMER") {

                farmerSection.classList.add("show");

                farmName.required = true;
                nic.required = true;
                farmDescription.required = true;

            } else {

                farmerSection.classList.remove("show");

                farmName.required = false;
                nic.required = false;
                farmDescription.required = false;
            }
        }


        accountType.addEventListener(
                "change",
                toggleFarmerFields
        );


        toggleFarmerFields();


        const password =
                document.getElementById("password");

        const passwordIcon =
                document.getElementById("passwordIcon");

        const togglePassword =
                document.getElementById("togglePassword");


        togglePassword.addEventListener("click", function () {

            if (password.type === "password") {

                password.type = "text";

                passwordIcon.classList.remove("bi-eye");
                passwordIcon.classList.add("bi-eye-slash");

                togglePassword.setAttribute(
                        "aria-label",
                        "Hide password"
                );

            } else {

                password.type = "password";

                passwordIcon.classList.remove("bi-eye-slash");
                passwordIcon.classList.add("bi-eye");

                togglePassword.setAttribute(
                        "aria-label",
                        "Show password"
                );
            }
        });


        const confirmPassword =
                document.getElementById("confirmPassword");

        const confirmPasswordIcon =
                document.getElementById("confirmPasswordIcon");

        const toggleConfirmPassword =
                document.getElementById("toggleConfirmPassword");


        toggleConfirmPassword.addEventListener("click", function () {

            if (confirmPassword.type === "password") {

                confirmPassword.type = "text";

                confirmPasswordIcon.classList.remove("bi-eye");

                confirmPasswordIcon.classList.add(
                        "bi-eye-slash"
                );

                toggleConfirmPassword.setAttribute(
                        "aria-label",
                        "Hide confirm password"
                );

            } else {

                confirmPassword.type = "password";

                confirmPasswordIcon.classList.remove(
                        "bi-eye-slash"
                );

                confirmPasswordIcon.classList.add("bi-eye");

                toggleConfirmPassword.setAttribute(
                        "aria-label",
                        "Show confirm password"
                );
            }
        });


        const passwordMessage =
                document.getElementById("passwordMessage");


        function checkPasswordMatch() {

            if (confirmPassword.value.length === 0) {

                passwordMessage.className =
                        "password-message";

                passwordMessage.innerHTML = "";

                return;
            }


            if (password.value === confirmPassword.value) {

                passwordMessage.className =
                        "password-message match";

                passwordMessage.innerHTML =
                        '<i class="bi bi-check-circle-fill"></i> Passwords match';

            } else {

                passwordMessage.className =
                        "password-message not-match";

                passwordMessage.innerHTML =
                        '<i class="bi bi-x-circle-fill"></i> Passwords do not match';
            }
        }


        password.addEventListener(
                "input",
                checkPasswordMatch
        );


        confirmPassword.addEventListener(
                "input",
                checkPasswordMatch
        );


        const registerForm =
                document.getElementById("registerForm");

        const registerButton =
                document.getElementById("registerButton");


        registerForm.addEventListener("submit", function (event) {

            if (password.value !== confirmPassword.value) {

                event.preventDefault();

                passwordMessage.className =
                        "password-message not-match";

                passwordMessage.innerHTML =
                        '<i class="bi bi-x-circle-fill"></i> Passwords do not match';

                confirmPassword.focus();

                return;
            }


            registerButton.disabled = true;

            registerButton.innerHTML =
                    '<span class="spinner-border spinner-border-sm me-2" role="status"></span>'
                    + 'Creating Account...';
        });

    });
</script>

</body>

</html>