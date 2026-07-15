<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.HashMap"%>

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

    private boolean hasValue(Map<String, Object> map) {
        return map != null && !map.isEmpty();
    }

    private String statusClass(Object value) {
        if (value == null) {
            return "badge yellow";
        }

        String status = value.toString().trim().toUpperCase();

        if ("PAID".equals(status) || "DELIVERED".equals(status) || "VISIBLE".equals(status)) {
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

    private boolean isStepActive(String orderStatus, String step) {
        if (orderStatus == null) {
            return false;
        }

        orderStatus = orderStatus.trim().toUpperCase();
        step = step.trim().toUpperCase();

        int orderLevel = 0;
        int stepLevel = 0;

        if ("PENDING".equals(orderStatus)) {
            orderLevel = 1;
        } else if ("ACCEPTED".equals(orderStatus)) {
            orderLevel = 2;
        } else if ("PACKING".equals(orderStatus)) {
            orderLevel = 3;
        } else if ("READY_FOR_DELIVERY".equals(orderStatus)) {
            orderLevel = 4;
        } else if ("OUT_FOR_DELIVERY".equals(orderStatus)) {
            orderLevel = 5;
        } else if ("DELIVERED".equals(orderStatus)) {
            orderLevel = 6;
        } else if ("CANCELLED".equals(orderStatus) || "REJECTED".equals(orderStatus)) {
            orderLevel = -1;
        }

        if ("PENDING".equals(step)) {
            stepLevel = 1;
        } else if ("ACCEPTED".equals(step)) {
            stepLevel = 2;
        } else if ("PACKING".equals(step)) {
            stepLevel = 3;
        } else if ("READY_FOR_DELIVERY".equals(step)) {
            stepLevel = 4;
        } else if ("OUT_FOR_DELIVERY".equals(step)) {
            stepLevel = 5;
        } else if ("DELIVERED".equals(step)) {
            stepLevel = 6;
        }

        return orderLevel >= stepLevel;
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

    Map<String, Object> payment =
            (Map<String, Object>) request.getAttribute("payment");

    if (payment == null) {
        payment = new HashMap<String, Object>();
    }

    Map<String, Object> delivery =
            (Map<String, Object>) request.getAttribute("delivery");

    if (delivery == null) {
        delivery = new HashMap<String, Object>();
    }

    String contextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    int orderId = getIntValue(order.get("order_id"));
    String orderNo = safe(order.get("order_no"));
    String orderStatus = safe(order.get("order_status"));
    String paymentStatus = safe(order.get("payment_status"));

    double totalAmount = getDoubleValue(order.get("total_amount"));
    double deliveryFee = getDoubleValue(order.get("delivery_fee"));
    double discount = getDoubleValue(order.get("discount"));
    double grandTotal = getDoubleValue(order.get("grand_total"));
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Order Details - AgriLink LK</title>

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
            font-size: 24px;
            font-weight: bold;
            color: #1b5e20;
            word-break: break-word;
        }

        .summary-note {
            margin-top: 6px;
            color: #6b7280;
            font-size: 13px;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 1.2fr 0.8fr;
            gap: 20px;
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

        .info-list {
            display: grid;
            gap: 12px;
        }

        .info-row {
            display: grid;
            grid-template-columns: 150px 1fr;
            gap: 12px;
            padding: 12px;
            background: #f8fafc;
            border-radius: 14px;
            border: 1px solid #e5e7eb;
        }

        .info-label {
            color: #6b7280;
            font-size: 13px;
            font-weight: bold;
        }

        .info-value {
            color: #111827;
            font-size: 14px;
            font-weight: bold;
            line-height: 1.5;
        }

        .timeline {
            display: grid;
            grid-template-columns: repeat(6, 1fr);
            gap: 10px;
            margin-top: 10px;
        }

        .step {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 14px;
            padding: 13px 10px;
            text-align: center;
            color: #6b7280;
            font-size: 12px;
            font-weight: bold;
        }

        .step.active {
            background: #e8f5e9;
            color: #1b5e20;
            border-color: #a5d6a7;
        }

        .step.cancelled {
            background: #ffebee;
            color: #c62828;
            border-color: #ffcdd2;
        }

        .step-icon {
            font-size: 20px;
            margin-bottom: 6px;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 900px;
        }

        th {
            background: #f1f8f4;
            color: #1b5e20;
            padding: 13px;
            text-align: left;
            border-bottom: 1px solid #dcefe0;
            font-size: 13px;
        }

        td {
            padding: 14px 13px;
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
            line-height: 1.6;
        }

        .amount {
            color: #2e7d32;
            font-weight: bold;
        }

        .total-box {
            background: #f8fafc;
            border-radius: 16px;
            padding: 18px;
            border: 1px solid #e5e7eb;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            padding: 9px 0;
            border-bottom: 1px solid #e5e7eb;
            color: #4b5563;
            font-size: 14px;
        }

        .total-row:last-child {
            border-bottom: none;
        }

        .grand-row {
            font-size: 18px;
            font-weight: bold;
            color: #1b5e20;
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

        .empty {
            text-align: center;
            padding: 25px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        .action-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 16px;
        }

        .inline-form {
            display: inline-block;
            margin: 0;
        }

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .summary-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .content-grid {
                grid-template-columns: 1fr;
            }

            .timeline {
                grid-template-columns: repeat(3, 1fr);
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

            .timeline {
                grid-template-columns: 1fr;
            }

            .info-row {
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
                <h1>Order Details 📦</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. View complete details for order
                    <b><%= orderNo %></b>.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-primary">
                    Back to Orders
                </a>

                <a href="<%= contextPath %>/buyer?action=dashboard" class="btn btn-outline">
                    Dashboard
                </a>
            </div>
        </div>
    </div>

    <%
        if ("review_added".equals(success)) {
    %>
        <div class="success">Review added successfully.</div>
    <%
        } else if ("cancelled".equals(success)) {
    %>
        <div class="success">Order cancelled successfully.</div>
    <%
        }

        if ("review_after_delivery_only".equals(error)) {
    %>
        <div class="error">You can add a review only after the order is delivered.</div>
    <%
        } else if ("already_reviewed".equals(error)) {
    %>
        <div class="error">You have already reviewed this item.</div>
    <%
        } else if ("invalid_review_item".equals(error)) {
    %>
        <div class="error">Invalid review item selected.</div>
    <%
        } else if ("review_failed".equals(error)) {
    %>
        <div class="error">Review submit failed. Please try again.</div>
    <%
        } else if ("cannot_cancel".equals(error)) {
    %>
        <div class="error">This order cannot be cancelled now.</div>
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
            <div class="summary-note">Current delivery flow status</div>
        </div>

        <div class="summary-card">
            <div class="summary-title">Payment Status</div>
            <div class="summary-value">
                <span class="<%= statusClass(order.get("payment_status")) %>">
                    <%= showStatus(order.get("payment_status")) %>
                </span>
            </div>
            <div class="summary-note">Method: <%= safe(order.get("payment_method")) %></div>
        </div>

        <div class="summary-card">
            <div class="summary-title">Grand Total</div>
            <div class="summary-value">Rs. <%= String.format("%.2f", grandTotal) %></div>
            <div class="summary-note">Final payable amount</div>
        </div>

    </div>

    <div class="panel">
        <div class="panel-header">
            <h2>Order Progress</h2>
        </div>

        <%
            if ("CANCELLED".equalsIgnoreCase(orderStatus)
                    || "REJECTED".equalsIgnoreCase(orderStatus)) {
        %>
            <div class="timeline">
                <div class="step cancelled">
                    <div class="step-icon">❌</div>
                    <div><%= showStatus(orderStatus) %></div>
                </div>
            </div>
        <%
            } else {
        %>
            <div class="timeline">

                <div class="step <%= isStepActive(orderStatus, "PENDING") ? "active" : "" %>">
                    <div class="step-icon">⏳</div>
                    <div>PENDING</div>
                </div>

                <div class="step <%= isStepActive(orderStatus, "ACCEPTED") ? "active" : "" %>">
                    <div class="step-icon">✅</div>
                    <div>ACCEPTED</div>
                </div>

                <div class="step <%= isStepActive(orderStatus, "PACKING") ? "active" : "" %>">
                    <div class="step-icon">📦</div>
                    <div>PACKING</div>
                </div>

                <div class="step <%= isStepActive(orderStatus, "READY_FOR_DELIVERY") ? "active" : "" %>">
                    <div class="step-icon">🧺</div>
                    <div>READY</div>
                </div>

                <div class="step <%= isStepActive(orderStatus, "OUT_FOR_DELIVERY") ? "active" : "" %>">
                    <div class="step-icon">🚚</div>
                    <div>OUT</div>
                </div>

                <div class="step <%= isStepActive(orderStatus, "DELIVERED") ? "active" : "" %>">
                    <div class="step-icon">🏁</div>
                    <div>DELIVERED</div>
                </div>

            </div>
        <%
            }
        %>

        <div class="action-row">

            <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-gray">
                Back
            </a>

            <%
                if ("PENDING".equalsIgnoreCase(orderStatus)
                        || "ACCEPTED".equalsIgnoreCase(orderStatus)) {
            %>
                <form class="inline-form"
                      action="<%= contextPath %>/buyer"
                      method="post"
                      onsubmit="return confirm('Are you sure you want to cancel this order?');">

                    <input type="hidden" name="action" value="cancelOrder">
                    <input type="hidden" name="orderId" value="<%= orderId %>">

                    <button type="submit" class="btn btn-red">
                        Cancel Order
                    </button>
                </form>
            <%
                }
            %>

            <%
                if ("DELIVERED".equalsIgnoreCase(orderStatus)) {
            %>
                <a href="<%= contextPath %>/buyer?action=reviewForm&orderId=<%= orderId %>"
                   class="btn btn-green">
                    Add Review
                </a>
            <%
                }
            %>

        </div>
    </div>

    <div class="content-grid">

        <div>

            <div class="panel">
                <div class="panel-header">
                    <h2>Ordered Items</h2>
                </div>

                <%
                    if (orderItemList.isEmpty()) {
                %>
                    <div class="empty">No items found for this order.</div>
                <%
                    } else {
                %>
                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>Product</th>
                                    <th>Farmer</th>
                                    <th>Quantity</th>
                                    <th>Unit Price</th>
                                    <th>Total</th>
                                    <th>Status</th>
                                </tr>
                            </thead>

                            <tbody>
                            <%
                                for (Map<String, Object> item : orderItemList) {
                                    double itemQty = getDoubleValue(item.get("quantity"));
                                    double unitPrice = getDoubleValue(item.get("unit_price"));
                                    double totalPrice = getDoubleValue(item.get("total_price"));
                            %>
                                <tr>
                                    <td>
                                        <b><%= safe(item.get("product_name")) %></b><br>
                                        <span class="small-text">
                                            Product ID: <%= safe(item.get("product_id")) %>
                                        </span>
                                    </td>

                                    <td>
                                        <b><%= safe(item.get("farmer_name")) %></b><br>
                                        <span class="small-text">
                                            <%= safe(item.get("farm_name")) %>
                                        </span>
                                    </td>

                                    <td>
                                        <%= String.format("%.2f", itemQty) %>
                                        <%= safe(item.get("unit_type")) %>
                                    </td>

                                    <td>
                                        Rs. <%= String.format("%.2f", unitPrice) %>
                                    </td>

                                    <td>
                                        <span class="amount">
                                            Rs. <%= String.format("%.2f", totalPrice) %>
                                        </span>
                                    </td>

                                    <td>
                                        <span class="<%= statusClass(item.get("item_status")) %>">
                                            <%= showStatus(item.get("item_status")) %>
                                        </span>
                                    </td>
                                </tr>
                            <%
                                }
                            %>
                            </tbody>
                        </table>
                    </div>
                <%
                    }
                %>
            </div>

            <div class="panel">
                <div class="panel-header">
                    <h2>Delivery Address</h2>
                </div>

                <div class="info-list">
                    <div class="info-row">
                        <div class="info-label">District</div>
                        <div class="info-value"><%= safe(order.get("district")) %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">City</div>
                        <div class="info-value"><%= safe(order.get("city")) %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Address</div>
                        <div class="info-value"><%= safe(order.get("delivery_address")) %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Buyer Notes</div>
                        <div class="info-value">
                            <%= safe(order.get("notes")).trim().isEmpty()
                                    ? "-"
                                    : safe(order.get("notes")) %>
                        </div>
                    </div>
                </div>
            </div>

        </div>

        <div>

            <div class="panel">
                <div class="panel-header">
                    <h2>Payment Summary</h2>
                </div>

                <div class="total-box">
                    <div class="total-row">
                        <span>Total Amount</span>
                        <span>Rs. <%= String.format("%.2f", totalAmount) %></span>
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

                <div style="margin-top: 16px;" class="info-list">

                    <div class="info-row">
                        <div class="info-label">Payment Method</div>
                        <div class="info-value"><%= safe(order.get("payment_method")) %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Payment Status</div>
                        <div class="info-value">
                            <span class="<%= statusClass(order.get("payment_status")) %>">
                                <%= showStatus(order.get("payment_status")) %>
                            </span>
                        </div>
                    </div>

                    <%
                        if (hasValue(payment)) {
                    %>
                        <div class="info-row">
                            <div class="info-label">Paid Amount</div>
                            <div class="info-value">
                                Rs. <%= String.format("%.2f", getDoubleValue(payment.get("amount"))) %>
                            </div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Reference</div>
                            <div class="info-value">
                                <%= safe(payment.get("transaction_reference")).trim().isEmpty()
                                        ? "-"
                                        : safe(payment.get("transaction_reference")) %>
                            </div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Paid At</div>
                            <div class="info-value">
                                <%= safe(payment.get("paid_at")).trim().isEmpty()
                                        ? "-"
                                        : safe(payment.get("paid_at")) %>
                            </div>
                        </div>
                    <%
                        }
                    %>

                </div>
            </div>

            <div class="panel">
                <div class="panel-header">
                    <h2>Delivery Details</h2>
                </div>

                <%
                    if (!hasValue(delivery)) {
                %>
                    <div class="empty">
                        Delivery has not been assigned yet.
                    </div>
                <%
                    } else {
                %>
                    <div class="info-list">

                        <div class="info-row">
                            <div class="info-label">Delivery Status</div>
                            <div class="info-value">
                                <span class="<%= statusClass(delivery.get("delivery_status")) %>">
                                    <%= showStatus(delivery.get("delivery_status")) %>
                                </span>
                            </div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Pickup Address</div>
                            <div class="info-value"><%= safe(delivery.get("pickup_address")) %></div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Delivery Address</div>
                            <div class="info-value"><%= safe(delivery.get("delivery_address")) %></div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Assigned At</div>
                            <div class="info-value">
                                <%= safe(delivery.get("assigned_at")).trim().isEmpty()
                                        ? "-"
                                        : safe(delivery.get("assigned_at")) %>
                            </div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Delivered At</div>
                            <div class="info-value">
                                <%= safe(delivery.get("delivered_at")).trim().isEmpty()
                                        ? "-"
                                        : safe(delivery.get("delivered_at")) %>
                            </div>
                        </div>

                        <div class="info-row">
                            <div class="info-label">Delivery Note</div>
                            <div class="info-value">
                                <%= safe(delivery.get("delivery_note")).trim().isEmpty()
                                        ? "-"
                                        : safe(delivery.get("delivery_note")) %>
                            </div>
                        </div>

                    </div>
                <%
                    }
                %>
            </div>

            <div class="panel">
                <div class="panel-header">
                    <h2>Order Dates</h2>
                </div>

                <div class="info-list">
                    <div class="info-row">
                        <div class="info-label">Created At</div>
                        <div class="info-value"><%= safe(order.get("created_at")) %></div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Updated At</div>
                        <div class="info-value"><%= safe(order.get("updated_at")) %></div>
                    </div>
                </div>
            </div>

        </div>

    </div>

</div>

</body>
</html>