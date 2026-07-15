<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="java.net.URLEncoder"%>

<%!
    private String safe(Object value) {

        if (value == null) {
            return "";
        }

        String text = value.toString();

        return text
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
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


    private String getString(Map<String, Object> row, String key) {

        if (row == null || key == null) {
            return "";
        }

        Object value = row.get(key);

        return value == null
                ? ""
                : value.toString();
    }


    private String getImagePath(Map<String, Object> row) {

        String imagePath =
                getString(row, "primary_image_path");

        if (imagePath == null
                || imagePath.trim().isEmpty()) {

            imagePath =
                    getString(row, "mainImage");
        }

        if (imagePath == null
                || imagePath.trim().isEmpty()) {

            imagePath =
                    getString(row, "image_path");
        }

        if (imagePath == null
                || imagePath.trim().isEmpty()) {

            imagePath =
                    getString(row, "imagePath");
        }

        if (imagePath == null
                || imagePath.trim().isEmpty()) {

            return "";
        }

        imagePath = imagePath
                .trim()
                .replace("\\", "/");

        while (imagePath.startsWith("/")) {

            imagePath =
                    imagePath.substring(1);
        }

        return imagePath;
    }


    private String statusClass(String status) {

        if (status == null) {
            return "product-badge-gray";
        }

        String value =
                status.trim().toUpperCase();

        if ("ACTIVE".equals(value)) {
            return "product-badge-green";
        }

        if ("PENDING".equals(value)) {
            return "product-badge-orange";
        }

        if ("OUT_OF_STOCK".equals(value)) {
            return "product-badge-gray";
        }

        if ("BLOCKED".equals(value)) {
            return "product-badge-red";
        }

        return "product-badge-gray";
    }


    private String statusText(String status) {

        if (status == null
                || status.trim().isEmpty()) {

            return "UNKNOWN";
        }

        return status
                .trim()
                .replace("_", " ")
                .toUpperCase();
    }
%>


<%
    String contextPath =
            request.getContextPath();


    if (session.getAttribute("loggedUser") == null) {

        response.sendRedirect(
                contextPath + "/login"
        );

        return;
    }


    Object roleObj =
            session.getAttribute("role");

    String role = roleObj == null
            ? ""
            : roleObj.toString();


    if (!"FARMER".equalsIgnoreCase(role)) {

        response.sendRedirect(
                contextPath + "/login"
        );

        return;
    }


    List<Map<String, Object>> productList =
            (List<Map<String, Object>>)
            request.getAttribute("productList");


    if (productList == null) {

        response.sendRedirect(
                contextPath
                + "/farmer?action=products"
        );

        return;
    }


    String fullName =
            safe(session.getAttribute("fullName"));


    if (fullName.trim().isEmpty()) {

        fullName = "Farmer";
    }


    String success =
            request.getParameter("success");

    String error =
            request.getParameter("error");


    int totalProducts =
            productList.size();

    int activeCount = 0;

    int pendingCount = 0;

    int outOfStockCount = 0;

    int lowStockCount = 0;

    int withImageCount = 0;


    for (Map<String, Object> product : productList) {

        String status =
                getString(product, "status");

        int quantity =
                getInt(product, "quantity");

        int reorderLevel =
                getInt(product, "reorder_level");

        String primaryImagePath =
                getImagePath(product);


        if ("ACTIVE".equalsIgnoreCase(status)) {

            activeCount++;

        } else if ("PENDING".equalsIgnoreCase(status)) {

            pendingCount++;

        } else if ("OUT_OF_STOCK".equalsIgnoreCase(status)) {

            outOfStockCount++;
        }


        if (quantity <= reorderLevel) {

            lowStockCount++;
        }


        if (primaryImagePath != null
                && !primaryImagePath.trim().isEmpty()) {

            withImageCount++;
        }
    }
%>


<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">


    <title>
        My Products - AgriLink LK
    </title>


    <!-- Bootstrap CSS -->

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">


    <!-- Bootstrap Icons -->

    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
          rel="stylesheet">


    <style>

        :root {

            --product-sidebar-width: 270px;

            --product-green: #16a34a;
            --product-dark-green: #047857;
            --product-deep-green: #065f46;

            --product-text: #0f172a;
            --product-muted: #64748b;

            --product-border: #e2e8f0;

            --product-page-bg: #f4f7fb;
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

            color:
                var(--product-text);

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

                var(--product-page-bg);
        }


        .farmer-main-content {

            margin-left:
                var(--product-sidebar-width);

            min-height: 100vh;

            transition:
                margin-left 0.25s ease;
        }


        .product-page-wrapper {

            width: 100%;

            padding:
                24px
                32px
                40px;
        }


        /* ==========================================
           HERO
           ========================================== */


        .product-hero {

            position: relative;

            overflow: hidden;

            border: none;

            border-radius: 30px;

            color: white;

            background:

                radial-gradient(
                    circle at 96% 15%,
                    rgba(255, 255, 255, 0.20),
                    transparent 18%
                ),

                linear-gradient(
                    110deg,
                    rgba(120, 45, 45, 0.96) 0%,
                    rgba(72, 94, 61, 0.94) 45%,
                    rgba(22, 163, 74, 0.96) 100%
                );

            box-shadow:
                0 22px 48px
                rgba(15, 23, 42, 0.16);
        }


        .product-hero::after {

            content: "";

            position: absolute;

            width: 270px;
            height: 270px;

            right: -60px;
            top: -80px;

            border-radius: 50%;

            background:
                rgba(255, 255, 255, 0.14);

            pointer-events: none;
        }


        .product-hero .card-body {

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
                rgba(255, 255, 255, 0.14);

            border:
                1px solid
                rgba(255, 255, 255, 0.23);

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
                    2.7rem
                );

            font-weight: 900;

            line-height: 1.1;

            letter-spacing: -1px;
        }


        .hero-description {

            max-width: 820px;

            margin-bottom: 0;

            color: #f0fdf4;

            font-size: 15px;

            line-height: 1.65;
        }


        .hero-action-btn {

            min-height: 44px;

            display: inline-flex;

            align-items: center;

            justify-content: center;

            gap: 7px;

            padding:
                10px
                15px;

            border-radius: 14px;

            font-size: 13px;

            font-weight: 800;

            transition:
                transform 0.2s ease,
                box-shadow 0.2s ease;
        }


        .hero-action-btn:hover {

            transform: translateY(-2px);
        }


        /* ==========================================
           STAT CARDS
           ========================================== */


        .product-stat-card {

            position: relative;

            height: 100%;

            min-height: 145px;

            overflow: hidden;

            border:
                1px solid
                var(--product-border);

            border-radius: 22px;

            background:
                rgba(255, 255, 255, 0.97);

            box-shadow:
                0 14px 30px
                rgba(15, 23, 42, 0.07);

            transition:
                transform 0.2s ease,
                box-shadow 0.2s ease;
        }


        .product-stat-card:hover {

            transform: translateY(-3px);

            box-shadow:
                0 20px 40px
                rgba(15, 23, 42, 0.10);
        }


        .product-stat-card::after {

            content: "";

            position: absolute;

            width: 90px;
            height: 90px;

            right: -32px;
            top: -32px;

            border-radius: 50%;

            background:
                rgba(34, 197, 94, 0.11);
        }


        .product-stat-card.stat-blue::after {

            background:
                rgba(37, 99, 235, 0.11);
        }


        .product-stat-card.stat-orange::after {

            background:
                rgba(249, 115, 22, 0.13);
        }


        .product-stat-card.stat-red::after {

            background:
                rgba(220, 38, 38, 0.11);
        }


        .product-stat-card.stat-purple::after {

            background:
                rgba(124, 58, 237, 0.11);
        }


        .product-stat-card .card-body {

            position: relative;

            z-index: 2;

            padding: 18px;
        }


        .product-stat-icon {

            width: 46px;
            height: 46px;

            display: flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            border-radius: 15px;

            background: #dcfce7;

            color: #047857;

            font-size: 20px;
        }


        .stat-blue
        .product-stat-icon {

            background: #dbeafe;

            color: #2563eb;
        }


        .stat-orange
        .product-stat-icon {

            background: #ffedd5;

            color: #ea580c;
        }


        .stat-red
        .product-stat-icon {

            background: #fee2e2;

            color: #dc2626;
        }


        .stat-purple
        .product-stat-icon {

            background: #ede9fe;

            color: #7c3aed;
        }


        .product-stat-label {

            color:
                var(--product-muted);

            font-size: 11px;

            font-weight: 800;

            letter-spacing: 0.45px;

            text-transform: uppercase;
        }


        .product-stat-value {

            margin-top: 7px;

            color:
                var(--product-text);

            font-size: 28px;

            font-weight: 900;

            letter-spacing: -0.7px;
        }


        .product-stat-note {

            margin-top: 5px;

            color:
                var(--product-muted);

            font-size: 12px;

            line-height: 1.45;
        }


        /* ==========================================
           PANEL
           ========================================== */


        .product-panel {

            overflow: hidden;

            border:
                1px solid
                var(--product-border);

            border-radius: 25px;

            background:
                rgba(255, 255, 255, 0.97);

            box-shadow:
                0 14px 30px
                rgba(15, 23, 42, 0.07);
        }


        .product-panel .card-body {

            padding: 21px;
        }


        .panel-title {

            margin-bottom: 4px;

            color:
                var(--product-text);

            font-size: 19px;

            font-weight: 850;

            letter-spacing: -0.35px;
        }


        .panel-subtitle {

            margin-bottom: 0;

            color:
                var(--product-muted);

            font-size: 12px;

            line-height: 1.5;
        }


        /* ==========================================
           SEARCH AND FILTER
           ========================================== */


        .product-search-group {

            min-width: 250px;
        }


        .product-search-group
        .input-group-text {

            color: #64748b;

            background: #f8fafc;

            border-color: #d1d5db;

            border-radius:
                13px 0 0 13px;
        }


        .product-search-input {

            min-height: 42px;

            border-color: #d1d5db;

            border-radius:
                0 13px 13px 0 !important;

            font-size: 13px;

            box-shadow: none !important;
        }


        .product-filter-select {

            min-width: 170px;

            min-height: 42px;

            border-color: #d1d5db;

            border-radius: 13px;

            font-size: 13px;

            box-shadow: none !important;
        }


        .product-search-input:focus,
        .product-filter-select:focus {

            border-color: #22c55e;

            box-shadow:
                0 0 0 4px
                rgba(34, 197, 94, 0.12)
                !important;
        }


        /* ==========================================
           MESSAGES
           ========================================== */


        .product-message {

            display: flex;

            align-items: center;

            gap: 9px;

            padding:
                12px
                14px;

            margin-bottom: 16px;

            border-radius: 14px;

            font-size: 13px;

            font-weight: 700;
        }


        .product-message-success {

            color: #166534;

            background: #dcfce7;

            border:
                1px solid
                #bbf7d0;
        }


        .product-message-error {

            color: #991b1b;

            background: #fee2e2;

            border:
                1px solid
                #fecaca;
        }


        /* ==========================================
           TABLE
           ========================================== */


        .product-table-wrapper {

            overflow-x: auto;

            border:
                1px solid
                #e5e7eb;

            border-radius: 18px;

            -webkit-overflow-scrolling: touch;
        }


        .product-table {

            min-width: 1150px;

            margin-bottom: 0;

            vertical-align: middle;
        }


        .product-table thead th {

            padding:
                13px
                11px;

            color: #047857;

            background: #ecfdf5;

            border-bottom:
                1px solid
                #d1fae5;

            font-size: 11px;

            font-weight: 850;

            letter-spacing: 0.45px;

            text-transform: uppercase;

            white-space: nowrap;
        }


        .product-table tbody td {

            padding:
                13px
                11px;

            color: #374151;

            border-bottom:
                1px solid
                #f1f5f9;

            font-size: 13px;
        }


        .product-table tbody tr:last-child td {

            border-bottom: none;
        }


        .product-table tbody tr:hover td {

            background: #fafafa;
        }


        /* ==========================================
           PRODUCT INFORMATION
           ========================================== */


        .product-info-cell {

            display: flex;

            align-items: center;

            gap: 12px;

            min-width: 290px;
        }


        .product-image-box {

            position: relative;

            width: 60px;
            height: 60px;

            display: flex;

            align-items: center;

            justify-content: center;

            flex-shrink: 0;

            overflow: hidden;

            border:
                1px solid
                #d1fae5;

            border-radius: 16px;

            color: #047857;

            background:
                linear-gradient(
                    135deg,
                    #dcfce7,
                    #bbf7d0
                );
        }


        .product-image-box img {

            width: 100%;
            height: 100%;

            display: block;

            object-fit: cover;
        }


        .product-fallback {

            width: 100%;
            height: 100%;

            display: flex;

            align-items: center;

            justify-content: center;

            padding: 5px;

            color: #047857;

            font-size: 9px;

            font-weight: 850;

            line-height: 1.2;

            text-align: center;

            text-transform: uppercase;
        }


        .product-image-box.has-image
        .product-fallback {

            display: none;
        }


        .product-image-box.no-image
        .product-fallback {

            display: flex;
        }


        .product-name {

            margin-bottom: 3px;

            color:
                var(--product-text);

            font-size: 14px;

            font-weight: 900;
        }


        .product-description {

            max-width: 320px;

            color:
                var(--product-muted);

            font-size: 11px;

            line-height: 1.45;
        }


        .product-image-status {

            display: inline-flex;

            align-items: center;

            gap: 4px;

            margin-top: 6px;

            padding:
                4px
                7px;

            border-radius: 999px;

            color: #1e40af;

            background: #dbeafe;

            font-size: 9px;

            font-weight: 850;
        }


        .product-image-status.no-image {

            color: #64748b;

            background: #f3f4f6;
        }


        /* ==========================================
           PRICE AND STOCK
           ========================================== */


        .product-price {

            color: #047857;

            font-weight: 900;

            white-space: nowrap;
        }


        .stock-good {

            color: #15803d;

            font-weight: 900;
        }


        .stock-low {

            color: #dc2626;

            font-weight: 900;
        }


        .stock-note {

            display: block;

            margin-top: 3px;

            color:
                var(--product-muted);

            font-size: 10px;
        }


        /* ==========================================
           BADGES
           ========================================== */


        .product-badge {

            display: inline-flex;

            align-items: center;

            justify-content: center;

            gap: 4px;

            padding:
                6px
                9px;

            border-radius: 999px;

            font-size: 10px;

            font-weight: 850;

            white-space: nowrap;
        }


        .product-badge-green {

            color: #166534;

            background: #dcfce7;
        }


        .product-badge-orange {

            color: #9a3412;

            background: #ffedd5;
        }


        .product-badge-red {

            color: #991b1b;

            background: #fee2e2;
        }


        .product-badge-blue {

            color: #1e40af;

            background: #dbeafe;
        }


        .product-badge-gray {

            color: #4b5563;

            background: #f3f4f6;
        }


        /* ==========================================
           ACTION BUTTONS
           ========================================== */


        .product-action-area {

            display: flex;

            align-items: center;

            flex-wrap: wrap;

            gap: 6px;

            min-width: 210px;
        }


        .product-action-btn {

            min-width: 82px;

            height: 34px;

            display: inline-flex;

            align-items: center;

            justify-content: center;

            gap: 5px;

            padding:
                0
                9px;

            border: none;

            border-radius: 10px;

            text-decoration: none;

            font-size: 11px;

            font-weight: 800;

            transition:
                transform 0.18s ease,
                opacity 0.18s ease;
        }


        .product-action-btn:hover {

            transform: translateY(-1px);

            opacity: 0.9;
        }


        .action-edit {

            color: white;

            background: #2563eb;
        }


        .action-edit:hover {

            color: white;

            background: #1d4ed8;
        }


        .action-activate {

            color: white;

            background: #16a34a;
        }


        .action-activate:hover {

            color: white;

            background: #15803d;
        }


        .action-stock {

            color: white;

            background: #64748b;
        }


        .action-stock:hover {

            color: white;

            background: #475569;
        }


        .action-delete {

            color: white;

            background: #dc2626;
        }


        .action-delete:hover {

            color: white;

            background: #b91c1c;
        }


        .delete-product-form {

            margin: 0;
        }


        /* ==========================================
           EMPTY STATE
           ========================================== */


        .product-empty-state {

            padding:
                55px
                20px;

            color:
                var(--product-muted);

            text-align: center;
        }


        .empty-icon {

            width: 70px;
            height: 70px;

            display: flex;

            align-items: center;

            justify-content: center;

            margin:
                0 auto
                15px;

            border-radius: 22px;

            color: #047857;

            background: #dcfce7;

            font-size: 30px;
        }


        .empty-title {

            margin-bottom: 7px;

            color:
                var(--product-text);

            font-size: 19px;

            font-weight: 900;
        }


        /* ==========================================
           NOTES
           ========================================== */


        .product-note-card {

            height: 100%;

            padding: 15px;

            border:
                1px solid
                #e5e7eb;

            border-radius: 18px;

            background: #f8fafc;

            transition:
                transform 0.2s ease,
                box-shadow 0.2s ease;
        }


        .product-note-card:hover {

            transform: translateY(-2px);

            box-shadow:
                0 12px 24px
                rgba(15, 23, 42, 0.07);
        }


        .note-icon {

            width: 39px;
            height: 39px;

            display: flex;

            align-items: center;

            justify-content: center;

            margin-bottom: 10px;

            border-radius: 13px;

            color: #047857;

            background: #dcfce7;

            font-size: 18px;
        }


        .product-note-card h3 {

            margin-bottom: 7px;

            color:
                var(--product-text);

            font-size: 14px;

            font-weight: 850;
        }


        .product-note-card p {

            margin: 0;

            color:
                var(--product-muted);

            font-size: 12px;

            line-height: 1.5;
        }


        /* ==========================================
           FILTER EMPTY MESSAGE
           ========================================== */


        .no-filter-results {

            display: none;

            padding:
                40px
                20px;

            color:
                var(--product-muted);

            text-align: center;
        }


        /* ==========================================
           RESPONSIVE
           ========================================== */


        @media (max-width: 1199.98px) {

            .product-page-wrapper {

                padding:
                    22px
                    24px
                    35px;
            }

        }


        @media (max-width: 991.98px) {

            .farmer-main-content {

                margin-left: 0 !important;
            }


            .product-page-wrapper {

                padding:
                    20px;
            }


            .product-hero .card-body {

                padding:
                    28px;
            }

        }


        @media (max-width: 767.98px) {

            .product-page-wrapper {

                padding:
                    14px;
            }


            .product-hero {

                border-radius: 22px;
            }


            .product-hero .card-body {

                padding:
                    23px
                    18px;
            }


            .hero-title {

                font-size: 29px;
            }


            .hero-description {

                font-size: 13px;
            }


            .hero-action-btn {

                width: 100%;
            }


            .product-panel {

                border-radius: 19px;
            }


            .product-panel .card-body {

                padding: 16px;
            }


            .product-search-group {

                width: 100%;

                min-width: 100%;
            }


            .product-filter-select {

                width: 100%;

                min-width: 100%;
            }


            .product-action-area {

                min-width: 190px;
            }

        }


        @media (max-width: 575.98px) {

            .product-page-wrapper {

                padding:
                    10px;
            }


            .product-hero .card-body {

                padding:
                    20px
                    15px;
            }


            .hero-title {

                font-size: 25px;
            }


            .product-stat-value {

                font-size: 25px;
            }


            .product-image-box {

                width: 54px;
                height: 54px;
            }


            .product-info-cell {

                min-width: 270px;
            }

        }

    </style>

