<%@page contentType="text/html" pageEncoding="UTF-8"%>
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

    private double getDoubleValue(Object value) {
        if (value == null) {
            return 0.0;
        }

        if (value instanceof Number) {
            return ((Number) value).doubleValue();
        }

        try {
            return Double.parseDouble(value.toString());
        } catch (Exception e) {
            return 0.0;
        }
    }

    private String moneyFormat(double amount) {
        return String.format(Locale.US, "%,.2f", amount);
    }

    private int percentage(int value, int total) {
        if (total <= 0) {
            return 0;
        }

        int result = (int) Math.round((value * 100.0) / total);

        if (result < 0) {
            return 0;
        }

        if (result > 100) {
            return 100;
        }

        return result;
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

    /*
        Important:
        Do not open this JSP directly.

        Correct URL:
        /admin?action=dashboard

        AdminServlet must load dashboard values and forward to this JSP.
    */
    if (request.getAttribute("totalFarmers") == null) {
        response.sendRedirect(contextPath + "/admin?action=dashboard");
        return;
    }

    Object fullNameObj = session.getAttribute("fullName");
    String fullName = fullNameObj == null ? "Administrator" : fullNameObj.toString();

    if (fullName.trim().length() == 0) {
        fullName = "Administrator";
    }

    int totalFarmers = getIntValue(request.getAttribute("totalFarmers"));
    int totalBuyers = getIntValue(request.getAttribute("totalBuyers"));
    int totalProducts = getIntValue(request.getAttribute("totalProducts"));
    int activeProducts = getIntValue(request.getAttribute("activeProducts"));
    int lowStockProducts = getIntValue(request.getAttribute("lowStockProducts"));

    int totalOrders = getIntValue(request.getAttribute("totalOrders"));
    int pendingOrders = getIntValue(request.getAttribute("pendingOrders"));
    int completedOrders = getIntValue(request.getAttribute("completedOrders"));
    int cancelledOrders = getIntValue(request.getAttribute("cancelledOrders"));

    int totalCategories = getIntValue(request.getAttribute("totalCategories"));
    int totalDeliveries = getIntValue(request.getAttribute("totalDeliveries"));
    int pendingDeliveries = getIntValue(request.getAttribute("pendingDeliveries"));

    int totalPayments = getIntValue(request.getAttribute("totalPayments"));
    int totalReviews = getIntValue(request.getAttribute("totalReviews"));
    int unreadNotifications = getIntValue(request.getAttribute("unreadNotifications"));
    int totalAIPredictions = getIntValue(request.getAttribute("totalAIPredictions"));

    double monthlyRevenue = getDoubleValue(request.getAttribute("monthlyRevenue"));
    double todayRevenue = getDoubleValue(request.getAttribute("todayRevenue"));

    int activeProductPercent = percentage(activeProducts, totalProducts);
    int pendingOrderPercent = percentage(pendingOrders, totalOrders);
    int completedOrderPercent = percentage(completedOrders, totalOrders);
    int lowStockPercent = percentage(lowStockProducts, totalProducts);
    int cancelledOrderPercent = percentage(cancelledOrders, totalOrders);

    request.setAttribute("pageTitle", "Admin Dashboard");
    request.setAttribute("pageSubtitle", "Live overview of AgriLink LK marketplace");
    request.setAttribute("notificationCount", unreadNotifications);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.12), transparent 32%),
                radial-gradient(circle at bottom right, rgba(59, 130, 246, 0.08), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .admin-dashboard-content {
            padding: 24px;
        }

        .dashboard-hero {
            background:
                radial-gradient(circle at 92% 12%, rgba(255, 255, 255, 0.18), transparent 18%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.98), rgba(22, 163, 74, 0.93));
            color: #ffffff;
            border-radius: 26px;
            padding: 28px;
            margin-bottom: 20px;
            box-shadow: 0 18px 38px rgba(6, 95, 70, 0.22);
            position: relative;
            overflow: hidden;
        }

        .dashboard-hero::after {
            content: "";
            position: absolute;
            right: -85px;
            top: -85px;
            width: 230px;
            height: 230px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.13);
        }

        .dashboard-hero-inner {
            position: relative;
            z-index: 2;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            flex-wrap: wrap;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.20);
            font-size: 12px;
            font-weight: 900;
            margin-bottom: 11px;
        }

        .dashboard-hero h2 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
            font-weight: 950;
        }

        .dashboard-hero p {
            margin: 8px 0 0;
            color: #dcfce7;
            font-size: 14px;
            line-height: 1.55;
            max-width: 760px;
        }

        .hero-status-card {
            min-width: 220px;
            background: rgba(255, 255, 255, 0.13);
            border: 1px solid rgba(255, 255, 255, 0.22);
            border-radius: 20px;
            padding: 18px;
            backdrop-filter: blur(8px);
        }

        .hero-status-label {
            font-size: 12px;
            font-weight: 900;
            color: #bbf7d0;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .hero-status-value {
            margin-top: 8px;
            font-size: 22px;
            font-weight: 950;
            color: #ffffff;
        }

        .hero-status-note {
            margin-top: 5px;
            font-size: 12px;
            color: #dcfce7;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 14px;
            margin-bottom: 20px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 17px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.055);
            min-height: 138px;
            position: relative;
            overflow: hidden;
        }

        .stat-card::after {
            content: "";
            position: absolute;
            right: -38px;
            bottom: -38px;
            width: 96px;
            height: 96px;
            border-radius: 50%;
            background: rgba(34, 197, 94, 0.10);
        }

        .stat-card.blue::after {
            background: rgba(37, 99, 235, 0.10);
        }

        .stat-card.orange::after {
            background: rgba(245, 158, 11, 0.12);
        }

        .stat-card.red::after {
            background: rgba(220, 38, 38, 0.10);
        }

        .stat-card.purple::after {
            background: rgba(124, 58, 237, 0.10);
        }

        .stat-top {
            position: relative;
            z-index: 2;
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 10px;
        }

        .stat-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            flex-shrink: 0;
        }

        .stat-card.blue .stat-icon {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .stat-card.orange .stat-icon {
            background: #ffedd5;
            color: #c2410c;
        }

        .stat-card.red .stat-icon {
            background: #fee2e2;
            color: #b91c1c;
        }

        .stat-card.purple .stat-icon {
            background: #ede9fe;
            color: #6d28d9;
        }

        .stat-label {
            color: #6b7280;
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            line-height: 1.35;
        }

        .stat-number {
            position: relative;
            z-index: 2;
            margin-top: 10px;
            font-size: 27px;
            color: #111827;
            font-weight: 950;
            letter-spacing: -0.6px;
            line-height: 1.25;
            word-break: break-word;
        }

        .stat-money {
            font-size: 22px;
        }

        .stat-note {
            position: relative;
            z-index: 2;
            margin-top: 7px;
            font-size: 12px;
            color: #6b7280;
            line-height: 1.45;
            font-weight: 700;
        }

        .dashboard-grid {
            display: grid;
            grid-template-columns: minmax(0, 1.25fr) minmax(340px, 0.75fr);
            gap: 20px;
            margin-bottom: 20px;
            align-items: start;
        }

        .two-column {
            display: grid;
            grid-template-columns: minmax(0, 1fr) minmax(340px, 0.85fr);
            gap: 20px;
            margin-bottom: 20px;
            align-items: start;
        }

        .panel {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
        }

        .panel-header {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 14px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .panel-header h2 {
            margin: 0;
            font-size: 20px;
            color: #111827;
            letter-spacing: -0.35px;
        }

        .panel-header span {
            color: #6b7280;
            font-size: 12px;
            font-weight: 700;
            line-height: 1.5;
        }

        .quick-actions {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .action-card {
            display: grid;
            grid-template-columns: 42px 1fr;
            gap: 12px;
            align-items: center;
            padding: 14px;
            border-radius: 18px;
            background:
                linear-gradient(135deg, #f0fdf4, #ffffff);
            color: #14532d;
            text-decoration: none;
            border: 1px solid #bbf7d0;
            transition: 0.22s ease;
            min-height: 78px;
        }

        .action-card:hover {
            background: #dcfce7;
            transform: translateY(-2px);
            box-shadow: 0 12px 24px rgba(34, 197, 94, 0.12);
        }

        .action-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: #dcfce7;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
        }

        .action-card strong {
            display: block;
            font-size: 14px;
            color: #064e3b;
            margin-bottom: 4px;
            line-height: 1.3;
        }

        .action-card small {
            color: #4b5563;
            font-size: 11px;
            line-height: 1.45;
            font-weight: 700;
        }

        .health-list {
            display: grid;
            gap: 15px;
        }

        .health-item {
            border: 1px solid #e5e7eb;
            background: #f9fafb;
            border-radius: 18px;
            padding: 14px;
        }

        .health-top {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 9px;
            font-size: 13px;
        }

        .health-top strong {
            color: #374151;
            font-weight: 900;
        }

        .health-top span {
            color: #6b7280;
            font-weight: 950;
        }

        .progress {
            height: 10px;
            background: #e5e7eb;
            border-radius: 999px;
            overflow: hidden;
        }

        .progress-bar {
            height: 100%;
            background: #16a34a;
            border-radius: 999px;
        }

        .progress-bar.orange {
            background: #f59e0b;
        }

        .progress-bar.red {
            background: #dc2626;
        }

        .progress-bar.blue {
            background: #0284c7;
        }

        .summary-table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 18px;
            border: 1px solid #e5e7eb;
        }

        .summary-table {
            width: 100%;
            min-width: 680px;
            border-collapse: collapse;
            background: #ffffff;
        }

        .summary-table th {
            background: #f0fdf4;
            color: #166534;
            padding: 13px;
            text-align: left;
            font-size: 11px;
            border-bottom: 1px solid #d1fae5;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            white-space: nowrap;
        }

        .summary-table td {
            padding: 13px;
            border-bottom: 1px solid #f3f4f6;
            font-size: 13px;
            color: #374151;
            vertical-align: middle;
        }

        .summary-table tr:hover {
            background: #fafafa;
        }

        .summary-table tr:last-child td {
            border-bottom: none;
        }

        .module-name {
            font-weight: 950;
            color: #111827;
        }

        .module-count {
            font-weight: 950;
            color: #047857;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 5px 9px;
            border-radius: 999px;
            font-size: 10px;
            font-weight: 950;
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

        .alert-list {
            display: grid;
            gap: 12px;
        }

        .system-alert {
            display: grid;
            grid-template-columns: 38px 1fr;
            gap: 12px;
            align-items: flex-start;
            padding: 14px;
            border-radius: 18px;
            font-size: 13px;
            line-height: 1.55;
        }

        .system-alert strong {
            display: block;
            font-size: 14px;
            margin-bottom: 3px;
        }

        .system-alert.good {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .system-alert.warning {
            background: #fef3c7;
            color: #92400e;
            border: 1px solid #fcd34d;
        }

        .system-alert.danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .alert-icon {
            width: 38px;
            height: 38px;
            border-radius: 14px;
            background: rgba(255, 255, 255, 0.60);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            flex-shrink: 0;
        }

        .feature-panel {
            margin-bottom: 16px;
        }

        .feature-list {
            margin: 0;
            padding: 0;
            list-style: none;
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .feature-list li {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
            padding: 13px 14px;
            color: #374151;
            font-size: 13px;
            line-height: 1.55;
            font-weight: 750;
        }

        .feature-list li::before {
            content: "✓";
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 20px;
            height: 20px;
            margin-right: 8px;
            border-radius: 50%;
            background: #dcfce7;
            color: #166534;
            font-size: 12px;
            font-weight: 950;
        }

        .footer-note {
            text-align: center;
            color: #6b7280;
            font-size: 12px;
            padding: 14px 0 4px;
            font-weight: 700;
        }

        @media(max-width: 1250px) {
            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .dashboard-grid,
            .two-column {
                grid-template-columns: 1fr;
            }
        }

        @media(max-width: 768px) {
            .admin-dashboard-content {
                padding: 16px;
            }

            .dashboard-hero {
                padding: 22px;
                border-radius: 22px;
            }

            .dashboard-hero h2 {
                font-size: 25px;
            }

            .dashboard-hero p {
                font-size: 13px;
            }

            .hero-status-card {
                width: 100%;
            }

            .stats-grid,
            .quick-actions,
            .feature-list {
                grid-template-columns: 1fr;
            }

            .stat-number {
                font-size: 24px;
            }

            .stat-money {
                font-size: 20px;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/admin-sidebar.jsp" />

<div class="main admin-main-content">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="admin-dashboard-content">

        <section class="dashboard-hero">
            <div class="dashboard-hero-inner">
                <div>
                    <div class="hero-badge">🌾 Admin Control Panel</div>
                    <h2>Welcome back, <%= safe(fullName) %></h2>
                    <p>
                        This dashboard gives a live overview of farmers, buyers, products,
                        orders, payments, deliveries, reviews, notifications, and AI predictions.
                    </p>
                </div>

                <div class="hero-status-card">
                    <div class="hero-status-label">Today Revenue</div>
                    <div class="hero-status-value">Rs. <%= moneyFormat(todayRevenue) %></div>
                    <div class="hero-status-note">Current marketplace sales today</div>
                </div>
            </div>
        </section>

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Total Farmers</div>
                    </div>
                    <div class="stat-icon">👨‍🌾</div>
                </div>
                <div class="stat-number"><%= totalFarmers %></div>
                <div class="stat-note">Registered farmer accounts</div>
            </div>

            <div class="stat-card blue">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Total Buyers</div>
                    </div>
                    <div class="stat-icon">🛒</div>
                </div>
                <div class="stat-number"><%= totalBuyers %></div>
                <div class="stat-note">Registered buyer accounts</div>
            </div>

            <div class="stat-card purple">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Total Products</div>
                    </div>
                    <div class="stat-icon">🥬</div>
                </div>
                <div class="stat-number"><%= totalProducts %></div>
                <div class="stat-note">Active products: <%= activeProducts %></div>
            </div>

            <div class="stat-card orange">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Total Orders</div>
                    </div>
                    <div class="stat-icon">📦</div>
                </div>
                <div class="stat-number"><%= totalOrders %></div>
                <div class="stat-note">Pending orders: <%= pendingOrders %></div>
            </div>

            <div class="stat-card <%= lowStockProducts > 0 ? "red" : "" %>">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Low Stock Products</div>
                    </div>
                    <div class="stat-icon">⚠️</div>
                </div>
                <div class="stat-number"><%= lowStockProducts %></div>
                <div class="stat-note">Products below reorder level</div>
            </div>

            <div class="stat-card">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Completed Orders</div>
                    </div>
                    <div class="stat-icon">✅</div>
                </div>
                <div class="stat-number"><%= completedOrders %></div>
                <div class="stat-note">Successfully completed orders</div>
            </div>

            <div class="stat-card blue">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Today Revenue</div>
                    </div>
                    <div class="stat-icon">💵</div>
                </div>
                <div class="stat-number stat-money">Rs. <%= moneyFormat(todayRevenue) %></div>
                <div class="stat-note">Today sales revenue</div>
            </div>

            <div class="stat-card">
                <div class="stat-top">
                    <div>
                        <div class="stat-label">Monthly Revenue</div>
                    </div>
                    <div class="stat-icon">💰</div>
                </div>
                <div class="stat-number stat-money">Rs. <%= moneyFormat(monthlyRevenue) %></div>
                <div class="stat-note">Current month sales revenue</div>
            </div>

        </section>

        <section class="dashboard-grid">

            <div class="panel">
                <div class="panel-header">
                    <div>
                        <h2>Quick Actions</h2>
                        <span>Frequently used admin tasks</span>
                    </div>
                </div>

                <div class="quick-actions">

                    <a class="action-card" href="<%= contextPath %>/admin?action=farmers">
                        <div class="action-icon">👨‍🌾</div>
                        <div>
                            <strong>Manage Farmers</strong>
                            <small>View, verify, and manage farmers</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=buyers">
                        <div class="action-icon">🛒</div>
                        <div>
                            <strong>Manage Buyers</strong>
                            <small>View and manage buyer accounts</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=categories">
                        <div class="action-icon">🗂️</div>
                        <div>
                            <strong>Manage Categories</strong>
                            <small>Add, edit, and remove categories</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=products">
                        <div class="action-icon">🥬</div>
                        <div>
                            <strong>Manage Products</strong>
                            <small>Check farmer product listings</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=orders">
                        <div class="action-icon">📦</div>
                        <div>
                            <strong>Manage Orders</strong>
                            <small>Monitor customer orders</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=deliveries">
                        <div class="action-icon">🚚</div>
                        <div>
                            <strong>Deliveries</strong>
                            <small>Track delivery status</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=payments">
                        <div class="action-icon">💳</div>
                        <div>
                            <strong>Payments</strong>
                            <small>View payment records</small>
                        </div>
                    </a>

                    <a class="action-card" href="<%= contextPath %>/admin?action=reports">
                        <div class="action-icon">📊</div>
                        <div>
                            <strong>Reports</strong>
                            <small>Open system reports</small>
                        </div>
                    </a>

                </div>
            </div>

            <div class="panel">
                <div class="panel-header">
                    <div>
                        <h2>System Health</h2>
                        <span>Important status overview</span>
                    </div>
                </div>

                <div class="health-list">

                    <div class="health-item">
                        <div class="health-top">
                            <strong>Active Products</strong>
                            <span><%= activeProductPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-bar" style="width:<%= activeProductPercent %>%"></div>
                        </div>
                    </div>

                    <div class="health-item">
                        <div class="health-top">
                            <strong>Completed Orders</strong>
                            <span><%= completedOrderPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-bar blue" style="width:<%= completedOrderPercent %>%"></div>
                        </div>
                    </div>

                    <div class="health-item">
                        <div class="health-top">
                            <strong>Pending Orders</strong>
                            <span><%= pendingOrderPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-bar orange" style="width:<%= pendingOrderPercent %>%"></div>
                        </div>
                    </div>

                    <div class="health-item">
                        <div class="health-top">
                            <strong>Cancelled Orders</strong>
                            <span><%= cancelledOrderPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-bar red" style="width:<%= cancelledOrderPercent %>%"></div>
                        </div>
                    </div>

                    <div class="health-item">
                        <div class="health-top">
                            <strong>Low Stock Risk</strong>
                            <span><%= lowStockPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-bar red" style="width:<%= lowStockPercent %>%"></div>
                        </div>
                    </div>

                </div>
            </div>

        </section>

        <section class="two-column">

            <div class="panel">
                <div class="panel-header">
                    <div>
                        <h2>Marketplace Summary</h2>
                        <span>Database overview</span>
                    </div>
                </div>

                <div class="summary-table-wrap">
                    <table class="summary-table">
                        <thead>
                            <tr>
                                <th>Module</th>
                                <th>Total</th>
                                <th>Status</th>
                            </tr>
                        </thead>

                        <tbody>
                            <tr>
                                <td class="module-name">Categories</td>
                                <td class="module-count"><%= totalCategories %></td>
                                <td><span class="badge badge-success">Available</span></td>
                            </tr>

                            <tr>
                                <td class="module-name">Products</td>
                                <td class="module-count"><%= totalProducts %></td>
                                <td>
                                    <% if (lowStockProducts > 0) { %>
                                        <span class="badge badge-warning">Low Stock Found</span>
                                    <% } else { %>
                                        <span class="badge badge-success">Good</span>
                                    <% } %>
                                </td>
                            </tr>

                            <tr>
                                <td class="module-name">Orders</td>
                                <td class="module-count"><%= totalOrders %></td>
                                <td>
                                    <% if (pendingOrders > 0) { %>
                                        <span class="badge badge-warning">Pending</span>
                                    <% } else { %>
                                        <span class="badge badge-success">Good</span>
                                    <% } %>
                                </td>
                            </tr>

                            <tr>
                                <td class="module-name">Payments</td>
                                <td class="module-count"><%= totalPayments %></td>
                                <td><span class="badge badge-info">Records</span></td>
                            </tr>

                            <tr>
                                <td class="module-name">Deliveries</td>
                                <td class="module-count"><%= totalDeliveries %></td>
                                <td>
                                    <% if (pendingDeliveries > 0) { %>
                                        <span class="badge badge-warning">Pending Delivery</span>
                                    <% } else { %>
                                        <span class="badge badge-success">Good</span>
                                    <% } %>
                                </td>
                            </tr>

                            <tr>
                                <td class="module-name">Reviews</td>
                                <td class="module-count"><%= totalReviews %></td>
                                <td><span class="badge badge-info">Feedback</span></td>
                            </tr>

                            <tr>
                                <td class="module-name">AI Predictions</td>
                                <td class="module-count"><%= totalAIPredictions %></td>
                                <td><span class="badge badge-success">Active</span></td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="panel">
                <div class="panel-header">
                    <div>
                        <h2>Admin Alerts</h2>
                        <span>Things to check</span>
                    </div>
                </div>

                <div class="alert-list">

                    <% if (pendingOrders > 0) { %>
                        <div class="system-alert warning">
                            <div class="alert-icon">📦</div>
                            <div>
                                <strong><%= pendingOrders %> pending orders</strong>
                                Please check orders and update their status.
                            </div>
                        </div>
                    <% } else { %>
                        <div class="system-alert good">
                            <div class="alert-icon">✅</div>
                            <div>
                                <strong>No pending orders</strong>
                                Order management looks good.
                            </div>
                        </div>
                    <% } %>

                    <% if (lowStockProducts > 0) { %>
                        <div class="system-alert danger">
                            <div class="alert-icon">⚠️</div>
                            <div>
                                <strong><%= lowStockProducts %> low stock products</strong>
                                Some products need stock updates.
                            </div>
                        </div>
                    <% } else { %>
                        <div class="system-alert good">
                            <div class="alert-icon">🌱</div>
                            <div>
                                <strong>No low stock issue</strong>
                                Product stock status is healthy.
                            </div>
                        </div>
                    <% } %>

                    <% if (pendingDeliveries > 0) { %>
                        <div class="system-alert warning">
                            <div class="alert-icon">🚚</div>
                            <div>
                                <strong><%= pendingDeliveries %> pending deliveries</strong>
                                Delivery process needs attention.
                            </div>
                        </div>
                    <% } else { %>
                        <div class="system-alert good">
                            <div class="alert-icon">🚚</div>
                            <div>
                                <strong>Deliveries are normal</strong>
                                No urgent delivery problem found.
                            </div>
                        </div>
                    <% } %>

                    <% if (unreadNotifications > 0) { %>
                        <div class="system-alert warning">
                            <div class="alert-icon">🔔</div>
                            <div>
                                <strong><%= unreadNotifications %> unread notifications</strong>
                                Please check system notifications.
                            </div>
                        </div>
                    <% } else { %>
                        <div class="system-alert good">
                            <div class="alert-icon">🔕</div>
                            <div>
                                <strong>No unread notifications</strong>
                                Notification center is clear.
                            </div>
                        </div>
                    <% } %>

                </div>
            </div>

        </section>

        <section class="panel feature-panel">
            <div class="panel-header">
                <div>
                    <h2>Admin Feature Checklist</h2>
                    <span>Main responsibilities</span>
                </div>
            </div>

            <ul class="feature-list">
                <li>Manage farmer, buyer, agri officer, and delivery officer accounts.</li>
                <li>Manage agriculture product categories and farmer product listings.</li>
                <li>Monitor buyer orders, payments, and delivery progress.</li>
                <li>Check low stock products and marketplace activity.</li>
                <li>Review customer feedback and product reviews.</li>
                <li>View reports, notifications, and AI prediction insights.</li>
            </ul>
        </section>

        <div class="footer-note">
            AgriLink LK Online Agriculture Marketplace | Admin Dashboard
        </div>

    </div>

</div>

</body>
</html>