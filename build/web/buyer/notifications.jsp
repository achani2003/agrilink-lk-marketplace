<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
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

    private boolean isUnread(Object value) {
        int readValue = getIntValue(value);
        return readValue == 0;
    }

    private String typeIcon(Object value) {
        if (value == null) {
            return "🔔";
        }

        String type = value.toString().trim().toUpperCase();

        if ("ACCOUNT".equals(type)) {
            return "👤";
        } else if ("ORDER".equals(type)) {
            return "📦";
        } else if ("PAYMENT".equals(type)) {
            return "💳";
        } else if ("DELIVERY".equals(type)) {
            return "🚚";
        } else if ("REVIEW".equals(type)) {
            return "⭐";
        }

        return "🔔";
    }

    private String typeClass(Object value) {
        if (value == null) {
            return "type-badge gray";
        }

        String type = value.toString().trim().toUpperCase();

        if ("ACCOUNT".equals(type)) {
            return "type-badge green";
        } else if ("ORDER".equals(type)) {
            return "type-badge blue";
        } else if ("PAYMENT".equals(type)) {
            return "type-badge purple";
        } else if ("DELIVERY".equals(type)) {
            return "type-badge orange";
        } else if ("REVIEW".equals(type)) {
            return "type-badge yellow";
        }

        return "type-badge gray";
    }