</head>


<body>


<!-- Farmer Responsive Sidebar -->

<jsp:include page="/includes/farmer-farmer-sidebar.jsp" />


<!-- Main Content -->

<main class="farmer-main-content">


    <div class="product-page-wrapper">


        <!-- ==========================================
             HERO
             ========================================== -->


        <section class="card product-hero mb-4">

            <div class="card-body">

                <div class="row align-items-center g-4">


                    <div class="col-12 col-xl-9">


                        <div class="hero-badge">

                            <i class="bi bi-box-seam-fill"></i>

                            Product Management

                        </div>


                        <h1 class="hero-title">

                            My Products

                        </h1>


                        <p class="hero-description">

                            Welcome,
                            <strong><%= fullName %></strong>.

                            Manage your agricultural products,
                            stock quantities,
                            prices,
                            images,
                            and marketplace availability
                            from one place.

                        </p>


                        <div class="row g-2 mt-3">


                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=addProduct"
                                   class="btn btn-light hero-action-btn w-100">

                                    <i class="bi bi-plus-circle-fill"></i>

                                    Add Product

                                </a>

                            </div>


                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=lowStock"
                                   class="btn btn-outline-light hero-action-btn w-100">

                                    <i class="bi bi-exclamation-triangle-fill"></i>

                                    Low Stock

                                </a>

                            </div>


                            <div class="col-12 col-sm-auto">

                                <a href="<%= contextPath %>/farmer?action=dashboard"
                                   class="btn btn-outline-light hero-action-btn w-100">

                                    <i class="bi bi-grid-1x2-fill"></i>

                                    Dashboard

                                </a>

                            </div>

                        </div>

                    </div>

                </div>

            </div>

        </section>


        <!-- ==========================================
             STATISTICS
             ========================================== -->


        <section class="row g-3 mb-4">


            <!-- Total Products -->

            <div class="col-12 col-sm-6 col-lg-4 col-xl">

                <div class="card product-stat-card">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <div class="product-stat-label">

                                    Total Products

                                </div>


                                <div class="product-stat-value">

                                    <%= totalProducts %>

                                </div>

                            </div>


                            <div class="product-stat-icon">

                                <i class="bi bi-basket2-fill"></i>

                            </div>

                        </div>


                        <div class="product-stat-note">

                            All products added by you.

                        </div>

                    </div>

                </div>

            </div>


            <!-- Active -->

            <div class="col-12 col-sm-6 col-lg-4 col-xl">

                <div class="card
                            product-stat-card
                            stat-blue">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <div class="product-stat-label">

                                    Active Products

                                </div>


                                <div class="product-stat-value">

                                    <%= activeCount %>

                                </div>

                            </div>


                            <div class="product-stat-icon">

                                <i class="bi bi-check-circle-fill"></i>

                            </div>

                        </div>


                        <div class="product-stat-note">

                            Visible in buyer marketplace.

                        </div>

                    </div>

                </div>

            </div>


            <!-- Pending -->

            <div class="col-12 col-sm-6 col-lg-4 col-xl">

                <div class="card
                            product-stat-card
                            stat-orange">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <div class="product-stat-label">

                                    Pending Products

                                </div>


                                <div class="product-stat-value">

                                    <%= pendingCount %>

                                </div>

                            </div>


                            <div class="product-stat-icon">

                                <i class="bi bi-hourglass-split"></i>

                            </div>

                        </div>


                        <div class="product-stat-note">

                            Waiting for approval or update.

                        </div>

                    </div>

                </div>

            </div>


            <!-- Low Stock -->

            <div class="col-12 col-sm-6 col-lg-4 col-xl">

                <div class="card
                            product-stat-card
                            stat-red">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <div class="product-stat-label">

                                    Low Stock

                                </div>


                                <div class="product-stat-value">

                                    <%= lowStockCount %>

                                </div>

                            </div>


                            <div class="product-stat-icon">

                                <i class="bi bi-exclamation-triangle-fill"></i>

                            </div>

                        </div>


                        <div class="product-stat-note">

                            Quantity is at or below reorder level.

                        </div>

                    </div>

                </div>

            </div>


            <!-- With Images -->

            <div class="col-12 col-sm-6 col-lg-4 col-xl">

                <div class="card
                            product-stat-card
                            stat-purple">

                    <div class="card-body">

                        <div class="d-flex
                                    justify-content-between
                                    align-items-start
                                    gap-3">

                            <div>

                                <div class="product-stat-label">

                                    With Images

                                </div>


                                <div class="product-stat-value">

                                    <%= withImageCount %>

                                </div>

                            </div>


                            <div class="product-stat-icon">

                                <i class="bi bi-image-fill"></i>

                            </div>

                        </div>


                        <div class="product-stat-note">

                            Products with uploaded images.

                        </div>

                    </div>

                </div>

            </div>

        </section>


        <!-- ==========================================
             PRODUCT LIST
             ========================================== -->


        <section class="card product-panel mb-4">

            <div class="card-body">


                <!-- Panel Header -->

                <div class="row
                            align-items-center
                            g-3
                            mb-3">


                    <div class="col-12 col-lg">

                        <h2 class="panel-title">

                            Product List

                        </h2>


                        <p class="panel-subtitle">

                            Search, filter, edit, activate,
                            mark products as unavailable,
                            or delete products.

                        </p>

                    </div>


                    <div class="col-12 col-lg-auto">

                        <div class="d-flex
                                    flex-column
                                    flex-md-row
                                    gap-2">


                            <!-- Search -->

                            <div class="input-group
                                        product-search-group">

                                <span class="input-group-text">

                                    <i class="bi bi-search"></i>

                                </span>


                                <input type="text"
                                       id="searchInput"
                                       class="form-control product-search-input"
                                       placeholder="Search product, category, unit...">

                            </div>


                            <!-- Filter -->

                            <select id="statusFilter"
                                    class="form-select product-filter-select">

                                <option value="ALL">
                                    All Status
                                </option>

                                <option value="ACTIVE">
                                    Active
                                </option>

                                <option value="PENDING">
                                    Pending
                                </option>

                                <option value="OUT_OF_STOCK">
                                    Out of Stock
                                </option>

                                <option value="LOW_STOCK">
                                    Low Stock
                                </option>

                                <option value="WITH_IMAGE">
                                    With Image
                                </option>

                                <option value="NO_IMAGE">
                                    No Image
                                </option>

                            </select>

                        </div>

                    </div>

                </div>


                <!-- Success Messages -->

                <% if ("product_added".equals(success)) { %>

                    <div class="product-message
                                product-message-success">

                        <i class="bi bi-check-circle-fill"></i>

                        Product added successfully.

                    </div>

                <% } else if ("product_updated".equals(success)) { %>

                    <div class="product-message
                                product-message-success">

                        <i class="bi bi-check-circle-fill"></i>

                        Product updated successfully.

                    </div>

                <% } else if ("product_deleted".equals(success)) { %>

                    <div class="product-message
                                product-message-success">

                        <i class="bi bi-check-circle-fill"></i>

                        Product deleted successfully.

                    </div>

                <% } else if ("product_status_updated".equals(success)) { %>

                    <div class="product-message
                                product-message-success">

                        <i class="bi bi-check-circle-fill"></i>

                        Product status updated successfully.

                    </div>

                <% } %>


                <!-- Error Messages -->

                <% if ("invalid_product".equals(error)) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        Invalid product selected.

                    </div>

                <% } else if ("invalid_status".equals(error)) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        Invalid product status.

                    </div>

                <% } else if ("product_update_failed".equals(error)) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        Product update failed.
                        Please try again.

                    </div>

                <% } else if ("product_delete_failed".equals(error)) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        Product delete failed.
                        Please try again.

                    </div>

                <% } else if ("cannot_delete_ordered".equals(error)) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        This product already has orders,
                        so it cannot be permanently deleted.

                    </div>

                <% } else if ("product_not_found".equals(error)) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        Product not found.

                    </div>

                <% } else if (error != null) { %>

                    <div class="product-message
                                product-message-error">

                        <i class="bi bi-exclamation-circle-fill"></i>

                        Action failed.
                        Please try again.

                    </div>

                <% } %>


                <!-- Table -->

                <div class="product-table-wrapper">

                    <table class="table
                                  table-hover
                                  product-table"
                           id="productTable">


                        <thead>

                            <tr>

                                <th>Product</th>

                                <th>Category</th>

                                <th>Unit</th>

                                <th>Price</th>

                                <th>Stock</th>

                                <th>Reorder</th>

                                <th>Available From</th>

                                <th>Featured</th>

                                <th>Status</th>

                                <th>Actions</th>

                            </tr>

                        </thead>


                        <tbody>


                        <% if (productList.isEmpty()) { %>


                            <tr>

                                <td colspan="10">

                                    <div class="product-empty-state">


                                        <div class="empty-icon">

                                            <i class="bi bi-box-seam"></i>

                                        </div>


                                        <div class="empty-title">

                                            No Products Found

                                        </div>


                                        <p class="mb-4">

                                            You have not added any products yet.
                                            Add your first product to display it
                                            in the marketplace.

                                        </p>


                                        <a href="<%= contextPath %>/farmer?action=addProduct"
                                           class="btn btn-success rounded-3 fw-bold">

                                            <i class="bi bi-plus-circle-fill me-1"></i>

                                            Add Product

                                        </a>

                                    </div>

                                </td>

                            </tr>


                        <% } else { %>


                            <%
                                for (Map<String, Object> product : productList) {

                                    int productId =
                                            getInt(product, "product_id");

                                    String productName =
                                            getString(product, "product_name");

                                    String description =
                                            getString(product, "description");

                                    String categoryName =
                                            getString(product, "category_name");

                                    String unitType =
                                            getString(product, "unit_type");

                                    double price =
                                            getDouble(product, "price");

                                    int quantity =
                                            getInt(product, "quantity");

                                    int reorderLevel =
                                            getInt(product, "reorder_level");

                                    String availableFrom =
                                            getString(product, "available_from");

                                    String status =
                                            getString(product, "status");

                                    int isFeatured =
                                            getInt(product, "is_featured");

                                    String primaryImagePath =
                                            getImagePath(product);


                                    boolean lowStock =
                                            quantity <= reorderLevel;


                                    boolean hasImage =
                                            primaryImagePath != null
                                            && !primaryImagePath
                                                    .trim()
                                                    .isEmpty();


                                    String imageUrl = "";


                                    if (hasImage) {

                                        imageUrl =
                                                contextPath
                                                + "/product-image?path="
                                                + URLEncoder.encode(
                                                        primaryImagePath,
                                                        "UTF-8"
                                                );
                                    }


                                    String dataStatus = status;


                                    if (lowStock) {

                                        dataStatus =
                                                dataStatus
                                                + " LOW_STOCK";
                                    }


                                    if (hasImage) {

                                        dataStatus =
                                                dataStatus
                                                + " WITH_IMAGE";

                                    } else {

                                        dataStatus =
                                                dataStatus
                                                + " NO_IMAGE";
                                    }
                            %>


                            <tr class="product-row"

                                data-search="<%= safe(
                                        productName
                                        + " "
                                        + description
                                        + " "
                                        + categoryName
                                        + " "
                                        + unitType
                                        + " "
                                        + status
                                ) %>"

                                data-status="<%= safe(
                                        dataStatus.toUpperCase()
                                ) %>">


                                <!-- Product -->

                                <td>

                                    <div class="product-info-cell">


                                        <div class="product-image-box
                                                    <%= hasImage
                                                            ? "has-image"
                                                            : "no-image" %>">


                                            <% if (hasImage) { %>

                                                <img src="<%= imageUrl %>"

                                                     alt="<%= safe(productName) %>"

                                                     loading="lazy"

                                                     onerror="
                                                        this.style.display='none';
                                                        this.parentNode.classList.remove('has-image');
                                                        this.parentNode.classList.add('no-image');
                                                     ">

                                            <% } %>


                                            <span class="product-fallback">

                                                No Image

                                            </span>

                                        </div>


                                        <div>


                                            <div class="product-name">

                                                <%= safe(productName) %>

                                            </div>


                                            <div class="product-description">

                                                <%= description == null
                                                        || description.trim().isEmpty()

                                                        ? "No description available"

                                                        : safe(description) %>

                                            </div>


                                            <% if (hasImage) { %>

                                                <span class="product-image-status">

                                                    <i class="bi bi-image-fill"></i>

                                                    Image Added

                                                </span>

                                            <% } else { %>

                                                <span class="product-image-status no-image">

                                                    <i class="bi bi-image"></i>

                                                    No Image

                                                </span>

                                            <% } %>

                                        </div>

                                    </div>

                                </td>


                                <!-- Category -->

                                <td>

                                    <%= categoryName == null
                                            || categoryName.trim().isEmpty()

                                            ? "-"

                                            : safe(categoryName) %>

                                </td>


                                <!-- Unit -->

                                <td>

                                    <%= safe(unitType) %>

                                </td>


                                <!-- Price -->

                                <td>

                                    <span class="product-price">

                                        Rs.
                                        <%= String.format(
                                                "%,.2f",
                                                price
                                        ) %>

                                    </span>

                                </td>


                                <!-- Stock -->

                                <td>

                                    <span class="<%= lowStock
                                            ? "stock-low"
                                            : "stock-good" %>">

                                        <%= quantity %>

                                    </span>


                                    <% if (lowStock) { %>

                                        <span class="stock-note">

                                            <i class="bi bi-exclamation-triangle"></i>

                                            Low stock

                                        </span>

                                    <% } else { %>

                                        <span class="stock-note">

                                            <i class="bi bi-check-circle"></i>

                                            Available

                                        </span>

                                    <% } %>

                                </td>


                                <!-- Reorder -->

                                <td>

                                    <%= reorderLevel %>

                                </td>


                                <!-- Available -->

                                <td>

                                    <%= availableFrom == null
                                            || availableFrom.trim().isEmpty()

                                            ? "-"

                                            : safe(availableFrom) %>

                                </td>


                                <!-- Featured -->

                                <td>

                                    <% if (isFeatured == 1) { %>

                                        <span class="product-badge
                                                    product-badge-blue">

                                            <i class="bi bi-star-fill"></i>

                                            Featured

                                        </span>

                                    <% } else { %>

                                        <span class="product-badge
                                                    product-badge-gray">

                                            Normal

                                        </span>

                                    <% } %>

                                </td>


                                <!-- Status -->

                                <td>

                                    <span class="product-badge
                                                <%= statusClass(status) %>">

                                        <%= statusText(status) %>

                                    </span>

                                </td>


                                <!-- Actions -->

                                <td>

                                    <div class="product-action-area">


                                        <!-- Edit -->

                                        <a href="<%= contextPath %>/farmer?action=editProduct&productId=<%= productId %>"

                                           class="product-action-btn
                                                  action-edit">

                                            <i class="bi bi-pencil-square"></i>

                                            Edit

                                        </a>


                                        <!-- Activate -->

                                        <% if (!"ACTIVE".equalsIgnoreCase(status)) { %>

                                            <a href="<%= contextPath %>/farmer?action=activateProduct&productId=<%= productId %>"

                                               class="product-action-btn
                                                      action-activate"

                                               onclick="return confirm('Activate this product?');">

                                                <i class="bi bi-check-circle"></i>

                                                Activate

                                            </a>

                                        <% } %>


                                        <!-- Out of stock -->

                                        <% if (!"OUT_OF_STOCK".equalsIgnoreCase(status)) { %>

                                            <a href="<%= contextPath %>/farmer?action=outOfStockProduct&productId=<%= productId %>"

                                               class="product-action-btn
                                                      action-stock"

                                               onclick="return confirm('Mark this product as out of stock?');">

                                                <i class="bi bi-slash-circle"></i>

                                                Out Stock

                                            </a>

                                        <% } %>


                                        <!-- Delete -->

                                        <form class="delete-product-form"

                                              action="<%= contextPath %>/farmer"

                                              method="post"

                                              onsubmit="return confirm('Are you sure you want to delete this product? This action cannot be undone.');">


                                            <input type="hidden"
                                                   name="action"
                                                   value="deleteProduct">


                                            <input type="hidden"
                                                   name="productId"
                                                   value="<%= productId %>">


                                            <button type="submit"

                                                    class="product-action-btn
                                                           action-delete">

                                                <i class="bi bi-trash3"></i>

                                                Delete

                                            </button>

                                        </form>

                                    </div>

                                </td>

                            </tr>


                            <% } %>


                        <% } %>


                        </tbody>

                    </table>


                    <!-- No Filter Results -->

                    <div id="noFilterResults"
                         class="no-filter-results">

                        <div class="empty-icon">

                            <i class="bi bi-search"></i>

                        </div>


                        <div class="empty-title">

                            No Matching Products

                        </div>


                        <p class="mb-0">

                            No products match your current
                            search or filter.

                        </p>

                    </div>

                </div>

            </div>

        </section>


        <!-- ==========================================
             PRODUCT NOTES
             ========================================== -->


        <section class="card product-panel">

            <div class="card-body">


                <div class="mb-3">

                    <h2 class="panel-title">

                        Product Notes

                    </h2>


                    <p class="panel-subtitle">

                        Useful rules for farmer
                        product management.

                    </p>

                </div>


                <div class="row g-3">


                    <!-- Images -->

                    <div class="col-12 col-sm-6 col-xl-3">

                        <div class="product-note-card">

                            <div class="note-icon">

                                <i class="bi bi-images"></i>

                            </div>


                            <h3>

                                Product Images

                            </h3>


                            <p>

                                Uploaded images are displayed
                                in your product list and
                                buyer marketplace.

                            </p>

                        </div>

                    </div>


                    <!-- Low Stock -->

                    <div class="col-12 col-sm-6 col-xl-3">

                        <div class="product-note-card">

                            <div class="note-icon">

                                <i class="bi bi-exclamation-triangle-fill"></i>

                            </div>


                            <h3>

                                Low Stock

                            </h3>


                            <p>

                                A product becomes low stock when
                                its quantity is less than or equal
                                to its reorder level.

                            </p>

                        </div>

                    </div>


                    <!-- Active -->

                    <div class="col-12 col-sm-6 col-xl-3">

                        <div class="product-note-card">

                            <div class="note-icon">

                                <i class="bi bi-check-circle-fill"></i>

                            </div>


                            <h3>

                                Active Products

                            </h3>


                            <p>

                                Active products are available
                                for buyers to view in the
                                marketplace.

                            </p>

                        </div>

                    </div>


                    <!-- Out of Stock -->

                    <div class="col-12 col-sm-6 col-xl-3">

                        <div class="product-note-card">

                            <div class="note-icon">

                                <i class="bi bi-slash-circle-fill"></i>

                            </div>


                            <h3>

                                Out of Stock

                            </h3>


                            <p>

                                Use out-of-stock status when
                                a product is temporarily
                                unavailable.

                            </p>

                        </div>

                    </div>

                </div>

            </div>

        </section>

    </div>

