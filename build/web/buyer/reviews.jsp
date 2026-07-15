<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>

<%!
    private String safe(Object value) {
        if (value == null) {
            return "";
        }

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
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

    private String statusClass(Object value) {
        if (value == null) {
            return "badge gray";
        }

        String status = value.toString().trim().toUpperCase();

        if ("VISIBLE".equals(status) || "APPROVED".equals(status) || "ACTIVE".equals(status)) {
            return "badge green";
        } else if ("PENDING".equals(status)) {
            return "badge yellow";
        } else if ("HIDDEN".equals(status) || "REJECTED".equals(status) || "BLOCKED".equals(status)) {
            return "badge red";
        }

        return "badge gray";
    }

    private String showStatus(Object value) {
        if (value == null || value.toString().trim().isEmpty()) {
            return "VISIBLE";
        }

        return value.toString().trim().toUpperCase();
    }

    private String stars(Object value) {
        int rating = 0;

        if (value instanceof Number) {
            rating = ((Number) value).intValue();
        } else {
            try {
                rating = Integer.parseInt(value.toString());
            } catch (Exception e) {
                rating = 0;
            }
        }

        if (rating < 1) {
            rating = 0;
        }

        if (rating > 5) {
            rating = 5;
        }

        String result = "";

        for (int i = 1; i <= 5; i++) {
            if (i <= rating) {
                result += "★";
            } else {
                result += "☆";
            }
        }

        return result;
    }
%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Object reviewsRoleObj = session.getAttribute("role");
    String reviewsRole = reviewsRoleObj == null ? "" : reviewsRoleObj.toString();

    if (!"BUYER".equalsIgnoreCase(reviewsRole)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    List<Map<String, Object>> reviewList =
            (List<Map<String, Object>>) request.getAttribute("reviewList");

    if (reviewList == null) {
        response.sendRedirect(request.getContextPath() + "/buyer?action=reviews");
        return;
    }

    String contextPath = request.getContextPath();

    String fullName = session.getAttribute("fullName") == null
            ? "Buyer"
            : session.getAttribute("fullName").toString();

    int totalReviews = reviewList.size();
    int fiveStarCount = 0;
    int visibleCount = 0;
    int hiddenCount = 0;

    for (Map<String, Object> reviewRow : reviewList) {
        int ratingValue = getIntValue(reviewRow.get("rating"));
        String statusValue = safe(reviewRow.get("status")).toUpperCase();

        if (ratingValue == 5) {
            fiveStarCount++;
        }

        if ("VISIBLE".equals(statusValue) || "APPROVED".equals(statusValue) || statusValue.trim().isEmpty()) {
            visibleCount++;
        }

        if ("HIDDEN".equals(statusValue) || "REJECTED".equals(statusValue) || "BLOCKED".equals(statusValue)) {
            hiddenCount++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Reviews - AgriLink LK</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #eef7f0;
            color: #1f2937;
        }

        .main {
            margin-left: 230px;
            padding: 26px;
        }

        .hero {
            background: linear-gradient(135deg, #1b5e20, #2e7d32, #66bb6a);
            border-radius: 22px;
            padding: 26px;
            color: white;
            box-shadow: 0 12px 30px rgba(27, 94, 32, 0.25);
            margin-bottom: 24px;
            position: relative;
            overflow: hidden;
        }

        .hero:after {
            content: "";
            position: absolute;
            right: -70px;
            top: -70px;
            width: 220px;
            height: 220px;
            background: rgba(255,255,255,0.12);
            border-radius: 50%;
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            gap: 20px;
            align-items: center;
        }

        .hero h1 {
            margin: 0;
            font-size: 30px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #e8f5e9;
            line-height: 1.6;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            display: inline-block;
            padding: 10px 14px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 13px;
            border: none;
            cursor: pointer;
            transition: 0.2s;
            font-weight: bold;
            text-align: center;
        }

        .btn-primary {
            background: white;
            color: #1b5e20;
        }

        .btn-primary:hover {
            background: #e8f5e9;
        }

        .btn-outline {
            background: rgba(255,255,255,0.15);
            color: white;
            border: 1px solid rgba(255,255,255,0.35);
        }

        .btn-outline:hover {
            background: rgba(255,255,255,0.25);
        }

        .btn-green {
            background: #2e7d32;
            color: white;
        }

        .btn-green:hover {
            background: #1b5e20;
        }

        .btn-blue {
            background: #0277bd;
            color: white;
        }

        .btn-blue:hover {
            background: #01579b;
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
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 24px;
        }

        .stat-card {
            background: white;
            border-radius: 18px;
            padding: 18px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            position: relative;
            overflow: hidden;
        }

        .stat-card:before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            height: 5px;
            width: 100%;
            background: #2e7d32;
        }

        .stat-card.warning:before {
            background: #f59e0b;
        }

        .stat-card.danger:before {
            background: #c62828;
        }

        .stat-card.blue:before {
            background: #0277bd;
        }

        .stat-title {
            color: #6b7280;
            font-size: 14px;
            font-weight: bold;
        }

        .stat-number {
            margin-top: 12px;
            font-size: 28px;
            font-weight: bold;
            color: #1b5e20;
        }

        .stat-note {
            margin-top: 6px;
            color: #6b7280;
            font-size: 13px;
        }

        .panel {
            background: white;
            border-radius: 18px;
            padding: 22px;
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
            border: 1px solid #e5e7eb;
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: center;
            margin-bottom: 16px;
        }

        .panel h2 {
            margin: 0;
            color: #1b5e20;
            font-size: 22px;
        }

        .reviews-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 18px;
        }

        .review-card {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 18px;
            transition: 0.2s;
        }

        .review-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(15,23,42,0.08);
            border-color: #a5d6a7;
        }

        .review-top {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: flex-start;
            margin-bottom: 12px;
        }

        .review-title {
            font-size: 17px;
            font-weight: bold;
            color: #1b5e20;
            margin-bottom: 5px;
        }

        .review-sub {
            color: #6b7280;
            font-size: 13px;
            line-height: 1.5;
        }

        .stars {
            color: #f59e0b;
            font-size: 22px;
            letter-spacing: 1px;
            margin: 10px 0;
        }

        .review-text {
            background: white;
            border-radius: 14px;
            padding: 14px;
            border: 1px solid #e5e7eb;
            color: #374151;
            line-height: 1.6;
            font-size: 14px;
            min-height: 65px;
        }

        .review-meta {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin-top: 14px;
        }

        .meta-box {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 12px;
            padding: 10px;
        }

        .meta-label {
            color: #6b7280;
            font-size: 12px;
            font-weight: bold;
            margin-bottom: 4px;
        }

        .meta-value {
            color: #111827;
            font-size: 13px;
            font-weight: bold;
            word-break: break-word;
        }

        .badge {
            padding: 6px 11px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: bold;
            display: inline-block;
            white-space: nowrap;
        }

        .green {
            background: #e8f5e9;
            color: #1b5e20;
        }

        .yellow {
            background: #fff8e1;
            color: #f57f17;
        }

        .red {
            background: #ffebee;
            color: #c62828;
        }

        .gray {
            background: #f3f4f6;
            color: #374151;
        }

        .empty {
            text-align: center;
            padding: 40px;
            color: #6b7280;
            background: #f8fafc;
            border-radius: 15px;
            border: 1px dashed #d1d5db;
        }

        .empty h3 {
            margin: 0 0 8px;
            color: #1b5e20;
            font-size: 22px;
        }

        .help-box {
            background: #f8fafc;
            border-left: 5px solid #2e7d32;
            padding: 16px;
            border-radius: 14px;
            margin-top: 20px;
        }

        .help-box h3 {
            margin: 0 0 8px;
            color: #1b5e20;
        }

        .help-box ul {
            margin: 0;
            padding-left: 18px;
            color: #4b5563;
            line-height: 1.8;
            font-size: 14px;
        }

        .action-row {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            margin-top: 14px;
        }

        @media(max-width: 1100px) {
            .main {
                margin-left: 190px;
                padding: 18px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .reviews-grid {
                grid-template-columns: 1fr;
            }

            .hero-content {
                flex-direction: column;
                align-items: flex-start;
            }

            .hero-actions {
                justify-content: flex-start;
            }
        }

        @media(max-width: 700px) {
            .main {
                margin-left: 0;
                padding: 14px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .review-meta {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/buyer-buyer-sidebar.jsp" />

<div class="main">

    <div class="hero">
        <div class="hero-content">
            <div>
                <h1>My Reviews ⭐</h1>
                <p>
                    Welcome, <%= safe(fullName) %>. View the reviews you submitted for delivered orders.
                </p>
            </div>

            <div class="hero-actions">
                <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-primary">
                    My Orders
                </a>

                <a href="<%= contextPath %>/buyer?action=dashboard" class="btn btn-outline">
                    Dashboard
                </a>
            </div>
        </div>
    </div>

    <div class="stats-grid">

        <div class="stat-card">
            <div class="stat-title">Total Reviews</div>
            <div class="stat-number"><%= totalReviews %></div>
            <div class="stat-note">All reviews submitted by you</div>
        </div>

        <div class="stat-card warning">
            <div class="stat-title">5 Star Reviews</div>
            <div class="stat-number"><%= fiveStarCount %></div>
            <div class="stat-note">Excellent ratings given</div>
        </div>

        <div class="stat-card blue">
            <div class="stat-title">Visible Reviews</div>
            <div class="stat-number"><%= visibleCount %></div>
            <div class="stat-note">Reviews visible in system</div>
        </div>

        <div class="stat-card danger">
            <div class="stat-title">Hidden / Rejected</div>
            <div class="stat-number"><%= hiddenCount %></div>
            <div class="stat-note">Reviews not publicly visible</div>
        </div>

    </div>

    <div class="panel">

        <div class="panel-header">
            <h2>Review History</h2>

            <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-green">
                Add Review from Orders
            </a>
        </div>

        <%
            if (reviewList.isEmpty()) {
        %>
            <div class="empty">
                <h3>No reviews found</h3>
                <p>You can add reviews after an order is delivered.</p>
                <a href="<%= contextPath %>/buyer?action=orders" class="btn btn-green">
                    Go to Orders
                </a>
            </div>
        <%
            } else {
        %>

            <div class="reviews-grid">

                <%
                    for (Map<String, Object> review : reviewList) {

                        int orderId = getIntValue(review.get("order_id"));
                        String productName = safe(review.get("product_name"));

                        if (productName.trim().isEmpty()) {
                            productName = "Product Review";
                        }
                %>

                    <div class="review-card">

                        <div class="review-top">
                            <div>
                                <div class="review-title"><%= productName %></div>
                                <div class="review-sub">
                                    Order: <b><%= safe(review.get("order_no")) %></b><br>
                                    Farmer: <%= safe(review.get("farmer_name")) %><br>
                                    Farm: <%= safe(review.get("farm_name")) %>
                                </div>
                            </div>

                            <span class="<%= statusClass(review.get("status")) %>">
                                <%= showStatus(review.get("status")) %>
                            </span>
                        </div>

                        <div class="stars">
                            <%= stars(review.get("rating")) %>
                        </div>

                        <div class="review-text">
                            <%= safe(review.get("review_text")).trim().isEmpty()
                                    ? "No review comment added."
                                    : safe(review.get("review_text")) %>
                        </div>

                        <div class="review-meta">

                            <div class="meta-box">
                                <div class="meta-label">Rating</div>
                                <div class="meta-value"><%= safe(review.get("rating")) %> / 5</div>
                            </div>

                            <div class="meta-box">
                                <div class="meta-label">Created At</div>
                                <div class="meta-value"><%= safe(review.get("created_at")) %></div>
                            </div>

                            <div class="meta-box">
                                <div class="meta-label">Review ID</div>
                                <div class="meta-value"><%= safe(review.get("review_id")) %></div>
                            </div>

                            <div class="meta-box">
                                <div class="meta-label">Product ID</div>
                                <div class="meta-value">
                                    <%= safe(review.get("product_id")).trim().isEmpty()
                                            ? "-"
                                            : safe(review.get("product_id")) %>
                                </div>
                            </div>

                        </div>

                        <div class="action-row">
                            <a href="<%= contextPath %>/buyer?action=orderDetails&orderId=<%= orderId %>"
                               class="btn btn-blue">
                                View Order
                            </a>
                        </div>

                    </div>

                <%
                    }
                %>

            </div>

        <%
            }
        %>

        <div class="help-box">
            <h3>Review Notes</h3>
            <ul>
                <li>You can submit reviews only after the order status becomes DELIVERED.</li>
                <li>Each product/farmer item can be reviewed once per order.</li>
                <li>Your reviews help other buyers choose trusted farmers.</li>
                <li>If a review is hidden or rejected, it may be checked by the admin.</li>
            </ul>
        </div>

    </div>

</div>

</body>
</html>