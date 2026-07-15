<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>

<%!
    private String safe(Object value) {
        if (value == null) {
            return "";
        }

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private int getIntValue(Object value) {
        if (value == null) {
            return 0;
        }

        if (value instanceof Number) {
            return ((Number) value).intValue();
        }

        try {
            return Integer.parseInt(value.toString());
        } catch (Exception e) {
            return 0;
        }
    }
%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Object profileRoleObj = session.getAttribute("role");
    String profileRole = profileRoleObj == null ? "" : profileRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(profileRole)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Map<String, Object> buyer =
            (Map<String, Object>) request.getAttribute("buyer");

    if (buyer == null || buyer.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/buyer?action=profile");
        return;
    }

    String contextPath = request.getContextPath();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    String fullName = safe(buyer.get("full_name"));
    String email = safe(buyer.get("email"));
    String phone = safe(buyer.get("phone"));
    String district = safe(buyer.get("district"));
    String city = safe(buyer.get("city"));
    String addressLine = safe(buyer.get("address_line"));
    String userStatus = safe(buyer.get("user_status"));
    String createdAt = safe(buyer.get("created_at"));

    int buyerId = getIntValue(buyer.get("buyer_id"));
    int userId = getIntValue(buyer.get("user_id"));
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Profile - AgriLink LK</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #eef7f0;
            color: #1f2937;
        }

        .main {
            margin-left: 230px;
            padding: 26px;
        }

        .hero {
            background: linear-gradient(135deg, #1b5e20, #2e7d32, #66bb6a);
            border-radius: 22px;
            padding: 26px;
            color: white;
            box-shadow: 0 12px 30px rgba(27, 94, 32, 0.25);
            margin-bottom: 24px;
            position: relative;
            overflow: hidden;
        }

        .hero:after {
            content: "";
            position: absolute;
            right: -70px;
            top: -70px;
            width: 220px;
            height: 220px;
            background: rgba(255,255,255,0.12);
            border-radius: 50%;
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            gap: 20px;
            align-items: center;
        }

        .hero h1 {
            margin: 0;
            font-size: 30px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #e8f5e9;
            line-height: 1.6;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            display: inline-block;
            padding: 11px 15px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 14px;
            border: none;
            cursor: pointer;
            transition: 0.2s;
            font-weight: bold;
            text-align: center;
        }

        .btn-primary {
            background: white;
            color: #1b5e20;
        }

        .btn-primary:hover {
            background: #e8f5e9;
        }

        .btn-outline {
            background: rgba(255,255,255,0.15);
            color: white;
            border: 1px solid rgba(255,255,255,0.35);
        }

        .btn-outline:hover {
            background: rgba(255,255,255,0.25);
        }

        .btn-green {
            background: #2e7d32;
            color: white;
        }

        .btn-green:hover {
            background: #1b5e20;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
        }

        .profile-grid {
            display: grid;
            grid-template-columns: 0.75fr 1.25fr;
            gap: 22px;
        }

        .panel {
            background: white;
            border-radius: 18px;
            padding: 22px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: center;
            margin-bottom: 16px;
        }

        .panel h2 {
            margin: 0;
            color: #1b5e20;
            font-size: 22px;
        }

        .profile-card {
            text-align: center;
        }

        .avatar {
            width: 95px;
            height: 95px;
            border-radius: 50%;
            background: linear-gradient(135deg, #1b5e20, #66bb6a);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 38px;
            font-weight: bold;
            margin: 0 auto 16px;
            box-shadow: 0 10px 22px rgba(27,94,32,0.25);
        }

        .profile-name {
            font-size: 22px;
            font-weight: bold;
            color: #1b5e20;
            margin-bottom: 6px;
        }

        .profile-email {
            color: #6b7280;
            font-size: 14px;
            word-break: break-word;
        }

        .badge {
            padding: 6px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: bold;
            display: inline-block;
            margin-top: 14px;
        }

        .badge-green {
            background: #e8f5e9;
            color: #1b5e20;
        }

        .badge-red {
            background: #ffebee;
            color: #c62828;
        }

        .info-list {
            display: grid;
            gap: 12px;
            margin-top: 18px;
        }

        .info-row {
            display: grid;
            grid-template-columns: 135px 1fr;
            gap: 12px;
            padding: 12px;
            background: #f8fafc;
            border-radius: 14px;
            border: 1px solid #e5e7eb;
            text-align: left;
        }

        .info-label {
            color: #6b7280;
            font-size: 13px;
            font-weight: bold;
        }

        .info-value {
            color: #111827;
            font-size: 14px;
            font-weight: bold;
            line-height: 1.5;
            word-break: break-word;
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

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        input, textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #d1d5db;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            outline: none;
            font-family: Arial, sans-serif;
        }

        textarea {
            resize: vertical;
            min-height: 95px;
        }

        input:focus, textarea:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46,125,50,0.12);
        }

        input[readonly] {
            background: #f3f4f6;
            color: #6b7280;
            cursor: not-allowed;
        }

        .success {
            background: #e8f5e9;
            color: #1b5e20;
            padding: 13px 15px;
            border-radius: 14px;
            margin-bottom: 15px;
            border: 1px solid #c8e6c9;
            font-weight: bold;
        }

        .error {
            background: #ffebee;
            color: #c62828;
            padding: 13px 15px;
            border-radius: 14px;
            margin-bottom: 15px;
            border: 1px solid #ffcdd2;
            font-weight: bold;
        }

        .help-box {
            background: #f8fafc;
            border-left: 5px solid #2e7d32;
            padding: 16px;
            border-radius: 14px;
            margin-top: 18px;
        }

        .help-box h3 {
            margin: 0 0 8px;
            color: #1b5e20;
        }

        .help-box ul {
            margin: 0;
            padding-left: 18px;
            color: #4b5563;
            line-height: 1.8;
            font-size: 14px;
        }

        .action-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 6px;
        }

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .profile-grid {
                grid-template-columns: 1fr;
            }

            .hero-content {
                flex-direction: column;
                align-items: flex-start;
            }

            .hero-actions {
                justify-content: flex-start;
            }
        }

        @media(max-width: 700px) {
            .main {
                margin-left: 0;
                padding: 14px;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .info-row {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/buyer-buyer-sidebar.jsp" />

<div class="main">

    <div class="hero">
        <div class="hero-content">
            <div>
                <h1>My Profile 👤</h1>
                <p>
                    Manage your buyer account details, contact number, and delivery address.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/buyer?action=dashboard" class="btn btn-primary">
                    Dashboard
                </a>

                <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-outline">
                    My Orders
                </a>
            </div>
        </div>
    </div>

    <%
        if ("updated".equals(success)) {
    %>
        <div class="success">Profile updated successfully.</div>
    <%
        }

        if ("empty".equals(error)) {
    %>
        <div class="error">Please fill all required fields.</div>
    <%
        } else if ("update_failed".equals(error)) {
    %>
        <div class="error">Profile update failed. Please try again.</div>
    <%
        }
    %>

    <div class="profile-grid">

        <div>

            <div class="panel profile-card">
                <div class="avatar">
                    <%= fullName.trim().isEmpty() ? "B" : fullName.substring(0, 1).toUpperCase() %>
                </div>

                <div class="profile-name"><%= fullName %></div>
                <div class="profile-email"><%= email %></div>

                <%
                    if ("ACTIVE".equalsIgnoreCase(userStatus)) {
                %>
                    <span class="badge badge-green">ACTIVE BUYER</span>
                <%
                    } else {
                %>
                    <span class="badge badge-red"><%= userStatus.trim().isEmpty() ? "UNKNOWN" : userStatus %></span>
                <%
                    }
                %>

                <div class="info-list">

                    <div class="info-row">
                        <div class="info-label">Buyer ID</div>
                        <div class="info-value"><%= buyerId %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">User ID</div>
                        <div class="info-value"><%= userId %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Phone</div>
                        <div class="info-value"><%= phone %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">District</div>
                        <div class="info-value"><%= district %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">City</div>
                        <div class="info-value"><%= city %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Joined Date</div>
                        <div class="info-value"><%= createdAt %></div>
                    </div>

                </div>
            </div>

            <div class="panel">
                <h2>Profile Notes</h2>

                <div class="help-box">
                    <h3>Important</h3>
                    <ul>
                        <li>Your email is read-only for account safety.</li>
                        <li>Keep your phone number updated.</li>
                        <li>Delivery address is used when placing orders.</li>
                        <li>Changing address here helps future orders.</li>
                    </ul>
                </div>
            </div>

        </div>

        <div>

            <div class="panel">

                <div class="panel-header">
                    <h2>Edit Profile</h2>
                </div>

                <form action="<%= contextPath %>/buyer" method="post">

                    <input type="hidden" name="action" value="updateProfile">

                    <div class="form-grid">

                        <div class="form-group">
                            <label>Full Name *</label>
                            <input type="text"
                                   name="fullName"
                                   value="<%= fullName %>"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>Email</label>
                            <input type="email"
                                   value="<%= email %>"
                                   readonly>
                        </div>

                        <div class="form-group">
                            <label>Phone *</label>
                            <input type="text"
                                   name="phone"
                                   value="<%= phone %>"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>District *</label>
                            <input type="text"
                                   name="district"
                                   value="<%= district %>"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>City *</label>
                            <input type="text"
                                   name="city"
                                   value="<%= city %>"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>Account Status</label>
                            <input type="text"
                                   value="<%= userStatus %>"
                                   readonly>
                        </div>

                        <div class="form-group full">
                            <label>Address Line *</label>
                            <textarea name="addressLine" required><%= addressLine %></textarea>
                        </div>

                    </div>

                    <div class="action-row">
                        <button type="submit" class="btn btn-green">
                            Save Changes
                        </button>

                        <a href="<%= contextPath %>/buyer?action=profile" class="btn btn-gray">
                            Reset
                        </a>
                    </div>

                </form>

            </div>

        </div>

    </div>

</div>

</body>
</html>