<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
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

    private String safeText(Object value) {
        if (value == null) {
            return "";
        }

        String text = value.toString();

        text = text.replace("&", "&amp;");
        text = text.replace("<", "&lt;");
        text = text.replace(">", "&gt;");
        text = text.replace("\"", "&quot;");
        text = text.replace("'", "&#x27;");

        return text;
    }

    private String money(double value) {
        return String.format("%,.2f", value);
    }

    private int percentage(int value, int total) {
        if (total <= 0) {
            return 0;
        }

        int result = (int) Math.round((value * 100.0) / total);

        if (result < 0) {
            return 0;
        }

        if (result > 100) {
            return 100;
        }

        return result;
    }
%>

<%
    String contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Object roleObj = session.getAttribute("role");

    String role = roleObj == null
            ? ""
            : roleObj.toString();

    if (!"FARMER".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    if (request.getAttribute("myProducts") == null) {
        response.sendRedirect(
                contextPath + "/farmer?action=dashboard"
        );
        return;
    }

    String fullName = safeText(
            session.getAttribute("fullName")
    );

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    int myProducts = getIntValue(
            request.getAttribute("myProducts")
    );

    int activeProducts = getIntValue(
            request.getAttribute("activeProducts")
    );

    int lowStockProducts = getIntValue(
            request.getAttribute("lowStockProducts")
    );

    int totalOrders = getIntValue(
            request.getAttribute("totalOrders")
    );

    int pendingOrders = getIntValue(
            request.getAttribute("pendingOrders")
    );

    int completedOrders = getIntValue(
            request.getAttribute("completedOrders")
    );

    double todayIncome = getDoubleValue(
            request.getAttribute("todayIncome")
    );

    double monthlyIncome = getDoubleValue(
            request.getAttribute("monthlyIncome")
    );

    double totalIncome = getDoubleValue(
            request.getAttribute("totalIncome")
    );

    int inactiveProducts = myProducts - activeProducts;

    if (inactiveProducts < 0) {
        inactiveProducts = 0;
    }

    int activeProductPercent = percentage(
            activeProducts,
            myProducts
    );

    int lowStockPercent = percentage(
            lowStockProducts,
            myProducts
    );

    int pendingOrderPercent = percentage(
            pendingOrders,
            totalOrders
    );

    int completedOrderPercent = percentage(
            completedOrders,
            totalOrders
    );

    int inactiveProductPercent = percentage(
            inactiveProducts,
            myProducts
    );

    int stockHealthPercent = 100;

    if (activeProducts > 0) {

        stockHealthPercent = percentage(
                activeProducts - lowStockProducts,
                activeProducts
        );
    }

    int hour = java.util.Calendar
            .getInstance()
            .get(java.util.Calendar.HOUR_OF_DAY);

    String greeting = "Welcome back";

    if (hour < 12) {
        greeting = "Good Morning";
    } else if (hour < 17) {
        greeting = "Good Afternoon";
    } else {
        greeting = "Good Evening";
    }

    String stockStatusText =
            lowStockProducts > 0
                    ? "Need Attention"
                    : "Healthy";

    String orderStatusText =
            pendingOrders > 0
                    ? "Pending Orders Available"
                    : "No Pending Orders";
%>

<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        Farmer Dashboard - AgriLink LK
    </title>


    <!-- Bootstrap CSS -->

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">


    <!-- Bootstrap Icons -->

    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
          rel="stylesheet">


    <style>

        :root {
            --sidebar-width: 270px;

            --primary-green: #16a34a;
            --dark-green: #047857;
            --deep-green: #065f46;

            --page-bg: #f4f7fb;

            --text-main: #0f172a;
            --text-muted: #64748b;

            --card-border: #e2e8f0;
        }


        * {
            box-sizing: border-box;
        }


        html {
            scroll-behavior: smooth;
        }


        body {
            margin: 0;

            min-height: 100vh;

            overflow-x: hidden;

            font-family:
                Arial,
                Helvetica,
                sans-serif;

            color: var(--text-main);

            background:
                radial-gradient(
                    circle at top left,
                    rgba(34, 197, 94, 0.15),
                    transparent 30%
                ),

                radial-gradient(
                    circle at bottom right,
                    rgba(59, 130, 246, 0.10),
                    transparent 28%
                ),

                var(--page-bg);
        }


        .farmer-main-content {
            margin-left: var(--sidebar-width);

            min-height: 100vh;

            transition:
                margin-left 0.25s ease;
        }


        .dashboard-wrapper {
            width: 100%;

            padding:
                24px
                32px
                40px;
        }


        /* ========================================
           HERO
           ======================================== */


        .dashboard-hero {
            position: relative;

            overflow: hidden;

            border: none;

            border-radius: 30px;

            color: white;

            background:
                radial-gradient(
                    circle at 95% 10%,
                    rgba(255, 255, 255, 0.22),
                    transparent 20%
                ),

                linear-gradient(
                    120deg,
                    #713a32 0%,
                    #4f6647 43%,
                    #16a34a 100%
                );

            box-shadow:
                0 22px 48px
                rgba(15, 23, 42, 0.16);
        }


        .dashboard-hero::after {
            content: "";

            position: absolute;

            width: 270px;
            height: 270px;

            border-radius: 50%;

            top: -100px;
            right: -75px;

            background:
                rgba(255, 255, 255, 0.12);

            pointer-events: none;
        }


        .dashboard-hero .card-body {
            position: relative;

            z-index: 2;

            padding:
                34px
                36px;
        }


        .hero-badge {
            display: inline-flex;

            align-items: center;

            gap: 8px;

            padding:
                8px
                15px;

            border-radius: 999px;

            background:
                rgba(255, 255, 255, 0.15);

            border:
                1px solid
                rgba(255, 255, 255, 0.24);

            font-size: 12px;

            font-weight: 800;
        }


        .hero-title {
            margin-top: 18px;

            margin-bottom: 10px;

            font-size:
                clamp(
                    2rem,
                    4vw,
                    2.65rem
                );

            font-weight: 900;

            line-height: 1.1;

            letter-spacing: -1px;
        }


        .hero-description {
            max-width: 780px;

            margin-bottom: 0;

            color: #ecfdf5;

            font-size: 15px;

            line-height: 1.7;
        }


        .hero-action-btn {
            display: inline-flex;

            align-items: center;

            justify-content: center;

            gap: 7px;

            min-height: 44px;

            padding:
                10px
                15px;

            border-radius: 14px;

            font-size: 13px;

            font-weight: 800;

            transition:
                0.2s ease;
        }


        .hero-action-btn:hover {
            transform: translateY(-2px);
        }


        .hero-income-card {
            height: 100%;

            min-height: 220px;

            padding: 22px;

            border-radius: 23px;

            border:
                1px solid
                rgba(255, 255, 255, 0.25);

            background:
                rgba(255, 255, 255, 0.15);

            backdrop-filter:
                blur(12px);

            -webkit-backdrop-filter:
                blur(12px);
        }


        .hero-income-icon {
            width: 52px;
            height: 52px;

            display: flex;

            align-items: center;

            justify-content: center;

            border-radius: 17px;

            background:
                rgba(255, 255, 255, 0.17);

            font-size: 23px;
        }


        .hero-income-label {
            margin-top: 18px;

            color: #dcfce7;

            font-size: 12px;

            font-weight: 800;

            text-transform: uppercase;

            letter-spacing: 0.5px;
        }


        .hero-income-value {
            margin-top: 8px;

            font-size:
                clamp(
                    1.6rem,
                    3vw,
                    2rem
                );

            font-weight: 900;

            word-break: break-word;
        }


        .hero-income-note {
            margin-top: 8px;

            color: #bbf7d0;

            font-size: 12px;

            line-height: 1.5;
        }


        /* ========================================
           COMMON CARDS
           ======================================== */


        .dashboard-card {
            height: 100%;

            overflow: hidden;

            border:
                1px solid
                var(--card-border);

            border-radius: 23px;

            background:
                rgba(255, 255, 255, 0.97);

            box-shadow:
                0 14px 30px
                rgba(15, 23, 42, 0.07);

            transition:
                transform 0.2s ease,
                box-shadow 0.2s ease;
        }


        .dashboard-card:hover {
            transform: translateY(-3px);

            box-shadow:
                0 20px 40px
                rgba(15, 23, 42, 0.10);
        }


        /* ========================================
           STAT CARDS
           ======================================== */


        .stat-card {
            position: relative;

            min-height: 165px;
        }


        .stat-card::after {
            content: "";

            position: absolute;

            width: 95px;
            height: 95px;

            top: -35px;
            right: -35px;

            border-radius: 50%;

            background:
                rgba(34, 197, 94, 0.11);
        }


        .stat-card.stat-blue::after {
            background:
                rgba(37, 99, 235, 0.11);
        }


        .stat-card.stat-orange::after {
            background:
                rgba(249, 115, 22, 0.13);
        }


        .stat-card.stat-red::after {
            background:
                rgba(220, 38, 38, 0.11);
        }


        .stat-card.stat-purple::after {
            background:
                rgba(124, 58, 237, 0.11);
        }


        .stat-card .card-body {
            position: relative;

            z-index: 2;

            padding: 19px;
        }


        .stat-icon {
            width: 48px;
            height: 48px;

            display: flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            border-radius: 16px;

            background: #dcfce7;

            color: #166534;

            font-size: 21px;
        }


        .stat-blue .stat-icon {
            background: #dbeafe;

            color: #1d4ed8;
        }


        .stat-orange .stat-icon {
            background: #ffedd5;

            color: #c2410c;
        }


        .stat-red .stat-icon {
            background: #fee2e2;

            color: #b91c1c;
        }


        .stat-purple .stat-icon {
            background: #ede9fe;

            color: #6d28d9;
        }


        .stat-label {
            margin: 0;

            color: var(--text-muted);

            font-size: 11px;

            font-weight: 800;

            letter-spacing: 0.45px;

            text-transform: uppercase;
        }


        .stat-value {
            margin-top: 9px;

            font-size: 29px;

            font-weight: 900;

            letter-spacing: -0.8px;
        }


        .stat-note {
            min-height: 34px;

            margin-top: 6px;

            color: var(--text-muted);

            font-size: 12px;

            line-height: 1.45;
        }


        .progress {
            height: 8px;

            border-radius: 999px;

            background: #e5e7eb;
        }


        .progress-bar {
            border-radius: 999px;
        }


        .progress-green {
            background:
                linear-gradient(
                    90deg,
                    #16a34a,
                    #4ade80
                );
        }


        .progress-blue {
            background:
                linear-gradient(
                    90deg,
                    #2563eb,
                    #60a5fa
                );
        }


        .progress-orange {
            background:
                linear-gradient(
                    90deg,
                    #f97316,
                    #fb923c
                );
        }


        .progress-red {
            background:
                linear-gradient(
                    90deg,
                    #dc2626,
                    #f87171
                );
        }


        .progress-purple {
            background:
                linear-gradient(
                    90deg,
                    #7c3aed,
                    #a78bfa
                );
        }


        /* ========================================
           INCOME CARDS
           ======================================== */


        .income-card .card-body {
            display: flex;

            align-items: center;

            gap: 15px;

            padding: 19px 20px;
        }


        .income-icon {
            width: 50px;
            height: 50px;

            display: flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            border-radius: 16px;

            background: #ecfdf5;

            color: #047857;

            font-size: 21px;
        }


        .income-card.income-monthly
        .income-icon {
            background: #eff6ff;

            color: #2563eb;
        }


        .income-card.income-total
        .income-icon {
            background: #f5f3ff;

            color: #7c3aed;
        }


        .income-label {
            color: var(--text-muted);

            font-size: 11px;

            font-weight: 800;

            letter-spacing: 0.45px;

            text-transform: uppercase;
        }


        .income-value {
            margin-top: 5px;

            color: var(--deep-green);

            font-size: 22px;

            font-weight: 900;

            word-break: break-word;
        }


        .income-note {
            margin-top: 4px;

            color: var(--text-muted);

            font-size: 12px;
        }


        /* ========================================
           PANEL
           ======================================== */


        .panel-card {
            border:
                1px solid
                var(--card-border);

            border-radius: 25px;

            background:
                rgba(255, 255, 255, 0.97);

            box-shadow:
                0 14px 30px
                rgba(15, 23, 42, 0.07);
        }


        .panel-card .card-body {
            padding: 21px;
        }


        .panel-title {
            margin-bottom: 3px;

            font-size: 19px;

            font-weight: 850;

            letter-spacing: -0.35px;
        }


        .panel-subtitle {
            margin-bottom: 0;

            color: var(--text-muted);

            font-size: 12px;
        }


        /* ========================================
           QUICK ACTIONS
           ======================================== */


        .quick-action {
            height: 100%;

            display: flex;

            align-items: center;

            gap: 12px;

            padding: 14px;

            text-decoration: none;

            color: var(--text-main);

            border:
                1px solid
                #e5e7eb;

            border-radius: 18px;

            background: #f8fafc;

            transition:
                0.2s ease;
        }


        .quick-action:hover {
            color: var(--text-main);

            border-color: #86efac;

            background: #ecfdf5;

            transform: translateY(-2px);

            box-shadow:
                0 12px 22px
                rgba(15, 23, 42, 0.08);
        }


        .quick-icon {
            width: 43px;
            height: 43px;

            display: flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            border-radius: 14px;

            background: #dcfce7;

            color: #047857;

            font-size: 19px;
        }


        .quick-blue .quick-icon {
            background: #dbeafe;

            color: #2563eb;
        }


        .quick-orange .quick-icon {
            background: #ffedd5;

            color: #ea580c;
        }


        .quick-purple .quick-icon {
            background: #ede9fe;

            color: #7c3aed;
        }


        .quick-red .quick-icon {
            background: #fee2e2;

            color: #dc2626;
        }


        .quick-title {
            margin-bottom: 3px;

            font-size: 14px;

            font-weight: 850;
        }


        .quick-description {
            color: var(--text-muted);

            font-size: 11px;

            line-height: 1.45;
        }


        /* ========================================
           PERFORMANCE STATUS
           ======================================== */


        .status-item {
            padding: 14px;

            border:
                1px solid
                #e5e7eb;

            border-radius: 18px;

            background: #f8fafc;
        }


        .status-icon {
            width: 35px;
            height: 35px;

            display: flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            border-radius: 12px;

            background: #dcfce7;

            color: #047857;
        }


        .status-name {
            font-size: 13px;

            font-weight: 850;
        }


        .status-percent {
            color: #047857;

            font-size: 12px;

            font-weight: 850;
        }


        .status-note {
            margin-top: 7px;

            color: var(--text-muted);

            font-size: 11px;

            line-height: 1.45;
        }


        /* ========================================
           CHART
           ======================================== */


        .chart-container {
            position: relative;

            width: 100%;

            height: 320px;
        }


        /* ========================================
           SUMMARY TABLE
           ======================================== */


        .table-responsive {
            border:
                1px solid
                #e5e7eb;

            border-radius: 18px;
        }


        .summary-table {
            margin-bottom: 0;

            min-width: 800px;

            vertical-align: middle;
        }


        .summary-table thead th {
            padding: 14px;

            border-bottom:
                1px solid
                #d1fae5;

            background: #ecfdf5;

            color: #047857;

            font-size: 11px;

            font-weight: 850;

            letter-spacing: 0.45px;

            text-transform: uppercase;

            white-space: nowrap;
        }


        .summary-table tbody td {
            padding: 14px;

            border-bottom:
                1px solid
                #f1f5f9;

            color: #374151;

            font-size: 13px;
        }


        .summary-table tbody tr:last-child td {
            border-bottom: none;
        }


        .summary-table tbody tr:hover td {
            background: #fafafa;
        }


        .table-area {
            display: flex;

            align-items: center;

            gap: 9px;

            min-width: 150px;

            color: var(--text-main);

            font-weight: 800;
        }


        .table-icon {
            width: 32px;
            height: 32px;

            display: inline-flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            border-radius: 11px;

            background: #dcfce7;

            color: #047857;
        }


        .custom-badge {
            display: inline-flex;

            align-items: center;

            justify-content: center;

            padding:
                6px
                10px;

            border-radius: 999px;

            font-size: 11px;

            font-weight: 800;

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


        /* ========================================
           RESPONSIVE
           ======================================== */


        @media (max-width: 1199.98px) {

            .dashboard-wrapper {
                padding:
                    22px
                    24px
                    35px;
            }

        }


        @media (max-width: 991.98px) {

            .farmer-main-content {
                margin-left: 230px;
            }

            .dashboard-wrapper {
                padding:
                    20px;
            }

            .dashboard-hero .card-body {
                padding:
                    28px;
            }

            .chart-container {
                height: 290px;
            }

        }


        @media (max-width: 767.98px) {

            .farmer-main-content {
                margin-left: 0;
            }

            .dashboard-wrapper {
                padding:
                    14px;
            }

            .dashboard-hero {
                border-radius: 22px;
            }

            .dashboard-hero .card-body {
                padding:
                    22px
                    18px;
            }

            .hero-title {
                font-size: 28px;
            }

            .hero-description {
                font-size: 13px;
            }

            .hero-action-btn {
                width: 100%;
            }

            .hero-income-card {
                min-height: auto;
            }

            .dashboard-card,
            .panel-card {
                border-radius: 19px;
            }

            .panel-card .card-body {
                padding: 17px;
            }

            .chart-container {
                height: 260px;
            }

        }


        @media (max-width: 575.98px) {

            .dashboard-wrapper {
                padding:
                    10px;
            }

            .dashboard-hero .card-body {
                padding:
                    20px
                    15px;
            }

            .hero-title {
                font-size: 25px;
            }

            .hero-income-value {
                font-size: 24px;
            }

            .stat-value {
                font-size: 25px;
            }

            .income-card .card-body {
                padding: 16px;
            }

            .income-value {
                font-size: 19px;
            }

            .panel-title {
                font-size: 17px;
            }

            .chart-container {
                height: 230px;
            }

        }

    </style>

</head>


<body>


<!-- Farmer Sidebar -->

<jsp:include page="/includes/farmer-farmer-sidebar.jsp" />


<!-- Main Content -->

<main class="farmer-main-content">

    <div class="dashboard-wrapper">


        <!-- ========================================
             HERO
             ======================================== -->


        <section class="card dashboard-hero mb-4">

            <div class="card-body">

                <div class="row align-items-center g-4">


                    <!-- Hero Left -->

                    <div class="col-12 col-xl-8">

                        <div class="hero-badge">

                            <i class="bi bi-flower1"></i>

                            Farmer Control Center

                        </div>


                        <h1 class="hero-title">

                            Farmer Dashboard

                        </h1>


                        <p class="hero-description">

                            <%= greeting %>, <strong><%= fullName %></strong>.

                            Manage your farm products,
                            update stock,
                            check buyer orders,
                            track delivery progress,
                            and view income performance
                            in one place.

                        </p>


                        <div class="row g-2 mt-3">

                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=products"
                                   class="btn btn-light hero-action-btn w-100">

                                    <i class="bi bi-box-seam"></i>

                                    My Products

                                </a>

                            </div>


                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=addProduct"
                                   class="btn btn-outline-light hero-action-btn w-100">

                                    <i class="bi bi-plus-circle"></i>

                                    Add Product

                                </a>

                            </div>


                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=orders"
                                   class="btn btn-outline-light hero-action-btn w-100">

                                    <i class="bi bi-receipt"></i>

                                    View Orders

                                </a>

                            </div>


                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=lowStock"
                                   class="btn btn-outline-light hero-action-btn w-100">

                                    <i class="bi bi-exclamation-triangle"></i>

                                    Low Stock

                                </a>

                            </div>

                        </div>

                    </div>


                    <!-- Hero Income -->

                    <div class="col-12 col-xl-4">

                        <div class="hero-income-card">

                            <div class="hero-income-icon">

                                <i class="bi bi-cash-stack"></i>

                            </div>


                            <div class="hero-income-label">

                                Total Income

                            </div>


                            <div class="hero-income-value">

                                Rs. <%= money(totalIncome) %>

                            </div>


                            <div class="hero-income-note">

                                Income generated from
                                completed or delivered orders.

                            </div>

                        </div>

                    </div>

                </div>

            </div>

        </section>


        <!-- ========================================
             STATISTICS
             ======================================== -->


        <section class="row g-3 mb-4">


            <!-- My Products -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card dashboard-card stat-card">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    My Products

                                </p>


                                <div class="stat-value">

                                    <%= myProducts %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-basket2"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            All products added by you.

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-green"
                                 style="width:
                                 <%= myProducts > 0 ? 100 : 0 %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Active Products -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card
                            stat-blue">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Active Products

                                </p>


                                <div class="stat-value">

                                    <%= activeProducts %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-check-circle"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            <%= activeProductPercent %>%
                            of products are active.

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-blue"
                                 style="width:
                                 <%= activeProductPercent %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Low Stock -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card
                            <%= lowStockProducts > 0
                                    ? "stat-red"
                                    : "" %>">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Low Stock

                                </p>


                                <div class="stat-value">

                                    <%= lowStockProducts %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-exclamation-triangle"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            <%= stockStatusText %>

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar
                                        <%= lowStockProducts > 0
                                                ? "progress-red"
                                                : "progress-green" %>"
                                 style="width:
                                 <%= lowStockPercent %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Total Orders -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card
                            stat-purple">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Total Orders

                                </p>


                                <div class="stat-value">

                                    <%= totalOrders %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-cart3"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            Orders related to your products.

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-purple"
                                 style="width:
                                 <%= totalOrders > 0 ? 100 : 0 %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Pending Orders -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card
                            stat-orange">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Pending Orders

                                </p>


                                <div class="stat-value">

                                    <%= pendingOrders %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-hourglass-split"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            <%= orderStatusText %>

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-orange"
                                 style="width:
                                 <%= pendingOrderPercent %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Completed Orders -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Completed Orders

                                </p>


                                <div class="stat-value">

                                    <%= completedOrders %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-flag"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            <%= completedOrderPercent %>%
                            completion rate.

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-green"
                                 style="width:
                                 <%= completedOrderPercent %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Stock Health -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card
                            stat-blue">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Stock Health

                                </p>


                                <div class="stat-value">

                                    <%= stockHealthPercent %>%

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-bar-chart-line"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            Based on active and
                            low-stock products.

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-blue"
                                 style="width:
                                 <%= stockHealthPercent %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Inactive Products -->

            <div class="col-12 col-sm-6 col-xl-3">

                <div class="card
                            dashboard-card
                            stat-card
                            stat-red">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <p class="stat-label">

                                    Inactive Products

                                </p>


                                <div class="stat-value">

                                    <%= inactiveProducts %>

                                </div>

                            </div>


                            <div class="stat-icon">

                                <i class="bi bi-slash-circle"></i>

                            </div>

                        </div>


                        <div class="stat-note">

                            Products not currently active.

                        </div>


                        <div class="progress mt-3">

                            <div class="progress-bar progress-red"
                                 style="width:
                                 <%= inactiveProductPercent %>%">

                            </div>

                        </div>

                    </div>

                </div>

            </div>

        </section>


        <!-- ========================================
             INCOME CARDS
             ======================================== -->


        <section class="row g-3 mb-4">


            <!-- Today -->

            <div class="col-12 col-md-4">

                <div class="card
                            dashboard-card
                            income-card">

                    <div class="card-body">

                        <div class="income-icon">

                            <i class="bi bi-cash"></i>

                        </div>


                        <div>

                            <div class="income-label">

                                Today Income

                            </div>


                            <div class="income-value">

                                Rs. <%= money(todayIncome) %>

                            </div>


                            <div class="income-note">

                                Income earned today.

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Monthly -->

            <div class="col-12 col-md-4">

                <div class="card
                            dashboard-card
                            income-card
                            income-monthly">

                    <div class="card-body">

                        <div class="income-icon">

                            <i class="bi bi-calendar3"></i>

                        </div>


                        <div>

                            <div class="income-label">

                                Monthly Income

                            </div>


                            <div class="income-value">

                                Rs. <%= money(monthlyIncome) %>

                            </div>


                            <div class="income-note">

                                Income earned this month.

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Total -->

            <div class="col-12 col-md-4">

                <div class="card
                            dashboard-card
                            income-card
                            income-total">

                    <div class="card-body">

                        <div class="income-icon">

                            <i class="bi bi-bank"></i>

                        </div>


                        <div>

                            <div class="income-label">

                                Total Income

                            </div>


                            <div class="income-value">

                                Rs. <%= money(totalIncome) %>

                            </div>


                            <div class="income-note">

                                Total completed-order income.

                            </div>

                        </div>

                    </div>

                </div>

            </div>

        </section>


        <!-- ========================================
             QUICK ACTIONS + PERFORMANCE
             ======================================== -->


        <section class="row g-4 mb-4">


            <!-- Quick Actions -->

            <div class="col-12 col-xl-7">

                <div class="card panel-card h-100">

                    <div class="card-body">

                        <div class="mb-3">

                            <h2 class="panel-title">

                                Quick Actions

                            </h2>


                            <p class="panel-subtitle">

                                Fast links for farmer management.

                            </p>

                        </div>


                        <div class="row g-3">


                            <div class="col-12 col-md-6">

                                <a class="quick-action"
                                   href="<%= contextPath %>/farmer?action=addProduct">

                                    <div class="quick-icon">

                                        <i class="bi bi-plus-circle"></i>

                                    </div>


                                    <div>

                                        <div class="quick-title">

                                            Add Product

                                        </div>


                                        <div class="quick-description">

                                            Add vegetables,
                                            fruits,
                                            or other farm products.

                                        </div>

                                    </div>

                                </a>

                            </div>


                            <div class="col-12 col-md-6">

                                <a class="quick-action quick-blue"
                                   href="<%= contextPath %>/farmer?action=products">

                                    <div class="quick-icon">

                                        <i class="bi bi-box-seam"></i>

                                    </div>


                                    <div>

                                        <div class="quick-title">

                                            My Products

                                        </div>


                                        <div class="quick-description">

                                            Update price,
                                            images,
                                            quantity,
                                            and status.

                                        </div>

                                    </div>

                                </a>

                            </div>


                            <div class="col-12 col-md-6">

                                <a class="quick-action quick-orange"
                                   href="<%= contextPath %>/farmer?action=orders">

                                    <div class="quick-icon">

                                        <i class="bi bi-receipt"></i>

                                    </div>


                                    <div>

                                        <div class="quick-title">

                                            Orders

                                        </div>


                                        <div class="quick-description">

                                            Check buyer orders
                                            and prepare items.

                                        </div>

                                    </div>

                                </a>

                            </div>


                            <div class="col-12 col-md-6">

                                <a class="quick-action quick-purple"
                                   href="<%= contextPath %>/farmer?action=deliveries">

                                    <div class="quick-icon">

                                        <i class="bi bi-truck"></i>

                                    </div>


                                    <div>

                                        <div class="quick-title">

                                            Deliveries

                                        </div>


                                        <div class="quick-description">

                                            Track delivery status
                                            and completion.

                                        </div>

                                    </div>

                                </a>

                            </div>


                            <div class="col-12 col-md-6">

                                <a class="quick-action"
                                   href="<%= contextPath %>/farmer?action=payments">

                                    <div class="quick-icon">

                                        <i class="bi bi-credit-card"></i>

                                    </div>


                                    <div>

                                        <div class="quick-title">

                                            Payments

                                        </div>


                                        <div class="quick-description">

                                            View payment details
                                            and income records.

                                        </div>

                                    </div>

                                </a>

                            </div>


                            <div class="col-12 col-md-6">

                                <a class="quick-action quick-red"
                                   href="<%= contextPath %>/farmer?action=profile">

                                    <div class="quick-icon">

                                        <i class="bi bi-person"></i>

                                    </div>


                                    <div>

                                        <div class="quick-title">

                                            My Profile

                                        </div>


                                        <div class="quick-description">

                                            Update farmer
                                            account information.

                                        </div>

                                    </div>

                                </a>

                            </div>

                        </div>

                    </div>

                </div>

            </div>


            <!-- Performance Status -->

            <div class="col-12 col-xl-5">

                <div class="card panel-card h-100">

                    <div class="card-body">

                        <div class="mb-3">

                            <h2 class="panel-title">

                                Performance Status

                            </h2>


                            <p class="panel-subtitle">

                                Live summary from database values.

                            </p>

                        </div>


                        <div class="d-flex
                                    flex-column
                                    gap-3">


                            <!-- Product Activity -->

                            <div class="status-item">

                                <div class="d-flex
                                            justify-content-between
                                            align-items-center
                                            gap-3">

                                    <div class="d-flex
                                                align-items-center
                                                gap-2">

                                        <div class="status-icon">

                                            <i class="bi bi-check-circle"></i>

                                        </div>


                                        <div class="status-name">

                                            Product Activity

                                        </div>

                                    </div>


                                    <div class="status-percent">

                                        <%= activeProductPercent %>%

                                    </div>

                                </div>


                                <div class="progress mt-2">

                                    <div class="progress-bar progress-green"
                                         style="width:
                                         <%= activeProductPercent %>%">

                                    </div>

                                </div>


                                <div class="status-note">

                                    <%= activeProducts %>
                                    active products out of
                                    <%= myProducts %>
                                    total products.

                                </div>

                            </div>


                            <!-- Order Completion -->

                            <div class="status-item">

                                <div class="d-flex
                                            justify-content-between
                                            align-items-center
                                            gap-3">

                                    <div class="d-flex
                                                align-items-center
                                                gap-2">

                                        <div class="status-icon">

                                            <i class="bi bi-flag"></i>

                                        </div>


                                        <div class="status-name">

                                            Order Completion

                                        </div>

                                    </div>


                                    <div class="status-percent">

                                        <%= completedOrderPercent %>%

                                    </div>

                                </div>


                                <div class="progress mt-2">

                                    <div class="progress-bar progress-blue"
                                         style="width:
                                         <%= completedOrderPercent %>%">

                                    </div>

                                </div>


                                <div class="status-note">

                                    <%= completedOrders %>
                                    completed orders out of
                                    <%= totalOrders %>
                                    total orders.

                                </div>

                            </div>


                            <!-- Pending Orders -->

                            <div class="status-item">

                                <div class="d-flex
                                            justify-content-between
                                            align-items-center
                                            gap-3">

                                    <div class="d-flex
                                                align-items-center
                                                gap-2">

                                        <div class="status-icon">

                                            <i class="bi bi-hourglass-split"></i>

                                        </div>


                                        <div class="status-name">

                                            Pending Orders

                                        </div>

                                    </div>


                                    <div class="status-percent">

                                        <%= pendingOrderPercent %>%

                                    </div>

                                </div>


                                <div class="progress mt-2">

                                    <div class="progress-bar progress-orange"
                                         style="width:
                                         <%= pendingOrderPercent %>%">

                                    </div>

                                </div>


                                <div class="status-note">

                                    <%= pendingOrders %>
                                    order(s) need farmer attention.

                                </div>

                            </div>


                            <!-- Stock Health -->

                            <div class="status-item">

                                <div class="d-flex
                                            justify-content-between
                                            align-items-center
                                            gap-3">

                                    <div class="d-flex
                                                align-items-center
                                                gap-2">

                                        <div class="status-icon">

                                            <i class="bi bi-bar-chart-line"></i>

                                        </div>


                                        <div class="status-name">

                                            Stock Health

                                        </div>

                                    </div>


                                    <div class="status-percent">

                                        <%= stockHealthPercent %>%

                                    </div>

                                </div>


                                <div class="progress mt-2">

                                    <div class="progress-bar
                                                <%= stockHealthPercent < 60
                                                        ? "progress-red"
                                                        : "progress-green" %>"
                                         style="width:
                                         <%= stockHealthPercent %>%">

                                    </div>

                                </div>


                                <div class="status-note">

                                    <%= lowStockProducts %>
                                    product(s) are below
                                    the reorder level.

                                </div>

                            </div>

                        </div>

                    </div>

                </div>

            </div>

        </section>


        <!-- ========================================
             INCOME CHART
             ======================================== -->


        <section class="card panel-card mb-4">

            <div class="card-body">

                <div class="mb-3">

                    <h2 class="panel-title">

                        Income Overview

                    </h2>


                    <p class="panel-subtitle">

                        Today,
                        monthly,
                        and total income chart.

                    </p>

                </div>


                <div class="chart-container">

                    <canvas id="incomeChart"></canvas>

                </div>

            </div>

        </section>


        <!-- ========================================
             FARMER SUMMARY
             ======================================== -->


        <section class="card panel-card">

            <div class="card-body">

                <div class="mb-3">

                    <h2 class="panel-title">

                        Farmer Summary

                    </h2>


                    <p class="panel-subtitle">

                        Recommended actions based
                        on your current database values.

                    </p>

                </div>


                <div class="table-responsive">

                    <table class="table
                                  table-hover
                                  summary-table">

                        <thead>

                            <tr>

                                <th>Area</th>

                                <th>Current Value</th>

                                <th>Status</th>

                                <th>
                                    Recommended Farmer Action
                                </th>

                            </tr>

                        </thead>


                        <tbody>


                            <!-- Products -->

                            <tr>

                                <td>

                                    <div class="table-area">

                                        <span class="table-icon">

                                            <i class="bi bi-basket2"></i>

                                        </span>

                                        Products

                                    </div>

                                </td>


                                <td>

                                    <%= myProducts %>

                                </td>


                                <td>

                                    <span class="custom-badge badge-green">

                                        Available

                                    </span>

                                </td>


                                <td>

                                    Add new products and
                                    keep product details updated.

                                </td>

                            </tr>


                            <!-- Active Products -->

                            <tr>

                                <td>

                                    <div class="table-area">

                                        <span class="table-icon">

                                            <i class="bi bi-check-circle"></i>

                                        </span>

                                        Active Products

                                    </div>

                                </td>


                                <td>

                                    <%= activeProducts %>

                                </td>


                                <td>

                                    <span class="custom-badge badge-blue">

                                        <%= activeProductPercent %>%
                                        Active

                                    </span>

                                </td>


                                <td>

                                    Make sure available products
                                    are active in the marketplace.

                                </td>

                            </tr>


                            <!-- Low Stock -->

                            <tr>

                                <td>

                                    <div class="table-area">

                                        <span class="table-icon">

                                            <i class="bi bi-exclamation-triangle"></i>

                                        </span>

                                        Low Stock

                                    </div>

                                </td>


                                <td>

                                    <%= lowStockProducts %>

                                </td>


                                <td>

                                    <% if (lowStockProducts > 0) { %>

                                        <span class="custom-badge badge-red">

                                            Need Update

                                        </span>

                                    <% } else { %>

                                        <span class="custom-badge badge-green">

                                            Good

                                        </span>

                                    <% } %>

                                </td>


                                <td>

                                    Update quantity for
                                    low-stock products.

                                </td>

                            </tr>


                            <!-- Pending Orders -->

                            <tr>

                                <td>

                                    <div class="table-area">

                                        <span class="table-icon">

                                            <i class="bi bi-hourglass-split"></i>

                                        </span>

                                        Pending Orders

                                    </div>

                                </td>


                                <td>

                                    <%= pendingOrders %>

                                </td>


                                <td>

                                    <% if (pendingOrders > 0) { %>

                                        <span class="custom-badge badge-orange">

                                            Action Needed

                                        </span>

                                    <% } else { %>

                                        <span class="custom-badge badge-green">

                                            Clear

                                        </span>

                                    <% } %>

                                </td>


                                <td>

                                    Check buyer orders
                                    and prepare products
                                    for delivery.

                                </td>

                            </tr>


                            <!-- Completed Orders -->

                            <tr>

                                <td>

                                    <div class="table-area">

                                        <span class="table-icon">

                                            <i class="bi bi-flag"></i>

                                        </span>

                                        Completed Orders

                                    </div>

                                </td>


                                <td>

                                    <%= completedOrders %>

                                </td>


                                <td>

                                    <span class="custom-badge badge-green">

                                        Completed

                                    </span>

                                </td>


                                <td>

                                    Track completed sales
                                    and payment records.

                                </td>

                            </tr>


                            <!-- Total Income -->

                            <tr>

                                <td>

                                    <div class="table-area">

                                        <span class="table-icon">

                                            <i class="bi bi-cash-stack"></i>

                                        </span>

                                        Total Income

                                    </div>

                                </td>


                                <td>

                                    Rs. <%= money(totalIncome) %>

                                </td>


                                <td>

                                    <span class="custom-badge badge-green">

                                        Tracking

                                    </span>

                                </td>


                                <td>

                                    Use income details
                                    to understand your
                                    sales performance.

                                </td>

                            </tr>

                        </tbody>

                    </table>

                </div>

            </div>

        </section>

    </div>

</main>


<!-- Bootstrap JavaScript -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>


<!-- Chart.js -->

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>


<script>

    document.addEventListener(
            "DOMContentLoaded",
            function () {

        const chartCanvas =
                document.getElementById("incomeChart");

        if (!chartCanvas) {
            return;
        }


        const todayIncome =
                Number(<%= todayIncome %>);

        const monthlyIncome =
                Number(<%= monthlyIncome %>);

        const totalIncome =
                Number(<%= totalIncome %>);


        const chartContext =
                chartCanvas.getContext("2d");


        new Chart(
                chartContext,
                {

            type: "bar",

            data: {

                labels: [
                    "Today",
                    "Monthly",
                    "Total"
                ],

                datasets: [

                    {

                        label: "Income (Rs.)",

                        data: [
                            todayIncome,
                            monthlyIncome,
                            totalIncome
                        ],

                        backgroundColor: [
                            "rgba(22, 163, 74, 0.80)",
                            "rgba(37, 99, 235, 0.80)",
                            "rgba(124, 58, 237, 0.80)"
                        ],

                        borderColor: [
                            "rgb(22, 163, 74)",
                            "rgb(37, 99, 235)",
                            "rgb(124, 58, 237)"
                        ],

                        borderWidth: 1,

                        borderRadius: 12,

                        borderSkipped: false,

                        maxBarThickness: 110

                    }

                ]

            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                interaction: {

                    intersect: false,

                    mode: "index"

                },

                plugins: {

                    legend: {

                        display: false

                    },

                    tooltip: {

                        callbacks: {

                            label: function (context) {

                                const value =
                                        Number(
                                                context.raw || 0
                                        );


                                return "Rs. "
                                        + value.toLocaleString(
                                                undefined,
                                                {

                                    minimumFractionDigits: 2,

                                    maximumFractionDigits: 2

                                });

                            }

                        }

                    }

                },

                scales: {

                    x: {

                        grid: {

                            display: false

                        },

                        ticks: {

                            color: "#64748b",

                            font: {

                                size: 12,

                                weight: "600"

                            }

                        }

                    },

                    y: {

                        beginAtZero: true,

                        grid: {

                            color:
                                "rgba(148, 163, 184, 0.20)"

                        },

                        ticks: {

                            color: "#64748b",

                            callback: function (value) {

                                return "Rs. "
                                        + Number(value)
                                        .toLocaleString();

                            }

                        }

                    }

                }

            }

        });

    });

</script>


</body>

</html>