<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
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
            Object value = row.get(key);
            return value == null ? "" : value.toString();
        } catch (Exception e) {
            return "";
        }
    }

    private int getInt(Map<String, Object> row, String key) {
        try {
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

        if ("UNREAD".equals(status) || "NEW".equals(status)) {
            return "badge-orange";
        }

        if ("READ".equals(status)) {
            return "badge-green";
        }

        if ("IMPORTANT".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String typeClass(String type) {
        if (type == null) {
            return "type-gray";
        }

        type = type.trim().toUpperCase();

        if ("ORDER".equals(type)) {
            return "type-blue";
        }

        if ("PRODUCT".equals(type)) {
            return "type-green";
        }

        if ("PAYMENT".equals(type)) {
            return "type-purple";
        }

        if ("DELIVERY".equals(type)) {
            return "type-orange";
        }

        if ("REVIEW".equals(type)) {
            return "type-yellow";
        }

        if ("SYSTEM".equals(type) || "ADMIN".equals(type)) {
            return "type-gray";
        }

        return "type-gray";
    }

    private String typeIcon(String type) {
        if (type == null) {
            return "🔔";
        }

        type = type.trim().toUpperCase();

        if ("ORDER".equals(type)) {
            return "📦";
        }

        if ("PRODUCT".equals(type)) {
            return "🥬";
        }

        if ("PAYMENT".equals(type)) {
            return "💳";
        }

        if ("DELIVERY".equals(type)) {
            return "🚚";
        }

        if ("REVIEW".equals(type)) {
            return "⭐";
        }

        if ("SYSTEM".equals(type)) {
            return "⚙️";
        }

        if ("ADMIN".equals(type)) {
            return "🛡️";
        }

        return "🔔";
    }

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "NEW";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }

    private String typeText(String type) {
        if (type == null || type.trim().isEmpty()) {
            return "GENERAL";
        }

        return type.trim().replace("_", " ").toUpperCase();
    }

    private boolean containsIgnoreCase(String text, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        if (text == null) {
            return false;
        }

        return text.toLowerCase().contains(keyword.toLowerCase());
    }

    private boolean matchesKeyword(Map<String, Object> notification, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(notification, "title") + " "
                + getString(notification, "message") + " "
                + getString(notification, "type") + " "
                + getString(notification, "status");

        return containsIgnoreCase(data, keyword);
    }

    private boolean matchesFilter(String value, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        if (value == null) {
            return false;
        }

        return value.trim().equalsIgnoreCase(filter.trim());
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

    if (!"FARMER".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    List<Map<String, Object>> notificationList =
            (List<Map<String, Object>>) request.getAttribute("notificationList");

    if (notificationList == null) {
        response.sendRedirect(contextPath + "/farmer?action=notifications");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    String keyword = request.getParameter("keyword");
    String typeFilter = request.getParameter("type");
    String statusFilter = request.getParameter("status");

    if (keyword == null) {
        keyword = "";
    }

    if (typeFilter == null) {
        typeFilter = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    List<Map<String, Object>> filteredNotifications = new ArrayList<Map<String, Object>>();

    int newCount = 0;
    int readCount = 0;
    int orderCount = 0;
    int productCount = 0;
    int paymentCount = 0;
    int deliveryCount = 0;

    for (Map<String, Object> notification : notificationList) {
        String type = getString(notification, "type");
        String status = getString(notification, "status");

        if ("NEW".equalsIgnoreCase(status) || "UNREAD".equalsIgnoreCase(status)) {
            newCount++;
        }

        if ("READ".equalsIgnoreCase(status)) {
            readCount++;
        }

        if ("ORDER".equalsIgnoreCase(type)) {
            orderCount++;
        } else if ("PRODUCT".equalsIgnoreCase(type)) {
            productCount++;
        } else if ("PAYMENT".equalsIgnoreCase(type)) {
            paymentCount++;
        } else if ("DELIVERY".equalsIgnoreCase(type)) {
            deliveryCount++;
        }

        if (matchesKeyword(notification, keyword)
                && matchesFilter(type, typeFilter)
                && matchesFilter(status, statusFilter)) {
            filteredNotifications.add(notification);
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Farmer Notifications - AgriLink LK</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">


    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.14), transparent 30%),
                radial-gradient(circle at bottom right, rgba(59, 130, 246, 0.10), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .farmer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background:
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(22, 163, 74, 0.92));
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(6, 95, 70, 0.22);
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
            max-width: 740px;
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
            padding: 10px 13px;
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

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 22px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.94);
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 18px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.06);
        }

        .stat-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #dcfce7;
            color: #047857;
            font-size: 21px;
            margin-bottom: 12px;
        }

        .stat-title {
            color: #6b7280;
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .stat-value {
            margin-top: 5px;
            color: #111827;
            font-size: 24px;
            font-weight: 950;
            letter-spacing: -0.6px;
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

        .count-pill {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 9px 13px;
            border-radius: 999px;
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #bbf7d0;
            font-weight: 900;
            font-size: 13px;
        }

        .filter-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 20px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr auto auto;
            gap: 12px;
            align-items: end;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 7px;
        }

        input,
        select {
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

        input:focus,
        select:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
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

        .notification-list {
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .notification-card {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 18px;
            display: grid;
            grid-template-columns: 56px 1fr auto;
            gap: 16px;
            align-items: flex-start;
            box-shadow: 0 10px 22px rgba(15, 23, 42, 0.05);
            transition: 0.2s ease;
        }

        .notification-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.08);
        }

        .notification-icon {
            width: 52px;
            height: 52px;
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .type-green {
            background: #dcfce7;
            color: #166534;
        }

        .type-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .type-purple {
            background: #ede9fe;
            color: #5b21b6;
        }

        .type-orange {
            background: #ffedd5;
            color: #9a3412;
        }

        .type-yellow {
            background: #fef3c7;
            color: #92400e;
        }

        .type-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .notification-title {
            margin: 0 0 8px;
            color: #111827;
            font-size: 16px;
            font-weight: 950;
        }

        .notification-message {
            color: #4b5563;
            font-size: 14px;
            line-height: 1.7;
            margin-bottom: 12px;
        }

        .notification-meta {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            align-items: center;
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

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .date-box {
            text-align: right;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
            min-width: 125px;
        }

        .notification-id {
            color: #9ca3af;
            font-weight: 900;
        }

        .empty-state {
            text-align: center;
            padding: 55px 20px;
            color: #6b7280;
            background: white;
            border-radius: 22px;
            border: 1px solid #e5e7eb;
        }

        .empty-icon {
            font-size: 58px;
            margin-bottom: 14px;
        }

        .empty-title {
            color: #111827;
            font-size: 20px;
            font-weight: 950;
            margin-bottom: 6px;
        }

        .empty-text {
            font-size: 14px;
            line-height: 1.6;
        }

        @media (max-width: 1250px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 992px) {
            .farmer-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .farmer-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .notification-card {
                grid-template-columns: 1fr;
            }

            .date-box {
                text-align: left;
            }

            .filter-form .btn {
                width: 100%;
            }
        }
    
        /* ===== Bootstrap 5 responsive enhancement ===== */
        :root {
            --sidebar-width: 270px;
            --agrilink-green: #16a34a;
            --agrilink-dark-green: #047857;
            --agrilink-bg: #f5f7fb;
        }

        .farmer-main-content {
            margin-left: var(--sidebar-width);
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 24px 32px;
        }

        .hero {
            border-radius: 28px;
            padding: 30px 34px;
        }

        .hero-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            flex-wrap: wrap;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .hero-actions .btn {
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 11px 15px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
            gap: 14px;
        }

        .stat-card {
            height: 100%;
            min-height: 125px;
            border-radius: 22px;
        }

        .panel {
            border-radius: 24px;
        }

        .filter-box {
            border-radius: 18px;
            padding: 16px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr auto auto;
            gap: 11px;
            align-items: end;
        }

        .filter-form input,
        .filter-form select {
            min-height: 44px;
            border-radius: 14px;
            font-size: 13px;
        }

        .filter-form .btn {
            min-height: 44px;
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 10px 15px;
        }

        .notification-list {
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .notification-card {
            display: grid;
            grid-template-columns: 56px minmax(0, 1fr) auto;
            gap: 16px;
            align-items: flex-start;
            border-radius: 22px;
        }

        @media (max-width: 1249.98px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 991.98px) {
            .farmer-main-content {
                margin-left: 0 !important;
            }

            .page-wrapper {
                padding: 18px !important;
                padding-top: 76px !important;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 767.98px) {
            .page-wrapper {
                padding: 14px !important;
                padding-top: 72px !important;
            }

            .hero {
                padding: 24px 20px !important;
                border-radius: 22px !important;
            }

            .hero h1 {
                font-size: 26px !important;
            }

            .hero-actions {
                width: 100%;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .stats-grid,
            .filter-form {
                grid-template-columns: 1fr;
            }

            .filter-form .btn {
                width: 100%;
            }

            .panel {
                padding: 16px !important;
                border-radius: 20px;
            }

            .notification-card {
                grid-template-columns: 1fr;
                padding: 16px;
            }

            .date-box {
                text-align: left !important;
                min-width: 0;
            }
        }

        @media (max-width: 479.98px) {
            .page-wrapper {
                padding-left: 10px !important;
                padding-right: 10px !important;
            }
        }

    </style>
</head>

<body>

<jsp:include page="/includes/farmer-farmer-sidebar.jsp" />

<div class="farmer-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">🔔 Farmer Notifications</div>
                    <h1>Notifications</h1>
                    <p>
                        Welcome, <%= fullName %>. View system alerts, product updates,
                        order messages, delivery notices, and payment notifications.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=orders">
                        <i class="bi bi-box-seam"></i> Orders
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=products">
                        <i class="bi bi-basket2"></i> Products
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">🔔</div>
                <div class="stat-title">All Notifications</div>
                <div class="stat-value"><%= notificationList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🆕</div>
                <div class="stat-title">New / Unread</div>
                <div class="stat-value"><%= newCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">📦</div>
                <div class="stat-title">Order</div>
                <div class="stat-value"><%= orderCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🥬</div>
                <div class="stat-title">Product</div>
                <div class="stat-value"><%= productCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💳</div>
                <div class="stat-title">Payment</div>
                <div class="stat-value"><%= paymentCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🚚</div>
                <div class="stat-title">Delivery</div>
                <div class="stat-value"><%= deliveryCount %></div>
            </div>
        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 class="panel-title">Notification List</h2>
                    <p class="panel-subtitle">
                        Showing messages and alerts sent to your farmer account.
                    </p>
                </div>

                <div class="count-pill">
                    🔎 Showing <%= filteredNotifications.size() %> of <%= notificationList.size() %>
                </div>
            </div>

            <% if (success != null) { %>
                <div class="message message-success">
                    Action completed successfully.
                </div>
            <% } %>

            <% if (error != null) { %>
                <div class="message message-error">
                    Something went wrong. Please try again.
                </div>
            <% } %>

            <div class="filter-box">
                <form class="filter-form" action="<%= contextPath %>/farmer" method="get">
                    <input type="hidden" name="action" value="notifications">

                    <div>
                        <label><i class="bi bi-search"></i> Search</label>
                        <input type="text"
                               name="keyword"
                               value="<%= safe(keyword) %>"
                               placeholder="Search title, message, type, status...">
                    </div>

                    <div>
                        <label>Type</label>
                        <select name="type">
                            <option value="">All Types</option>
                            <option value="ORDER" <%= "ORDER".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                ORDER
                            </option>
                            <option value="PRODUCT" <%= "PRODUCT".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                PRODUCT
                            </option>
                            <option value="PAYMENT" <%= "PAYMENT".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                PAYMENT
                            </option>
                            <option value="DELIVERY" <%= "DELIVERY".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                DELIVERY
                            </option>
                            <option value="REVIEW" <%= "REVIEW".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                REVIEW
                            </option>
                            <option value="SYSTEM" <%= "SYSTEM".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                SYSTEM
                            </option>
                            <option value="ADMIN" <%= "ADMIN".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                ADMIN
                            </option>
                        </select>
                    </div>

                    <div>
                        <label>Status</label>
                        <select name="status">
                            <option value="">All Status</option>
                            <option value="NEW" <%= "NEW".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                NEW
                            </option>
                            <option value="UNREAD" <%= "UNREAD".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                UNREAD
                            </option>
                            <option value="READ" <%= "READ".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                READ
                            </option>
                            <option value="IMPORTANT" <%= "IMPORTANT".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                IMPORTANT
                            </option>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        Search
                    </button>

                    <a href="<%= contextPath %>/farmer?action=notifications" class="btn btn-gray">
                        Reset
                    </a>
                </form>
            </div>

            <div class="notification-list">

                <% if (filteredNotifications.isEmpty()) { %>

                    <div class="empty-state">
                        <div class="empty-icon">🔔</div>
                        <div class="empty-title">No Notifications Found</div>
                        <div class="empty-text">
                            Notifications and alerts will appear here.
                        </div>
                    </div>

                <% } else { %>

                    <%
                        for (Map<String, Object> notification : filteredNotifications) {
                            int notificationId = getInt(notification, "notification_id");
                            String title = getString(notification, "title");
                            String message = getString(notification, "message");
                            String type = getString(notification, "type");
                            String status = getString(notification, "status");
                    %>

                        <div class="notification-card">

                            <div class="notification-icon <%= typeClass(type) %>">
                                <%= typeIcon(type) %>
                            </div>

                            <div>
                                <h3 class="notification-title">
                                    <%= title.trim().isEmpty() ? "Notification" : safe(title) %>
                                </h3>

                                <div class="notification-message">
                                    <%= message.trim().isEmpty()
                                            ? "No message content available."
                                            : safe(message) %>
                                </div>

                                <div class="notification-meta">
                                    <span class="badge <%= typeClass(type) %>">
                                        <%= typeText(type) %>
                                    </span>

                                    <span class="badge <%= badgeClass(status) %>">
                                        <%= statusText(status) %>
                                    </span>
                                </div>
                            </div>

                            <div class="date-box">
                                <div class="notification-id">
                                    #<%= notificationId %>
                                </div>
                                <div>
                                    <%= safe(dateText(notification.get("created_at"))) %>
                                </div>
                            </div>

                        </div>

                    <%
                        }
                    %>

                <% } %>

            </div>

        </section>

    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>