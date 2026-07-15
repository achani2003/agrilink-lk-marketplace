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

    private String paymentStatusBadgeClass(String status) {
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

        if ("FAILED".equals(s)) {
            return "badge-danger";
        }

        if ("REFUNDED".equals(s)) {
            return "badge-info";
        }

        return "badge-secondary";
    }

    private String methodBadgeClass(String method) {
        if (method == null) {
            return "badge-secondary";
        }

        String s = method.trim().toUpperCase();

        if ("CASH_ON_DELIVERY".equals(s)) {
            return "badge-warning";
        }

        if ("BANK_TRANSFER".equals(s)) {
            return "badge-info";
        }

        if ("ONLINE_PAYMENT".equals(s)) {
            return "badge-success";
        }

        return "badge-secondary";
    }

    private String successMessage(String success) {
        if (success == null) {
            return "";
        }

        if ("updated".equalsIgnoreCase(success)) {
            return "Payment status updated successfully.";
        }

        if ("paid".equalsIgnoreCase(success)) {
            return "Payment marked as paid successfully.";
        }

        if ("refunded".equalsIgnoreCase(success)) {
            return "Payment refunded successfully.";
        }

        if ("cancelled".equalsIgnoreCase(success)) {
            return "Payment marked as failed successfully.";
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
            return "Payment not found.";
        }

        return error;
    }
%>