%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Object notiRoleObj = session.getAttribute("role");
    String notiRole = notiRoleObj == null ? "" : notiRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(notiRole)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    List<Map<String, Object>> notificationList =
            (List<Map<String, Object>>) request.getAttribute("notificationList");

    if (notificationList == null) {
        response.sendRedirect(request.getContextPath() + "/buyer?action=notifications");
        return;
    }

    String contextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    int totalNotifications = notificationList.size();
    int unreadCount = 0;
    int readCount = 0;
    int accountCount = 0;

    for (Map<String, Object> nRow : notificationList) {
        if (isUnread(nRow.get("is_read"))) {
            unreadCount++;
        } else {
            readCount++;
        }

        if ("ACCOUNT".equalsIgnoreCase(safe(nRow.get("notification_type")))) {
            accountCount++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Notifications - AgriLink LK</title>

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
            padding: 10px 14px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 13px;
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

        .btn-blue {
            background: #0277bd;
            color: white;
        }

        .btn-blue:hover {
            background: #01579b;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 24px;
        }

        .stat-card {
            background: white;
            border-radius: 18px;
            padding: 18px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            position: relative;
            overflow: hidden;
        }

        .stat-card:before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            height: 5px;
            width: 100%;
            background: #2e7d32;
        }

        .stat-card.warning:before {
            background: #f59e0b;
        }

        .stat-card.blue:before {
            background: #0277bd;
        }

        .stat-card.gray:before {
            background: #6b7280;
        }

        .stat-title {
            color: #6b7280;
            font-size: 14px;
            font-weight: bold;
        }

        .stat-number {
            margin-top: 12px;
            font-size: 28px;
            font-weight: bold;
            color: #1b5e20;
        }

        .stat-note {
            margin-top: 6px;
            color: #6b7280;
            font-size: 13px;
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

        .notification-list {
            display: grid;
            gap: 15px;
        }

        .notification-card {
            display: grid;
            grid-template-columns: 56px 1fr auto;
            gap: 14px;
            align-items: flex-start;
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 18px;
            transition: 0.2s;
        }

        .notification-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(15,23,42,0.08);
            border-color: #a5d6a7;
        }

        .notification-card.unread {
            background: #f1f8f4;
            border-color: #a5d6a7;
        }

        .notification-icon {
            width: 48px;
            height: 48px;
            border-radius: 16px;
            background: white;
            border: 1px solid #e5e7eb;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .notification-title-row {
            display: flex;
            gap: 10px;
            align-items: center;
            flex-wrap: wrap;
            margin-bottom: 6px;
        }

        .notification-title {
            font-size: 17px;
            font-weight: bold;
            color: #1b5e20;
        }

        .notification-message {
            color: #374151;
            font-size: 14px;
            line-height: 1.6;
            margin-top: 7px;
        }

        .notification-meta {
            color: #6b7280;
            font-size: 12px;
            margin-top: 10px;
            line-height: 1.6;
        }

        .type-badge {
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: bold;
            display: inline-block;
            white-space: nowrap;
        }

        .read-badge {
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: bold;
            display: inline-block;
            white-space: nowrap;
            background: #f3f4f6;
            color: #374151;
        }

        .unread-badge {
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: bold;
            display: inline-block;
            white-space: nowrap;
            background: #fff8e1;
            color: #f57f17;
        }

        .green {
            background: #e8f5e9;
            color: #1b5e20;
        }

        .yellow {
            background: #fff8e1;
            color: #f57f17;
        }

        .blue {
            background: #e3f2fd;
            color: #01579b;
        }

        .purple {
            background: #ede7f6;
            color: #512da8;
        }

        .orange {
            background: #fff3e0;
            color: #ef6c00;
        }

        .gray {
            background: #f3f4f6;
            color: #374151;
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

        .empty {
            text-align: center;
            padding: 40px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        .empty h3 {
            margin: 0 0 8px;
            color: #1b5e20;
            font-size: 22px;
        }

        .inline-form {
            display: inline-block;
            margin: 0;
        }

        .help-box {
            background: #f8fafc;
            border-left: 5px solid #2e7d32;
            padding: 16px;
            border-radius: 14px;
            margin-top: 20px;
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

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .hero-content {
                flex-direction: column;
                align-items: flex-start;
            }

            .hero-actions {
                justify-content: flex-start;
            }

            .notification-card {
                grid-template-columns: 50px 1fr;
            }

            .notification-actions {
                grid-column: 1 / -1;
            }
        }

        @media(max-width: 700px) {
            .main {
                margin-left: 0;
                padding: 14px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .notification-card {
                grid-template-columns: 1fr;
            }

            .notification-icon {
                width: 44px;
                height: 44px;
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
                <h1>Notifications 🔔</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. View your account updates, order messages, and system notifications.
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

    <div class="stats-grid">

        <div class="stat-card">
            <div class="stat-title">Total Notifications</div>
            <div class="stat-number"><%= totalNotifications %></div>
            <div class="stat-note">All notifications received</div>
        </div>

        <div class="stat-card warning">
            <div class="stat-title">Unread</div>
            <div class="stat-number"><%= unreadCount %></div>
            <div class="stat-note">Need your attention</div>
        </div>

        <div class="stat-card gray">
            <div class="stat-title">Read</div>
            <div class="stat-number"><%= readCount %></div>
            <div class="stat-note">Already checked</div>
        </div>

        <div class="stat-card blue">
            <div class="stat-title">Account Type</div>
            <div class="stat-number"><%= accountCount %></div>
            <div class="stat-note">ACCOUNT notifications</div>
        </div>

    </div>

    <div class="panel">

        <div class="panel-header">
            <h2>Notification List</h2>

            <a href="<%= contextPath %>/buyer?action=notifications" class="btn btn-gray">
                Refresh
            </a>
        </div>

        <%
            if ("read".equals(success)) {
        %>
            <div class="success">Notification marked as read.</div>
        <%
            }

            if ("invalid_notification".equals(error)) {
        %>
            <div class="error">Invalid notification selected.</div>
        <%
            } else if ("read_failed".equals(error)) {
        %>
            <div class="error">Failed to mark notification as read.</div>
        <%
            }
        %>

        <%
            if (notificationList.isEmpty()) {
        %>
            <div class="empty">
                <h3>No notifications found</h3>
                <p>You do not have any notifications yet.</p>
                <a href="<%= contextPath %>/buyer?action=dashboard" class="btn btn-green">
                    Back to Dashboard
                </a>
            </div>
        <%
            } else {
        %>

            <div class="notification-list">

                <%
                    for (Map<String, Object> notification : notificationList) {

                        int notificationId = getIntValue(notification.get("notification_id"));
                        boolean unread = isUnread(notification.get("is_read"));
                %>

                    <div class="notification-card <%= unread ? "unread" : "" %>">

                        <div class="notification-icon">
                            <%= typeIcon(notification.get("notification_type")) %>
                        </div>

                        <div>
                            <div class="notification-title-row">
                                <div class="notification-title">
                                    <%= safe(notification.get("title")).trim().isEmpty()
                                            ? "Notification"
                                            : safe(notification.get("title")) %>
                                </div>

                                <span class="<%= typeClass(notification.get("notification_type")) %>">
                                    <%= safe(notification.get("notification_type")).trim().isEmpty()
                                            ? "GENERAL"
                                            : safe(notification.get("notification_type")).toUpperCase() %>
                                </span>

                                <%
                                    if (unread) {
                                %>
                                    <span class="unread-badge">UNREAD</span>
                                <%
                                    } else {
                                %>
                                    <span class="read-badge">READ</span>
                                <%
                                    }
                                %>
                            </div>

                            <div class="notification-message">
                                <%= safe(notification.get("message")).trim().isEmpty()
                                        ? "No message content."
                                        : safe(notification.get("message")) %>
                            </div>

                            <div class="notification-meta">
                                Notification ID: <%= notificationId %><br>
                                Created At: <%= safe(notification.get("created_at")) %>
                            </div>
                        </div>

                        <div class="notification-actions">
                            <%
                                if (unread) {
                            %>
                                <form class="inline-form"
                                      action="<%= contextPath %>/buyer"
                                      method="post">

                                    <input type="hidden" name="action" value="markNotificationRead">
                                    <input type="hidden" name="notificationId" value="<%= notificationId %>">

                                    <button type="submit" class="btn btn-green">
                                        Mark Read
                                    </button>
                                </form>
                            <%
                                } else {
                            %>
                                <button type="button" class="btn btn-gray" disabled>
                                    Already Read
                                </button>
                            <%
                                }
                            %>
                        </div>

                    </div>

                <%
                    }
                %>

            </div>

        <%
            }
        %>

        <div class="help-box">
            <h3>Notification Notes</h3>
            <ul>
                <li>New buyer and farmer registration notifications use notification type ACCOUNT.</li>
                <li>Unread notifications are highlighted in light green.</li>
                <li>Click Mark Read after checking a notification.</li>
                <li>Order and delivery updates may also appear here if your system inserts them.</li>
            </ul>
        </div>

    </div>

</div>

</body>
</html>