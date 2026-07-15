<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>

<%!
    private Object getObjValue(Object obj, String key) {
        if (obj == null || key == null) {
            return "";
        }

        try {
            if (obj instanceof Map) {
                Map map = (Map) obj;

                if (map.containsKey(key)) {
                    return map.get(key);
                }

                String lowerKey = key.toLowerCase();

                if (map.containsKey(lowerKey)) {
                    return map.get(lowerKey);
                }
            }

            String methodName = "get" + key.substring(0, 1).toUpperCase() + key.substring(1);
            Method method = obj.getClass().getMethod(methodName, new Class[]{});

            return method.invoke(obj, new Object[]{});

        } catch (Exception e) {
            return "";
        }
    }

    private Object getAnyValue(Object obj, String[] keys) {
        if (keys == null) {
            return "";
        }

        for (int i = 0; i < keys.length; i++) {
            Object value = getObjValue(obj, keys[i]);

            if (value != null && !value.toString().trim().isEmpty()) {
                return value;
            }
        }

        return "";
    }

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

    private boolean isReadValue(Object value) {
        if (value == null) {
            return false;
        }

        String s = value.toString().trim();

        if (s.isEmpty()) {
            return false;
        }

        return "1".equals(s)
                || "true".equalsIgnoreCase(s)
                || "READ".equalsIgnoreCase(s)
                || "SEEN".equalsIgnoreCase(s);
    }

    private String getReadStatusText(Object notification) {
        Object readObj = getAnyValue(notification, new String[]{
                "isRead", "is_read", "read", "readStatus", "read_status",
                "status", "notificationStatus", "notification_status"
        });

        if (isReadValue(readObj)) {
            return "READ";
        }

        return "UNREAD";
    }

    private String notificationStatusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("READ".equals(s) || "SEEN".equals(s)) {
            return "badge-success";
        }

        if ("UNREAD".equals(s) || "NEW".equals(s)) {
            return "badge-warning";
        }

        return "badge-info";
    }

    private String notificationTypeBadgeClass(String type) {
        if (type == null) {
            return "badge-info";
        }

        String s = type.trim().toUpperCase();

        if ("ORDER".equals(s) || "NEW_ORDER".equals(s)) {
            return "badge-warning";
        }

        if ("PAYMENT".equals(s)) {
            return "badge-success";
        }

        if ("DELIVERY".equals(s)) {
            return "badge-info";
        }

        if ("REVIEW".equals(s)) {
            return "badge-purple";
        }

        if ("LOW_STOCK".equals(s) || "ALERT".equals(s) || "WARNING".equals(s)) {
            return "badge-danger";
        }

        if ("SYSTEM".equals(s)) {
            return "badge-secondary";
        }

        return "badge-info";
    }

    private String readableType(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "-";
        }

        return value.trim().replace("_", " ");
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

    Object listObj = request.getAttribute("notifications");

    if (listObj == null) {
        listObj = request.getAttribute("notificationList");
    }

    if (listObj == null) {
        response.sendRedirect(contextPath + "/admin?action=notifications");
        return;
    }

    List notificationList = (List) listObj;

    String keyword = request.getParameter("keyword");

    if (keyword == null || keyword.trim().isEmpty()) {
        keyword = request.getParameter("search");
    }

    String readFilter = request.getParameter("read");
    String typeFilter = request.getParameter("type");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (keyword == null) {
        keyword = "";
    }

    if (readFilter == null) {
        readFilter = "";
    }

    if (typeFilter == null) {
        typeFilter = "";
    }

    int unreadCount = 0;
    int readCount = 0;

    for (int n = 0; n < notificationList.size(); n++) {
        Object notificationObj = notificationList.get(n);

        String status = getReadStatusText(notificationObj);

        if ("READ".equalsIgnoreCase(status)) {
            readCount++;
        } else {
            unreadCount++;
        }
    }

    request.setAttribute("pageTitle", "Notifications");
    request.setAttribute("pageSubtitle", "View and manage system notifications");
    request.setAttribute("notificationCount", unreadCount);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Notifications - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f7f4;
            color: #1f2937;
        }

        .main {
            min-height: 100vh;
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
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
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

        .top-stats {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .top-count {
            background: rgba(255, 255, 255, 0.18);
            padding: 14px 20px;
            border-radius: 13px;
            text-align: center;
            min-width: 125px;
        }

        .top-count strong {
            display: block;
            font-size: 27px;
        }

        .top-count span {
            font-size: 12px;
            color: #dbeafe;
        }

        .alert {
            border-radius: 12px;
            padding: 13px 15px;
            margin-bottom: 18px;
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
            border: 1px solid #fecaca;
        }

        .filter-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1fr 180px 190px auto auto;
            gap: 12px;
            align-items: center;
        }

        .filter-form input,
        .filter-form select {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
            box-sizing: border-box;
        }

        .filter-form input:focus,
        .filter-form select:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.15);
        }

        .btn {
            display: inline-block;
            padding: 11px 15px;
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

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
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

        .btn-sm {
            padding: 7px 10px;
            font-size: 12px;
        }

        .table-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 18px;
        }

        .table-header h3 {
            margin: 0;
            font-size: 20px;
            color: #14532d;
        }

        .table-header span {
            color: #6b7280;
            font-size: 13px;
        }

        .header-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1100px;
        }

        .data-table th {
            background: #ecfeff;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #bae6fd;
            white-space: nowrap;
        }

        .data-table td {
            padding: 13px;
            border-bottom: 1px solid #e5e7eb;
            font-size: 14px;
            color: #374151;
            vertical-align: middle;
        }

        .data-table tr:hover {
            background: #f9fafb;
        }

        .notification-title {
            font-weight: bold;
            color: #111827;
            display: block;
            margin-bottom: 5px;
        }

        .notification-message {
            color: #4b5563;
            font-size: 13px;
            line-height: 1.5;
            max-width: 420px;
        }

        .notification-sub {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
        }

        .unread-row {
            background: #f0f9ff;
        }

        .badge {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            white-space: nowrap;
        }

        .badge-success {
            background: #dcfce7;
            color: #166534;
        }

        .badge-warning {
            background: #fef3c7;
            color: #92400e;
        }

        .badge-danger {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-info {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-purple {
            background: #ede9fe;
            color: #5b21b6;
        }

        .badge-secondary {
            background: #e5e7eb;
            color: #374151;
        }

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
        }

        .empty-box {
            text-align: center;
            padding: 45px 20px;
            color: #6b7280;
        }

        .empty-box h3 {
            color: #14532d;
            margin-bottom: 8px;
        }

        @media(max-width: 1150px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .table-header {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .table-card {
                padding: 15px;
            }

            .top-stats {
                width: 100%;
            }

            .top-count {
                width: 100%;
            }

            .header-actions {
                width: 100%;
            }

            .header-actions .btn {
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
            <div>
                <h2>Notification Center</h2>
                <p>View order alerts, payment updates, delivery updates, reviews, low-stock alerts, and system messages.</p>
            </div>

            <div class="top-stats">
                <div class="top-count">
                    <strong><%= notificationList.size() %></strong>
                    <span>Total</span>
                </div>

                <div class="top-count">
                    <strong><%= unreadCount %></strong>
                    <span>Unread</span>
                </div>

                <div class="top-count">
                    <strong><%= readCount %></strong>
                    <span>Read</span>
                </div>
            </div>
        </div>

        <% if (success != null && !success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                Notification action completed successfully.
            </div>
        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                Notification action failed. Please try again.
            </div>
        <% } %>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="notifications">

                <input type="text"
                       name="keyword"
                       value="<%= text(keyword) %>"
                       placeholder="Search by title, message, user, email, or role">

                <select name="read">
                    <option value="">All Status</option>
                    <option value="0" <%= "0".equals(readFilter) ? "selected" : "" %>>Unread</option>
                    <option value="1" <%= "1".equals(readFilter) ? "selected" : "" %>>Read</option>
                </select>

                <select name="type">
                <option value="">All Types</option>

                <option value="ACCOUNT" <%= "ACCOUNT".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    Account
                </option>

                <option value="ORDER" <%= "ORDER".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    Order
                </option>

                <option value="PAYMENT" <%= "PAYMENT".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    Payment
                </option>

                <option value="DELIVERY" <%= "DELIVERY".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    Delivery
                </option>

                <option value="REVIEW" <%= "REVIEW".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    Review
                </option>

                <option value="LOW_STOCK" <%= "LOW_STOCK".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    Low Stock
                </option>

                <option value="SYSTEM" <%= "SYSTEM".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                    System
                </option>
            </select>

                <button type="submit" class="btn btn-primary">
                    Filter
                </button>

                <a href="<%= contextPath %>/admin?action=notifications" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Notification List</h3>
                    <span>Showing <%= notificationList.size() %> notification records</span>
                </div>

                <div class="header-actions">
                    <a href="<%= contextPath %>/admin?action=markAllNotificationsRead"
                       class="btn btn-success"
                       onclick="return confirm('Mark all notifications as read?');">
                        Mark All Read
                    </a>

                    <a href="<%= contextPath %>/admin?action=clearReadNotifications"
                       class="btn btn-danger"
                       onclick="return confirm('Delete all read notifications?');">
                        Clear Read
                    </a>
                </div>
            </div>

            <% if (notificationList == null || notificationList.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Notifications Found</h3>
                    <p>No notification records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Notification</th>
                                <th>Type</th>
                                <th>Receiver</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < notificationList.size(); i++) {
                                    Object notification = notificationList.get(i);

                                    Object notificationIdObj = getAnyValue(notification, new String[]{
                                            "notificationId", "notification_id", "id"
                                    });

                                    String notificationId = notificationIdObj == null ? "" : notificationIdObj.toString();

                                    String title = text(getAnyValue(notification, new String[]{
                                            "title", "notificationTitle", "notification_title", "subject"
                                    }));

                                    if (title.trim().isEmpty()) {
                                        title = "System Notification";
                                    }

                                    String message = text(getAnyValue(notification, new String[]{
                                            "message", "notificationMessage", "notification_message", "description", "content"
                                    }));

                                    String type = text(getAnyValue(notification, new String[]{
                                            "type", "notificationType", "notification_type", "category"
                                    }));

                                    if (type.trim().isEmpty()) {
                                        type = "SYSTEM";
                                    }

                                    String receiverName = text(getAnyValue(notification, new String[]{
                                            "receiverName", "receiver_name", "userName", "user_name",
                                            "fullName", "full_name", "userFullName", "user_full_name"
                                    }));

                                    Object receiverIdObj = getAnyValue(notification, new String[]{
                                            "receiverId", "receiver_id", "userId", "user_id"
                                    });

                                    String receiverId = receiverIdObj == null ? "" : receiverIdObj.toString();

                                    String receiverRole = text(getAnyValue(notification, new String[]{
                                            "receiverRole", "receiver_role", "role", "userRole",
                                            "user_role", "roleName", "role_name"
                                    }));

                                    String receiverEmail = text(getAnyValue(notification, new String[]{
                                            "receiverEmail", "receiver_email", "userEmail", "user_email", "email"
                                    }));

                                    String status = getReadStatusText(notification);
                                    boolean unread = !"READ".equalsIgnoreCase(status);

                                    String createdAt = text(getAnyValue(notification, new String[]{
                                            "createdAt", "created_at", "notificationDate", "notification_date"
                                    }));
                            %>

                            <tr class="<%= unread ? "unread-row" : "" %>">
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="notification-title"><%= title %></span>

                                    <% if (!message.trim().isEmpty()) { %>
                                        <div class="notification-message"><%= message %></div>
                                    <% } %>

                                    <span class="notification-sub">Notification ID: <%= text(notificationId) %></span>
                                </td>

                                <td>
                                    <span class="badge <%= notificationTypeBadgeClass(type) %>">
                                        <%= readableType(type) %>
                                    </span>
                                </td>

                                <td>
                                    <%= receiverName.trim().isEmpty() ? "System / Admin" : receiverName %>

                                    <% if (!receiverEmail.trim().isEmpty()) { %>
                                        <span class="notification-sub"><%= receiverEmail %></span>
                                    <% } %>

                                    <% if (!receiverRole.trim().isEmpty()) { %>
                                        <span class="notification-sub"><%= readableType(receiverRole) %></span>
                                    <% } %>

                                    <% if (!receiverId.trim().isEmpty()) { %>
                                        <span class="notification-sub">User ID: <%= text(receiverId) %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="badge <%= notificationStatusBadgeClass(status) %>">
                                        <%= status %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "-" : createdAt %></td>

                                <td>
                                    <div class="actions">

                                        <% if (unread) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=markNotificationRead&notificationId=<%= text(notificationId) %>">
                                                Mark Read
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= contextPath %>/admin?action=markNotificationUnread&notificationId=<%= text(notificationId) %>">
                                                Mark Unread
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= contextPath %>/admin?action=deleteNotification&notificationId=<%= text(notificationId) %>"
                                           onclick="return confirm('Delete this notification?');">
                                            Delete
                                        </a>

                                    </div>
                                </td>
                            </tr>

                            <% } %>
                        </tbody>
                    </table>
                </div>

            <% } %>

        </div>

    </div>

</div>

</body>
</html>