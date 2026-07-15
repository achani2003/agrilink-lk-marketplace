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

    private String badgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("ACTIVE".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("OUT_OF_STOCK".equals(status)) {
            return "badge-red";
        }

        if ("BLOCKED".equals(status)) {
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

    private String stockLevelText(int quantity, int reorderLevel) {
        if (quantity <= 0) {
            return "OUT OF STOCK";
        }

        if (reorderLevel > 0 && quantity <= (reorderLevel / 2)) {
            return "CRITICAL LOW";
        }

        return "LOW STOCK";
    }

    private String stockLevelClass(int quantity, int reorderLevel) {
        if (quantity <= 0) {
            return "stock-danger";
        }

        if (reorderLevel > 0 && quantity <= (reorderLevel / 2)) {
            return "stock-critical";
        }

        return "stock-warning";
    }

    private int stockPercent(int quantity, int reorderLevel) {
        try {
            if (reorderLevel <= 0) {
                return quantity <= 0 ? 0 : 100;
            }

            int percent = (int) Math.round((quantity * 100.0) / reorderLevel);

            if (percent < 0) {
                percent = 0;
            }

            if (percent > 100) {
                percent = 100;
            }

            return percent;
        } catch (Exception e) {
            return 0;
        }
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
                + getString(product, "unit_type") + " "
                + getString(product, "status");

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

    private boolean matchesStockFilter(int quantity, int reorderLevel, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        filter = filter.trim().toUpperCase();

        if ("OUT".equals(filter)) {
            return quantity <= 0;
        }

        if ("CRITICAL".equals(filter)) {
            return quantity > 0 && reorderLevel > 0 && quantity <= (reorderLevel / 2);
        }

        if ("LOW".equals(filter)) {
            return quantity > 0 && quantity <= reorderLevel;
        }

        return true;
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

    List<Map<String, Object>> productList =
            (List<Map<String, Object>>) request.getAttribute("productList");

    if (productList == null) {
        response.sendRedirect(contextPath + "/farmer?action=lowStock");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    String keyword = request.getParameter("keyword");
    String statusFilter = request.getParameter("status");
    String stockFilter = request.getParameter("stockLevel");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (stockFilter == null) {
        stockFilter = "";
    }

    List<Map<String, Object>> filteredProducts = new ArrayList<Map<String, Object>>();

    int outOfStockCount = 0;
    int criticalCount = 0;
    int lowStockCount = 0;
    int activeCount = 0;

    double stockValue = 0.0;

    for (Map<String, Object> product : productList) {
        int quantity = getInt(product, "quantity");
        int reorderLevel = getInt(product, "reorder_level");
        double price = getDouble(product, "price");
        String status = getString(product, "status");

        stockValue += price * quantity;

        if (quantity <= 0) {
            outOfStockCount++;
        } else if (reorderLevel > 0 && quantity <= (reorderLevel / 2)) {
            criticalCount++;
        } else {
            lowStockCount++;
        }

        if ("ACTIVE".equalsIgnoreCase(status)) {
            activeCount++;
        }

        if (matchesKeyword(product, keyword)
                && matchesFilter(status, statusFilter)
                && matchesStockFilter(quantity, reorderLevel, stockFilter)) {
            filteredProducts.add(product);
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Low Stock Products - AgriLink LK</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <style>
        :root {
            --sidebar-width: 270px;
            --primary-green: #16a34a;
            --dark-green: #047857;
            --danger-red: #dc2626;
            --warning-orange: #ea580c;
            --page-bg: #f5f7fb;
            --text-dark: #0f172a;
            --text-muted: #64748b;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.14), transparent 30%),
                radial-gradient(circle at bottom right, rgba(239, 68, 68, 0.08), transparent 28%),
                var(--page-bg);
            color: var(--text-dark);
        }

        .farmer-main-content {
            margin-left: var(--sidebar-width);
            min-height: 100vh;
        }

        .page-shell {
            padding: 24px 32px;
        }

        .hero-section {
            position: relative;
            overflow: hidden;
            border-radius: 28px;
            padding: 30px 34px;
            margin-bottom: 24px;
            color: #fff;
            background:
                radial-gradient(circle at 95% 10%, rgba(255, 255, 255, 0.16), transparent 20%),
                linear-gradient(135deg, rgba(127, 29, 29, 0.92), rgba(22, 163, 74, 0.92));
            box-shadow: 0 18px 40px rgba(127, 29, 29, 0.18);
        }

        .hero-section::after {
            content: "";
            position: absolute;
            width: 260px;
            height: 260px;
            right: -90px;
            top: -90px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.12);
        }

        .hero-content {
            position: relative;
            z-index: 2;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            margin-bottom: 14px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.22);
            font-size: 12px;
            font-weight: 800;
        }

        .hero-section h1 {
            margin: 0;
            font-size: clamp(2rem, 4vw, 2.5rem);
            font-weight: 900;
            letter-spacing: -0.7px;
        }

        .hero-section p {
            max-width: 760px;
            margin: 10px 0 0;
            color: #fee2e2;
            font-size: 14px;
            line-height: 1.6;
        }

        .hero-btn {
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 11px 15px;
            transition: 0.2s ease;
        }

        .hero-btn:hover {
            transform: translateY(-2px);
        }

        .btn-white {
            background: #fff;
            color: #065f46;
            border: none;
        }

        .btn-white:hover {
            background: #f8fafc;
            color: #047857;
        }

        .btn-glass {
            background: rgba(255, 255, 255, 0.13);
            color: #fff;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-glass:hover {
            background: rgba(255, 255, 255, 0.22);
            color: #fff;
        }

        .stat-card {
            height: 100%;
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 18px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.06);
        }

        .stat-icon {
            width: 44px;
            height: 44px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 12px;
            border-radius: 15px;
            background: #fee2e2;
            color: #b91c1c;
            font-size: 20px;
        }

        .stat-icon.orange {
            background: #ffedd5;
            color: #ea580c;
        }

        .stat-icon.green {
            background: #dcfce7;
            color: #166534;
        }

        .stat-icon.blue {
            background: #dbeafe;
            color: #2563eb;
        }

        .stat-title {
            color: var(--text-muted);
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.35px;
        }

        .stat-value {
            margin-top: 5px;
            color: var(--text-dark);
            font-size: 24px;
            font-weight: 900;
            letter-spacing: -0.5px;
        }

        .content-card {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid rgba(226, 232, 240, 0.95);
            border-radius: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
        }

        .section-title {
            margin: 0;
            font-size: 20px;
            font-weight: 800;
            color: var(--text-dark);
        }

        .section-subtitle {
            margin: 5px 0 0;
            color: var(--text-muted);
            font-size: 12px;
            line-height: 1.5;
        }

        .count-pill {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 9px 13px;
            border-radius: 999px;
            background: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
            font-weight: 800;
            font-size: 12px;
        }

        .filter-box {
            padding: 16px;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            background: #f8fafc;
        }

        .form-label {
            margin-bottom: 7px;
            color: #374151;
            font-size: 12px;
            font-weight: 800;
        }

        .form-control,
        .form-select {
            min-height: 44px;
            border-radius: 14px;
            border-color: #d1d5db;
            font-size: 13px;
            color: var(--text-dark);
        }

        .form-control:focus,
        .form-select:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 0.25rem rgba(34, 197, 94, 0.12);
        }

        .btn-app {
            min-height: 44px;
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 10px 15px;
        }

        .btn-search {
            border: none;
            color: #fff;
            background: linear-gradient(135deg, #16a34a, #22c55e);
        }

        .btn-search:hover {
            color: #fff;
            background: linear-gradient(135deg, #15803d, #16a34a);
        }

        .product-card {
            height: 100%;
            overflow: hidden;
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            background: #fff;
            box-shadow: 0 10px 22px rgba(15, 23, 42, 0.05);
            transition: 0.2s ease;
        }

        .product-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.09);
        }

        .product-image {
            position: relative;
            height: 190px;
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #fee2e2, #dcfce7);
            color: #166534;
            font-size: 58px;
        }

        .product-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .stock-label {
            position: absolute;
            top: 12px;
            left: 12px;
            z-index: 2;
            padding: 7px 11px;
            border-radius: 999px;
            color: #fff;
            font-size: 10px;
            font-weight: 900;
        }

        .stock-danger {
            background: #dc2626;
        }

        .stock-critical {
            background: #ea580c;
        }

        .stock-warning {
            background: #d97706;
        }

        .product-body {
            padding: 18px;
        }

        .product-name {
            margin: 0;
            color: var(--text-dark);
            font-size: 17px;
            font-weight: 900;
            line-height: 1.3;
        }

        .category {
            margin-top: 4px;
            color: var(--dark-green);
            font-size: 12px;
            font-weight: 800;
        }

        .price {
            color: var(--dark-green);
            font-size: 17px;
            font-weight: 900;
            white-space: nowrap;
        }

        .description {
            min-height: 68px;
            margin-bottom: 14px;
            padding: 11px;
            border: 1px solid #f1f5f9;
            border-radius: 14px;
            background: #f8fafc;
            color: #475569;
            font-size: 12px;
            line-height: 1.55;
        }

        .stock-box {
            margin-bottom: 14px;
            padding: 13px;
            border: 1px solid #fecaca;
            border-radius: 17px;
            background: #fef2f2;
        }

        .stock-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 9px;
            color: #374151;
            font-size: 12px;
            font-weight: 700;
        }

        .stock-row:last-child {
            margin-bottom: 0;
        }

        .stock-value {
            color: var(--text-dark);
            font-weight: 900;
            text-align: right;
        }

        .stock-progress {
            height: 10px;
            margin-bottom: 12px;
            overflow: hidden;
            border-radius: 999px;
            background: #fee2e2;
        }

        .stock-progress-bar {
            height: 100%;
            border-radius: 999px;
            background: #ef4444;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 5px 9px;
            border-radius: 999px;
            font-size: 10px;
            font-weight: 900;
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

        .empty-state {
            padding: 52px 20px;
            text-align: center;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            background: #fff;
            color: var(--text-muted);
        }

        .empty-icon {
            margin-bottom: 12px;
            font-size: 52px;
        }

        .empty-title {
            margin-bottom: 6px;
            color: var(--text-dark);
            font-size: 19px;
            font-weight: 900;
        }

        .empty-text {
            font-size: 13px;
            line-height: 1.6;
        }

        @media (max-width: 991.98px) {
            .farmer-main-content {
                margin-left: 0;
            }

            .page-shell {
                padding: 18px;
                padding-top: 76px;
            }
        }

        @media (max-width: 767.98px) {
            .page-shell {
                padding: 14px;
                padding-top: 72px;
            }

            .hero-section {
                padding: 24px 20px;
                border-radius: 22px;
            }

            .content-card,
            .product-card {
                border-radius: 20px;
            }

            .hero-actions .btn,
            .filter-actions .btn,
            .product-actions .btn,
            .product-actions a {
                width: 100%;
            }
        }

        @media (max-width: 479.98px) {
            .page-shell {
                padding-left: 10px;
                padding-right: 10px;
            }

            .product-image {
                height: 175px;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/farmer-farmer-sidebar.jsp" />

<div class="farmer-main-content">
    <main class="page-shell">

        <section class="hero-section">
            <div class="hero-content">

                <div class="row align-items-center g-4">
                    <div class="col-12 col-xl">

                        <div class="hero-badge">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            Low Stock Alert
                        </div>

                        <h1>Low Stock Products</h1>

                        <p>
                            Welcome, <%= fullName %>. These products are equal to or below
                            their reorder level. Update quantity before stock finishes.
                        </p>

                    </div>

                    <div class="col-12 col-xl-auto">
                        <div class="hero-actions d-flex flex-column flex-sm-row flex-xl-column flex-xxl-row gap-2">

                            <a class="btn hero-btn btn-white"
                               href="<%= contextPath %>/farmer?action=products">
                                <i class="bi bi-box-seam"></i>
                                My Products
                            </a>

                            <a class="btn hero-btn btn-glass"
                               href="<%= contextPath %>/farmer?action=addProduct">
                                <i class="bi bi-plus-circle"></i>
                                Add Product
                            </a>

                            <a class="btn hero-btn btn-glass"
                               href="<%= contextPath %>/farmer?action=dashboard">
                                <i class="bi bi-house-door"></i>
                                Dashboard
                            </a>

                        </div>
                    </div>
                </div>

            </div>
        </section>

        <section class="mb-4">
            <div class="row g-3">

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                        </div>
                        <div class="stat-title">Low Stock Products</div>
                        <div class="stat-value"><%= productList.size() %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="bi bi-slash-circle-fill"></i>
                        </div>
                        <div class="stat-title">Out of Stock</div>
                        <div class="stat-value"><%= outOfStockCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon orange">
                            <i class="bi bi-fire"></i>
                        </div>
                        <div class="stat-title">Critical Low</div>
                        <div class="stat-value"><%= criticalCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon green">
                            <i class="bi bi-check-circle-fill"></i>
                        </div>
                        <div class="stat-title">Active Low Stock</div>
                        <div class="stat-value"><%= activeCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon blue">
                            <i class="bi bi-cash-stack"></i>
                        </div>
                        <div class="stat-title">Current Stock Value</div>
                        <div class="stat-value fs-5">
                            Rs. <%= String.format(Locale.US, "%,.2f", stockValue) %>
                        </div>
                    </div>
                </div>

            </div>
        </section>

        <section class="content-card p-3 p-md-4">

            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-start gap-3 mb-4">

                <div>
                    <h2 class="section-title">Low Stock List</h2>
                    <p class="section-subtitle">
                        Showing products where quantity is less than or equal to reorder level.
                    </p>
                </div>

                <div class="count-pill align-self-start">
                    <i class="bi bi-search"></i>
                    Showing <%= filteredProducts.size() %> of <%= productList.size() %>
                </div>

            </div>

            <% if ("product_updated".equals(success)) { %>
                <div class="alert alert-success border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Product updated successfully.
                </div>
            <% } else if (success != null) { %>
                <div class="alert alert-success border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Action completed successfully.
                </div>
            <% } %>

            <% if (error != null) { %>
                <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-x-circle-fill me-2"></i>
                    Something went wrong. Please try again.
                </div>
            <% } %>

            <div class="filter-box mb-4">

                <form action="<%= contextPath %>/farmer"
                      method="get"
                      class="row g-3 align-items-end">

                    <input type="hidden" name="action" value="lowStock">

                    <div class="col-12 col-lg-5">
                        <label class="form-label" for="keyword">Search</label>

                        <div class="input-group">
                            <span class="input-group-text bg-white border-end-0 rounded-start-4">
                                <i class="bi bi-search text-secondary"></i>
                            </span>

                            <input type="text"
                                   name="keyword"
                                   id="keyword"
                                   class="form-control border-start-0"
                                   value="<%= safe(keyword) %>"
                                   placeholder="Search product, category, status...">
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-2">
                        <label class="form-label" for="stockLevel">Stock Level</label>

                        <select name="stockLevel"
                                id="stockLevel"
                                class="form-select">
                            <option value="">All Low Stock</option>

                            <option value="OUT"
                                    <%= "OUT".equalsIgnoreCase(stockFilter) ? "selected" : "" %>>
                                OUT OF STOCK
                            </option>

                            <option value="CRITICAL"
                                    <%= "CRITICAL".equalsIgnoreCase(stockFilter) ? "selected" : "" %>>
                                CRITICAL LOW
                            </option>

                            <option value="LOW"
                                    <%= "LOW".equalsIgnoreCase(stockFilter) ? "selected" : "" %>>
                                LOW STOCK
                            </option>
                        </select>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-2">
                        <label class="form-label" for="status">Status</label>

                        <select name="status"
                                id="status"
                                class="form-select">
                            <option value="">All Status</option>

                            <option value="ACTIVE"
                                    <%= "ACTIVE".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                ACTIVE
                            </option>

                            <option value="PENDING"
                                    <%= "PENDING".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                PENDING
                            </option>

                            <option value="OUT_OF_STOCK"
                                    <%= "OUT_OF_STOCK".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                OUT OF STOCK
                            </option>
                        </select>
                    </div>

                    <div class="col-12 col-lg-3">
                        <div class="filter-actions d-flex flex-column flex-sm-row gap-2">
                            <button type="submit"
                                    class="btn btn-search btn-app flex-fill">
                                <i class="bi bi-search me-1"></i>
                                Search
                            </button>

                            <a href="<%= contextPath %>/farmer?action=lowStock"
                               class="btn btn-outline-secondary btn-app flex-fill">
                                <i class="bi bi-arrow-clockwise me-1"></i>
                                Reset
                            </a>
                        </div>
                    </div>

                </form>

            </div>

            <% if (filteredProducts.isEmpty()) { %>

                <div class="empty-state">
                    <div class="empty-icon">✅</div>

                    <div class="empty-title">
                        No Low Stock Products Found
                    </div>

                    <div class="empty-text">
                        Great. No products match the selected low stock filter.
                    </div>
                </div>

            <% } else { %>

                <div class="row g-4">

                    <%
                        for (Map<String, Object> product : filteredProducts) {
                            int productId = getInt(product, "product_id");
                            String productName = getString(product, "product_name");
                            String description = getString(product, "description");
                            String categoryName = getString(product, "category_name");
                            String unitType = getString(product, "unit_type");
                            String status = getString(product, "status");
                            String imagePath = getString(product, "primary_image_path");

                            double price = getDouble(product, "price");
                            int quantity = getInt(product, "quantity");
                            int reorderLevel = getInt(product, "reorder_level");

                            int percent = stockPercent(quantity, reorderLevel);
                            String levelText = stockLevelText(quantity, reorderLevel);
                            String levelClass = stockLevelClass(quantity, reorderLevel);
                            boolean hasImage = imagePath != null && !imagePath.trim().isEmpty();
                    %>

                        <div class="col-12 col-md-6 col-xxl-4">

                            <article class="product-card">

                                <div class="product-image">

                                    <span class="stock-label <%= levelClass %>">
                                        <%= safe(levelText) %>
                                    </span>

                                    <% if (hasImage) { %>
                                        <img src="<%= contextPath %>/product-image?path=<%= safe(imagePath) %>"
                                             alt="<%= safe(productName) %>"
                                             onerror="this.style.display='none'; this.parentNode.innerHTML=this.parentNode.innerHTML + '🥬';">
                                    <% } else { %>
                                        🥬
                                    <% } %>

                                </div>

                                <div class="product-body">

                                    <div class="d-flex justify-content-between align-items-start gap-3 mb-3">

                                        <div>
                                            <h3 class="product-name">
                                                <%= productName.trim().isEmpty()
                                                        ? "Product"
                                                        : safe(productName) %>
                                            </h3>

                                            <div class="category">
                                                <%= categoryName.trim().isEmpty()
                                                        ? "Uncategorized"
                                                        : safe(categoryName) %>
                                            </div>
                                        </div>

                                        <div class="price">
                                            Rs. <%= money(price) %>
                                        </div>

                                    </div>

                                    <div class="description">
                                        <%= description.trim().isEmpty()
                                                ? "No description available."
                                                : safe(description) %>
                                    </div>

                                    <div class="stock-box">

                                        <div class="stock-row">
                                            <span>Current Quantity</span>
                                            <span class="stock-value">
                                                <%= quantity %> <%= safe(unitType) %>
                                            </span>
                                        </div>

                                        <div class="stock-row">
                                            <span>Reorder Level</span>
                                            <span class="stock-value">
                                                <%= reorderLevel %> <%= safe(unitType) %>
                                            </span>
                                        </div>

                                        <div class="stock-progress">
                                            <div class="stock-progress-bar"
                                                 style="width:<%= percent %>%;"></div>
                                        </div>

                                        <div class="stock-row">
                                            <span>Stock Percentage</span>
                                            <span class="stock-value"><%= percent %>%</span>
                                        </div>

                                        <div class="stock-row align-items-center">
                                            <span>Status</span>

                                            <span class="status-badge <%= badgeClass(status) %>">
                                                <%= statusText(status) %>
                                            </span>
                                        </div>

                                    </div>

                                    <div class="product-actions d-flex flex-column flex-sm-row gap-2">

                                        <a class="btn btn-primary btn-app flex-fill"
                                           href="<%= contextPath %>/farmer?action=editProduct&productId=<%= productId %>">
                                            <i class="bi bi-pencil-square me-1"></i>
                                            Edit Stock
                                        </a>

                                        <% if (!"OUT_OF_STOCK".equalsIgnoreCase(status)) { %>

                                            <a class="btn btn-danger btn-app flex-fill"
                                               href="<%= contextPath %>/farmer?action=outOfStockProduct&productId=<%= productId %>"
                                               onclick="return confirm('Mark this product as OUT OF STOCK?');">
                                                <i class="bi bi-slash-circle me-1"></i>
                                                Mark Out
                                            </a>

                                        <% } %>

                                    </div>

                                </div>

                            </article>

                        </div>

                    <%
                        }
                    %>

                </div>

            <% } %>

        </section>

    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>