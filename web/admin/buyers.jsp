<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>
<%@page import="java.util.Locale"%>

<%!
    private Object getObjValue(Object obj, String key) {
        if (obj == null || key == null || key.trim().isEmpty()) {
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

    private boolean isBlank(Object value) {
        return value == null || value.toString().trim().length() == 0;
    }

    private int intValue(Object value) {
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

    private double doubleValue(Object value) {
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

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("ACTIVE".equals(s) || "APPROVED".equals(s) || "VERIFIED".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s) || "WAITING".equals(s)) {
            return "badge-warning";
        }

        if ("BLOCKED".equals(s) || "SUSPENDED".equals(s) || "INACTIVE".equals(s) || "REJECTED".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }

    private String money(Object value) {
        if (value == null) {
            return "0.00";
        }

        try {
            double amount = Double.parseDouble(value.toString());
            return String.format(Locale.US, "%,.2f", amount);
        } catch (Exception e) {
            return "0.00";
        }
    }
%>

<%
    String buyers_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(buyers_contextPath + "/login");
        return;
    }

    Object buyers_roleObj = session.getAttribute("role");
    String buyers_role = buyers_roleObj == null ? "" : buyers_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(buyers_role)) {
        response.sendRedirect(buyers_contextPath + "/login");
        return;
    }

    Object buyers_listObj = request.getAttribute("buyers");

    if (buyers_listObj == null) {
        buyers_listObj = request.getAttribute("buyerList");
    }

    List buyers_list = null;

    if (buyers_listObj instanceof List) {
        buyers_list = (List) buyers_listObj;
    }

    String buyers_keyword = request.getParameter("keyword");
    String buyers_status = request.getParameter("status");

    if (buyers_keyword == null) {
        buyers_keyword = "";
    }

    if (buyers_status == null) {
        buyers_status = "";
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    int totalBuyersCount = buyers_list == null ? 0 : buyers_list.size();
    int activeBuyersCount = 0;
    int blockedBuyersCount = 0;
    int inactiveBuyersCount = 0;
    int totalOrdersCount = 0;
    int pendingOrdersCount = 0;
    double totalSpentAmount = 0.0;

    if (buyers_list != null) {
        for (int i = 0; i < buyers_list.size(); i++) {
            Object buyerObj = buyers_list.get(i);

            Object statusObj = getAnyValue(buyerObj, new String[]{
                    "status", "accountStatus", "account_status"
            });

            String statusText = statusObj == null ? "" : statusObj.toString();

            if (statusText.trim().isEmpty()) {
                statusText = "ACTIVE";
            }

            if ("ACTIVE".equalsIgnoreCase(statusText)) {
                activeBuyersCount++;
            } else if ("BLOCKED".equalsIgnoreCase(statusText)) {
                blockedBuyersCount++;
            } else if ("INACTIVE".equalsIgnoreCase(statusText)) {
                inactiveBuyersCount++;
            }

            totalOrdersCount += intValue(getAnyValue(buyerObj, new String[]{
                    "totalOrders", "total_orders"
            }));

            pendingOrdersCount += intValue(getAnyValue(buyerObj, new String[]{
                    "pendingOrders", "pending_orders"
            }));

            totalSpentAmount += doubleValue(getAnyValue(buyerObj, new String[]{
                    "totalSpent", "total_spent"
            }));
        }
    }

    request.setAttribute("pageTitle", "Manage Buyers");
    request.setAttribute("pageSubtitle", "View, activate, block, and manage buyer accounts");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Buyers - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(14, 165, 233, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.10), transparent 26%),
                #f5f7fb;
            color: #111827;
        }

        .buyers-page-content {
            padding: 24px;
        }

        .buyers-hero {
            background:
                radial-gradient(circle at 92% 12%, rgba(255, 255, 255, 0.18), transparent 18%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.98), rgba(2, 132, 199, 0.92));
            color: #ffffff;
            border-radius: 26px;
            padding: 28px;
            margin-bottom: 20px;
            box-shadow: 0 18px 38px rgba(2, 132, 199, 0.18);
            position: relative;
            overflow: hidden;
        }

        .buyers-hero::after {
            content: "";
            position: absolute;
            right: -85px;
            top: -85px;
            width: 230px;
            height: 230px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.13);
        }

        .buyers-hero-inner {
            position: relative;
            z-index: 2;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            flex-wrap: wrap;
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

        .buyers-hero h2 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
            font-weight: 950;
        }

        .buyers-hero p {
            margin: 8px 0 0;
            color: #dbeafe;
            font-size: 14px;
            line-height: 1.55;
            max-width: 760px;
        }

        .hero-count-card {
            min-width: 210px;
            background: rgba(255, 255, 255, 0.13);
            border: 1px solid rgba(255, 255, 255, 0.22);
            border-radius: 20px;
            padding: 18px;
            backdrop-filter: blur(8px);
            text-align: center;
        }

        .hero-count-card strong {
            display: block;
            font-size: 32px;
            font-weight: 950;
            color: #ffffff;
            line-height: 1;
        }

        .hero-count-card span {
            display: block;
            margin-top: 8px;
            color: #dbeafe;
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 14px;
            margin-bottom: 20px;
        }

        .mini-stat {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 17px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.055);
            min-height: 120px;
            position: relative;
            overflow: hidden;
        }

        .mini-stat::after {
            content: "";
            position: absolute;
            right: -34px;
            bottom: -34px;
            width: 88px;
            height: 88px;
            border-radius: 50%;
            background: rgba(2, 132, 199, 0.10);
        }

        .mini-stat.green::after {
            background: rgba(34, 197, 94, 0.10);
        }

        .mini-stat.orange::after {
            background: rgba(245, 158, 11, 0.12);
        }

        .mini-stat.red::after {
            background: rgba(220, 38, 38, 0.10);
        }

        .mini-stat.purple::after {
            background: rgba(124, 58, 237, 0.10);
        }

        .mini-stat-icon {
            width: 39px;
            height: 39px;
            border-radius: 14px;
            background: #e0f2fe;
            color: #0369a1;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
            position: relative;
            z-index: 2;
        }

        .mini-stat.green .mini-stat-icon {
            background: #dcfce7;
            color: #047857;
        }

        .mini-stat.orange .mini-stat-icon {
            background: #fef3c7;
            color: #b45309;
        }

        .mini-stat.red .mini-stat-icon {
            background: #fee2e2;
            color: #b91c1c;
        }

        .mini-stat.purple .mini-stat-icon {
            background: #ede9fe;
            color: #6d28d9;
        }

        .mini-stat-label {
            margin-top: 12px;
            color: #6b7280;
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            position: relative;
            z-index: 2;
        }

        .mini-stat-value {
            margin-top: 6px;
            color: #111827;
            font-size: 25px;
            font-weight: 950;
            position: relative;
            z-index: 2;
            word-break: break-word;
        }

        .mini-stat-money {
            font-size: 19px;
            line-height: 1.35;
        }

        .alert {
            display: grid;
            grid-template-columns: 38px 1fr;
            gap: 12px;
            align-items: center;
            padding: 14px;
            border-radius: 18px;
            margin-bottom: 16px;
            font-size: 13px;
            font-weight: 850;
            line-height: 1.5;
        }

        .alert-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .alert-error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .alert-icon {
            width: 38px;
            height: 38px;
            border-radius: 14px;
            background: rgba(255, 255, 255, 0.65);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
        }

        .filter-card,
        .table-card {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
            margin-bottom: 20px;
        }

        .filter-header,
        .table-header {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 14px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .filter-header h3,
        .table-header h3 {
            margin: 0;
            font-size: 20px;
            color: #111827;
            letter-spacing: -0.35px;
        }

        .filter-header span,
        .table-header span {
            color: #6b7280;
            font-size: 12px;
            font-weight: 700;
            line-height: 1.5;
        }

        .filter-form {
            display: grid;
            grid-template-columns: minmax(260px, 1fr) 200px auto auto;
            gap: 12px;
            align-items: end;
        }

        .form-group label {
            display: block;
            margin-bottom: 7px;
            color: #374151;
            font-weight: 900;
            font-size: 12px;
        }

        .form-control {
            width: 100%;
            padding: 12px 13px;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            font-size: 13px;
            outline: none;
            background: #ffffff;
            color: #111827;
        }

        .form-control:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 4px rgba(2, 132, 199, 0.12);
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 11px 14px;
            border-radius: 14px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 12px;
            font-weight: 950;
            transition: 0.22s ease;
            text-align: center;
            white-space: nowrap;
            line-height: 1.2;
        }

        .btn:hover {
            transform: translateY(-1px);
        }

        .btn-primary {
            background: #0284c7;
            color: #ffffff;
            box-shadow: 0 8px 18px rgba(2, 132, 199, 0.18);
        }

        .btn-primary:hover {
            background: #0369a1;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
            border: 1px solid #e5e7eb;
        }

        .btn-light:hover {
            background: #e5e7eb;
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

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
        }

        .btn-sm {
            padding: 8px 10px;
            font-size: 11px;
            border-radius: 12px;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
            border-radius: 18px;
            border: 1px solid #e5e7eb;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1280px;
            background: #ffffff;
        }

        .data-table th {
            background: #ecfeff;
            color: #075985;
            padding: 13px;
            text-align: left;
            font-size: 11px;
            border-bottom: 1px solid #bae6fd;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            white-space: nowrap;
        }

        .data-table td {
            padding: 13px;
            border-bottom: 1px solid #f3f4f6;
            font-size: 13px;
            color: #374151;
            vertical-align: middle;
        }

        .data-table tr:hover {
            background: #fafafa;
        }

        .data-table tr:last-child td {
            border-bottom: none;
        }

        .buyer-profile {
            display: grid;
            grid-template-columns: 42px 1fr;
            gap: 10px;
            align-items: center;
            min-width: 210px;
        }

        .buyer-avatar {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: linear-gradient(135deg, #0284c7, #67e8f9);
            color: #083344;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 950;
            font-size: 16px;
        }

        .buyer-name {
            display: block;
            font-weight: 950;
            color: #111827;
            line-height: 1.3;
        }

        .buyer-sub {
            display: block;
            color: #6b7280;
            font-size: 11px;
            margin-top: 3px;
            font-weight: 700;
        }

        .text-muted {
            color: #6b7280;
            font-weight: 700;
        }

        .money-text {
            font-weight: 950;
            color: #0369a1;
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
            text-transform: uppercase;
            letter-spacing: 0.25px;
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
            min-width: 170px;
        }

        .empty-box {
            text-align: center;
            padding: 52px 20px;
            color: #6b7280;
            background: #f9fafb;
            border-radius: 18px;
            border: 1px dashed #d1d5db;
        }

        .empty-icon {
            width: 64px;
            height: 64px;
            margin: 0 auto 14px;
            border-radius: 22px;
            background: #e0f2fe;
            color: #0369a1;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
        }

        .empty-box h3 {
            color: #111827;
            margin: 0 0 8px;
            font-size: 21px;
        }

        .empty-box p {
            margin: 0 0 18px;
            line-height: 1.6;
        }

        @media(max-width: 1250px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media(max-width: 768px) {
            .buyers-page-content {
                padding: 16px;
            }

            .buyers-hero {
                padding: 22px;
                border-radius: 22px;
            }

            .buyers-hero h2 {
                font-size: 25px;
            }

            .buyers-hero p {
                font-size: 13px;
            }

            .hero-count-card {
                width: 100%;
            }

            .stats-grid,
            .filter-form {
                grid-template-columns: 1fr;
            }

            .filter-card,
            .table-card {
                padding: 18px;
                border-radius: 20px;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/admin-sidebar.jsp" />

<div class="main admin-main-content">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="buyers-page-content">

        <section class="buyers-hero">
            <div class="buyers-hero-inner">
                <div>
                    <div class="hero-badge">🛒 Buyer Management</div>
                    <h2>Manage Buyers</h2>
                    <p>
                        View registered buyers, check account status, monitor order activity,
                        activate or block accounts, and manage marketplace buyer profiles.
                    </p>
                </div>

                <div class="hero-count-card">
                    <strong><%= totalBuyersCount %></strong>
                    <span>Total Buyers</span>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="mini-stat">
                <div class="mini-stat-icon">🛒</div>
                <div class="mini-stat-label">Total Buyers</div>
                <div class="mini-stat-value"><%= totalBuyersCount %></div>
            </div>

            <div class="mini-stat green">
                <div class="mini-stat-icon">✅</div>
                <div class="mini-stat-label">Active Buyers</div>
                <div class="mini-stat-value"><%= activeBuyersCount %></div>
            </div>

            <div class="mini-stat red">
                <div class="mini-stat-icon">🚫</div>
                <div class="mini-stat-label">Blocked / Inactive</div>
                <div class="mini-stat-value"><%= blockedBuyersCount + inactiveBuyersCount %></div>
            </div>

            <div class="mini-stat orange">
                <div class="mini-stat-icon">📦</div>
                <div class="mini-stat-label">Total Orders</div>
                <div class="mini-stat-value"><%= totalOrdersCount %></div>
            </div>

            <div class="mini-stat purple">
                <div class="mini-stat-icon">💰</div>
                <div class="mini-stat-label">Total Spent</div>
                <div class="mini-stat-value mini-stat-money">Rs. <%= money(String.valueOf(totalSpentAmount)) %></div>
            </div>
        </section>

        <% if ("blocked".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Buyer blocked successfully.</div>
            </div>
        <% } else if ("activated".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Buyer activated successfully.</div>
            </div>
        <% } else if ("deleted".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Buyer deleted successfully.</div>
            </div>
        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>
            <div class="alert alert-error">
                <div class="alert-icon">⚠️</div>
                <div>Action failed. Please try again.</div>
            </div>
        <% } %>

        <section class="filter-card">
            <div class="filter-header">
                <div>
                    <h3>Search & Filter</h3>
                    <span>Find buyers by name, email, phone, district, city, address, or account status.</span>
                </div>
            </div>

            <form class="filter-form" action="<%= buyers_contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="buyers">

                <div class="form-group">
                    <label>Search Buyer</label>
                    <input class="form-control"
                           type="text"
                           name="keyword"
                           value="<%= text(buyers_keyword) %>"
                           placeholder="Name, email, phone, district, city or address">
                </div>

                <div class="form-group">
                    <label>Account Status</label>
                    <select class="form-control" name="status">
                        <option value="">All Status</option>
                        <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(buyers_status) ? "selected" : "" %>>ACTIVE</option>
                        <option value="BLOCKED" <%= "BLOCKED".equalsIgnoreCase(buyers_status) ? "selected" : "" %>>BLOCKED</option>
                        <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(buyers_status) ? "selected" : "" %>>INACTIVE</option>
                    </select>
                </div>

                <button type="submit" class="btn btn-primary">
                    🔍 Filter
                </button>

                <a href="<%= buyers_contextPath %>/admin?action=buyers" class="btn btn-light">
                    ↺ Reset
                </a>
            </form>
        </section>

        <section class="table-card">

            <div class="table-header">
                <div>
                    <h3>Buyer List</h3>
                    <span>Showing <%= totalBuyersCount %> buyer records</span>
                </div>
            </div>

            <% if (buyers_list == null || buyers_list.isEmpty()) { %>

                <div class="empty-box">
                    <div class="empty-icon">🛒</div>
                    <h3>No Buyers Found</h3>
                    <p>No buyer records are available now.</p>
                    <a href="<%= buyers_contextPath %>/admin?action=buyers" class="btn btn-primary">
                        Show All Buyers
                    </a>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Buyer</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>District</th>
                                <th>City</th>
                                <th>Address</th>
                                <th>Status</th>
                                <th>Total Orders</th>
                                <th>Pending Orders</th>
                                <th>Total Spent</th>
                                <th>Registered Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < buyers_list.size(); i++) {
                                    Object buyer = buyers_list.get(i);

                                    Object buyerIdObj = getAnyValue(buyer, new String[]{
                                            "buyerId", "buyer_id", "id"
                                    });

                                    Object userIdObj = getAnyValue(buyer, new String[]{
                                            "userId", "user_id"
                                    });

                                    String buyerId = buyerIdObj == null ? "" : buyerIdObj.toString();
                                    String userId = userIdObj == null ? "" : userIdObj.toString();

                                    String buyerFullName = text(getAnyValue(buyer, new String[]{
                                            "fullName", "full_name", "name", "buyerName", "buyer_name"
                                    }));

                                    if (buyerFullName.trim().isEmpty()) {
                                        buyerFullName = "Buyer";
                                    }

                                    String buyerInitial = "B";

                                    if (!buyerFullName.trim().isEmpty()) {
                                        buyerInitial = buyerFullName.trim().substring(0, 1).toUpperCase();
                                    }

                                    String email = text(getAnyValue(buyer, new String[]{
                                            "email", "emailAddress", "email_address"
                                    }));

                                    String phone = text(getAnyValue(buyer, new String[]{
                                            "phone", "phoneNumber", "phone_number", "contactNo", "contact_no"
                                    }));

                                    String district = text(getAnyValue(buyer, new String[]{
                                            "district"
                                    }));

                                    String city = text(getAnyValue(buyer, new String[]{
                                            "city", "town"
                                    }));

                                    String address = text(getAnyValue(buyer, new String[]{
                                            "addressLine", "address_line", "address", "deliveryAddress", "delivery_address"
                                    }));

                                    Object statusObj = getAnyValue(buyer, new String[]{
                                            "status", "accountStatus", "account_status"
                                    });

                                    String status = statusObj == null ? "" : statusObj.toString();

                                    if (status.trim().isEmpty()) {
                                        status = "ACTIVE";
                                    }

                                    String totalOrders = text(getAnyValue(buyer, new String[]{
                                            "totalOrders", "total_orders"
                                    }));

                                    if (totalOrders.trim().isEmpty()) {
                                        totalOrders = "0";
                                    }

                                    String pendingOrders = text(getAnyValue(buyer, new String[]{
                                            "pendingOrders", "pending_orders"
                                    }));

                                    if (pendingOrders.trim().isEmpty()) {
                                        pendingOrders = "0";
                                    }

                                    Object totalSpentObj = getAnyValue(buyer, new String[]{
                                            "totalSpent", "total_spent"
                                    });

                                    String createdAt = text(getAnyValue(buyer, new String[]{
                                            "createdAt", "created_at", "registeredDate", "registered_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <div class="buyer-profile">
                                        <div class="buyer-avatar"><%= text(buyerInitial) %></div>

                                        <div>
                                            <span class="buyer-name"><%= buyerFullName %></span>

                                            <% if (!userId.trim().isEmpty()) { %>
                                                <span class="buyer-sub">User ID: <%= text(userId) %></span>
                                            <% } else { %>
                                                <span class="buyer-sub">Buyer ID: <%= text(buyerId) %></span>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>

                                <td><%= email.trim().isEmpty() ? "<span class='text-muted'>-</span>" : email %></td>
                                <td><%= phone.trim().isEmpty() ? "<span class='text-muted'>-</span>" : phone %></td>
                                <td><%= district.trim().isEmpty() ? "<span class='text-muted'>-</span>" : district %></td>
                                <td><%= city.trim().isEmpty() ? "<span class='text-muted'>-</span>" : city %></td>
                                <td><%= address.trim().isEmpty() ? "<span class='text-muted'>-</span>" : address %></td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(status) %>">
                                        <%= text(status) %>
                                    </span>
                                </td>

                                <td><strong><%= totalOrders %></strong></td>
                                <td><strong><%= pendingOrders %></strong></td>
                                <td class="money-text">Rs. <%= money(totalSpentObj) %></td>
                                <td><%= createdAt.trim().isEmpty() ? "<span class='text-muted'>-</span>" : createdAt %></td>

                                <td>
                                    <div class="actions">

                                        <% if ("BLOCKED".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= buyers_contextPath %>/admin?action=activateBuyer&id=<%= text(buyerId) %>&amp;buyerId=<%= text(buyerId) %>"
                                               onclick="return confirm('Are you sure you want to activate this buyer?');">
                                                Activate
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= buyers_contextPath %>/admin?action=blockBuyer&id=<%= text(buyerId) %>&amp;buyerId=<%= text(buyerId) %>"
                                               onclick="return confirm('Are you sure you want to block this buyer?');">
                                                Block
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= buyers_contextPath %>/admin?action=deleteBuyer&id=<%= text(buyerId) %>&amp;buyerId=<%= text(buyerId) %>"
                                           onclick="return confirm('Are you sure you want to delete this buyer?');">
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

        </section>

    </div>

</div>

</body>
</html>