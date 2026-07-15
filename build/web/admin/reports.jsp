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

    private String moneyFormat(Object value) {
        return String.format("%,.2f", getDoubleValue(value));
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

    private String jsText(Object value) {
        if (value == null) {
            return "";
        }

        String s = value.toString();

        s = s.replace("\\", "\\\\");
        s = s.replace("\"", "\\\"");
        s = s.replace("'", "\\'");
        s = s.replace("\n", "\\n");
        s = s.replace("\r", "");

        return s;
    }

    private String getStringArray(Object value) {
        if (value == null) {
            return "[]";
        }

        if (value instanceof String) {
            String s = value.toString().trim();

            if (s.startsWith("[") && s.endsWith("]")) {
                return s;
            }

            if (s.trim().isEmpty()) {
                return "[]";
            }

            return "[\"" + jsText(s) + "\"]";
        }

        if (value instanceof List) {
            List list = (List) value;
            StringBuffer sb = new StringBuffer();

            sb.append("[");

            for (int i = 0; i < list.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }

                sb.append("\"").append(jsText(list.get(i))).append("\"");
            }

            sb.append("]");

            return sb.toString();
        }

        return "[]";
    }

    private String getNumberArray(Object value) {
        if (value == null) {
            return "[]";
        }

        if (value instanceof String) {
            String s = value.toString().trim();

            if (s.startsWith("[") && s.endsWith("]")) {
                return s;
            }

            if (s.trim().isEmpty()) {
                return "[]";
            }

            return "[" + getDoubleValue(s) + "]";
        }

        if (value instanceof List) {
            List list = (List) value;
            StringBuffer sb = new StringBuffer();

            sb.append("[");

            for (int i = 0; i < list.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }

                sb.append(getDoubleValue(list.get(i)));
            }

            sb.append("]");

            return sb.toString();
        }

        return "[]";
    }

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("COMPLETED".equals(s) || "DELIVERED".equals(s) || "PAID".equals(s) || "ACTIVE".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s) || "ACCEPTED".equals(s) || "PACKING".equals(s)
                || "READY_FOR_DELIVERY".equals(s) || "OUT_FOR_DELIVERY".equals(s)
                || "PROCESSING".equals(s) || "CONFIRMED".equals(s)) {
            return "badge-warning";
        }

        if ("CANCELLED".equals(s) || "FAILED".equals(s) || "REJECTED".equals(s) || "REFUNDED".equals(s)) {
            return "badge-danger";
        }

        return "badge-info";
    }

    private String readable(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "-";
        }

        return value.trim().replace("_", " ");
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

    String dateFrom = request.getParameter("dateFrom");
    String dateTo = request.getParameter("dateTo");

    if (dateFrom == null) {
        dateFrom = "";
    }

    if (dateTo == null) {
        dateTo = "";
    }

    int totalFarmers = getIntValue(request.getAttribute("totalFarmers"));
    int totalBuyers = getIntValue(request.getAttribute("totalBuyers"));
    int totalProducts = getIntValue(request.getAttribute("totalProducts"));
    int activeProducts = getIntValue(request.getAttribute("activeProducts"));
    int lowStockProducts = getIntValue(request.getAttribute("lowStockProducts"));

    int totalOrders = getIntValue(request.getAttribute("totalOrders"));
    int pendingOrders = getIntValue(request.getAttribute("pendingOrders"));
    int completedOrders = getIntValue(request.getAttribute("completedOrders"));
    int cancelledOrders = getIntValue(request.getAttribute("cancelledOrders"));

    int totalPayments = getIntValue(request.getAttribute("totalPayments"));
    int totalDeliveries = getIntValue(request.getAttribute("totalDeliveries"));
    int totalReviews = getIntValue(request.getAttribute("totalReviews"));

    double todayRevenue = getDoubleValue(request.getAttribute("todayRevenue"));
    double monthlyRevenue = getDoubleValue(request.getAttribute("monthlyRevenue"));
    double totalRevenue = getDoubleValue(request.getAttribute("totalRevenue"));

    Object monthlyLabelsObj = request.getAttribute("monthlySalesLabels");
    Object monthlyDataObj = request.getAttribute("monthlySalesData");

    if (monthlyLabelsObj == null) {
        monthlyLabelsObj = request.getAttribute("salesLabels");
    }

    if (monthlyDataObj == null) {
        monthlyDataObj = request.getAttribute("salesData");
    }

    Object topProductLabelsObj = request.getAttribute("topProductLabels");
    Object topProductDataObj = request.getAttribute("topProductData");

    Object categoryLabelsObj = request.getAttribute("categoryLabels");
    Object categoryDataObj = request.getAttribute("categoryStockData");

    if (categoryDataObj == null) {
        categoryDataObj = request.getAttribute("categoryData");
    }

    Object categoryProductDataObj = request.getAttribute("categoryProductData");

    Object orderStatusLabelsObj = request.getAttribute("orderStatusLabels");
    Object orderStatusDataObj = request.getAttribute("orderStatusData");

    if (monthlyLabelsObj == null) {
        monthlyLabelsObj = "[\"Jan\",\"Feb\",\"Mar\",\"Apr\",\"May\",\"Jun\"]";
    }

    if (monthlyDataObj == null) {
        monthlyDataObj = "[0,0,0,0,0,0]";
    }

    if (topProductLabelsObj == null) {
        topProductLabelsObj = "[\"No Data\"]";
    }

    if (topProductDataObj == null) {
        topProductDataObj = "[0]";
    }

    if (categoryLabelsObj == null) {
        categoryLabelsObj = "[\"No Data\"]";
    }

    if (categoryDataObj == null) {
        categoryDataObj = "[0]";
    }

    if (categoryProductDataObj == null) {
        categoryProductDataObj = "[0]";
    }

    if (orderStatusLabelsObj == null) {
        orderStatusLabelsObj = "[\"Pending\",\"Completed\",\"Cancelled\"]";
    }

    if (orderStatusDataObj == null) {
        orderStatusDataObj = "[" + pendingOrders + "," + completedOrders + "," + cancelledOrders + "]";
    }

    Object recentOrdersObj = request.getAttribute("recentOrders");

    if (recentOrdersObj == null) {
        recentOrdersObj = request.getAttribute("latestOrders");
    }

    List recentOrders = null;

    if (recentOrdersObj != null && recentOrdersObj instanceof List) {
        recentOrders = (List) recentOrdersObj;
    }

    request.setAttribute("pageTitle", "Reports");
    request.setAttribute("pageSubtitle", "View sales, orders, products, users, and system reports");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reports - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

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

        .top-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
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
            grid-template-columns: 1fr 1fr auto auto;
            gap: 12px;
            align-items: end;
        }

        .form-group label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 6px;
        }

        .form-group input {
            width: 100%;
            box-sizing: border-box;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
        }

        .form-group input:focus {
            border-color: #16a34a;
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15);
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

        .btn-info {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-info:hover {
            background: #0369a1;
        }

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 25px;
        }

        .summary-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 21px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
            border-left: 6px solid #16a34a;
        }

        .summary-card.blue {
            border-left-color: #0284c7;
        }

        .summary-card.orange {
            border-left-color: #f59e0b;
        }

        .summary-card.red {
            border-left-color: #dc2626;
        }

        .summary-card.purple {
            border-left-color: #7c3aed;
        }

        .summary-card h3 {
            margin: 0;
            color: #6b7280;
            font-size: 14px;
        }

        .summary-card strong {
            display: block;
            margin-top: 10px;
            color: #14532d;
            font-size: 27px;
        }

        .summary-card span {
            display: block;
            margin-top: 7px;
            color: #6b7280;
            font-size: 13px;
        }

        .chart-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
            margin-bottom: 25px;
        }

        .chart-card,
        .table-card,
        .report-note {
            background: #ffffff;
            border-radius: 16px;
            padding: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .chart-header,
        .table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 18px;
        }

        .chart-header h3,
        .table-header h3 {
            margin: 0;
            font-size: 20px;
            color: #14532d;
        }

        .chart-header span,
        .table-header span {
            color: #6b7280;
            font-size: 13px;
        }

        .chart-box {
            height: 310px;
            position: relative;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 950px;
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
            vertical-align: middle;
        }

        .data-table tr:hover {
            background: #f9fafb;
        }

        .money {
            font-weight: bold;
            color: #14532d;
        }

        .order-title {
            font-weight: bold;
            color: #111827;
            display: block;
            margin-bottom: 4px;
        }

        .order-sub {
            color: #6b7280;
            display: block;
            font-size: 12px;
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

        .report-note {
            border-left: 6px solid #16a34a;
            color: #374151;
            font-size: 14px;
            line-height: 1.7;
        }

        .empty-row {
            text-align: center;
            padding: 35px;
            color: #6b7280;
        }

        @media(max-width: 1150px) {
            .summary-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .chart-grid {
                grid-template-columns: 1fr;
            }
        }

        @media(max-width: 800px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .top-actions,
            .top-actions .btn {
                width: 100%;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .summary-grid {
                grid-template-columns: 1fr;
            }

            .chart-card,
            .table-card,
            .report-note {
                padding: 15px;
            }
        }

        @media print {
            .top-actions,
            .filter-card,
            .admin-sidebar,
            .sidebar {
                display: none !important;
            }

            body {
                background: #ffffff;
            }

            .page-content {
                padding: 0;
            }

            .summary-card,
            .chart-card,
            .table-card,
            .report-note,
            .top-panel {
                box-shadow: none;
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
                <h2>System Reports</h2>
                <p>Analyze marketplace sales, orders, products, users, deliveries, payments, reviews, and revenue.</p>
            </div>

            <div class="top-actions">
                <a href="<%= contextPath %>/admin?action=dashboard" class="btn btn-light">
                    Dashboard
                </a>

                <a href="<%= contextPath %>/admin?action=reports" class="btn btn-light">
                    Refresh
                </a>

                <a href="#" class="btn btn-info" onclick="window.print(); return false;">
                    Print Report
                </a>
            </div>
        </div>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="reports">

                <div class="form-group">
                    <label>From Date</label>
                    <input type="date" name="dateFrom" value="<%= text(dateFrom) %>">
                </div>

                <div class="form-group">
                    <label>To Date</label>
                    <input type="date" name="dateTo" value="<%= text(dateTo) %>">
                </div>

                <button type="submit" class="btn btn-primary">
                    Generate
                </button>

                <a href="<%= contextPath %>/admin?action=reports" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="summary-grid">

            <div class="summary-card">
                <h3>Total Revenue</h3>
                <strong>Rs. <%= moneyFormat(totalRevenue) %></strong>
                <span>Paid payments in selected period</span>
            </div>

            <div class="summary-card blue">
                <h3>Monthly Revenue</h3>
                <strong>Rs. <%= moneyFormat(monthlyRevenue) %></strong>
                <span>Current month paid revenue</span>
            </div>

            <div class="summary-card orange">
                <h3>Today Revenue</h3>
                <strong>Rs. <%= moneyFormat(todayRevenue) %></strong>
                <span>Today paid revenue</span>
            </div>

            <div class="summary-card purple">
                <h3>Total Orders</h3>
                <strong><%= totalOrders %></strong>
                <span>Completed: <%= completedOrders %> | Pending: <%= pendingOrders %></span>
            </div>

            <div class="summary-card">
                <h3>Total Farmers</h3>
                <strong><%= totalFarmers %></strong>
                <span>Registered farmer accounts</span>
            </div>

            <div class="summary-card blue">
                <h3>Total Buyers</h3>
                <strong><%= totalBuyers %></strong>
                <span>Registered buyer accounts</span>
            </div>

            <div class="summary-card">
                <h3>Total Products</h3>
                <strong><%= totalProducts %></strong>
                <span>Active products: <%= activeProducts %></span>
            </div>

            <div class="summary-card red">
                <h3>Low Stock Products</h3>
                <strong><%= lowStockProducts %></strong>
                <span>Products below reorder level</span>
            </div>

            <div class="summary-card blue">
                <h3>Total Payments</h3>
                <strong><%= totalPayments %></strong>
                <span>All payment records</span>
            </div>

            <div class="summary-card purple">
                <h3>Total Deliveries</h3>
                <strong><%= totalDeliveries %></strong>
                <span>All delivery records</span>
            </div>

            <div class="summary-card orange">
                <h3>Total Reviews</h3>
                <strong><%= totalReviews %></strong>
                <span>Buyer feedback and ratings</span>
            </div>

            <div class="summary-card">
                <h3>Cancelled Orders</h3>
                <strong><%= cancelledOrders %></strong>
                <span>Cancelled or rejected orders</span>
            </div>

        </div>

        <div class="chart-grid">

            <div class="chart-card">
                <div class="chart-header">
                    <div>
                        <h3>Sales Trend</h3>
                        <span>Monthly revenue performance</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="salesTrendChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="chart-header">
                    <div>
                        <h3>Top Products</h3>
                        <span>Best performing products</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="topProductChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="chart-header">
                    <div>
                        <h3>Category Stock</h3>
                        <span>Stock quantity by category</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="categoryStockChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="chart-header">
                    <div>
                        <h3>Category Products</h3>
                        <span>Product count by category</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="categoryProductChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="chart-header">
                    <div>
                        <h3>Order Status</h3>
                        <span>Order progress summary</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="orderStatusChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="chart-header">
                    <div>
                        <h3>Marketplace Summary</h3>
                        <span>Products, users, orders, payments, and deliveries</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="summaryChart"></canvas>
                </div>
            </div>

        </div>

        <div class="table-card">
            <div class="table-header">
                <div>
                    <h3>Recent Orders</h3>
                    <span>Latest order activity</span>
                </div>

                <a href="<%= contextPath %>/admin?action=orders" class="btn btn-primary">
                    View All Orders
                </a>
            </div>

            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Order</th>
                            <th>Buyer</th>
                            <th>Total Amount</th>
                            <th>Order Status</th>
                            <th>Payment Status</th>
                            <th>Order Date</th>
                        </tr>
                    </thead>

                    <tbody>
                        <% if (recentOrders == null || recentOrders.isEmpty()) { %>

                            <tr>
                                <td colspan="7" class="empty-row">
                                    No recent order records available.
                                </td>
                            </tr>

                        <% } else { %>

                            <%
                                for (int i = 0; i < recentOrders.size(); i++) {
                                    Object order = recentOrders.get(i);

                                    Object orderIdObj = getAnyValue(order, new String[]{
                                            "orderId", "order_id", "id"
                                    });

                                    String orderId = orderIdObj == null ? "" : orderIdObj.toString();

                                    String orderNumber = text(getAnyValue(order, new String[]{
                                            "orderNumber", "order_number", "orderNo", "order_no", "invoiceNo", "invoice_no"
                                    }));

                                    if (orderNumber.trim().isEmpty()) {
                                        orderNumber = "ORD-" + orderId;
                                    }

                                    String buyerName = text(getAnyValue(order, new String[]{
                                            "buyerName", "buyer_name", "customerName", "customer_name", "fullName", "full_name"
                                    }));

                                    Object totalAmountObj = getAnyValue(order, new String[]{
                                            "totalAmount", "total_amount", "grandTotal", "grand_total", "netAmount", "net_amount", "amount"
                                    });

                                    String orderStatus = text(getAnyValue(order, new String[]{
                                            "orderStatus", "order_status", "status"
                                    }));

                                    if (orderStatus.trim().isEmpty()) {
                                        orderStatus = "PENDING";
                                    }

                                    String paymentStatus = text(getAnyValue(order, new String[]{
                                            "paymentStatus", "payment_status"
                                    }));

                                    if (paymentStatus.trim().isEmpty()) {
                                        paymentStatus = "-";
                                    }

                                    String orderDate = text(getAnyValue(order, new String[]{
                                            "orderDate", "order_date", "createdAt", "created_at"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="order-title"><%= orderNumber %></span>

                                    <% if (!orderId.trim().isEmpty()) { %>
                                        <span class="order-sub">Order ID: <%= text(orderId) %></span>
                                    <% } %>
                                </td>

                                <td><%= buyerName.trim().isEmpty() ? "-" : buyerName %></td>

                                <td class="money">
                                    Rs. <%= moneyFormat(totalAmountObj) %>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(orderStatus) %>">
                                        <%= readable(orderStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(paymentStatus) %>">
                                        <%= readable(paymentStatus) %>
                                    </span>
                                </td>

                                <td><%= orderDate.trim().isEmpty() ? "-" : orderDate %></td>
                            </tr>

                            <% } %>

                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <br>

        <div class="report-note">
            <strong>Report Summary:</strong>
            This page shows important AgriLink LK marketplace performance details.
            Revenue is calculated using <strong>PAID</strong> payment records.
            Use date filters to generate selected period reports.
        </div>

    </div>

</div>

<script>
    var monthlyLabels = <%= getStringArray(monthlyLabelsObj) %>;
    var monthlyData = <%= getNumberArray(monthlyDataObj) %>;

    var topProductLabels = <%= getStringArray(topProductLabelsObj) %>;
    var topProductData = <%= getNumberArray(topProductDataObj) %>;

    var categoryLabels = <%= getStringArray(categoryLabelsObj) %>;
    var categoryStockData = <%= getNumberArray(categoryDataObj) %>;
    var categoryProductData = <%= getNumberArray(categoryProductDataObj) %>;

    var orderStatusLabels = <%= getStringArray(orderStatusLabelsObj) %>;
    var orderStatusData = <%= getNumberArray(orderStatusDataObj) %>;

    function createCharts() {
        if (typeof Chart === "undefined") {
            return;
        }

        var salesCanvas = document.getElementById("salesTrendChart");
        var topProductCanvas = document.getElementById("topProductChart");
        var categoryStockCanvas = document.getElementById("categoryStockChart");
        var categoryProductCanvas = document.getElementById("categoryProductChart");
        var orderStatusCanvas = document.getElementById("orderStatusChart");
        var summaryCanvas = document.getElementById("summaryChart");

        if (salesCanvas) {
            new Chart(salesCanvas, {
                type: "line",
                data: {
                    labels: monthlyLabels,
                    datasets: [{
                        label: "Revenue",
                        data: monthlyData,
                        borderWidth: 3,
                        tension: 0.35,
                        fill: false
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        if (topProductCanvas) {
            new Chart(topProductCanvas, {
                type: "bar",
                data: {
                    labels: topProductLabels,
                    datasets: [{
                        label: "Sales Quantity",
                        data: topProductData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    indexAxis: "y",
                    scales: {
                        x: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        if (categoryStockCanvas) {
            new Chart(categoryStockCanvas, {
                type: "bar",
                data: {
                    labels: categoryLabels,
                    datasets: [{
                        label: "Stock Quantity",
                        data: categoryStockData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        if (categoryProductCanvas) {
            new Chart(categoryProductCanvas, {
                type: "bar",
                data: {
                    labels: categoryLabels,
                    datasets: [{
                        label: "Product Count",
                        data: categoryProductData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        if (orderStatusCanvas) {
            new Chart(orderStatusCanvas, {
                type: "doughnut",
                data: {
                    labels: orderStatusLabels,
                    datasets: [{
                        label: "Orders",
                        data: orderStatusData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });
        }

        if (summaryCanvas) {
            new Chart(summaryCanvas, {
                type: "polarArea",
                data: {
                    labels: [
                        "Farmers",
                        "Buyers",
                        "Products",
                        "Orders",
                        "Payments",
                        "Deliveries",
                        "Reviews"
                    ],
                    datasets: [{
                        label: "Marketplace Summary",
                        data: [
                            <%= totalFarmers %>,
                            <%= totalBuyers %>,
                            <%= totalProducts %>,
                            <%= totalOrders %>,
                            <%= totalPayments %>,
                            <%= totalDeliveries %>,
                            <%= totalReviews %>
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });
        }
    }

    createCharts();
</script>

</body>
</html>