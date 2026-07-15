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

    private String statusClass(Object value) {
        if (value == null) {
            return "badge yellow";
        }

        String status = value.toString().trim().toUpperCase();

        if ("DELIVERED".equals(status) || "PAID".equals(status)) {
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

    private String showStatus(Object value) {
        if (value == null || value.toString().trim().isEmpty()) {
            return "PENDING";
        }

        String status = value.toString().trim().toUpperCase();

        if ("READY_FOR_DELIVERY".equals(status)) {
            return "READY FOR DELIVERY";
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

    Object addReviewRoleObj = session.getAttribute("role");
    String addReviewRole = addReviewRoleObj == null ? "" : addReviewRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(addReviewRole)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Map<String, Object> order =
            (Map<String, Object>) request.getAttribute("order");

    if (order == null || order.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/buyer?action=orders");
        return;
    }

    List<Map<String, Object>> orderItemList =
            (List<Map<String, Object>>) request.getAttribute("orderItemList");

    if (orderItemList == null) {
        orderItemList = new ArrayList<Map<String, Object>>();
    }

    String contextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String error = request.getParameter("error");

    int orderId = getIntValue(order.get("order_id"));
    String orderNo = safe(order.get("order_no"));
    String orderStatus = safe(order.get("order_status"));
    String paymentStatus = safe(order.get("payment_status"));

    double grandTotal = getDoubleValue(order.get("grand_total"));
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Review - AgriLink LK</title>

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

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 24px;
        }

        .summary-card {
            background: white;
            border-radius: 18px;
            padding: 18px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            position: relative;
            overflow: hidden;
        }

        .summary-card:before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            height: 5px;
            width: 100%;
            background: #2e7d32;
        }

        .summary-title {
            color: #6b7280;
            font-size: 14px;
            font-weight: bold;
        }

        .summary-value {
            margin-top: 12px;
            font-size: 23px;
            font-weight: bold;
            color: #1b5e20;
            word-break: break-word;
        }

        .summary-note {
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

        .review-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 18px;
        }

        .review-card {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 18px;
            transition: 0.2s;
        }

        .review-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(15,23,42,0.08);
            border-color: #a5d6a7;
        }

        .product-title {
            color: #1b5e20;
            margin: 0 0 6px;
            font-size: 19px;
        }

        .product-meta {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.6;
            margin-bottom: 14px;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        select, textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #d1d5db;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            outline: none;
            font-family: Arial, sans-serif;
            margin-bottom: 14px;
        }

        textarea {
            resize: vertical;
            min-height: 110px;
            line-height: 1.6;
        }

        select:focus, textarea:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46,125,50,0.12);
        }

        .rating-help {
            color: #6b7280;
            font-size: 12px;
            margin-top: -8px;
            margin-bottom: 12px;
        }

        .badge {
            padding: 6px 11px;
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

        .error {
            background: #ffebee;
            color: #c62828;
            padding: 13px 15px;
            border-radius: 14px;
            margin-bottom: 15px;
            border: 1px solid #ffcdd2;
            font-weight: bold;
        }

        .empty {
            text-align: center;
            padding: 35px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        .empty h3 {
            margin: 0 0 8px;
            color: #1b5e20;
        }

        .help-box {
            background: #f8fafc;
            border-left: 5px solid #2e7d32;
            padding: 16px;
            border-radius: 14px;
            margin-top: 20px;
        }

        .help-box h3 {
            margin: 0 0 8px;
            color: #1b5e20;
        }

        .help-box ul {
            margin: 0;
            padding-left: 18px;
            color: #4b5563;
            line-height: 1.8;
            font-size: 14px;
        }

        .item-summary {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin: 14px 0;
        }

        .meta-box {
            background: white;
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

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .summary-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .review-grid {
                grid-template-columns: 1fr;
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

            .summary-grid {
                grid-template-columns: 1fr;
            }

            .item-summary {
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
                <h1>Add Review ⭐</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. Submit your feedback for delivered order
                    <b><%= orderNo %></b>.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/buyer?action=orderDetails&orderId=<%= orderId %>" class="btn btn-primary">
                    Order Details
                </a>

                <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-outline">
                    My Orders
                </a>
            </div>
        </div>
    </div>

    <%
        if ("invalid_review".equals(error)) {
    %>
        <div class="error">Invalid review details. Please select rating and try again.</div>
    <%
        } else if ("already_reviewed".equals(error)) {
    %>
        <div class="error">You have already reviewed this item.</div>
    <%
        } else if ("review_after_delivery_only".equals(error)) {
    %>
        <div class="error">You can add reviews only after delivery is completed.</div>
    <%
        } else if ("invalid_review_item".equals(error)) {
    %>
        <div class="error">Invalid product or farmer selected for review.</div>
    <%
        } else if ("review_failed".equals(error)) {
    %>
        <div class="error">Review submit failed. Please try again.</div>
    <%
        }
    %>

    <div class="summary-grid">

        <div class="summary-card">
            <div class="summary-title">Order Number</div>
            <div class="summary-value"><%= orderNo %></div>
            <div class="summary-note">Order ID: <%= orderId %></div>
        </div>

        <div class="summary-card">
            <div class="summary-title">Order Status</div>
            <div class="summary-value">
                <span class="<%= statusClass(order.get("order_status")) %>">
                    <%= showStatus(order.get("order_status")) %>
                </span>
            </div>
            <div class="summary-note">Reviews allowed after DELIVERED</div>
        </div>

        <div class="summary-card">
            <div class="summary-title">Payment Status</div>
            <div class="summary-value">
                <span class="<%= statusClass(order.get("payment_status")) %>">
                    <%= showStatus(order.get("payment_status")) %>
                </span>
            </div>
            <div class="summary-note">Payment method info</div>
        </div>

        <div class="summary-card">
            <div class="summary-title">Grand Total</div>
            <div class="summary-value">Rs. <%= String.format("%.2f", grandTotal) %></div>
            <div class="summary-note">Final order value</div>
        </div>

    </div>

    <div class="panel">

        <div class="panel-header">
            <h2>Review Order Items</h2>

            <a href="<%= contextPath %>/buyer?action=reviews" class="btn btn-green">
                My Reviews
            </a>
        </div>

        <%
            if (!"DELIVERED".equalsIgnoreCase(orderStatus)) {
        %>
            <div class="empty">
                <h3>Review Not Available</h3>
                <p>You can add a review only after the order is delivered.</p>
                <a href="<%= contextPath %>/buyer?action=orderDetails&orderId=<%= orderId %>" class="btn btn-green">
                    Back to Order
                </a>
            </div>
        <%
            } else if (orderItemList.isEmpty()) {
        %>
            <div class="empty">
                <h3>No Delivered Items Found</h3>
                <p>No items are available for review in this order.</p>
                <a href="<%= contextPath %>/buyer?action=orderDetails&orderId=<%= orderId %>" class="btn btn-green">
                    Back to Order
                </a>
            </div>
        <%
            } else {
        %>

            <div class="review-grid">

                <%
                    for (Map<String, Object> item : orderItemList) {

                        int farmerId = getIntValue(item.get("farmer_id"));
                        int productId = getIntValue(item.get("product_id"));

                        double quantity = getDoubleValue(item.get("quantity"));
                        double unitPrice = getDoubleValue(item.get("unit_price"));
                        double totalPrice = getDoubleValue(item.get("total_price"));
                %>

                    <div class="review-card">

                        <h3 class="product-title"><%= safe(item.get("product_name")) %></h3>

                        <div class="product-meta">
                            Farmer: <b><%= safe(item.get("farmer_name")) %></b><br>
                            Farm: <%= safe(item.get("farm_name")) %><br>
                            Item Status:
                            <span class="<%= statusClass(item.get("item_status")) %>">
                                <%= showStatus(item.get("item_status")) %>
                            </span>
                        </div>

                        <div class="item-summary">

                            <div class="meta-box">
                                <div class="meta-label">Quantity</div>
                                <div class="meta-value">
                                    <%= String.format("%.2f", quantity) %>
                                    <%= safe(item.get("unit_type")) %>
                                </div>
                            </div>

                            <div class="meta-box">
                                <div class="meta-label">Unit Price</div>
                                <div class="meta-value">
                                    Rs. <%= String.format("%.2f", unitPrice) %>
                                </div>
                            </div>

                            <div class="meta-box">
                                <div class="meta-label">Total Price</div>
                                <div class="meta-value">
                                    Rs. <%= String.format("%.2f", totalPrice) %>
                                </div>
                            </div>

                            <div class="meta-box">
                                <div class="meta-label">Product ID</div>
                                <div class="meta-value"><%= productId %></div>
                            </div>

                        </div>

                        <form action="<%= contextPath %>/buyer" method="post"
                              onsubmit="return confirm('Submit this review?');">

                            <input type="hidden" name="action" value="addReview">
                            <input type="hidden" name="orderId" value="<%= orderId %>">
                            <input type="hidden" name="farmerId" value="<%= farmerId %>">
                            <input type="hidden" name="productId" value="<%= productId %>">

                            <label>Rating *</label>
                            <select name="rating" required>
                                <option value="">Select rating</option>
                                <option value="5">★★★★★ - Excellent</option>
                                <option value="4">★★★★☆ - Good</option>
                                <option value="3">★★★☆☆ - Average</option>
                                <option value="2">★★☆☆☆ - Poor</option>
                                <option value="1">★☆☆☆☆ - Very Poor</option>
                            </select>

                            <div class="rating-help">
                                Choose a rating from 1 to 5 stars.
                            </div>

                            <label>Review Message</label>
                            <textarea name="reviewText"
                                      placeholder="Write your experience with this product and farmer..."></textarea>

                            <button type="submit" class="btn btn-green">
                                Submit Review
                            </button>

                        </form>

                    </div>

                <%
                    }
                %>

            </div>

        <%
            }
        %>

        <div class="help-box">
            <h3>Review Notes</h3>
            <ul>
                <li>You can add reviews only for DELIVERED orders.</li>
                <li>Each product/farmer item can be reviewed only once.</li>
                <li>Reviews help other buyers choose trusted farmers.</li>
                <li>Your review will be visible if the status is VISIBLE.</li>
            </ul>
        </div>

    </div>

</div>

</body>
</html>