<%
    String payments_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(payments_contextPath + "/login");
        return;
    }

    Object payments_roleObj = session.getAttribute("role");
    String payments_role = payments_roleObj == null ? "" : payments_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(payments_role)) {
        response.sendRedirect(payments_contextPath + "/login");
        return;
    }

    Object payments_listObj = request.getAttribute("payments");

    if (payments_listObj == null) {
        payments_listObj = request.getAttribute("paymentList");
    }

    List payments_list = new ArrayList();

    if (payments_listObj != null && payments_listObj instanceof List) {
        payments_list.addAll((List) payments_listObj);
    }

    String payments_keyword = request.getParameter("keyword");
    String payments_statusFilter = request.getParameter("status");
    String payments_methodFilter = request.getParameter("method");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (payments_keyword == null) {
        payments_keyword = "";
    }

    if (payments_statusFilter == null) {
        payments_statusFilter = "";
    }

    if (payments_methodFilter == null) {
        payments_methodFilter = "";
    }

    if (success == null) {
        success = "";
    }

    if (error == null) {
        error = "";
    }

    double totalPaymentAmount = 0.0;
    int pendingCount = 0;
    int paidCount = 0;
    int failedCount = 0;
    int refundedCount = 0;

    for (int p = 0; p < payments_list.size(); p++) {
        Object paymentObj = payments_list.get(p);

        Object amountObj = getAnyValue(paymentObj, new String[]{
                "amount", "paymentAmount", "payment_amount", "totalAmount", "total_amount", "paidAmount", "paid_amount"
        });

        totalPaymentAmount += getDoubleValue(amountObj);

        String paymentStatus = text(getAnyValue(paymentObj, new String[]{
                "paymentStatus", "payment_status", "status"
        }));

        if ("PENDING".equalsIgnoreCase(paymentStatus)) {
            pendingCount++;
        } else if ("PAID".equalsIgnoreCase(paymentStatus)) {
            paidCount++;
        } else if ("FAILED".equalsIgnoreCase(paymentStatus)) {
            failedCount++;
        } else if ("REFUNDED".equalsIgnoreCase(paymentStatus)) {
            refundedCount++;
        }
    }

    request.setAttribute("pageTitle", "Payments");
    request.setAttribute("pageSubtitle", "View and manage marketplace payment records");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Payments - AgriLink LK</title>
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
            background: linear-gradient(135deg, #14532d, #0284c7);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(2, 132, 199, 0.20);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #dbeafe;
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
            min-width: 120px;
        }

        .top-count strong {
            display: block;
            font-size: 23px;
        }

        .top-count span {
            font-size: 12px;
            color: #dbeafe;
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
            grid-template-columns: 1fr 190px 220px auto auto;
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
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.15);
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
            background: #0284c7;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #0369a1;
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
            min-width: 1180px;
        }

        .data-table th {
            background: #ecfeff;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #bae6fd;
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

        .payment-no {
            font-weight: bold;
            color: #111827;
        }

        .payment-sub {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 3px;
            line-height: 1.5;
        }

        .money {
            font-weight: bold;
            color: #14532d;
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
            min-width: 200px;
        }

        .status-form {
            display: flex;
            gap: 7px;
            align-items: center;
            flex-wrap: wrap;
        }

        .status-form select {
            padding: 7px 8px;
            border-radius: 8px;
            border: 1px solid #d1d5db;
            font-size: 12px;
            outline: none;
            background: #ffffff;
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

        @media(max-width: 1150px) {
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
                <h2>Payment Management</h2>
                <p>View all payment records, methods, transaction IDs, and payment statuses.</p>
            </div>

            <div class="top-stats">
                <div class="top-count">
                    <strong><%= payments_list.size() %></strong>
                    <span>Total</span>
                </div>

                <div class="top-count">
                    <strong><%= pendingCount %></strong>
                    <span>Pending</span>
                </div>

                <div class="top-count">
                    <strong><%= paidCount %></strong>
                    <span>Paid</span>
                </div>

                <div class="top-count">
                    <strong><%= failedCount %></strong>
                    <span>Failed</span>
                </div>

                <div class="top-count">
                    <strong><%= refundedCount %></strong>
                    <span>Refunded</span>
                </div>

                <div class="top-count">
                    <strong>Rs. <%= moneyFormat(totalPaymentAmount) %></strong>
                    <span>Total Amount</span>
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
            <form class="filter-form" action="<%= payments_contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="payments">

                <input type="text"
                       name="keyword"
                       value="<%= text(payments_keyword) %>"
                       placeholder="Search payment ID, order number, buyer, transaction reference">

                <select name="status">
                    <option value="">All Status</option>
                    <option value="PENDING" <%= selected("PENDING", payments_statusFilter) %>>PENDING</option>
                    <option value="PAID" <%= selected("PAID", payments_statusFilter) %>>PAID</option>
                    <option value="FAILED" <%= selected("FAILED", payments_statusFilter) %>>FAILED</option>
                    <option value="REFUNDED" <%= selected("REFUNDED", payments_statusFilter) %>>REFUNDED</option>
                </select>

                <select name="method">
                    <option value="">All Methods</option>
                    <option value="CASH_ON_DELIVERY" <%= selected("CASH_ON_DELIVERY", payments_methodFilter) %>>CASH_ON_DELIVERY</option>
                    <option value="BANK_TRANSFER" <%= selected("BANK_TRANSFER", payments_methodFilter) %>>BANK_TRANSFER</option>
                    <option value="ONLINE_PAYMENT" <%= selected("ONLINE_PAYMENT", payments_methodFilter) %>>ONLINE_PAYMENT</option>
                </select>

                <button type="submit" class="btn btn-primary">
                    Filter
                </button>

                <a href="<%= payments_contextPath %>/admin?action=payments" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Payment List</h3>
                    <span>Showing <%= payments_list.size() %> payment records</span>
                </div>

                <a href="<%= payments_contextPath %>/admin?action=reports" class="btn btn-primary">
                    View Reports
                </a>
            </div>

            <% if (payments_list == null || payments_list.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Payments Found</h3>
                    <p>No payment records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Payment</th>
                                <th>Order</th>
                                <th>Buyer</th>
                                <th>Amount</th>
                                <th>Method</th>
                                <th>Transaction Reference</th>
                                <th>Status</th>
                                <th>Paid At</th>
                                <th>Created</th>
                                <th>Update Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < payments_list.size(); i++) {
                                    Object payment = payments_list.get(i);

                                    String paymentId = text(getAnyValue(payment, new String[]{
                                            "paymentId", "payment_id", "id"
                                    }));

                                    String orderId = text(getAnyValue(payment, new String[]{
                                            "orderId", "order_id"
                                    }));

                                    String orderNumber = text(getAnyValue(payment, new String[]{
                                            "orderNo", "order_no", "orderNumber", "order_number"
                                    }));

                                    if (orderNumber.trim().isEmpty()) {
                                        orderNumber = orderId.trim().isEmpty() ? "-" : "ORD-" + orderId;
                                    }

                                    String buyerName = text(getAnyValue(payment, new String[]{
                                            "buyerName", "buyer_name", "customerName", "customer_name", "fullName", "full_name"
                                    }));

                                    String buyerEmail = text(getAnyValue(payment, new String[]{
                                            "buyerEmail", "buyer_email", "email"
                                    }));

                                    String buyerPhone = text(getAnyValue(payment, new String[]{
                                            "buyerPhone", "buyer_phone", "phone"
                                    }));

                                    Object amountObj = getAnyValue(payment, new String[]{
                                            "amount", "paymentAmount", "payment_amount", "totalAmount", "total_amount", "paidAmount", "paid_amount"
                                    });

                                    String paymentMethod = text(getAnyValue(payment, new String[]{
                                            "paymentMethod", "payment_method", "method"
                                    }));

                                    if (paymentMethod.trim().isEmpty()) {
                                        paymentMethod = "CASH_ON_DELIVERY";
                                    }

                                    String transactionReference = text(getAnyValue(payment, new String[]{
                                            "transactionReference", "transaction_reference", "transactionId", "transaction_id", "referenceNo", "reference_no"
                                    }));

                                    String paymentStatus = text(getAnyValue(payment, new String[]{
                                            "paymentStatus", "payment_status", "status"
                                    }));

                                    if (paymentStatus.trim().isEmpty()) {
                                        paymentStatus = "PENDING";
                                    }

                                    String paidAt = text(getAnyValue(payment, new String[]{
                                            "paidAt", "paid_at", "paymentDate", "payment_date"
                                    }));

                                    String createdAt = text(getAnyValue(payment, new String[]{
                                            "createdAt", "created_at"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="payment-no">PAY-<%= paymentId %></span>
                                    <span class="payment-sub">Payment ID: <%= paymentId %></span>
                                </td>

                                <td>
                                    <span class="payment-no"><%= orderNumber %></span>

                                    <% if (!orderId.trim().isEmpty()) { %>
                                        <span class="payment-sub">Order ID: <%= orderId %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <%= buyerName.trim().isEmpty() ? "-" : buyerName %>

                                    <% if (!buyerEmail.trim().isEmpty()) { %>
                                        <span class="payment-sub"><%= buyerEmail %></span>
                                    <% } %>

                                    <% if (!buyerPhone.trim().isEmpty()) { %>
                                        <span class="payment-sub"><%= buyerPhone %></span>
                                    <% } %>
                                </td>

                                <td class="money">
                                    Rs. <%= moneyFormat(amountObj) %>
                                </td>

                                <td>
                                    <span class="badge <%= methodBadgeClass(paymentMethod) %>">
                                        <%= paymentMethod %>
                                    </span>
                                </td>

                                <td>
                                    <%= transactionReference.trim().isEmpty() ? "-" : transactionReference %>
                                </td>

                                <td>
                                    <span class="badge <%= paymentStatusBadgeClass(paymentStatus) %>">
                                        <%= paymentStatus %>
                                    </span>
                                </td>

                                <td>
                                    <%= paidAt.trim().isEmpty() ? "-" : paidAt %>
                                </td>

                                <td>
                                    <%= createdAt.trim().isEmpty() ? "-" : createdAt %>
                                </td>

                                <td>
                                    <form class="status-form"
                                          action="<%= payments_contextPath %>/admin"
                                          method="post"
                                          onsubmit="return confirm('Update this payment status?');">

                                        <input type="hidden" name="action" value="updatePaymentStatus">
                                        <input type="hidden" name="paymentId" value="<%= paymentId %>">

                                        <select name="status">
                                            <option value="PENDING" <%= selected("PENDING", paymentStatus) %>>PENDING</option>
                                            <option value="PAID" <%= selected("PAID", paymentStatus) %>>PAID</option>
                                            <option value="FAILED" <%= selected("FAILED", paymentStatus) %>>FAILED</option>
                                            <option value="REFUNDED" <%= selected("REFUNDED", paymentStatus) %>>REFUNDED</option>
                                        </select>

                                        <button type="submit" class="btn btn-success btn-sm">
                                            Save
                                        </button>
                                    </form>
                                </td>

                                <td>
                                    <div class="actions">

                                        <% if (!"PAID".equalsIgnoreCase(paymentStatus)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= payments_contextPath %>/admin?action=markPaymentPaid&paymentId=<%= paymentId %>&id=<%= paymentId %>"
                                               onclick="return confirm('Mark this payment as PAID?');">
                                                Mark Paid
                                            </a>
                                        <% } %>

                                        <% if (!"REFUNDED".equalsIgnoreCase(paymentStatus)) { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= payments_contextPath %>/admin?action=refundPayment&paymentId=<%= paymentId %>&id=<%= paymentId %>"
                                               onclick="return confirm('Refund this payment?');">
                                                Refund
                                            </a>
                                        <% } %>

                                        <% if (!"FAILED".equalsIgnoreCase(paymentStatus)
                                                && !"PAID".equalsIgnoreCase(paymentStatus)
                                                && !"REFUNDED".equalsIgnoreCase(paymentStatus)) { %>
                                            <a class="btn btn-danger btn-sm"
                                               href="<%= payments_contextPath %>/admin?action=cancelPayment&paymentId=<%= paymentId %>&id=<%= paymentId %>"
                                               onclick="return confirm('Mark this payment as FAILED?');">
                                                Mark Failed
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