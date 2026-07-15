<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.net.URLEncoder"%>

<%!
    private String safe(Object value) {
        if (value == null) {
            return "";
        }

        return value.toString()
                .replace("&", "&amp;")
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

    private String getImagePath(Map<String, Object> product) {
        if (product == null) {
            return "";
        }

        Object value = product.get("primary_image_path");

        if (value == null || value.toString().trim().isEmpty()) {
            value = product.get("mainImage");
        }

        if (value == null || value.toString().trim().isEmpty()) {
            value = product.get("image_path");
        }

        if (value == null || value.toString().trim().isEmpty()) {
            value = product.get("main_image");
        }

        if (value == null || value.toString().trim().isEmpty()) {
            value = product.get("product_image");
        }

        if (value == null || value.toString().trim().isEmpty()) {
            value = product.get("imagePath");
        }

        if (value == null || value.toString().trim().isEmpty()) {
            return "";
        }

        String path = value.toString().trim().replace("\\", "/");

        while (path.startsWith("/")) {
            path = path.substring(1);
        }

        return path;
    }

    private String productImage(Map<String, Object> product, String contextPath) {
        String path = getImagePath(product);

        if (path == null || path.trim().isEmpty()) {
            return contextPath + "/assets/images/no-product.png";
        }

        if (path.startsWith("http://") || path.startsWith("https://")) {
            return path;
        }

        try {
            return contextPath + "/product-image?path=" + URLEncoder.encode(path, "UTF-8");
        } catch (Exception e) {
            return contextPath + "/assets/images/no-product.png";
        }
    }
%>

<%
    String contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Object marketRoleObj = session.getAttribute("role");
    String marketRole = marketRoleObj == null ? "" : marketRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(marketRole)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    List<Map<String, Object>> productList =
            (List<Map<String, Object>>) request.getAttribute("productList");

    if (productList == null) {
        productList = (List<Map<String, Object>>) request.getAttribute("products");
    }

    if (productList == null) {
        productList = (List<Map<String, Object>>) request.getAttribute("marketplaceProducts");
    }

    if (productList == null) {
        productList = new ArrayList<Map<String, Object>>();
    }

    List<Map<String, Object>> categoryList =
            (List<Map<String, Object>>) request.getAttribute("categoryList");

    if (categoryList == null) {
        categoryList = (List<Map<String, Object>>) request.getAttribute("categories");
    }

    if (categoryList == null) {
        categoryList = new ArrayList<Map<String, Object>>();
    }

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String keyword = request.getParameter("keyword");
    String categoryId = request.getParameter("categoryId");
    String district = request.getParameter("district");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (keyword == null) {
        keyword = "";
    }

    if (categoryId == null) {
        categoryId = "";
    }

    if (district == null) {
        district = "";
    }

    int availableCount = 0;
    int lowStockCount = 0;

    for (Map<String, Object> product : productList) {
        double qty = getDoubleValue(product.get("quantity"));

        if (qty > 0) {
            availableCount++;
        }

        if (qty > 0 && qty <= 5) {
            lowStockCount++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Marketplace - AgriLink LK</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #eef7f0;
            color: #1f2937;
        }

        .main {
            margin-left: 230px;
            padding: 26px;
        }

        .hero {
            background: linear-gradient(135deg, #1b5e20, #2e7d32, #66bb6a);
            border-radius: 22px;
            padding: 26px;
            color: white;
            box-shadow: 0 12px 30px rgba(27, 94, 32, 0.25);
            margin-bottom: 24px;
            position: relative;
            overflow: hidden;
        }

        .hero:after {
            content: "";
            position: absolute;
            right: -70px;
            top: -70px;
            width: 220px;
            height: 220px;
            background: rgba(255,255,255,0.12);
            border-radius: 50%;
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            gap: 20px;
            align-items: center;
        }

        .hero h1 {
            margin: 0;
            font-size: 30px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #e8f5e9;
            line-height: 1.6;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            display: inline-block;
            padding: 10px 14px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 13px;
            border: none;
            cursor: pointer;
            transition: 0.2s;
            font-weight: bold;
            text-align: center;
        }

        .btn-primary {
            background: white;
            color: #1b5e20;
        }

        .btn-primary:hover {
            background: #e8f5e9;
        }

        .btn-outline {
            background: rgba(255,255,255,0.15);
            color: white;
            border: 1px solid rgba(255,255,255,0.35);
        }

        .btn-outline:hover {
            background: rgba(255,255,255,0.25);
        }

        .btn-green {
            background: #2e7d32;
            color: white;
        }

        .btn-green:hover {
            background: #1b5e20;
        }

        .btn-blue {
            background: #0277bd;
            color: white;
        }

        .btn-blue:hover {
            background: #01579b;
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
            grid-template-columns: repeat(3, 1fr);
            gap: 18px;
            margin-bottom: 24px;
        }

        .stat-card {
            background: white;
            border-radius: 18px;
            padding: 18px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            position: relative;
            overflow: hidden;
        }

        .stat-card:before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            height: 5px;
            width: 100%;
            background: #2e7d32;
        }

        .stat-card.warning:before {
            background: #f59e0b;
        }

        .stat-card.blue:before {
            background: #0277bd;
        }

        .stat-title {
            color: #6b7280;
            font-size: 14px;
            font-weight: bold;
        }

        .stat-number {
            margin-top: 12px;
            font-size: 28px;
            font-weight: bold;
            color: #1b5e20;
        }

        .stat-note {
            margin-top: 6px;
            color: #6b7280;
            font-size: 13px;
        }

        .panel {
            background: white;
            border-radius: 18px;
            padding: 22px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: center;
            margin-bottom: 16px;
        }

        .panel h2 {
            margin: 0;
            color: #1b5e20;
            font-size: 22px;
        }

        .filter-card {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            padding: 16px;
            border-radius: 16px;
            margin-bottom: 22px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1.4fr 1fr 1fr auto auto;
            gap: 12px;
            align-items: end;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        input, select {
            width: 100%;
            padding: 11px;
            border: 1px solid #d1d5db;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            outline: none;
        }

        input:focus, select:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46,125,50,0.12);
        }

        .success {
            background: #e8f5e9;
            color: #1b5e20;
            padding: 13px 15px;
            border-radius: 14px;
            margin-bottom: 15px;
            border: 1px solid #c8e6c9;
            font-weight: bold;
        }

        .error {
            background: #ffebee;
            color: #c62828;
            padding: 13px 15px;
            border-radius: 14px;
            margin-bottom: 15px;
            border: 1px solid #ffcdd2;
            font-weight: bold;
        }

        .products-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 18px;
        }

        .product-card {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 8px 20px rgba(15,23,42,0.06);
            transition: 0.2s;
        }

        .product-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 24px rgba(15,23,42,0.10);
            border-color: #a5d6a7;
        }

        .product-image-wrap {
            height: 170px;
            background: linear-gradient(135deg, #e8f5e9, #f1f8f4);
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            position: relative;
        }

        .product-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .no-image-box {
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #2e7d32;
            font-weight: bold;
            font-size: 14px;
            background: linear-gradient(135deg, #e8f5e9, #f1f8f4);
        }

        .product-body {
            padding: 18px;
        }

        .product-title {
            color: #1b5e20;
            margin: 0 0 8px;
            font-size: 19px;
            line-height: 1.3;
        }

        .product-desc {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
            min-height: 38px;
            margin-bottom: 12px;
        }

        .product-meta {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin: 14px 0;
        }

        .meta-box {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 12px;
            padding: 10px;
        }

        .meta-label {
            color: #6b7280;
            font-size: 12px;
            font-weight: bold;
            margin-bottom: 4px;
        }

        .meta-value {
            color: #111827;
            font-size: 13px;
            font-weight: bold;
            word-break: break-word;
        }

        .price-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: center;
            margin-top: 14px;
            padding-top: 14px;
            border-top: 1px solid #e5e7eb;
        }

        .price {
            color: #2e7d32;
            font-size: 21px;
            font-weight: bold;
        }

        .small-text {
            color: #6b7280;
            font-size: 12px;
            font-weight: bold;
        }

        .stock-badge {
            padding: 6px 11px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: bold;
            display: inline-block;
            white-space: nowrap;
        }

        .stock-ok {
            background: #e8f5e9;
            color: #1b5e20;
        }

        .stock-low {
            background: #fff8e1;
            color: #f57f17;
        }

        .stock-out {
            background: #ffebee;
            color: #c62828;
        }

        .action-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
            margin-top: 14px;
        }

        .cart-form {
            margin-top: 12px;
            display: grid;
            grid-template-columns: 90px 1fr;
            gap: 8px;
        }

        .cart-form input {
            padding: 10px;
        }

        .empty {
            text-align: center;
            padding: 40px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        .empty h3 {
            margin: 0 0 8px;
            color: #1b5e20;
            font-size: 22px;
        }

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .products-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }

            .hero-content {
                flex-direction: column;
                align-items: flex-start;
            }

            .hero-actions {
                justify-content: flex-start;
            }
        }

        @media(max-width: 700px) {
            .main {
                margin-left: 0;
                padding: 14px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .products-grid {
                grid-template-columns: 1fr;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .product-meta {
                grid-template-columns: 1fr;
            }

            .action-row {
                grid-template-columns: 1fr;
            }

            .cart-form {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/buyer-buyer-sidebar.jsp" />

<div class="main">

    <div class="hero">
        <div class="hero-content">
            <div>
                <h1>Marketplace 🛒</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. Browse fresh agricultural products directly from local farmers.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/buyer?action=cart" class="btn btn-primary">
                    My Cart
                </a>

                <a href="<%= contextPath %>/buyer?action=dashboard" class="btn btn-outline">
                    Dashboard
                </a>
            </div>
        </div>
    </div>

    <% if ("added".equals(success)) { %>
        <div class="success">Product added to cart successfully.</div>
    <% } else if ("cart_updated".equals(success)) { %>
        <div class="success">Cart updated successfully.</div>
    <% } %>

    <% if ("invalid_product".equals(error)) { %>
        <div class="error">Invalid product selected.</div>
    <% } else if ("out_of_stock".equals(error)) { %>
        <div class="error">This product is currently out of stock.</div>
    <% } else if ("add_failed".equals(error)) { %>
        <div class="error">Failed to add product to cart. Please try again.</div>
    <% } %>

    <div class="stats-grid">

        <div class="stat-card">
            <div class="stat-title">Showing Products</div>
            <div class="stat-number"><%= productList.size() %></div>
            <div class="stat-note">Current marketplace products</div>
        </div>

        <div class="stat-card blue">
            <div class="stat-title">Available Products</div>
            <div class="stat-number"><%= availableCount %></div>
            <div class="stat-note">Products with stock available</div>
        </div>

        <div class="stat-card warning">
            <div class="stat-title">Low Stock</div>
            <div class="stat-number"><%= lowStockCount %></div>
            <div class="stat-note">Products with limited quantity</div>
        </div>

    </div>

    <div class="panel">

        <div class="panel-header">
            <h2>Browse Products</h2>

            <a href="<%= contextPath %>/marketplace?action=list" class="btn btn-gray">
                Refresh
            </a>
        </div>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/marketplace" method="get">

                <input type="hidden" name="action" value="list">

                <div>
                    <label>Search Product</label>
                    <input type="text"
                           name="keyword"
                           value="<%= safe(keyword) %>"
                           placeholder="Search vegetables, fruits, farmer name...">
                </div>

                <div>
                    <label>Category</label>
                    <select name="categoryId">
                        <option value="">All Categories</option>

                        <% for (Map<String, Object> category : categoryList) {
                            String cid = safe(category.get("category_id"));
                        %>
                            <option value="<%= cid %>" <%= cid.equals(categoryId) ? "selected" : "" %>>
                                <%= safe(category.get("category_name")) %>
                            </option>
                        <% } %>
                    </select>
                </div>

                <div>
                    <label>District</label>
                    <input type="text"
                           name="district"
                           value="<%= safe(district) %>"
                           placeholder="Example: Badulla">
                </div>

                <button type="submit" class="btn btn-green">
                    Search
                </button>

                <a href="<%= contextPath %>/marketplace?action=list" class="btn btn-gray">
                    Reset
                </a>

            </form>
        </div>

        <% if (productList.isEmpty()) { %>

            <div class="empty">
                <h3>No products found</h3>
                <p>No marketplace products match your search.</p>
                <a href="<%= contextPath %>/marketplace?action=list" class="btn btn-green">
                    Show All Products
                </a>
            </div>

        <% } else { %>

            <div class="products-grid">

                <% for (Map<String, Object> product : productList) {

                    int productId = getIntValue(product.get("product_id"));
                    double price = getDoubleValue(product.get("price"));
                    double quantity = getDoubleValue(product.get("quantity"));
                    String unitType = safe(product.get("unit_type"));

                    String imagePath = getImagePath(product);
                    String imageUrl = productImage(product, contextPath);

                    String stockClass = "stock-ok";
                    String stockText = "IN STOCK";

                    if (quantity <= 0) {
                        stockClass = "stock-out";
                        stockText = "OUT OF STOCK";
                    } else if (quantity <= 5) {
                        stockClass = "stock-low";
                        stockText = "LOW STOCK";
                    }
                %>

                    <div class="product-card">

                        <div class="product-image-wrap">
                            <% if (imagePath == null || imagePath.trim().isEmpty()) { %>
                                <div class="no-image-box">No Image</div>
                            <% } else { %>
                                <img class="product-image"
                                     src="<%= imageUrl %>"
                                     alt="<%= safe(product.get("product_name")) %>"
                                     onerror="this.style.display='none'; this.parentNode.innerHTML='<div class=&quot;no-image-box&quot;>No Image</div>';">
                            <% } %>
                        </div>

                        <div class="product-body">

                            <h3 class="product-title">
                                <%= safe(product.get("product_name")) %>
                            </h3>

                            <div class="product-desc">
                                <%= safe(product.get("description")).trim().isEmpty()
                                        ? "Fresh agricultural product available from local farmer."
                                        : safe(product.get("description")) %>
                            </div>

                            <span class="stock-badge <%= stockClass %>">
                                <%= stockText %>
                            </span>

                            <div class="product-meta">

                                <div class="meta-box">
                                    <div class="meta-label">Category</div>
                                    <div class="meta-value"><%= safe(product.get("category_name")) %></div>
                                </div>

                                <div class="meta-box">
                                    <div class="meta-label">Stock</div>
                                    <div class="meta-value">
                                        <%= String.format("%.2f", quantity) %> <%= unitType %>
                                    </div>
                                </div>

                                <div class="meta-box">
                                    <div class="meta-label">Farmer</div>
                                    <div class="meta-value"><%= safe(product.get("farmer_name")) %></div>
                                </div>

                                <div class="meta-box">
                                    <div class="meta-label">Location</div>
                                    <div class="meta-value">
                                        <%= safe(product.get("district")) %>, <%= safe(product.get("city")) %>
                                    </div>
                                </div>

                            </div>

                            <div class="price-row">
                                <div class="price">
                                    Rs. <%= String.format("%.2f", price) %>
                                </div>

                                <div class="small-text">
                                    per <%= unitType.trim().isEmpty() ? "unit" : unitType %>
                                </div>
                            </div>

                            <div class="action-row">

                                <a class="btn btn-blue"
                                   href="<%= contextPath %>/marketplace?action=details&productId=<%= productId %>">
                                    View Details
                                </a>

                                <a class="btn btn-gray"
                                   href="<%= contextPath %>/buyer?action=cart">
                                    Cart
                                </a>

                            </div>

                            <% if (quantity > 0) { %>

                                <form class="cart-form"
                                      action="<%= contextPath %>/cart"
                                      method="post"
                                      onsubmit="return confirm('Add this product to cart?');">

                                    <input type="hidden" name="action" value="add">
                                    <input type="hidden" name="productId" value="<%= productId %>">

                                    <input type="number"
                                           name="quantity"
                                           value="1"
                                           min="1"
                                           max="<%= quantity < 1 ? 1 : (int) quantity %>"
                                           required>

                                    <button type="submit" class="btn btn-green">
                                        Add to Cart
                                    </button>

                                </form>

                            <% } else { %>

                                <button type="button"
                                        class="btn btn-gray"
                                        disabled
                                        style="width:100%; margin-top:12px;">
                                    Out of Stock
                                </button>

                            <% } %>

                        </div>

                    </div>

                <% } %>

            </div>

        <% } %>

    </div>

</div>

</body>
</html>