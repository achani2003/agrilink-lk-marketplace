<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.HashMap"%>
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
            if (row == null || key == null) {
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
            if (row == null || key == null) {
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
            if (row == null || key == null) {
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

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "PENDING";
        }

        return status.trim().replace("_", " ").toUpperCase();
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

        if ("PAID".equals(status) || "SUCCESS".equals(status) || "COMPLETED".equals(status)) {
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

    Map<String, Object> delivery =
            (Map<String, Object>) request.getAttribute("delivery");

    if (delivery == null) {
        delivery = (Map<String, Object>) request.getAttribute("selectedDelivery");
    }

    if (delivery == null) {
        delivery = new HashMap<String, Object>();
    }

    List<Map<String, Object>> itemList =
            (List<Map<String, Object>>) request.getAttribute("orderItemList");

    if (itemList == null) {
        itemList = (List<Map<String, Object>>) request.getAttribute("itemList");
    }

    if (itemList == null) {
        itemList = new ArrayList<Map<String, Object>>();
    }

    int deliveryId = getInt(delivery, "delivery_id");
    int orderId = getInt(delivery, "order_id");

    String deliveryStatus = getString(delivery, "delivery_status");
    String orderNo = getString(delivery, "order_no");
    String trackingNo = getString(delivery, "tracking_no");

    if (trackingNo.trim().isEmpty()) {
        trackingNo = "DLV-" + deliveryId;
    }

    String buyerName = getString(delivery, "buyer_name");
    String buyerPhone = getString(delivery, "buyer_phone");
    String buyerEmail = getString(delivery, "buyer_email");

    String farmerName = getString(delivery, "farmer_name");
    String farmerPhone = getString(delivery, "farmer_phone");

    String deliveryAddress = getString(delivery, "delivery_address");
    String pickupAddress = getString(delivery, "pickup_address");
    String city = getString(delivery, "city");
    String district = getString(delivery, "district");

    String paymentStatus = getString(delivery, "payment_status");
    String paymentMethod = getString(delivery, "payment_method");

    String notes = getString(delivery, "notes");

    if (notes.trim().isEmpty()) {
        notes = getString(delivery, "delivery_note");
    }

    double totalItemsAmount = 0.0;

    for (Map<String, Object> item : itemList) {
        totalItemsAmount += getDouble(item, "total_price");
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Delivery Details - AgriLink LK</title>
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
            background: linear-gradient(135deg, rgba(15, 23, 42, 0.96), rgba(6, 95, 70, 0.94));
            color: white;
            border-radius: 28px;
            padding: 30px;
            margin-bottom: 22px;
            box-shadow: 0 18px 40px rgba(15, 23, 42, 0.22);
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
            gap: 18px;
            flex-wrap: wrap;
        }

        .hero-badge {
            display: inline-flex;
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

        .btn-outline {
            background: rgba(255, 255, 255, 0.12);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-primary {
            background: #16a34a;
            color: white;
        }

        .btn-blue {
            background: #2563eb;
            color: white;
        }

        .btn-orange {
            background: #f97316;
            color: white;
        }

        .btn-red {
            background: #dc2626;
            color: white;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            opacity: 0.95;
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

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 22px;
        }

        .summary-card {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 18px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.06);
        }

        .summary-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 21px;
            margin-bottom: 12px;
        }

        .summary-icon.blue {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .summary-icon.orange {
            background: #ffedd5;
            color: #c2410c;
        }

        .summary-icon.red {
            background: #fee2e2;
            color: #b91c1c;
        }

        .summary-title {
            color: #6b7280;
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
        }

        .summary-value {
            margin-top: 5px;
            color: #111827;
            font-size: 22px;
            font-weight: 950;
            word-break: break-word;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 1.1fr 0.9fr;
            gap: 22px;
            align-items: start;
        }

        .panel {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 26px;
            padding: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 15px;
            flex-wrap: wrap;
            margin-bottom: 18px;
        }

        .panel-title {
            margin: 0;
            font-size: 22px;
            color: #111827;
        }

        .panel-subtitle {
            margin: 6px 0 0;
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px;
        }

        .info-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 15px;
        }

        .info-label {
            color: #6b7280;
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
            margin-bottom: 6px;
        }

        .info-value {
            color: #111827;
            font-size: 15px;
            font-weight: 950;
            line-height: 1.5;
            word-break: break-word;
        }

        .info-small {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
            margin-top: 4px;
        }

        .address-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 14px;
        }

        .address-title {
            font-size: 13px;
            color: #166534;
            font-weight: 950;
            text-transform: uppercase;
            margin-bottom: 8px;
        }

        .address-text {
            font-size: 15px;
            color: #111827;
            font-weight: 850;
            line-height: 1.7;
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

        .amount {
            color: #047857;
            font-weight: 950;
        }

        .status-form {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
        }

        label {
            display: block;
            font-size: 13px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 7px;
        }

        select,
        textarea,
        input {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 12px 13px;
            outline: none;
            font-size: 14px;
            background: white;
            color: #111827;
            font-family: Arial, Helvetica, sans-serif;
        }

        textarea {
            min-height: 100px;
            resize: vertical;
            line-height: 1.6;
        }

        select:focus,
        textarea:focus,
        input:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .form-group {
            margin-bottom: 13px;
        }

        .action-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 14px;
        }

        .table-wrap {
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 850px;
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

        .empty-state {
            text-align: center;
            padding: 45px 20px;
            color: #6b7280;
        }

        .empty-icon {
            font-size: 48px;
            margin-bottom: 12px;
        }

        .empty-title {
            color: #111827;
            font-size: 19px;
            font-weight: 950;
        }

        @media (max-width: 1300px) {
            .summary-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .delivery-main-content {
                margin-left: 230px;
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

            .summary-grid,
            .info-grid {
                grid-template-columns: 1fr;
            }

            .btn {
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
                    <div class="hero-badge">🚚 Delivery Details</div>
                    <h1>Delivery #<%= deliveryId %></h1>
                    <p>
                        Order #<%= orderId %>
                        <% if (!orderNo.trim().isEmpty()) { %>
                            | <%= safe(orderNo) %>
                        <% } %>
                        | Tracking: <%= safe(trackingNo) %>
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/delivery?action=deliveries">
                        ← Back
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/delivery?action=dashboard">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </section>

        <% if (success != null) { %>
            <div class="message message-success">
                Delivery updated successfully.
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="message message-error">
                Delivery update failed. Please try again.
            </div>
        <% } %>

        <section class="summary-grid">

            <div class="summary-card">
                <div class="summary-icon blue">📦</div>
                <div class="summary-title">Delivery Status</div>
                <div class="summary-value">
                    <span class="badge <%= badgeClass(deliveryStatus) %>">
                        <%= statusText(deliveryStatus) %>
                    </span>
                </div>
            </div>

            <div class="summary-card">
                <div class="summary-icon orange">💳</div>
                <div class="summary-title">Payment Status</div>
                <div class="summary-value">
                    <span class="badge <%= paymentBadgeClass(paymentStatus) %>">
                        <%= statusText(paymentStatus) %>
                    </span>
                </div>
            </div>

            <div class="summary-card">
                <div class="summary-icon">💰</div>
                <div class="summary-title">Order Total</div>
                <div class="summary-value">
                    Rs. <%= money(delivery.get("order_total")) %>
                </div>
            </div>

            <div class="summary-card">
                <div class="summary-icon">📅</div>
                <div class="summary-title">Created Date</div>
                <div class="summary-value" style="font-size:16px;">
                    <%= safe(dateText(delivery.get("created_at"))) %>
                </div>
            </div>

        </section>

        <div class="content-grid">

            <main>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Buyer & Farmer Details</h2>
                            <p class="panel-subtitle">
                                Contact details related to this delivery.
                            </p>
                        </div>
                    </div>

                    <div class="info-grid">

                        <div class="info-box">
                            <div class="info-label">Buyer Name</div>
                            <div class="info-value">
                                <%= buyerName.trim().isEmpty() ? "-" : safe(buyerName) %>
                            </div>
                            <div class="info-small">
                                Phone: <%= buyerPhone.trim().isEmpty() ? "-" : safe(buyerPhone) %><br>
                                Email: <%= buyerEmail.trim().isEmpty() ? "-" : safe(buyerEmail) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Farmer Name</div>
                            <div class="info-value">
                                <%= farmerName.trim().isEmpty() ? "-" : safe(farmerName) %>
                            </div>
                            <div class="info-small">
                                Phone: <%= farmerPhone.trim().isEmpty() ? "-" : safe(farmerPhone) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Payment Method</div>
                            <div class="info-value">
                                <%= paymentMethod.trim().isEmpty() ? "-" : safe(statusText(paymentMethod)) %>
                            </div>
                            <div class="info-small">
                                Payment Status:
                                <span class="badge <%= paymentBadgeClass(paymentStatus) %>">
                                    <%= statusText(paymentStatus) %>
                                </span>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Tracking No</div>
                            <div class="info-value">
                                <%= safe(trackingNo) %>
                            </div>
                            <div class="info-small">
                                Delivered Date:
                                <%= safe(dateText(delivery.get("delivered_date"))) %>
                            </div>
                        </div>

                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Delivery Address</h2>
                            <p class="panel-subtitle">
                                Use these details when delivering the order.
                            </p>
                        </div>
                    </div>

                    <div class="address-box">
                        <div class="address-title">Delivery Location</div>
                        <div class="address-text">
                            <%= deliveryAddress.trim().isEmpty() ? "-" : safe(deliveryAddress) %>
                            <br>
                            <% if (!city.trim().isEmpty()) { %>
                                <%= safe(city) %>
                            <% } %>

                            <% if (!district.trim().isEmpty()) { %>
                                , <%= safe(district) %>
                            <% } %>
                        </div>
                    </div>

                    <div class="address-box" style="background:#eff6ff;border-color:#bfdbfe;">
                        <div class="address-title" style="color:#1d4ed8;">Pickup Address</div>
                        <div class="address-text">
                            <%= pickupAddress.trim().isEmpty() ? "-" : safe(pickupAddress) %>
                        </div>
                    </div>

                    <div class="info-box">
                        <div class="info-label">Delivery Notes</div>
                        <div class="info-value">
                            <%= notes.trim().isEmpty() ? "-" : safe(notes) %>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Order Items</h2>
                            <p class="panel-subtitle">
                                Products included in this delivery.
                            </p>
                        </div>

                        <span class="badge badge-green">
                            <%= itemList.size() %> Items
                        </span>
                    </div>

                    <div class="table-wrap">
                        <table>
                            <thead>
                            <tr>
                                <th>Item</th>
                                <th>Farmer</th>
                                <th>Quantity</th>
                                <th>Unit Price</th>
                                <th>Total</th>
                                <th>Status</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (itemList.isEmpty()) { %>

                                <tr>
                                    <td colspan="6">
                                        <div class="empty-state">
                                            <div class="empty-icon">📦</div>
                                            <div class="empty-title">No Items Found</div>
                                        </div>
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> item : itemList) {
                                        String productName = getString(item, "product_name");

                                        if (productName.trim().isEmpty()) {
                                            productName = getString(item, "current_product_name");
                                        }

                                        String itemFarmerName = getString(item, "farmer_name");
                                        String itemFarmerPhone = getString(item, "farmer_phone");
                                        String itemStatus = getString(item, "item_status");
                                        String unitType = getString(item, "unit_type");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "-" : safe(productName) %>
                                            </div>
                                            <div class="small-text">
                                                Product ID: #<%= getInt(item, "product_id") %>
                                            </div>
                                        </td>

                                        <td>
                                            <div class="main-text">
                                                <%= itemFarmerName.trim().isEmpty() ? "-" : safe(itemFarmerName) %>
                                            </div>
                                            <div class="small-text">
                                                <%= itemFarmerPhone.trim().isEmpty() ? "-" : safe(itemFarmerPhone) %>
                                            </div>
                                        </td>

                                        <td>
                                            <div class="main-text">
                                                <%= getDouble(item, "quantity") %>
                                                <%= unitType.trim().isEmpty() ? "" : safe(unitType) %>
                                            </div>
                                        </td>

                                        <td>
                                            Rs. <%= money(item.get("unit_price")) %>
                                        </td>

                                        <td>
                                            <span class="amount">
                                                Rs. <%= money(item.get("total_price")) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="badge <%= badgeClass(itemStatus) %>">
                                                <%= statusText(itemStatus) %>
                                            </span>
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

            <aside>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Update Delivery</h2>
                            <p class="panel-subtitle">
                                Change current delivery progress.
                            </p>
                        </div>
                    </div>

                    <% if (!"DELIVERED".equalsIgnoreCase(deliveryStatus)
                            && !"FAILED".equalsIgnoreCase(deliveryStatus)
                            && !"CANCELLED".equalsIgnoreCase(deliveryStatus)) { %>

                        <form class="status-form" action="<%= contextPath %>/delivery" method="post">

                            <input type="hidden" name="action" value="updateDeliveryStatus">
                            <input type="hidden" name="deliveryId" value="<%= deliveryId %>">

                            <div class="form-group">
                                <label>Delivery Status</label>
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

                            <div class="form-group">
                                <label>Notes</label>
                                <textarea name="notes" placeholder="Add delivery note..."><%= safe(notes) %></textarea>
                            </div>

                            <button type="submit" class="btn btn-primary">
                                Save Update
                            </button>
                        </form>

                        <div class="action-row">

                            <a class="btn btn-orange"
                               href="<%= contextPath %>/delivery?action=markOutForDelivery&deliveryId=<%= deliveryId %>">
                                🛣️ Out For Delivery
                            </a>

                            <a class="btn btn-primary"
                               href="<%= contextPath %>/delivery?action=markDelivered&deliveryId=<%= deliveryId %>"
                               onclick="return confirm('Mark this delivery as delivered?');">
                                ✅ Mark Delivered
                            </a>

                            <a class="btn btn-red"
                               href="<%= contextPath %>/delivery?action=markFailed&deliveryId=<%= deliveryId %>"
                               onclick="return confirm('Mark this delivery as failed?');">
                                ❌ Failed
                            </a>

                        </div>

                    <% } else { %>

                        <div class="status-form">
                            <div style="font-size:42px;margin-bottom:10px;">✅</div>
                            <h3 style="margin:0 0 8px;color:#111827;">
                                Delivery Completed
                            </h3>
                            <p style="margin:0;color:#6b7280;line-height:1.6;">
                                This delivery is already marked as
                                <strong><%= statusText(deliveryStatus) %></strong>.
                            </p>
                        </div>

                    <% } %>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Price Summary</h2>
                            <p class="panel-subtitle">
                                Order payment information.
                            </p>
                        </div>
                    </div>

                    <div class="info-grid" style="grid-template-columns:1fr;">
                        <div class="info-box">
                            <div class="info-label">Items Total</div>
                            <div class="info-value amount">
                                Rs. <%= money(totalItemsAmount) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Delivery Fee</div>
                            <div class="info-value amount">
                                Rs. <%= money(delivery.get("delivery_fee")) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Discount</div>
                            <div class="info-value">
                                Rs. <%= money(delivery.get("discount")) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Grand Total</div>
                            <div class="info-value amount" style="font-size:22px;">
                                Rs. <%= money(delivery.get("order_total")) %>
                            </div>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Timeline</h2>
                            <p class="panel-subtitle">
                                Delivery dates and progress.
                            </p>
                        </div>
                    </div>

                    <div class="info-grid" style="grid-template-columns:1fr;">
                        <div class="info-box">
                            <div class="info-label">Created</div>
                            <div class="info-value">
                                <%= safe(dateText(delivery.get("created_at"))) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Expected / Assigned</div>
                            <div class="info-value">
                                <%= safe(dateText(delivery.get("expected_date"))) %>
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-label">Delivered</div>
                            <div class="info-value">
                                <%= safe(dateText(delivery.get("delivered_date"))) %>
                            </div>
                        </div>
                    </div>
                </section>

            </aside>

        </div>

    </div>
</div>

</body>
</html>