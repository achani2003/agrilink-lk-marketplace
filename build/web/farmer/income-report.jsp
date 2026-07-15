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

    private double getDoubleObject(Object value) {
        try {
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

    private String dateOnly(Object value) {
        if (value == null) {
            return "";
        }

        String text = value.toString();

        if (text.length() >= 10) {
            return text.substring(0, 10);
        }

        return "";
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

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "UNKNOWN";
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

    private boolean matchesKeyword(Map<String, Object> income, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(income, "order_no") + " "
                + getString(income, "buyer_name") + " "
                + getString(income, "product_name") + " "
                + getString(income, "payment_method") + " "
                + getString(income, "payment_status") + " "
                + getString(income, "item_status");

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

    private boolean matchesDateRange(Map<String, Object> income,
                                     String dateFrom,
                                     String dateTo) {

        String createdDate = dateOnly(income.get("created_at"));

        if (createdDate.trim().isEmpty()) {
            return true;
        }

        if (dateFrom != null && !dateFrom.trim().isEmpty()) {
            if (createdDate.compareTo(dateFrom.trim()) < 0) {
                return false;
            }
        }

        if (dateTo != null && !dateTo.trim().isEmpty()) {
            if (createdDate.compareTo(dateTo.trim()) > 0) {
                return false;
            }
        }

        return true;
    }

    private int percent(double value, double max) {
        try {
            if (max <= 0) {
                return 0;
            }

            int p = (int) Math.round((value * 100.0) / max);

            if (p < 0) {
                p = 0;
            }

            if (p > 100) {
                p = 100;
            }

            return p;
        } catch (Exception e) {
            return 0;
        }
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

    List<Map<String, Object>> incomeList =
            (List<Map<String, Object>>) request.getAttribute("incomeList");

    if (incomeList == null) {
        response.sendRedirect(contextPath + "/farmer?action=incomeReport");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    double todayIncome = getDoubleObject(request.getAttribute("todayIncome"));
    double monthlyIncome = getDoubleObject(request.getAttribute("monthlyIncome"));
    double totalIncome = getDoubleObject(request.getAttribute("totalIncome"));

    String keyword = request.getParameter("keyword");
    String paymentStatusFilter = request.getParameter("paymentStatus");
    String paymentMethodFilter = request.getParameter("paymentMethod");
    String dateFrom = request.getParameter("dateFrom");
    String dateTo = request.getParameter("dateTo");

    if (keyword == null) {
        keyword = "";
    }

    if (paymentStatusFilter == null) {
        paymentStatusFilter = "";
    }

    if (paymentMethodFilter == null) {
        paymentMethodFilter = "";
    }

    if (dateFrom == null) {
        dateFrom = "";
    }

    if (dateTo == null) {
        dateTo = "";
    }

    List<Map<String, Object>> filteredIncomeList = new ArrayList<Map<String, Object>>();

    double filteredTotal = 0.0;
    double paidIncome = 0.0;
    double pendingIncome = 0.0;
    double failedIncome = 0.0;

    int paidCount = 0;
    int pendingCount = 0;
    int failedCount = 0;
    int cashCount = 0;
    int onlineCount = 0;

    for (Map<String, Object> income : incomeList) {
        String paymentStatus = getString(income, "payment_status");
        String paymentMethod = getString(income, "payment_method");
        double amount = getDouble(income, "total_price");

        if ("PAID".equalsIgnoreCase(paymentStatus)) {
            paidCount++;
            paidIncome += amount;
        } else if ("PENDING".equalsIgnoreCase(paymentStatus)) {
            pendingCount++;
            pendingIncome += amount;
        } else if ("FAILED".equalsIgnoreCase(paymentStatus)) {
            failedCount++;
            failedIncome += amount;
        }

        if ("CASH".equalsIgnoreCase(paymentMethod)
                || "COD".equalsIgnoreCase(paymentMethod)
                || "CASH_ON_DELIVERY".equalsIgnoreCase(paymentMethod)) {
            cashCount++;
        } else {
            onlineCount++;
        }

        if (matchesKeyword(income, keyword)
                && matchesFilter(paymentStatus, paymentStatusFilter)
                && matchesFilter(paymentMethod, paymentMethodFilter)
                && matchesDateRange(income, dateFrom, dateTo)) {

            filteredIncomeList.add(income);
            filteredTotal += amount;
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    int todayPercent = percent(todayIncome, totalIncome);
    int monthlyPercent = percent(monthlyIncome, totalIncome);
    int paidPercent = percent(paidIncome, totalIncome);
    int pendingPercent = percent(pendingIncome, totalIncome);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Income Report - AgriLink LK</title>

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
                radial-gradient(circle at bottom right, rgba(245, 158, 11, 0.10), transparent 28%),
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
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(245, 158, 11, 0.88));
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(6, 95, 70, 0.20);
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
            color: #fef3c7;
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

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn-gray:hover {
            background: #4b5563;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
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
            font-size: 22px;
            font-weight: 950;
            letter-spacing: -0.6px;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 22px;
            align-items: start;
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
            grid-template-columns: 2fr 1fr 1fr 1fr 1fr auto auto auto;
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

        .summary-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 18px;
        }

        .summary-title {
            font-size: 14px;
            font-weight: 950;
            color: #166534;
            margin-bottom: 12px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 10px 0;
            border-bottom: 1px solid #bbf7d0;
            font-size: 14px;
        }

        .summary-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .summary-row span:first-child {
            color: #4b5563;
            font-weight: 800;
        }

        .summary-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
        }

        .bar-box {
            margin-bottom: 18px;
        }

        .bar-label {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            font-size: 13px;
            font-weight: 900;
            color: #374151;
            margin-bottom: 7px;
        }

        .bar {
            height: 12px;
            border-radius: 999px;
            background: #f3f4f6;
            overflow: hidden;
        }

        .bar-fill {
            height: 100%;
            border-radius: 999px;
            background: #22c55e;
        }

        .bar-fill.orange {
            background: #f59e0b;
        }

        .bar-fill.blue {
            background: #3b82f6;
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

        .order-no {
            color: #064e3b;
            font-weight: 950;
            font-size: 15px;
        }

        .product-name {
            color: #111827;
            font-weight: 950;
            font-size: 15px;
        }

        .buyer-name {
            font-weight: 900;
            color: #111827;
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

            .content-grid {
                grid-template-columns: 1fr;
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
            grid-template-columns: repeat(6, minmax(0, 1fr));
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
            grid-template-columns: 2fr 1fr 1fr 1fr 1fr auto auto auto;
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

        .summary-box,
        .bar-box {
            border-radius: 18px;
        }

        @media (max-width: 1299.98px) {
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

            .stats-grid {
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

            .summary-row {
                flex-direction: column;
                gap: 4px;
            }

            .summary-row span:last-child {
                text-align: left !important;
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
                    <div class="hero-badge">📊 Income Report</div>
                    <h1>Farmer Income Report</h1>
                    <p>
                        Welcome, <%= safe(fullName) %>. Track today income, monthly income,
                        total income, payment status, and delivered product income.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=incomeSummary">
                        <i class="bi bi-cash-stack"></i> Summary
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=payments">
                        <i class="bi bi-credit-card"></i> Payments
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=orders">
                        <i class="bi bi-box-seam"></i> Orders
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">☀️</div>
                <div class="stat-title">Today Income</div>
                <div class="stat-value">Rs. <%= money(todayIncome) %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">📅</div>
                <div class="stat-title">Monthly Income</div>
                <div class="stat-value">Rs. <%= money(monthlyIncome) %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💰</div>
                <div class="stat-title">Total Income</div>
                <div class="stat-value">Rs. <%= money(totalIncome) %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Paid Items</div>
                <div class="stat-value"><%= paidCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">⏳</div>
                <div class="stat-title">Pending Items</div>
                <div class="stat-value"><%= pendingCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🔎</div>
                <div class="stat-title">Filtered Total</div>
                <div class="stat-value">Rs. <%= money(filteredTotal) %></div>
            </div>
        </section>

        <div class="content-grid">

            <section class="panel">

                <div class="panel-header">
                    <div>
                        <h2 class="panel-title">Income Records</h2>
                        <p class="panel-subtitle">
                            Showing delivered order items for your products.
                        </p>
                    </div>

                    <div class="count-pill">
                        🔎 Showing <%= filteredIncomeList.size() %> of <%= incomeList.size() %>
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
                        <input type="hidden" name="action" value="incomeReport">

                        <div>
                            <label><i class="bi bi-search"></i> Search</label>
                            <input type="text"
                                   name="keyword"
                                   value="<%= safe(keyword) %>"
                                   placeholder="Search order, buyer, product, payment...">
                        </div>

                        <div>
                            <label>Payment Status</label>
                            <select name="paymentStatus">
                                <option value="">All Status</option>
                                <option value="PENDING" <%= "PENDING".equalsIgnoreCase(paymentStatusFilter) ? "selected" : "" %>>
                                    PENDING
                                </option>
                                <option value="PAID" <%= "PAID".equalsIgnoreCase(paymentStatusFilter) ? "selected" : "" %>>
                                    PAID
                                </option>
                                <option value="FAILED" <%= "FAILED".equalsIgnoreCase(paymentStatusFilter) ? "selected" : "" %>>
                                    FAILED
                                </option>
                                <option value="REFUNDED" <%= "REFUNDED".equalsIgnoreCase(paymentStatusFilter) ? "selected" : "" %>>
                                    REFUNDED
                                </option>
                            </select>
                        </div>

                        <div>
                            <label>Method</label>
                            <select name="paymentMethod">
                                <option value="">All Methods</option>
                                <option value="CASH" <%= "CASH".equalsIgnoreCase(paymentMethodFilter) ? "selected" : "" %>>
                                    CASH
                                </option>
                                <option value="COD" <%= "COD".equalsIgnoreCase(paymentMethodFilter) ? "selected" : "" %>>
                                    COD
                                </option>
                                <option value="CASH_ON_DELIVERY" <%= "CASH_ON_DELIVERY".equalsIgnoreCase(paymentMethodFilter) ? "selected" : "" %>>
                                    CASH ON DELIVERY
                                </option>
                                <option value="CARD" <%= "CARD".equalsIgnoreCase(paymentMethodFilter) ? "selected" : "" %>>
                                    CARD
                                </option>
                                <option value="ONLINE" <%= "ONLINE".equalsIgnoreCase(paymentMethodFilter) ? "selected" : "" %>>
                                    ONLINE
                                </option>
                                <option value="BANK_TRANSFER" <%= "BANK_TRANSFER".equalsIgnoreCase(paymentMethodFilter) ? "selected" : "" %>>
                                    BANK TRANSFER
                                </option>
                            </select>
                        </div>

                        <div>
                            <label>Date From</label>
                            <input type="date" name="dateFrom" value="<%= safe(dateFrom) %>">
                        </div>

                        <div>
                            <label>Date To</label>
                            <input type="date" name="dateTo" value="<%= safe(dateTo) %>">
                        </div>

                        <button type="submit" class="btn btn-primary">
                            Search
                        </button>

                        <a href="<%= contextPath %>/farmer?action=incomeReport" class="btn btn-gray">
                            Reset
                        </a>

                        <a class="btn btn-blue"
                           href="<%= contextPath %>/farmer?action=downloadIncomeReport&amp;keyword=<%= safe(keyword) %>&amp;paymentStatus=<%= safe(paymentStatusFilter) %>&amp;paymentMethod=<%= safe(paymentMethodFilter) %>&amp;dateFrom=<%= safe(dateFrom) %>&amp;dateTo=<%= safe(dateTo) %>">
                            <i class="bi bi-download"></i> Download
                        </a>
                    </form>
                </div>

                <div class="table-wrap">
                    <table>
                        <thead>
                        <tr>
                            <th>Order</th>
                            <th>Buyer</th>
                            <th>Product</th>
                            <th>Quantity</th>
                            <th>Unit Price</th>
                            <th>Income</th>
                            <th>Payment</th>
                            <th>Date</th>
                            <th>Action</th>
                        </tr>
                        </thead>

                        <tbody>
                        <% if (filteredIncomeList.isEmpty()) { %>

                            <tr>
                                <td colspan="9">
                                    <div class="empty-state">
                                        <div class="empty-icon">📊</div>
                                        <div class="empty-title">No Income Records Found</div>
                                        <div class="empty-text">
                                            Delivered product income records will appear here.
                                        </div>
                                    </div>
                                </td>
                            </tr>

                        <% } else { %>

                            <%
                                for (Map<String, Object> income : filteredIncomeList) {
                                    int orderId = getInt(income, "order_id");
                                    int orderItemId = getInt(income, "order_item_id");
                                    int productId = getInt(income, "product_id");

                                    String orderNo = getString(income, "order_no");
                                    String buyerName = getString(income, "buyer_name");
                                    String productName = getString(income, "product_name");
                                    String unitType = getString(income, "unit_type");
                                    String paymentMethod = getString(income, "payment_method");
                                    String paymentStatus = getString(income, "payment_status");
                                    String itemStatus = getString(income, "item_status");

                                    double quantity = getDouble(income, "quantity");
                            %>

                                <tr>
                                    <td>
                                        <div class="order-no">
                                            <%= orderNo.trim().isEmpty() ? "-" : safe(orderNo) %>
                                        </div>
                                        <div class="small-text">
                                            Order ID: #<%= orderId %><br>
                                            Item ID: #<%= orderItemId %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="buyer-name">
                                            <%= buyerName.trim().isEmpty() ? "-" : safe(buyerName) %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="product-name">
                                            <%= productName.trim().isEmpty() ? "-" : safe(productName) %>
                                        </div>
                                        <div class="small-text">
                                            Product ID: #<%= productId %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="main-amount">
                                            <%= String.format(Locale.US, "%,.2f", quantity) %>
                                            <%= safe(unitType) %>
                                        </div>
                                    </td>

                                    <td>
                                        Rs. <%= money(income.get("unit_price")) %>
                                    </td>

                                    <td>
                                        <div class="main-amount">
                                            Rs. <%= money(income.get("total_price")) %>
                                        </div>
                                    </td>

                                    <td>
                                        <span class="badge badge-blue">
                                            <%= paymentMethod.trim().isEmpty()
                                                    ? "UNKNOWN"
                                                    : statusText(paymentMethod) %>
                                        </span>
                                        <br>
                                        <span class="badge <%= badgeClass(paymentStatus) %>">
                                            <%= statusText(paymentStatus) %>
                                        </span>
                                        <br>
                                        <span class="badge <%= badgeClass(itemStatus) %>">
                                            <%= statusText(itemStatus) %>
                                        </span>
                                    </td>

                                    <td>
                                        <div class="small-text">
                                            <%= safe(dateText(income.get("created_at"))) %>
                                        </div>
                                    </td>

                                    <td>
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