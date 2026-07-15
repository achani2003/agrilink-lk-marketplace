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

        if ("VISIBLE".equals(status) || "ACTIVE".equals(status)) {
            return "badge-green";
        }

        if ("HIDDEN".equals(status) || "PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("BLOCKED".equals(status) || "REMOVED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "VISIBLE";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }

    private String ratingStars(int rating) {
        String stars = "";

        for (int i = 1; i <= 5; i++) {
            if (i <= rating) {
                stars += "★";
            } else {
                stars += "☆";
            }
        }

        return stars;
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

    private boolean matchesKeyword(Map<String, Object> review, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(review, "buyer_name") + " "
                + getString(review, "order_no") + " "
                + getString(review, "product_name") + " "
                + getString(review, "review_text") + " "
                + getString(review, "status");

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

    private boolean matchesRating(int rating, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        try {
            return rating == Integer.parseInt(filter.trim());
        } catch (Exception e) {
            return true;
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

    List<Map<String, Object>> reviewList =
            (List<Map<String, Object>>) request.getAttribute("reviewList");

    if (reviewList == null) {
        response.sendRedirect(contextPath + "/farmer?action=reviews");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    double averageRating = getDoubleObject(request.getAttribute("averageRating"));
    int reviewCount = (int) getDoubleObject(request.getAttribute("reviewCount"));

    String keyword = request.getParameter("keyword");
    String ratingFilter = request.getParameter("rating");
    String statusFilter = request.getParameter("status");

    if (keyword == null) {
        keyword = "";
    }

    if (ratingFilter == null) {
        ratingFilter = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    List<Map<String, Object>> filteredReviews = new ArrayList<Map<String, Object>>();

    int fiveStar = 0;
    int fourStar = 0;
    int threeStar = 0;
    int twoStar = 0;
    int oneStar = 0;
    int visibleCount = 0;

    for (Map<String, Object> review : reviewList) {
        int rating = getInt(review, "rating");
        String status = getString(review, "status");

        if (rating == 5) {
            fiveStar++;
        } else if (rating == 4) {
            fourStar++;
        } else if (rating == 3) {
            threeStar++;
        } else if (rating == 2) {
            twoStar++;
        } else if (rating == 1) {
            oneStar++;
        }

        if ("VISIBLE".equalsIgnoreCase(status)) {
            visibleCount++;
        }

        if (matchesKeyword(review, keyword)
                && matchesRating(rating, ratingFilter)
                && matchesFilter(status, statusFilter)) {
            filteredReviews.add(review);
        }
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Farmer Reviews - AgriLink LK</title>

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
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(22, 163, 74, 0.92));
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
            font-size: 24px;
            font-weight: 950;
            letter-spacing: -0.6px;
        }

        .rating-big {
            color: #f59e0b;
            font-size: 20px;
            font-weight: 950;
            margin-top: 5px;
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

        .reviews-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 18px;
        }

        .review-card {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 20px;
            box-shadow: 0 10px 22px rgba(15, 23, 42, 0.05);
            transition: 0.2s ease;
        }

        .review-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.09);
        }

        .review-top {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: flex-start;
            margin-bottom: 14px;
        }

        .buyer-box {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .buyer-avatar {
            width: 44px;
            height: 44px;
            border-radius: 15px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 21px;
            font-weight: 950;
        }

        .buyer-name {
            font-size: 15px;
            font-weight: 950;
            color: #111827;
        }

        .small-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
        }

        .stars {
            color: #f59e0b;
            font-size: 18px;
            letter-spacing: 1px;
            margin-bottom: 10px;
            font-weight: 950;
        }

        .review-text {
            color: #374151;
            font-size: 14px;
            line-height: 1.7;
            min-height: 72px;
            background: #f9fafb;
            border-radius: 16px;
            padding: 14px;
            border: 1px solid #f3f4f6;
            margin-bottom: 14px;
        }

        .review-meta {
            display: flex;
            flex-direction: column;
            gap: 7px;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .meta-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            border-bottom: 1px solid #f3f4f6;
            padding-bottom: 7px;
        }

        .meta-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .meta-row span:first-child {
            font-weight: 900;
            color: #4b5563;
        }

        .meta-row span:last-child {
            text-align: right;
            color: #111827;
            font-weight: 800;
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
            background: white;
            border-radius: 22px;
            border: 1px solid #e5e7eb;
            grid-column: 1 / -1;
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

            .reviews-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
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

            .reviews-grid {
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
            grid-template-columns: 2fr 1fr 1fr auto auto;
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

        .reviews-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 18px;
        }

        .review-card {
            height: 100%;
            border-radius: 22px;
        }

        .review-text {
            min-height: 90px;
        }

        @media (max-width: 1249.98px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .reviews-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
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

            .stats-grid,
            .filter-form,
            .reviews-grid {
                grid-template-columns: 1fr;
            }

            .filter-form .btn {
                width: 100%;
            }

            .panel {
                padding: 16px !important;
                border-radius: 20px;
            }

            .meta-row {
                align-items: flex-start;
            }

            .meta-row span:last-child {
                max-width: 60%;
                overflow-wrap: break-word;
            }
        }

        @media (max-width: 479.98px) {
            .page-wrapper {
                padding-left: 10px !important;
                padding-right: 10px !important;
            }

            .review-card {
                padding: 16px;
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
                    <div class="hero-badge">⭐ Farmer Reviews</div>
                    <h1>Buyer Reviews</h1>
                    <p>
                        Welcome, <%= fullName %>. View ratings and feedback from buyers
                        for your products and completed orders.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=products">
                        <i class="bi bi-basket2"></i> Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=orders">
                        <i class="bi bi-box-seam"></i> Orders
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">⭐</div>
                <div class="stat-title">Average Rating</div>
                <div class="rating-big">
                    <%= String.format(Locale.US, "%.1f", averageRating) %> / 5
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💬</div>
                <div class="stat-title">Visible Reviews</div>
                <div class="stat-value"><%= reviewCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🌟</div>
                <div class="stat-title">5 Star</div>
                <div class="stat-value"><%= fiveStar %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">👍</div>
                <div class="stat-title">4 Star</div>
                <div class="stat-value"><%= fourStar %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">👌</div>
                <div class="stat-title">3 Star</div>
                <div class="stat-value"><%= threeStar %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">👁️</div>
                <div class="stat-title">All Loaded</div>
                <div class="stat-value"><%= reviewList.size() %></div>
            </div>
        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 class="panel-title">Review List</h2>
                    <p class="panel-subtitle">
                        Showing buyer feedback for your products.
                    </p>
                </div>

                <div class="count-pill">
                    🔎 Showing <%= filteredReviews.size() %> of <%= reviewList.size() %>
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
                    <input type="hidden" name="action" value="reviews">

                    <div>
                        <label><i class="bi bi-search"></i> Search</label>
                        <input type="text"
                               name="keyword"
                               value="<%= safe(keyword) %>"
                               placeholder="Search buyer, product, order no, review...">
                    </div>

                    <div>
                        <label>Rating</label>
                        <select name="rating">
                            <option value="">All Ratings</option>
                            <option value="5" <%= "5".equals(ratingFilter) ? "selected" : "" %>>5 Stars</option>
                            <option value="4" <%= "4".equals(ratingFilter) ? "selected" : "" %>>4 Stars</option>
                            <option value="3" <%= "3".equals(ratingFilter) ? "selected" : "" %>>3 Stars</option>
                            <option value="2" <%= "2".equals(ratingFilter) ? "selected" : "" %>>2 Stars</option>
                            <option value="1" <%= "1".equals(ratingFilter) ? "selected" : "" %>>1 Star</option>
                        </select>
                    </div>

                    <div>
                        <label>Status</label>
                        <select name="status">
                            <option value="">All Status</option>
                            <option value="VISIBLE" <%= "VISIBLE".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                VISIBLE
                            </option>
                            <option value="HIDDEN" <%= "HIDDEN".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                HIDDEN
                            </option>
                            <option value="BLOCKED" <%= "BLOCKED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                                BLOCKED
                            </option>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        Search
                    </button>

                    <a href="<%= contextPath %>/farmer?action=reviews" class="btn btn-gray">
                        Reset
                    </a>
                </form>
            </div>

            <div class="reviews-grid">

                <% if (filteredReviews.isEmpty()) { %>

                    <div class="empty-state">
                        <div class="empty-icon">⭐</div>
                        <div class="empty-title">No Reviews Found</div>
                        <div class="empty-text">
                            Buyer reviews will appear here after buyers submit feedback.
                        </div>
                    </div>

                <% } else { %>

                    <%
                        for (Map<String, Object> review : filteredReviews) {
                            int reviewId = getInt(review, "review_id");
                            int orderId = getInt(review, "order_id");
                            int productId = getInt(review, "product_id");
                            int rating = getInt(review, "rating");

                            String buyerName = getString(review, "buyer_name");
                            String productName = getString(review, "product_name");
                            String orderNo = getString(review, "order_no");
                            String reviewText = getString(review, "review_text");
                            String status = getString(review, "status");

                            String firstLetter = "B";

                            if (buyerName != null && buyerName.trim().length() > 0) {
                                firstLetter = buyerName.trim().substring(0, 1).toUpperCase();
                            }
                    %>

                        <div class="review-card">

                            <div class="review-top">
                                <div class="buyer-box">
                                    <div class="buyer-avatar">
                                        <%= safe(firstLetter) %>
                                    </div>

                                    <div>
                                        <div class="buyer-name">
                                            <%= buyerName.trim().isEmpty() ? "Buyer" : safe(buyerName) %>
                                        </div>
                                        <div class="small-text">
                                            Review ID: #<%= reviewId %>
                                        </div>
                                    </div>
                                </div>

                                <span class="badge <%= badgeClass(status) %>">
                                    <%= statusText(status) %>
                                </span>
                            </div>

                            <div class="stars">
                                <%= ratingStars(rating) %>
                            </div>

                            <div class="review-text">
                                <%= reviewText.trim().isEmpty()
                                        ? "No review text provided."
                                        : safe(reviewText) %>
                            </div>

                            <div class="review-meta">
                                <div class="meta-row">
                                    <span>Product</span>
                                    <span>
                                        <%= productName.trim().isEmpty() ? "-" : safe(productName) %>
                                    </span>
                                </div>

                                <div class="meta-row">
                                    <span>Order No</span>
                                    <span>
                                        <%= orderNo.trim().isEmpty() ? "-" : safe(orderNo) %>
                                    </span>
                                </div>

                                <div class="meta-row">
                                    <span>Order ID</span>
                                    <span>#<%= orderId %></span>
                                </div>

                                <div class="meta-row">
                                    <span>Product ID</span>
                                    <span>#<%= productId %></span>
                                </div>

                                <div class="meta-row">
                                    <span>Date</span>
                                    <span><%= safe(dateText(review.get("created_at"))) %></span>
                                </div>
                            </div>

                        </div>

                    <%
                        }
                    %>

                <% } %>

            </div>

        </section>

    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>