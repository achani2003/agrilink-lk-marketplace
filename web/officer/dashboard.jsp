<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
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

    private int getIntObject(Object value) {
        try {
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

    private double getDoubleObject(Object value) {
        try {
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

    private double getDouble(Map<String, Object> row, String key) {
        try {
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

        if ("ACTIVE".equals(status)
                || "APPROVED".equals(status)
                || "PASSED".equals(status)
                || "AVAILABLE".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)
                || "UNDER_REVIEW".equals(status)) {
            return "badge-orange";
        }

        if ("REJECTED".equals(status)
                || "BLOCKED".equals(status)
                || "FAILED".equals(status)
                || "OUT_OF_STOCK".equals(status)) {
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

    private int percent(int value, int max) {
        try {
            if (max <= 0) {
                return 0;
            }

            int p = (int) Math.round((value * 100.0) / max);

            if (p < 0) {
                p = 0;
            }

            if (p > 100) {
                p = 100;
            }

            return p;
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

    if (!"AGRI_OFFICER".equalsIgnoreCase(role) && !"OFFICER".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    int totalFarmers = getIntObject(request.getAttribute("totalFarmers"));
    int activeFarmers = getIntObject(request.getAttribute("activeFarmers"));
    int totalProducts = getIntObject(request.getAttribute("totalProducts"));
    int pendingProducts = getIntObject(request.getAttribute("pendingProducts"));
    int approvedProducts = getIntObject(request.getAttribute("approvedProducts"));
    int rejectedProducts = getIntObject(request.getAttribute("rejectedProducts"));
    int lowStockProducts = getIntObject(request.getAttribute("lowStockProducts"));

    int totalInspections = getIntObject(request.getAttribute("totalInspections"));
    int pendingInspections = getIntObject(request.getAttribute("pendingInspections"));
    int passedInspections = getIntObject(request.getAttribute("passedInspections"));
    int failedInspections = getIntObject(request.getAttribute("failedInspections"));
    int todayInspections = getIntObject(request.getAttribute("todayInspections"));

    int totalMarketPrices = getIntObject(request.getAttribute("totalMarketPrices"));
    int notifications = getIntObject(request.getAttribute("notifications"));

    List<Map<String, Object>> recentProductList =
            (List<Map<String, Object>>) request.getAttribute("recentProductList");

    List<Map<String, Object>> recentInspectionList =
            (List<Map<String, Object>>) request.getAttribute("recentInspectionList");

    List<Map<String, Object>> marketPriceList =
            (List<Map<String, Object>>) request.getAttribute("marketPriceList");

    if (recentProductList == null) {
        recentProductList = new java.util.ArrayList<Map<String, Object>>();
    }

    if (recentInspectionList == null) {
        recentInspectionList = new java.util.ArrayList<Map<String, Object>>();
    }

    if (marketPriceList == null) {
        marketPriceList = new java.util.ArrayList<Map<String, Object>>();
    }

    int productApprovalPercent = percent(approvedProducts, totalProducts);
    int inspectionPassPercent = percent(passedInspections, totalInspections);

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Officer Dashboard - AgriLink LK</title>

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
            grid-template-columns: 1.25fr 0.75fr;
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

        .quick-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 14px;
        }

        .quick-card {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
            text-decoration: none;
            color: #111827;
            transition: 0.2s ease;
        }

        .quick-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.08);
            border-color: #bbf7d0;
            background: #f0fdf4;
        }

        .quick-icon {
            width: 44px;
            height: 44px;
            border-radius: 15px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
            margin-bottom: 12px;
        }

        .quick-title {
            font-size: 15px;
            font-weight: 950;
            margin-bottom: 5px;
        }

        .quick-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 760px;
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
            padding: 14px;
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

        .progress-fill.orange {
            background: #f59e0b;
        }

        .notice-card {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 14px;
        }

        .notice-title {
            color: #166534;
            font-size: 15px;
            font-weight: 950;
            margin-bottom: 8px;
        }

        .notice-text {
            color: #4b5563;
            font-size: 13px;
            line-height: 1.6;
        }

        .empty {
            text-align: center;
            color: #6b7280;
            padding: 35px 15px;
        }

        @media (max-width: 1300px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .content-grid {
                grid-template-columns: 1fr;
            }

            .quick-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 992px) {
            .officer-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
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

            .stats-grid,
            .quick-grid {
                grid-template-columns: 1fr;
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
                    <div class="hero-badge">🛡️ Agri Officer Dashboard</div>
                    <h1>Welcome, <%= fullName %></h1>
                    <p>
                        Monitor farmers, inspect product quality, review marketplace products,
                        update market prices, and support transparent agriculture trading.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=qualityInspections">
                        ✅ Inspections
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=products">
                        🥬 Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=marketPrices">
                        💹 Market Prices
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
                <div class="stat-icon blue">👨‍🌾</div>
                <div class="stat-title">Total Farmers</div>
                <div class="stat-value"><%= totalFarmers %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🥬</div>
                <div class="stat-title">Total Products</div>
                <div class="stat-value"><%= totalProducts %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon orange">⏳</div>
                <div class="stat-title">Pending Products</div>
                <div class="stat-value"><%= pendingProducts %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Total Inspections</div>
                <div class="stat-value"><%= totalInspections %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">⚠️</div>
                <div class="stat-title">Low Stock</div>
                <div class="stat-value"><%= lowStockProducts %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon blue">🔔</div>
                <div class="stat-title">Notifications</div>
                <div class="stat-value"><%= notifications %></div>
            </div>

        </section>

        <div class="content-grid">

            <main>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Quick Actions</h2>
                            <p class="panel-subtitle">
                                Common officer tasks for farmer and product monitoring.
                            </p>
                        </div>
                    </div>

                    <div class="quick-grid">

                        <a class="quick-card" href="<%= contextPath %>/officer?action=farmers">
                            <div class="quick-icon">👨‍🌾</div>
                            <div class="quick-title">Manage Farmers</div>
                            <div class="quick-text">View registered farmers and their product activity.</div>
                        </a>

                        <a class="quick-card" href="<%= contextPath %>/officer?action=products">
                            <div class="quick-icon">🥬</div>
                            <div class="quick-title">Review Products</div>
                            <div class="quick-text">Check product quality, stock, and approval status.</div>
                        </a>

                        <a class="quick-card" href="<%= contextPath %>/officer?action=addInspection">
                            <div class="quick-icon">➕</div>
                            <div class="quick-title">Add Inspection</div>
                            <div class="quick-text">Record product quality inspection results.</div>
                        </a>

                        <a class="quick-card" href="<%= contextPath %>/officer?action=qualityInspections">
                            <div class="quick-icon">✅</div>
                            <div class="quick-title">Quality Inspections</div>
                            <div class="quick-text">View passed, failed, and pending inspection records.</div>
                        </a>

                        <a class="quick-card" href="<%= contextPath %>/officer?action=marketPrices">
                            <div class="quick-icon">💹</div>
                            <div class="quick-title">Market Prices</div>
                            <div class="quick-text">Update reference prices for agricultural products.</div>
                        </a>

                        <a class="quick-card" href="<%= contextPath %>/officer?action=notifications">
                            <div class="quick-icon">🔔</div>
                            <div class="quick-title">Notifications</div>
                            <div class="quick-text">Check system alerts and officer messages.</div>
                        </a>

                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Recent Products</h2>
                            <p class="panel-subtitle">
                                Latest products added by farmers.
                            </p>
                        </div>

                        <a class="btn btn-blue" href="<%= contextPath %>/officer?action=products">
                            View All
                        </a>
                    </div>

                    <div class="table-wrap">
                        <table>
                            <thead>
                            <tr>
                                <th>Product</th>
                                <th>Farmer</th>
                                <th>Category</th>
                                <th>Price</th>
                                <th>Stock</th>
                                <th>Status</th>
                                <th>Date</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (recentProductList.isEmpty()) { %>

                                <tr>
                                    <td colspan="7" class="empty">
                                        No recent products found.
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> product : recentProductList) {
                                        String productName = getString(product, "product_name");
                                        String farmerName = getString(product, "farmer_name");
                                        String categoryName = getString(product, "category_name");
                                        String unitType = getString(product, "unit_type");
                                        String status = getString(product, "status");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "Product" : safe(productName) %>
                                            </div>
                                            <div class="small-text">
                                                ID: #<%= getInt(product, "product_id") %>
                                            </div>
                                        </td>

                                        <td>
                                            <%= farmerName.trim().isEmpty() ? "-" : safe(farmerName) %>
                                        </td>

                                        <td>
                                            <%= categoryName.trim().isEmpty() ? "-" : safe(categoryName) %>
                                        </td>

                                        <td>
                                            <span class="amount">
                                                Rs. <%= money(product.get("price")) %>
                                            </span>
                                            <div class="small-text">
                                                per <%= safe(unitType) %>
                                            </div>
                                        </td>

                                        <td>
                                            <%= getInt(product, "quantity") %>
                                            <%= safe(unitType) %>
                                        </td>

                                        <td>
                                            <span class="badge <%= badgeClass(status) %>">
                                                <%= statusText(status) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= safe(dateText(product.get("created_at"))) %>
                                            </span>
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

            <aside>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Officer Summary</h2>
                            <p class="panel-subtitle">
                                Current product and inspection performance.
                            </p>
                        </div>
                    </div>

                    <div class="progress-box">
                        <div class="progress-label">
                            <span>Product Approval</span>
                            <span><%= productApprovalPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-fill" style="width:<%= productApprovalPercent %>%;"></div>
                        </div>
                    </div>

                    <div class="progress-box">
                        <div class="progress-label">
                            <span>Inspection Pass Rate</span>
                            <span><%= inspectionPassPercent %>%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-fill blue" style="width:<%= inspectionPassPercent %>%;"></div>
                        </div>
                    </div>

                    <div class="progress-box">
                        <div class="progress-label">
                            <span>Pending Products</span>
                            <span><%= pendingProducts %></span>
                        </div>
                        <div class="progress">
                            <div class="progress-fill orange"
                                 style="width:<%= percent(pendingProducts, totalProducts) %>%;"></div>
                        </div>
                    </div>

                    <div class="notice-card">
                        <div class="notice-title">Product Review</div>
                        <div class="notice-text">
                            Pending products should be checked regularly before they appear in the buyer marketplace.
                        </div>
                    </div>

                    <div class="notice-card">
                        <div class="notice-title">Quality Control</div>
                        <div class="notice-text">
                            Use inspections to record product freshness, packaging condition, and quality notes.
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Recent Inspections</h2>
                            <p class="panel-subtitle">
                                Latest quality inspection records.
                            </p>
                        </div>
                    </div>

                    <div class="table-wrap">
                        <table style="min-width:620px;">
                            <thead>
                            <tr>
                                <th>Product</th>
                                <th>Result</th>
                                <th>Date</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (recentInspectionList.isEmpty()) { %>

                                <tr>
                                    <td colspan="3" class="empty">
                                        No inspections found.
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> inspection : recentInspectionList) {
                                        String productName = getString(inspection, "product_name");
                                        String result = getString(inspection, "inspection_result");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "-" : safe(productName) %>
                                            </div>
                                            <div class="small-text">
                                                ID: #<%= getInt(inspection, "inspection_id") %>
                                            </div>
                                        </td>

                                        <td>
                                            <span class="badge <%= badgeClass(result) %>">
                                                <%= statusText(result) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= safe(dateText(inspection.get("created_at"))) %>
                                            </span>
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

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Market Prices</h2>
                            <p class="panel-subtitle">
                                Latest reference price records.
                            </p>
                        </div>
                    </div>

                    <div class="table-wrap">
                        <table style="min-width:620px;">
                            <thead>
                            <tr>
                                <th>Product</th>
                                <th>Price</th>
                                <th>Date</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (marketPriceList.isEmpty()) { %>

                                <tr>
                                    <td colspan="3" class="empty">
                                        No market prices found.
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> price : marketPriceList) {
                                        String productName = getString(price, "product_name");
                                        String unitType = getString(price, "unit_type");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "-" : safe(productName) %>
                                            </div>
                                        </td>

                                        <td>
                                            <span class="amount">
                                                Rs. <%= money(price.get("market_price")) %>
                                            </span>
                                            <div class="small-text">
                                                per <%= safe(unitType) %>
                                            </div>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= safe(dateText(price.get("created_at"))) %>
                                            </span>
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

            </aside>

        </div>

    </div>
</div>

</body>
</html>