<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="java.util.Locale"%>

<%!
    private Object getObjValue(Object obj, String key) {
        if (obj == null || key == null) {
            return "";
        }

        try {
            if (obj instanceof Map) {
                Map map = (Map) obj;

                if (map.containsKey(key)) {
                    return map.get(key);
                }

                String lowerKey = key.toLowerCase();

                if (map.containsKey(lowerKey)) {
                    return map.get(lowerKey);
                }
            }

            String methodName = "get" + key.substring(0, 1).toUpperCase() + key.substring(1);
            Method method = obj.getClass().getMethod(methodName, new Class[]{});

            return method.invoke(obj, new Object[]{});

        } catch (Exception e) {
            return "";
        }
    }

    private Object getAnyValue(Object obj, String[] keys) {
        if (keys == null) {
            return "";
        }

        for (int i = 0; i < keys.length; i++) {
            Object value = getObjValue(obj, keys[i]);

            if (value != null && !value.toString().trim().isEmpty()) {
                return value;
            }
        }

        return "";
    }

    private String text(Object value) {
        if (value == null) {
            return "";
        }

        String s = value.toString();

        s = s.replace("&", "&amp;");
        s = s.replace("<", "&lt;");
        s = s.replace(">", "&gt;");
        s = s.replace("\"", "&quot;");
        s = s.replace("'", "&#x27;");

        return s;
    }


    private String cleanImagePath(Object value) {
        if (value == null || value.toString().trim().isEmpty()) {
            return "";
        }

        String path = value.toString().trim().replace("\\", "/");

        while (path.startsWith("/")) {
            path = path.substring(1);
        }

        return path;
    }

    private String productImageUrl(Object value, String contextPath) {
        String path = cleanImagePath(value);

        if (path == null || path.trim().isEmpty()) {
            return "";
        }

        if (path.startsWith("http://") || path.startsWith("https://")) {
            return path;
        }

        try {
            return contextPath + "/product-image?path=" + URLEncoder.encode(path, "UTF-8");
        } catch (Exception e) {
            return "";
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

    private String moneyFormat(Object value) {
        return String.format(Locale.US, "%,.2f", getDoubleValue(value));
    }

    private String quantityFormat(Object value) {
        return String.format(Locale.US, "%,.2f", getDoubleValue(value));
    }

    private String selected(String value, String selectedValue) {
        if (value == null || selectedValue == null) {
            return "";
        }

        if (value.equalsIgnoreCase(selectedValue)) {
            return "selected";
        }

        return "";
    }

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("ACTIVE".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s)) {
            return "badge-warning";
        }

        if ("OUT_OF_STOCK".equals(s) || "BLOCKED".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }

    private String successMessage(String success) {
        if (success == null) {
            return "";
        }

        if ("created".equalsIgnoreCase(success)) {
            return "Product created successfully.";
        }

        if ("updated".equalsIgnoreCase(success)) {
            return "Product updated successfully.";
        }

        if ("approved".equalsIgnoreCase(success)) {
            return "Product approved successfully.";
        }

        if ("activated".equalsIgnoreCase(success)) {
            return "Product activated successfully.";
        }

        if ("deactivated".equalsIgnoreCase(success)) {
            return "Product blocked successfully.";
        }

        if ("deleted".equalsIgnoreCase(success)) {
            return "Product deleted successfully.";
        }

        return success;
    }

    private String errorMessage(String error) {
        if (error == null) {
            return "";
        }

        if ("failed".equalsIgnoreCase(error)) {
            return "Action failed. Please try again.";
        }

        if ("notfound".equalsIgnoreCase(error)) {
            return "Product not found.";
        }

        if ("required".equalsIgnoreCase(error)) {
            return "Please fill all required fields.";
        }

        return error;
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

    List productList = new ArrayList();

    Object productListObj = request.getAttribute("products");

    if (productListObj == null) {
        productListObj = request.getAttribute("productList");
    }

    if (productListObj != null && productListObj instanceof List) {
        productList.addAll((List) productListObj);
    }

    List categoryList = new ArrayList();

    Object categoryListObj = request.getAttribute("categoriesForDropdown");

    if (categoryListObj == null) {
        categoryListObj = request.getAttribute("categoryListForDropdown");
    }

    if (categoryListObj == null) {
        categoryListObj = request.getAttribute("categoryList");
    }

    if (categoryListObj == null) {
        categoryListObj = request.getAttribute("categories");
    }

    if (categoryListObj != null && categoryListObj instanceof List) {
        categoryList.addAll((List) categoryListObj);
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

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (success == null) {
        success = "";
    }

    if (error == null) {
        error = "";
    }

    int activeCount = 0;
    int pendingCount = 0;
    int blockedCount = 0;
    int outOfStockCount = 0;

    for (int i = 0; i < productList.size(); i++) {
        Object product = productList.get(i);

        String status = text(getAnyValue(product, new String[]{
                "status", "productStatus", "product_status"
        }));

        if (status.trim().isEmpty()) {
            status = "ACTIVE";
        }

        double quantity = getDoubleValue(getAnyValue(product, new String[]{
                "quantity", "stock", "stockQuantity", "stock_quantity"
        }));

        if ("ACTIVE".equalsIgnoreCase(status)) {
            activeCount++;
        } else if ("PENDING".equalsIgnoreCase(status)) {
            pendingCount++;
        } else if ("BLOCKED".equalsIgnoreCase(status)) {
            blockedCount++;
        }

        if ("OUT_OF_STOCK".equalsIgnoreCase(status) || quantity <= 0) {
            outOfStockCount++;
        }
    }

    request.setAttribute("pageTitle", "Manage Products");
    request.setAttribute("pageSubtitle", "View, approve, edit, and manage farmer products");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Products - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(245, 158, 11, 0.10), transparent 26%),
                #f5f7fb;
            color: #111827;
        }

        .page-content {
            padding: 24px;
        }

        .top-panel {
            background: linear-gradient(135deg, #14532d, #16a34a);
            color: #ffffff;
            border-radius: 26px;
            padding: 28px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 18px 38px rgba(6, 95, 70, 0.22);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #dcfce7;
            font-size: 14px;
        }

        .top-stats {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .top-count {
            background: rgba(255, 255, 255, 0.18);
            padding: 14px 20px;
            border-radius: 13px;
            text-align: center;
            min-width: 115px;
        }

        .top-count strong {
            display: block;
            font-size: 26px;
        }

        .top-count span {
            font-size: 12px;
            color: #dcfce7;
        }

        .alert {
            padding: 14px 16px;
            border-radius: 12px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: bold;
        }

        .alert-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .filter-card {
            background: #ffffff;
            border-radius: 24px;
            padding: 22px;
            margin-bottom: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
            border: 1px solid #e5e7eb;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1fr 180px 180px auto auto;
            gap: 12px;
            align-items: center;
        }

        .form-control {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: #16a34a;
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15);
        }

        .btn {
            display: inline-block;
            padding: 11px 15px;
            border-radius: 10px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 13px;
            font-weight: bold;
            transition: 0.25s;
            text-align: center;
            white-space: nowrap;
        }

        .btn-primary {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #15803d;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
        }

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .btn-danger {
            background: #dc2626;
            color: #ffffff;
        }

        .btn-danger:hover {
            background: #b91c1c;
        }

        .btn-sm {
            padding: 7px 10px;
            font-size: 12px;
        }

        .table-card {
            background: #ffffff;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
            border: 1px solid #e5e7eb;
        }

        .table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 18px;
        }

        .table-header h3 {
            margin: 0;
            font-size: 20px;
            color: #14532d;
        }

        .table-header span {
            color: #6b7280;
            font-size: 13px;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1250px;
        }

        .data-table th {
            background: #ecfdf5;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #bbf7d0;
            white-space: nowrap;
        }

        .data-table td {
            padding: 13px;
            border-bottom: 1px solid #e5e7eb;
            font-size: 14px;
            color: #374151;
            vertical-align: middle;
        }

        .data-table tr:hover {
            background: #f9fafb;
        }

        .product-box {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 250px;
        }

        .product-img-wrap {
            width: 64px;
            height: 64px;
            border-radius: 18px;
            overflow: hidden;
            background: #ecfdf5;
            border: 1px solid #bbf7d0;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        .product-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .product-placeholder {
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, #dcfce7, #f0fdf4);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #14532d;
            font-weight: bold;
            font-size: 22px;
        }

        .product-name {
            font-weight: bold;
            color: #111827;
            display: block;
        }

        .product-sub {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
        }

        .description-text {
            max-width: 330px;
            line-height: 1.5;
            color: #4b5563;
        }

        .money {
            font-weight: bold;
            color: #14532d;
        }

        .stock-good {
            color: #166534;
            font-weight: bold;
        }

        .stock-low {
            color: #92400e;
            font-weight: bold;
        }

        .stock-out {
            color: #991b1b;
            font-weight: bold;
        }

        .badge {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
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

        .badge-secondary {
            background: #e5e7eb;
            color: #374151;
        }

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
        }

        .empty-box {
            text-align: center;
            padding: 45px 20px;
            color: #6b7280;
        }

        .empty-box h3 {
            color: #14532d;
            margin-bottom: 8px;
        }

        @media(max-width: 1000px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .table-header {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .table-card {
                padding: 15px;
            }

            .top-stats {
                width: 100%;
            }

            .top-count {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/admin-sidebar.jsp" />

<div class="main">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="page-content products-page-content">

        <div class="top-panel">
            <div>
                <h2>Product Management</h2>
                <p>Manage farmer products and marketplace availability.</p>
            </div>

            <div class="top-stats">
                <div class="top-count">
                    <strong><%= productList.size() %></strong>
                    <span>Total</span>
                </div>

                <div class="top-count">
                    <strong><%= activeCount %></strong>
                    <span>Active</span>
                </div>

                <div class="top-count">
                    <strong><%= pendingCount %></strong>
                    <span>Pending</span>
                </div>

                <div class="top-count">
                    <strong><%= outOfStockCount %></strong>
                    <span>Out Stock</span>
                </div>

                <div class="top-count">
                    <strong><%= blockedCount %></strong>
                    <span>Blocked</span>
                </div>
            </div>
        </div>

        <% if (!success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <%= text(successMessage(success)) %>
            </div>
        <% } %>

        <% if (!error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <%= text(errorMessage(error)) %>
            </div>
        <% } %>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="products">

                <input class="form-control"
                       type="text"
                       name="keyword"
                       value="<%= text(keyword) %>"
                       placeholder="Search product, farmer, category, district, or status">

                <select class="form-control" name="status">
                    <option value="">All Status</option>
                    <option value="PENDING" <%= selected("PENDING", statusFilter) %>>PENDING</option>
                    <option value="ACTIVE" <%= selected("ACTIVE", statusFilter) %>>ACTIVE</option>
                    <option value="OUT_OF_STOCK" <%= selected("OUT_OF_STOCK", statusFilter) %>>OUT_OF_STOCK</option>
                    <option value="BLOCKED" <%= selected("BLOCKED", statusFilter) %>>BLOCKED</option>
                </select>

                <select class="form-control" name="categoryId">
                    <option value="">All Categories</option>

                    <%
                        for (int c = 0; c < categoryList.size(); c++) {
                            Object cat = categoryList.get(c);

                            String catId = text(getAnyValue(cat, new String[]{
                                    "categoryId", "category_id", "id"
                            }));

                            String catName = text(getAnyValue(cat, new String[]{
                                    "categoryName", "category_name", "name"
                            }));

                            if (!catId.trim().isEmpty()) {
                    %>
                                <option value="<%= catId %>" <%= selected(catId, categoryFilter) %>>
                                    <%= catName.trim().isEmpty() ? ("Category " + catId) : catName %>
                                </option>
                    <%
                            }
                        }
                    %>
                </select>

                <button type="submit" class="btn btn-primary">
                    Filter
                </button>

                <a href="<%= contextPath %>/admin?action=products" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Product List</h3>
                    <span>Showing <%= productList.size() %> product records</span>
                </div>

                <a href="<%= contextPath %>/admin?action=addProduct" class="btn btn-primary">
                    Add New Product
                </a>
            </div>

            <% if (productList == null || productList.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Products Found</h3>
                    <p>No product records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Product</th>
                                <th>Category</th>
                                <th>Farmer</th>
                                <th>Price</th>
                                <th>Quantity</th>
                                <th>Unit</th>
                                <th>District</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < productList.size(); i++) {
                                    Object product = productList.get(i);

                                    String productId = text(getAnyValue(product, new String[]{
                                            "productId", "product_id", "id"
                                    }));

                                    String productName = text(getAnyValue(product, new String[]{
                                            "productName", "product_name", "name"
                                    }));

                                    if (productName.trim().isEmpty()) {
                                        productName = "Product";
                                    }

                                    String description = text(getAnyValue(product, new String[]{
                                            "description", "productDescription", "product_description"
                                    }));

                                    Object imagePathObj = getAnyValue(product, new String[]{
                                            "primary_image_path", "mainImage", "image_path", "main_image",
                                            "product_image", "imagePath", "imageUrl", "image_url"
                                    });

                                    String imageSrc = productImageUrl(imagePathObj, contextPath);

                                    String categoryName = text(getAnyValue(product, new String[]{
                                            "categoryName", "category_name"
                                    }));

                                    String categoryId = text(getAnyValue(product, new String[]{
                                            "categoryId", "category_id"
                                    }));

                                    String farmerName = text(getAnyValue(product, new String[]{
                                            "farmerName", "farmer_name", "sellerName", "seller_name"
                                    }));

                                    String farmerId = text(getAnyValue(product, new String[]{
                                            "farmerId", "farmer_id"
                                    }));

                                    Object priceObj = getAnyValue(product, new String[]{
                                            "price", "unitPrice", "unit_price", "sellingPrice", "selling_price"
                                    });

                                    Object quantityObj = getAnyValue(product, new String[]{
                                            "quantity", "stock", "stockQuantity", "stock_quantity"
                                    });

                                    double quantity = getDoubleValue(quantityObj);

                                    double reorderLevel = getDoubleValue(getAnyValue(product, new String[]{
                                            "reorderLevel", "reorder_level"
                                    }));

                                    String unit = text(getAnyValue(product, new String[]{
                                            "unitType", "unit_type", "unit"
                                    }));

                                    if (unit.trim().isEmpty()) {
                                        unit = "KG";
                                    }

                                    String district = text(getAnyValue(product, new String[]{
                                            "district", "city", "location"
                                    }));

                                    String status = text(getAnyValue(product, new String[]{
                                            "status", "productStatus", "product_status"
                                    }));

                                    if (status.trim().isEmpty()) {
                                        status = "ACTIVE";
                                    }

                                    String displayStatus = status;

                                    if (quantity <= 0
                                            && !"PENDING".equalsIgnoreCase(status)
                                            && !"BLOCKED".equalsIgnoreCase(status)) {
                                        displayStatus = "OUT_OF_STOCK";
                                    }

                                    String createdAt = text(getAnyValue(product, new String[]{
                                            "createdAt", "created_at", "createdDate", "created_date"
                                    }));

                                    String stockClass = "stock-good";

                                    if (quantity <= 0) {
                                        stockClass = "stock-out";
                                    } else if (reorderLevel > 0 && quantity <= reorderLevel) {
                                        stockClass = "stock-low";
                                    }

                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <div class="product-box">
                                        <div class="product-img-wrap">
                                            <% if (!imageSrc.trim().isEmpty()) { %>
                                                <img src="<%= text(imageSrc) %>"
                                                     class="product-img"
                                                     alt="<%= productName %>"
                                                     onerror="this.style.display='none'; this.parentNode.innerHTML='<div class=&quot;product-placeholder&quot;><%= productName.substring(0, 1).toUpperCase() %></div>';">
                                            <% } else { %>
                                                <div class="product-placeholder">
                                                    <%= productName.substring(0, 1).toUpperCase() %>
                                                </div>
                                            <% } %>
                                        </div>

                                        <div>
                                            <span class="product-name"><%= productName %></span>
                                            <span class="product-sub">Product ID: <%= productId %></span>

                                            <% if (!description.trim().isEmpty()) { %>
                                                <span class="product-sub description-text"><%= description %></span>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>

                                <td>
                                    <%= categoryName.trim().isEmpty() ? "-" : categoryName %>

                                    <% if (!categoryId.trim().isEmpty()) { %>
                                        <span class="product-sub">Category ID: <%= categoryId %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <%= farmerName.trim().isEmpty() ? "-" : farmerName %>

                                    <% if (!farmerId.trim().isEmpty()) { %>
                                        <span class="product-sub">Farmer ID: <%= farmerId %></span>
                                    <% } %>
                                </td>

                                <td class="money">
                                    Rs. <%= moneyFormat(priceObj) %>
                                </td>

                                <td>
                                    <span class="<%= stockClass %>">
                                        <%= quantityFormat(quantityObj) %>
                                    </span>

                                    <% if (reorderLevel > 0) { %>
                                        <span class="product-sub">Reorder: <%= quantityFormat(reorderLevel) %></span>
                                    <% } %>
                                </td>

                                <td><%= unit %></td>

                                <td><%= district.trim().isEmpty() ? "-" : district %></td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(displayStatus) %>">
                                        <%= displayStatus %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "-" : createdAt %></td>

                                <td>
                                    <div class="actions">

                                        <a class="btn btn-warning btn-sm"
                                           href="<%= contextPath %>/admin?action=editProduct&amp;id=<%= productId %>&amp;productId=<%= productId %>">
                                            Edit
                                        </a>

                                        <% if ("PENDING".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=approveProduct&amp;id=<%= productId %>&amp;productId=<%= productId %>"
                                               onclick="return confirm('Approve this product?');">
                                                Approve
                                            </a>
                                        <% } %>

                                        <% if ("BLOCKED".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=activateProduct&amp;id=<%= productId %>&amp;productId=<%= productId %>"
                                               onclick="return confirm('Activate this product?');">
                                                Activate
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-danger btn-sm"
                                               href="<%= contextPath %>/admin?action=deactivateProduct&amp;id=<%= productId %>&amp;productId=<%= productId %>"
                                               onclick="return confirm('Block this product?');">
                                                Block
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= contextPath %>/admin?action=deleteProduct&amp;id=<%= productId %>&amp;productId=<%= productId %>"
                                           onclick="return confirm('Are you sure you want to delete this product?');">
                                            Delete
                                        </a>

                                    </div>
                                </td>
                            </tr>

                            <% } %>
                        </tbody>
                    </table>
                </div>

            <% } %>

        </div>

    </div>

</div>

</body>
</html>