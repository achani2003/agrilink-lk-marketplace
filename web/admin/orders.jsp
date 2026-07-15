<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>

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

    private String moneyFormat(Object value) {
        return String.format("%,.2f", getDoubleValue(value));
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

    private String orderBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("DELIVERED".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s)) {
            return "badge-warning";
        }

        if ("ACCEPTED".equals(s)
                || "PACKING".equals(s)
                || "READY_FOR_DELIVERY".equals(s)
                || "OUT_FOR_DELIVERY".equals(s)) {
            return "badge-info";
        }

        if ("REJECTED".equals(s) || "CANCELLED".equals(s) || "FAILED".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }

    private String paymentBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("PAID".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s)) {
            return "badge-warning";
        }

        if ("FAILED".equals(s) || "REFUNDED".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }

    private String successMessage(String success) {
        if (success == null) {
            return "";
        }

        if ("confirmed".equalsIgnoreCase(success)) {
            return "Order accepted successfully.";
        }

        if ("processing".equalsIgnoreCase(success)) {
            return "Order moved to packing successfully.";
        }

        if ("completed".equalsIgnoreCase(success)) {
            return "Order delivered successfully.";
        }

        if ("cancelled".equalsIgnoreCase(success)) {
            return "Order cancelled successfully.";
        }

        if ("delivery".equalsIgnoreCase(success)) {
            return "Order sent to delivery successfully.";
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
            return "Order not found.";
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

    Object orderListObj = request.getAttribute("orders");

    if (orderListObj == null) {
        orderListObj = request.getAttribute("orderList");
    }

    List orderList = new ArrayList();

    if (orderListObj != null && orderListObj instanceof List) {
        orderList.addAll((List) orderListObj);
    }

    String keyword = request.getParameter("keyword");
    String statusFilter = request.getParameter("status");
    String paymentStatusFilter = request.getParameter("paymentStatus");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (paymentStatusFilter == null) {
        paymentStatusFilter = "";
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (success == null) {
        success = "";
    }

    if (error == null) {
        error = "";
    }

    int pendingCount = 0;
    int acceptedCount = 0;
    int inProgressCount = 0;
    int deliveredCount = 0;
    int cancelledCount = 0;

    for (int i = 0; i < orderList.size(); i++) {
        Object order = orderList.get(i);

        String orderStatus = text(getAnyValue(order, new String[]{
                "orderStatus", "order_status", "status"
        }));

        if ("PENDING".equalsIgnoreCase(orderStatus)) {
            pendingCount++;
        } else if ("ACCEPTED".equalsIgnoreCase(orderStatus)) {
            acceptedCount++;
        } else if ("PACKING".equalsIgnoreCase(orderStatus)
                || "READY_FOR_DELIVERY".equalsIgnoreCase(orderStatus)
                || "OUT_FOR_DELIVERY".equalsIgnoreCase(orderStatus)) {
            inProgressCount++;
        } else if ("DELIVERED".equalsIgnoreCase(orderStatus)) {
            deliveredCount++;
        } else if ("CANCELLED".equalsIgnoreCase(orderStatus)
                || "REJECTED".equalsIgnoreCase(orderStatus)) {
            cancelledCount++;
        }
    }

    request.setAttribute("pageTitle", "Manage Orders");
    request.setAttribute("pageSubtitle", "View, accept, pack, deliver, and cancel orders");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Orders - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f7f4;
            color: #1f2937;
        }

        .page-content {
            padding: 25px;
        }

        .top-panel {
            background: linear-gradient(135deg, #14532d, #16a34a);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(20, 83, 45, 0.22);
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
            min-width: 110px;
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
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1fr 190px 190px auto auto;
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
            padding: 10px 14px;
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

        .btn-info {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-info:hover {
            background: #0369a1;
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
            border-radius: 15px;
            padding: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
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
            min-width: 1350px;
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
            vertical-align: top;
        }

        .data-table tr:hover {
            background: #f9fafb;
        }

        .order-no {
            font-weight: bold;
            color: #111827;
            display: block;
        }

        .small-text {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
            line-height: 1.5;
        }

        .buyer-name {
            font-weight: bold;
            color: #111827;
            display: block;
        }

        .money {
            font-weight: bold;
            color: #14532d;
        }

        .address-box {
            max-width: 260px;
            line-height: 1.5;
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

        .badge-info {
            background: #e0f2fe;
            color: #075985;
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
            min-width: 230px;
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

    <div class="page-content">

        <div class="top-panel">
            <div>
                <h2>Order Management</h2>
                <p>Manage buyer orders, payment status, delivery status, and order workflow.</p>
            </div>

            <div class="top-stats">
                <div class="top-count">
                    <strong><%= orderList.size() %></strong>
                    <span>Total</span>
                </div>

                <div class="top-count">
                    <strong><%= pendingCount %></strong>
                    <span>Pending</span>
                </div>

                <div class="top-count">
                    <strong><%= acceptedCount %></strong>
                    <span>Accepted</span>
                </div>

                <div class="top-count">
                    <strong><%= inProgressCount %></strong>
                    <span>Progress</span>
                </div>

                <div class="top-count">
                    <strong><%= deliveredCount %></strong>
                    <span>Delivered</span>
                </div>

                <div class="top-count">
                    <strong><%= cancelledCount %></strong>
                    <span>Cancelled</span>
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
                <input type="hidden" name="action" value="orders">

                <input class="form-control"
                       type="text"
                       name="keyword"
                       value="<%= text(keyword) %>"
                       placeholder="Search order no, buyer, email, phone, city, district">

                <select class="form-control" name="status">
                    <option value="">All Order Status</option>
                    <option value="PENDING" <%= selected("PENDING", statusFilter) %>>PENDING</option>
                    <option value="ACCEPTED" <%= selected("ACCEPTED", statusFilter) %>>ACCEPTED</option>
                    <option value="REJECTED" <%= selected("REJECTED", statusFilter) %>>REJECTED</option>
                    <option value="PACKING" <%= selected("PACKING", statusFilter) %>>PACKING</option>
                    <option value="READY_FOR_DELIVERY" <%= selected("READY_FOR_DELIVERY", statusFilter) %>>READY_FOR_DELIVERY</option>
                    <option value="OUT_FOR_DELIVERY" <%= selected("OUT_FOR_DELIVERY", statusFilter) %>>OUT_FOR_DELIVERY</option>
                    <option value="DELIVERED" <%= selected("DELIVERED", statusFilter) %>>DELIVERED</option>
                    <option value="CANCELLED" <%= selected("CANCELLED", statusFilter) %>>CANCELLED</option>
                </select>

                <select class="form-control" name="paymentStatus">
                    <option value="">All Payment Status</option>
                    <option value="PENDING" <%= selected("PENDING", paymentStatusFilter) %>>PENDING</option>
                    <option value="PAID" <%= selected("PAID", paymentStatusFilter) %>>PAID</option>
                    <option value="FAILED" <%= selected("FAILED", paymentStatusFilter) %>>FAILED</option>
                    <option value="REFUNDED" <%= selected("REFUNDED", paymentStatusFilter) %>>REFUNDED</option>
                </select>

                <button type="submit" class="btn btn-primary">
                    Filter
                </button>

                <a href="<%= contextPath %>/admin?action=orders" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Order List</h3>
                    <span>Showing <%= orderList.size() %> order records</span>
                </div>
            </div>

            <% if (orderList == null || orderList.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Orders Found</h3>
                    <p>No order records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Order</th>
                                <th>Buyer</th>
                                <th>Items</th>
                                <th>Amount</th>
                                <th>Payment</th>
                                <th>Order Status</th>
                                <th>Delivery Address</th>
                                <th>Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < orderList.size(); i++) {
                                    Object order = orderList.get(i);

                                    String orderId = text(getAnyValue(order, new String[]{
                                            "orderId", "order_id", "id"
                                    }));

                                    String orderNo = text(getAnyValue(order, new String[]{
                                            "orderNo", "order_no", "orderNumber", "order_number"
                                    }));

                                    if (orderNo.trim().isEmpty()) {
                                        orderNo = "ORD-" + orderId;
                                    }

                                    String buyerId = text(getAnyValue(order, new String[]{
                                            "buyerId", "buyer_id"
                                    }));

                                    String buyerName = text(getAnyValue(order, new String[]{
                                            "buyerName", "buyer_name", "customerName", "customer_name"
                                    }));

                                    String buyerEmail = text(getAnyValue(order, new String[]{
                                            "buyerEmail", "buyer_email", "email"
                                    }));

                                    String buyerPhone = text(getAnyValue(order, new String[]{
                                            "buyerPhone", "buyer_phone", "phone"
                                    }));

                                    Object totalAmountObj = getAnyValue(order, new String[]{
                                            "totalAmount", "total_amount"
                                    });

                                    Object deliveryFeeObj = getAnyValue(order, new String[]{
                                            "deliveryFee", "delivery_fee"
                                    });

                                    Object discountObj = getAnyValue(order, new String[]{
                                            "discount"
                                    });

                                    Object grandTotalObj = getAnyValue(order, new String[]{
                                            "grandTotal", "grand_total", "netAmount", "net_amount"
                                    });

                                    String paymentMethod = text(getAnyValue(order, new String[]{
                                            "paymentMethod", "payment_method"
                                    }));

                                    String paymentStatus = text(getAnyValue(order, new String[]{
                                            "paymentStatus", "payment_status"
                                    }));

                                    if (paymentStatus.trim().isEmpty()) {
                                        paymentStatus = "PENDING";
                                    }

                                    String orderStatus = text(getAnyValue(order, new String[]{
                                            "orderStatus", "order_status", "status"
                                    }));

                                    if (orderStatus.trim().isEmpty()) {
                                        orderStatus = "PENDING";
                                    }

                                    String deliveryAddress = text(getAnyValue(order, new String[]{
                                            "deliveryAddress", "delivery_address", "address"
                                    }));

                                    String district = text(getAnyValue(order, new String[]{
                                            "district"
                                    }));

                                    String city = text(getAnyValue(order, new String[]{
                                            "city"
                                    }));

                                    String notes = text(getAnyValue(order, new String[]{
                                            "notes", "note"
                                    }));

                                    int totalItems = getIntValue(getAnyValue(order, new String[]{
                                            "totalItems", "total_items", "itemCount", "item_count"
                                    }));

                                    String createdAt = text(getAnyValue(order, new String[]{
                                            "createdAt", "created_at", "orderDate", "order_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="order-no"><%= orderNo %></span>
                                    <span class="small-text">Order ID: <%= orderId %></span>

                                    <% if (!buyerId.trim().isEmpty()) { %>
                                        <span class="small-text">Buyer ID: <%= buyerId %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="buyer-name"><%= buyerName.trim().isEmpty() ? "-" : buyerName %></span>

                                    <% if (!buyerEmail.trim().isEmpty()) { %>
                                        <span class="small-text"><%= buyerEmail %></span>
                                    <% } %>

                                    <% if (!buyerPhone.trim().isEmpty()) { %>
                                        <span class="small-text"><%= buyerPhone %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <strong><%= totalItems %></strong>
                                    <span class="small-text">items</span>
                                </td>

                                <td>
                                    <span class="money">Rs. <%= moneyFormat(grandTotalObj) %></span>
                                    <span class="small-text">Total: Rs. <%= moneyFormat(totalAmountObj) %></span>
                                    <span class="small-text">Delivery: Rs. <%= moneyFormat(deliveryFeeObj) %></span>
                                    <span class="small-text">Discount: Rs. <%= moneyFormat(discountObj) %></span>
                                </td>

                                <td>
                                    <span class="badge <%= paymentBadgeClass(paymentStatus) %>">
                                        <%= paymentStatus %>
                                    </span>

                                    <% if (!paymentMethod.trim().isEmpty()) { %>
                                        <span class="small-text"><%= paymentMethod %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="badge <%= orderBadgeClass(orderStatus) %>">
                                        <%= orderStatus %>
                                    </span>
                                </td>

                                <td>
                                    <div class="address-box">
                                        <%= deliveryAddress.trim().isEmpty() ? "-" : deliveryAddress %>

                                        <% if (!city.trim().isEmpty()) { %>
                                            <span class="small-text">City: <%= city %></span>
                                        <% } %>

                                        <% if (!district.trim().isEmpty()) { %>
                                            <span class="small-text">District: <%= district %></span>
                                        <% } %>

                                        <% if (!notes.trim().isEmpty()) { %>
                                            <span class="small-text">Note: <%= notes %></span>
                                        <% } %>
                                    </div>
                                </td>

                                <td>
                                    <%= createdAt.trim().isEmpty() ? "-" : createdAt %>
                                </td>

                                <td>
                                    <div class="actions">

                                        <% if ("PENDING".equalsIgnoreCase(orderStatus)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=confirmOrder&id=<%= orderId %>&orderId=<%= orderId %>"
                                               onclick="return confirm('Accept this order?');">
                                                Accept
                                            </a>
                                        <% } %>

                                        <% if ("ACCEPTED".equalsIgnoreCase(orderStatus)) { %>
                                            <a class="btn btn-info btn-sm"
                                               href="<%= contextPath %>/admin?action=processOrder&id=<%= orderId %>&orderId=<%= orderId %>"
                                               onclick="return confirm('Move this order to packing?');">
                                                Pack
                                            </a>
                                        <% } %>

                                        <% if ("PACKING".equalsIgnoreCase(orderStatus)) { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= contextPath %>/admin?action=sendToDelivery&id=<%= orderId %>&orderId=<%= orderId %>"
                                               onclick="return confirm('Send this order to delivery?');">
                                                Send Delivery
                                            </a>
                                        <% } %>

                                        <% if ("READY_FOR_DELIVERY".equalsIgnoreCase(orderStatus)
                                                || "OUT_FOR_DELIVERY".equalsIgnoreCase(orderStatus)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=completeOrder&id=<%= orderId %>&orderId=<%= orderId %>"
                                               onclick="return confirm('Mark this order as delivered?');">
                                                Complete
                                            </a>
                                        <% } %>

                                        <% if (!"DELIVERED".equalsIgnoreCase(orderStatus)
                                                && !"CANCELLED".equalsIgnoreCase(orderStatus)
                                                && !"REJECTED".equalsIgnoreCase(orderStatus)) { %>
                                            <a class="btn btn-danger btn-sm"
                                               href="<%= contextPath %>/admin?action=cancelOrder&id=<%= orderId %>&orderId=<%= orderId %>"
                                               onclick="return confirm('Cancel this order?');">
                                                Cancel
                                            </a>
                                        <% } %>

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