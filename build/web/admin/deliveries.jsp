<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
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

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("DELIVERED".equals(s)) {
            return "badge-success";
        }

        if ("READY_FOR_DELIVERY".equals(s)) {
            return "badge-warning";
        }

        if ("OUT_FOR_DELIVERY".equals(s)) {
            return "badge-info";
        }

        if ("CANCELLED".equals(s) || "REJECTED".equals(s)) {
            return "badge-danger";
        }

        if ("PENDING".equals(s) || "ACCEPTED".equals(s) || "PACKING".equals(s)) {
            return "badge-secondary";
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

    private String readableStatus(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "-";
        }

        return status.trim().replace("_", " ");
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

    /*
        AdminServlet GET should forward here using:

        request.setAttribute("deliveries", adminDAO.getDeliveries(search, status));
        request.getRequestDispatcher("/admin/deliveries.jsp").forward(request, response);

        This page is order-based.
        Delivery status comes from orders.order_status.

        Recommended delivery records:
        READY_FOR_DELIVERY
        OUT_FOR_DELIVERY
        DELIVERED
        CANCELLED
    */

    Object listObj = request.getAttribute("deliveries");

    if (listObj == null) {
        listObj = request.getAttribute("deliveryList");
    }

    if (listObj == null) {
        response.sendRedirect(contextPath + "/admin?action=deliveries");
        return;
    }

    List deliveryList = (List) listObj;

    String search = request.getParameter("search");
    String statusFilter = request.getParameter("status");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (search == null) {
        search = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    request.setAttribute("pageTitle", "Manage Deliveries");
    request.setAttribute("pageSubtitle", "Track ready, ongoing, and completed deliveries");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Deliveries - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f7f4;
            color: #1f2937;
        }

        .main {
            min-height: 100vh;
        }

        .page-content {
            padding: 25px;
        }

        .top-panel {
            background: linear-gradient(135deg, #14532d, #7c3aed);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(124, 58, 237, 0.20);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #ede9fe;
            font-size: 14px;
        }

        .top-count {
            background: rgba(255, 255, 255, 0.18);
            padding: 14px 20px;
            border-radius: 13px;
            text-align: center;
            min-width: 145px;
        }

        .top-count strong {
            display: block;
            font-size: 27px;
        }

        .top-count span {
            font-size: 12px;
            color: #ede9fe;
        }

        .alert {
            border-radius: 12px;
            padding: 13px 15px;
            margin-bottom: 18px;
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
            border: 1px solid #fecaca;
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
            grid-template-columns: 1fr 240px auto auto;
            gap: 12px;
            align-items: center;
        }

        .filter-form input,
        .filter-form select {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
            box-sizing: border-box;
        }

        .filter-form input:focus,
        .filter-form select:focus {
            border-color: #7c3aed;
            box-shadow: 0 0 0 3px rgba(124, 58, 237, 0.15);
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
            background: #7c3aed;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #6d28d9;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        .btn-info {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-info:hover {
            background: #0369a1;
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

        .btn-disabled {
            background: #d1d5db;
            color: #6b7280;
            cursor: not-allowed;
            pointer-events: none;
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
            min-width: 1150px;
        }

        .data-table th {
            background: #f5f3ff;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #ddd6fe;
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

        .main-text {
            font-weight: bold;
            color: #111827;
        }

        .sub-text {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 3px;
            line-height: 1.4;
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

        .badge-info {
            background: #dbeafe;
            color: #1e40af;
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

        .inline-form {
            display: inline-block;
            margin: 0;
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

        @media(max-width: 1050px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .table-card {
                padding: 15px;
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
                <h2>Manage Deliveries</h2>
                <p>Track orders that are ready for delivery, out for delivery, and delivered.</p>
            </div>

            <div class="top-count">
                <strong><%= deliveryList.size() %></strong>
                <span>Total Delivery Orders</span>
            </div>
        </div>

        <% if ("1".equals(success)) { %>
            <div class="alert alert-success">
                Delivery status updated successfully.
            </div>
        <% } %>

        <% if ("1".equals(error)) { %>
            <div class="alert alert-danger">
                Delivery status update failed. Please try again.
            </div>
        <% } %>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="deliveries">

                <input type="text"
                       name="search"
                       value="<%= text(search) %>"
                       placeholder="Search by order number, buyer name, phone, address, or payment method">

                <select name="status">
                    <option value="">All Delivery Status</option>

                    <option value="READY_FOR_DELIVERY"
                        <%= "READY_FOR_DELIVERY".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                        Ready For Delivery
                    </option>

                    <option value="OUT_FOR_DELIVERY"
                        <%= "OUT_FOR_DELIVERY".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                        Out For Delivery
                    </option>

                    <option value="DELIVERED"
                        <%= "DELIVERED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                        Delivered
                    </option>

                    <option value="CANCELLED"
                        <%= "CANCELLED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                        Cancelled
                    </option>
                </select>

                <button type="submit" class="btn btn-primary">Filter</button>

                <a href="<%= contextPath %>/admin?action=deliveries" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Delivery Order List</h3>
                    <span>Showing <%= deliveryList.size() %> records</span>
                </div>

                <a href="<%= contextPath %>/admin?action=orders" class="btn btn-primary">
                    Manage Orders
                </a>
            </div>

            <% if (deliveryList == null || deliveryList.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Deliveries Found</h3>
                    <p>No ready, ongoing, or completed delivery orders are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Order</th>
                                <th>Buyer</th>
                                <th>Phone</th>
                                <th>Delivery Address</th>
                                <th>Total Amount</th>
                                <th>Payment Method</th>
                                <th>Payment Status</th>
                                <th>Delivery Status</th>
                                <th>Order Date</th>
                                <th>Updated Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < deliveryList.size(); i++) {
                                    Object delivery = deliveryList.get(i);

                                    Object orderIdObj = getAnyValue(delivery, new String[]{
                                            "orderId", "order_id", "id"
                                    });

                                    String orderId = orderIdObj == null ? "" : orderIdObj.toString();

                                    String orderNumber = text(getAnyValue(delivery, new String[]{
                                            "orderNumber", "order_number", "orderNo", "order_no", "invoiceNo", "invoice_no"
                                    }));

                                    if (orderNumber.trim().isEmpty()) {
                                        orderNumber = orderId.trim().isEmpty() ? "-" : "ORD-" + orderId;
                                    }

                                    String buyerName = text(getAnyValue(delivery, new String[]{
                                            "buyerName", "buyer_name", "customerName", "customer_name", "fullName", "full_name"
                                    }));

                                    String buyerPhone = text(getAnyValue(delivery, new String[]{
                                            "buyerPhone", "buyer_phone", "phone", "phoneNumber", "phone_number", "contactNo", "contact_no"
                                    }));

                                    String deliveryAddress = text(getAnyValue(delivery, new String[]{
                                            "deliveryAddress", "delivery_address", "shippingAddress", "shipping_address", "address"
                                    }));

                                    String totalAmount = text(getAnyValue(delivery, new String[]{
                                            "totalAmount", "total_amount", "grandTotal", "grand_total", "amount"
                                    }));

                                    if (totalAmount.trim().isEmpty()) {
                                        totalAmount = "0.00";
                                    }

                                    String paymentMethod = text(getAnyValue(delivery, new String[]{
                                            "paymentMethod", "payment_method", "method"
                                    }));

                                    if (paymentMethod.trim().isEmpty()) {
                                        paymentMethod = "-";
                                    }

                                    String paymentStatus = text(getAnyValue(delivery, new String[]{
                                            "paymentStatus", "payment_status", "payStatus", "pay_status"
                                    }));

                                    if (paymentStatus.trim().isEmpty()) {
                                        paymentStatus = "PENDING";
                                    }

                                    String orderStatus = text(getAnyValue(delivery, new String[]{
                                            "orderStatus", "order_status", "deliveryStatus", "delivery_status", "status"
                                    }));

                                    if (orderStatus.trim().isEmpty()) {
                                        orderStatus = "READY_FOR_DELIVERY";
                                    }

                                    String orderDate = text(getAnyValue(delivery, new String[]{
                                            "orderDate", "order_date", "createdAt", "created_at"
                                    }));

                                    String updatedDate = text(getAnyValue(delivery, new String[]{
                                            "updatedAt", "updated_at", "deliveredDate", "delivered_date", "completedAt", "completed_at"
                                    }));

                                    boolean canStartDelivery = "READY_FOR_DELIVERY".equalsIgnoreCase(orderStatus);
                                    boolean canCompleteDelivery = "READY_FOR_DELIVERY".equalsIgnoreCase(orderStatus)
                                            || "OUT_FOR_DELIVERY".equalsIgnoreCase(orderStatus);
                                    boolean canCancelDelivery = !"DELIVERED".equalsIgnoreCase(orderStatus)
                                            && !"CANCELLED".equalsIgnoreCase(orderStatus);
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="main-text"><%= orderNumber %></span>
                                    <% if (!orderId.trim().isEmpty()) { %>
                                        <span class="sub-text">Order ID: <%= text(orderId) %></span>
                                    <% } %>
                                </td>

                                <td><%= buyerName.trim().isEmpty() ? "-" : buyerName %></td>

                                <td><%= buyerPhone.trim().isEmpty() ? "-" : buyerPhone %></td>

                                <td><%= deliveryAddress.trim().isEmpty() ? "-" : deliveryAddress %></td>

                                <td>Rs. <%= totalAmount %></td>

                                <td><%= readableStatus(paymentMethod) %></td>

                                <td>
                                    <span class="badge <%= paymentBadgeClass(paymentStatus) %>">
                                        <%= readableStatus(paymentStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(orderStatus) %>">
                                        <%= readableStatus(orderStatus) %>
                                    </span>
                                </td>

                                <td><%= orderDate.trim().isEmpty() ? "-" : orderDate %></td>

                                <td><%= updatedDate.trim().isEmpty() ? "-" : updatedDate %></td>

                                <td>
                                    <div class="actions">

                                        <a class="btn btn-info btn-sm"
                                           href="<%= contextPath %>/admin?action=viewOrder&orderId=<%= text(orderId) %>">
                                            View
                                        </a>

                                        <% if (canStartDelivery) { %>
                                            <form class="inline-form"
                                                  action="<%= contextPath %>/admin"
                                                  method="post"
                                                  onsubmit="return confirm('Start delivery for this order?');">

                                                <input type="hidden" name="action" value="updateDeliveryStatus">
                                                <input type="hidden" name="orderId" value="<%= text(orderId) %>">
                                                <input type="hidden" name="status" value="OUT_FOR_DELIVERY">

                                                <button type="submit" class="btn btn-warning btn-sm">
                                                    Start Delivery
                                                </button>
                                            </form>
                                        <% } else { %>
                                            <span class="btn btn-disabled btn-sm">Start Delivery</span>
                                        <% } %>

                                        <% if (canCompleteDelivery) { %>
                                            <form class="inline-form"
                                                  action="<%= contextPath %>/admin"
                                                  method="post"
                                                  onsubmit="return confirm('Mark this order as delivered?');">

                                                <input type="hidden" name="action" value="updateDeliveryStatus">
                                                <input type="hidden" name="orderId" value="<%= text(orderId) %>">
                                                <input type="hidden" name="status" value="DELIVERED">

                                                <button type="submit" class="btn btn-success btn-sm">
                                                    Complete
                                                </button>
                                            </form>
                                        <% } else { %>
                                            <span class="btn btn-disabled btn-sm">Complete</span>
                                        <% } %>

                                        <% if (canCancelDelivery) { %>
                                            <form class="inline-form"
                                                  action="<%= contextPath %>/admin"
                                                  method="post"
                                                  onsubmit="return confirm('Cancel this delivery order?');">

                                                <input type="hidden" name="action" value="updateDeliveryStatus">
                                                <input type="hidden" name="orderId" value="<%= text(orderId) %>">
                                                <input type="hidden" name="status" value="CANCELLED">

                                                <button type="submit" class="btn btn-danger btn-sm">
                                                    Cancel
                                                </button>
                                            </form>
                                        <% } else { %>
                                            <span class="btn btn-disabled btn-sm">Cancel</span>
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