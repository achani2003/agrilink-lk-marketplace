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
            if (row == null) {
                return "";
            }

            Object value = row.get(key);
            return value == null ? "" : value.toString();
        } catch (Exception e) {
            return "";
        }
    }

    private int getInt(Map<String, Object> row, String key) {
        try {
            if (row == null) {
                return 0;
            }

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
            if (row == null) {
                return 0.0;
            }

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

    private int getAttrInt(HttpServletRequest request, String key) {
        try {
            Object value = request.getAttribute(key);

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

        if ("DELIVERED".equals(status) || "COMPLETED".equals(status)) {
            return "badge-green";
        }

        if ("OUT_FOR_DELIVERY".equals(status)
                || "ON_THE_WAY".equals(status)
                || "PICKED_UP".equals(status)
                || "SHIPPED".equals(status)) {
            return "badge-blue";
        }

        if ("ASSIGNED".equals(status)
                || "PENDING".equals(status)
                || "NOT_ASSIGNED".equals(status)
                || "READY_FOR_DELIVERY".equals(status)) {
            return "badge-orange";
        }

        if ("FAILED".equals(status)
                || "CANCELLED".equals(status)
                || "REJECTED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String paymentBadgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("PAID".equals(status) || "SUCCESS".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("FAILED".equals(status) || "REFUNDED".equals(status)) {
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

        String data = getString(delivery, "delivery_id") + " "
                + getString(delivery, "order_id") + " "
                + getString(delivery, "order_no") + " "
                + getString(delivery, "buyer_name") + " "
                + getString(delivery, "buyer_phone") + " "
                + getString(delivery, "farmer_name") + " "
                + getString(delivery, "farmer_phone") + " "
                + getString(delivery, "delivery_address") + " "
                + getString(delivery, "city") + " "
                + getString(delivery, "district") + " "
                + getString(delivery, "tracking_no") + " "
                + getString(delivery, "delivery_status");

        return containsIgnoreCase(data, keyword);
    }

    private boolean matchesStatus(String value, String filter) {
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

    if (!"DELIVERY_OFFICER".equalsIgnoreCase(role)
            && !"DELIVERY".equalsIgnoreCase(role)
            && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    List<Map<String, Object>> deliveryList =
            (List<Map<String, Object>>) request.getAttribute("deliveryList");

    if (deliveryList == null) {
        deliveryList = (List<Map<String, Object>>) request.getAttribute("deliveries");
    }

    if (deliveryList == null) {
        deliveryList = new ArrayList<Map<String, Object>>();
    }

    String keyword = request.getParameter("keyword");

    if (keyword == null) {
        keyword = request.getParameter("search");
    }

    if (keyword == null) {
        keyword = "";
    }

    String statusFilter = request.getParameter("status");

    if (statusFilter == null) {
        statusFilter = "";
    }

    int assignedCount = getAttrInt(request, "assignedCount");
    int outForDeliveryCount = getAttrInt(request, "outForDeliveryCount");
    int deliveredCount = getAttrInt(request, "deliveredCount");
    int failedCount = getAttrInt(request, "failedCount");

    if (assignedCount == 0 && outForDeliveryCount == 0 && deliveredCount == 0 && failedCount == 0) {
        for (Map<String, Object> delivery : deliveryList) {
            String deliveryStatus = getString(delivery, "delivery_status");

            if ("ASSIGNED".equalsIgnoreCase(deliveryStatus)
                    || "PENDING".equalsIgnoreCase(deliveryStatus)
                    || "NOT_ASSIGNED".equalsIgnoreCase(deliveryStatus)) {
                assignedCount++;
            } else if ("OUT_FOR_DELIVERY".equalsIgnoreCase(deliveryStatus)) {
                outForDeliveryCount++;
            } else if ("DELIVERED".equalsIgnoreCase(deliveryStatus)) {
                deliveredCount++;
            } else if ("FAILED".equalsIgnoreCase(deliveryStatus)
                    || "CANCELLED".equalsIgnoreCase(deliveryStatus)) {
                failedCount++;
            }
        }
    }

    List<Map<String, Object>> filteredDeliveryList =
            new ArrayList<Map<String, Object>>();

    double totalOrderAmount = 0.0;

    for (Map<String, Object> delivery : deliveryList) {
        String deliveryStatus = getString(delivery, "delivery_status");

        if (matchesKeyword(delivery, keyword)
                && matchesStatus(deliveryStatus, statusFilter)) {
            filteredDeliveryList.add(delivery);
        }

        totalOrderAmount += getDouble(delivery, "order_total");
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Deliveries - AgriLink LK</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(59, 130, 246, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.12), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .delivery-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background:
                linear-gradient(135deg, rgba(15, 23, 42, 0.96), rgba(6, 95, 70, 0.94));
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(15, 23, 42, 0.22);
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
            max-width: 760px;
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

        .btn-orange {
            background: #f97316;
            color: white;
        }

        .btn-orange:hover {
            background: #ea580c;
        }

        .btn-red {
            background: #dc2626;
            color: white;
        }

        .btn-red:hover {
            background: #b91c1c;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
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

        .stat-icon.blue {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .stat-icon.orange {
            background: #ffedd5;
            color: #c2410c;
        }

        .stat-icon.red {
            background: #fee2e2;
            color: #b91c1c;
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
            grid-template-columns: 2fr 1fr auto auto;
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
        select,
        textarea {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 12px 13px;
            outline: none;
            font-size: 14px;
            background: white;
            color: #111827;
            transition: 0.2s ease;
            font-family: Arial, Helvetica, sans-serif;
        }

        textarea {
            min-height: 85px;
            resize: vertical;
            line-height: 1.6;
        }

        input:focus,
        select:focus,
        textarea:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 1250px;
            border-collapse: collapse;
            background: white;
        }

        th {
            background: #f0fdf4;
            color: #166534;
            padding: 14px;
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

        .main-text {
            color: #111827;
            font-weight: 950;
            font-size: 15px;
        }

        .small-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
        }

        .amount {
            color: #047857;
            font-weight: 950;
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

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-orange {
            background: #ffedd5;
            color: #9a3412;
        }

        .badge-red {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        details {
            margin-top: 8px;
        }

        summary {
            cursor: pointer;
            color: #2563eb;
            font-weight: 950;
            font-size: 13px;
        }

        .edit-box {
            width: 430px;
            max-width: 100%;
            margin-top: 12px;
            padding: 16px;
            border-radius: 18px;
            border: 1px solid #e5e7eb;
            background: #f9fafb;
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

        @media (max-width: 1300px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 992px) {
            .delivery-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .delivery-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .stats-grid,
            .filter-form {
                grid-template-columns: 1fr;
            }

            .filter-form .btn,
            .actions .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/delivery-sidebar.jsp" />

<div class="delivery-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">📦 My Delivery Orders</div>
                    <h1>My Deliveries</h1>
                    <p>
                        View assigned delivery orders, buyer details, delivery address,
                        and update delivery progress.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/delivery?action=dashboard">
                        🏠 Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/delivery?action=profile">
                        👤 Profile
                    </a>
                </div>
            </div>
        </section>

        <% if (success != null) { %>
            <div class="message message-success">
                Delivery status updated successfully.
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="message message-error">
                Delivery update failed. Please try again.
            </div>
        <% } %>

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-icon blue">📦</div>
                <div class="stat-title">Total Deliveries</div>
                <div class="stat-value"><%= deliveryList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon orange">🧾</div>
                <div class="stat-title">Assigned</div>
                <div class="stat-value"><%= assignedCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon blue">🛣️</div>
                <div class="stat-title">Out For Delivery</div>
                <div class="stat-value"><%= outForDeliveryCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Delivered</div>
                <div class="stat-value"><%= deliveredCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">⚠️</div>
                <div class="stat-title">Failed</div>
                <div class="stat-value"><%= failedCount %></div>
            </div>

        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 class="panel-title">Delivery Records</h2>
                    <p class="panel-subtitle">
                        Search, filter, view, and update your assigned delivery records.
                    </p>
                </div>

                <div class="count-pill">
                    Showing <%= filteredDeliveryList.size() %> of <%= deliveryList.size() %>
                </div>
            </div>

            <div class="filter-box">
                <form class="filter-form" action="<%= contextPath %>/delivery" method="get">
                    <input type="hidden" name="action" value="deliveries">

                    <div>
                        <label>Search</label>
                        <input type="text"
                               name="keyword"
                               value="<%= safe(keyword) %>"
                               placeholder="Search order, buyer, phone, address...">
                    </div>

                    <div>
                        <label>Status</label>
                        <select name="status">
                            <option value="">All Status</option>
                            <option value="ASSIGNED" <%= "ASSIGNED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>ASSIGNED</option>
                            <option value="OUT_FOR_DELIVERY" <%= "OUT_FOR_DELIVERY".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>OUT FOR DELIVERY</option>
                            <option value="DELIVERED" <%= "DELIVERED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>DELIVERED</option>
                            <option value="FAILED" <%= "FAILED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>FAILED</option>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        Search
                    </button>

                    <a class="btn btn-gray" href="<%= contextPath %>/delivery?action=deliveries">
                        Reset
                    </a>
                </form>
            </div>

            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>Delivery</th>
                        <th>Buyer</th>
                        <th>Farmer</th>
                        <th>Address</th>
                        <th>Status</th>
                        <th>Payment</th>
                        <th>Total</th>
                        <th>Dates</th>
                        <th>Action</th>
                    </tr>
                    </thead>

                    <tbody>
                    <% if (filteredDeliveryList.isEmpty()) { %>

                        <tr>
                            <td colspan="9">
                                <div class="empty-state">
                                    <div class="empty-icon">🚚</div>
                                    <div class="empty-title">No Deliveries Found</div>
                                    <div class="empty-text">
                                        Assigned delivery orders will appear here.
                                    </div>
                                </div>
                            </td>
                        </tr>

                    <% } else { %>

                        <%
                            for (Map<String, Object> delivery : filteredDeliveryList) {
                                int deliveryId = getInt(delivery, "delivery_id");
                                int orderId = getInt(delivery, "order_id");

                                String deliveryStatus = getString(delivery, "delivery_status");
                                String buyerName = getString(delivery, "buyer_name");
                                String buyerPhone = getString(delivery, "buyer_phone");
                                String farmerName = getString(delivery, "farmer_name");
                                String farmerPhone = getString(delivery, "farmer_phone");
                                String address = getString(delivery, "delivery_address");
                                String city = getString(delivery, "city");
                                String district = getString(delivery, "district");
                                String paymentStatus = getString(delivery, "payment_status");
                                String paymentMethod = getString(delivery, "payment_method");
                                String trackingNo = getString(delivery, "tracking_no");

                                if (trackingNo.trim().isEmpty()) {
                                    trackingNo = "DLV-" + deliveryId;
                                }
                        %>

                            <tr>
                                <td>
                                    <div class="main-text">
                                        #<%= deliveryId %>
                                    </div>
                                    <div class="small-text">
                                        Order ID: #<%= orderId %><br>
                                        Order No:
                                        <strong><%= safe(getString(delivery, "order_no")) %></strong><br>
                                        Tracking:
                                        <strong><%= safe(trackingNo) %></strong>
                                    </div>
                                </td>

                                <td>
                                    <div class="main-text">
                                        <%= buyerName.trim().isEmpty() ? "-" : safe(buyerName) %>
                                    </div>
                                    <div class="small-text">
                                        <%= buyerPhone.trim().isEmpty() ? "-" : safe(buyerPhone) %>
                                    </div>
                                </td>

                                <td>
                                    <div class="main-text">
                                        <%= farmerName.trim().isEmpty() ? "-" : safe(farmerName) %>
                                    </div>
                                    <div class="small-text">
                                        <%= farmerPhone.trim().isEmpty() ? "-" : safe(farmerPhone) %>
                                    </div>
                                </td>

                                <td>
                                    <span class="small-text">
                                        <%= address.trim().isEmpty() ? "-" : safe(address) %>
                                        <br>
                                        <strong><%= safe(city) %></strong>
                                        <% if (!district.trim().isEmpty()) { %>
                                            , <%= safe(district) %>
                                        <% } %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= badgeClass(deliveryStatus) %>">
                                        <%= statusText(deliveryStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= paymentBadgeClass(paymentStatus) %>">
                                        <%= statusText(paymentStatus) %>
                                    </span>
                                    <br>
                                    <span class="small-text">
                                        <%= paymentMethod.trim().isEmpty() ? "-" : safe(statusText(paymentMethod)) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="amount">
                                        Rs. <%= money(delivery.get("order_total")) %>
                                    </span>
                                    <br>
                                    <span class="small-text">
                                        Delivery Fee:
                                        Rs. <%= money(delivery.get("delivery_fee")) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="small-text">
                                        Created:
                                        <strong><%= safe(dateText(delivery.get("created_at"))) %></strong>
                                        <br>
                                        Expected:
                                        <strong><%= safe(dateText(delivery.get("expected_date"))) %></strong>
                                        <br>
                                        Delivered:
                                        <strong><%= safe(dateText(delivery.get("delivered_date"))) %></strong>
                                    </span>
                                </td>

                                <td>
                                    <div class="actions">

                                        <a class="btn btn-blue"
                                           href="<%= contextPath %>/delivery?action=deliveryDetails&deliveryId=<%= deliveryId %>">
                                            View
                                        </a>

                                        <% if (!"DELIVERED".equalsIgnoreCase(deliveryStatus)
                                                && !"FAILED".equalsIgnoreCase(deliveryStatus)
                                                && !"CANCELLED".equalsIgnoreCase(deliveryStatus)) { %>

                                            <a class="btn btn-orange"
                                               href="<%= contextPath %>/delivery?action=markOutForDelivery&deliveryId=<%= deliveryId %>">
                                                Out
                                            </a>

                                            <a class="btn btn-primary"
                                               href="<%= contextPath %>/delivery?action=markDelivered&deliveryId=<%= deliveryId %>"
                                               onclick="return confirm('Mark this delivery as delivered?');">
                                                Done
                                            </a>

                                            <details>
                                                <summary>Update</summary>

                                                <div class="edit-box">
                                                    <form action="<%= contextPath %>/delivery" method="post">
                                                        <input type="hidden" name="action" value="updateDeliveryStatus">
                                                        <input type="hidden" name="deliveryId" value="<%= deliveryId %>">

                                                        <div style="margin-bottom:12px;">
                                                            <label>Status</label>
                                                            <select name="deliveryStatus" required>
                                                                <option value="ASSIGNED" <%= "ASSIGNED".equalsIgnoreCase(deliveryStatus) ? "selected" : "" %>>
                                                                    ASSIGNED
                                                                </option>
                                                                <option value="OUT_FOR_DELIVERY" <%= "OUT_FOR_DELIVERY".equalsIgnoreCase(deliveryStatus) ? "selected" : "" %>>
                                                                    OUT FOR DELIVERY
                                                                </option>
                                                                <option value="DELIVERED" <%= "DELIVERED".equalsIgnoreCase(deliveryStatus) ? "selected" : "" %>>
                                                                    DELIVERED
                                                                </option>
                                                                <option value="FAILED" <%= "FAILED".equalsIgnoreCase(deliveryStatus) ? "selected" : "" %>>
                                                                    FAILED
                                                                </option>
                                                            </select>
                                                        </div>

                                                        <div>
                                                            <label>Notes</label>
                                                            <textarea name="notes"><%= safe(getString(delivery, "notes")) %></textarea>
                                                        </div>

                                                        <div style="margin-top:12px;">
                                                            <button type="submit" class="btn btn-primary">
                                                                Save Update
                                                            </button>
                                                        </div>
                                                    </form>
                                                </div>
                                            </details>

                                        <% } else { %>

                                            <span class="badge <%= badgeClass(deliveryStatus) %>">
                                                Completed
                                            </span>

                                        <% } %>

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

</body>
</html>