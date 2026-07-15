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
                || "AVAILABLE".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)
                || "INACTIVE".equals(status)
                || "UNDER_REVIEW".equals(status)) {
            return "badge-orange";
        }

        if ("REJECTED".equals(status)
                || "BLOCKED".equals(status)
                || "SUSPENDED".equals(status)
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

    if (!"AGRI_OFFICER".equalsIgnoreCase(role)
            && !"OFFICER".equalsIgnoreCase(role)
            && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Map<String, Object> farmer =
            (Map<String, Object>) request.getAttribute("farmer");

    List<Map<String, Object>> productList =
            (List<Map<String, Object>>) request.getAttribute("productList");

    if (productList == null) {
        productList = new ArrayList<Map<String, Object>>();
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    boolean farmerFound = farmer != null && !farmer.isEmpty();

    String farmerName = farmerFound ? getString(farmer, "farmer_name") : "";
    String email = farmerFound ? getString(farmer, "email") : "";
    String phone = farmerFound ? getString(farmer, "phone") : "";
    String status = farmerFound ? getString(farmer, "status") : "";
    int farmerId = farmerFound ? getInt(farmer, "farmer_id") : 0;
    int userId = farmerFound ? getInt(farmer, "user_id") : 0;

    int activeProducts = 0;
    int pendingProducts = 0;
    int rejectedProducts = 0;
    int lowStockProducts = 0;
    int totalQuantity = 0;
    double totalValue = 0.0;

    for (Map<String, Object> product : productList) {
        String productStatus = getString(product, "status");
        int quantity = getInt(product, "quantity");
        int reorderLevel = getInt(product, "reorder_level");
        double price = getDouble(product, "price");

        totalQuantity += quantity;
        totalValue += quantity * price;

        if ("ACTIVE".equalsIgnoreCase(productStatus)
                || "APPROVED".equalsIgnoreCase(productStatus)
                || "AVAILABLE".equalsIgnoreCase(productStatus)) {
            activeProducts++;
        } else if ("PENDING".equalsIgnoreCase(productStatus)) {
            pendingProducts++;
        } else if ("REJECTED".equalsIgnoreCase(productStatus)) {
            rejectedProducts++;
        }

        if (quantity <= reorderLevel) {
            lowStockProducts++;
        }
    }

    int activePercent = percent(activeProducts, productList.size());
    int lowStockPercent = percent(lowStockProducts, productList.size());

    String avatarLetter = "F";

    if (!farmerName.trim().isEmpty()) {
        avatarLetter = farmerName.trim().substring(0, 1).toUpperCase();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Farmer Details - AgriLink LK Officer</title>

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

        .btn-orange {
            background: #f97316;
            color: white;
        }

        .btn-orange:hover {
            background: #ea580c;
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

        .profile-avatar {
            width: 96px;
            height: 96px;
            margin: 0 auto 16px;
            border-radius: 30px;
            background: linear-gradient(135deg, #dcfce7, #bbf7d0);
            color: #065f46;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 42px;
            font-weight: 950;
            box-shadow: 0 12px 28px rgba(22, 163, 74, 0.18);
        }

        .profile-name {
            font-size: 24px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 6px;
        }

        .profile-role {
            color: #6b7280;
            font-size: 13px;
            font-weight: 800;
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

        .progress-fill.orange {
            background: #f59e0b;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 920px;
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

        .stock-low {
            color: #dc2626;
            font-weight: 950;
        }

        .stock-ok {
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

        .actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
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

            .stats-grid {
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
                    <div class="hero-badge">👨‍🌾 Farmer Details</div>
                    <h1><%= farmerName.trim().isEmpty() ? "Farmer Details" : safe(farmerName) %></h1>
                    <p>
                        Welcome, <%= fullName %>. View farmer profile information,
                        product list, stock status, and product approval summary.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=farmers">
                        ← Back Farmers
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=products">
                        🥬 Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=dashboard">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </section>

        <% if (!farmerFound) { %>

            <section class="panel">
                <div class="empty-state">
                    <div class="empty-icon">👨‍🌾</div>
                    <div class="empty-title">Farmer Not Found</div>
                    <div class="empty-text">
                        Please go back to the farmers list and select a valid farmer.
                    </div>
                    <br>
                    <a class="btn btn-primary" href="<%= contextPath %>/officer?action=farmers">
                        Back to Farmers
                    </a>
                </div>
            </section>

        <% } else { %>

            <section class="stats-grid">

                <div class="stat-card">
                    <div class="stat-icon blue">🥬</div>
                    <div class="stat-title">Total Products</div>
                    <div class="stat-value"><%= productList.size() %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon">✅</div>
                    <div class="stat-title">Active Products</div>
                    <div class="stat-value"><%= activeProducts %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon orange">⏳</div>
                    <div class="stat-title">Pending Products</div>
                    <div class="stat-value"><%= pendingProducts %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon red">🚫</div>
                    <div class="stat-title">Rejected Products</div>
                    <div class="stat-value"><%= rejectedProducts %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon red">⚠️</div>
                    <div class="stat-title">Low Stock</div>
                    <div class="stat-value"><%= lowStockProducts %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon">💰</div>
                    <div class="stat-title">Stock Value</div>
                    <div class="stat-value">Rs. <%= money(totalValue) %></div>
                </div>

            </section>

            <div class="content-grid">

                <aside>

                    <section class="panel profile-card">
                        <div class="profile-avatar">
                            <%= safe(avatarLetter) %>
                        </div>

                        <div class="profile-name">
                            <%= farmerName.trim().isEmpty() ? "Farmer" : safe(farmerName) %>
                        </div>

                        <div class="profile-role">
                            Farmer Account
                        </div>

                        <span class="badge <%= badgeClass(status) %>">
                            <%= statusText(status) %>
                        </span>

                        <div class="info-list">
                            <div class="info-row">
                                <span>Farmer ID</span>
                                <span>#<%= farmerId %></span>
                            </div>

                            <div class="info-row">
                                <span>User ID</span>
                                <span>#<%= userId %></span>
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
                                <span>Registered</span>
                                <span><%= safe(dateText(farmer.get("created_at"))) %></span>
                            </div>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Product Summary</h2>
                                <p class="panel-subtitle">
                                    Farmer product approval and stock overview.
                                </p>
                            </div>
                        </div>

                        <div class="progress-box">
                            <div class="progress-label">
                                <span>Active Products</span>
                                <span><%= activePercent %>%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-fill" style="width:<%= activePercent %>%;"></div>
                            </div>
                        </div>

                        <div class="progress-box">
                            <div class="progress-label">
                                <span>Low Stock Products</span>
                                <span><%= lowStockPercent %>%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-fill orange" style="width:<%= lowStockPercent %>%;"></div>
                            </div>
                        </div>

                        <div class="info-list">
                            <div class="info-row">
                                <span>Total Quantity</span>
                                <span><%= totalQuantity %></span>
                            </div>

                            <div class="info-row">
                                <span>Total Stock Value</span>
                                <span>Rs. <%= money(totalValue) %></span>
                            </div>
                        </div>
                    </section>

                </aside>

                <main>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Farmer Products</h2>
                                <p class="panel-subtitle">
                                    Products added by this farmer.
                                </p>
                            </div>

                            <a class="btn btn-blue"
                               href="<%= contextPath %>/officer?action=products&keyword=<%= safe(farmerName) %>">
                                View In Products
                            </a>
                        </div>

                        <div class="table-wrap">
                            <table>
                                <thead>
                                <tr>
                                    <th>Product</th>
                                    <th>Category</th>
                                    <th>Price</th>
                                    <th>Stock</th>
                                    <th>Reorder Level</th>
                                    <th>Status</th>
                                    <th>Created</th>
                                    <th>Action</th>
                                </tr>
                                </thead>

                                <tbody>
                                <% if (productList.isEmpty()) { %>

                                    <tr>
                                        <td colspan="8">
                                            <div class="empty-state">
                                                <div class="empty-icon">🥬</div>
                                                <div class="empty-title">No Products Found</div>
                                                <div class="empty-text">
                                                    This farmer has not added products yet.
                                                </div>
                                            </div>
                                        </td>
                                    </tr>

                                <% } else { %>

                                    <%
                                        for (Map<String, Object> product : productList) {
                                            int productId = getInt(product, "product_id");
                                            int quantity = getInt(product, "quantity");
                                            int reorderLevel = getInt(product, "reorder_level");

                                            String productName = getString(product, "product_name");
                                            String categoryName = getString(product, "category_name");
                                            String unitType = getString(product, "unit_type");
                                            String productStatus = getString(product, "status");

                                            boolean lowStock = quantity <= reorderLevel;
                                    %>

                                        <tr>
                                            <td>
                                                <div class="main-text">
                                                    <%= productName.trim().isEmpty() ? "Product" : safe(productName) %>
                                                </div>
                                                <div class="small-text">
                                                    ID: #<%= productId %>
                                                </div>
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
                                                <span class="<%= lowStock ? "stock-low" : "stock-ok" %>">
                                                    <%= quantity %> <%= safe(unitType) %>
                                                </span>
                                                <% if (lowStock) { %>
                                                    <div class="small-text">Low stock</div>
                                                <% } else { %>
                                                    <div class="small-text">Available</div>
                                                <% } %>
                                            </td>

                                            <td>
                                                <%= reorderLevel %> <%= safe(unitType) %>
                                            </td>

                                            <td>
                                                <span class="badge <%= badgeClass(productStatus) %>">
                                                    <%= statusText(productStatus) %>
                                                </span>
                                            </td>

                                            <td>
                                                <span class="small-text">
                                                    <%= safe(dateText(product.get("created_at"))) %>
                                                </span>
                                            </td>

                                            <td>
                                                <div class="actions">
                                                    <a class="btn btn-blue"
                                                       href="<%= contextPath %>/officer?action=productDetails&productId=<%= productId %>">
                                                        View
                                                    </a>

                                                    <% if (!"ACTIVE".equalsIgnoreCase(productStatus)
                                                            && !"APPROVED".equalsIgnoreCase(productStatus)
                                                            && !"AVAILABLE".equalsIgnoreCase(productStatus)) { %>
                                                        <a class="btn btn-primary"
                                                           href="<%= contextPath %>/officer?action=approveProduct&productId=<%= productId %>">
                                                            Approve
                                                        </a>
                                                    <% } %>

                                                    <% if (!"REJECTED".equalsIgnoreCase(productStatus)) { %>
                                                        <a class="btn btn-orange"
                                                           href="<%= contextPath %>/officer?action=rejectProduct&productId=<%= productId %>">
                                                            Reject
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

        <% } %>

    </div>
</div>

</body>
</html>