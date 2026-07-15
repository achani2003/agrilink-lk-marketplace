<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
    private String text(Object value) {
        if (value == null) {
            return "";
        }

        String s = value.toString();

        s = s.replace("&", "&amp;");
        s = s.replace("<", "&lt;");
        s = s.replace(">", "&gt;");
        s = s.replace("\"", "&quot;");
        s = s.replace("'", "&#x27;");

        return s;
    }
%>

<%
    String contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Object roleObj = session.getAttribute("role");
    String role = roleObj == null ? "" : roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    String error = request.getParameter("error");
    String success = request.getParameter("success");

    request.setAttribute("pageTitle", "Add Delivery Officer");
    request.setAttribute("pageSubtitle", "Create new delivery officer account");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Delivery Officer - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f7f4;
            color: #1f2937;
        }

        .page-content {
            padding: 25px;
        }

        .top-panel {
            background: linear-gradient(135deg, #14532d, #0284c7);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            box-shadow: 0 8px 22px rgba(2, 132, 199, 0.20);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #dbeafe;
            font-size: 14px;
        }

        .form-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 24px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
            max-width: 1250px;
        }

        .form-title {
            margin: 0 0 18px 0;
            font-size: 20px;
            color: #14532d;
        }

        .alert {
            padding: 13px 15px;
            border-radius: 10px;
            margin-bottom: 18px;
            font-size: 14px;
            font-weight: bold;
        }

        .alert-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .alert-error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 18px;
        }

        .form-group {
            margin-bottom: 16px;
        }

        label {
            display: block;
            margin-bottom: 7px;
            color: #374151;
            font-weight: bold;
            font-size: 14px;
        }

        .required {
            color: #dc2626;
        }

        .form-control {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.15);
        }

        .help-text {
            display: block;
            margin-top: 5px;
            font-size: 12px;
            color: #6b7280;
        }

        .button-row {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 10px;
        }

        .btn {
            display: inline-block;
            padding: 12px 18px;
            border-radius: 10px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 14px;
            font-weight: bold;
            transition: 0.25s;
            text-align: center;
        }

        .btn-primary {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #0369a1;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        @media(max-width: 700px) {
            .page-content {
                padding: 15px;
            }

            .form-card {
                padding: 18px;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .button-row .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/admin-sidebar.jsp" />

<div class="main">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="page-content">

        <div class="top-panel">
            <h2>Add Delivery Officer</h2>
            <p>Create a new delivery officer account for order delivery management.</p>
        </div>

        <div class="form-card">

            <h3 class="form-title">Delivery Officer Details</h3>

            <% if ("required".equals(error)) { %>
                <div class="alert alert-error">
                    Please fill all required fields.
                </div>
            <% } else if ("failed".equals(error)) { %>
                <div class="alert alert-error">
                    Failed to create delivery officer. Email may already exist.
                </div>
            <% } %>

            <% if ("created".equals(success)) { %>
                <div class="alert alert-success">
                    Delivery officer created successfully.
                </div>
            <% } %>

            <form action="<%= contextPath %>/admin" method="post" onsubmit="return validateDeliveryOfficerForm();">
                <input type="hidden" name="action" value="insertDeliveryOfficer">

                <div class="form-grid">

                    <div class="form-group">
                        <label>Full Name <span class="required">*</span></label>
                        <input class="form-control"
                               type="text"
                               name="fullName"
                               id="fullName"
                               placeholder="Enter officer full name"
                               required>
                    </div>

                    <div class="form-group">
                        <label>Email <span class="required">*</span></label>
                        <input class="form-control"
                               type="email"
                               name="email"
                               id="email"
                               placeholder="delivery@example.com"
                               required>
                    </div>

                    <div class="form-group">
                        <label>Phone</label>
                        <input class="form-control"
                               type="text"
                               name="phone"
                               id="phone"
                               placeholder="0771234567">
                    </div>

                    <div class="form-group">
                        <label>Vehicle No <span class="required">*</span></label>
                        <input class="form-control"
                               type="text"
                               name="vehicleNo"
                               id="vehicleNo"
                               placeholder="ABC-1234"
                               required>
                    </div>

                    <div class="form-group">
                        <label>Assigned District <span class="required">*</span></label>
                        <input class="form-control"
                               type="text"
                               name="assignedDistrict"
                               id="assignedDistrict"
                               placeholder="Colombo"
                               required>
                        <span class="help-text">Example: Colombo, Badulla, Kandy</span>
                    </div>

                    <div class="form-group">
                        <label>Availability Status</label>
                        <select class="form-control" name="availabilityStatus" id="availabilityStatus">
                            <option value="AVAILABLE">AVAILABLE</option>
                            <option value="BUSY">BUSY</option>
                            <option value="INACTIVE">INACTIVE</option>
                        </select>
                    </div>

                    <div class="form-group">
                        <label>Password <span class="required">*</span></label>
                        <input class="form-control"
                               type="password"
                               name="password"
                               id="password"
                               placeholder="Enter password"
                               required>
                        <span class="help-text">Minimum 5 characters recommended.</span>
                    </div>

                    <div class="form-group">
                        <label>Confirm Password <span class="required">*</span></label>
                        <input class="form-control"
                               type="password"
                               id="confirmPassword"
                               placeholder="Re-enter password"
                               required>
                    </div>

                </div>

                <div class="button-row">
                    <button type="submit" class="btn btn-primary">
                        Save Delivery Officer
                    </button>

                    <a href="<%= contextPath %>/admin?action=officers" class="btn btn-light">
                        Cancel
                    </a>
                </div>
            </form>

        </div>

    </div>

</div>

<script>
    function validateDeliveryOfficerForm() {
        var fullName = document.getElementById("fullName").value.trim();
        var email = document.getElementById("email").value.trim();
        var vehicleNo = document.getElementById("vehicleNo").value.trim();
        var assignedDistrict = document.getElementById("assignedDistrict").value.trim();
        var password = document.getElementById("password").value;
        var confirmPassword = document.getElementById("confirmPassword").value;

        if (fullName.length === 0) {
            alert("Please enter full name.");
            return false;
        }

        if (email.length === 0) {
            alert("Please enter email.");
            return false;
        }

        if (vehicleNo.length === 0) {
            alert("Please enter vehicle number.");
            return false;
        }

        if (assignedDistrict.length === 0) {
            alert("Please enter assigned district.");
            return false;
        }

        if (password.length < 5) {
            alert("Password must be at least 5 characters.");
            return false;
        }

        if (password !== confirmPassword) {
            alert("Password and confirm password do not match.");
            return false;
        }

        return true;
    }
</script>

</body>
</html>