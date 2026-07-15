<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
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

    private String getString(Map<String, Object> row, String key) {
        Object value = row.get(key);
        return value == null ? "" : value.toString();
    }

    private String selected(String currentValue, String optionValue) {
        if (currentValue == null || optionValue == null) {
            return "";
        }

        return currentValue.trim().equalsIgnoreCase(optionValue.trim()) ? "selected" : "";
    }

    private String dateValue(Object value) {
        if (value == null) {
            return "";
        }

        String text = value.toString();

        if (text.length() >= 10) {
            return text.substring(0, 10);
        }

        return text;
    }

    private String statusClass(String status) {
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
            return "badge-gray";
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

    Map<String, Object> product =
            (Map<String, Object>) request.getAttribute("product");

    List<Map<String, Object>> categoryList =
            (List<Map<String, Object>>) request.getAttribute("categoryList");

    if (product == null || product.isEmpty() || categoryList == null) {
        response.sendRedirect(contextPath + "/farmer?action=products");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    int productId = getInt(product, "product_id");
    int categoryId = getInt(product, "category_id");
    String productName = getString(product, "product_name");
    String description = getString(product, "description");
    String unitType = getString(product, "unit_type");
    double price = getDouble(product, "price");
    int quantity = getInt(product, "quantity");
    int reorderLevel = getInt(product, "reorder_level");
    String availableFrom = dateValue(product.get("available_from"));
    String status = getString(product, "status");
    int isFeatured = getInt(product, "is_featured");
    String primaryImagePath = getString(product, "primary_image_path");

    boolean hasImage = primaryImagePath != null && !primaryImagePath.trim().isEmpty();
    boolean lowStock = quantity <= reorderLevel;

    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Edit Product - AgriLink LK</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <style>
        :root {
            --sidebar-width: 270px;
            --primary-green: #16a34a;
            --dark-green: #047857;
            --soft-green: #ecfdf5;
            --page-bg: #f4f7fb;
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
                radial-gradient(circle at bottom right, rgba(14, 165, 233, 0.10), transparent 28%),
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
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(22, 163, 74, 0.92)),
                url("https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=1400&q=80");
            background-size: cover;
            background-position: center;
            box-shadow: 0 18px 40px rgba(6, 95, 70, 0.20);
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
            color: #dcfce7;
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

        .content-card {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid rgba(226, 232, 240, 0.95);
            border-radius: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
        }

        .card-title-icon {
            width: 44px;
            height: 44px;
            flex-shrink: 0;
            border-radius: 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: #dcfce7;
            color: var(--dark-green);
            font-size: 19px;
        }

        .section-title {
            margin: 0;
            font-size: 18px;
            font-weight: 800;
            color: var(--text-dark);
        }

        .section-subtitle {
            margin: 5px 0 0;
            color: var(--text-muted);
            font-size: 12px;
            line-height: 1.5;
        }

        .form-label {
            display: flex;
            align-items: center;
            gap: 7px;
            margin-bottom: 7px;
            color: #334155;
            font-size: 12px;
            font-weight: 800;
        }

        .label-icon {
            width: 24px;
            height: 24px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: var(--soft-green);
            color: var(--dark-green);
            font-size: 12px;
        }

        .required {
            color: #dc2626;
        }

        .form-control,
        .form-select {
            min-height: 46px;
            border-radius: 14px;
            border-color: #d1d5db;
            font-size: 13px;
            color: var(--text-dark);
        }

        textarea.form-control {
            min-height: 125px;
            resize: vertical;
            line-height: 1.55;
        }

        .form-control:focus,
        .form-select:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 0.25rem rgba(34, 197, 94, 0.12);
        }

        .form-text {
            color: var(--text-muted);
            font-size: 11px;
            line-height: 1.45;
        }

        .readonly-box {
            min-height: 46px;
            display: flex;
            align-items: center;
            padding: 11px 13px;
            border: 1px solid #e5e7eb;
            border-radius: 14px;
            background: #f8fafc;
            color: #334155;
            font-size: 13px;
            font-weight: 800;
        }

        .action-divider {
            margin-top: 20px;
            padding-top: 18px;
            border-top: 1px solid #e5e7eb;
        }

        .btn-app {
            min-height: 44px;
            padding: 10px 16px;
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
        }

        .btn-save {
            border: none;
            color: #fff;
            background: linear-gradient(135deg, #16a34a, #22c55e);
            box-shadow: 0 10px 22px rgba(22, 163, 74, 0.24);
        }

        .btn-save:hover {
            color: #fff;
            background: linear-gradient(135deg, #15803d, #16a34a);
        }

        .preview-box {
            padding: 15px;
            border: 1px solid #d1fae5;
            border-radius: 20px;
            background:
                radial-gradient(circle at top right, rgba(34, 197, 94, 0.12), transparent 30%),
                #f0fdf4;
        }

        .preview-title {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            margin-bottom: 12px;
            padding: 6px 10px;
            border-radius: 999px;
            background: #dcfce7;
            color: #166534;
            font-size: 12px;
            font-weight: 800;
        }

        .preview-image {
            width: 100%;
            height: 190px;
            margin-bottom: 12px;
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid #bbf7d0;
            border-radius: 18px;
            background: linear-gradient(135deg, #dcfce7, #bbf7d0);
            color: var(--dark-green);
            font-size: 52px;
        }

        .preview-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .preview-name {
            margin-bottom: 7px;
            color: var(--text-dark);
            font-size: 17px;
            font-weight: 900;
        }

        .preview-meta {
            color: var(--text-muted);
            font-size: 12px;
            line-height: 1.8;
        }

        .preview-meta span:not(.status-badge) {
            color: var(--text-dark);
            font-weight: 800;
        }

        .preview-price {
            margin-top: 10px;
            color: var(--dark-green);
            font-size: 20px;
            font-weight: 900;
        }

        .preview-description {
            margin-top: 10px;
            padding: 10px;
            border: 1px solid #d1fae5;
            border-radius: 14px;
            background: #fff;
            color: #475569;
            font-size: 12px;
            line-height: 1.55;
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

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .info-card {
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            background: #fff;
            box-shadow: 0 10px 22px rgba(15, 23, 42, 0.06);
            transition: 0.22s ease;
        }

        .info-card:hover {
            transform: translateY(-2px);
        }

        .info-icon {
            width: 40px;
            height: 40px;
            flex-shrink: 0;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 14px;
            background: #dcfce7;
            color: var(--dark-green);
            font-size: 18px;
        }

        .info-card.orange .info-icon {
            background: #ffedd5;
            color: #ea580c;
        }

        .info-card.blue .info-icon {
            background: #dbeafe;
            color: #2563eb;
        }

        .info-card h3 {
            margin: 0;
            color: var(--text-dark);
            font-size: 15px;
            font-weight: 800;
        }

        .info-card p {
            margin: 0;
            color: var(--text-muted);
            font-size: 12px;
            line-height: 1.55;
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

            .content-card {
                border-radius: 20px;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .form-actions .btn,
            .form-actions a {
                width: 100%;
            }
        }

        @media (max-width: 479.98px) {
            .page-shell {
                padding-left: 10px;
                padding-right: 10px;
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
                            <i class="bi bi-pencil-square"></i>
                            Edit Product
                        </div>

                        <h1>Edit Product</h1>

                        <p>
                            Welcome, <%= fullName %>. Update product price, stock quantity,
                            reorder level, status, and marketplace details.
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

        <div class="row g-4 align-items-start">

            <div class="col-12 col-xl-8">

                <section class="content-card p-3 p-md-4">

                    <div class="d-flex align-items-center gap-3 mb-4">
                        <div class="card-title-icon">
                            <i class="bi bi-pencil-square"></i>
                        </div>

                        <div>
                            <h2 class="section-title">Update Product Details</h2>
                            <p class="section-subtitle">
                                Product ID: <strong>#<%= productId %></strong>.
                                Update the values and click Save Changes.
                            </p>
                        </div>
                    </div>

                    <% if ("empty".equals(error)) { %>
                        <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                            <i class="bi bi-exclamation-triangle-fill me-2"></i>
                            Please fill all required fields correctly.
                        </div>
                    <% } else if ("update_failed".equals(error)) { %>
                        <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                            <i class="bi bi-x-circle-fill me-2"></i>
                            Product update failed. Please check your details and try again.
                        </div>
                    <% } else if ("product_not_found".equals(error)) { %>
                        <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                            <i class="bi bi-search me-2"></i>
                            Product not found.
                        </div>
                    <% } else if (error != null) { %>
                        <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                            <i class="bi bi-x-circle-fill me-2"></i>
                            Something went wrong. Please try again.
                        </div>
                    <% } %>

                    <% if ("BLOCKED".equalsIgnoreCase(status)) { %>
                        <div class="alert alert-warning border-0 rounded-4 fw-bold small" role="alert">
                            <i class="bi bi-shield-lock-fill me-2"></i>
                            This product is blocked by admin. Changing blocked status should be handled by admin.
                        </div>
                    <% } %>

                    <form action="<%= contextPath %>/farmer"
                          method="post"
                          id="editProductForm">

                        <input type="hidden" name="action" value="updateProduct">
                        <input type="hidden" name="productId" value="<%= productId %>">

                        <div class="row g-3">

                            <div class="col-12 col-md-6">
                                <label for="categoryId" class="form-label">
                                    <span class="label-icon"><i class="bi bi-tags"></i></span>
                                    Category <span class="required">*</span>
                                </label>

                                <select name="categoryId"
                                        id="categoryId"
                                        class="form-select"
                                        required>
                                    <option value="">Select Category</option>

                                    <%
                                        for (Map<String, Object> category : categoryList) {
                                            int catId = getInt(category, "category_id");
                                            String categoryName = getString(category, "category_name");
                                    %>
                                        <option value="<%= catId %>"
                                                <%= catId == categoryId ? "selected" : "" %>>
                                            <%= safe(categoryName) %>
                                        </option>
                                    <%
                                        }
                                    %>
                                </select>

                                <div class="form-text">Choose the correct product category.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="productName" class="form-label">
                                    <span class="label-icon"><i class="bi bi-basket2"></i></span>
                                    Product Name <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="productName"
                                       id="productName"
                                       class="form-control"
                                       value="<%= safe(productName) %>"
                                       maxlength="100"
                                       required>

                                <div class="form-text">Use a clear product name for buyers.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="unitType" class="form-label">
                                    <span class="label-icon"><i class="bi bi-rulers"></i></span>
                                    Unit Type <span class="required">*</span>
                                </label>

                                <select name="unitType"
                                        id="unitType"
                                        class="form-select"
                                        required>
                                    <option value="">Select Unit</option>
                                    <option value="kg" <%= selected(unitType, "kg") %>>kg</option>
                                    <option value="g" <%= selected(unitType, "g") %>>g</option>
                                    <option value="bundle" <%= selected(unitType, "bundle") %>>bundle</option>
                                    <option value="piece" <%= selected(unitType, "piece") %>>piece</option>
                                    <option value="packet" <%= selected(unitType, "packet") %>>packet</option>
                                    <option value="box" <%= selected(unitType, "box") %>>box</option>
                                    <option value="bag" <%= selected(unitType, "bag") %>>bag</option>
                                    <option value="crate" <%= selected(unitType, "crate") %>>crate</option>
                                    <option value="liter" <%= selected(unitType, "liter") %>>liter</option>

                                    <% if (!unitType.trim().isEmpty()
                                            && !"kg".equalsIgnoreCase(unitType)
                                            && !"g".equalsIgnoreCase(unitType)
                                            && !"bundle".equalsIgnoreCase(unitType)
                                            && !"piece".equalsIgnoreCase(unitType)
                                            && !"packet".equalsIgnoreCase(unitType)
                                            && !"box".equalsIgnoreCase(unitType)
                                            && !"bag".equalsIgnoreCase(unitType)
                                            && !"crate".equalsIgnoreCase(unitType)
                                            && !"liter".equalsIgnoreCase(unitType)) { %>
                                        <option value="<%= safe(unitType) %>" selected>
                                            <%= safe(unitType) %>
                                        </option>
                                    <% } %>
                                </select>

                                <div class="form-text">Example: kg, bundle, piece, box.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="price" class="form-label">
                                    <span class="label-icon"><i class="bi bi-cash-coin"></i></span>
                                    Price <span class="required">*</span>
                                </label>

                                <input type="number"
                                       name="price"
                                       id="price"
                                       class="form-control"
                                       value="<%= String.format(java.util.Locale.US, "%.2f", price) %>"
                                       min="1"
                                       step="0.01"
                                       required>

                                <div class="form-text">Enter price per selected unit.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="quantity" class="form-label">
                                    <span class="label-icon"><i class="bi bi-box-seam"></i></span>
                                    Quantity <span class="required">*</span>
                                </label>

                                <input type="number"
                                       name="quantity"
                                       id="quantity"
                                       class="form-control"
                                       value="<%= quantity %>"
                                       min="0"
                                       step="1"
                                       required>

                                <div class="form-text">Available stock quantity.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="reorderLevel" class="form-label">
                                    <span class="label-icon"><i class="bi bi-exclamation-triangle"></i></span>
                                    Reorder Level <span class="required">*</span>
                                </label>

                                <input type="number"
                                       name="reorderLevel"
                                       id="reorderLevel"
                                       class="form-control"
                                       value="<%= reorderLevel %>"
                                       min="0"
                                       step="1"
                                       required>

                                <div class="form-text">Low stock warning level.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="availableFrom" class="form-label">
                                    <span class="label-icon"><i class="bi bi-calendar-event"></i></span>
                                    Available From
                                </label>

                                <input type="date"
                                       name="availableFrom"
                                       id="availableFrom"
                                       class="form-control"
                                       value="<%= safe(availableFrom) %>">

                                <div class="form-text">Optional available date.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="status" class="form-label">
                                    <span class="label-icon"><i class="bi bi-check-circle"></i></span>
                                    Status <span class="required">*</span>
                                </label>

                                <select name="status"
                                        id="status"
                                        class="form-select"
                                        required>
                                    <option value="ACTIVE" <%= selected(status, "ACTIVE") %>>
                                        ACTIVE
                                    </option>

                                    <option value="PENDING" <%= selected(status, "PENDING") %>>
                                        PENDING
                                    </option>

                                    <option value="OUT_OF_STOCK" <%= selected(status, "OUT_OF_STOCK") %>>
                                        OUT OF STOCK
                                    </option>
                                </select>

                                <div class="form-text">Active products can appear in marketplace.</div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label class="form-label">
                                    <span class="label-icon"><i class="bi bi-star"></i></span>
                                    Current Featured Status
                                </label>

                                <div class="readonly-box">
                                    <i class="bi <%= isFeatured == 1 ? "bi-star-fill text-warning" : "bi-star text-secondary" %> me-2"></i>
                                    <%= isFeatured == 1 ? "FEATURED" : "NORMAL" %>
                                </div>

                                <div class="form-text">
                                    Featured status is usually controlled by admin.
                                </div>
                            </div>

                            <div class="col-12 col-md-6">
                                <label class="form-label">
                                    <span class="label-icon"><i class="bi bi-graph-down-arrow"></i></span>
                                    Current Stock Status
                                </label>

                                <div class="readonly-box">
                                    <i class="bi <%= lowStock ? "bi-exclamation-triangle-fill text-warning" : "bi-check-circle-fill text-success" %> me-2"></i>
                                    <%= lowStock ? "LOW STOCK" : "AVAILABLE" %>
                                </div>

                                <div class="form-text">
                                    Low stock is calculated using quantity and reorder level.
                                </div>
                            </div>

                            <div class="col-12">
                                <label for="description" class="form-label">
                                    <span class="label-icon"><i class="bi bi-file-text"></i></span>
                                    Description
                                </label>

                                <textarea name="description"
                                          id="description"
                                          class="form-control"
                                          placeholder="Write product description, quality, harvest details, or special notes..."><%= safe(description) %></textarea>

                                <div class="form-text">
                                    Description is optional, but it helps buyers understand your product better.
                                </div>
                            </div>

                        </div>

                        <div class="action-divider">
                            <div class="form-actions d-flex flex-column flex-sm-row justify-content-end gap-2">

                                <a class="btn btn-secondary btn-app"
                                   href="<%= contextPath %>/farmer?action=products">
                                    <i class="bi bi-x-lg me-1"></i>
                                    Cancel
                                </a>

                                <button type="reset"
                                        class="btn btn-outline-secondary btn-app"
                                        id="resetBtn">
                                    <i class="bi bi-arrow-clockwise me-1"></i>
                                    Reset
                                </button>

                                <button type="submit"
                                        class="btn btn-save btn-app">
                                    <i class="bi bi-floppy me-1"></i>
                                    Save Changes
                                </button>

                            </div>
                        </div>

                    </form>

                </section>

            </div>

            <div class="col-12 col-xl-4">

                <div class="d-flex flex-column gap-3">

                    <section class="content-card p-3 p-md-4">

                        <div class="d-flex align-items-center gap-3 mb-4">
                            <div class="card-title-icon">
                                <i class="bi bi-eye"></i>
                            </div>

                            <div>
                                <h2 class="section-title">Live Preview</h2>
                                <p class="section-subtitle">
                                    Preview updates while editing product details.
                                </p>
                            </div>
                        </div>

                        <div class="preview-box">

                            <div class="preview-title">
                                <i class="bi bi-cart3"></i>
                                Marketplace Product Card
                            </div>

                            <div class="preview-image">
                                <% if (hasImage) { %>
                                    <img src="<%= contextPath %>/product-image?path=<%= safe(primaryImagePath) %>"
                                         alt="<%= safe(productName) %>"
                                         onerror="this.style.display='none'; this.parentNode.innerHTML='🥬';">
                                <% } else { %>
                                    🥬
                                <% } %>
                            </div>

                            <div class="preview-name" id="previewName">
                                <%= safe(productName) %>
                            </div>

                            <div class="preview-meta">
                                Category: <span id="previewCategory">-</span><br>
                                Unit: <span id="previewUnit"><%= safe(unitType) %></span><br>
                                Quantity: <span id="previewQuantity"><%= quantity %></span><br>
                                Status:
                                <span class="status-badge <%= statusClass(status) %>" id="previewStatus">
                                    <%= statusText(status) %>
                                </span>
                            </div>

                            <div class="preview-price">
                                Rs. <span id="previewPrice">
                                    <%= String.format(java.util.Locale.US, "%,.2f", price) %>
                                </span>
                            </div>

                            <div class="preview-description" id="previewDescription">
                                <%= description == null || description.trim().isEmpty()
                                        ? "Product description will appear here."
                                        : safe(description) %>
                            </div>

                        </div>

                    </section>

                    <div class="info-card p-3">
                        <div class="d-flex align-items-center gap-3 mb-2">
                            <div class="info-icon">
                                <i class="bi bi-image"></i>
                            </div>
                            <h3>Product Image</h3>
                        </div>
                        <p>
                            Current product image is shown here. Image replacement can be added as the next feature.
                        </p>
                    </div>

                    <div class="info-card orange p-3">
                        <div class="d-flex align-items-center gap-3 mb-2">
                            <div class="info-icon">
                                <i class="bi bi-exclamation-triangle"></i>
                            </div>
                            <h3>Reorder Level</h3>
                        </div>
                        <p>
                            If quantity becomes equal to or lower than the reorder level,
                            the product will be marked as low stock.
                        </p>
                    </div>

                    <div class="info-card blue p-3">
                        <div class="d-flex align-items-center gap-3 mb-2">
                            <div class="info-icon">
                                <i class="bi bi-check2-circle"></i>
                            </div>
                            <h3>Active Status</h3>
                        </div>
                        <p>
                            Use ACTIVE status when the product is ready to sell
                            in the buyer marketplace.
                        </p>
                    </div>

                </div>

            </div>

        </div>

    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    (function () {
        var productName = document.getElementById("productName");
        var categoryId = document.getElementById("categoryId");
        var unitType = document.getElementById("unitType");
        var price = document.getElementById("price");
        var quantity = document.getElementById("quantity");
        var status = document.getElementById("status");
        var description = document.getElementById("description");
        var resetBtn = document.getElementById("resetBtn");

        var previewName = document.getElementById("previewName");
        var previewCategory = document.getElementById("previewCategory");
        var previewUnit = document.getElementById("previewUnit");
        var previewPrice = document.getElementById("previewPrice");
        var previewQuantity = document.getElementById("previewQuantity");
        var previewStatus = document.getElementById("previewStatus");
        var previewDescription = document.getElementById("previewDescription");

        function selectedText(select) {
            if (!select || select.selectedIndex < 0) {
                return "-";
            }

            var text = select.options[select.selectedIndex].text;

            if (!text || text === "Select Category" || text === "Select Unit") {
                return "-";
            }

            return text.trim();
        }

        function updateStatusBadge(statusText) {
            previewStatus.className = "status-badge";

            if (statusText === "ACTIVE") {
                previewStatus.classList.add("badge-green");
            } else if (statusText === "PENDING") {
                previewStatus.classList.add("badge-orange");
            } else if (statusText === "OUT OF STOCK") {
                previewStatus.classList.add("badge-gray");
            } else {
                previewStatus.classList.add("badge-gray");
            }

            previewStatus.textContent = statusText;
        }

        function updatePreview() {
            previewName.textContent = productName.value.trim() || "Product Name";
            previewCategory.textContent = selectedText(categoryId);
            previewUnit.textContent = selectedText(unitType);
            previewQuantity.textContent = quantity.value.trim() || "0";

            var statusText = selectedText(status);
            updateStatusBadge(statusText);

            var descriptionText = description.value.trim();

            previewDescription.textContent =
                    descriptionText || "Product description will appear here.";

            var priceValue = parseFloat(price.value);

            if (isNaN(priceValue)) {
                priceValue = 0;
            }

            previewPrice.textContent = priceValue.toLocaleString(undefined, {
                minimumFractionDigits: 2,
                maximumFractionDigits: 2
            });
        }

        var fields = [
            productName,
            categoryId,
            unitType,
            price,
            quantity,
            status,
            description
        ];

        for (var i = 0; i < fields.length; i++) {
            if (fields[i]) {
                fields[i].addEventListener("input", updatePreview);
                fields[i].addEventListener("change", updatePreview);
            }
        }

        if (resetBtn) {
            resetBtn.addEventListener("click", function () {
                setTimeout(updatePreview, 50);
            });
        }

        updatePreview();
    })();
</script>

</body>
</html>