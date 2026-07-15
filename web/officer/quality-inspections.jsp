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

        if ("PASSED".equals(status)
                || "APPROVED".equals(status)
                || "ACTIVE".equals(status)
                || "GOOD".equals(status)
                || "A".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)
                || "UNDER_REVIEW".equals(status)
                || "B".equals(status)
                || "C".equals(status)) {
            return "badge-orange";
        }

        if ("FAILED".equals(status)
                || "REJECTED".equals(status)
                || "BAD".equals(status)
                || "D".equals(status)) {
            return "badge-red";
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

    private boolean matchesKeyword(Map<String, Object> inspection, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(inspection, "product_name") + " "
                + getString(inspection, "farmer_name") + " "
                + getString(inspection, "officer_name") + " "
                + getString(inspection, "inspection_result") + " "
                + getString(inspection, "quality_grade") + " "
                + getString(inspection, "notes") + " "
                + getString(inspection, "recommended_action");

        return containsIgnoreCase(data, keyword);
    }

    private boolean matchesResult(String value, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        if (value == null) {
            return false;
        }

        return value.trim().equalsIgnoreCase(filter.trim());
    }

    private int percent(int value, int max) {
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

    if (!"AGRI_OFFICER".equalsIgnoreCase(role)
            && !"OFFICER".equalsIgnoreCase(role)
            && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    List<Map<String, Object>> inspectionList =
            (List<Map<String, Object>>) request.getAttribute("inspectionList");

    if (inspectionList == null) {
        response.sendRedirect(contextPath + "/officer?action=qualityInspections");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    String keyword = request.getParameter("keyword");
    String resultFilter = request.getParameter("result");

    if (keyword == null) {
        keyword = "";
    }

    if (resultFilter == null) {
        resultFilter = "";
    }

    List<Map<String, Object>> filteredInspectionList = new ArrayList<Map<String, Object>>();

    int passedCount = 0;
    int failedCount = 0;
    int pendingCount = 0;
    int rejectedCount = 0;
    int gradeACount = 0;
    int gradeBCount = 0;

    for (Map<String, Object> inspection : inspectionList) {
        String result = getString(inspection, "inspection_result");
        String grade = getString(inspection, "quality_grade");

        if ("PASSED".equalsIgnoreCase(result)) {
            passedCount++;
        } else if ("FAILED".equalsIgnoreCase(result)) {
            failedCount++;
        } else if ("REJECTED".equalsIgnoreCase(result)) {
            rejectedCount++;
        } else {
            pendingCount++;
        }

        if ("A".equalsIgnoreCase(grade) || "GRADE A".equalsIgnoreCase(grade)) {
            gradeACount++;
        } else if ("B".equalsIgnoreCase(grade) || "GRADE B".equalsIgnoreCase(grade)) {
            gradeBCount++;
        }

        if (matchesKeyword(inspection, keyword)
                && matchesResult(result, resultFilter)) {
            filteredInspectionList.add(inspection);
        }
    }

    int passRate = percent(passedCount, inspectionList.size());

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quality Inspections - AgriLink LK Officer</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(37, 99, 235, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.12), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .officer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background:
                linear-gradient(135deg, rgba(15, 23, 42, 0.96), rgba(6, 95, 70, 0.92));
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(15, 23, 42, 0.22);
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

        .btn-orange {
            background: #f97316;
            color: white;
        }

        .btn-orange:hover {
            background: #ea580c;
        }

        .btn-red {
            background: #dc2626;
            color: white;
        }

        .btn-red:hover {
            background: #b91c1c;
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

        .stat-icon.blue {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .stat-icon.orange {
            background: #ffedd5;
            color: #c2410c;
        }

        .stat-icon.red {
            background: #fee2e2;
            color: #b91c1c;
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

        .content-grid {
            display: grid;
            grid-template-columns: 0.75fr 1.25fr;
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

        .filter-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 20px;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 2fr 1fr auto auto;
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
        select,
        textarea {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 12px 13px;
            outline: none;
            font-size: 14px;
            background: white;
            color: #111827;
            transition: 0.2s ease;
            font-family: Arial, Helvetica, sans-serif;
        }

        textarea {
            min-height: 88px;
            resize: vertical;
        }

        input:focus,
        select:focus,
        textarea:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .summary-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 18px;
        }

        .summary-title {
            color: #166534;
            font-size: 15px;
            font-weight: 950;
            margin-bottom: 12px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 11px 0;
            border-bottom: 1px solid #bbf7d0;
            font-size: 14px;
        }

        .summary-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .summary-row span:first-child {
            color: #4b5563;
            font-weight: 900;
        }

        .summary-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
        }

        .progress-box {
            margin-bottom: 18px;
        }

        .progress-label {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            color: #374151;
            font-size: 13px;
            font-weight: 900;
            margin-bottom: 8px;
        }

        .progress {
            height: 12px;
            border-radius: 999px;
            background: #f3f4f6;
            overflow: hidden;
        }

        .progress-fill {
            height: 100%;
            border-radius: 999px;
            background: #22c55e;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 1100px;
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

        .main-text {
            color: #111827;
            font-weight: 950;
            font-size: 15px;
        }

        .small-text {
            color: #6b7280;
            font-size: 12px;
            line-height: 1.6;
        }

        .amount {
            color: #047857;
            font-weight: 950;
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

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        details {
            margin-top: 10px;
        }

        summary {
            cursor: pointer;
            color: #2563eb;
            font-weight: 950;
            font-size: 13px;
        }

        .edit-box {
            margin-top: 14px;
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 18px;
            padding: 16px;
            width: 420px;
            max-width: 100%;
        }

        .edit-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
            margin-bottom: 12px;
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
            .officer-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .officer-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .stats-grid,
            .filter-form,
            .edit-grid {
                grid-template-columns: 1fr;
            }

            .filter-form .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/officer-officer-sidebar.jsp" />

<div class="officer-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">✅ Quality Control</div>
                    <h1>Quality Inspections</h1>
                    <p>
                        Welcome, <%= fullName %>. Review product inspection records,
                        update inspection results, and monitor quality approval status.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=addInspection">
                        ➕ Add Inspection
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=products">
                        🥬 Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=dashboard">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-icon blue">✅</div>
                <div class="stat-title">Total Inspections</div>
                <div class="stat-value"><%= inspectionList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🟢</div>
                <div class="stat-title">Passed</div>
                <div class="stat-value"><%= passedCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">🔴</div>
                <div class="stat-title">Failed</div>
                <div class="stat-value"><%= failedCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon orange">⏳</div>
                <div class="stat-title">Pending</div>
                <div class="stat-value"><%= pendingCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">🚫</div>
                <div class="stat-title">Rejected</div>
                <div class="stat-value"><%= rejectedCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🏆</div>
                <div class="stat-title">Pass Rate</div>
                <div class="stat-value"><%= passRate %>%</div>
            </div>

        </section>

        <div class="content-grid">

            <aside>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Inspection Summary</h2>
                            <p class="panel-subtitle">
                                Quality performance overview.
                            </p>
                        </div>
                    </div>

                    <div class="progress-box">
                        <div class="progress-label">
                            <span>Pass Rate</span>
                            <span><%= passRate %>%</span>
                        </div>

                        <div class="progress">
                            <div class="progress-fill" style="width:<%= passRate %>%;"></div>
                        </div>
                    </div>

                    <div class="summary-box">
                        <div class="summary-title">Grade Summary</div>

                        <div class="summary-row">
                            <span>Grade A</span>
                            <span><%= gradeACount %></span>
                        </div>

                        <div class="summary-row">
                            <span>Grade B</span>
                            <span><%= gradeBCount %></span>
                        </div>

                        <div class="summary-row">
                            <span>Passed</span>
                            <span><%= passedCount %></span>
                        </div>

                        <div class="summary-row">
                            <span>Failed</span>
                            <span><%= failedCount %></span>
                        </div>

                        <div class="summary-row">
                            <span>Pending</span>
                            <span><%= pendingCount %></span>
                        </div>
                    </div>
                </section>

            </aside>

            <main>

                <section class="panel">

                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Inspection Records</h2>
                            <p class="panel-subtitle">
                                Search, filter, and update quality inspection records.
                            </p>
                        </div>

                        <div class="count-pill">
                            🔎 Showing <%= filteredInspectionList.size() %> of <%= inspectionList.size() %>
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
                        <form class="filter-form" action="<%= contextPath %>/officer" method="get">
                            <input type="hidden" name="action" value="qualityInspections">

                            <div>
                                <label>Search</label>
                                <input type="text"
                                       name="keyword"
                                       value="<%= safe(keyword) %>"
                                       placeholder="Search product, farmer, grade, notes...">
                            </div>

                            <div>
                                <label>Result</label>
                                <select name="result">
                                    <option value="">All Results</option>
                                    <option value="PENDING" <%= "PENDING".equalsIgnoreCase(resultFilter) ? "selected" : "" %>>
                                        PENDING
                                    </option>
                                    <option value="PASSED" <%= "PASSED".equalsIgnoreCase(resultFilter) ? "selected" : "" %>>
                                        PASSED
                                    </option>
                                    <option value="FAILED" <%= "FAILED".equalsIgnoreCase(resultFilter) ? "selected" : "" %>>
                                        FAILED
                                    </option>
                                    <option value="REJECTED" <%= "REJECTED".equalsIgnoreCase(resultFilter) ? "selected" : "" %>>
                                        REJECTED
                                    </option>
                                </select>
                            </div>

                            <button type="submit" class="btn btn-primary">
                                Search
                            </button>

                            <a href="<%= contextPath %>/officer?action=qualityInspections" class="btn btn-gray">
                                Reset
                            </a>
                        </form>
                    </div>

                    <div class="table-wrap">
                        <table>
                            <thead>
                            <tr>
                                <th>Inspection</th>
                                <th>Product</th>
                                <th>Farmer</th>
                                <th>Product Info</th>
                                <th>Result</th>
                                <th>Grade</th>
                                <th>Notes</th>
                                <th>Officer</th>
                                <th>Date</th>
                                <th>Action</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (filteredInspectionList.isEmpty()) { %>

                                <tr>
                                    <td colspan="10">
                                        <div class="empty-state">
                                            <div class="empty-icon">✅</div>
                                            <div class="empty-title">No Inspection Records Found</div>
                                            <div class="empty-text">
                                                Quality inspection records will appear here after adding inspections.
                                            </div>
                                        </div>
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> inspection : filteredInspectionList) {
                                        int inspectionId = getInt(inspection, "inspection_id");
                                        int productId = getInt(inspection, "product_id");

                                        String productName = getString(inspection, "product_name");
                                        String farmerName = getString(inspection, "farmer_name");
                                        String unitType = getString(inspection, "unit_type");
                                        String result = getString(inspection, "inspection_result");
                                        String grade = getString(inspection, "quality_grade");
                                        String notes = getString(inspection, "notes");
                                        String recommendedAction = getString(inspection, "recommended_action");
                                        String officerName = getString(inspection, "officer_name");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                #<%= inspectionId %>
                                            </div>
                                            <div class="small-text">
                                                Product ID: #<%= productId %>
                                            </div>
                                        </td>

                                        <td>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "Product" : safe(productName) %>
                                            </div>
                                        </td>

                                        <td>
                                            <%= farmerName.trim().isEmpty() ? "-" : safe(farmerName) %>
                                        </td>

                                        <td>
                                            <div class="small-text">
                                                Price:
                                                <strong>Rs. <%= money(inspection.get("price")) %></strong>
                                                <br>
                                                Quantity:
                                                <strong><%= getInt(inspection, "quantity") %> <%= safe(unitType) %></strong>
                                            </div>
                                        </td>

                                        <td>
                                            <span class="badge <%= badgeClass(result) %>">
                                                <%= statusText(result) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="badge <%= badgeClass(grade) %>">
                                                <%= grade.trim().isEmpty() ? "NO GRADE" : safe(grade.toUpperCase()) %>
                                            </span>
                                        </td>

                                        <td>
                                            <div class="small-text">
                                                <strong>Notes:</strong>
                                                <%= notes.trim().isEmpty() ? "-" : safe(notes) %>
                                                <br>
                                                <strong>Action:</strong>
                                                <%= recommendedAction.trim().isEmpty() ? "-" : safe(recommendedAction) %>
                                            </div>
                                        </td>

                                        <td>
                                            <%= officerName.trim().isEmpty() ? "-" : safe(officerName) %>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= safe(dateText(inspection.get("created_at"))) %>
                                            </span>
                                        </td>

                                        <td>
                                            <div class="actions">
                                                <a class="btn btn-blue"
                                                   href="<%= contextPath %>/officer?action=productDetails&productId=<%= productId %>">
                                                    Product
                                                </a>

                                                <details>
                                                    <summary>Edit</summary>

                                                    <div class="edit-box">
                                                        <form action="<%= contextPath %>/officer" method="post">
                                                            <input type="hidden" name="action" value="updateInspection">
                                                            <input type="hidden" name="inspectionId" value="<%= inspectionId %>">

                                                            <div class="edit-grid">
                                                                <div>
                                                                    <label>Result</label>
                                                                    <select name="inspectionResult" required>
                                                                        <option value="PENDING" <%= "PENDING".equalsIgnoreCase(result) ? "selected" : "" %>>
                                                                            PENDING
                                                                        </option>
                                                                        <option value="PASSED" <%= "PASSED".equalsIgnoreCase(result) ? "selected" : "" %>>
                                                                            PASSED
                                                                        </option>
                                                                        <option value="FAILED" <%= "FAILED".equalsIgnoreCase(result) ? "selected" : "" %>>
                                                                            FAILED
                                                                        </option>
                                                                        <option value="REJECTED" <%= "REJECTED".equalsIgnoreCase(result) ? "selected" : "" %>>
                                                                            REJECTED
                                                                        </option>
                                                                    </select>
                                                                </div>

                                                                <div>
                                                                    <label>Grade</label>
                                                                    <select name="qualityGrade">
                                                                        <option value="">No Grade</option>
                                                                        <option value="A" <%= "A".equalsIgnoreCase(grade) ? "selected" : "" %>>A</option>
                                                                        <option value="B" <%= "B".equalsIgnoreCase(grade) ? "selected" : "" %>>B</option>
                                                                        <option value="C" <%= "C".equalsIgnoreCase(grade) ? "selected" : "" %>>C</option>
                                                                        <option value="D" <%= "D".equalsIgnoreCase(grade) ? "selected" : "" %>>D</option>
                                                                    </select>
                                                                </div>
                                                            </div>

                                                            <div>
                                                                <label>Notes</label>
                                                                <textarea name="notes"><%= safe(notes) %></textarea>
                                                            </div>

                                                            <div style="margin-top:12px;">
                                                                <label>Recommended Action</label>
                                                                <textarea name="recommendedAction"><%= safe(recommendedAction) %></textarea>
                                                            </div>

                                                            <div style="margin-top:12px;">
                                                                <button type="submit" class="btn btn-primary">
                                                                    Update Inspection
                                                                </button>
                                                            </div>
                                                        </form>
                                                    </div>
                                                </details>
                                            </div>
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

            </main>

        </div>

    </div>
</div>

</body>
</html>