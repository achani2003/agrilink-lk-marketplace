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

    Object roleObj = session.getAttribute("role");
    String role = roleObj == null ? "" : roleObj.toString();

    if (!"BUYER".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    List<Map<String, Object>> orderList =
            (List<Map<String, Object>>) request.getAttribute("orderList");

    if (orderList == null) {
        response.sendRedirect(request.getContextPath() + "/buyer?action=orders");
        return;
    }

    String contextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    Object selectedStatusObj = request.getAttribute("selectedStatus");
    String selectedStatus = selectedStatusObj == null ? "ALL" : selectedStatusObj.toString();

    int paidCount = 0;
    int pendingCount = 0;
    int deliveredCount = 0;
    int cancelledCount = 0;

    for (Map<String, Object> orderCountRow : orderList) {
        String os = safe(orderCountRow.get("order_status")).toUpperCase();
        String ps = safe(orderCountRow.get("payment_status")).toUpperCase();

        if ("PAID".equals(ps)) {
            paidCount++;
        }

        if ("PENDING".equals(os)) {
            pendingCount++;
        }

        if ("DELIVERED".equals(os)) {
            deliveredCount++;
        }

        if ("CANCELLED".equals(os) || "REJECTED".equals(os)) {
            cancelledCount++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Orders - AgriLink LK</title>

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

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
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
            background: #ef6c00;
        }

        .stat-card.blue:before {
            background: #0277bd;
        }

        .stat-card.danger:before {
            background: #c62828;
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
            margin-bottom: 20px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1.4fr auto auto;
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

        select {
            width: 100%;
            padding: 11px;
            border: 1px solid #d1d5db;
            border-radius: 12px;
            font-size: 14px;
            background: white;
            outline: none;
        }

        select:focus {
            border-color: #2e7d32;
            box-shadow: 0 0 0 3px rgba(46,125,50,0.12);
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 980px;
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

        .action-box {
            display: flex;
            gap: 6px;
            flex-wrap: wrap;
        }

        .inline-form {
            display: inline-block;
            margin: 0;
        }

        .note-box {
            background: #f8fafc;
            border-left: 5px solid #2e7d32;
            padding: 16px;
            border-radius: 14px;
            margin-top: 20px;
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

            .filter-form {
                grid-template-columns: 1fr;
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
        }
    </style>
</head>

<body>

<jsp:include page="/includes/buyer-buyer-sidebar.jsp" />

<div class="main">

    <div class="hero">
        <div class="hero-content">
            <div>
                <h1>My Orders 📦</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. View your order history, track delivery progress, and cancel pending orders.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/buyer?action=marketplace" class="btn btn-primary">
                    Continue Shopping
                </a>

                <a href="<%= contextPath %>/buyer?action=dashboard" class="btn btn-outline">
                    Dashboard
                </a>
            </div>
        </div>
    </div>

    <div class="stats-grid">

        <div class="stat-card">
            <div class="stat-title">Showing Orders</div>
            <div class="stat-number"><%= orderList.size() %></div>
            <div class="stat-note">Based on selected filter</div>
        </div>

        <div class="stat-card warning">
            <div class="stat-title">Pending</div>
            <div class="stat-number"><%= pendingCount %></div>
            <div class="stat-note">Waiting for confirmation</div>
        </div>

        <div class="stat-card">
            <div class="stat-title">Delivered</div>
            <div class="stat-number"><%= deliveredCount %></div>
            <div class="stat-note">Completed orders</div>
        </div>

        <div class="stat-card danger">
            <div class="stat-title">Cancelled / Rejected</div>
            <div class="stat-number"><%= cancelledCount %></div>
            <div class="stat-note">Not completed orders</div>
        </div>

    </div>

    <div class="panel">

        <div class="panel-header">
            <h2>Order History</h2>

            <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-gray">
                Refresh
            </a>
        </div>

        <%
            if ("placed".equals(success)) {
        %>
            <div class="success">Order placed successfully.</div>
        <%
            } else if ("cancelled".equals(success)) {
        %>
            <div class="success">Order cancelled successfully.</div>
        <%
            } else if ("review_added".equals(success)) {
        %>
            <div class="success">Review added successfully.</div>
        <%
            }

            if ("cancel_failed".equals(error)) {
        %>
            <div class="error">Order cancel failed. Please try again.</div>
        <%
            } else if ("cannot_cancel".equals(error)) {
        %>
            <div class="error">This order cannot be cancelled now.</div>
        <%
            } else if ("order_not_found".equals(error)) {
        %>
            <div class="error">Order not found.</div>
        <%
            } else if ("invalid_order".equals(error)) {
        %>
            <div class="error">Invalid order selected.</div>
        <%
            } else if ("use_post_cancel".equals(error)) {
        %>
            <div class="error">Please use the cancel button to cancel orders.</div>
        <%
            }
        %>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/buyer" method="get">

                <input type="hidden" name="action" value="orders">

                <div>
                    <label>Filter by Order Status</label>
                    <select name="status">
                        <option value="ALL" <%= "ALL".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>All Orders</option>
                        <option value="PENDING" <%= "PENDING".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>PENDING</option>
                        <option value="ACCEPTED" <%= "ACCEPTED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>ACCEPTED</option>
                        <option value="PACKING" <%= "PACKING".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>PACKING</option>
                        <option value="READY_FOR_DELIVERY" <%= "READY_FOR_DELIVERY".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>READY FOR DELIVERY</option>
                        <option value="OUT_FOR_DELIVERY" <%= "OUT_FOR_DELIVERY".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>OUT FOR DELIVERY</option>
                        <option value="DELIVERED" <%= "DELIVERED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>DELIVERED</option>
                        <option value="CANCELLED" <%= "CANCELLED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>CANCELLED</option>
                        <option value="REJECTED" <%= "REJECTED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>REJECTED</option>
                    </select>
                </div>

                <button type="submit" class="btn btn-green">Apply Filter</button>

                <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-gray">
                    Reset
                </a>

            </form>
        </div>

        <%
            if (orderList.isEmpty()) {
        %>
            <div class="empty">
                <h3>No orders found</h3>
                <p>You have not placed any matching orders yet.</p>
                <a href="<%= contextPath %>/buyer?action=marketplace" class="btn btn-green">
                    Start Shopping
                </a>
            </div>
        <%
            } else {
        %>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Delivery Address</th>
                            <th>Amount</th>
                            <th>Payment</th>
                            <th>Status</th>
                            <th>Order Date</th>
                            <th>Notes</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>
                    <%
                        for (Map<String, Object> order : orderList) {

                            int orderId = getIntValue(order.get("order_id"));
                            String orderStatus = safe(order.get("order_status"));

                            double totalAmount = getDoubleValue(order.get("total_amount"));
                            double deliveryFee = getDoubleValue(order.get("delivery_fee"));
                            double discount = getDoubleValue(order.get("discount"));
                            double grandTotal = getDoubleValue(order.get("grand_total"));
                    %>
                        <tr>
                            <td>
                                <b><%= safe(order.get("order_no")) %></b><br>
                                <span class="small-text">
                                    Order ID: <%= orderId %>
                                </span>
                            </td>

                            <td>
                                <span class="small-text">
                                    District: <%= safe(order.get("district")) %><br>
                                    City: <%= safe(order.get("city")) %><br>
                                    Address: <%= safe(order.get("delivery_address")) %>
                                </span>
                            </td>

                            <td>
                                <span class="small-text">
                                    Total: Rs. <%= String.format("%.2f", totalAmount) %><br>
                                    Delivery: Rs. <%= String.format("%.2f", deliveryFee) %><br>
                                    Discount: Rs. <%= String.format("%.2f", discount) %>
                                </span>
                                <br>
                                <span class="amount">
                                    Grand Total: Rs. <%= String.format("%.2f", grandTotal) %>
                                </span>
                            </td>

                            <td>
                                <span class="small-text">
                                    Method: <%= safe(order.get("payment_method")) %>
                                </span>
                                <br>
                                <span class="<%= statusClass(order.get("payment_status")) %>">
                                    <%= showStatus(order.get("payment_status")) %>
                                </span>
                            </td>

                            <td>
                                <span class="<%= statusClass(order.get("order_status")) %>">
                                    <%= showStatus(order.get("order_status")) %>
                                </span>
                            </td>

                            <td><%= safe(order.get("created_at")) %></td>

                            <td>
                                <span class="small-text">
                                    <%= safe(order.get("notes")).trim().isEmpty()
                                            ? "-"
                                            : safe(order.get("notes")) %>
                                </span>
                            </td>

                            <td>
                                <div class="action-box">

                                    <a class="btn btn-blue"
                                       href="<%= contextPath %>/buyer?action=orderDetails&orderId=<%= orderId %>">
                                        View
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
                                                Cancel
                                            </button>
                                        </form>
                                    <%
                                        }
                                    %>

                                    <%
                                        if ("DELIVERED".equalsIgnoreCase(orderStatus)) {
                                    %>
                                        <a class="btn btn-green"
                                           href="<%= contextPath %>/buyer?action=reviewForm&orderId=<%= orderId %>">
                                            Review
                                        </a>
                                    <%
                                        }
                                    %>

                                </div>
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

        <div class="note-box">
            <h3>Order Status Guide</h3>
            <ul>
                <li><b>PENDING:</b> Order is waiting for farmer confirmation.</li>
                <li><b>ACCEPTED:</b> Farmer accepted your order.</li>
                <li><b>PACKING:</b> Products are being prepared.</li>
                <li><b>READY FOR DELIVERY:</b> Order is ready for delivery officer.</li>
                <li><b>OUT FOR DELIVERY:</b> Delivery officer is delivering your order.</li>
                <li><b>DELIVERED:</b> Order is completed and you can add a review.</li>
            </ul>
        </div>

    </div>

</div>

</body>
</html>