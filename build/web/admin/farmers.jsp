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
    String farmers_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(farmers_contextPath + "/login");
        return;
    }

    Object farmers_roleObj = session.getAttribute("role");
    String farmers_role = farmers_roleObj == null ? "" : farmers_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(farmers_role)) {
        response.sendRedirect(farmers_contextPath + "/login");
        return;
    }

    Object farmers_listObj = request.getAttribute("farmers");

    if (farmers_listObj == null) {
        farmers_listObj = request.getAttribute("farmerList");
    }

    List farmers_list = null;

    if (farmers_listObj instanceof List) {
        farmers_list = (List) farmers_listObj;
    }

    String farmers_keyword = request.getParameter("keyword");
    String farmers_status = request.getParameter("status");
    String farmers_verification = request.getParameter("verification");

    if (farmers_keyword == null) {
        farmers_keyword = "";
    }

    if (farmers_status == null) {
        farmers_status = "";
    }

    if (farmers_verification == null) {
        farmers_verification = "";
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    int totalFarmersCount = farmers_list == null ? 0 : farmers_list.size();
    int activeFarmersCount = 0;
    int blockedFarmersCount = 0;
    int verifiedFarmersCount = 0;
    int pendingFarmersCount = 0;
    int rejectedFarmersCount = 0;

    if (farmers_list != null) {
        for (int i = 0; i < farmers_list.size(); i++) {
            Object farmerObj = farmers_list.get(i);

            Object accountObj = getAnyValue(farmerObj, new String[]{
                    "status", "accountStatus", "account_status"
            });

            String accountStatusCount = accountObj == null ? "" : accountObj.toString();

            if (accountStatusCount.trim().isEmpty()) {
                accountStatusCount = "ACTIVE";
            }

            if ("ACTIVE".equalsIgnoreCase(accountStatusCount)) {
                activeFarmersCount++;
            }

            if ("BLOCKED".equalsIgnoreCase(accountStatusCount)) {
                blockedFarmersCount++;
            }

            Object verificationObj = getAnyValue(farmerObj, new String[]{
                    "verificationStatus", "verification_status"
            });

            String verificationStatusCount = verificationObj == null ? "" : verificationObj.toString();

            if (verificationStatusCount.trim().isEmpty()) {
                verificationStatusCount = "PENDING";
            }

            if ("VERIFIED".equalsIgnoreCase(verificationStatusCount)) {
                verifiedFarmersCount++;
            } else if ("REJECTED".equalsIgnoreCase(verificationStatusCount)) {
                rejectedFarmersCount++;
            } else {
                pendingFarmersCount++;
            }
        }
    }

    request.setAttribute("pageTitle", "Manage Farmers");
    request.setAttribute("pageSubtitle", "View, verify, block, and manage farmer accounts");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Farmers - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(245, 158, 11, 0.08), transparent 26%),
                #f5f7fb;
            color: #111827;
        }

        .farmers-page-content {
            padding: 24px;
        }

        .farmers-hero {
            background:
                radial-gradient(circle at 92% 12%, rgba(255, 255, 255, 0.18), transparent 18%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.98), rgba(22, 163, 74, 0.92));
            color: #ffffff;
            border-radius: 26px;
            padding: 28px;
            margin-bottom: 20px;
            box-shadow: 0 18px 38px rgba(6, 95, 70, 0.22);
            position: relative;
            overflow: hidden;
        }

        .farmers-hero::after {
            content: "";
            position: absolute;
            right: -85px;
            top: -85px;
            width: 230px;
            height: 230px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.13);
        }

        .farmers-hero-inner {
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

        .farmers-hero h2 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
            font-weight: 950;
        }

        .farmers-hero p {
            margin: 8px 0 0;
            color: #dcfce7;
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
            color: #bbf7d0;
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
            background: rgba(34, 197, 94, 0.10);
        }

        .mini-stat.orange::after {
            background: rgba(245, 158, 11, 0.12);
        }

        .mini-stat.red::after {
            background: rgba(220, 38, 38, 0.10);
        }

        .mini-stat.blue::after {
            background: rgba(37, 99, 235, 0.10);
        }

        .mini-stat.purple::after {
            background: rgba(124, 58, 237, 0.10);
        }

        .mini-stat-icon {
            width: 39px;
            height: 39px;
            border-radius: 14px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
            position: relative;
            z-index: 2;
        }

        .mini-stat.orange .mini-stat-icon {
            background: #fef3c7;
            color: #b45309;
        }

        .mini-stat.red .mini-stat-icon {
            background: #fee2e2;
            color: #b91c1c;
        }

        .mini-stat.blue .mini-stat-icon {
            background: #dbeafe;
            color: #1d4ed8;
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
            grid-template-columns: minmax(260px, 1fr) 180px 210px auto auto;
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
            border-color: #16a34a;
            box-shadow: 0 0 0 4px rgba(22, 163, 74, 0.12);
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
            background: #16a34a;
            color: #ffffff;
            box-shadow: 0 8px 18px rgba(22, 163, 74, 0.18);
        }

        .btn-primary:hover {
            background: #15803d;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
            border: 1px solid #e5e7eb;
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
            min-width: 1380px;
            background: #ffffff;
        }

        .data-table th {
            background: #f0fdf4;
            color: #166534;
            padding: 13px;
            text-align: left;
            font-size: 11px;
            border-bottom: 1px solid #d1fae5;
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

        .farmer-profile {
            display: grid;
            grid-template-columns: 42px 1fr;
            gap: 10px;
            align-items: center;
            min-width: 210px;
        }

        .farmer-avatar {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: linear-gradient(135deg, #16a34a, #86efac);
            color: #052e16;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 950;
            font-size: 16px;
        }

        .farmer-name {
            display: block;
            font-weight: 950;
            color: #111827;
            line-height: 1.3;
        }

        .farmer-sub {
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
            color: #047857;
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
            min-width: 300px;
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
            background: #dcfce7;
            color: #166534;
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
            .farmers-page-content {
                padding: 16px;
            }

            .farmers-hero {
                padding: 22px;
                border-radius: 22px;
            }

            .farmers-hero h2 {
                font-size: 25px;
            }

            .farmers-hero p {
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

    <div class="farmers-page-content">

        <section class="farmers-hero">
            <div class="farmers-hero-inner">
                <div>
                    <div class="hero-badge">👨‍🌾 Farmer Management</div>
                    <h2>Manage Farmers</h2>
                    <p>
                        View registered farmers, check verification status, approve new farmer accounts,
                        block inactive accounts, and manage marketplace farmer profiles.
                    </p>
                </div>

                <div class="hero-count-card">
                    <strong><%= totalFarmersCount %></strong>
                    <span>Total Farmers</span>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="mini-stat">
                <div class="mini-stat-icon">👨‍🌾</div>
                <div class="mini-stat-label">Total Farmers</div>
                <div class="mini-stat-value"><%= totalFarmersCount %></div>
            </div>

            <div class="mini-stat blue">
                <div class="mini-stat-icon">✅</div>
                <div class="mini-stat-label">Active Farmers</div>
                <div class="mini-stat-value"><%= activeFarmersCount %></div>
            </div>

            <div class="mini-stat">
                <div class="mini-stat-icon">🛡️</div>
                <div class="mini-stat-label">Verified</div>
                <div class="mini-stat-value"><%= verifiedFarmersCount %></div>
            </div>

            <div class="mini-stat orange">
                <div class="mini-stat-icon">⏳</div>
                <div class="mini-stat-label">Pending</div>
                <div class="mini-stat-value"><%= pendingFarmersCount %></div>
            </div>

            <div class="mini-stat red">
                <div class="mini-stat-icon">🚫</div>
                <div class="mini-stat-label">Blocked / Rejected</div>
                <div class="mini-stat-value"><%= blockedFarmersCount + rejectedFarmersCount %></div>
            </div>
        </section>

        <% if ("approved".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Farmer approved successfully.</div>
            </div>
        <% } else if ("rejected".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Farmer rejected successfully.</div>
            </div>
        <% } else if ("blocked".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Farmer blocked successfully.</div>
            </div>
        <% } else if ("activated".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Farmer activated successfully.</div>
            </div>
        <% } else if ("deleted".equals(success)) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Farmer deleted successfully.</div>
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
                    <span>Find farmers by name, email, phone, district, city, farm name, account status, or verification status.</span>
                </div>
            </div>

            <form class="filter-form" action="<%= farmers_contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="farmers">

                <div class="form-group">
                    <label>Search Farmer</label>
                    <input class="form-control"
                           type="text"
                           name="keyword"
                           value="<%= text(farmers_keyword) %>"
                           placeholder="Name, email, phone, district, city or farm name">
                </div>

                <div class="form-group">
                    <label>Account Status</label>
                    <select class="form-control" name="status">
                        <option value="">All Status</option>
                        <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(farmers_status) ? "selected" : "" %>>ACTIVE</option>
                        <option value="BLOCKED" <%= "BLOCKED".equalsIgnoreCase(farmers_status) ? "selected" : "" %>>BLOCKED</option>
                        <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(farmers_status) ? "selected" : "" %>>INACTIVE</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Verification</label>
                    <select class="form-control" name="verification">
                        <option value="">All Verification</option>
                        <option value="PENDING" <%= "PENDING".equalsIgnoreCase(farmers_verification) ? "selected" : "" %>>PENDING</option>
                        <option value="VERIFIED" <%= "VERIFIED".equalsIgnoreCase(farmers_verification) ? "selected" : "" %>>VERIFIED</option>
                        <option value="REJECTED" <%= "REJECTED".equalsIgnoreCase(farmers_verification) ? "selected" : "" %>>REJECTED</option>
                    </select>
                </div>

                <button type="submit" class="btn btn-primary">
                    🔍 Filter
                </button>

                <a href="<%= farmers_contextPath %>/admin?action=farmers" class="btn btn-light">
                    ↺ Reset
                </a>
            </form>
        </section>

        <section class="table-card">

            <div class="table-header">
                <div>
                    <h3>Farmer List</h3>
                    <span>Showing <%= totalFarmersCount %> farmer records</span>
                </div>
            </div>

            <% if (farmers_list == null || farmers_list.isEmpty()) { %>

                <div class="empty-box">
                    <div class="empty-icon">👨‍🌾</div>
                    <h3>No Farmers Found</h3>
                    <p>No farmer records are available now.</p>
                    <a href="<%= farmers_contextPath %>/admin?action=farmers" class="btn btn-primary">
                        Show All Farmers
                    </a>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Farmer</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Farm Name</th>
                                <th>District</th>
                                <th>City</th>
                                <th>Account</th>
                                <th>Verification</th>
                                <th>Products</th>
                                <th>Orders</th>
                                <th>Income</th>
                                <th>Registered Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < farmers_list.size(); i++) {
                                    Object farmer = farmers_list.get(i);

                                    Object farmerIdObj = getAnyValue(farmer, new String[]{
                                            "farmerId", "farmer_id", "id"
                                    });

                                    Object userIdObj = getAnyValue(farmer, new String[]{
                                            "userId", "user_id"
                                    });

                                    String farmerId = farmerIdObj == null ? "" : farmerIdObj.toString();
                                    String userId = userIdObj == null ? "" : userIdObj.toString();

                                    String farmerFullName = text(getAnyValue(farmer, new String[]{
                                            "fullName", "full_name", "name", "farmerName", "farmer_name"
                                    }));

                                    if (farmerFullName.trim().isEmpty()) {
                                        farmerFullName = "Farmer";
                                    }

                                    String farmerInitial = "F";

                                    if (!farmerFullName.trim().isEmpty()) {
                                        farmerInitial = farmerFullName.trim().substring(0, 1).toUpperCase();
                                    }

                                    String email = text(getAnyValue(farmer, new String[]{
                                            "email", "emailAddress", "email_address"
                                    }));

                                    String phone = text(getAnyValue(farmer, new String[]{
                                            "phone", "phoneNumber", "phone_number", "contactNo", "contact_no"
                                    }));

                                    String farmName = text(getAnyValue(farmer, new String[]{
                                            "farmName", "farm_name"
                                    }));

                                    String district = text(getAnyValue(farmer, new String[]{
                                            "district"
                                    }));

                                    String city = text(getAnyValue(farmer, new String[]{
                                            "city"
                                    }));

                                    Object accountStatusObj = getAnyValue(farmer, new String[]{
                                            "status", "accountStatus", "account_status"
                                    });

                                    String accountStatus = accountStatusObj == null ? "" : accountStatusObj.toString();

                                    if (accountStatus.trim().isEmpty()) {
                                        accountStatus = "ACTIVE";
                                    }

                                    Object verificationStatusObj = getAnyValue(farmer, new String[]{
                                            "verificationStatus", "verification_status"
                                    });

                                    String verificationStatus = verificationStatusObj == null ? "" : verificationStatusObj.toString();

                                    if (verificationStatus.trim().isEmpty()) {
                                        verificationStatus = "PENDING";
                                    }

                                    String totalProducts = text(getAnyValue(farmer, new String[]{
                                            "totalProducts", "total_products"
                                    }));

                                    if (totalProducts.trim().isEmpty()) {
                                        totalProducts = "0";
                                    }

                                    String totalOrders = text(getAnyValue(farmer, new String[]{
                                            "totalOrders", "total_orders"
                                    }));

                                    if (totalOrders.trim().isEmpty()) {
                                        totalOrders = "0";
                                    }

                                    Object totalIncomeObj = getAnyValue(farmer, new String[]{
                                            "totalIncome", "total_income"
                                    });

                                    String createdAt = text(getAnyValue(farmer, new String[]{
                                            "createdAt", "created_at", "registeredDate", "registered_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <div class="farmer-profile">
                                        <div class="farmer-avatar"><%= text(farmerInitial) %></div>

                                        <div>
                                            <span class="farmer-name"><%= farmerFullName %></span>

                                            <% if (!userId.trim().isEmpty()) { %>
                                                <span class="farmer-sub">User ID: <%= text(userId) %></span>
                                            <% } else { %>
                                                <span class="farmer-sub">Farmer ID: <%= text(farmerId) %></span>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>

                                <td><%= email.trim().isEmpty() ? "<span class='text-muted'>-</span>" : email %></td>
                                <td><%= phone.trim().isEmpty() ? "<span class='text-muted'>-</span>" : phone %></td>
                                <td><%= farmName.trim().isEmpty() ? "<span class='text-muted'>-</span>" : farmName %></td>
                                <td><%= district.trim().isEmpty() ? "<span class='text-muted'>-</span>" : district %></td>
                                <td><%= city.trim().isEmpty() ? "<span class='text-muted'>-</span>" : city %></td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(accountStatus) %>">
                                        <%= text(accountStatus) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(verificationStatus) %>">
                                        <%= text(verificationStatus) %>
                                    </span>
                                </td>

                                <td><strong><%= totalProducts %></strong></td>
                                <td><strong><%= totalOrders %></strong></td>
                                <td class="money-text">Rs. <%= money(totalIncomeObj) %></td>
                                <td><%= createdAt.trim().isEmpty() ? "<span class='text-muted'>-</span>" : createdAt %></td>

                                <td>
                                    <div class="actions">

                                        <% if (!"VERIFIED".equalsIgnoreCase(verificationStatus)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= farmers_contextPath %>/admin?action=approveFarmer&id=<%= text(farmerId) %>&amp;farmerId=<%= text(farmerId) %>"
                                               onclick="return confirm('Are you sure you want to approve this farmer?');">
                                                Approve
                                            </a>
                                        <% } %>

                                        <% if (!"REJECTED".equalsIgnoreCase(verificationStatus)) { %>
                                            <a class="btn btn-danger btn-sm"
                                               href="<%= farmers_contextPath %>/admin?action=rejectFarmer&id=<%= text(farmerId) %>&amp;farmerId=<%= text(farmerId) %>"
                                               onclick="return confirm('Are you sure you want to reject this farmer?');">
                                                Reject
                                            </a>
                                        <% } %>

                                        <% if ("BLOCKED".equalsIgnoreCase(accountStatus)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= farmers_contextPath %>/admin?action=activateFarmer&id=<%= text(farmerId) %>&amp;farmerId=<%= text(farmerId) %>"
                                               onclick="return confirm('Are you sure you want to activate this farmer?');">
                                                Activate
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= farmers_contextPath %>/admin?action=blockFarmer&id=<%= text(farmerId) %>&amp;farmerId=<%= text(farmerId) %>"
                                               onclick="return confirm('Are you sure you want to block this farmer?');">
                                                Block
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= farmers_contextPath %>/admin?action=deleteFarmer&id=<%= text(farmerId) %>&amp;farmerId=<%= text(farmerId) %>"
                                           onclick="return confirm('Are you sure you want to delete this farmer?');">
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