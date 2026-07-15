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

    private boolean containsIgnoreCase(String text, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        if (text == null) {
            return false;
        }

        return text.toLowerCase().contains(keyword.toLowerCase());
    }

    private boolean matchesKeyword(Map<String, Object> product, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(product, "product_name") + " "
                + getString(product, "description") + " "
                + getString(product, "category_name") + " "
                + getString(product, "farmer_name") + " "
                + getString(product, "status");

        return containsIgnoreCase(data, keyword);
    }

    private boolean matchesStatus(String value, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        if (value == null) {
            return false;
        }

        return value.trim().equalsIgnoreCase(filter.trim());
    }

    private boolean matchesCategory(int value, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        try {
            return value == Integer.parseInt(filter.trim());
        } catch (Exception e) {
            return true;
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

    List<Map<String, Object>> productList =
            (List<Map<String, Object>>) request.getAttribute("productList");

    List<Map<String, Object>> categoryList =
            (List<Map<String, Object>>) request.getAttribute("categoryList");

    if (productList == null) {
        response.sendRedirect(contextPath + "/officer?action=products");
        return;
    }

    if (categoryList == null) {
        categoryList = new ArrayList<Map<String, Object>>();
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    String keyword = request.getParameter("keyword");
    String statusFilter = request.getParameter("status");
    String categoryFilter = request.getParameter("categoryId");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (categoryFilter == null) {
        categoryFilter = "";
    }

    List<Map<String, Object>> filteredProductList = new ArrayList<Map<String, Object>>();

    int activeCount = 0;
    int pendingCount = 0;
    int rejectedCount = 0;
    int lowStockCount = 0;
    int outOfStockCount = 0;
    int featuredCount = 0;
    double totalStockValue = 0.0;

    for (Map<String, Object> product : productList) {
        String status = getString(product, "status");
        int quantity = getInt(product, "quantity");
        int reorderLevel = getInt(product, "reorder_level");
        int categoryId = getInt(product, "category_id");
        int isFeatured = getInt(product, "is_featured");
        double price = getDouble(product, "price");

        totalStockValue += price * quantity;

        if ("ACTIVE".equalsIgnoreCase(status)
                || "APPROVED".equalsIgnoreCase(status)
                || "AVAILABLE".equalsIgnoreCase(status)) {
            activeCount++;
        } else if ("PENDING".equalsIgnoreCase(status)) {
            pendingCount++;
        } else if ("REJECTED".equalsIgnoreCase(status)) {
            rejectedCount++;
        } else if ("OUT_OF_STOCK".equalsIgnoreCase(status)) {
            outOfStockCount++;
        }

        if (quantity <= reorderLevel) {
            lowStockCount++;
        }

        if (isFeatured == 1) {
            featuredCount++;
        }

        if (matchesKeyword(product, keyword)
                && matchesStatus(status, statusFilter)
                && matchesCategory(categoryId, categoryFilter)) {
            filteredProductList.add(product);
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Products - AgriLink LK Officer</title>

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

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(7, minmax(0, 1fr));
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
            font-size: 22px;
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

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 1180px;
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

        .product-cell {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .product-img {
            width: 62px;
            height: 62px;
            border-radius: 18px;
            object-fit: cover;
            background: #ecfdf5;
            border: 1px solid #d1fae5;
            flex-shrink: 0;
        }

        .product-placeholder {
            width: 62px;
            height: 62px;
            border-radius: 18px;
            background: linear-gradient(135deg, #dcfce7, #bbf7d0);
            color: #065f46;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
            flex-shrink: 0;
            border: 1px solid #d1fae5;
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

        .stock-out {
            color: #991b1b;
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

        .badge-purple {
            background: #ede9fe;
            color: #5b21b6;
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

        @media (max-width: 1400px) {
            .stats-grid {
                grid-template-columns: repeat(4, minmax(0, 1fr));
            }
        }

        @media (max-width: 1300px) {
            .filter-form {
                grid-template-columns: 1fr 1fr;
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
            .filter-form {
                grid-template-columns: 1fr;
            }

            .filter-form .btn {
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
                    <div class="hero-badge">🥬 Product Monitoring</div>
                    <h1>Products</h1>
                    <p>
                        Welcome, <%= fullName %>. Review farmer products, check stock level,
                        approve pending products, reject unsuitable products, and add quality inspections.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=addInspection">
                        ➕ Add Inspection
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=qualityInspections">
                        ✅ Inspections
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=dashboard">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-icon blue">🥬</div>
                <div class="stat-title">Total Products</div>
                <div class="stat-value"><%= productList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Active</div>
                <div class="stat-value"><%= activeCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon orange">⏳</div>
                <div class="stat-title">Pending</div>
                <div class="stat-value"><%= pendingCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">🚫</div>
                <div class="stat-title">Rejected</div>
                <div class="stat-value"><%= rejectedCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">⚠️</div>
                <div class="stat-title">Low Stock</div>
                <div class="stat-value"><%= lowStockCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">📭</div>
                <div class="stat-title">Out of Stock</div>
                <div class="stat-value"><%= outOfStockCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💰</div>
                <div class="stat-title">Stock Value</div>
                <div class="stat-value">Rs. <%= money(totalStockValue) %></div>
            </div>

        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 class="panel-title">Product List</h2>
                    <p class="panel-subtitle">
                        Search, filter, approve, reject, and inspect products.
                    </p>
                </div>

                <div class="count-pill">
                    🔎 Showing <%= filteredProductList.size() %> of <%= productList.size() %>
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
                <form class="filter-form" action="<%= contextPath %>/officer" method="get">
                    <input type="hidden" name="action" value="products">

                    <div>
                        <label>Search Product</label>
                        <input type="text"
                               name="keyword"
                               value="<%= safe(keyword) %>"
                               placeholder="Search product, farmer, category...">
                    </div>

                    <div>
                        <label>Status</label>
                        <select name="status">
                            <option value="">All Status</option>
                            <option value="PENDING" <%= "PENDING".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                PENDING
                            </option>
                            <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                ACTIVE
                            </option>
                            <option value="APPROVED" <%= "APPROVED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                APPROVED
                            </option>
                            <option value="AVAILABLE" <%= "AVAILABLE".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                AVAILABLE
                            </option>
                            <option value="REJECTED" <%= "REJECTED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                REJECTED
                            </option>
                            <option value="OUT_OF_STOCK" <%= "OUT_OF_STOCK".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                OUT OF STOCK
                            </option>
                        </select>
                    </div>

                    <div>
                        <label>Category</label>
                        <select name="categoryId">
                            <option value="">All Categories</option>

                            <%
                                for (Map<String, Object> category : categoryList) {
                                    int categoryId = getInt(category, "category_id");
                                    String categoryName = getString(category, "category_name");
                            %>
                                <option value="<%= categoryId %>"
                                        <%= String.valueOf(categoryId).equals(categoryFilter) ? "selected" : "" %>>
                                    <%= safe(categoryName) %>
                                </option>
                            <%
                                }
                            %>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        Search
                    </button>

                    <a href="<%= contextPath %>/officer?action=products" class="btn btn-gray">
                        Reset
                    </a>
                </form>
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
                        <th>Featured</th>
                        <th>Created</th>
                        <th>Actions</th>
                    </tr>
                    </thead>

                    <tbody>
                    <% if (filteredProductList.isEmpty()) { %>

                        <tr>
                            <td colspan="9">
                                <div class="empty-state">
                                    <div class="empty-icon">🥬</div>
                                    <div class="empty-title">No Products Found</div>
                                    <div class="empty-text">
                                        Product records will appear here after farmers add products.
                                    </div>
                                </div>
                            </td>
                        </tr>

                    <% } else { %>

                        <%
                            for (Map<String, Object> product : filteredProductList) {
                                int productId = getInt(product, "product_id");
                                int quantity = getInt(product, "quantity");
                                int reorderLevel = getInt(product, "reorder_level");
                                int isFeatured = getInt(product, "is_featured");

                                String productName = getString(product, "product_name");
                                String farmerName = getString(product, "farmer_name");
                                String categoryName = getString(product, "category_name");
                                String unitType = getString(product, "unit_type");
                                String status = getString(product, "status");
                                String primaryImagePath = getString(product, "primary_image_path");

                                boolean lowStock = quantity <= reorderLevel;
                                boolean outOfStock = quantity <= 0;

                                String stockClass = "stock-ok";

                                if (outOfStock) {
                                    stockClass = "stock-out";
                                } else if (lowStock) {
                                    stockClass = "stock-low";
                                }
                        %>

                            <tr>
                                <td>
                                    <div class="product-cell">
                                        <% if (!primaryImagePath.trim().isEmpty()) { %>
                                            <img class="product-img"
                                                 src="<%= contextPath %>/product-image?path=<%= safe(primaryImagePath) %>"
                                                 alt="<%= safe(productName) %>">
                                        <% } else { %>
                                            <div class="product-placeholder">🥬</div>
                                        <% } %>

                                        <div>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "Product" : safe(productName) %>
                                            </div>
                                            <div class="small-text">
                                                ID: #<%= productId %><br>
                                                <%= safe(getString(product, "description")) %>
                                            </div>
                                        </div>
                                    </div>
                                </td>

                                <td>
                                    <div class="main-text">
                                        <%= farmerName.trim().isEmpty() ? "Farmer" : safe(farmerName) %>
                                    </div>
                                    <div class="small-text">
                                        Farmer ID: #<%= getInt(product, "farmer_id") %>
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
                                    <span class="<%= stockClass %>">
                                        <%= quantity %> <%= safe(unitType) %>
                                    </span>
                                    <div class="small-text">
                                        Reorder: <%= reorderLevel %> <%= safe(unitType) %>
                                        <% if (outOfStock) { %>
                                            <br>Out of stock
                                        <% } else if (lowStock) { %>
                                            <br>Low stock
                                        <% } else { %>
                                            <br>Available
                                        <% } %>
                                    </div>
                                </td>

                                <td>
                                    <span class="badge <%= badgeClass(status) %>">
                                        <%= statusText(status) %>
                                    </span>
                                </td>

                                <td>
                                    <% if (isFeatured == 1) { %>
                                        <span class="badge badge-purple">FEATURED</span>
                                    <% } else { %>
                                        <span class="badge badge-gray">NORMAL</span>
                                    <% } %>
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

                                        <a class="btn btn-primary"
                                           href="<%= contextPath %>/officer?action=addInspection&productId=<%= productId %>">
                                            Inspect
                                        </a>

                                        <% if (!"ACTIVE".equalsIgnoreCase(status)
                                                && !"APPROVED".equalsIgnoreCase(status)
                                                && !"AVAILABLE".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-primary"
                                               href="<%= contextPath %>/officer?action=approveProduct&productId=<%= productId %>">
                                                Approve
                                            </a>
                                        <% } %>

                                        <% if (!"PENDING".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-orange"
                                               href="<%= contextPath %>/officer?action=pendingProduct&productId=<%= productId %>">
                                                Pending
                                            </a>
                                        <% } %>

                                        <% if (!"REJECTED".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-red"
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

    </div>
</div>

</body>
</html>