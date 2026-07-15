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

        if ("PAID".equals(status) || "DELIVERED".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("FAILED".equals(status)
                || "REJECTED".equals(status)
                || "CANCELLED".equals(status)) {
            return "badge-red";
        }

        if ("REFUNDED".equals(status)) {
            return "badge-purple";
        }

        if ("ACCEPTED".equals(status)
                || "OUT_FOR_DELIVERY".equals(status)) {
            return "badge-blue";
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

    private boolean matchesKeyword(Map<String, Object> payment, String keyword) {
        if (keyword == null || keyword.trim().length() == 0) {
            return true;
        }

        String data = getString(payment, "order_no") + " "
                + getString(payment, "buyer_name") + " "
                + getString(payment, "payment_method") + " "
                + getString(payment, "payment_status") + " "
                + getString(payment, "order_status");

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

    List<Map<String, Object>> paymentList = null;

    try {
        paymentList = (List<Map<String, Object>>) request.getAttribute("paymentList");
    } catch (Exception e) {
        paymentList = null;
    }

    if (paymentList == null) {
        response.sendRedirect(contextPath + "/farmer?action=payments");
        return;
    }

    String fullName = session.getAttribute("fullName") == null
            ? "Farmer"
            : session.getAttribute("fullName").toString();

    if (fullName.trim().length() == 0) {
        fullName = "Farmer";
    }

    String keyword = request.getParameter("keyword");
    String paymentFilter = request.getParameter("paymentStatus");
    String methodFilter = request.getParameter("paymentMethod");
    String orderStatusFilter = request.getParameter("orderStatus");

    if (keyword == null) {
        keyword = "";
    }

    if (paymentFilter == null) {
        paymentFilter = "";
    }

    if (methodFilter == null) {
        methodFilter = "";
    }

    if (orderStatusFilter == null) {
        orderStatusFilter = "";
    }

    keyword = keyword.trim();
    paymentFilter = paymentFilter.trim();
    methodFilter = methodFilter.trim();
    orderStatusFilter = orderStatusFilter.trim();

    List<Map<String, Object>> filteredPayments = new ArrayList<Map<String, Object>>();

    int paidCount = 0;
    int pendingCount = 0;
    int failedCount = 0;
    int cashCount = 0;
    int onlineCount = 0;

    double totalPaymentAmount = 0.0;
    double paidAmount = 0.0;
    double pendingAmount = 0.0;

    for (Map<String, Object> payment : paymentList) {
        String paymentStatus = getString(payment, "payment_status");
        String paymentMethod = getString(payment, "payment_method");
        String orderStatus = getString(payment, "order_status");
        double amount = getDouble(payment, "farmer_payment_amount");

        totalPaymentAmount += amount;

        if ("PAID".equalsIgnoreCase(paymentStatus)) {
            paidCount++;
            paidAmount += amount;
        } else if ("PENDING".equalsIgnoreCase(paymentStatus)) {
            pendingCount++;
            pendingAmount += amount;
        } else if ("FAILED".equalsIgnoreCase(paymentStatus)) {
            failedCount++;
        }

        if ("CASH".equalsIgnoreCase(paymentMethod)
                || "COD".equalsIgnoreCase(paymentMethod)
                || "CASH_ON_DELIVERY".equalsIgnoreCase(paymentMethod)) {
            cashCount++;
        } else if (!blank(paymentMethod)) {
            onlineCount++;
        }

        if (matchesKeyword(payment, keyword)
                && matchesFilter(paymentStatus, paymentFilter)
                && matchesFilter(paymentMethod, methodFilter)
                && matchesFilter(orderStatus, orderStatusFilter)) {
            filteredPayments.add(payment);
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Farmer Payments - AgriLink LK</title>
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
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.13), transparent 30%),
                radial-gradient(circle at bottom right, rgba(59, 130, 246, 0.10), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .farmer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 24px;
        }

        .hero {
            background:
                radial-gradient(circle at 95% 10%, rgba(255,255,255,0.18), transparent 19%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.98), rgba(22, 163, 74, 0.93));
            border-radius: 26px;
            padding: 28px;
            color: white;
            box-shadow: 0 18px 38px rgba(6, 95, 70, 0.22);
            margin-bottom: 20px;
            position: relative;
            overflow: hidden;
        }

        .hero::after {
            content: "";
            width: 230px;
            height: 230px;
            position: absolute;
            right: -85px;
            top: -85px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.12);
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: grid;
            grid-template-columns: 1fr auto;
            gap: 20px;
            align-items: center;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.20);
            font-size: 12px;
            font-weight: 900;
            margin-bottom: 11px;
        }

        .hero h1 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #dcfce7;
            font-size: 14px;
            line-height: 1.55;
            max-width: 760px;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            border: none;
            outline: none;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 9px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 900;
            cursor: pointer;
            transition: 0.2s ease;
            white-space: nowrap;
        }

        .btn:hover {
            transform: translateY(-1px);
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

        .btn-outline:hover {
            background: rgba(255, 255, 255, 0.22);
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

        .top-status-row {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
            gap: 14px;
            margin-bottom: 20px;
        }

        .status-card {
            background: rgba(255, 255, 255, 0.97);
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 16px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.055);
            min-height: 125px;
            position: relative;
            overflow: hidden;
        }

        .status-card::after {
            content: "";
            position: absolute;
            width: 90px;
            height: 90px;
            right: -35px;
            bottom: -35px;
            border-radius: 50%;
            background: rgba(34, 197, 94, 0.10);
        }

        .status-icon {
            width: 40px;
            height: 40px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #dcfce7;
            color: #047857;
            font-size: 19px;
            margin-bottom: 10px;
        }

        .status-label {
            color: #6b7280;
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .status-value {
            margin-top: 5px;
            color: #111827;
            font-size: 23px;
            font-weight: 950;
            letter-spacing: -0.5px;
        }

        .status-money {
            font-size: 18px;
            line-height: 1.3;
        }

        .main-layout {
            display: grid;
            grid-template-columns: minmax(0, 1fr);
            gap: 20px;
        }

        .panel {
            background: rgba(255, 255, 255, 0.97);
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
            margin-bottom: 20px;
        }

        .panel-header {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 14px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .panel-title {
            margin: 0;
            font-size: 20px;
            color: #111827;
            letter-spacing: -0.35px;
        }

        .panel-subtitle {
            margin: 5px 0 0;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .count-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 12px;
            border-radius: 999px;
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #bbf7d0;
            font-weight: 900;
            font-size: 12px;
        }

        .quick-summary {
            display: grid;
            grid-template-columns: 1.1fr 0.9fr 0.9fr;
            gap: 14px;
            margin-bottom: 18px;
        }

        .summary-box {
            border-radius: 20px;
            padding: 16px;
            border: 1px solid #d1fae5;
            background:
                linear-gradient(180deg, #f0fdf4, #ffffff);
        }

        .summary-box-title {
            color: #166534;
            font-size: 12px;
            font-weight: 950;
            margin-bottom: 8px;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .summary-box-value {
            color: #064e3b;
            font-size: 24px;
            font-weight: 950;
            letter-spacing: -0.5px;
        }

        .summary-box-note {
            color: #6b7280;
            font-size: 12px;
            margin-top: 6px;
            line-height: 1.5;
        }

        .filter-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 16px;
            margin-bottom: 18px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 1fr auto auto;
            gap: 11px;
            align-items: end;
        }

        label {
            display: block;
            font-size: 12px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 6px;
        }

        input,
        select {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 13px;
            padding: 10px 12px;
            outline: none;
            font-size: 13px;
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
            padding: 12px 14px;
            border-radius: 15px;
            font-size: 13px;
            font-weight: 800;
            margin-bottom: 16px;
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
            border-radius: 18px;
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
            padding: 12px 12px;
            text-align: left;
            border-bottom: 1px solid #d1fae5;
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            white-space: nowrap;
        }

        td {
            padding: 13px 12px;
            border-bottom: 1px solid #f3f4f6;
            color: #374151;
            font-size: 13px;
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
            font-size: 14px;
            margin-bottom: 4px;
        }

        .buyer-name {
            font-weight: 900;
            color: #111827;
            font-size: 13px;
            margin-bottom: 4px;
        }

        .small-text {
            color: #6b7280;
            font-size: 11px;
            line-height: 1.65;
        }

        .main-amount {
            color: #047857;
            font-weight: 950;
            font-size: 14px;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 5px 9px;
            border-radius: 999px;
            font-size: 10px;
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

        .payment-note {
            background:
                linear-gradient(180deg, #f0fdf4, #ffffff);
            border: 1px solid #bbf7d0;
            border-radius: 15px;
            padding: 12px;
            color: #166534;
            font-size: 12px;
            font-weight: 800;
            line-height: 1.55;
            min-width: 210px;
        }

        .action-cell .btn {
            width: 95px;
            min-width: 95px;
            height: 32px;
            padding: 0;
            font-size: 11px;
            border-radius: 11px;
        }

        .empty-state {
            text-align: center;
            padding: 50px 20px;
            color: #6b7280;
        }

        .empty-icon {
            font-size: 52px;
            margin-bottom: 12px;
        }

        .empty-title {
            color: #111827;
            font-size: 18px;
            font-weight: 950;
            margin-bottom: 6px;
        }

        .empty-text {
            font-size: 13px;
            line-height: 1.6;
        }

        @media (max-width: 1300px) {
            .top-status-row {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }

            .quick-summary {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .farmer-main-content {
                margin-left: 230px;
            }

            .hero-content {
                grid-template-columns: 1fr;
            }

            .hero-actions {
                justify-content: flex-start;
            }

            .top-status-row {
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

            .hero {
                padding: 22px;
                border-radius: 22px;
            }

            .hero h1 {
                font-size: 25px;
            }

            .hero p {
                font-size: 13px;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .top-status-row {
                grid-template-columns: 1fr;
            }

            .filter-form {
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
            display: grid;
            grid-template-columns: minmax(0, 1fr) auto;
            gap: 20px;
            align-items: center;
        }

        .hero-actions {
            display: flex;
            justify-content: flex-end;
            flex-wrap: wrap;
            gap: 10px;
        }

        .hero-actions .btn {
            border-radius: 14px;
            font-size: 13px;
            font-weight: 800;
            padding: 11px 15px;
        }

        .top-status-row {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
            gap: 14px;
        }

        .status-card {
            height: 100%;
            min-height: 125px;
            border-radius: 22px;
        }

        .quick-summary {
            display: grid;
            grid-template-columns: 1.1fr 0.9fr 0.9fr;
            gap: 14px;
        }

        .summary-box {
            height: 100%;
            border-radius: 20px;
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
            grid-template-columns: 2fr 1fr 1fr 1fr auto auto;
            gap: 11px;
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

        .action-cell .btn {
            border-radius: 11px;
            font-weight: 800;
        }

        @media (max-width: 1299.98px) {
            .top-status-row {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }

            .quick-summary {
                grid-template-columns: 1fr;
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

            .hero-content {
                grid-template-columns: 1fr;
            }

            .hero-actions {
                justify-content: flex-start;
            }

            .top-status-row {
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

            .top-status-row {
                grid-template-columns: 1fr;
            }

            .filter-form {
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
                    <div class="hero-badge">💳 Farmer Payments</div>
                    <h1>Payment Records</h1>
                    <p>
                        Welcome, <%= safe(fullName) %>. Track buyer payments, payment methods,
                        delivered order income, and your farmer payment records clearly.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=orders">
                        <i class="bi bi-box-seam"></i> Orders
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=deliveries">
                        <i class="bi bi-truck"></i> Deliveries
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=incomeReport">
                        <i class="bi bi-bar-chart-line"></i> Income Report
                    </a>
                </div>
            </div>
        </section>

        <section class="top-status-row">
            <div class="status-card">
                <div class="status-icon">💳</div>
                <div class="status-label">Payment Records</div>
                <div class="status-value"><%= paymentList.size() %></div>
            </div>

            <div class="status-card">
                <div class="status-icon">✅</div>
                <div class="status-label">Paid</div>
                <div class="status-value"><%= paidCount %></div>
            </div>

            <div class="status-card">
                <div class="status-icon">⏳</div>
                <div class="status-label">Pending</div>
                <div class="status-value"><%= pendingCount %></div>
            </div>

            <div class="status-card">
                <div class="status-icon">❌</div>
                <div class="status-label">Failed</div>
                <div class="status-value"><%= failedCount %></div>
            </div>

            <div class="status-card">
                <div class="status-icon">💰</div>
                <div class="status-label">Paid Amount</div>
                <div class="status-value status-money">
                    Rs. <%= String.format(Locale.US, "%,.2f", paidAmount) %>
                </div>
            </div>

            <div class="status-card">
                <div class="status-icon">🧾</div>
                <div class="status-label">Total Amount</div>
                <div class="status-value status-money">
                    Rs. <%= String.format(Locale.US, "%,.2f", totalPaymentAmount) %>
                </div>
            </div>
        </section>

        <div class="main-layout">

            <section class="panel">

                <div class="panel-header">
                    <div>
                        <h2 class="panel-title">Payment List</h2>
                        <p class="panel-subtitle">
                            Farmer payment amount is calculated from your delivered order items.
                        </p>
                    </div>

                    <div class="count-pill">
                        🔎 Showing <%= filteredPayments.size() %> of <%= paymentList.size() %>
                    </div>
                </div>

                <div class="quick-summary">
                    <div class="summary-box">
                        <div class="summary-box-title">Total Farmer Amount</div>
                        <div class="summary-box-value">
                            Rs. <%= String.format(Locale.US, "%,.2f", totalPaymentAmount) %>
                        </div>
                        <div class="summary-box-note">
                            Total amount from all available farmer payment records.
                        </div>
                    </div>

                    <div class="summary-box">
                        <div class="summary-box-title">Pending Amount</div>
                        <div class="summary-box-value">
                            Rs. <%= String.format(Locale.US, "%,.2f", pendingAmount) %>
                        </div>
                        <div class="summary-box-note">
                            Amount waiting for payment confirmation.
                        </div>
                    </div>

                    <div class="summary-box">
                        <div class="summary-box-title">Payment Methods</div>
                        <div class="summary-box-value">
                            <%= cashCount %> Cash / <%= onlineCount %> Online
                        </div>
                        <div class="summary-box-note">
                            Cash and online payment record count.
                        </div>
                    </div>
                </div>

                <% if (success != null) { %>
                    <div class="message message-success">
                        Action completed successfully.
                    </div>
                <% } %>

                <% if (error != null) { %>
                    <div class="message message-error">
                        Something went wrong. Please try again.
                    </div>
                <% } %>

                <div class="filter-box">
                    <form class="filter-form" action="<%= contextPath %>/farmer" method="get">
                        <input type="hidden" name="action" value="payments">

                        <div>
                            <label><i class="bi bi-search"></i> Search</label>
                            <input type="text"
                                   name="keyword"
                                   value="<%= safe(keyword) %>"
                                   placeholder="Search order no, buyer, method, status...">
                        </div>

                        <div>
                            <label>Payment Status</label>
                            <select name="paymentStatus">
                                <option value="">All Payments</option>
                                <option value="PENDING" <%= selected(paymentFilter, "PENDING") %>>PENDING</option>
                                <option value="PAID" <%= selected(paymentFilter, "PAID") %>>PAID</option>
                                <option value="FAILED" <%= selected(paymentFilter, "FAILED") %>>FAILED</option>
                                <option value="REFUNDED" <%= selected(paymentFilter, "REFUNDED") %>>REFUNDED</option>
                            </select>
                        </div>

                        <div>
                            <label>Payment Method</label>
                            <select name="paymentMethod">
                                <option value="">All Methods</option>
                                <option value="CASH" <%= selected(methodFilter, "CASH") %>>CASH</option>
                                <option value="COD" <%= selected(methodFilter, "COD") %>>COD</option>
                                <option value="CASH_ON_DELIVERY" <%= selected(methodFilter, "CASH_ON_DELIVERY") %>>CASH ON DELIVERY</option>
                                <option value="CARD" <%= selected(methodFilter, "CARD") %>>CARD</option>
                                <option value="ONLINE" <%= selected(methodFilter, "ONLINE") %>>ONLINE</option>
                                <option value="BANK_TRANSFER" <%= selected(methodFilter, "BANK_TRANSFER") %>>BANK TRANSFER</option>
                            </select>
                        </div>

                        <div>
                            <label>Order Status</label>
                            <select name="orderStatus">
                                <option value="">All Status</option>
                                <option value="DELIVERED" <%= selected(orderStatusFilter, "DELIVERED") %>>DELIVERED</option>
                                <option value="OUT_FOR_DELIVERY" <%= selected(orderStatusFilter, "OUT_FOR_DELIVERY") %>>OUT FOR DELIVERY</option>
                                <option value="ACCEPTED" <%= selected(orderStatusFilter, "ACCEPTED") %>>ACCEPTED</option>
                            </select>
                        </div>

                        <button type="submit" class="btn btn-primary">
                            Search
                        </button>

                        <a href="<%= contextPath %>/farmer?action=payments" class="btn btn-gray">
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
                            <th>Farmer Amount</th>
                            <th>Payment Method</th>
                            <th>Payment Status</th>
                            <th>Order Status</th>
                            <th>Date</th>
                            <th>Payment Note</th>
                            <th>Action</th>
                        </tr>
                        </thead>

                        <tbody>
                        <% if (filteredPayments.isEmpty()) { %>
                            <tr>
                                <td colspan="9">
                                    <div class="empty-state">
                                        <div class="empty-icon">💳</div>
                                        <div class="empty-title">No Payment Records Found</div>
                                        <div class="empty-text">
                                            Delivered order payment records will appear here.
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        <% } else { %>

                            <%
                                for (Map<String, Object> payment : filteredPayments) {
                                    int orderId = getInt(payment, "order_id");
                                    String orderNo = getString(payment, "order_no");
                                    String buyerName = getString(payment, "buyer_name");
                                    String paymentMethod = getString(payment, "payment_method");
                                    String paymentStatus = getString(payment, "payment_status");
                                    String orderStatus = getString(payment, "order_status");
                            %>

                                <tr>
                                    <td>
                                        <div class="order-no">
                                            <%= blank(orderNo) ? "Order" : safe(orderNo) %>
                                        </div>
                                        <div class="small-text">
                                            Order ID: #<%= orderId %><br>
                                            Created: <%= safe(dateText(payment.get("created_at"))) %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="buyer-name">
                                            <%= blank(buyerName) ? "-" : safe(buyerName) %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="main-amount">
                                            Rs. <%= money(payment.get("farmer_payment_amount")) %>
                                        </div>
                                        <div class="small-text">
                                            From your delivered products.
                                        </div>
                                    </td>

                                    <td>
                                        <span class="badge badge-blue">
                                            <%= blank(paymentMethod) ? "UNKNOWN" : statusText(paymentMethod) %>
                                        </span>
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
                                            <%= safe(dateText(payment.get("created_at"))) %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="payment-note">
                                            <% if ("PAID".equalsIgnoreCase(paymentStatus)) { %>
                                                Payment completed. This amount is ready for farmer income records.
                                            <% } else if ("PENDING".equalsIgnoreCase(paymentStatus)) { %>
                                                Payment is pending. Wait until buyer payment is confirmed.
                                            <% } else if ("FAILED".equalsIgnoreCase(paymentStatus)) { %>
                                                Payment failed. Please check with admin or buyer.
                                            <% } else if ("REFUNDED".equalsIgnoreCase(paymentStatus)) { %>
                                                Payment has been refunded.
                                            <% } else { %>
                                                Payment status: <%= statusText(paymentStatus) %>
                                            <% } %>
                                        </div>
                                    </td>

                                    <td class="action-cell">
                                        <a class="btn btn-blue"
                                           href="<%= contextPath %>/farmer?action=orderDetails&orderId=<%= orderId %>">
                                            View Order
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

        </div>

    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>