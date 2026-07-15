<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>
<%@page import="java.net.URLEncoder"%>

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

    private String url(Object value) {
        if (value == null) {
            return "";
        }

        try {
            return URLEncoder.encode(value.toString(), "UTF-8");
        } catch (Exception e) {
            return "";
        }
    }

    private boolean blank(Object value) {
        return value == null || value.toString().trim().length() == 0;
    }

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("ACTIVE".equals(s) || "APPROVED".equals(s) || "VERIFIED".equals(s) || "AVAILABLE".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s) || "WAITING".equals(s) || "BUSY".equals(s)) {
            return "badge-warning";
        }

        if ("BLOCKED".equals(s) || "SUSPENDED".equals(s) || "INACTIVE".equals(s) || "REJECTED".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }

    private String officerBadgeClass(String officerType) {
        if (officerType == null) {
            return "badge-info";
        }

        String s = officerType.trim().toUpperCase();

        if (s.contains("AGRI")) {
            return "badge-success";
        }

        if (s.contains("DELIVERY")) {
            return "badge-info";
        }

        return "badge-secondary";
    }

    private String readable(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "-";
        }

        return value.trim().replace("_", " ");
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

    List officersList = new ArrayList();

    Object officersObj = request.getAttribute("officers");

    if (officersObj == null) {
        officersObj = request.getAttribute("officerList");
    }

    if (officersObj != null && officersObj instanceof List) {
        officersList.addAll((List) officersObj);
    } else {
        Object agriOfficersObj = request.getAttribute("agriOfficers");
        Object deliveryOfficersObj = request.getAttribute("deliveryOfficers");

        if (agriOfficersObj != null && agriOfficersObj instanceof List) {
            officersList.addAll((List) agriOfficersObj);
        }

        if (deliveryOfficersObj != null && deliveryOfficersObj instanceof List) {
            officersList.addAll((List) deliveryOfficersObj);
        }
    }

    String keyword = request.getParameter("keyword");

    if (keyword == null || keyword.trim().isEmpty()) {
        keyword = request.getParameter("search");
    }

    String statusFilter = request.getParameter("status");
    String officerTypeFilter = request.getParameter("officerType");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (officerTypeFilter == null) {
        officerTypeFilter = "";
    }

    int agriOfficerCount = 0;
    int deliveryOfficerCount = 0;
    int activeCount = 0;
    int blockedCount = 0;
    int availableCount = 0;
    int busyCount = 0;

    for (int x = 0; x < officersList.size(); x++) {
        Object officerObj = officersList.get(x);

        String type = text(getAnyValue(officerObj, new String[]{
                "officerType", "officer_type", "role", "roleName", "role_name", "type"
        }));

        if (type.toUpperCase().contains("AGRI")) {
            agriOfficerCount++;
        } else if (type.toUpperCase().contains("DELIVERY")) {
            deliveryOfficerCount++;
        }

        String status = text(getAnyValue(officerObj, new String[]{
                "status", "accountStatus", "account_status"
        }));

        if ("BLOCKED".equalsIgnoreCase(status) || "INACTIVE".equalsIgnoreCase(status)) {
            blockedCount++;
        } else {
            activeCount++;
        }

        String availability = text(getAnyValue(officerObj, new String[]{
                "availabilityStatus", "availability_status"
        }));

        if ("AVAILABLE".equalsIgnoreCase(availability)) {
            availableCount++;
        } else if ("BUSY".equalsIgnoreCase(availability)) {
            busyCount++;
        }
    }

    request.setAttribute("pageTitle", "Manage Officers");
    request.setAttribute("pageSubtitle", "Manage agri officers and delivery officers");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Officers - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(124, 58, 237, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.10), transparent 26%),
                #f5f7fb;
            color: #111827;
        }

        .officers-page-content {
            padding: 24px;
        }

        .officers-hero {
            background:
                radial-gradient(circle at 92% 12%, rgba(255, 255, 255, 0.18), transparent 18%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.98), rgba(124, 58, 237, 0.92));
            color: #ffffff;
            border-radius: 26px;
            padding: 28px;
            margin-bottom: 20px;
            box-shadow: 0 18px 38px rgba(124, 58, 237, 0.20);
            position: relative;
            overflow: hidden;
        }

        .officers-hero::after {
            content: "";
            position: absolute;
            right: -85px;
            top: -85px;
            width: 230px;
            height: 230px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.13);
        }

        .officers-hero-inner {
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

        .officers-hero h2 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
            font-weight: 950;
        }

        .officers-hero p {
            margin: 8px 0 0;
            color: #ede9fe;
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
            color: #ede9fe;
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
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
            background: rgba(124, 58, 237, 0.10);
        }

        .mini-stat.green::after {
            background: rgba(34, 197, 94, 0.10);
        }

        .mini-stat.blue::after {
            background: rgba(37, 99, 235, 0.10);
        }

        .mini-stat.orange::after {
            background: rgba(245, 158, 11, 0.12);
        }

        .mini-stat.red::after {
            background: rgba(220, 38, 38, 0.10);
        }

        .mini-stat-icon {
            width: 39px;
            height: 39px;
            border-radius: 14px;
            background: #ede9fe;
            color: #6d28d9;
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

        .mini-stat.blue .mini-stat-icon {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .mini-stat.orange .mini-stat-icon {
            background: #fef3c7;
            color: #b45309;
        }

        .mini-stat.red .mini-stat-icon {
            background: #fee2e2;
            color: #b91c1c;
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

        .alert-danger {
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

        .header-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .filter-form {
            display: grid;
            grid-template-columns: minmax(260px, 1fr) 220px 180px auto auto;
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
            border-color: #7c3aed;
            box-shadow: 0 0 0 4px rgba(124, 58, 237, 0.12);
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
            background: #7c3aed;
            color: #ffffff;
            box-shadow: 0 8px 18px rgba(124, 58, 237, 0.18);
        }

        .btn-primary:hover {
            background: #6d28d9;
        }

        .btn-green {
            background: #16a34a;
            color: #ffffff;
            box-shadow: 0 8px 18px rgba(22, 163, 74, 0.16);
        }

        .btn-green:hover {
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
            min-width: 1280px;
            background: #ffffff;
        }

        .data-table th {
            background: #f5f3ff;
            color: #5b21b6;
            padding: 13px;
            text-align: left;
            font-size: 11px;
            border-bottom: 1px solid #ddd6fe;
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

        .officer-profile {
            display: grid;
            grid-template-columns: 42px 1fr;
            gap: 10px;
            align-items: center;
            min-width: 220px;
        }

        .officer-avatar {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: linear-gradient(135deg, #7c3aed, #c4b5fd);
            color: #2e1065;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 950;
            font-size: 16px;
        }

        .officer-name {
            display: block;
            font-weight: 950;
            color: #111827;
            line-height: 1.3;
        }

        .officer-sub {
            display: block;
            color: #6b7280;
            font-size: 11px;
            margin-top: 3px;
            line-height: 1.4;
            font-weight: 700;
        }

        .text-muted {
            color: #6b7280;
            font-weight: 700;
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

        .badge-info {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-secondary {
            background: #e5e7eb;
            color: #374151;
        }

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
            min-width: 260px;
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
            background: #ede9fe;
            color: #6d28d9;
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

        @media(max-width: 1300px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media(max-width: 768px) {
            .officers-page-content {
                padding: 16px;
            }

            .officers-hero {
                padding: 22px;
                border-radius: 22px;
            }

            .officers-hero h2 {
                font-size: 25px;
            }

            .officers-hero p {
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

<div class="main admin-main-content">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="officers-page-content">

        <section class="officers-hero">
            <div class="officers-hero-inner">
                <div>
                    <div class="hero-badge">🧑‍💼 Officer Management</div>
                    <h2>Manage Officers</h2>
                    <p>
                        Manage agri officers and delivery officers, check availability,
                        activate or block officer accounts, and monitor assigned service roles.
                    </p>
                </div>

                <div class="hero-count-card">
                    <strong><%= officersList.size() %></strong>
                    <span>Total Officers</span>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="mini-stat">
                <div class="mini-stat-icon">🧑‍💼</div>
                <div class="mini-stat-label">Total Officers</div>
                <div class="mini-stat-value"><%= officersList.size() %></div>
            </div>

            <div class="mini-stat green">
                <div class="mini-stat-icon">🌾</div>
                <div class="mini-stat-label">Agri Officers</div>
                <div class="mini-stat-value"><%= agriOfficerCount %></div>
            </div>

            <div class="mini-stat blue">
                <div class="mini-stat-icon">🚚</div>
                <div class="mini-stat-label">Delivery Officers</div>
                <div class="mini-stat-value"><%= deliveryOfficerCount %></div>
            </div>

            <div class="mini-stat green">
                <div class="mini-stat-icon">✅</div>
                <div class="mini-stat-label">Active Officers</div>
                <div class="mini-stat-value"><%= activeCount %></div>
            </div>

            <div class="mini-stat red">
                <div class="mini-stat-icon">🚫</div>
                <div class="mini-stat-label">Blocked / Inactive</div>
                <div class="mini-stat-value"><%= blockedCount %></div>
            </div>

            <div class="mini-stat orange">
                <div class="mini-stat-icon">⏳</div>
                <div class="mini-stat-label">Busy Officers</div>
                <div class="mini-stat-value"><%= busyCount %></div>
            </div>
        </section>

        <% if (success != null && !success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div>Officer action completed successfully.</div>
            </div>
        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <div class="alert-icon">⚠️</div>
                <div>Officer action failed. Please try again.</div>
            </div>
        <% } %>

        <section class="filter-card">
            <div class="filter-header">
                <div>
                    <h3>Search & Filter</h3>
                    <span>Search by name, email, phone, district, vehicle number, work area, availability, officer type, or account status.</span>
                </div>
            </div>

            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="officers">

                <div class="form-group">
                    <label>Search Officer</label>
                    <input class="form-control"
                           type="text"
                           name="keyword"
                           value="<%= text(keyword) %>"
                           placeholder="Name, email, phone, district, vehicle no, or availability">
                </div>

                <div class="form-group">
                    <label>Officer Type</label>
                    <select class="form-control" name="officerType">
                        <option value="">All Officer Types</option>
                        <option value="AGRI_OFFICER" <%= "AGRI_OFFICER".equalsIgnoreCase(officerTypeFilter) ? "selected" : "" %>>
                            Agri Officer
                        </option>
                        <option value="DELIVERY_OFFICER" <%= "DELIVERY_OFFICER".equalsIgnoreCase(officerTypeFilter) ? "selected" : "" %>>
                            Delivery Officer
                        </option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Status</label>
                    <select class="form-control" name="status">
                        <option value="">All Status</option>
                        <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                            Active
                        </option>
                        <option value="BLOCKED" <%= "BLOCKED".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>
                            Blocked
                        </option>
                    </select>
                </div>

                <button type="submit" class="btn btn-primary">
                    🔍 Search
                </button>

                <a href="<%= contextPath %>/admin?action=officers" class="btn btn-light">
                    ↺ Reset
                </a>
            </form>
        </section>

        <section class="table-card">

            <div class="table-header">
                <div>
                    <h3>Officer List</h3>
                    <span>Showing <%= officersList.size() %> officer records</span>
                </div>

                <div class="header-actions">
                    <a href="<%= contextPath %>/admin?action=addAgriOfficer" class="btn btn-green">
                        🌾 Add Agri Officer
                    </a>

                    <a href="<%= contextPath %>/admin?action=addDeliveryOfficer" class="btn btn-primary">
                        🚚 Add Delivery Officer
                    </a>
                </div>
            </div>

            <% if (officersList == null || officersList.isEmpty()) { %>

                <div class="empty-box">
                    <div class="empty-icon">🧑‍💼</div>
                    <h3>No Officers Found</h3>
                    <p>No agri officer or delivery officer records are available now.</p>
                    <a href="<%= contextPath %>/admin?action=officers" class="btn btn-primary">
                        Show All Officers
                    </a>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Officer</th>
                                <th>Officer Type</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>District</th>
                                <th>Vehicle / Area</th>
                                <th>Availability</th>
                                <th>Status</th>
                                <th>Registered Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < officersList.size(); i++) {
                                    Object officer = officersList.get(i);

                                    Object officerIdObj = getAnyValue(officer, new String[]{
                                            "officerId", "officer_id", "agriOfficerId", "agri_officer_id",
                                            "deliveryOfficerId", "delivery_officer_id", "id"
                                    });

                                    Object userIdObj = getAnyValue(officer, new String[]{
                                            "userId", "user_id"
                                    });

                                    String officerId = officerIdObj == null ? "" : officerIdObj.toString();
                                    String userId = userIdObj == null ? "" : userIdObj.toString();

                                    String fullName = text(getAnyValue(officer, new String[]{
                                            "fullName", "full_name", "name", "officerName", "officer_name"
                                    }));

                                    if (fullName.trim().isEmpty()) {
                                        fullName = "Officer";
                                    }

                                    String officerInitial = "O";

                                    if (!fullName.trim().isEmpty()) {
                                        officerInitial = fullName.trim().substring(0, 1).toUpperCase();
                                    }

                                    String username = text(getAnyValue(officer, new String[]{
                                            "username", "userName"
                                    }));

                                    String officerType = text(getAnyValue(officer, new String[]{
                                            "officerType", "officer_type", "role", "roleName", "role_name", "type"
                                    }));

                                    if (officerType.trim().isEmpty()) {
                                        String agriId = text(getAnyValue(officer, new String[]{
                                                "agriOfficerId", "agri_officer_id"
                                        }));

                                        String deliveryId = text(getAnyValue(officer, new String[]{
                                                "deliveryOfficerId", "delivery_officer_id"
                                        }));

                                        if (!agriId.trim().isEmpty()) {
                                            officerType = "AGRI_OFFICER";
                                        } else if (!deliveryId.trim().isEmpty()) {
                                            officerType = "DELIVERY_OFFICER";
                                        } else {
                                            officerType = "OFFICER";
                                        }
                                    }

                                    String email = text(getAnyValue(officer, new String[]{
                                            "email", "emailAddress", "email_address"
                                    }));

                                    String phone = text(getAnyValue(officer, new String[]{
                                            "phone", "phoneNumber", "phone_number", "contactNo", "contact_no"
                                    }));

                                    String district = text(getAnyValue(officer, new String[]{
                                            "district", "assignedDistrict", "assigned_district", "city"
                                    }));

                                    String vehicleOrArea = text(getAnyValue(officer, new String[]{
                                            "vehicleNo", "vehicle_no", "addressLine", "address_line",
                                            "area", "assignedArea", "assigned_area", "workArea", "work_area"
                                    }));

                                    String availability = text(getAnyValue(officer, new String[]{
                                            "availabilityStatus", "availability_status"
                                    }));

                                    if (availability.trim().isEmpty()) {
                                        if ("DELIVERY_OFFICER".equalsIgnoreCase(officerType)) {
                                            availability = "-";
                                        } else {
                                            availability = "N/A";
                                        }
                                    }

                                    String status = text(getAnyValue(officer, new String[]{
                                            "status", "accountStatus", "account_status"
                                    }));

                                    if (status.trim().isEmpty()) {
                                        status = "ACTIVE";
                                    }

                                    String createdAt = text(getAnyValue(officer, new String[]{
                                            "createdAt", "created_at", "registeredDate", "registered_date"
                                    }));

                                    String viewUrl = contextPath + "/admin?action=viewOfficer"
                                            + "&officerId=" + url(officerId)
                                            + "&userId=" + url(userId)
                                            + "&officerType=" + url(officerType);

                                    String activateUrl = contextPath + "/admin?action=activateOfficer"
                                            + "&officerId=" + url(officerId)
                                            + "&userId=" + url(userId)
                                            + "&officerType=" + url(officerType);

                                    String blockUrl = contextPath + "/admin?action=blockOfficer"
                                            + "&officerId=" + url(officerId)
                                            + "&userId=" + url(userId)
                                            + "&officerType=" + url(officerType);

                                    String deleteUrl = contextPath + "/admin?action=deleteOfficer"
                                            + "&officerId=" + url(officerId)
                                            + "&userId=" + url(userId)
                                            + "&officerType=" + url(officerType);
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <div class="officer-profile">
                                        <div class="officer-avatar"><%= text(officerInitial) %></div>

                                        <div>
                                            <span class="officer-name"><%= fullName %></span>

                                            <% if (!username.trim().isEmpty()) { %>
                                                <span class="officer-sub">@<%= username %></span>
                                            <% } %>

                                            <% if (!officerId.trim().isEmpty()) { %>
                                                <span class="officer-sub">Officer ID: <%= text(officerId) %></span>
                                            <% } %>

                                            <% if (!userId.trim().isEmpty()) { %>
                                                <span class="officer-sub">User ID: <%= text(userId) %></span>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>

                                <td>
                                    <span class="badge <%= officerBadgeClass(officerType) %>">
                                        <%= readable(officerType) %>
                                    </span>
                                </td>

                                <td><%= email.trim().isEmpty() ? "<span class='text-muted'>-</span>" : email %></td>

                                <td><%= phone.trim().isEmpty() ? "<span class='text-muted'>-</span>" : phone %></td>

                                <td><%= district.trim().isEmpty() ? "<span class='text-muted'>-</span>" : district %></td>

                                <td><%= vehicleOrArea.trim().isEmpty() ? "<span class='text-muted'>-</span>" : vehicleOrArea %></td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(availability) %>">
                                        <%= readable(availability) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(status) %>">
                                        <%= readable(status) %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "<span class='text-muted'>-</span>" : createdAt %></td>

                                <td>
                                    <div class="actions">
                                        <a class="btn btn-info btn-sm" href="<%= viewUrl %>">
                                            View
                                        </a>

                                        <% if ("BLOCKED".equalsIgnoreCase(status) || "INACTIVE".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= activateUrl %>"
                                               onclick="return confirm('Are you sure you want to activate this officer?');">
                                                Activate
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-warning btn-sm"
                                               href="<%= blockUrl %>"
                                               onclick="return confirm('Are you sure you want to block this officer?');">
                                                Block
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= deleteUrl %>"
                                           onclick="return confirm('Are you sure you want to delete this officer?');">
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