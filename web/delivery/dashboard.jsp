<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.Locale"%>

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

    private double getDouble(Map<String, Object> row, String key) {
        try {
            if (row == null) {
                return 0.0;
            }

            Object value = row.get(key);

            if (value == null) {
                return 0.0;
            }

            if (value instanceof Number) {
                return ((Number) value).doubleValue();
            }

            return Double.parseDouble(value.toString());
        } catch (Exception e) {
            return 0.0;
        }
    }

    private int getAttrInt(HttpServletRequest request, String key) {
        try {
            Object value = request.getAttribute(key);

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

    private String money(Object value) {
        try {
            double amount = 0.0;

            if (value instanceof Number) {
                amount = ((Number) value).doubleValue();
            } else if (value != null) {
                amount = Double.parseDouble(value.toString());
            }

            return String.format(Locale.US, "%,.2f", amount);
        } catch (Exception e) {
            return "0.00";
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

        if ("DELIVERED".equals(status) || "COMPLETED".equals(status)) {
            return "badge-green";
        }

        if ("OUT_FOR_DELIVERY".equals(status)
                || "ON_THE_WAY".equals(status)
                || "PICKED_UP".equals(status)
                || "SHIPPED".equals(status)) {
            return "badge-blue";
        }

        if ("ASSIGNED".equals(status)
                || "PENDING".equals(status)
                || "NOT_ASSIGNED".equals(status)
                || "READY_FOR_DELIVERY".equals(status)) {
            return "badge-orange";
        }

        if ("FAILED".equals(status)
                || "CANCELLED".equals(status)
                || "REJECTED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "PENDING";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }

    private int percent(int value, int total) {
        try {
            if (total <= 0) {
                return 0;
            }

            int result = (int) Math.round((value * 100.0) / total);

            if (result < 0) {
                result = 0;
            }

            if (result > 100) {
                result = 100;
            }

            return result;
        } catch (Exception e) {
            return 0;
        }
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

    if (!"DELIVERY_OFFICER".equalsIgnoreCase(role)
            && !"DELIVERY".equalsIgnoreCase(role)
            && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Map<String, Object> profile =
            (Map<String, Object>) request.getAttribute("profile");

    if (profile == null) {
        profile = (Map<String, Object>) request.getAttribute("deliveryOfficer");
    }

    if (profile == null) {
        profile = new java.util.HashMap<String, Object>();
    }

    List<Map<String, Object>> recentDeliveries =
            (List<Map<String, Object>>) request.getAttribute("recentDeliveries");

    if (recentDeliveries == null) {
        recentDeliveries = (List<Map<String, Object>>) request.getAttribute("deliveryList");
    }

    if (recentDeliveries == null) {
        recentDeliveries = new ArrayList<Map<String, Object>>();
    }

    int totalDeliveries = getAttrInt(request, "totalDeliveries");
    int assignedDeliveries = getAttrInt(request, "assignedDeliveries");
    int outForDeliveryDeliveries = getAttrInt(request, "outForDeliveryDeliveries");
    int deliveredDeliveries = getAttrInt(request, "deliveredDeliveries");
    int failedDeliveries = getAttrInt(request, "failedDeliveries");
    int todayDeliveries = getAttrInt(request, "todayDeliveries");

    String fullName = getString(profile, "full_name");

    if (fullName.trim().isEmpty()) {
        fullName = getString(profile, "fullName");
    }

    if (fullName.trim().isEmpty()) {
        Object sessionName = session.getAttribute("fullName");
        fullName = sessionName == null ? "Delivery Officer" : sessionName.toString();
    }

    String vehicleNo = getString(profile, "vehicle_no");

    if (vehicleNo.trim().isEmpty()) {
        vehicleNo = getString(profile, "vehicleNo");
    }

    String assignedDistrict = getString(profile, "assigned_district");

    if (assignedDistrict.trim().isEmpty()) {
        assignedDistrict = getString(profile, "assignedDistrict");
    }

    String availabilityStatus = getString(profile, "availability_status");

    if (availabilityStatus.trim().isEmpty()) {
        availabilityStatus = getString(profile, "availabilityStatus");
    }

    if (availabilityStatus.trim().isEmpty()) {
        availabilityStatus = "AVAILABLE";
    }

    int deliveredPercent = percent(deliveredDeliveries, totalDeliveries);
    int activePercent = percent(assignedDeliveries + outForDeliveryDeliveries, totalDeliveries);

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Delivery Dashboard - AgriLink LK</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(59, 130, 246, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.12), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .delivery-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background:
                linear-gradient(135deg, rgba(15, 23, 42, 0.96), rgba(6, 95, 70, 0.94));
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

        .btn-blue {
            background: #2563eb;
            color: white;
        }

        .btn-blue:hover {
            background: #1d4ed8;
        }

        .btn-orange {
            background: #f97316;
            color: white;
        }

        .btn-orange:hover {
            background: #ea580c;
        }

        .btn-red {
            background: #dc2626;
            color: white;
        }

        .btn-red:hover {
            background: #b91c1c;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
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

        .stat-icon.blue {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .stat-icon.orange {
            background: #ffedd5;
            color: #c2410c;
        }

        .stat-icon.red {
            background: #fee2e2;
            color: #b91c1c;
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

        .content-grid {
            display: grid;
            grid-template-columns: 0.75fr 1.25fr;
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

        .profile-card {
            text-align: center;
        }

        .avatar {
            width: 100px;
            height: 100px;
            margin: 0 auto 15px;
            border-radius: 30px;
            background: linear-gradient(135deg, #dbeafe, #bbf7d0);
            color: #064e3b;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 44px;
            box-shadow: 0 14px 30px rgba(22, 163, 74, 0.18);
        }

        .profile-name {
            font-size: 23px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 6px;
        }

        .profile-meta {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.7;
            margin-bottom: 14px;
        }

        .info-list {
            margin-top: 18px;
            text-align: left;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 12px 0;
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

        .progress-box {
            margin-bottom: 18px;
        }

        .progress-label {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            color: #374151;
            font-size: 13px;
            font-weight: 900;
            margin-bottom: 8px;
        }

        .progress {
            height: 12px;
            border-radius: 999px;
            background: #f3f4f6;
            overflow: hidden;
        }

        .progress-fill {
            height: 100%;
            border-radius: 999px;
            background: #22c55e;
        }

        .progress-fill.blue {
            background: #3b82f6;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 980px;
            border-collapse: collapse;
            background: white;
        }

        th {
            background: #f0fdf4;
            color: #166534;
            padding: 14px;
            text-align: left;
            border-bottom: 1px solid #d1fae5;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            white-space: nowrap;
        }

        td {
            padding: 15px 14px;
            border-bottom: 1px solid #f3f4f6;
            color: #374151;
            font-size: 14px;
            vertical-align: top;
        }

        tr:hover {
            background: #fafafa;
        }

        tr:last-child td {
            border-bottom: none;
        }

        .main-text {
            color: #111827;
            font-weight: 950;
            font-size: 15px;
        }

        .small-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
        }

        .amount {
            color: #047857;
            font-weight: 950;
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
            margin-bottom: 4px;
        }

        .badge-green {
            background: #dcfce7;
            color: #166534;
        }

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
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

        .actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .quick-actions {
            display: grid;
            grid-template-columns: 1fr;
            gap: 12px;
        }

        .quick-link {
            text-decoration: none;
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 15px;
            display: flex;
            align-items: center;
            gap: 13px;
            transition: 0.2s ease;
        }

        .quick-link:hover {
            background: #f0fdf4;
            border-color: #bbf7d0;
            transform: translateY(-2px);
        }

        .quick-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 21px;
            flex-shrink: 0;
        }

        .quick-title {
            color: #111827;
            font-size: 14px;
            font-weight: 950;
            margin-bottom: 4px;
        }

        .quick-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .empty-state {
            text-align: center;
            padding: 55px 20px;
            color: #6b7280;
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

        @media (max-width: 1300px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .delivery-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .delivery-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .actions .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/delivery-sidebar.jsp" />

<div class="delivery-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">🚚 Delivery Officer Dashboard</div>
                    <h1>Welcome, <%= safe(fullName) %></h1>
                    <p>
                        Manage assigned deliveries, update delivery status, and track completed buyer orders.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/delivery?action=deliveries">
                        📦 My Deliveries
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/delivery?action=profile">
                        👤 Profile
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/logout">
                        🚪 Logout
                    </a>
                </div>
            </div>
        </section>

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

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-icon blue">📦</div>
                <div class="stat-title">Total Deliveries</div>
                <div class="stat-value"><%= totalDeliveries %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon orange">🧾</div>
                <div class="stat-title">Assigned</div>
                <div class="stat-value"><%= assignedDeliveries %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon blue">🛣️</div>
                <div class="stat-title">Out For Delivery</div>
                <div class="stat-value"><%= outForDeliveryDeliveries %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Delivered</div>
                <div class="stat-value"><%= deliveredDeliveries %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">⚠️</div>
                <div class="stat-title">Failed</div>
                <div class="stat-value"><%= failedDeliveries %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">📅</div>
                <div class="stat-title">Today</div>
                <div class="stat-value"><%= todayDeliveries %></div>
            </div>

        </section>

        <div class="content-grid">

            <aside>

                <section class="panel profile-card">
                    <div class="avatar">🚚</div>

                    <div class="profile-name">
                        <%= safe(fullName) %>
                    </div>

                    <div class="profile-meta">
                        Vehicle:
                        <strong><%= vehicleNo.trim().isEmpty() ? "-" : safe(vehicleNo) %></strong>
                        <br>
                        District:
                        <strong><%= assignedDistrict.trim().isEmpty() ? "-" : safe(assignedDistrict) %></strong>
                    </div>

                    <span class="badge <%= "AVAILABLE".equalsIgnoreCase(availabilityStatus) ? "badge-green" : ("BUSY".equalsIgnoreCase(availabilityStatus) ? "badge-orange" : "badge-gray") %>">
                        <%= statusText(availabilityStatus) %>
                    </span>

                    <div class="info-list">
                        <div class="info-row">
                            <span>Delivery Officer ID</span>
                            <span>#<%= getInt(profile, "delivery_officer_id") %></span>
                        </div>

                        <div class="info-row">
                            <span>Phone</span>
                            <span><%= getString(profile, "phone").trim().isEmpty() ? "-" : safe(getString(profile, "phone")) %></span>
                        </div>

                        <div class="info-row">
                            <span>Email</span>
                            <span><%= getString(profile, "email").trim().isEmpty() ? "-" : safe(getString(profile, "email")) %></span>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Delivery Progress</h2>
                            <p class="panel-subtitle">
                                Your overall delivery performance.
                            </p>
                        </div>
                    </div>

                    <div class="progress-box">
                        <div class="progress-label">
                            <span>Delivered</span>
                            <span><%= deliveredPercent %>%</span>
                        </div>

                        <div class="progress">
                            <div class="progress-fill" style="width:<%= deliveredPercent %>%;"></div>
                        </div>
                    </div>

                    <div class="progress-box">
                        <div class="progress-label">
                            <span>Active Deliveries</span>
                            <span><%= activePercent %>%</span>
                        </div>

                        <div class="progress">
                            <div class="progress-fill blue" style="width:<%= activePercent %>%;"></div>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Quick Actions</h2>
                            <p class="panel-subtitle">
                                Common delivery tasks.
                            </p>
                        </div>
                    </div>

                    <div class="quick-actions">

                        <a class="quick-link" href="<%= contextPath %>/delivery?action=deliveries">
                            <div class="quick-icon">📦</div>
                            <div>
                                <div class="quick-title">View My Deliveries</div>
                                <div class="quick-text">Open assigned delivery orders.</div>
                            </div>
                        </a>

                        <a class="quick-link" href="<%= contextPath %>/delivery?action=deliveries&status=OUT_FOR_DELIVERY">
                            <div class="quick-icon">🛣️</div>
                            <div>
                                <div class="quick-title">Out For Delivery</div>
                                <div class="quick-text">View active delivery trips.</div>
                            </div>
                        </a>

                        <a class="quick-link" href="<%= contextPath %>/delivery?action=profile">
                            <div class="quick-icon">👤</div>
                            <div>
                                <div class="quick-title">Update Profile</div>
                                <div class="quick-text">Edit vehicle and availability.</div>
                            </div>
                        </a>

                    </div>
                </section>

            </aside>

            <main>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Recent Deliveries</h2>
                            <p class="panel-subtitle">
                                Latest delivery records assigned to you.
                            </p>
                        </div>

                        <a class="btn btn-primary" href="<%= contextPath %>/delivery?action=deliveries">
                            View All
                        </a>
                    </div>

                    <div class="table-wrap">
                        <table>
                            <thead>
                            <tr>
                                <th>Delivery</th>
                                <th>Buyer</th>
                                <th>Address</th>
                                <th>Status</th>
                                <th>Total</th>
                                <th>Date</th>
                                <th>Action</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (recentDeliveries.isEmpty()) { %>

                                <tr>
                                    <td colspan="7">
                                        <div class="empty-state">
                                            <div class="empty-icon">🚚</div>
                                            <div class="empty-title">No Deliveries Assigned</div>
                                            <div class="empty-text">
                                                Assigned delivery orders will appear here.
                                            </div>
                                        </div>
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> delivery : recentDeliveries) {
                                        int deliveryId = getInt(delivery, "delivery_id");
                                        int orderId = getInt(delivery, "order_id");

                                        String deliveryStatus = getString(delivery, "delivery_status");
                                        String buyerName = getString(delivery, "buyer_name");
                                        String buyerPhone = getString(delivery, "buyer_phone");
                                        String address = getString(delivery, "delivery_address");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                #<%= deliveryId %>
                                            </div>
                                            <div class="small-text">
                                                Order #<%= orderId %><br>
                                                <%= safe(getString(delivery, "order_no")) %>
                                            </div>
                                        </td>

                                        <td>
                                            <div class="main-text">
                                                <%= buyerName.trim().isEmpty() ? "-" : safe(buyerName) %>
                                            </div>
                                            <div class="small-text">
                                                <%= buyerPhone.trim().isEmpty() ? "-" : safe(buyerPhone) %>
                                            </div>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= address.trim().isEmpty() ? "-" : safe(address) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="badge <%= badgeClass(deliveryStatus) %>">
                                                <%= statusText(deliveryStatus) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="amount">
                                                Rs. <%= money(delivery.get("order_total")) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= safe(dateText(delivery.get("created_at"))) %>
                                            </span>
                                        </td>

                                        <td>
                                            <div class="actions">
                                                <a class="btn btn-blue"
                                                   href="<%= contextPath %>/delivery?action=deliveryDetails&deliveryId=<%= deliveryId %>">
                                                    View
                                                </a>

                                                <% if (!"DELIVERED".equalsIgnoreCase(deliveryStatus)
                                                        && !"FAILED".equalsIgnoreCase(deliveryStatus)
                                                        && !"CANCELLED".equalsIgnoreCase(deliveryStatus)) { %>

                                                    <a class="btn btn-orange"
                                                       href="<%= contextPath %>/delivery?action=markOutForDelivery&deliveryId=<%= deliveryId %>">
                                                        Out
                                                    </a>

                                                    <a class="btn btn-primary"
                                                       href="<%= contextPath %>/delivery?action=markDelivered&deliveryId=<%= deliveryId %>"
                                                       onclick="return confirm('Mark this delivery as delivered?');">
                                                        Done
                                                    </a>

                                                <% } %>
                                            </div>
                                        </td>
                                    </tr>

                                <%
                                    }
                                %>

                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>

            </main>

        </div>

    </div>
</div>

</body>
</html>