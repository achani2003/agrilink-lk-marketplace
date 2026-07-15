<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>

<%!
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

    private String statusClass(Object value) {
        if (value == null) {
            return "badge pending";
        }

        String status = value.toString().trim().toUpperCase();

        if ("PAID".equals(status) || "DELIVERED".equals(status)) {
            return "badge green";
        } else if ("PENDING".equals(status)) {
            return "badge yellow";
        } else if ("ACCEPTED".equals(status)) {
            return "badge blue";
        } else if ("PACKING".equals(status)) {
            return "badge purple";
        } else if ("READY_FOR_DELIVERY".equals(status)) {
            return "badge teal";
        } else if ("OUT_FOR_DELIVERY".equals(status)) {
            return "badge orange";
        } else if ("CANCELLED".equals(status) || "REJECTED".equals(status) || "FAILED".equals(status)) {
            return "badge red";
        }

        return "badge gray";
    }

    private String shortStatus(Object value) {
        if (value == null || value.toString().trim().isEmpty()) {
            return "PENDING";
        }

        String status = value.toString().trim().toUpperCase();

        if ("READY_FOR_DELIVERY".equals(status)) {
            return "READY";
        }

        if ("OUT_FOR_DELIVERY".equals(status)) {
            return "OUT FOR DELIVERY";
        }

        return status;
    }
