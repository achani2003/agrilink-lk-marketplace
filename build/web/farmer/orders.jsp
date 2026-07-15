<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.Locale"%>

<%!
    private String safe(Object value) {
        if (value == null) {
            return "";
        }

        String text = value.toString();

        return text.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private boolean blank(Object value) {
        return value == null || value.toString().trim().length() == 0;
    }

    private String getString(Map<String, Object> row, String key) {
        try {
            Object value = row.get(key);
            return value == null ? "" : value.toString();
        } catch (Exception e) {
            return "";
        }
    }

    private int getInt(Map<String, Object> row, String key) {
        try {
            Object value = row.get(key);

            if (value == null) {
                return 0;
            }

            if (value instanceof Number) {
                return ((Number) value).intValue();
            }

            return Integer.parseInt(value.toString());
        } catch (Exception e) {
            return 0;
        }
    }

    private double getDouble(Map<String, Object> row, String key) {
        try {
            Object value = row.get(key);

            if (value == null) {
                return 0.0;
            }

            if (value instanceof Number) {
                return ((Number) value).doubleValue();
            }

            return Double.parseDouble(value.toString());
        } catch (Exception e) {
            return 0.0;
        }
    }

    private String money(Object value) {
        try {
            double amount = 0.0;

            if (value instanceof Number) {
                amount = ((Number) value).doubleValue();
            } else if (value != null) {
                amount = Double.parseDouble(value.toString());
            }

            return String.format(Locale.US, "%,.2f", amount);
        } catch (Exception e) {
            return "0.00";
        }
    }

    private String dateText(Object value) {
        if (value == null) {
            return "-";
        }

        String text = value.toString();

        if (text.length() >= 19) {
            return text.substring(0, 19);
        }

        return text;
    }

    private String badgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("ACCEPTED".equals(status)) {
            return "badge-blue";
        }

        if ("OUT_FOR_DELIVERY".equals(status)) {
            return "badge-purple";
        }

        if ("DELIVERED".equals(status) || "PAID".equals(status)) {
            return "badge-green";
        }

        if ("REJECTED".equals(status)
                || "CANCELLED".equals(status)
                || "FAILED".equals(status)
                || "REFUNDED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().length() == 0) {
            return "PENDING";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }

    private boolean containsIgnoreCase(String text, String keyword) {
        if (keyword == null || keyword.trim().length() == 0) {
            return true;
        }

        if (text == null) {
            return false;
        }

        return text.toLowerCase().contains(keyword.toLowerCase());
    }

    private boolean matchesKeyword(Map<String, Object> order, String keyword) {
        if (keyword == null || keyword.trim().length() == 0) {
            return true;
        }

        String data = getString(order, "order_no") + " "
                + getString(order, "buyer_name") + " "
                + getString(order, "buyer_email") + " "
                + getString(order, "buyer_phone") + " "
                + getString(order, "district") + " "
                + getString(order, "city") + " "
                + getString(order, "delivery_address") + " "
                + getString(order, "payment_method") + " "
                + getString(order, "payment_status") + " "
                + getString(order, "order_status") + " "
                + getString(order, "notes");

        return containsIgnoreCase(data, keyword);
    }

    private boolean matchesFilter(String value, String filter) {
        if (filter == null || filter.trim().length() == 0) {
            return true;
        }

        if (value == null) {
            return false;
        }

        return value.trim().equalsIgnoreCase(filter.trim());
    }

    private String selected(String current, String option) {
        if (current != null && current.equalsIgnoreCase(option)) {
            return "selected=\"selected\"";
        }

        return "";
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

    if (!"FARMER".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    List<Map<String, Object>> orderList = null;

    try {
        orderList = (List<Map<String, Object>>) request.getAttribute("orderList");
    } catch (Exception e) {
        orderList = null;
    }

    if (orderList == null) {
        response.sendRedirect(contextPath + "/farmer?action=orders");
        return;
    }

    String fullName = session.getAttribute("fullName") == null
            ? "Farmer"
            : session.getAttribute("fullName").toString();

    if (fullName.trim().length() == 0) {
        fullName = "Farmer";
    }

    String keyword = request.getParameter("keyword");
    String statusFilter = request.getParameter("status");
    String paymentFilter = request.getParameter("paymentStatus");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (paymentFilter == null) {
        paymentFilter = "";
    }

    keyword = keyword.trim();
    statusFilter = statusFilter.trim();
    paymentFilter = paymentFilter.trim();

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    List<Map<String, Object>> filteredOrders = new ArrayList<Map<String, Object>>();

    int pendingCount = 0;
    int acceptedCount = 0;
    int deliveryCount = 0;
    int deliveredCount = 0;
    int rejectedCount = 0;

    double totalFarmerAmount = 0.0;

    for (Map<String, Object> order : orderList) {
        String orderStatus = getString(order, "order_status");
        String paymentStatus = getString(order, "payment_status");

        if ("PENDING".equalsIgnoreCase(orderStatus)) {
            pendingCount++;
        } else if ("ACCEPTED".equalsIgnoreCase(orderStatus)) {
            acceptedCount++;
        } else if ("OUT_FOR_DELIVERY".equalsIgnoreCase(orderStatus)) {
            deliveryCount++;
        } else if ("DELIVERED".equalsIgnoreCase(orderStatus)) {
            deliveredCount++;
        } else if ("REJECTED".equalsIgnoreCase(orderStatus)
                || "CANCELLED".equalsIgnoreCase(orderStatus)) {
            rejectedCount++;
        }

        totalFarmerAmount += getDouble(order, "farmer_order_total");

        if (matchesKeyword(order, keyword)
                && matchesFilter(orderStatus, statusFilter)
                && matchesFilter(paymentStatus, paymentFilter)) {
            filteredOrders.add(order);
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Farmer Orders - AgriLink LK</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <style>
        :root {
            --sidebar-width: 270px;
            --primary-green: #16a34a;
            --dark-green: #047857;
            --page-bg: #f5f7fb;
            --text-dark: #0f172a;
            --text-muted: #64748b;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.13), transparent 30%),
                radial-gradient(circle at bottom right, rgba(59, 130, 246, 0.09), transparent 28%),
                var(--page-bg);
            color: var(--text-dark);
        }

        .farmer-main-content {
            margin-left: var(--sidebar-width);
            min-height: 100vh;
        }

        .page-shell {
            padding: 24px 32px;
        }

        .hero-section {
            position: relative;
            overflow: hidden;
            border-radius: 28px;
            padding: 30px 34px;
            margin-bottom: 24px;
            color: #fff;
            background:
                radial-gradient(circle at 95% 10%, rgba(255, 255, 255, 0.16), transparent 20%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(22, 163, 74, 0.92)),
                url("https://images.unsplash.com/photo-1601593768791-7717d08a6165?auto=format&fit=crop&w=1400&q=80");
            background-size: cover;
            background-position: center;
            box-shadow: 0 18px 40px rgba(6, 95, 70, 0.20);
        }

        .hero-section::after {
            content: "";
            position: absolute;
            width: 250px;
            height: 250px;
            right: -85px;
            top: -85px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.12);
        }

        .hero-content {
            position: relative;
            z-index: 2;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            margin-bottom: 14px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.22);
            font-size: 12px;
            font-weight: 800;
        }

        .hero-section h1 {
            margin: 0;
            font-size: clamp(2rem, 4vw, 2.5rem);
            font-weight: 900;
            letter-spacing: -0.7px;
        }

        .hero-section p {
            max-width: 760px;
            margin: 10px 0 0;
            color: #dcfce7;
            font-size: 14px;
            line-height: 1.6;
        }

        .hero-btn {
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 11px 15px;
            transition: 0.2s ease;
        }

        .hero-btn:hover {
            transform: translateY(-2px);
        }

        .btn-white {
            background: #fff;
            color: #065f46;
            border: none;
        }

        .btn-white:hover {
            background: #f8fafc;
            color: #047857;
        }

        .btn-glass {
            background: rgba(255, 255, 255, 0.13);
            color: #fff;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-glass:hover {
            background: rgba(255, 255, 255, 0.22);
            color: #fff;
        }

        .stat-card {
            height: 100%;
            min-height: 125px;
            padding: 18px;
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            background: rgba(255, 255, 255, 0.96);
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.06);
        }

        .stat-icon {
            width: 44px;
            height: 44px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 12px;
            border-radius: 15px;
            background: #dcfce7;
            color: var(--dark-green);
            font-size: 20px;
        }

        .stat-icon.orange {
            background: #ffedd5;
            color: #ea580c;
        }

        .stat-icon.blue {
            background: #dbeafe;
            color: #2563eb;
        }

        .stat-icon.purple {
            background: #ede9fe;
            color: #7c3aed;
        }

        .stat-icon.green {
            background: #dcfce7;
            color: #166534;
        }

        .stat-icon.gold {
            background: #fef3c7;
            color: #b45309;
        }

        .stat-title {
            color: var(--text-muted);
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.35px;
        }

        .stat-value {
            margin-top: 5px;
            color: var(--text-dark);
            font-size: 24px;
            font-weight: 900;
            letter-spacing: -0.5px;
        }

        .content-card {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid rgba(226, 232, 240, 0.95);
            border-radius: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
        }

        .section-title {
            margin: 0;
            font-size: 20px;
            font-weight: 800;
            color: var(--text-dark);
        }

        .section-subtitle {
            margin: 5px 0 0;
            color: var(--text-muted);
            font-size: 12px;
            line-height: 1.5;
        }

        .count-pill {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 9px 13px;
            border-radius: 999px;
            background: #ecfdf5;
            color: var(--dark-green);
            border: 1px solid #bbf7d0;
            font-weight: 800;
            font-size: 12px;
        }

        .filter-box {
            padding: 16px;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            background: #f8fafc;
        }

        .form-label {
            margin-bottom: 7px;
            color: #374151;
            font-size: 12px;
            font-weight: 800;
        }

        .form-control,
        .form-select {
            min-height: 44px;
            border-radius: 14px;
            border-color: #d1d5db;
            font-size: 13px;
            color: var(--text-dark);
        }

        .form-control:focus,
        .form-select:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 0.25rem rgba(34, 197, 94, 0.12);
        }

        .btn-app {
            min-height: 44px;
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 10px 15px;
        }

        .btn-search {
            border: none;
            color: #fff;
            background: linear-gradient(135deg, #16a34a, #22c55e);
        }

        .btn-search:hover {
            color: #fff;
            background: linear-gradient(135deg, #15803d, #16a34a);
        }

        .orders-table-wrap {
            overflow-x: auto;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            background: #fff;
        }

        .orders-table {
            width: 100%;
            min-width: 1180px;
            margin: 0;
        }

        .orders-table thead th {
            padding: 12px;
            border-bottom: 1px solid #d1fae5;
            background: #f0fdf4;
            color: #166534;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            white-space: nowrap;
        }

        .orders-table tbody td {
            padding: 13px 12px;
            border-bottom-color: #f1f5f9;
            color: #374151;
            font-size: 13px;
            vertical-align: top;
        }

        .orders-table tbody tr:hover {
            background: #fafafa;
        }

        .order-no {
            margin-bottom: 4px;
            color: #064e3b;
            font-size: 14px;
            font-weight: 900;
        }

        .buyer-name {
            margin-bottom: 4px;
            color: var(--text-dark);
            font-size: 13px;
            font-weight: 900;
        }

        .small-text {
            color: var(--text-muted);
            font-size: 11px;
            line-height: 1.65;
        }

        .main-amount {
            margin-bottom: 4px;
            color: var(--text-dark);
            font-size: 14px;
            font-weight: 900;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 5px 9px;
            border-radius: 999px;
            font-size: 10px;
            font-weight: 900;
            white-space: nowrap;
        }

        .badge-green {
            background: #dcfce7;
            color: #166534;
        }

        .badge-orange {
            background: #ffedd5;
            color: #9a3412;
        }

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-purple {
            background: #ede9fe;
            color: #5b21b6;
        }

        .badge-red {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .empty-state {
            padding: 50px 20px;
            text-align: center;
            color: var(--text-muted);
        }

        .empty-icon {
            margin-bottom: 12px;
            font-size: 52px;
        }

        .empty-title {
            margin-bottom: 6px;
            color: var(--text-dark);
            font-size: 18px;
            font-weight: 900;
        }

        .empty-text {
            font-size: 13px;
            line-height: 1.6;
        }

        @media (max-width: 991.98px) {
            .farmer-main-content {
                margin-left: 0;
            }

            .page-shell {
                padding: 18px;
                padding-top: 76px;
            }
        }

        @media (max-width: 767.98px) {
            .page-shell {
                padding: 14px;
                padding-top: 72px;
            }

            .hero-section {
                padding: 24px 20px;
                border-radius: 22px;
            }

            .content-card {
                border-radius: 20px;
            }

            .hero-actions .btn,
            .filter-actions .btn {
                width: 100%;
            }
        }

        @media (max-width: 479.98px) {
            .page-shell {
                padding-left: 10px;
                padding-right: 10px;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/farmer-farmer-sidebar.jsp" />

<div class="farmer-main-content">
    <main class="page-shell">

        <section class="hero-section">
            <div class="hero-content">

                <div class="row align-items-center g-4">
                    <div class="col-12 col-xl">

                        <div class="hero-badge">
                            <i class="bi bi-box-seam"></i>
                            Farmer Orders
                        </div>

                        <h1>Manage Orders</h1>

                        <p>
                            Welcome, <%= safe(fullName) %>. View buyer orders, payment status,
                            delivery address, and your product income from each order.
                        </p>

                    </div>

                    <div class="col-12 col-xl-auto">
                        <div class="hero-actions d-flex flex-column flex-sm-row flex-xl-column flex-xxl-row gap-2">

                            <a class="btn hero-btn btn-white"
                               href="<%= contextPath %>/farmer?action=dashboard">
                                <i class="bi bi-house-door"></i>
                                Dashboard
                            </a>

                            <a class="btn hero-btn btn-glass"
                               href="<%= contextPath %>/farmer?action=products">
                                <i class="bi bi-basket2"></i>
                                My Products
                            </a>

                            <a class="btn hero-btn btn-glass"
                               href="<%= contextPath %>/farmer?action=deliveries">
                                <i class="bi bi-truck"></i>
                                Deliveries
                            </a>

                        </div>
                    </div>
                </div>

            </div>
        </section>

        <section class="mb-4">
            <div class="row g-3">

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="bi bi-list-ul"></i>
                        </div>
                        <div class="stat-title">All Orders</div>
                        <div class="stat-value"><%= orderList.size() %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon orange">
                            <i class="bi bi-hourglass-split"></i>
                        </div>
                        <div class="stat-title">Pending</div>
                        <div class="stat-value"><%= pendingCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon blue">
                            <i class="bi bi-check-circle-fill"></i>
                        </div>
                        <div class="stat-title">Accepted</div>
                        <div class="stat-value"><%= acceptedCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon purple">
                            <i class="bi bi-truck"></i>
                        </div>
                        <div class="stat-title">Out For Delivery</div>
                        <div class="stat-value"><%= deliveryCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon green">
                            <i class="bi bi-flag-fill"></i>
                        </div>
                        <div class="stat-title">Delivered</div>
                        <div class="stat-value"><%= deliveredCount %></div>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl">
                    <div class="stat-card">
                        <div class="stat-icon gold">
                            <i class="bi bi-cash-stack"></i>
                        </div>
                        <div class="stat-title">Total Farmer Amount</div>
                        <div class="stat-value fs-5">
                            Rs. <%= String.format(Locale.US, "%,.2f", totalFarmerAmount) %>
                        </div>
                    </div>
                </div>

            </div>
        </section>

        <section class="content-card p-3 p-md-4">

            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-start gap-3 mb-4">

                <div>
                    <h2 class="section-title">Order List</h2>
                    <p class="section-subtitle">
                        Showing orders that contain your products.
                        Use View Details to accept, reject, or mark individual items as delivered.
                    </p>
                </div>

                <div class="count-pill align-self-start">
                    <i class="bi bi-search"></i>
                    Showing <%= filteredOrders.size() %> of <%= orderList.size() %>
                </div>

            </div>

            <% if ("item_updated".equals(success)) { %>
                <div class="alert alert-success border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Order item status updated successfully.
                </div>
            <% } else if (success != null) { %>
                <div class="alert alert-success border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Action completed successfully.
                </div>
            <% } %>

            <% if ("invalid_item".equals(error)) { %>
                <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    Invalid order item.
                </div>
            <% } else if ("invalid_status".equals(error)) { %>
                <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    Invalid order status.
                </div>
            <% } else if ("item_update_failed".equals(error)) { %>
                <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-x-circle-fill me-2"></i>
                    Order item update failed. Please try again.
                </div>
            <% } else if (error != null) { %>
                <div class="alert alert-danger border-0 rounded-4 fw-bold small" role="alert">
                    <i class="bi bi-x-circle-fill me-2"></i>
                    Something went wrong. Please try again.
                </div>
            <% } %>

            <div class="filter-box mb-4">

                <form action="<%= contextPath %>/farmer"
                      method="get"
                      class="row g-3 align-items-end">

                    <input type="hidden" name="action" value="orders">

                    <div class="col-12 col-lg-5">
                        <label class="form-label" for="keyword">Search</label>

                        <div class="input-group">
                            <span class="input-group-text bg-white border-end-0 rounded-start-4">
                                <i class="bi bi-search text-secondary"></i>
                            </span>

                            <input type="text"
                                   name="keyword"
                                   id="keyword"
                                   class="form-control border-start-0"
                                   value="<%= safe(keyword) %>"
                                   placeholder="Search order no, buyer, phone, city, payment...">
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-2">
                        <label class="form-label" for="status">Order Status</label>

                        <select name="status"
                                id="status"
                                class="form-select">
                            <option value="">All Status</option>
                            <option value="PENDING" <%= selected(statusFilter, "PENDING") %>>PENDING</option>
                            <option value="ACCEPTED" <%= selected(statusFilter, "ACCEPTED") %>>ACCEPTED</option>
                            <option value="OUT_FOR_DELIVERY" <%= selected(statusFilter, "OUT_FOR_DELIVERY") %>>OUT FOR DELIVERY</option>
                            <option value="DELIVERED" <%= selected(statusFilter, "DELIVERED") %>>DELIVERED</option>
                            <option value="REJECTED" <%= selected(statusFilter, "REJECTED") %>>REJECTED</option>
                            <option value="CANCELLED" <%= selected(statusFilter, "CANCELLED") %>>CANCELLED</option>
                        </select>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-2">
                        <label class="form-label" for="paymentStatus">Payment Status</label>

                        <select name="paymentStatus"
                                id="paymentStatus"
                                class="form-select">
                            <option value="">All Payments</option>
                            <option value="PENDING" <%= selected(paymentFilter, "PENDING") %>>PENDING</option>
                            <option value="PAID" <%= selected(paymentFilter, "PAID") %>>PAID</option>
                            <option value="FAILED" <%= selected(paymentFilter, "FAILED") %>>FAILED</option>
                            <option value="REFUNDED" <%= selected(paymentFilter, "REFUNDED") %>>REFUNDED</option>
                        </select>
                    </div>

                    <div class="col-12 col-lg-3">
                        <div class="filter-actions d-flex flex-column flex-sm-row gap-2">

                            <button type="submit"
                                    class="btn btn-search btn-app flex-fill">
                                <i class="bi bi-search me-1"></i>
                                Search
                            </button>

                            <a href="<%= contextPath %>/farmer?action=orders"
                               class="btn btn-outline-secondary btn-app flex-fill">
                                <i class="bi bi-arrow-clockwise me-1"></i>
                                Reset
                            </a>

                        </div>
                    </div>

                </form>

            </div>

            <div class="orders-table-wrap">

                <table class="table orders-table align-middle">
                    <thead>
                    <tr>
                        <th>Order</th>
                        <th>Buyer</th>
                        <th>Delivery Address</th>
                        <th>Your Items</th>
                        <th>Payment</th>
                        <th>Status</th>
                        <th>Order Date</th>
                        <th>Notes</th>
                        <th>Action</th>
                    </tr>
                    </thead>

                    <tbody>

                    <% if (filteredOrders.isEmpty()) { %>

                        <tr>
                            <td colspan="9">
                                <div class="empty-state">
                                    <div class="empty-icon">📭</div>

                                    <div class="empty-title">
                                        No Orders Found
                                    </div>

                                    <div class="empty-text">
                                        No orders match your current search or filter.
                                    </div>
                                </div>
                            </td>
                        </tr>

                    <% } else { %>

                        <%
                            for (Map<String, Object> order : filteredOrders) {
                                int orderId = getInt(order, "order_id");
                                String orderNo = getString(order, "order_no");
                                String buyerName = getString(order, "buyer_name");
                                String buyerEmail = getString(order, "buyer_email");
                                String buyerPhone = getString(order, "buyer_phone");
                                String deliveryAddress = getString(order, "delivery_address");
                                String district = getString(order, "district");
                                String city = getString(order, "city");
                                String notes = getString(order, "notes");
                                String paymentMethod = getString(order, "payment_method");
                                String paymentStatus = getString(order, "payment_status");
                                String orderStatus = getString(order, "order_status");
                                int farmerItemCount = getInt(order, "farmer_item_count");
                        %>

                            <tr>
                                <td>
                                    <div class="order-no">
                                        <%= safe(orderNo) %>
                                    </div>

                                    <div class="small-text">
                                        Order ID: #<%= orderId %><br>
                                        Grand Total: Rs. <%= money(order.get("grand_total")) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="buyer-name">
                                        <%= safe(buyerName) %>
                                    </div>

                                    <div class="small-text">
                                        Email: <%= blank(buyerEmail) ? "-" : safe(buyerEmail) %><br>
                                        Phone: <%= blank(buyerPhone) ? "-" : safe(buyerPhone) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="small-text">
                                        District: <%= blank(district) ? "-" : safe(district) %><br>
                                        City: <%= blank(city) ? "-" : safe(city) %><br>
                                        Address: <%= blank(deliveryAddress) ? "-" : safe(deliveryAddress) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="main-amount">
                                        Rs. <%= money(order.get("farmer_order_total")) %>
                                    </div>

                                    <div class="small-text">
                                        Your item count: <%= farmerItemCount %><br>
                                        Order Total: Rs. <%= money(order.get("total_amount")) %><br>
                                        Delivery Fee: Rs. <%= money(order.get("delivery_fee")) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="small-text mb-1">
                                        Method: <%= blank(paymentMethod) ? "-" : safe(paymentMethod) %>
                                    </div>

                                    <span class="status-badge <%= badgeClass(paymentStatus) %>">
                                        <%= statusText(paymentStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="status-badge <%= badgeClass(orderStatus) %>">
                                        <%= statusText(orderStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <div class="small-text">
                                        <%= safe(dateText(order.get("created_at"))) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="small-text">
                                        <%= blank(notes) ? "-" : safe(notes) %>
                                    </div>
                                </td>

                                <td>
                                    <a class="btn btn-primary btn-sm rounded-3 fw-bold"
                                       href="<%= contextPath %>/farmer?action=orderDetails&orderId=<%= orderId %>">
                                        <i class="bi bi-eye me-1"></i>
                                        View Details
                                    </a>
                                </td>
                            </tr>

                        <%
                            }
                        %>

                    <% } %>

                    </tbody>
                </table>

            </div>

        </section>

    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>