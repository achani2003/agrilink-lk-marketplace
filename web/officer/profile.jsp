<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>

<%!
    private String safe(Object value) {
        if (value == null) {
            return "";
        }

        String text = value.toString();

        return text.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String getString(Map<String, Object> row, String key) {
        try {
            if (row == null) {
                return "";
            }

            Object value = row.get(key);
            return value == null ? "" : value.toString();
        } catch (Exception e) {
            return "";
        }
    }

    private int getInt(Map<String, Object> row, String key) {
        try {
            if (row == null) {
                return 0;
            }

            Object value = row.get(key);

            if (value == null) {
                return 0;
            }

            if (value instanceof Number) {
                return ((Number) value).intValue();
            }

            return Integer.parseInt(value.toString());
        } catch (Exception e) {
            return 0;
        }
    }

    private String dateText(Object value) {
        if (value == null) {
            return "-";
        }

        String text = value.toString();

        if (text.length() >= 19) {
            return text.substring(0, 19);
        }

        return text;
    }

    private String badgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("ACTIVE".equals(status)
                || "APPROVED".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)
                || "INACTIVE".equals(status)) {
            return "badge-orange";
        }

        if ("BLOCKED".equals(status)
                || "SUSPENDED".equals(status)
                || "REJECTED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "UNKNOWN";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }
%>

<%
    String contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Object roleObj = session.getAttribute("role");
    String sessionRole = roleObj == null ? "" : roleObj.toString();

    if (!"AGRI_OFFICER".equalsIgnoreCase(sessionRole)
            && !"OFFICER".equalsIgnoreCase(sessionRole)
            && !"ADMIN".equalsIgnoreCase(sessionRole)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Map<String, Object> profile =
            (Map<String, Object>) request.getAttribute("profile");

    if (profile == null) {
        response.sendRedirect(contextPath + "/officer?action=profile");
        return;
    }

    int userId = getInt(profile, "user_id");

    String fullName = getString(profile, "full_name");
    String email = getString(profile, "email");
    String phone = getString(profile, "phone");
    String role = getString(profile, "role");
    String status = getString(profile, "status");

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    if (role.trim().isEmpty()) {
        role = "AGRI_OFFICER";
    }

    String avatarLetter = "O";

    if (!fullName.trim().isEmpty()) {
        avatarLetter = fullName.trim().substring(0, 1).toUpperCase();
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Officer Profile - AgriLink LK</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(37, 99, 235, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.12), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .officer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background:
                linear-gradient(135deg, rgba(15, 23, 42, 0.96), rgba(6, 95, 70, 0.92));
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(15, 23, 42, 0.22);
            margin-bottom: 22px;
            position: relative;
            overflow: hidden;
        }

        .hero::after {
            content: "";
            width: 260px;
            height: 260px;
            position: absolute;
            right: -90px;
            top: -90px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.14);
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            flex-wrap: wrap;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 13px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.20);
            font-size: 13px;
            font-weight: 900;
            margin-bottom: 12px;
        }

        .hero h1 {
            margin: 0;
            font-size: 34px;
            letter-spacing: -0.8px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #dcfce7;
            font-size: 14px;
            line-height: 1.6;
            max-width: 760px;
        }

        .hero-actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .btn {
            border: none;
            outline: none;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
            padding: 11px 14px;
            border-radius: 13px;
            font-size: 13px;
            font-weight: 900;
            cursor: pointer;
            transition: 0.2s ease;
            white-space: nowrap;
        }

        .btn-white {
            background: white;
            color: #065f46;
        }

        .btn-white:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 22px rgba(0, 0, 0, 0.16);
        }

        .btn-outline {
            background: rgba(255, 255, 255, 0.12);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-outline:hover {
            background: rgba(255, 255, 255, 0.22);
            transform: translateY(-2px);
        }

        .btn-primary {
            background: #16a34a;
            color: white;
        }

        .btn-primary:hover {
            background: #15803d;
        }

        .btn-blue {
            background: #2563eb;
            color: white;
        }

        .btn-blue:hover {
            background: #1d4ed8;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 0.8fr 1.2fr;
            gap: 22px;
            align-items: start;
        }

        .panel {
            background: rgba(255, 255, 255, 0.95);
            border: 1px solid #e5e7eb;
            border-radius: 26px;
            padding: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 16px;
            flex-wrap: wrap;
            margin-bottom: 18px;
        }

        .panel-title {
            margin: 0;
            font-size: 22px;
            color: #111827;
            letter-spacing: -0.4px;
        }

        .panel-subtitle {
            margin: 6px 0 0;
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
        }

        .message {
            padding: 13px 15px;
            border-radius: 16px;
            font-size: 14px;
            font-weight: 800;
            margin-bottom: 18px;
        }

        .message-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #bbf7d0;
        }

        .message-error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        .profile-card {
            text-align: center;
        }

        .profile-avatar {
            width: 110px;
            height: 110px;
            margin: 0 auto 16px;
            border-radius: 32px;
            background: linear-gradient(135deg, #dbeafe, #bbf7d0);
            color: #064e3b;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 46px;
            font-weight: 950;
            box-shadow: 0 14px 30px rgba(22, 163, 74, 0.18);
        }

        .profile-name {
            font-size: 25px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 6px;
        }

        .profile-role {
            color: #6b7280;
            font-size: 13px;
            font-weight: 900;
            margin-bottom: 14px;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 6px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 950;
            white-space: nowrap;
        }

        .badge-green {
            background: #dcfce7;
            color: #166534;
        }

        .badge-orange {
            background: #ffedd5;
            color: #9a3412;
        }

        .badge-red {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .info-list {
            margin-top: 20px;
            text-align: left;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 13px 0;
            border-bottom: 1px solid #f3f4f6;
            font-size: 14px;
        }

        .info-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .info-row span:first-child {
            color: #6b7280;
            font-weight: 900;
        }

        .info-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
            word-break: break-word;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 7px;
        }

        input {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 12px 13px;
            outline: none;
            font-size: 14px;
            background: white;
            color: #111827;
            transition: 0.2s ease;
        }

        input:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        input[readonly] {
            background: #f9fafb;
            color: #6b7280;
            cursor: not-allowed;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }

        .form-group {
            margin-bottom: 16px;
        }

        .form-group.full {
            grid-column: 1 / -1;
        }

        .help-text {
            color: #6b7280;
            font-size: 12px;
            margin-top: 6px;
            line-height: 1.5;
        }

        .summary-card {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 20px;
            padding: 18px;
            margin-top: 18px;
        }

        .summary-title {
            color: #166534;
            font-size: 15px;
            font-weight: 950;
            margin-bottom: 8px;
        }

        .summary-text {
            color: #4b5563;
            font-size: 13px;
            line-height: 1.7;
        }

        .security-box {
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            border-radius: 20px;
            padding: 18px;
            margin-top: 18px;
        }

        .security-title {
            color: #1e40af;
            font-size: 15px;
            font-weight: 950;
            margin-bottom: 8px;
        }

        .security-text {
            color: #374151;
            font-size: 13px;
            line-height: 1.7;
        }

        .actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 8px;
        }

        @media (max-width: 1300px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .officer-main-content {
                margin-left: 230px;
            }
        }

        @media (max-width: 768px) {
            .officer-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-group.full {
                grid-column: auto;
            }

            .actions .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/officer-officer-sidebar.jsp" />

<div class="officer-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">👤 Officer Account</div>
                    <h1>My Profile</h1>
                    <p>
                        Welcome, <%= safe(fullName) %>. View and update your officer account
                        contact information.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=dashboard">
                        🏠 Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=notifications">
                        🔔 Notifications
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/logout">
                        🚪 Logout
                    </a>
                </div>
            </div>
        </section>

        <% if (success != null) { %>
            <div class="message message-success">
                Profile updated successfully.
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="message message-error">
                Something went wrong. Please check details and try again.
            </div>
        <% } %>

        <div class="content-grid">

            <aside>

                <section class="panel profile-card">
                    <div class="profile-avatar">
                        <%= safe(avatarLetter) %>
                    </div>

                    <div class="profile-name">
                        <%= safe(fullName) %>
                    </div>

                    <div class="profile-role">
                        <%= statusText(role) %>
                    </div>

                    <span class="badge <%= badgeClass(status) %>">
                        <%= statusText(status) %>
                    </span>

                    <div class="info-list">
                        <div class="info-row">
                            <span>User ID</span>
                            <span>#<%= userId %></span>
                        </div>

                        <div class="info-row">
                            <span>Full Name</span>
                            <span><%= safe(fullName) %></span>
                        </div>

                        <div class="info-row">
                            <span>Email</span>
                            <span><%= email.trim().isEmpty() ? "-" : safe(email) %></span>
                        </div>

                        <div class="info-row">
                            <span>Phone</span>
                            <span><%= phone.trim().isEmpty() ? "-" : safe(phone) %></span>
                        </div>

                        <div class="info-row">
                            <span>Role</span>
                            <span><%= statusText(role) %></span>
                        </div>

                        <div class="info-row">
                            <span>Created</span>
                            <span><%= safe(dateText(profile.get("created_at"))) %></span>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Account Summary</h2>
                            <p class="panel-subtitle">
                                Officer role permissions.
                            </p>
                        </div>
                    </div>

                    <div class="summary-card">
                        <div class="summary-title">Agri Officer Access</div>
                        <div class="summary-text">
                            You can monitor farmers, review products, add quality inspections,
                            manage market prices, and read officer notifications.
                        </div>
                    </div>

                    <div class="security-box">
                        <div class="security-title">Security Note</div>
                        <div class="security-text">
                            Keep your login account safe. Log out after using the system
                            on public or shared computers.
                        </div>
                    </div>
                </section>

            </aside>

            <main>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Update Profile</h2>
                            <p class="panel-subtitle">
                                Edit your name, email, and phone number.
                            </p>
                        </div>
                    </div>

                    <form action="<%= contextPath %>/officer" method="post">
                        <input type="hidden" name="action" value="updateProfile">

                        <div class="form-grid">

                            <div class="form-group">
                                <label>User ID</label>
                                <input type="text"
                                       value="<%= userId %>"
                                       readonly>
                                <div class="help-text">
                                    User ID cannot be changed.
                                </div>
                            </div>

                            <div class="form-group">
                                <label>Role</label>
                                <input type="text"
                                       value="<%= safe(statusText(role)) %>"
                                       readonly>
                                <div class="help-text">
                                    Role is managed by admin.
                                </div>
                            </div>

                            <div class="form-group full">
                                <label>Full Name</label>
                                <input type="text"
                                       name="fullName"
                                       value="<%= safe(fullName) %>"
                                       placeholder="Enter full name"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>Email</label>
                                <input type="email"
                                       name="email"
                                       value="<%= safe(email) %>"
                                       placeholder="Enter email address">
                            </div>

                            <div class="form-group">
                                <label>Phone</label>
                                <input type="text"
                                       name="phone"
                                       value="<%= safe(phone) %>"
                                       placeholder="Enter phone number">
                            </div>

                            <div class="form-group">
                                <label>Status</label>
                                <input type="text"
                                       value="<%= safe(statusText(status)) %>"
                                       readonly>
                                <div class="help-text">
                                    Account status is managed by admin.
                                </div>
                            </div>

                            <div class="form-group">
                                <label>Created Date</label>
                                <input type="text"
                                       value="<%= safe(dateText(profile.get("created_at"))) %>"
                                       readonly>
                            </div>

                        </div>

                        <div class="actions">
                            <button type="submit" class="btn btn-primary">
                                ✅ Update Profile
                            </button>

                            <a class="btn btn-blue" href="<%= contextPath %>/officer?action=dashboard">
                                Dashboard
                            </a>

                            <a class="btn btn-gray" href="<%= contextPath %>/officer?action=profile">
                                Reset
                            </a>
                        </div>
                    </form>
                </section>

            </main>

        </div>

    </div>
</div>

</body>
</html>