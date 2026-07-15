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
                || "FAILED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "PENDING";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }

    private boolean containsIgnoreCase(String text, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        if (text == null) {
            return false;
        }

        return text.toLowerCase().contains(keyword.toLowerCase());
    }

    private boolean matchesKeyword(Map<String, Object> delivery, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(delivery, "order_no") + " "
                + getString(delivery, "buyer_name") + " "
                + getString(delivery, "buyer_phone") + " "
                + getString(delivery, "delivery_address") + " "
                + getString(delivery, "district") + " "
                + getString(delivery, "city") + " "
                + getString(delivery, "order_status") + " "
                + getString(delivery, "payment_status");

        return containsIgnoreCase(data, keyword);
    }

    private boolean matchesFilter(String value, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        if (value == null) {
            return false;
        }

        return value.trim().equalsIgnoreCase(filter.trim());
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

    List<Map<String, Object>> deliveryList =
            (List<Map<String, Object>>) request.getAttribute("deliveryList");

    if (deliveryList == null) {
        response.sendRedirect(contextPath + "/farmer?action=deliveries");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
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

    List<Map<String, Object>> filteredDeliveries = new ArrayList<Map<String, Object>>();

    int acceptedCount = 0;
    int deliveredCount = 0;
    int paidCount = 0;
    double deliveryAmount = 0.0;

    for (Map<String, Object> delivery : deliveryList) {
        String orderStatus = getString(delivery, "order_status");
        String paymentStatus = getString(delivery, "payment_status");

        if ("ACCEPTED".equalsIgnoreCase(orderStatus)) {
            acceptedCount++;
        }

        if ("DELIVERED".equalsIgnoreCase(orderStatus)) {
            deliveredCount++;
        }

        if ("PAID".equalsIgnoreCase(paymentStatus)) {
            paidCount++;
        }

        deliveryAmount += getDouble(delivery, "farmer_order_total");

        if (matchesKeyword(delivery, keyword)
                && matchesFilter(orderStatus, statusFilter)
                && matchesFilter(paymentStatus, paymentFilter)) {
            filteredDeliveries.add(delivery);
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Farmer Deliveries - AgriLink LK</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">


    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.14), transparent 30%),
                radial-gradient(circle at bottom right, rgba(59, 130, 246, 0.10), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .farmer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background:
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(22, 163, 74, 0.92)),
                url("https://images.unsplash.com/photo-1600880292089-90a7e086ee0c?auto=format&fit=crop&w=1400&q=80");
            background-size: cover;
            background-position: center;
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(6, 95, 70, 0.22);
            margin-bottom: 22px;
            position: relative;
            overflow: hidden;
        }

        .hero::after {
            content: "";
            width: 260px;
            height: 260px;
            position: absolute;
            right: -90px;
            top: -90px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.14);
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            flex-wrap: wrap;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 13px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.20);
            font-size: 13px;
            font-weight: 900;
            margin-bottom: 12px;
        }

        .hero h1 {
            margin: 0;
            font-size: 34px;
            letter-spacing: -0.8px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #dcfce7;
            font-size: 14px;
            line-height: 1.6;
            max-width: 740px;
        }

        .hero-actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .btn {
            border: none;
            outline: none;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
            padding: 10px 13px;
            border-radius: 13px;
            font-size: 13px;
            font-weight: 900;
            cursor: pointer;
            transition: 0.2s ease;
            white-space: nowrap;
        }

        .btn-white {
            background: white;
            color: #065f46;
        }

        .btn-white:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 22px rgba(0, 0, 0, 0.16);
        }

        .btn-outline {
            background: rgba(255, 255, 255, 0.12);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-outline:hover {
            background: rgba(255, 255, 255, 0.22);
            transform: translateY(-2px);
        }

        .btn-primary {
            background: #16a34a;
            color: white;
        }

        .btn-primary:hover {
            background: #15803d;
        }

        .btn-blue {
            background: #2563eb;
            color: white;
        }

        .btn-blue:hover {
            background: #1d4ed8;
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
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 22px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.94);
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 18px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.06);
        }

        .stat-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #dcfce7;
            color: #047857;
            font-size: 21px;
            margin-bottom: 12px;
        }

        .stat-title {
            color: #6b7280;
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .stat-value {
            margin-top: 5px;
            color: #111827;
            font-size: 24px;
            font-weight: 950;
            letter-spacing: -0.6px;
        }

        .panel {
            background: rgba(255, 255, 255, 0.95);
            border: 1px solid #e5e7eb;
            border-radius: 26px;
            padding: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 16px;
            flex-wrap: wrap;
            margin-bottom: 18px;
        }

        .panel-title {
            margin: 0;
            font-size: 22px;
            color: #111827;
            letter-spacing: -0.4px;
        }

        .panel-subtitle {
            margin: 6px 0 0;
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
        }

        .count-pill {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 9px 13px;
            border-radius: 999px;
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #bbf7d0;
            font-weight: 900;
            font-size: 13px;
        }

        .filter-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 20px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr auto auto;
            gap: 12px;
            align-items: end;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 7px;
        }

        input,
        select {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 12px 13px;
            outline: none;
            font-size: 14px;
            background: white;
            color: #111827;
            transition: 0.2s ease;
        }

        input:focus,
        select:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .message {
            padding: 13px 15px;
            border-radius: 16px;
            font-size: 14px;
            font-weight: 800;
            margin-bottom: 18px;
        }

        .message-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #bbf7d0;
        }

        .message-error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 980px;
            border-collapse: collapse;
            background: white;
        }

        th {
            background: #f0fdf4;
            color: #166534;
            padding: 14px 14px;
            text-align: left;
            border-bottom: 1px solid #d1fae5;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            white-space: nowrap;
        }

        td {
            padding: 15px 14px;
            border-bottom: 1px solid #f3f4f6;
            color: #374151;
            font-size: 14px;
            vertical-align: top;
        }

        tr:hover {
            background: #fafafa;
        }

        tr:last-child td {
            border-bottom: none;
        }

        .order-no {
            color: #064e3b;
            font-weight: 950;
            font-size: 15px;
        }

        .buyer-name {
            font-weight: 900;
            color: #111827;
            margin-bottom: 4px;
        }

        .small-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.7;
        }

        .main-amount {
            color: #047857;
            font-weight: 950;
            font-size: 16px;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 6px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 950;
            white-space: nowrap;
            margin-bottom: 4px;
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

        .action-stack {
            display: flex;
            flex-direction: column;
            gap: 7px;
        }

        .delivery-card {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 18px;
            padding: 14px;
            color: #166534;
            font-size: 13px;
            font-weight: 800;
            line-height: 1.6;
        }

        .empty-state {
            text-align: center;
            padding: 55px 20px;
            color: #6b7280;
        }

        .empty-icon {
            font-size: 58px;
            margin-bottom: 14px;
        }

        .empty-title {
            color: #111827;
            font-size: 20px;
            font-weight: 950;
            margin-bottom: 6px;
        }

        .empty-text {
            font-size: 14px;
            line-height: 1.6;
        }

        @media (max-width: 1250px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 992px) {
            .farmer-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .farmer-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .filter-form .btn {
                width: 100%;
            }
        }
    
        /* ===== Bootstrap 5 responsive enhancement ===== */
        :root {
            --sidebar-width: 270px;
            --agrilink-green: #16a34a;
            --agrilink-dark-green: #047857;
            --agrilink-bg: #f5f7fb;
        }

        .farmer-main-content {
            margin-left: var(--sidebar-width);
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 24px 32px;
        }

        .hero {
            border-radius: 28px;
            padding: 30px 34px;
        }

        .hero-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            flex-wrap: wrap;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .hero-actions .btn {
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 11px 15px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 14px;
        }

        .stat-card {
            height: 100%;
            min-height: 125px;
            border-radius: 22px;
        }

        .panel {
            border-radius: 24px;
        }

        .filter-box {
            border-radius: 18px;
            padding: 16px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr auto auto;
            gap: 12px;
            align-items: end;
        }

        .filter-form input,
        .filter-form select {
            min-height: 44px;
            border-radius: 14px;
            font-size: 13px;
        }

        .filter-form .btn {
            min-height: 44px;
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 10px 15px;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
            border-radius: 18px;
        }

        table {
            min-width: 1100px;
        }

        .action-stack .btn {
            border-radius: 11px;
            font-weight: 800;
        }

        .delivery-card {
            border-radius: 16px;
        }

        @media (max-width: 1199.98px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 991.98px) {
            .farmer-main-content {
                margin-left: 0 !important;
            }

            .page-wrapper {
                padding: 18px !important;
                padding-top: 76px !important;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 767.98px) {
            .page-wrapper {
                padding: 14px !important;
                padding-top: 72px !important;
            }

            .hero {
                padding: 24px 20px !important;
                border-radius: 22px !important;
            }

            .hero h1 {
                font-size: 26px !important;
            }

            .hero-actions {
                width: 100%;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .filter-form .btn {
                width: 100%;
            }

            .panel {
                padding: 16px !important;
                border-radius: 20px;
            }
        }

        @media (max-width: 479.98px) {
            .page-wrapper {
                padding-left: 10px !important;
                padding-right: 10px !important;
            }
        }

    </style>
</head>

<body>

<jsp:include page="/includes/farmer-farmer-sidebar.jsp" />

<div class="farmer-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">🚚 Farmer Deliveries</div>
                    <h1>Manage Deliveries</h1>
                    <p>
                        Welcome, <%= fullName %>. Track accepted and delivered orders,
                        buyer contact details, delivery addresses, and your delivery income.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=orders">
                        <i class="bi bi-box-seam"></i> Orders
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=payments">
                        <i class="bi bi-credit-card"></i> Payments
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">🚚</div>
                <div class="stat-title">Total Deliveries</div>
                <div class="stat-value"><%= deliveryList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Accepted</div>
                <div class="stat-value"><%= acceptedCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🏁</div>
                <div class="stat-title">Delivered</div>
                <div class="stat-value"><%= deliveredCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💳</div>
                <div class="stat-title">Paid Orders</div>
                <div class="stat-value"><%= paidCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💰</div>
                <div class="stat-title">Delivery Amount</div>
                <div class="stat-value" style="font-size:20px;">
                    Rs. <%= String.format(Locale.US, "%,.2f", deliveryAmount) %>
                </div>
            </div>
        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 class="panel-title">Delivery List</h2>
                    <p class="panel-subtitle">
                        Showing orders with accepted or delivered product items.
                        To mark an item as delivered, open View Details.
                    </p>
                </div>

                <div class="count-pill">
                    🔎 Showing <%= filteredDeliveries.size() %> of <%= deliveryList.size() %>
                </div>
            </div>

            <% if ("item_updated".equals(success)) { %>
                <div class="message message-success">
                    Delivery item status updated successfully.
                </div>
            <% } else if (success != null) { %>
                <div class="message message-success">
                    Action completed successfully.
                </div>
            <% } %>

            <% if ("invalid_item".equals(error)) { %>
                <div class="message message-error">
                    Invalid delivery item.
                </div>
            <% } else if ("invalid_status".equals(error)) { %>
                <div class="message message-error">
                    Invalid delivery status.
                </div>
            <% } else if ("item_update_failed".equals(error)) { %>
                <div class="message message-error">
                    Delivery update failed. Please try again.
                </div>
            <% } else if (error != null) { %>
                <div class="message message-error">
                    Something went wrong. Please try again.
                </div>
            <% } %>

            <div class="filter-box">
                <form class="filter-form" action="<%= contextPath %>/farmer" method="get">
                    <input type="hidden" name="action" value="deliveries">

                    <div>
                        <label><i class="bi bi-search"></i> Search</label>
                        <input type="text"
                               name="keyword"
                               value="<%= safe(keyword) %>"
                               placeholder="Search order no, buyer, phone, city, address...">
                    </div>

                    <div>
                        <label>Order Status</label>
                        <select name="status">
                            <option value="">All Status</option>
                            <option value="ACCEPTED" <%= "ACCEPTED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                ACCEPTED
                            </option>
                            <option value="OUT_FOR_DELIVERY" <%= "OUT_FOR_DELIVERY".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                OUT FOR DELIVERY
                            </option>
                            <option value="DELIVERED" <%= "DELIVERED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                DELIVERED
                            </option>
                        </select>
                    </div>

                    <div>
                        <label>Payment Status</label>
                        <select name="paymentStatus">
                            <option value="">All Payments</option>
                            <option value="PENDING" <%= "PENDING".equalsIgnoreCase(paymentFilter) ? "selected" : "" %>>
                                PENDING
                            </option>
                            <option value="PAID" <%= "PAID".equalsIgnoreCase(paymentFilter) ? "selected" : "" %>>
                                PAID
                            </option>
                            <option value="FAILED" <%= "FAILED".equalsIgnoreCase(paymentFilter) ? "selected" : "" %>>
                                FAILED
                            </option>
                            <option value="REFUNDED" <%= "REFUNDED".equalsIgnoreCase(paymentFilter) ? "selected" : "" %>>
                                REFUNDED
                            </option>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        Search
                    </button>

                    <a href="<%= contextPath %>/farmer?action=deliveries" class="btn btn-gray">
                        Reset
                    </a>
                </form>
            </div>

            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>Order</th>
                        <th>Buyer</th>
                        <th>Delivery Address</th>
                        <th>Your Items</th>
                        <th>Payment</th>
                        <th>Status</th>
                        <th>Date</th>
                        <th>Delivery Note</th>
                        <th>Action</th>
                    </tr>
                    </thead>

                    <tbody>
                    <% if (filteredDeliveries.isEmpty()) { %>
                        <tr>
                            <td colspan="9">
                                <div class="empty-state">
                                    <div class="empty-icon">🚚</div>
                                    <div class="empty-title">No Deliveries Found</div>
                                    <div class="empty-text">
                                        Accepted or delivered orders will appear here.
                                    </div>
                                </div>
                            </td>
                        </tr>
                    <% } else { %>

                        <%
                            for (Map<String, Object> delivery : filteredDeliveries) {
                                int orderId = getInt(delivery, "order_id");
                                String orderNo = getString(delivery, "order_no");
                                String buyerName = getString(delivery, "buyer_name");
                                String buyerPhone = getString(delivery, "buyer_phone");
                                String deliveryAddress = getString(delivery, "delivery_address");
                                String district = getString(delivery, "district");
                                String city = getString(delivery, "city");
                                String paymentStatus = getString(delivery, "payment_status");
                                String orderStatus = getString(delivery, "order_status");
                                int farmerItemCount = getInt(delivery, "farmer_item_count");
                        %>

                            <tr>
                                <td>
                                    <div class="order-no"><%= safe(orderNo) %></div>
                                    <div class="small-text">
                                        Order ID: #<%= orderId %><br>
                                        Created: <%= safe(dateText(delivery.get("created_at"))) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="buyer-name"><%= safe(buyerName) %></div>
                                    <div class="small-text">
                                        Phone: <%= buyerPhone.trim().isEmpty() ? "-" : safe(buyerPhone) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="small-text">
                                        District: <%= district.trim().isEmpty() ? "-" : safe(district) %><br>
                                        City: <%= city.trim().isEmpty() ? "-" : safe(city) %><br>
                                        Address: <%= deliveryAddress.trim().isEmpty() ? "-" : safe(deliveryAddress) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="main-amount">
                                        Rs. <%= money(delivery.get("farmer_order_total")) %>
                                    </div>
                                    <div class="small-text">
                                        Your item count: <%= farmerItemCount %>
                                    </div>
                                </td>

                                <td>
                                    <span class="badge <%= badgeClass(paymentStatus) %>">
                                        <%= statusText(paymentStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= badgeClass(orderStatus) %>">
                                        <%= statusText(orderStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <div class="small-text">
                                        <%= safe(dateText(delivery.get("created_at"))) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="delivery-card">
                                        <% if ("DELIVERED".equalsIgnoreCase(orderStatus)) { %>
                                            This order is delivered. Check payment page for farmer payment details.
                                        <% } else { %>
                                            Open order details and mark accepted items as delivered after delivery is completed.
                                        <% } %>
                                    </div>
                                </td>

                                <td>
                                    <div class="action-stack">
                                        <a class="btn btn-blue"
                                           href="<%= contextPath %>/farmer?action=orderDetails&orderId=<%= orderId %>">
                                            View Details
                                        </a>
                                    </div>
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

    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>