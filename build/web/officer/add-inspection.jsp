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

    private int getIntParam(String value) {
        try {
            if (value == null || value.trim().isEmpty()) {
                return 0;
            }

            return Integer.parseInt(value.trim());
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

    private String badgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("ACTIVE".equals(status)
                || "APPROVED".equals(status)
                || "AVAILABLE".equals(status)
                || "PASSED".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)
                || "UNDER_REVIEW".equals(status)) {
            return "badge-orange";
        }

        if ("REJECTED".equals(status)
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

    private String stockStatus(int quantity, int reorderLevel) {
        if (quantity <= 0) {
            return "OUT OF STOCK";
        }

        if (quantity <= reorderLevel) {
            return "LOW STOCK";
        }

        return "AVAILABLE";
    }

    private String stockClass(int quantity, int reorderLevel) {
        if (quantity <= 0) {
            return "stock-out";
        }

        if (quantity <= reorderLevel) {
            return "stock-low";
        }

        return "stock-ok";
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

    if (productList == null) {
        response.sendRedirect(contextPath + "/officer?action=addInspection");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    int selectedProductId = getIntParam(request.getParameter("productId"));

    Map<String, Object> selectedProduct = null;

    for (Map<String, Object> product : productList) {
        int productId = getInt(product, "product_id");

        if (productId == selectedProductId) {
            selectedProduct = product;
            break;
        }
    }

    if (selectedProduct == null && selectedProductId <= 0 && !productList.isEmpty()) {
        selectedProduct = productList.get(0);
        selectedProductId = getInt(selectedProduct, "product_id");
    }

    int totalProducts = productList.size();
    int activeProducts = 0;
    int pendingProducts = 0;
    int lowStockProducts = 0;
    int outOfStockProducts = 0;

    for (Map<String, Object> product : productList) {
        String status = getString(product, "status");
        int quantity = getInt(product, "quantity");
        int reorderLevel = getInt(product, "reorder_level");

        if ("ACTIVE".equalsIgnoreCase(status)
                || "APPROVED".equalsIgnoreCase(status)
                || "AVAILABLE".equalsIgnoreCase(status)) {
            activeProducts++;
        }

        if ("PENDING".equalsIgnoreCase(status)) {
            pendingProducts++;
        }

        if (quantity <= reorderLevel) {
            lowStockProducts++;
        }

        if (quantity <= 0) {
            outOfStockProducts++;
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Inspection - AgriLink LK Officer</title>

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
            padding: 11px 14px;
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
            grid-template-columns: repeat(5, minmax(0, 1fr));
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
            grid-template-columns: 0.8fr 1.2fr;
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

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 7px;
        }

        input,
        select,
        textarea {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 12px 13px;
            outline: none;
            font-size: 14px;
            background: white;
            color: #111827;
            transition: 0.2s ease;
            font-family: Arial, Helvetica, sans-serif;
        }

        textarea {
            min-height: 115px;
            resize: vertical;
            line-height: 1.6;
        }

        input:focus,
        select:focus,
        textarea:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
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

        .help-text {
            color: #6b7280;
            font-size: 12px;
            margin-top: 6px;
            line-height: 1.5;
        }

        .selected-product {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 22px;
            padding: 18px;
        }

        .product-name {
            font-size: 22px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 8px;
        }

        .product-meta {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.7;
            margin-bottom: 14px;
        }

        .info-list {
            margin-top: 12px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 12px 0;
            border-bottom: 1px solid #bbf7d0;
            font-size: 14px;
        }

        .info-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .info-row span:first-child {
            color: #4b5563;
            font-weight: 900;
        }

        .info-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
            word-break: break-word;
        }

        .inspection-guide {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
            margin-top: 18px;
        }

        .guide-title {
            font-size: 15px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 10px;
        }

        .guide-list {
            margin: 0;
            padding-left: 18px;
            color: #4b5563;
            font-size: 13px;
            line-height: 1.8;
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

        .amount {
            color: #047857;
            font-weight: 950;
        }

        .stock-ok {
            color: #047857;
            font-weight: 950;
        }

        .stock-low {
            color: #dc2626;
            font-weight: 950;
        }

        .stock-out {
            color: #991b1b;
            font-weight: 950;
        }

        .actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 8px;
        }

        .product-list-box {
            max-height: 520px;
            overflow-y: auto;
            padding-right: 6px;
        }

        .mini-product {
            display: block;
            text-decoration: none;
            color: #111827;
            background: #ffffff;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 14px;
            margin-bottom: 10px;
            transition: 0.2s ease;
        }

        .mini-product:hover {
            border-color: #bbf7d0;
            background: #f0fdf4;
            transform: translateY(-2px);
        }

        .mini-product.active {
            border-color: #22c55e;
            background: #ecfdf5;
        }

        .mini-title {
            font-size: 14px;
            font-weight: 950;
            margin-bottom: 5px;
        }

        .mini-meta {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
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

            .stats-grid,
            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-group.full {
                grid-column: auto;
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
                    <div class="hero-badge">➕ Add Quality Inspection</div>
                    <h1>Add Inspection</h1>
                    <p>
                        Welcome, <%= fullName %>. Select a farmer product, record the quality result,
                        assign a grade, and add notes or recommended actions.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=qualityInspections">
                        ✅ Inspections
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

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-icon blue">🥬</div>
                <div class="stat-title">Total Products</div>
                <div class="stat-value"><%= totalProducts %></div>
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
                <div class="stat-icon red">⚠️</div>
                <div class="stat-title">Low Stock</div>
                <div class="stat-value"><%= lowStockProducts %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">📭</div>
                <div class="stat-title">Out of Stock</div>
                <div class="stat-value"><%= outOfStockProducts %></div>
            </div>

        </section>

        <% if (success != null) { %>
            <div class="message message-success">
                Inspection saved successfully.
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="message message-error">
                Something went wrong. Please check the details and try again.
            </div>
        <% } %>

        <% if (productList.isEmpty()) { %>

            <section class="panel">
                <div class="empty-state">
                    <div class="empty-icon">🥬</div>
                    <div class="empty-title">No Products Found</div>
                    <div class="empty-text">
                        Products must be added by farmers before adding a quality inspection.
                    </div>
                    <br>
                    <a class="btn btn-primary" href="<%= contextPath %>/officer?action=products">
                        Go to Products
                    </a>
                </div>
            </section>

        <% } else { %>

            <div class="content-grid">

                <aside>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Selected Product</h2>
                                <p class="panel-subtitle">
                                    Product currently selected for inspection.
                                </p>
                            </div>
                        </div>

                        <% if (selectedProduct != null) {
                            int quantity = getInt(selectedProduct, "quantity");
                            int reorderLevel = getInt(selectedProduct, "reorder_level");
                            String selectedStatus = getString(selectedProduct, "status");
                        %>

                            <div class="selected-product">
                                <div class="product-name">
                                    <%= safe(getString(selectedProduct, "product_name")) %>
                                </div>

                                <div class="product-meta">
                                    Farmer:
                                    <strong><%= safe(getString(selectedProduct, "farmer_name")) %></strong>
                                    <br>
                                    Product ID: #<%= getInt(selectedProduct, "product_id") %>
                                </div>

                                <span class="badge <%= badgeClass(selectedStatus) %>">
                                    <%= statusText(selectedStatus) %>
                                </span>

                                <span class="badge <%= quantity <= 0 ? "badge-red" : (quantity <= reorderLevel ? "badge-orange" : "badge-green") %>">
                                    <%= stockStatus(quantity, reorderLevel) %>
                                </span>

                                <div class="info-list">
                                    <div class="info-row">
                                        <span>Price</span>
                                        <span class="amount">
                                            Rs. <%= money(selectedProduct.get("price")) %>
                                        </span>
                                    </div>

                                    <div class="info-row">
                                        <span>Quantity</span>
                                        <span class="<%= stockClass(quantity, reorderLevel) %>">
                                            <%= quantity %> <%= safe(getString(selectedProduct, "unit_type")) %>
                                        </span>
                                    </div>

                                    <div class="info-row">
                                        <span>Category ID</span>
                                        <span>#<%= getInt(selectedProduct, "category_id") %></span>
                                    </div>

                                    <div class="info-row">
                                        <span>Farmer</span>
                                        <span><%= safe(getString(selectedProduct, "farmer_name")) %></span>
                                    </div>
                                </div>
                            </div>

                        <% } %>

                        <div class="inspection-guide">
                            <div class="guide-title">Inspection Guide</div>
                            <ul class="guide-list">
                                <li>Use <strong>PASSED</strong> for fresh and acceptable products.</li>
                                <li>Use <strong>FAILED</strong> for poor quality or damaged products.</li>
                                <li>Use <strong>PENDING</strong> if the product needs re-checking.</li>
                                <li>Use grade A, B, C, or D based on quality level.</li>
                            </ul>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Choose Product</h2>
                                <p class="panel-subtitle">
                                    Click a product to preselect it.
                                </p>
                            </div>
                        </div>

                        <div class="product-list-box">
                            <%
                                for (Map<String, Object> product : productList) {
                                    int productId = getInt(product, "product_id");
                                    int quantity = getInt(product, "quantity");
                                    int reorderLevel = getInt(product, "reorder_level");
                                    String productName = getString(product, "product_name");
                                    String farmerName = getString(product, "farmer_name");
                                    String unitType = getString(product, "unit_type");
                            %>

                                <a class="mini-product <%= productId == selectedProductId ? "active" : "" %>"
                                   href="<%= contextPath %>/officer?action=addInspection&productId=<%= productId %>">
                                    <div class="mini-title">
                                        <%= productName.trim().isEmpty() ? "Product" : safe(productName) %>
                                    </div>

                                    <div class="mini-meta">
                                        Farmer: <%= farmerName.trim().isEmpty() ? "-" : safe(farmerName) %><br>
                                        Stock:
                                        <strong class="<%= stockClass(quantity, reorderLevel) %>">
                                            <%= quantity %> <%= safe(unitType) %>
                                        </strong>
                                    </div>
                                </a>

                            <%
                                }
                            %>
                        </div>
                    </section>

                </aside>

                <main>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Inspection Form</h2>
                                <p class="panel-subtitle">
                                    Add a new quality inspection record.
                                </p>
                            </div>
                        </div>

                        <form action="<%= contextPath %>/officer" method="post">

                            <input type="hidden" name="action" value="saveInspection">

                            <div class="form-grid">

                                <div class="form-group full">
                                    <label>Select Product</label>
                                    <select name="productId" required>
                                        <option value="">-- Select Product --</option>

                                        <%
                                            for (Map<String, Object> product : productList) {
                                                int productId = getInt(product, "product_id");
                                                String productName = getString(product, "product_name");
                                                String farmerName = getString(product, "farmer_name");
                                        %>
                                            <option value="<%= productId %>"
                                                    <%= productId == selectedProductId ? "selected" : "" %>>
                                                #<%= productId %> - <%= safe(productName) %>
                                                <% if (!farmerName.trim().isEmpty()) { %>
                                                    | Farmer: <%= safe(farmerName) %>
                                                <% } %>
                                            </option>
                                        <%
                                            }
                                        %>
                                    </select>
                                    <div class="help-text">
                                        Select the product that you want to inspect.
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label>Inspection Result</label>
                                    <select name="inspectionResult" required>
                                        <option value="PENDING">PENDING</option>
                                        <option value="PASSED">PASSED</option>
                                        <option value="FAILED">FAILED</option>
                                        <option value="REJECTED">REJECTED</option>
                                    </select>
                                </div>

                                <div class="form-group">
                                    <label>Quality Grade</label>
                                    <select name="qualityGrade">
                                        <option value="">No Grade</option>
                                        <option value="A">Grade A - Excellent</option>
                                        <option value="B">Grade B - Good</option>
                                        <option value="C">Grade C - Average</option>
                                        <option value="D">Grade D - Poor</option>
                                    </select>
                                </div>

                                <div class="form-group full">
                                    <label>Inspection Notes</label>
                                    <textarea name="notes"
                                              placeholder="Example: Product is fresh, clean, properly packed, and suitable for marketplace listing."></textarea>
                                </div>

                                <div class="form-group full">
                                    <label>Recommended Action</label>
                                    <textarea name="recommendedAction"
                                              placeholder="Example: Approve for marketplace / Improve packaging / Recheck after 2 days / Reject damaged items."></textarea>
                                </div>

                            </div>

                            <div class="actions">
                                <button type="submit" class="btn btn-primary">
                                    ✅ Save Inspection
                                </button>

                                <a class="btn btn-blue" href="<%= contextPath %>/officer?action=qualityInspections">
                                    View Inspections
                                </a>

                                <a class="btn btn-gray" href="<%= contextPath %>/officer?action=products">
                                    Cancel
                                </a>
                            </div>

                        </form>
                    </section>

                </main>

            </div>

        <% } %>

    </div>
</div>

</body>
</html>