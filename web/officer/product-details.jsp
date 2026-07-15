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
                || "AVAILABLE".equals(status)
                || "PASSED".equals(status)) {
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

    if (!"AGRI_OFFICER".equalsIgnoreCase(role)
            && !"OFFICER".equalsIgnoreCase(role)
            && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Map<String, Object> product =
            (Map<String, Object>) request.getAttribute("product");

    List<Map<String, Object>> imageList =
            (List<Map<String, Object>>) request.getAttribute("imageList");

    List<Map<String, Object>> inspectionList =
            (List<Map<String, Object>>) request.getAttribute("inspectionList");

    if (imageList == null) {
        imageList = new ArrayList<Map<String, Object>>();
    }

    if (inspectionList == null) {
        inspectionList = new ArrayList<Map<String, Object>>();
    }

    boolean productFound = product != null && !product.isEmpty();

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    int productId = productFound ? getInt(product, "product_id") : 0;
    int farmerId = productFound ? getInt(product, "farmer_id") : 0;
    int categoryId = productFound ? getInt(product, "category_id") : 0;

    String productName = productFound ? getString(product, "product_name") : "";
    String description = productFound ? getString(product, "description") : "";
    String categoryName = productFound ? getString(product, "category_name") : "";
    String farmerName = productFound ? getString(product, "farmer_name") : "";
    String unitType = productFound ? getString(product, "unit_type") : "";
    String status = productFound ? getString(product, "status") : "";

    int quantity = productFound ? getInt(product, "quantity") : 0;
    int reorderLevel = productFound ? getInt(product, "reorder_level") : 0;
    int isFeatured = productFound ? getInt(product, "is_featured") : 0;

    double price = productFound ? getDouble(product, "price") : 0.0;
    double stockValue = price * quantity;

    boolean lowStock = quantity <= reorderLevel;
    boolean outOfStock = quantity <= 0;

    int passedInspections = 0;
    int failedInspections = 0;
    int pendingInspections = 0;

    for (Map<String, Object> inspection : inspectionList) {
        String result = getString(inspection, "inspection_result");

        if ("PASSED".equalsIgnoreCase(result)) {
            passedInspections++;
        } else if ("FAILED".equalsIgnoreCase(result) || "REJECTED".equalsIgnoreCase(result)) {
            failedInspections++;
        } else {
            pendingInspections++;
        }
    }

    int passRate = percent(passedInspections, inspectionList.size());

    String mainImagePath = "";

    for (Map<String, Object> image : imageList) {
        int isPrimary = getInt(image, "is_primary");
        int isMain = getInt(image, "is_main");

        if (mainImagePath.trim().isEmpty()) {
            mainImagePath = getString(image, "image_path");
        }

        if (isPrimary == 1 || isMain == 1) {
            mainImagePath = getString(image, "image_path");
            break;
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Product Details - AgriLink LK Officer</title>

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
            max-width: 780px;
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
            font-size: 23px;
            font-weight: 950;
            letter-spacing: -0.6px;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 0.85fr 1.15fr;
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

        .main-image {
            width: 100%;
            height: 360px;
            border-radius: 24px;
            object-fit: cover;
            background: #ecfdf5;
            border: 1px solid #d1fae5;
            box-shadow: 0 16px 35px rgba(15, 23, 42, 0.10);
        }

        .image-placeholder {
            width: 100%;
            height: 360px;
            border-radius: 24px;
            background: linear-gradient(135deg, #dcfce7, #bbf7d0);
            border: 1px solid #d1fae5;
            color: #065f46;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 78px;
            box-shadow: 0 16px 35px rgba(15, 23, 42, 0.10);
        }

        .gallery {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 10px;
            margin-top: 14px;
        }

        .gallery img {
            width: 100%;
            height: 84px;
            object-fit: cover;
            border-radius: 16px;
            border: 1px solid #e5e7eb;
            background: #f9fafb;
        }

        .info-list {
            margin-top: 4px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 13px 0;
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

        .description-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 16px;
            color: #374151;
            font-size: 14px;
            line-height: 1.7;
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
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 16px;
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

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 850px;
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

            .gallery {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .main-image,
            .image-placeholder {
                height: 260px;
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
                    <div class="hero-badge">🥬 Product Details</div>
                    <h1><%= productName.trim().isEmpty() ? "Product Details" : safe(productName) %></h1>
                    <p>
                        Welcome, <%= fullName %>. View product details, farmer information,
                        product images, stock status, and quality inspection history.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=products">
                        ← Back Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=addInspection&productId=<%= productId %>">
                        ➕ Add Inspection
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=dashboard">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </section>

        <% if (!productFound) { %>

            <section class="panel">
                <div class="empty-state">
                    <div class="empty-icon">🥬</div>
                    <div class="empty-title">Product Not Found</div>
                    <div class="empty-text">
                        Please go back to product list and select a valid product.
                    </div>
                    <br>
                    <a class="btn btn-primary" href="<%= contextPath %>/officer?action=products">
                        Back to Products
                    </a>
                </div>
            </section>

        <% } else { %>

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
                    <div class="stat-icon blue">💰</div>
                    <div class="stat-title">Unit Price</div>
                    <div class="stat-value">Rs. <%= money(price) %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon <%= outOfStock || lowStock ? "red" : "" %>">📦</div>
                    <div class="stat-title">Quantity</div>
                    <div class="stat-value"><%= quantity %> <%= safe(unitType) %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon orange">⚠️</div>
                    <div class="stat-title">Reorder Level</div>
                    <div class="stat-value"><%= reorderLevel %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon">💵</div>
                    <div class="stat-title">Stock Value</div>
                    <div class="stat-value">Rs. <%= money(stockValue) %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon">✅</div>
                    <div class="stat-title">Inspections</div>
                    <div class="stat-value"><%= inspectionList.size() %></div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon blue">📷</div>
                    <div class="stat-title">Images</div>
                    <div class="stat-value"><%= imageList.size() %></div>
                </div>

            </section>

            <div class="content-grid">

                <aside>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Product Image</h2>
                                <p class="panel-subtitle">
                                    Main and uploaded product images.
                                </p>
                            </div>
                        </div>

                        <% if (!mainImagePath.trim().isEmpty()) { %>
                            <img class="main-image"
                                 src="<%= contextPath %>/product-image?path=<%= safe(mainImagePath) %>"
                                 alt="<%= safe(productName) %>">
                        <% } else { %>
                            <div class="image-placeholder">🥬</div>
                        <% } %>

                        <% if (!imageList.isEmpty()) { %>
                            <div class="gallery">
                                <%
                                    for (Map<String, Object> image : imageList) {
                                        String path = getString(image, "image_path");

                                        if (!path.trim().isEmpty()) {
                                %>
                                    <img src="<%= contextPath %>/product-image?path=<%= safe(path) %>"
                                         alt="Product image">
                                <%
                                        }
                                    }
                                %>
                            </div>
                        <% } %>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Quick Actions</h2>
                                <p class="panel-subtitle">
                                    Update product review status.
                                </p>
                            </div>
                        </div>

                        <div class="actions">
                            <a class="btn btn-primary"
                               href="<%= contextPath %>/officer?action=approveProduct&productId=<%= productId %>">
                                ✅ Approve
                            </a>

                            <a class="btn btn-orange"
                               href="<%= contextPath %>/officer?action=pendingProduct&productId=<%= productId %>">
                                ⏳ Pending
                            </a>

                            <a class="btn btn-red"
                               href="<%= contextPath %>/officer?action=rejectProduct&productId=<%= productId %>">
                                🚫 Reject
                            </a>

                            <a class="btn btn-blue"
                               href="<%= contextPath %>/officer?action=addInspection&productId=<%= productId %>">
                                ➕ Add Inspection
                            </a>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Inspection Summary</h2>
                                <p class="panel-subtitle">
                                    Product quality inspection result.
                                </p>
                            </div>
                        </div>

                        <div class="progress-box">
                            <div class="progress-label">
                                <span>Pass Rate</span>
                                <span><%= passRate %>%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-fill" style="width:<%= passRate %>%;"></div>
                            </div>
                        </div>

                        <div class="info-list">
                            <div class="info-row">
                                <span>Passed</span>
                                <span><%= passedInspections %></span>
                            </div>

                            <div class="info-row">
                                <span>Failed</span>
                                <span><%= failedInspections %></span>
                            </div>

                            <div class="info-row">
                                <span>Pending</span>
                                <span><%= pendingInspections %></span>
                            </div>
                        </div>
                    </section>

                </aside>

                <main>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Product Information</h2>
                                <p class="panel-subtitle">
                                    Basic product details and marketplace status.
                                </p>
                            </div>

                            <span class="badge <%= badgeClass(status) %>">
                                <%= statusText(status) %>
                            </span>
                        </div>

                        <div class="info-list">
                            <div class="info-row">
                                <span>Product ID</span>
                                <span>#<%= productId %></span>
                            </div>

                            <div class="info-row">
                                <span>Product Name</span>
                                <span><%= safe(productName) %></span>
                            </div>

                            <div class="info-row">
                                <span>Category</span>
                                <span><%= categoryName.trim().isEmpty() ? "-" : safe(categoryName) %></span>
                            </div>

                            <div class="info-row">
                                <span>Category ID</span>
                                <span>#<%= categoryId %></span>
                            </div>

                            <div class="info-row">
                                <span>Farmer</span>
                                <span><%= farmerName.trim().isEmpty() ? "Farmer" : safe(farmerName) %></span>
                            </div>

                            <div class="info-row">
                                <span>Farmer ID</span>
                                <span>#<%= farmerId %></span>
                            </div>

                            <div class="info-row">
                                <span>Unit Type</span>
                                <span><%= unitType.trim().isEmpty() ? "-" : safe(unitType) %></span>
                            </div>

                            <div class="info-row">
                                <span>Price</span>
                                <span class="amount">Rs. <%= money(price) %></span>
                            </div>

                            <div class="info-row">
                                <span>Quantity</span>
                                <span class="<%= outOfStock ? "stock-out" : (lowStock ? "stock-low" : "stock-ok") %>">
                                    <%= quantity %> <%= safe(unitType) %>
                                </span>
                            </div>

                            <div class="info-row">
                                <span>Reorder Level</span>
                                <span><%= reorderLevel %> <%= safe(unitType) %></span>
                            </div>

                            <div class="info-row">
                                <span>Stock Status</span>
                                <span>
                                    <% if (outOfStock) { %>
                                        <span class="badge badge-red">OUT OF STOCK</span>
                                    <% } else if (lowStock) { %>
                                        <span class="badge badge-red">LOW STOCK</span>
                                    <% } else { %>
                                        <span class="badge badge-green">AVAILABLE STOCK</span>
                                    <% } %>
                                </span>
                            </div>

                            <div class="info-row">
                                <span>Featured</span>
                                <span>
                                    <% if (isFeatured == 1) { %>
                                        <span class="badge badge-purple">FEATURED</span>
                                    <% } else { %>
                                        <span class="badge badge-gray">NORMAL</span>
                                    <% } %>
                                </span>
                            </div>

                            <div class="info-row">
                                <span>Available From</span>
                                <span><%= safe(dateText(product.get("available_from"))) %></span>
                            </div>

                            <div class="info-row">
                                <span>Created Date</span>
                                <span><%= safe(dateText(product.get("created_at"))) %></span>
                            </div>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Description</h2>
                                <p class="panel-subtitle">
                                    Farmer provided product description.
                                </p>
                            </div>
                        </div>

                        <div class="description-box">
                            <%= description.trim().isEmpty()
                                    ? "No description available for this product."
                                    : safe(description) %>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Quality Inspection History</h2>
                                <p class="panel-subtitle">
                                    Previous inspection records for this product.
                                </p>
                            </div>

                            <a class="btn btn-blue"
                               href="<%= contextPath %>/officer?action=addInspection&productId=<%= productId %>">
                                Add Inspection
                            </a>
                        </div>

                        <div class="table-wrap">
                            <table>
                                <thead>
                                <tr>
                                    <th>Inspection ID</th>
                                    <th>Result</th>
                                    <th>Grade</th>
                                    <th>Officer</th>
                                    <th>Notes</th>
                                    <th>Recommended Action</th>
                                    <th>Date</th>
                                </tr>
                                </thead>

                                <tbody>
                                <% if (inspectionList.isEmpty()) { %>

                                    <tr>
                                        <td colspan="7">
                                            <div class="empty-state">
                                                <div class="empty-icon">✅</div>
                                                <div class="empty-title">No Inspections Found</div>
                                                <div class="empty-text">
                                                    No quality inspections have been added for this product yet.
                                                </div>
                                            </div>
                                        </td>
                                    </tr>

                                <% } else { %>

                                    <%
                                        for (Map<String, Object> inspection : inspectionList) {
                                            String result = getString(inspection, "inspection_result");
                                            String grade = getString(inspection, "quality_grade");
                                            String officerName = getString(inspection, "officer_name");
                                            String notes = getString(inspection, "notes");
                                            String recommendedAction = getString(inspection, "recommended_action");
                                    %>

                                        <tr>
                                            <td>
                                                <div class="main-text">
                                                    #<%= getInt(inspection, "inspection_id") %>
                                                </div>
                                            </td>

                                            <td>
                                                <span class="badge <%= badgeClass(result) %>">
                                                    <%= statusText(result) %>
                                                </span>
                                            </td>

                                            <td>
                                                <%= grade.trim().isEmpty() ? "-" : safe(grade) %>
                                            </td>

                                            <td>
                                                <%= officerName.trim().isEmpty() ? "-" : safe(officerName) %>
                                            </td>

                                            <td>
                                                <span class="small-text">
                                                    <%= notes.trim().isEmpty() ? "-" : safe(notes) %>
                                                </span>
                                            </td>

                                            <td>
                                                <span class="small-text">
                                                    <%= recommendedAction.trim().isEmpty() ? "-" : safe(recommendedAction) %>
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

                </main>

            </div>

        <% } %>

    </div>
</div>

</body>
</html>