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

    private boolean blank(Object value) {
        return value == null || value.toString().trim().length() == 0;
    }

    private Object value(Map<String, Object> map, String key1, String key2) {
        if (map == null) {
            return null;
        }

        Object v = map.get(key1);

        if (v == null && key2 != null) {
            v = map.get(key2);
        }

        return v;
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

    private String productImage(Object value, String contextPath) {
        String path = cleanImagePath(value);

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

    private String stars(Object value) {
        int rating = 0;

        if (value instanceof Number) {
            rating = ((Number) value).intValue();
        } else {
            try {
                rating = Integer.parseInt(value.toString());
            } catch (Exception e) {
                rating = 0;
            }
        }

        if (rating < 0) {
            rating = 0;
        }

        if (rating > 5) {
            rating = 5;
        }

        String result = "";

        for (int i = 1; i <= 5; i++) {
            if (i <= rating) {
                result += "★";
            } else {
                result += "☆";
            }
        }

        return result;
    }
%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Object roleObj = session.getAttribute("role");
    String role = roleObj == null ? "" : roleObj.toString();

    if (!"BUYER".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Map<String, Object> product =
            (Map<String, Object>) request.getAttribute("product");

    if (product == null || product.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/marketplace?action=list");
        return;
    }

    List<Map<String, Object>> imageList =
            (List<Map<String, Object>>) request.getAttribute("imageList");

    if (imageList == null) {
        imageList = new ArrayList<Map<String, Object>>();
    }

    List<Map<String, Object>> reviewList =
            (List<Map<String, Object>>) request.getAttribute("reviewList");

    if (reviewList == null) {
        reviewList = new ArrayList<Map<String, Object>>();
    }

    List<Map<String, Object>> relatedProducts =
            (List<Map<String, Object>>) request.getAttribute("relatedProducts");

    if (relatedProducts == null) {
        relatedProducts = new ArrayList<Map<String, Object>>();
    }

    String contextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    int productId = getIntValue(value(product, "product_id", "productId"));
    int farmerId = getIntValue(value(product, "farmer_id", "farmerId"));

    String productName = safe(value(product, "product_name", "productName"));
    String description = safe(product.get("description"));
    String unitType = safe(value(product, "unit_type", "unitType"));
    String categoryName = safe(value(product, "category_name", "categoryName"));
    String farmName = safe(value(product, "farm_name", "farmName"));
    String farmerName = safe(value(product, "farmer_name", "farmerName"));
    String district = safe(product.get("district"));
    String city = safe(product.get("city"));

    double price = getDoubleValue(product.get("price"));
    double quantity = getDoubleValue(product.get("quantity"));
    double averageRating = getDoubleValue(product.get("averageRating"));
    int reviewCount = getIntValue(product.get("reviewCount"));

    Object mainImageObj = null;

    if (!imageList.isEmpty()) {
        mainImageObj = value(imageList.get(0), "image_path", "imagePath");
    }

    if (mainImageObj == null || mainImageObj.toString().trim().isEmpty()) {
        mainImageObj = product.get("primary_image_path");
    }

    if (mainImageObj == null || mainImageObj.toString().trim().isEmpty()) {
        mainImageObj = product.get("mainImage");
    }

    if (mainImageObj == null || mainImageObj.toString().trim().isEmpty()) {
        mainImageObj = product.get("image_path");
    }

    if (mainImageObj == null || mainImageObj.toString().trim().isEmpty()) {
        mainImageObj = product.get("main_image");
    }

    if (mainImageObj == null || mainImageObj.toString().trim().isEmpty()) {
        mainImageObj = product.get("product_image");
    }

    if (mainImageObj == null || mainImageObj.toString().trim().isEmpty()) {
        mainImageObj = product.get("imagePath");
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= productName %> - AgriLink LK</title>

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

        .btn-red {
            background: #c62828;
            color: white;
        }

        .btn-red:hover {
            background: #8e0000;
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

        .details-grid {
            display: grid;
            grid-template-columns: 0.9fr 1.1fr;
            gap: 22px;
            margin-bottom: 24px;
        }

        .panel {
            background: white;
            border-radius: 18px;
            padding: 22px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            margin-bottom: 22px;
        }

        .panel h2 {
            margin: 0 0 16px;
            color: #1b5e20;
            font-size: 22px;
        }

        .image-main {
            width: 100%;
            height: 370px;
            border-radius: 18px;
            background: linear-gradient(135deg, #e8f5e9, #f1f8f4);
            overflow: hidden;
            border: 1px solid #e5e7eb;
        }

        .image-main img {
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
            font-size: 15px;
            background: linear-gradient(135deg, #e8f5e9, #f1f8f4);
        }

        .thumb-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
            margin-top: 12px;
        }

        .thumb {
            height: 82px;
            border-radius: 14px;
            overflow: hidden;
            border: 1px solid #e5e7eb;
            background: #f8fafc;
        }

        .thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .product-title {
            margin: 0 0 10px;
            color: #1b5e20;
            font-size: 30px;
            line-height: 1.25;
        }

        .product-desc {
            color: #4b5563;
            line-height: 1.8;
            font-size: 15px;
            margin-bottom: 18px;
        }

        .price {
            color: #2e7d32;
            font-size: 32px;
            font-weight: bold;
            margin: 12px 0;
        }

        .badge {
            padding: 6px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: bold;
            display: inline-block;
            white-space: nowrap;
        }

        .green {
            background: #e8f5e9;
            color: #1b5e20;
        }

        .yellow {
            background: #fff8e1;
            color: #f57f17;
        }

        .red {
            background: #ffebee;
            color: #c62828;
        }

        .blue {
            background: #e3f2fd;
            color: #01579b;
        }

        .gray {
            background: #f3f4f6;
            color: #374151;
        }

        .meta-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 14px;
            margin: 18px 0;
        }

        .meta-box {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 14px;
            padding: 13px;
        }

        .meta-label {
            color: #6b7280;
            font-size: 12px;
            font-weight: bold;
            margin-bottom: 5px;
        }

        .meta-value {
            color: #111827;
            font-size: 14px;
            font-weight: bold;
            line-height: 1.5;
            word-break: break-word;
        }

        .cart-box {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 18px;
            margin-top: 18px;
        }

        .cart-form {
            display: grid;
            grid-template-columns: 120px 1fr;
            gap: 10px;
            align-items: end;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        input {
            width: 100%;
            padding: 12px;
            border: 1px solid #d1d5db;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            outline: none;
        }

        input:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46,125,50,0.12);
        }

        .rating {
            color: #f59e0b;
            font-size: 22px;
            letter-spacing: 1px;
        }

        .review-card {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
            padding: 16px;
            margin-bottom: 14px;
        }

        .review-top {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: flex-start;
            margin-bottom: 10px;
        }

        .review-name {
            font-weight: bold;
            color: #1b5e20;
            font-size: 15px;
        }

        .review-text {
            color: #374151;
            line-height: 1.6;
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 12px;
            padding: 12px;
            margin-top: 10px;
        }

        .small-text {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.6;
        }

        .related-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
        }

        .related-card {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
            padding: 15px;
            transition: 0.2s;
        }

        .related-card:hover {
            transform: translateY(-2px);
            border-color: #a5d6a7;
            box-shadow: 0 8px 18px rgba(15,23,42,0.08);
        }

        .related-card h3 {
            margin: 0 0 8px;
            color: #1b5e20;
            font-size: 16px;
        }

        .related-price {
            color: #2e7d32;
            font-weight: bold;
            font-size: 18px;
            margin: 8px 0 12px;
        }

        .empty {
            text-align: center;
            padding: 30px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .details-grid {
                grid-template-columns: 1fr;
            }

            .related-grid {
                grid-template-columns: repeat(2, 1fr);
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

            .meta-grid {
                grid-template-columns: 1fr;
            }

            .cart-form {
                grid-template-columns: 1fr;
            }

            .related-grid {
                grid-template-columns: 1fr;
            }

            .thumb-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .image-main {
                height: 260px;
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
                <h1>Product Details 🥬</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. Check product details, farmer information, reviews, and add to cart.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/marketplace?action=list" class="btn btn-primary">
                    Marketplace
                </a>

                <a href="<%= contextPath %>/buyer?action=cart" class="btn btn-outline">
                    My Cart
                </a>
            </div>
        </div>
    </div>

    <% if ("added".equals(success)) { %>
        <div class="success">Product added to cart successfully.</div>
    <% } %>

    <% if ("invalid_product".equals(error)) { %>
        <div class="error">Invalid product selected.</div>
    <% } else if ("out_of_stock".equals(error)) { %>
        <div class="error">This product is currently out of stock.</div>
    <% } else if ("add_failed".equals(error)) { %>
        <div class="error">Failed to add product to cart. Please try again.</div>
    <% } %>

    <div class="details-grid">

        <div class="panel">

            <div class="image-main">
                <% if (blank(mainImageObj)) { %>
                    <div class="no-image-box">No Image</div>
                <% } else { %>
                    <img src="<%= productImage(mainImageObj, contextPath) %>"
                         alt="<%= productName %>"
                         onerror="this.style.display='none'; this.parentNode.innerHTML='<div class=&quot;no-image-box&quot;>No Image</div>';">
                <% } %>
            </div>

            <% if (!imageList.isEmpty()) { %>
                <div class="thumb-grid">
                    <% for (Map<String, Object> img : imageList) {
                        Object thumbImage = value(img, "image_path", "imagePath");
                    %>
                        <div class="thumb">
                            <% if (blank(thumbImage)) { %>
                                <div class="no-image-box">No Image</div>
                            <% } else { %>
                                <img src="<%= productImage(thumbImage, contextPath) %>"
                                     alt="<%= productName %>"
                                     onerror="this.style.display='none'; this.parentNode.innerHTML='<div class=&quot;no-image-box&quot;>No Image</div>';">
                            <% } %>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>

        <div class="panel">

            <h1 class="product-title"><%= productName %></h1>

            <div class="rating">
                <%= stars(Integer.valueOf((int)Math.round(averageRating))) %>
                <span class="small-text">
                    <%= String.format("%.1f", averageRating) %> / 5
                    (<%= reviewCount %> reviews)
                </span>
            </div>

            <div class="price">
                Rs. <%= String.format("%.2f", price) %>
                <span class="small-text">/ <%= unitType.trim().isEmpty() ? "unit" : unitType %></span>
            </div>

            <% if (quantity <= 0) { %>
                <span class="badge red">OUT OF STOCK</span>
            <% } else if (quantity <= 5) { %>
                <span class="badge yellow">LOW STOCK</span>
            <% } else { %>
                <span class="badge green">IN STOCK</span>
            <% } %>

            <p class="product-desc">
                <%= description.trim().isEmpty()
                        ? "Fresh agricultural product available from a verified local farmer."
                        : description %>
            </p>

            <div class="meta-grid">

                <div class="meta-box">
                    <div class="meta-label">Category</div>
                    <div class="meta-value"><%= categoryName %></div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">Available Quantity</div>
                    <div class="meta-value">
                        <%= String.format("%.2f", quantity) %> <%= unitType %>
                    </div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">Farmer</div>
                    <div class="meta-value"><%= farmerName %></div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">Farm</div>
                    <div class="meta-value"><%= farmName %></div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">Location</div>
                    <div class="meta-value"><%= district %>, <%= city %></div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">Farmer ID</div>
                    <div class="meta-value"><%= farmerId %></div>
                </div>

            </div>

            <div class="cart-box">
                <% if (quantity > 0) { %>
                    <form class="cart-form"
                          action="<%= contextPath %>/cart"
                          method="post"
                          onsubmit="return confirm('Add this product to cart?');">

                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="productId" value="<%= productId %>">

                        <div>
                            <label>Quantity</label>
                            <input type="number"
                                   name="quantity"
                                   value="1"
                                   min="1"
                                   max="<%= quantity < 1 ? 1 : (int) quantity %>"
                                   required>
                        </div>

                        <div>
                            <label>&nbsp;</label>
                            <button type="submit" class="btn btn-green" style="width:100%;">
                                Add to Cart
                            </button>
                        </div>

                    </form>
                <% } else { %>
                    <button type="button" class="btn btn-gray" disabled style="width:100%;">
                        Out of Stock
                    </button>
                <% } %>
            </div>

        </div>

    </div>

    <div class="panel">
        <h2>Farmer Information</h2>

        <div class="meta-grid">
            <div class="meta-box">
                <div class="meta-label">Farmer Name</div>
                <div class="meta-value"><%= farmerName %></div>
            </div>

            <div class="meta-box">
                <div class="meta-label">Farm Name</div>
                <div class="meta-value"><%= farmName %></div>
            </div>

            <div class="meta-box">
                <div class="meta-label">District</div>
                <div class="meta-value"><%= district %></div>
            </div>

            <div class="meta-box">
                <div class="meta-label">City</div>
                <div class="meta-value"><%= city %></div>
            </div>

            <div class="meta-box">
                <div class="meta-label">Farm Address</div>
                <div class="meta-value">
                    <%= safe(value(product, "farm_address", "farmAddress")).trim().isEmpty()
                            ? "-"
                            : safe(value(product, "farm_address", "farmAddress")) %>
                </div>
            </div>

            <div class="meta-box">
                <div class="meta-label">Farmer Phone</div>
                <div class="meta-value">
                    <%= safe(value(product, "farmer_phone", "farmerPhone")).trim().isEmpty()
                            ? "-"
                            : safe(value(product, "farmer_phone", "farmerPhone")) %>
                </div>
            </div>
        </div>
    </div>

    <div class="panel">
        <h2>Buyer Reviews</h2>

        <% if (reviewList.isEmpty()) { %>
            <div class="empty">
                No reviews available for this product yet.
            </div>
        <% } else {
            for (Map<String, Object> review : reviewList) {
        %>
            <div class="review-card">
                <div class="review-top">
                    <div>
                        <div class="review-name">
                            <%= safe(value(review, "buyer_name", "buyerName")) %>
                        </div>

                        <div class="small-text">
                            Created At:
                            <%= safe(value(review, "created_at", "createdAt")) %>
                        </div>
                    </div>

                    <div class="rating">
                        <%= stars(review.get("rating")) %>
                    </div>
                </div>

                <div class="review-text">
                    <%= safe(value(review, "review_text", "reviewText")).trim().isEmpty()
                            ? "No review message."
                            : safe(value(review, "review_text", "reviewText")) %>
                </div>
            </div>
        <% } } %>
    </div>

    <div class="panel">
        <h2>Related Products</h2>

        <% if (relatedProducts.isEmpty()) { %>
            <div class="empty">
                No related products found.
            </div>
        <% } else { %>
            <div class="related-grid">
                <% for (Map<String, Object> related : relatedProducts) {
                    int relatedId = getIntValue(value(related, "product_id", "productId"));
                %>
                    <div class="related-card">
                        <h3><%= safe(value(related, "product_name", "productName")) %></h3>

                        <div class="small-text">
                            Category: <%= safe(value(related, "category_name", "categoryName")) %><br>
                            Farmer: <%= safe(value(related, "farmer_name", "farmerName")) %><br>
                            Stock:
                            <%= String.format("%.2f", getDoubleValue(related.get("quantity"))) %>
                            <%= safe(value(related, "unit_type", "unitType")) %>
                        </div>

                        <div class="related-price">
                            Rs. <%= String.format("%.2f", getDoubleValue(related.get("price"))) %>
                        </div>

                        <a href="<%= contextPath %>/marketplace?action=details&amp;productId=<%= relatedId %>"
                           class="btn btn-blue">
                            View
                        </a>
                    </div>
                <% } %>
            </div>
        <% } %>
    </div>

</div>

</body>
</html>