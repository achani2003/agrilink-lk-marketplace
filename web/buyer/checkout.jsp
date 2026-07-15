<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>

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

    private Object value3(Map<String, Object> map, String key1, String key2, String key3) {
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
%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Object checkoutRoleObj = session.getAttribute("role");
    String checkoutRole = checkoutRoleObj == null ? "" : checkoutRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(checkoutRole)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    String contextPath = request.getContextPath();

    List<Map<String, Object>> cartItemList =
            (List<Map<String, Object>>) request.getAttribute("cartItemList");

    if (cartItemList == null) {
        cartItemList = new ArrayList<Map<String, Object>>();
    }

    Map<String, Object> buyer =
            (Map<String, Object>) request.getAttribute("buyer");

    if (buyer == null) {
        buyer = new java.util.HashMap<String, Object>();
    }

    if (cartItemList.isEmpty()) {
        response.sendRedirect(contextPath + "/cart?action=view&error=cart_empty");
        return;
    }

    String fullName = safe(value(buyer, "full_name", "fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = session.getAttribute("fullName") == null
                ? "Buyer"
                : safe(session.getAttribute("fullName"));
    }

    String phone = safe(buyer.get("phone"));
    String email = safe(buyer.get("email"));
    String district = safe(buyer.get("district"));
    String city = safe(buyer.get("city"));
    String addressLine = safe(value(buyer, "address_line", "addressLine"));

    String error = request.getParameter("error");

    double subTotal = getDoubleValue(request.getAttribute("subTotal"));

    if (subTotal <= 0) {
        subTotal = getDoubleValue(request.getAttribute("subtotal"));
    }

    if (subTotal <= 0) {
        subTotal = getDoubleValue(request.getAttribute("cartTotal"));
    }

    double deliveryFee = getDoubleValue(request.getAttribute("deliveryFee"));

    if (deliveryFee <= 0 && subTotal > 0) {
        deliveryFee = 250.00;
    }

    double discount = getDoubleValue(request.getAttribute("discount"));
    double grandTotal = getDoubleValue(request.getAttribute("grandTotal"));

    if (grandTotal <= 0) {
        grandTotal = subTotal + deliveryFee - discount;
    }

    int totalItems = 0;

    for (Map<String, Object> itemCountRow : cartItemList) {
        totalItems += getIntValue(value(itemCountRow, "quantity", "cartQuantity"));
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Checkout - AgriLink LK</title>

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

        .error {
            background: #ffebee;
            color: #c62828;
            padding: 13px 15px;
            border-radius: 14px;
            margin-bottom: 15px;
            border: 1px solid #ffcdd2;
            font-weight: bold;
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
            grid-template-columns: 1.1fr 0.9fr;
            gap: 22px;
            align-items: start;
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

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        input, textarea, select {
            width: 100%;
            padding: 12px;
            border: 1px solid #d1d5db;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            outline: none;
            font-family: Arial, sans-serif;
        }

        textarea {
            resize: vertical;
            min-height: 95px;
            line-height: 1.6;
        }

        input:focus, textarea:focus, select:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46,125,50,0.12);
        }

        input[readonly] {
            background: #f3f4f6;
            color: #6b7280;
        }

        .order-list {
            display: grid;
            gap: 12px;
        }

        .order-item {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
            padding: 14px;
        }

        .item-top {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: flex-start;
        }

        .item-title {
            color: #1b5e20;
            font-weight: bold;
            font-size: 16px;
            margin-bottom: 5px;
        }

        .item-meta {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.6;
        }

        .item-price {
            color: #2e7d32;
            font-weight: bold;
            font-size: 17px;
            white-space: nowrap;
        }

        .summary-box {
            background: #f8fafc;
            border-radius: 16px;
            padding: 18px;
            border: 1px solid #e5e7eb;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            padding: 10px 0;
            border-bottom: 1px solid #e5e7eb;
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

        .payment-box {
            display: grid;
            gap: 12px;
        }

        .payment-option {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 14px;
            padding: 14px;
            display: flex;
            gap: 10px;
            align-items: flex-start;
            cursor: pointer;
        }

        .payment-option:hover {
            border-color: #a5d6a7;
            background: #f1f8f4;
        }

        .payment-option input {
            width: auto;
            margin-top: 4px;
        }

        .payment-title {
            color: #1b5e20;
            font-weight: bold;
            margin-bottom: 4px;
        }

        .payment-desc {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
        }

        .checkout-actions {
            display: grid;
            gap: 10px;
            margin-top: 18px;
        }

        .note-box {
            background: #f8fafc;
            border-left: 5px solid #2e7d32;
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

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .item-top {
                flex-direction: column;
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
                <h1>Checkout ✅</h1>
                <p>
                    Welcome, <%= fullName %>. Confirm your delivery details and place your order.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/cart?action=view" class="btn btn-primary">
                    Back to Cart
                </a>

                <a href="<%= contextPath %>/marketplace?action=list" class="btn btn-outline">
                    Marketplace
                </a>
            </div>
        </div>
    </div>

    <%
        if ("delivery_required".equals(error)) {
    %>
        <div class="error">Please fill delivery address, district, and city.</div>
    <%
        } else if ("order_failed".equals(error)) {
    %>
        <div class="error">Order creation failed. Please try again.</div>
    <%
        } else if ("order_id_failed".equals(error)) {
    %>
        <div class="error">Order ID generation failed. Please try again.</div>
    <%
        } else if ("server".equals(error)) {
    %>
        <div class="error">Server error occurred while placing order.</div>
    <%
        } else if ("quantity_high".equals(error) || "stock_changed".equals(error)) {
    %>
        <div class="error">Product stock changed. Please check your cart again.</div>
    <%
        }
    %>

    <div class="stats-grid">

        <div class="stat-card">
            <div class="stat-title">Cart Products</div>
            <div class="stat-number"><%= cartItemList.size() %></div>
            <div class="stat-note">Different products</div>
        </div>

        <div class="stat-card blue">
            <div class="stat-title">Total Quantity</div>
            <div class="stat-number"><%= totalItems %></div>
            <div class="stat-note">Total selected items</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-title">Payable Amount</div>
            <div class="stat-number">Rs. <%= String.format("%.2f", grandTotal) %></div>
            <div class="stat-note">Final order amount</div>
        </div>

    </div>

    <form action="<%= contextPath %>/order" method="post"
          onsubmit="return confirm('Place this order now?');">

        <input type="hidden" name="action" value="placeOrder">
        <input type="hidden" name="deliveryFee" value="<%= String.format("%.2f", deliveryFee) %>">
        <input type="hidden" name="discount" value="<%= String.format("%.2f", discount) %>">

        <div class="content-grid">

            <div>

                <div class="panel">
                    <h2>Delivery Information</h2>

                    <div class="form-grid">

                        <div class="form-group">
                            <label>Full Name</label>
                            <input type="text" value="<%= fullName %>" readonly>
                        </div>

                        <div class="form-group">
                            <label>Phone</label>
                            <input type="text" value="<%= phone %>" readonly>
                        </div>

                        <div class="form-group">
                            <label>Email</label>
                            <input type="text" value="<%= email %>" readonly>
                        </div>

                        <div class="form-group">
                            <label>District *</label>
                            <input type="text"
                                   name="district"
                                   value="<%= district %>"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>City *</label>
                            <input type="text"
                                   name="city"
                                   value="<%= city %>"
                                   required>
                        </div>

                        <div class="form-group full">
                            <label>Delivery Address *</label>
                            <textarea name="deliveryAddress" required><%= addressLine %></textarea>
                        </div>

                        <div class="form-group full">
                            <label>Order Notes</label>
                            <textarea name="notes"
                                      placeholder="Example: Please deliver before 5 PM."></textarea>
                        </div>

                    </div>
                </div>

                <div class="panel">
                    <h2>Payment Method</h2>

                    <div class="payment-box">

                        <label class="payment-option">
                            <input type="radio"
                                   name="paymentMethod"
                                   value="CASH_ON_DELIVERY"
                                   checked>

                            <div>
                                <div class="payment-title">Cash on Delivery</div>
                                <div class="payment-desc">
                                    Pay when the products are delivered to your address.
                                </div>
                            </div>
                        </label>

                        <label class="payment-option">
                            <input type="radio"
                                   name="paymentMethod"
                                   value="BANK_TRANSFER">

                            <div>
                                <div class="payment-title">Bank Transfer</div>
                                <div class="payment-desc">
                                    Place the order and complete payment using bank transfer.
                                </div>
                            </div>
                        </label>

                        <label class="payment-option">
                            <input type="radio"
                                   name="paymentMethod"
                                   value="ONLINE_PAYMENT">

                            <div>
                                <div class="payment-title">Online Payment</div>
                                <div class="payment-desc">
                                    Use this option for online/card payment flow.
                                </div>
                            </div>
                        </label>

                    </div>
                </div>

            </div>

            <div>

                <div class="panel">
                    <h2>Order Items</h2>

                    <div class="order-list">

                        <%
                            for (Map<String, Object> item : cartItemList) {

                                String productName = safe(value(item, "product_name", "productName"));
                                String farmerName = safe(value(item, "farmer_name", "farmerName"));
                                String farmName = safe(value(item, "farm_name", "farmName"));
                                String unitType = safe(value(item, "unit_type", "unitType"));

                                double quantity = getDoubleValue(value(item, "quantity", "cartQuantity"));
                                double price = getDoubleValue(value3(item, "price", "unit_price", "unitPrice"));
                                double itemTotal = getDoubleValue(value3(item, "total_price", "totalPrice", "itemTotal"));

                                if (itemTotal <= 0) {
                                    itemTotal = quantity * price;
                                }
                        %>

                            <div class="order-item">
                                <div class="item-top">
                                    <div>
                                        <div class="item-title"><%= productName %></div>

                                        <div class="item-meta">
                                            Farmer: <%= farmerName %><br>
                                            Farm: <%= farmName %><br>
                                            Quantity:
                                            <b><%= String.format("%.2f", quantity) %> <%= unitType %></b><br>
                                            Unit Price:
                                            <b>Rs. <%= String.format("%.2f", price) %></b>
                                        </div>
                                    </div>

                                    <div class="item-price">
                                        Rs. <%= String.format("%.2f", itemTotal) %>
                                    </div>
                                </div>
                            </div>

                        <%
                            }
                        %>

                    </div>
                </div>

                <div class="panel">
                    <h2>Payment Summary</h2>

                    <div class="summary-box">

                        <div class="total-row">
                            <span>Subtotal</span>
                            <span>Rs. <%= String.format("%.2f", subTotal) %></span>
                        </div>

                        <div class="total-row">
                            <span>Delivery Fee</span>
                            <span>Rs. <%= String.format("%.2f", deliveryFee) %></span>
                        </div>

                        <div class="total-row">
                            <span>Discount</span>
                            <span>Rs. <%= String.format("%.2f", discount) %></span>
                        </div>

                        <div class="total-row grand-row">
                            <span>Grand Total</span>
                            <span>Rs. <%= String.format("%.2f", grandTotal) %></span>
                        </div>

                    </div>

                    <div class="checkout-actions">
                        <button type="submit" class="btn btn-green">
                            Place Order
                        </button>

                        <a href="<%= contextPath %>/cart?action=view" class="btn btn-gray">
                            Back to Cart
                        </a>
                    </div>

                    <div class="note-box">
                        <h3>Checkout Notes</h3>
                        <ul>
                            <li>After placing the order, cart items will be cleared.</li>
                            <li>Product stock will be reduced automatically.</li>
                            <li>Order status will start as PENDING.</li>
                            <li>Payment status will start as PENDING.</li>
                        </ul>
                    </div>

                </div>

            </div>

        </div>

    </form>

</div>

</body>
</html>