</main>


<!-- Bootstrap JavaScript -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>


<script>

    document.addEventListener(
            "DOMContentLoaded",
            function () {


        const searchInput =
                document.getElementById(
                        "searchInput"
                );


        const statusFilter =
                document.getElementById(
                        "statusFilter"
                );


        const productRows =
                document.querySelectorAll(
                        ".product-row"
                );


        const noFilterResults =
                document.getElementById(
                        "noFilterResults"
                );


        function filterProducts() {


            const keyword =
                    searchInput
                    ? searchInput.value
                            .toLowerCase()
                            .trim()
                    : "";


            const selectedStatus =
                    statusFilter
                    ? statusFilter.value
                            .toUpperCase()
                    : "ALL";


            let visibleCount = 0;


            productRows.forEach(function (row) {


                const searchData =
                        (
                            row.getAttribute(
                                    "data-search"
                            ) || ""
                        ).toLowerCase();


                const statusData =
                        (
                            row.getAttribute(
                                    "data-status"
                            ) || ""
                        ).toUpperCase();


                const matchesKeyword =
                        keyword === ""
                        || searchData.includes(
                                keyword
                        );


                const matchesStatus =
                        selectedStatus === "ALL"
                        || statusData.includes(
                                selectedStatus
                        );


                const shouldShow =
                        matchesKeyword
                        && matchesStatus;


                row.style.display =
                        shouldShow
                        ? ""
                        : "none";


                if (shouldShow) {

                    visibleCount++;
                }

            });


            if (noFilterResults) {

                noFilterResults.style.display =
                        productRows.length > 0
                        && visibleCount === 0

                        ? "block"

                        : "none";
            }

        }


        if (searchInput) {

            searchInput.addEventListener(
                    "input",
                    filterProducts
            );
        }


        if (statusFilter) {

            statusFilter.addEventListener(
                    "change",
                    filterProducts
            );
        }

    });

</script>


</body>

</html>