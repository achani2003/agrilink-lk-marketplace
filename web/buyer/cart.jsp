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

    private Object value3(Map<String, Object> map,
                          String key1,
                          String key2,
                          String key3) {

        Object v = value(map, key1, key2);

        if (v == null && map != null) {
            v = map.get(key3);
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

    private Object getProductImageValue(Map<String, Object> item) {

        if (item == null) {
            return null;
        }

        String[] imageKeys = {
            "primary_image_path",
            "primaryImagePath",
            "mainImage",
            "main_image",
            "image_path",
            "imagePath",
            "product_image",
            "productImage"
        };

        for (String key : imageKeys) {

            Object imageValue = item.get(key);

            if (imageValue != null
                    && !imageValue.toString().trim().isEmpty()) {

                return imageValue;
            }
        }

        return null;
    }

    private String productImage(Object value, String contextPath) {

        if (value == null || value.toString().trim().isEmpty()) {
            return contextPath + "/assets/images/no-product.png";
        }

        String path = value.toString()
                .trim()
                .replace("\\", "/");

        while (path.startsWith("/")) {
            path = path.substring(1);
        }

        if (path.startsWith("http://")
                || path.startsWith("https://")) {

            return path;
        }

        try {
            return contextPath
                    + "/product-image?path="
                    + URLEncoder.encode(path, "UTF-8");

        } catch (Exception e) {

            return contextPath + "/assets/images/no-product.png";
        }
    }
%>

<%
    if (session.getAttribute("loggedUser") == null) {

        response.sendRedirect(
                request.getContextPath() + "/login"
        );

        return;
    }

    Object cartRoleObj = session.getAttribute("role");

    String cartRole = cartRoleObj == null
            ? ""
            : cartRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(cartRole)) {

        response.sendRedirect(
                request.getContextPath() + "/login"
        );

        return;
    }

    String contextPath = request.getContextPath();

    List<Map<String, Object>> cartItemList =
            (List<Map<String, Object>>)
            request.getAttribute("cartItemList");

    if (cartItemList == null) {

        cartItemList =
                (List<Map<String, Object>>)
                request.getAttribute("cartItems");
    }

    if (cartItemList == null) {

        cartItemList =
                (List<Map<String, Object>>)
                request.getAttribute("itemList");
    }

    if (cartItemList == null) {

        cartItemList =
                new ArrayList<Map<String, Object>>();
    }

    String fullName =
            session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String success =
            request.getParameter("success");

    String error =
            request.getParameter("error");

    double subTotal =
            getDoubleValue(
                    request.getAttribute("subTotal")
            );

    if (subTotal <= 0) {

        subTotal =
                getDoubleValue(
                        request.getAttribute("subtotal")
                );
    }

    if (subTotal <= 0) {

        subTotal =
                getDoubleValue(
                        request.getAttribute("cartTotal")
                );
    }

    if (subTotal <= 0) {

        for (Map<String, Object> itemTotalRow : cartItemList) {

            double qty =
                    getDoubleValue(
                            value(
                                    itemTotalRow,
                                    "quantity",
                                    "cartQuantity"
                            )
                    );

            double price =
                    getDoubleValue(
                            value3(
                                    itemTotalRow,
                                    "price",
                                    "unit_price",
                                    "unitPrice"
                            )
                    );

            double rowTotal =
                    getDoubleValue(
                            value3(
                                    itemTotalRow,
                                    "total_price",
                                    "totalPrice",
                                    "lineTotal"
                            )
                    );

            if (rowTotal > 0) {

                subTotal += rowTotal;

            } else {

                subTotal += qty * price;
            }
        }
    }

    double deliveryFee =
            getDoubleValue(
                    request.getAttribute("deliveryFee")
            );

    double discount =
            getDoubleValue(
                    request.getAttribute("discount")
            );

    if (deliveryFee <= 0 && subTotal > 0) {

        deliveryFee = 250.00;
    }

    double grandTotal =
            getDoubleValue(
                    request.getAttribute("grandTotal")
            );

    if (grandTotal <= 0) {

        grandTotal =
                subTotal
                + deliveryFee
                - discount;
    }

    int totalItems = 0;

    for (Map<String, Object> countRow : cartItemList) {

        totalItems +=
                getIntValue(
                        value(
                                countRow,
                                "quantity",
                                "cartQuantity"
                        )
                );
    }
%>

<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">

    <title>My Cart - AgriLink LK</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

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
            background:
                linear-gradient(
                    135deg,
                    #1b5e20,
                    #2e7d32,
                    #66bb6a
                );

            border-radius: 22px;
            padding: 26px;
            color: white;

            box-shadow:
                0 12px 30px
                rgba(27, 94, 32, 0.25);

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

            background:
                rgba(255,255,255,0.12);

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
            background:
                rgba(255,255,255,0.15);

            color: white;

            border:
                1px solid
                rgba(255,255,255,0.35);
        }

        .btn-outline:hover {
            background:
                rgba(255,255,255,0.25);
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

        .btn-red {
            background: #c62828;
            color: white;
        }

        .btn-red:hover {
            background: #8e0000;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
        }

        .success {
            background: #e8f5e9;

            color: #1b5e20;

            padding: 13px 15px;

            border-radius: 14px;

            margin-bottom: 15px;

            border:
                1px solid #c8e6c9;

            font-weight: bold;
        }

        .error {
            background: #ffebee;

            color: #c62828;

            padding: 13px 15px;

            border-radius: 14px;

            margin-bottom: 15px;

            border:
                1px solid #ffcdd2;

            font-weight: bold;
        }

        .stats-grid {
            display: grid;

            grid-template-columns:
                repeat(3, 1fr);

            gap: 18px;

            margin-bottom: 24px;
        }

        .stat-card {
            background: white;

            border-radius: 18px;

            padding: 18px;

            box-shadow:
                0 8px 20px
                rgba(15, 23, 42, 0.07);

            border:
                1px solid #e5e7eb;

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

        .stat-card.blue:before {
            background: #0277bd;
        }

        .stat-card.orange:before {
            background: #ef6c00;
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

        .content-grid {
            display: grid;

            grid-template-columns:
                1.25fr 0.75fr;

            gap: 22px;

            align-items: start;
        }

        .panel {
            background: white;

            border-radius: 18px;

            padding: 22px;

            box-shadow:
                0 8px 20px
                rgba(15, 23, 42, 0.07);

            border:
                1px solid #e5e7eb;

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

        .cart-list {
            display: grid;

            gap: 16px;
        }

        .cart-item {
            display: grid;

            grid-template-columns:
                120px 1fr;

            gap: 16px;

            background: #f8fafc;

            border:
                1px solid #e5e7eb;

            border-radius: 18px;

            padding: 16px;

            transition: 0.2s;
        }

        .cart-item:hover {
            transform:
                translateY(-2px);

            box-shadow:
                0 8px 18px
                rgba(15,23,42,0.08);

            border-color: #a5d6a7;
        }

        .product-img {
            width: 120px;

            height: 115px;

            border-radius: 16px;

            overflow: hidden;

            background:
                linear-gradient(
                    135deg,
                    #e8f5e9,
                    #f1f8f4
                );

            border:
                1px solid #e5e7eb;

            display: flex;

            align-items: center;

            justify-content: center;
        }

        .product-img img {
            width: 100%;

            height: 100%;

            object-fit: cover;

            display: block;
        }

        .item-top {
            display: flex;

            justify-content: space-between;

            gap: 12px;

            align-items: flex-start;

            margin-bottom: 8px;
        }

        .item-title {
            color: #1b5e20;

            font-size: 19px;

            font-weight: bold;

            margin-bottom: 5px;
        }

        .item-meta {
            color: #6b7280;

            font-size: 13px;

            line-height: 1.6;
        }

        .price {
            color: #2e7d32;

            font-size: 18px;

            font-weight: bold;

            white-space: nowrap;
        }

        .item-actions {
            display: flex;

            gap: 8px;

            flex-wrap: wrap;

            margin-top: 14px;

            align-items: end;
        }

        .qty-form {
            display: flex;

            gap: 8px;

            align-items: end;

            flex-wrap: wrap;

            margin: 0;
        }

        .inline-form {
            display: inline-block;

            margin: 0;
        }

        label {
            display: block;

            font-size: 12px;

            color: #374151;

            font-weight: bold;

            margin-bottom: 5px;
        }

        input {
            width: 95px;

            padding: 10px;

            border:
                1px solid #d1d5db;

            border-radius: 12px;

            font-size: 14px;

            background: white;

            outline: none;
        }

        input:focus {
            border-color: #2e7d32;

            box-shadow:
                0 0 0 3px
                rgba(46,125,50,0.12);
        }

        .summary-box {
            background: #f8fafc;

            border-radius: 16px;

            padding: 18px;

            border:
                1px solid #e5e7eb;
        }

        .total-row {
            display: flex;

            justify-content: space-between;

            gap: 12px;

            padding: 10px 0;

            border-bottom:
                1px solid #e5e7eb;

            color: #4b5563;

            font-size: 14px;
        }

        .total-row:last-child {
            border-bottom: none;
        }

        .grand-row {
            font-size: 20px;

            font-weight: bold;

            color: #1b5e20;
        }

        .checkout-actions {
            display: grid;

            gap: 10px;

            margin-top: 16px;
        }

        .empty {
            text-align: center;

            padding: 40px;

            color: #6b7280;

            background: #f8fafc;

            border-radius: 15px;

            border:
                1px dashed #d1d5db;
        }

        .empty h3 {
            margin: 0 0 8px;

            color: #1b5e20;

            font-size: 22px;
        }

        .note-box {
            background: #f8fafc;

            border-left:
                5px solid #2e7d32;

            padding: 16px;

            border-radius: 14px;

            margin-top: 18px;
        }

        .note-box h3 {
            margin: 0 0 8px;

            color: #1b5e20;
        }

        .note-box ul {
            margin: 0;

            padding-left: 18px;

            color: #4b5563;

            line-height: 1.8;

            font-size: 14px;
        }

        @media(max-width: 1100px) {

            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .content-grid {
                grid-template-columns: 1fr;
            }

            .stats-grid {
                grid-template-columns:
                    repeat(2, 1fr);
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

            .cart-item {
                grid-template-columns: 1fr;
            }

            .product-img {
                width: 100%;
                height: 190px;
            }

            .item-top {
                flex-direction: column;
            }

            .item-actions {
                flex-direction: column;
                align-items: stretch;
            }

            .qty-form {
                flex-direction: column;
                align-items: stretch;
            }

            input {
                width: 100%;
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

                <h1>My Cart 🧺</h1>

                <p>
                    Welcome, <%= safe(fullName) %>.
                    Review your selected products before checkout.
                </p>

            </div>

            <div class="hero-actions">

                <a href="<%= contextPath %>/marketplace?action=list"
                   class="btn btn-primary">
                    Continue Shopping
                </a>

                <a href="<%= contextPath %>/buyer?action=dashboard"
                   class="btn btn-outline">
                    Dashboard
                </a>

            </div>

        </div>

    </div>

    <%
        if ("added".equals(success)) {
    %>

        <div class="success">
            Product added to cart successfully.
        </div>

    <%
        } else if ("updated".equals(success)) {
    %>

        <div class="success">
            Cart quantity updated successfully.
        </div>

    <%
        } else if ("removed".equals(success)) {
    %>

        <div class="success">
            Product removed from cart successfully.
        </div>

    <%
        } else if ("cleared".equals(success)) {
    %>

        <div class="success">
            Cart cleared successfully.
        </div>

    <%
        }

        if ("invalid_product".equals(error)) {
    %>

        <div class="error">
            Invalid product selected.
        </div>

    <%
        } else if ("out_of_stock".equals(error)) {
    %>

        <div class="error">
            This product is out of stock.
        </div>

    <%
        } else if ("quantity_high".equals(error)) {
    %>

        <div class="error">
            Requested quantity is higher than available stock.
        </div>

    <%
        } else if ("cart_empty".equals(error)) {
    %>

        <div class="error">
            Your cart is empty. Add products before checkout.
        </div>

    <%
        } else if ("failed".equals(error)) {
    %>

        <div class="error">
            Action failed. Please try again.
        </div>

    <%
        }
    %>

    <div class="stats-grid">

        <div class="stat-card">

            <div class="stat-title">
                Cart Products
            </div>

            <div class="stat-number">
                <%= cartItemList.size() %>
            </div>

            <div class="stat-note">
                Different products in cart
            </div>

        </div>

        <div class="stat-card blue">

            <div class="stat-title">
                Total Quantity
            </div>

            <div class="stat-number">
                <%= totalItems %>
            </div>

            <div class="stat-note">
                Total selected quantity
            </div>

        </div>

        <div class="stat-card orange">

            <div class="stat-title">
                Grand Total
            </div>

            <div class="stat-number">
                Rs. <%= String.format("%.2f", grandTotal) %>
            </div>

            <div class="stat-note">
                Estimated final amount
            </div>

        </div>

    </div>

    <div class="content-grid">

        <div class="panel">

            <div class="panel-header">

                <h2>Cart Items</h2>

                <a href="<%= contextPath %>/cart?action=view"
                   class="btn btn-gray">
                    Refresh
                </a>

            </div>

            <%
                if (cartItemList.isEmpty()) {
            %>

                <div class="empty">

                    <h3>Your cart is empty</h3>

                    <p>
                        Add fresh products from marketplace before checkout.
                    </p>

                    <a href="<%= contextPath %>/marketplace?action=list"
                       class="btn btn-green">
                        Go to Marketplace
                    </a>

                </div>

            <%
                } else {
            %>

                <div class="cart-list">

                    <%
                        for (Map<String, Object> item : cartItemList) {

                            int cartItemId =
                                    getIntValue(
                                            value(
                                                    item,
                                                    "cart_item_id",
                                                    "cartItemId"
                                            )
                                    );

                            int productId =
                                    getIntValue(
                                            value(
                                                    item,
                                                    "product_id",
                                                    "productId"
                                            )
                                    );

                            double itemQty =
                                    getDoubleValue(
                                            value(
                                                    item,
                                                    "quantity",
                                                    "cartQuantity"
                                            )
                                    );

                            double price =
                                    getDoubleValue(
                                            value3(
                                                    item,
                                                    "price",
                                                    "unit_price",
                                                    "unitPrice"
                                            )
                                    );

                            double availableQty =
                                    getDoubleValue(
                                            value3(
                                                    item,
                                                    "available_quantity",
                                                    "availableQuantity",
                                                    "stockQuantity"
                                            )
                                    );

                            if (availableQty <= 0) {

                                availableQty =
                                        getDoubleValue(
                                                item.get("stock")
                                        );
                            }

                            if (availableQty <= 0) {

                                availableQty = 9999;
                            }

                            double lineTotal =
                                    getDoubleValue(
                                            value3(
                                                    item,
                                                    "total_price",
                                                    "totalPrice",
                                                    "lineTotal"
                                            )
                                    );

                            if (lineTotal <= 0) {

                                lineTotal =
                                        itemQty * price;
                            }

                            Object imgObj =
                                    getProductImageValue(item);
                    %>

                        <div class="cart-item">

                            <div class="product-img">

                                <img
                                    src="<%= productImage(imgObj, contextPath) %>"

                                    alt="<%= safe(
                                            value(
                                                    item,
                                                    "product_name",
                                                    "productName"
                                            )
                                    ) %>"

                                    onerror="
                                        this.onerror=null;
                                        this.src='<%= contextPath %>/assets/images/no-product.png';
                                    "
                                >

                            </div>

                            <div>

                                <div class="item-top">

                                    <div>

                                        <div class="item-title">

                                            <%= safe(
                                                    value(
                                                            item,
                                                            "product_name",
                                                            "productName"
                                                    )
                                            ) %>

                                        </div>

                                        <div class="item-meta">

                                            Category:

                                            <%= safe(
                                                    value(
                                                            item,
                                                            "category_name",
                                                            "categoryName"
                                                    )
                                            ) %>

                                            <br>

                                            Farmer:

                                            <%= safe(
                                                    value(
                                                            item,
                                                            "farmer_name",
                                                            "farmerName"
                                                    )
                                            ) %>

                                            <br>

                                            Farm:

                                            <%= safe(
                                                    value(
                                                            item,
                                                            "farm_name",
                                                            "farmName"
                                                    )
                                            ) %>

                                            <br>

                                            Location:

                                            <%= safe(item.get("district")) %>,
                                            <%= safe(item.get("city")) %>

                                        </div>

                                    </div>

                                    <div class="price">

                                        Rs.
                                        <%= String.format("%.2f", lineTotal) %>

                                    </div>

                                </div>

                                <div class="item-meta">

                                    Unit Price:

                                    <b>
                                        Rs.
                                        <%= String.format("%.2f", price) %>
                                    </b>

                                    /

                                    <%= safe(
                                            value(
                                                    item,
                                                    "unit_type",
                                                    "unitType"
                                            )
                                    ) %>

                                    &nbsp; | &nbsp;

                                    Available:

                                    <b>
                                        <%= String.format("%.2f", availableQty) %>
                                    </b>

                                    <%= safe(
                                            value(
                                                    item,
                                                    "unit_type",
                                                    "unitType"
                                            )
                                    ) %>

                                </div>

                                <div class="item-actions">

                                    <form
                                        class="qty-form"

                                        action="<%= contextPath %>/cart"

                                        method="post">

                                        <input
                                            type="hidden"

                                            name="action"

                                            value="update">

                                        <input
                                            type="hidden"

                                            name="cartItemId"

                                            value="<%= cartItemId %>">

                                        <input
                                            type="hidden"

                                            name="productId"

                                            value="<%= productId %>">

                                        <div>

                                            <label>
                                                Quantity
                                            </label>

                                            <input
                                                type="number"

                                                name="quantity"

                                                value="<%= itemQty <= 0
                                                        ? 1
                                                        : (int) itemQty %>"

                                                min="1"

                                                max="<%= availableQty < 1
                                                        ? 1
                                                        : (int) availableQty %>"

                                                required
                                            >

                                        </div>

                                        <button
                                            type="submit"

                                            class="btn btn-blue">

                                            Update

                                        </button>

                                    </form>

                                    <a
                                        class="btn btn-gray"

                                        href="<%= contextPath %>/marketplace?action=details&productId=<%= productId %>">

                                        Details

                                    </a>

                                    <form
                                        class="inline-form"

                                        action="<%= contextPath %>/cart"

                                        method="post"

                                        onsubmit="
                                            return confirm(
                                                'Remove this product from cart?'
                                            );
                                        ">

                                        <input
                                            type="hidden"

                                            name="action"

                                            value="remove">

                                        <input
                                            type="hidden"

                                            name="cartItemId"

                                            value="<%= cartItemId %>">

                                        <input
                                            type="hidden"

                                            name="productId"

                                            value="<%= productId %>">

                                        <button
                                            type="submit"

                                            class="btn btn-red">

                                            Remove

                                        </button>

                                    </form>

                                </div>

                            </div>

                        </div>

                    <%
                        }
                    %>

                </div>

            <%
                }
            %>

        </div>

        <div>

            <div class="panel">

                <div class="panel-header">

                    <h2>Order Summary</h2>

                </div>

                <div class="summary-box">

                    <div class="total-row">

                        <span>Subtotal</span>

                        <span>
                            Rs.
                            <%= String.format("%.2f", subTotal) %>
                        </span>

                    </div>

                    <div class="total-row">

                        <span>Delivery Fee</span>

                        <span>
                            Rs.
                            <%= String.format("%.2f", deliveryFee) %>
                        </span>

                    </div>

                    <div class="total-row">

                        <span>Discount</span>

                        <span>
                            Rs.
                            <%= String.format("%.2f", discount) %>
                        </span>

                    </div>

                    <div class="total-row grand-row">

                        <span>Grand Total</span>

                        <span>
                            Rs.
                            <%= String.format("%.2f", grandTotal) %>
                        </span>

                    </div>

                </div>

                <div class="checkout-actions">

                    <%
                        if (cartItemList.isEmpty()) {
                    %>

                        <button
                            type="button"

                            class="btn btn-gray"

                            disabled>

                            Checkout Not Available

                        </button>

                    <%
                        } else {
                    %>

                        <a
                            href="<%= contextPath %>/cart?action=checkout"

                            class="btn btn-green">

                            Proceed to Checkout

                        </a>

                        <form
                            action="<%= contextPath %>/cart"

                            method="post"

                            onsubmit="
                                return confirm(
                                    'Clear all cart items?'
                                );
                            ">

                            <input
                                type="hidden"

                                name="action"

                                value="clear">

                            <button
                                type="submit"

                                class="btn btn-red"

                                style="width:100%;">

                                Clear Cart

                            </button>

                        </form>

                    <%
                        }
                    %>

                    <a
                        href="<%= contextPath %>/marketplace?action=list"

                        class="btn btn-blue">

                        Continue Shopping

                    </a>

                </div>

            </div>

            <div class="panel">

                <h2>Cart Notes</h2>

                <div class="note-box">

                    <h3>Important</h3>

                    <ul>

                        <li>
                            Check quantity before checkout.
                        </li>

                        <li>
                            Quantity cannot be higher than available stock.
                        </li>

                        <li>
                            Delivery fee is estimated before checkout.
                        </li>

                        <li>
                            Final order is created from the checkout page.
                        </li>

                    </ul>

                </div>

            </div>

        </div>

    </div>

</div>

</body>
</html>