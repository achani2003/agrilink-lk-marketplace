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
    String settings_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(settings_contextPath + "/login");
        return;
    }

    Object settings_roleObj = session.getAttribute("role");
    String settings_role = settings_roleObj == null ? "" : settings_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(settings_role)) {
        response.sendRedirect(settings_contextPath + "/login");
        return;
    }

    Object settings_fullNameObj = session.getAttribute("fullName");
    Object settings_emailObj = session.getAttribute("email");
    Object settings_usernameObj = session.getAttribute("username");

    String settings_fullName = settings_fullNameObj == null ? "Administrator" : settings_fullNameObj.toString();
    String settings_email = settings_emailObj == null ? "" : settings_emailObj.toString();
    String settings_username = settings_usernameObj == null ? "" : settings_usernameObj.toString();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (success == null) {
        success = "";
    }

    if (error == null) {
        error = "";
    }

    Object systemNameObj = request.getAttribute("systemName");
    Object contactEmailObj = request.getAttribute("contactEmail");
    Object contactPhoneObj = request.getAttribute("contactPhone");
    Object addressObj = request.getAttribute("address");

    String systemName = systemNameObj == null ? "AgriLink LK Online Agriculture Marketplace" : systemNameObj.toString();
    String contactEmail = contactEmailObj == null ? "support@agrilink.lk" : contactEmailObj.toString();
    String contactPhone = contactPhoneObj == null ? "0755716912" : contactPhoneObj.toString();
    String address = addressObj == null ? "Sri Lanka" : addressObj.toString();

    request.setAttribute("pageTitle", "Settings");
    request.setAttribute("pageSubtitle", "Manage admin profile, system information, and security settings");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Settings - AgriLink LK</title>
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
            background: linear-gradient(135deg, #14532d, #16a34a);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(20, 83, 45, 0.22);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #dcfce7;
            font-size: 14px;
        }

        .top-badge {
            background: rgba(255, 255, 255, 0.18);
            padding: 14px 20px;
            border-radius: 13px;
            text-align: center;
            min-width: 140px;
        }

        .top-badge strong {
            display: block;
            font-size: 18px;
        }

        .top-badge span {
            font-size: 12px;
            color: #dcfce7;
        }

        .alert {
            padding: 14px 16px;
            border-radius: 12px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: bold;
        }

        .alert-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .settings-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
            margin-bottom: 22px;
        }

        .settings-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .settings-card.full {
            grid-column: 1 / -1;
        }

        .card-header {
            margin-bottom: 20px;
            padding-bottom: 14px;
            border-bottom: 1px solid #e5e7eb;
        }

        .card-header h3 {
            margin: 0;
            color: #14532d;
            font-size: 20px;
        }

        .card-header p {
            margin: 6px 0 0 0;
            color: #6b7280;
            font-size: 13px;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }

        .form-group {
            margin-bottom: 18px;
        }

        .form-group label {
            display: block;
            font-size: 14px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
            color: #111827;
            box-sizing: border-box;
        }

        .form-group textarea {
            min-height: 100px;
            resize: vertical;
        }

        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            border-color: #16a34a;
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15);
        }

        .form-help {
            display: block;
            margin-top: 5px;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .btn {
            display: inline-block;
            padding: 11px 16px;
            border-radius: 10px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 13px;
            font-weight: bold;
            transition: 0.25s;
            text-align: center;
            white-space: nowrap;
        }

        .btn-primary {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #15803d;
        }

        .btn-info {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-info:hover {
            background: #0369a1;
        }

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .btn-danger {
            background: #dc2626;
            color: #ffffff;
        }

        .btn-danger:hover {
            background: #b91c1c;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        .button-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 5px;
        }

        .info-list {
            display: grid;
            gap: 14px;
        }

        .info-item {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 13px;
            background: #f9fafb;
            border-radius: 10px;
            border: 1px solid #e5e7eb;
            font-size: 14px;
        }

        .info-item strong {
            color: #374151;
        }

        .info-item span {
            color: #14532d;
            font-weight: bold;
            text-align: right;
        }

        .danger-zone {
            background: #fff7f7;
            border: 1px solid #fecaca;
            border-radius: 14px;
            padding: 18px;
        }

        .danger-zone h4 {
            margin: 0 0 8px 0;
            color: #991b1b;
            font-size: 17px;
        }

        .danger-zone p {
            margin: 0 0 15px 0;
            color: #7f1d1d;
            font-size: 13px;
            line-height: 1.6;
        }

        @media(max-width: 1000px) {
            .settings-grid {
                grid-template-columns: 1fr;
            }

            .settings-card.full {
                grid-column: auto;
            }
        }

        @media(max-width: 700px) {
            .page-content {
                padding: 15px;
            }

            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .form-row {
                grid-template-columns: 1fr;
            }

            .settings-card {
                padding: 18px;
            }

            .button-row .btn {
                width: 100%;
            }

            .info-item {
                flex-direction: column;
            }

            .info-item span {
                text-align: left;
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
            <div>
                <h2>System Settings</h2>
                <p>Manage admin profile, marketplace information, password, and system options.</p>
            </div>

            <div class="top-badge">
                <strong>ADMIN</strong>
                <span>Settings Panel</span>
            </div>
        </div>

        <% if (!success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <%= text(success) %>
            </div>
        <% } %>

        <% if (!error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <%= text(error) %>
            </div>
        <% } %>

        <div class="settings-grid">

            <div class="settings-card">
                <div class="card-header">
                    <h3>Admin Profile</h3>
                    <p>Update administrator profile details.</p>
                </div>

                <form action="<%= settings_contextPath %>/admin" method="post">
                    <input type="hidden" name="action" value="updateAdminProfile">

                    <div class="form-group">
                        <label>Full Name</label>
                        <input type="text"
                               name="fullName"
                               value="<%= text(settings_fullName) %>"
                               placeholder="Enter admin full name"
                               required>
                    </div>

                    <div class="form-group">
                        <label>Username</label>
                        <input type="text"
                               name="username"
                               value="<%= text(settings_username) %>"
                               placeholder="Enter username">
                    </div>

                    <div class="form-group">
                        <label>Email</label>
                        <input type="email"
                               name="email"
                               value="<%= text(settings_email) %>"
                               placeholder="Enter email address">
                    </div>

                    <div class="button-row">
                        <button type="submit" class="btn btn-primary">
                            Save Profile
                        </button>

                        <a href="<%= settings_contextPath %>/admin?action=dashboard" class="btn btn-light">
                            Cancel
                        </a>
                    </div>
                </form>
            </div>

            <div class="settings-card">
                <div class="card-header">
                    <h3>Change Password</h3>
                    <p>Update your admin account password.</p>
                </div>

                <form action="<%= settings_contextPath %>/admin" method="post"
                      onsubmit="return validatePasswordForm();">

                    <input type="hidden" name="action" value="changeAdminPassword">

                    <div class="form-group">
                        <label>Current Password</label>
                        <input type="password"
                               name="currentPassword"
                               id="currentPassword"
                               placeholder="Enter current password"
                               required>
                    </div>

                    <div class="form-group">
                        <label>New Password</label>
                        <input type="password"
                               name="newPassword"
                               id="newPassword"
                               placeholder="Enter new password"
                               required>
                        <span class="form-help">Password should contain at least 6 characters.</span>
                    </div>

                    <div class="form-group">
                        <label>Confirm New Password</label>
                        <input type="password"
                               name="confirmPassword"
                               id="confirmPassword"
                               placeholder="Confirm new password"
                               required>
                    </div>

                    <div class="button-row">
                        <button type="submit" class="btn btn-warning">
                            Change Password
                        </button>

                        <button type="reset" class="btn btn-light">
                            Clear
                        </button>
                    </div>
                </form>
            </div>

            <div class="settings-card full">
                <div class="card-header">
                    <h3>Marketplace Information</h3>
                    <p>Update public system information.</p>
                </div>

                <form action="<%= settings_contextPath %>/admin" method="post">
                    <input type="hidden" name="action" value="updateSystemSettings">

                    <div class="form-row">
                        <div class="form-group">
                            <label>System Name</label>
                            <input type="text"
                                   name="systemName"
                                   value="<%= text(systemName) %>"
                                   placeholder="System name"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>Contact Email</label>
                            <input type="email"
                                   name="contactEmail"
                                   value="<%= text(contactEmail) %>"
                                   placeholder="Contact email">
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label>Contact Phone</label>
                            <input type="text"
                                   name="contactPhone"
                                   value="<%= text(contactPhone) %>"
                                   placeholder="Contact phone number">
                        </div>

                        <div class="form-group">
                            <label>System Status</label>
                            <select name="systemStatus">
                                <option value="ACTIVE" selected>Active</option>
                                <option value="MAINTENANCE">Maintenance Mode</option>
                                <option value="DISABLED">Disabled</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Address / Location</label>
                        <textarea name="address"
                                  placeholder="Enter system address"><%= text(address) %></textarea>
                    </div>

                    <div class="button-row">
                        <button type="submit" class="btn btn-primary">
                            Save System Settings
                        </button>

                        <button type="reset" class="btn btn-light">
                            Reset Form
                        </button>
                    </div>
                </form>
            </div>

            <div class="settings-card">
                <div class="card-header">
                    <h3>System Information</h3>
                    <p>Current project and environment details.</p>
                </div>

                <div class="info-list">
                    <div class="info-item">
                        <strong>Project Name</strong>
                        <span>AgriLink LK</span>
                    </div>

                    <div class="info-item">
                        <strong>Technology</strong>
                        <span>JSP / Servlet / JDBC</span>
                    </div>

                    <div class="info-item">
                        <strong>Database</strong>
                        <span>agrilink_lk_db</span>
                    </div>

                    <div class="info-item">
                        <strong>Package</strong>
                        <span>com.agrilink</span>
                    </div>

                    <div class="info-item">
                        <strong>User Role</strong>
                        <span><%= text(settings_role) %></span>
                    </div>
                </div>
            </div>

            <div class="settings-card">
                <div class="card-header">
                    <h3>Quick Maintenance</h3>
                    <p>Useful admin maintenance actions.</p>
                </div>

                <div class="button-row">
                    <a href="<%= settings_contextPath %>/admin?action=reports" class="btn btn-info">
                        View Reports
                    </a>

                    <a href="<%= settings_contextPath %>/admin?action=notifications" class="btn btn-primary">
                        Notifications
                    </a>

                    <a href="<%= settings_contextPath %>/admin?action=dashboard" class="btn btn-light">
                        Dashboard
                    </a>
                </div>

                <br>

                <div class="danger-zone">
                    <h4>Danger Zone</h4>
                    <p>
                        Use these actions carefully. They can affect system data or admin session.
                    </p>

                    <div class="button-row">
                        <a href="<%= settings_contextPath %>/admin?action=clearReadNotifications"
                           class="btn btn-warning"
                           onclick="return confirm('Clear all read notifications?');">
                            Clear Read Notifications
                        </a>

                        <a href="<%= settings_contextPath %>/logout"
                           class="btn btn-danger"
                           onclick="return confirm('Are you sure you want to logout?');">
                            Logout
                        </a>
                    </div>
                </div>
            </div>

        </div>

    </div>

</div>

<script>
    function validatePasswordForm() {
        var currentPassword = document.getElementById("currentPassword").value;
        var newPassword = document.getElementById("newPassword").value;
        var confirmPassword = document.getElementById("confirmPassword").value;

        if (currentPassword.trim() === "") {
            alert("Please enter current password.");
            return false;
        }

        if (newPassword.length < 6) {
            alert("New password must contain at least 6 characters.");
            return false;
        }

        if (newPassword !== confirmPassword) {
            alert("New password and confirm password do not match.");
            return false;
        }

        return confirm("Are you sure you want to change password?");
    }
</script>

</body>
</html>