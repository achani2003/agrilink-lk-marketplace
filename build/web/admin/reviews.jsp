<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>

<%!
    private Object getObjValue(Object obj, String key) {
        if (obj == null || key == null) {
            return "";
        }

        try {
            if (obj instanceof Map) {
                Map map = (Map) obj;

                if (map.containsKey(key)) {
                    return map.get(key);
                }

                String lowerKey = key.toLowerCase();

                if (map.containsKey(lowerKey)) {
                    return map.get(lowerKey);
                }
            }

            String methodName = "get" + key.substring(0, 1).toUpperCase() + key.substring(1);
            Method method = obj.getClass().getMethod(methodName, new Class[]{});

            return method.invoke(obj, new Object[]{});

        } catch (Exception e) {
            return "";
        }
    }

    private Object getAnyValue(Object obj, String[] keys) {
        if (keys == null) {
            return "";
        }

        for (int i = 0; i < keys.length; i++) {
            Object value = getObjValue(obj, keys[i]);

            if (value != null && !value.toString().trim().isEmpty()) {
                return value;
            }
        }

        return "";
    }

    private String text(Object value) {
        if (value == null) {
            return "";
        }

        String s = value.toString();

        s = s.replace("&", "&amp;");
        s = s.replace("<", "&lt;");
        s = s.replace(">", "&gt;");
        s = s.replace("\"", "&quot;");
        s = s.replace("'", "&#x27;");

        return s;
    }

    private String reviewStatusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("VISIBLE".equals(s) || "ACTIVE".equals(s) || "APPROVED".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s)) {
            return "badge-warning";
        }

        if ("HIDDEN".equals(s) || "BLOCKED".equals(s) || "REJECTED".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }

    private String stars(int rating) {
        if (rating < 0) {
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
%>

<%
    String contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Object roleObj = session.getAttribute("role");
    String role = roleObj == null ? "" : roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Object listObj = request.getAttribute("reviews");

    if (listObj == null) {
        listObj = request.getAttribute("reviewList");
    }

    if (listObj == null) {
        response.sendRedirect(contextPath + "/admin?action=reviews");
        return;
    }

    List reviewList = (List) listObj;

    String keyword = request.getParameter("keyword");

    if (keyword == null || keyword.trim().isEmpty()) {
        keyword = request.getParameter("search");
    }

    String statusFilter = request.getParameter("status");
    String ratingFilter = request.getParameter("rating");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (ratingFilter == null) {
        ratingFilter = "";
    }

    int visibleCount = 0;
    int hiddenCount = 0;
    int pendingCount = 0;
    int totalRating = 0;
    int ratingCount = 0;

    for (int r = 0; r < reviewList.size(); r++) {
        Object reviewObj = reviewList.get(r);

        String status = text(getAnyValue(reviewObj, new String[]{
                "status", "reviewStatus", "review_status"
        }));

        if (status.trim().isEmpty()) {
            status = "VISIBLE";
        }

        if ("HIDDEN".equalsIgnoreCase(status)) {
            hiddenCount++;
        } else if ("PENDING".equalsIgnoreCase(status)) {
            pendingCount++;
        } else {
            visibleCount++;
        }

        int rating = getIntValue(getAnyValue(reviewObj, new String[]{
                "rating", "rate"
        }));

        if (rating > 0) {
            totalRating += rating;
            ratingCount++;
        }
    }

    double averageRating = 0.0;

    if (ratingCount > 0) {
        averageRating = totalRating / (double) ratingCount;
    }

    request.setAttribute("pageTitle", "Manage Reviews");
    request.setAttribute("pageSubtitle", "Manage buyer reviews and ratings");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Reviews - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f7f4;
            color: #1f2937;
        }

        .main {
            min-height: 100vh;
        }

        .page-content {
            padding: 25px;
        }

        .top-panel {
            background: linear-gradient(135deg, #14532d, #f59e0b);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(245, 158, 11, 0.20);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #fef3c7;
            font-size: 14px;
        }

        .top-stats {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .top-count {
            background: rgba(255, 255, 255, 0.18);
            padding: 14px 20px;
            border-radius: 13px;
            text-align: center;
            min-width: 125px;
        }

        .top-count strong {
            display: block;
            font-size: 25px;
        }

        .top-count span {
            font-size: 12px;
            color: #fef3c7;
        }

        .alert {
            border-radius: 12px;
            padding: 13px 15px;
            margin-bottom: 18px;
            font-size: 14px;
            font-weight: bold;
        }

        .alert-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        .filter-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1fr 180px 160px auto auto;
            gap: 12px;
            align-items: center;
        }

        .filter-form input,
        .filter-form select {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
            box-sizing: border-box;
        }

        .filter-form input:focus,
        .filter-form select:focus {
            border-color: #f59e0b;
            box-shadow: 0 0 0 3px rgba(245, 158, 11, 0.15);
        }

        .btn {
            display: inline-block;
            padding: 11px 15px;
            border-radius: 10px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 13px;
            font-weight: bold;
            transition: 0.25s;
            text-align: center;
            white-space: nowrap;
        }

        .btn-primary {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #d97706;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        .btn-info {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-info:hover {
            background: #0369a1;
        }

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
        }

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .btn-danger {
            background: #dc2626;
            color: #ffffff;
        }

        .btn-danger:hover {
            background: #b91c1c;
        }

        .btn-sm {
            padding: 7px 10px;
            font-size: 12px;
        }

        .table-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 18px;
        }

        .table-header h3 {
            margin: 0;
            font-size: 20px;
            color: #14532d;
        }

        .table-header span {
            color: #6b7280;
            font-size: 13px;
        }

        .header-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1150px;
        }

        .data-table th {
            background: #fffbeb;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #fde68a;
            white-space: nowrap;
        }

        .data-table td {
            padding: 13px;
            border-bottom: 1px solid #e5e7eb;
            font-size: 14px;
            color: #374151;
            vertical-align: middle;
        }

        .data-table tr:hover {
            background: #f9fafb;
        }

        .review-text {
            max-width: 420px;
            line-height: 1.5;
            color: #374151;
        }

        .review-id {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
        }

        .user-name {
            font-weight: bold;
            color: #111827;
        }

        .user-sub {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 3px;
        }

        .stars {
            color: #f59e0b;
            font-size: 18px;
            letter-spacing: 1px;
            white-space: nowrap;
        }

        .rating-number {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
        }

        .badge {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            white-space: nowrap;
        }

        .badge-success {
            background: #dcfce7;
            color: #166534;
        }

        .badge-warning {
            background: #fef3c7;
            color: #92400e;
        }

        .badge-danger {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-secondary {
            background: #e5e7eb;
            color: #374151;
        }

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
        }

        .empty-box {
            text-align: center;
            padding: 45px 20px;
            color: #6b7280;
        }

        .empty-box h3 {
            color: #14532d;
            margin-bottom: 8px;
        }

        @media(max-width: 1150px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .table-header {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .table-card {
                padding: 15px;
            }

            .top-stats {
                width: 100%;
            }

            .top-count {
                width: 100%;
            }

            .header-actions {
                width: 100%;
            }

            .header-actions .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/admin-sidebar.jsp" />

<div class="main">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="page-content">

        <div class="top-panel">
            <div>
                <h2>Review Management</h2>
                <p>Manage buyer feedback, product reviews, farmer ratings, visible reviews, and hidden reviews.</p>
            </div>

            <div class="top-stats">
                <div class="top-count">
                    <strong><%= reviewList.size() %></strong>
                    <span>Total Reviews</span>
                </div>

                <div class="top-count">
                    <strong><%= visibleCount %></strong>
                    <span>Visible</span>
                </div>

                <div class="top-count">
                    <strong><%= hiddenCount %></strong>
                    <span>Hidden</span>
                </div>

                <div class="top-count">
                    <strong><%= String.format("%.1f", averageRating) %></strong>
                    <span>Average Rating</span>
                </div>
            </div>
        </div>

        <% if (success != null && !success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                Review action completed successfully.
            </div>
        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                Review action failed. Please try again.
            </div>
        <% } %>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="reviews">

                <input type="text"
                       name="keyword"
                       value="<%= text(keyword) %>"
                       placeholder="Search by buyer, farmer, product, order ID, or review text">

                <select name="status">
                    <option value="">All Status</option>
                    <option value="VISIBLE" <%= "VISIBLE".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Visible</option>
                    <option value="HIDDEN" <%= "HIDDEN".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Hidden</option>
                    <option value="PENDING" <%= "PENDING".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Pending</option>
                </select>

                <select name="rating">
                    <option value="">All Ratings</option>
                    <option value="5" <%= "5".equals(ratingFilter) ? "selected" : "" %>>5 Stars</option>
                    <option value="4" <%= "4".equals(ratingFilter) ? "selected" : "" %>>4 Stars</option>
                    <option value="3" <%= "3".equals(ratingFilter) ? "selected" : "" %>>3 Stars</option>
                    <option value="2" <%= "2".equals(ratingFilter) ? "selected" : "" %>>2 Stars</option>
                    <option value="1" <%= "1".equals(ratingFilter) ? "selected" : "" %>>1 Star</option>
                </select>

                <button type="submit" class="btn btn-primary">
                    Filter
                </button>

                <a href="<%= contextPath %>/admin?action=reviews" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Review List</h3>
                    <span>Showing <%= reviewList.size() %> review records</span>
                </div>

                <div class="header-actions">
                    <a href="<%= contextPath %>/admin?action=reviews&status=VISIBLE" class="btn btn-success">
                        Visible Reviews
                    </a>

                    <a href="<%= contextPath %>/admin?action=reviews&status=HIDDEN" class="btn btn-danger">
                        Hidden Reviews
                    </a>
                </div>
            </div>

            <% if (reviewList == null || reviewList.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Reviews Found</h3>
                    <p>No review records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Review</th>
                                <th>Rating</th>
                                <th>Buyer</th>
                                <th>Farmer</th>
                                <th>Product</th>
                                <th>Order</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < reviewList.size(); i++) {
                                    Object review = reviewList.get(i);

                                    Object reviewIdObj = getAnyValue(review, new String[]{
                                            "reviewId", "review_id", "id"
                                    });

                                    String reviewId = reviewIdObj == null ? "" : reviewIdObj.toString();

                                    Object orderIdObj = getAnyValue(review, new String[]{
                                            "orderId", "order_id"
                                    });

                                    String orderId = orderIdObj == null ? "" : orderIdObj.toString();

                                    Object buyerIdObj = getAnyValue(review, new String[]{
                                            "buyerId", "buyer_id"
                                    });

                                    String buyerId = buyerIdObj == null ? "" : buyerIdObj.toString();

                                    Object farmerIdObj = getAnyValue(review, new String[]{
                                            "farmerId", "farmer_id"
                                    });

                                    String farmerId = farmerIdObj == null ? "" : farmerIdObj.toString();

                                    Object productIdObj = getAnyValue(review, new String[]{
                                            "productId", "product_id"
                                    });

                                    String productId = productIdObj == null ? "" : productIdObj.toString();

                                    int rating = getIntValue(getAnyValue(review, new String[]{
                                            "rating", "rate"
                                    }));

                                    String reviewText = text(getAnyValue(review, new String[]{
                                            "reviewText", "review_text", "comment", "message"
                                    }));

                                    String status = text(getAnyValue(review, new String[]{
                                            "status", "reviewStatus", "review_status"
                                    }));

                                    if (status.trim().isEmpty()) {
                                        status = "VISIBLE";
                                    }

                                    String buyerName = text(getAnyValue(review, new String[]{
                                            "buyerName", "buyer_name", "customerName", "customer_name"
                                    }));

                                    if (buyerName.trim().isEmpty()) {
                                        buyerName = "Buyer";
                                    }

                                    String farmerName = text(getAnyValue(review, new String[]{
                                            "farmerName", "farmer_name"
                                    }));

                                    if (farmerName.trim().isEmpty()) {
                                        farmerName = "Farmer";
                                    }

                                    String productName = text(getAnyValue(review, new String[]{
                                            "productName", "product_name"
                                    }));

                                    if (productName.trim().isEmpty()) {
                                        productName = "Product";
                                    }

                                    String createdAt = text(getAnyValue(review, new String[]{
                                            "createdAt", "created_at", "reviewDate", "review_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <div class="review-text">
                                        <%= reviewText.trim().isEmpty() ? "No review text" : reviewText %>
                                    </div>
                                    <span class="review-id">Review ID: <%= text(reviewId) %></span>
                                </td>

                                <td>
                                    <span class="stars"><%= stars(rating) %></span>
                                    <span class="rating-number"><%= rating %> / 5</span>
                                </td>

                                <td>
                                    <span class="user-name"><%= buyerName %></span>
                                    <% if (!buyerId.trim().isEmpty()) { %>
                                        <span class="user-sub">Buyer ID: <%= text(buyerId) %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="user-name"><%= farmerName %></span>
                                    <% if (!farmerId.trim().isEmpty()) { %>
                                        <span class="user-sub">Farmer ID: <%= text(farmerId) %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="user-name"><%= productName %></span>
                                    <% if (!productId.trim().isEmpty()) { %>
                                        <span class="user-sub">Product ID: <%= text(productId) %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <% if (!orderId.trim().isEmpty()) { %>
                                        ORD-<%= text(orderId) %>
                                    <% } else { %>
                                        -
                                    <% } %>
                                </td>

                                <td>
                                    <span class="badge <%= reviewStatusBadgeClass(status) %>">
                                        <%= status %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "-" : createdAt %></td>

                                <td>
                                    <div class="actions">

                                        <% if ("HIDDEN".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=showReview&reviewId=<%= text(reviewId) %>"
                                               onclick="return confirm('Show this review?');">
                                                Show
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= contextPath %>/admin?action=hideReview&reviewId=<%= text(reviewId) %>"
                                               onclick="return confirm('Hide this review?');">
                                                Hide
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= contextPath %>/admin?action=deleteReview&reviewId=<%= text(reviewId) %>"
                                           onclick="return confirm('Are you sure you want to delete this review?');">
                                            Delete
                                        </a>

                                    </div>
                                </td>
                            </tr>

                            <% } %>
                        </tbody>
                    </table>
                </div>

            <% } %>

        </div>

    </div>

</div>

</body>
</html>