%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Object dashRoleObj = session.getAttribute("role");
    String dashRole = dashRoleObj == null ? "" : dashRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(dashRole)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    /*
        Do not open this JSP directly.
        Correct URL:
        /buyer?action=dashboard
    */
    if (request.getAttribute("totalOrders") == null) {
        response.sendRedirect(request.getContextPath() + "/buyer?action=dashboard");
        return;
    }

    String dashContextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    int totalOrders = getIntValue(request.getAttribute("totalOrders"));
    int pendingOrders = getIntValue(request.getAttribute("pendingOrders"));
    int deliveredOrders = getIntValue(request.getAttribute("deliveredOrders"));
    int cancelledOrders = getIntValue(request.getAttribute("cancelledOrders"));
    int cartItemCount = getIntValue(request.getAttribute("cartItemCount"));
    int reviewCount = getIntValue(request.getAttribute("reviewCount"));
    int unreadNotifications = getIntValue(request.getAttribute("unreadNotifications"));

    double totalSpent = getDoubleValue(request.getAttribute("totalSpent"));

    List<Map<String, Object>> recentOrders =
            (List<Map<String, Object>>) request.getAttribute("recentOrders");

    if (recentOrders == null) {
        recentOrders = new ArrayList<Map<String, Object>>();
    }

    List<Map<String, Object>> featuredProducts =
            (List<Map<String, Object>>) request.getAttribute("featuredProducts");

    if (featuredProducts == null) {
        featuredProducts = new ArrayList<Map<String, Object>>();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Buyer Dashboard - AgriLink LK</title>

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
            padding: 28px;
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
            letter-spacing: -0.5px;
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
            padding: 11px 15px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 14px;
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

        .btn-orange {
            background: #ef6c00;
            color: white;
        }

        .btn-orange:hover {
            background: #bf360c;
        }

        .btn-red {
            background: #c62828;
            color: white;
        }

        .btn-red:hover {
            background: #8e0000;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 24px;
        }

        .stat-card {
            background: white;
            border-radius: 18px;
            padding: 20px;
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
            background: #ef6c00;
        }

        .stat-card.danger:before {
            background: #c62828;
        }

        .stat-card.blue:before {
            background: #0277bd;
        }

        .stat-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .stat-title {
            color: #6b7280;
            font-size: 14px;
            font-weight: bold;
        }

        .stat-icon {
            width: 42px;
            height: 42px;
            border-radius: 14px;
            background: #e8f5e9;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
        }

        .stat-number {
            margin-top: 14px;
            font-size: 30px;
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
            grid-template-columns: 0.8fr 1.2fr;
            gap: 20px;
            margin-bottom: 24px;
        }

        .panel {
            background: white;
            border-radius: 18px;
            padding: 22px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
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
            font-size: 21px;
        }

        .quick-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
        }

        .quick-card {
            text-decoration: none;
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 15px;
            padding: 16px;
            color: #111827;
            transition: 0.2s;
        }

        .quick-card:hover {
            transform: translateY(-2px);
            border-color: #a5d6a7;
            box-shadow: 0 8px 16px rgba(15,23,42,0.08);
        }

        .quick-icon {
            font-size: 25px;
            margin-bottom: 8px;
        }

        .quick-title {
            font-weight: bold;
            color: #1b5e20;
            margin-bottom: 5px;
        }

        .quick-desc {
            font-size: 13px;
            color: #6b7280;
            line-height: 1.4;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th {
            background: #f1f8f4;
            color: #1b5e20;
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #dcefe0;
            font-size: 13px;
        }

        td {
            padding: 13px 12px;
            border-bottom: 1px solid #edf2f7;
            color: #374151;
            font-size: 14px;
            vertical-align: top;
        }

        tr:hover {
            background: #fafafa;
        }

        .small-text {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
        }

        .amount {
            color: #2e7d32;
            font-weight: bold;
        }

        .badge {
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 11px;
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

        .blue {
            background: #e3f2fd;
            color: #01579b;
        }

        .purple {
            background: #ede7f6;
            color: #512da8;
        }

        .teal {
            background: #e0f2f1;
            color: #00695c;
        }

        .orange {
            background: #fff3e0;
            color: #ef6c00;
        }

        .red {
            background: #ffebee;
            color: #c62828;
        }

        .gray {
            background: #f3f4f6;
            color: #374151;
        }

        .empty {
            text-align: center;
            padding: 30px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        .products-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 16px;
        }

        .product-card {
            background: white;
            border-radius: 18px;
            border: 1px solid #e5e7eb;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.06);
            overflow: hidden;
            transition: 0.2s;
        }

        .product-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 24px rgba(15, 23, 42, 0.09);
        }

        .product-top {
            background: linear-gradient(135deg, #e8f5e9, #f1f8f4);
            padding: 18px;
            border-bottom: 1px solid #e5e7eb;
        }

        .product-top h3 {
            margin: 0;
            color: #1b5e20;
            font-size: 18px;
        }

        .product-body {
            padding: 18px;
        }

        .product-price {
            color: #2e7d32;
            font-size: 20px;
            font-weight: bold;
            margin-top: 12px;
        }

        .product-actions {
            margin-top: 14px;
            display: flex;
            gap: 8px;
        }

        .mini-btn {
            padding: 8px 10px;
            border-radius: 10px;
            text-decoration: none;
            font-size: 12px;
            font-weight: bold;
            color: white;
            background: #2e7d32;
        }

        .mini-btn:hover {
            background: #1b5e20;
        }

        .tips-list {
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

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .content-grid {
                grid-template-columns: 1fr;
            }

            .products-grid {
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

            .products-grid {
                grid-template-columns: 1fr;
            }

            .quick-grid {
                grid-template-columns: 1fr;
            }

            table {
                display: block;
                overflow-x: auto;
                white-space: nowrap;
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
                <h1>Welcome back, <%= safe(fullName) %> 👋</h1>
                <p>
                    Manage your orders, track deliveries, review farmers, and buy fresh agricultural products directly from sellers.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= dashContextPath %>/buyer?action=marketplace" class="btn btn-primary">
                    Shop Products
                </a>

                <a href="<%= dashContextPath %>/buyer?action=orders" class="btn btn-outline">
                    Track Orders
                </a>
            </div>
        </div>
    </div>

    <div class="stats-grid">

        <div class="stat-card">
            <div class="stat-head">
                <div class="stat-title">Total Orders</div>
                <div class="stat-icon">📦</div>
            </div>
            <div class="stat-number"><%= totalOrders %></div>
            <div class="stat-note">All orders placed by you</div>
        </div>

        <div class="stat-card warning">
            <div class="stat-head">
                <div class="stat-title">Pending Orders</div>
                <div class="stat-icon">⏳</div>
            </div>
            <div class="stat-number"><%= pendingOrders %></div>
            <div class="stat-note">Waiting or processing orders</div>
        </div>

        <div class="stat-card">
            <div class="stat-head">
                <div class="stat-title">Delivered Orders</div>
                <div class="stat-icon">✅</div>
            </div>
            <div class="stat-number"><%= deliveredOrders %></div>
            <div class="stat-note">Successfully completed orders</div>
        </div>

        <div class="stat-card danger">
            <div class="stat-head">
                <div class="stat-title">Cancelled Orders</div>
                <div class="stat-icon">❌</div>
            </div>
            <div class="stat-number"><%= cancelledOrders %></div>
            <div class="stat-note">Cancelled or rejected orders</div>
        </div>

        <div class="stat-card blue">
            <div class="stat-head">
                <div class="stat-title">Cart Items</div>
                <div class="stat-icon">🧺</div>
            </div>
            <div class="stat-number"><%= cartItemCount %></div>
            <div class="stat-note">Items currently in your cart</div>
        </div>

        <div class="stat-card">
            <div class="stat-head">
                <div class="stat-title">Total Spent</div>
                <div class="stat-icon">💳</div>
            </div>
            <div class="stat-number">Rs. <%= String.format("%.2f", totalSpent) %></div>
            <div class="stat-note">Calculated from PAID payments</div>
        </div>

        <div class="stat-card">
            <div class="stat-head">
                <div class="stat-title">My Reviews</div>
                <div class="stat-icon">⭐</div>
            </div>
            <div class="stat-number"><%= reviewCount %></div>
            <div class="stat-note">Reviews submitted by you</div>
        </div>

        <div class="stat-card warning">
            <div class="stat-head">
                <div class="stat-title">Notifications</div>
                <div class="stat-icon">🔔</div>
            </div>
            <div class="stat-number"><%= unreadNotifications %></div>
            <div class="stat-note">Unread notifications</div>
        </div>

    </div>

    <div class="content-grid">

        <div class="panel">
            <div class="panel-header">
                <h2>Quick Actions</h2>
            </div>

            <div class="quick-grid">

                <a class="quick-card" href="<%= dashContextPath %>/buyer?action=marketplace">
                    <div class="quick-icon">🛒</div>
                    <div class="quick-title">Marketplace</div>
                    <div class="quick-desc">Browse fresh agriculture products.</div>
                </a>

                <a class="quick-card" href="<%= dashContextPath %>/buyer?action=cart">
                    <div class="quick-icon">🧺</div>
                    <div class="quick-title">My Cart</div>
                    <div class="quick-desc">View selected products before checkout.</div>
                </a>

                <a class="quick-card" href="<%= dashContextPath %>/buyer?action=orders">
                    <div class="quick-icon">📦</div>
                    <div class="quick-title">My Orders</div>
                    <div class="quick-desc">Track order and delivery status.</div>
                </a>

                <a class="quick-card" href="<%= dashContextPath %>/buyer?action=reviews">
                    <div class="quick-icon">⭐</div>
                    <div class="quick-title">My Reviews</div>
                    <div class="quick-desc">View reviews you submitted.</div>
                </a>

                <a class="quick-card" href="<%= dashContextPath %>/buyer?action=notifications">
                    <div class="quick-icon">🔔</div>
                    <div class="quick-title">Notifications</div>
                    <div class="quick-desc">Check important account updates.</div>
                </a>

                <a class="quick-card" href="<%= dashContextPath %>/buyer?action=profile">
                    <div class="quick-icon">👤</div>
                    <div class="quick-title">My Profile</div>
                    <div class="quick-desc">Manage address and contact details.</div>
                </a>

            </div>

            <div style="margin-top: 22px;">
                <h2>Buyer Tips</h2>
                <ul class="tips-list">
                    <li>Check product quantity before placing an order.</li>
                    <li>You can cancel only PENDING or ACCEPTED orders.</li>
                    <li>Reviews can be added after delivery is completed.</li>
                    <li>Keep your profile address updated for smooth delivery.</li>
                </ul>
            </div>
        </div>

        <div class="panel">
            <div class="panel-header">
                <h2>Recent Orders</h2>
                <a href="<%= dashContextPath %>/buyer?action=orders" class="btn btn-green">
                    View All
                </a>
            </div>

            <%
                if (recentOrders.isEmpty()) {
            %>
                <div class="empty">
                    No recent orders found.<br>
                    Start shopping from the marketplace.
                </div>
            <%
                } else {
            %>
                <table>
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Amount</th>
                            <th>Payment</th>
                            <th>Status</th>
                            <th>Date</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>
                    <%
                        for (Map<String, Object> order : recentOrders) {

                            int orderId = getIntValue(order.get("order_id"));
                            double grandTotal = getDoubleValue(order.get("grand_total"));
                    %>
                        <tr>
                            <td>
                                <b><%= safe(order.get("order_no")) %></b><br>
                                <span class="small-text">
                                    <%= safe(order.get("district")) %>, <%= safe(order.get("city")) %>
                                </span>
                            </td>

                            <td>
                                <span class="amount">
                                    Rs. <%= String.format("%.2f", grandTotal) %>
                                </span>
                            </td>

                            <td>
                                <span class="<%= statusClass(order.get("payment_status")) %>">
                                    <%= shortStatus(order.get("payment_status")) %>
                                </span>
                            </td>

                            <td>
                                <span class="<%= statusClass(order.get("order_status")) %>">
                                    <%= shortStatus(order.get("order_status")) %>
                                </span>
                            </td>

                            <td><%= safe(order.get("created_at")) %></td>

                            <td>
                                <a class="btn btn-blue"
                                   href="<%= dashContextPath %>/buyer?action=orderDetails&orderId=<%= orderId %>">
                                    View
                                </a>
                            </td>
                        </tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            <%
                }
            %>
        </div>

    </div>

    <div class="panel">
        <div class="panel-header">
            <h2>Featured Products</h2>
            <a href="<%= dashContextPath %>/buyer?action=marketplace" class="btn btn-green">
                Open Marketplace
            </a>
        </div>

        <%
            if (featuredProducts.isEmpty()) {
        %>
            <div class="empty">
                No featured products available now.
            </div>
        <%
            } else {
        %>
            <div class="products-grid">
                <%
                    for (Map<String, Object> product : featuredProducts) {
                %>
                    <div class="product-card">

                        <div class="product-top">
                            <h3><%= safe(product.get("product_name")) %></h3>
                            <div class="small-text">
                                <%= safe(product.get("category_name")) %>
                            </div>
                        </div>

                        <div class="product-body">
                            <div class="small-text">
                                Farmer: <b><%= safe(product.get("farmer_name")) %></b><br>
                                Farm: <%= safe(product.get("farm_name")) %><br>
                                Location: <%= safe(product.get("district")) %>, <%= safe(product.get("city")) %><br>
                                Stock: <%= safe(product.get("quantity")) %> <%= safe(product.get("unit_type")) %>
                            </div>

                            <div class="product-price">
                                Rs. <%= String.format("%.2f", getDoubleValue(product.get("price"))) %>
                                / <%= safe(product.get("unit_type")) %>
                            </div>

                            <div class="product-actions">
                                <a class="mini-btn"
                                   href="<%= dashContextPath %>/buyer?action=marketplace">
                                    View Product
                                </a>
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

</div>

</body>
</html>