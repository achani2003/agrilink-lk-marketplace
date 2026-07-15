<%@page contentType="text/html" pageEncoding="UTF-8"%>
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

    private int getIntObject(Object value) {
        try {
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

    String fullName = session.getAttribute("fullName") == null
            ? "Farmer"
            : session.getAttribute("fullName").toString();

    if (fullName.trim().length() == 0) {
        fullName = "Farmer";
    }

    double todayIncome = getDoubleObject(request.getAttribute("todayIncome"));
    double monthlyIncome = getDoubleObject(request.getAttribute("monthlyIncome"));
    double totalIncome = getDoubleObject(request.getAttribute("totalIncome"));

    int totalRecords = getIntObject(request.getAttribute("totalRecords"));
    int paidRecords = getIntObject(request.getAttribute("paidRecords"));
    int pendingRecords = getIntObject(request.getAttribute("pendingRecords"));
    int failedRecords = getIntObject(request.getAttribute("failedRecords"));

    double paidIncome = getDoubleObject(request.getAttribute("paidIncome"));
    double pendingIncome = getDoubleObject(request.getAttribute("pendingIncome"));
    double failedIncome = getDoubleObject(request.getAttribute("failedIncome"));

    int cashRecords = getIntObject(request.getAttribute("cashRecords"));
    int onlineRecords = getIntObject(request.getAttribute("onlineRecords"));

    int todayPercent = percent(todayIncome, totalIncome);
    int monthlyPercent = percent(monthlyIncome, totalIncome);
    int paidPercent = percent(paidIncome, totalIncome);
    int pendingPercent = percent(pendingIncome, totalIncome);
    int failedPercent = percent(failedIncome, totalIncome);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Income Summary - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.14), transparent 30%),
                radial-gradient(circle at bottom right, rgba(245, 158, 11, 0.11), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .farmer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 24px;
        }

        .hero {
            background:
                radial-gradient(circle at 96% 10%, rgba(255,255,255,0.18), transparent 18%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.97), rgba(245, 158, 11, 0.90));
            border-radius: 26px;
            padding: 28px;
            color: white;
            box-shadow: 0 18px 38px rgba(6, 95, 70, 0.20);
            margin-bottom: 20px;
            position: relative;
            overflow: hidden;
        }

        .hero::after {
            content: "";
            width: 230px;
            height: 230px;
            position: absolute;
            right: -85px;
            top: -85px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.13);
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: grid;
            grid-template-columns: 1fr auto;
            gap: 20px;
            align-items: center;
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

        .hero h1 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #fef3c7;
            font-size: 14px;
            line-height: 1.55;
            max-width: 760px;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            border: none;
            outline: none;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 9px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 900;
            cursor: pointer;
            transition: 0.2s ease;
            white-space: nowrap;
        }

        .btn:hover {
            transform: translateY(-1px);
        }

        .btn-white {
            background: white;
            color: #065f46;
        }

        .btn-outline {
            background: rgba(255, 255, 255, 0.12);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-outline:hover {
            background: rgba(255, 255, 255, 0.22);
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 14px;
            margin-bottom: 20px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.97);
            border: 1px solid #e5e7eb;
            border-radius: 22px;
            padding: 18px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.06);
            min-height: 130px;
            position: relative;
            overflow: hidden;
        }

        .stat-card::after {
            content: "";
            position: absolute;
            width: 90px;
            height: 90px;
            right: -35px;
            bottom: -35px;
            border-radius: 50%;
            background: rgba(34, 197, 94, 0.10);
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
            margin-top: 6px;
            color: #111827;
            font-size: 22px;
            font-weight: 950;
            line-height: 1.3;
            word-break: break-word;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            align-items: start;
        }

        .panel {
            background: rgba(255, 255, 255, 0.97);
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
            margin-bottom: 20px;
        }

        .panel-title {
            margin: 0;
            font-size: 20px;
            color: #111827;
            letter-spacing: -0.35px;
        }

        .panel-subtitle {
            margin: 5px 0 16px;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            gap: 14px;
            padding: 13px 0;
            border-bottom: 1px solid #f3f4f6;
            font-size: 14px;
        }

        .summary-row:last-child {
            border-bottom: none;
        }

        .summary-row span:first-child {
            color: #4b5563;
            font-weight: 800;
        }

        .summary-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
            word-break: break-word;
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

        .bar-fill.dark {
            background: #065f46;
        }

        .bar-fill.red {
            background: #ef4444;
        }

        @media (max-width: 1200px) {
            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .farmer-main-content {
                margin-left: 230px;
            }

            .hero-content {
                grid-template-columns: 1fr;
            }

            .hero-actions {
                justify-content: flex-start;
            }
        }

        @media (max-width: 768px) {
            .farmer-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero {
                padding: 22px;
                border-radius: 22px;
            }

            .hero h1 {
                font-size: 25px;
            }

            .hero p {
                font-size: 13px;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .stats-grid {
                grid-template-columns: 1fr;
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
                    <div class="hero-badge">💰 Income Summary</div>
                    <h1>Income Summary</h1>
                    <p>
                        Welcome, <%= safe(fullName) %>. View your income summary,
                        payment income, and income progress in one clean page.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=incomeReport">
                        📊 Income Report
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=downloadIncomeReport">
                        ⬇ Download CSV
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=payments">
                        💳 Payments
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=dashboard">
                        🏠 Dashboard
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
                <div class="stat-icon">📦</div>
                <div class="stat-title">Delivered Records</div>
                <div class="stat-value"><%= totalRecords %></div>
            </div>
        </section>

        <div class="content-grid">

            <section class="panel">
                <h2 class="panel-title">Main Income</h2>
                <p class="panel-subtitle">Overall farmer income summary.</p>

                <div class="summary-row">
                    <span>Today Income</span>
                    <span>Rs. <%= money(todayIncome) %></span>
                </div>

                <div class="summary-row">
                    <span>Monthly Income</span>
                    <span>Rs. <%= money(monthlyIncome) %></span>
                </div>

                <div class="summary-row">
                    <span>Total Income</span>
                    <span>Rs. <%= money(totalIncome) %></span>
                </div>

                <div class="summary-row">
                    <span>Total Delivered Records</span>
                    <span><%= totalRecords %></span>
                </div>
            </section>

            <section class="panel">
                <h2 class="panel-title">Payment Breakdown</h2>
                <p class="panel-subtitle">Paid, pending, failed, cash and online payment summary.</p>

                <div class="summary-row">
                    <span>Paid Income</span>
                    <span>Rs. <%= money(paidIncome) %></span>
                </div>

                <div class="summary-row">
                    <span>Pending Income</span>
                    <span>Rs. <%= money(pendingIncome) %></span>
                </div>

                <div class="summary-row">
                    <span>Failed Income</span>
                    <span>Rs. <%= money(failedIncome) %></span>
                </div>

                <div class="summary-row">
                    <span>Paid Records</span>
                    <span><%= paidRecords %></span>
                </div>

                <div class="summary-row">
                    <span>Pending Records</span>
                    <span><%= pendingRecords %></span>
                </div>

                <div class="summary-row">
                    <span>Failed Records</span>
                    <span><%= failedRecords %></span>
                </div>

                <div class="summary-row">
                    <span>Cash Records</span>
                    <span><%= cashRecords %></span>
                </div>

                <div class="summary-row">
                    <span>Online Records</span>
                    <span><%= onlineRecords %></span>
                </div>
            </section>

            <section class="panel">
                <h2 class="panel-title">Income Progress</h2>
                <p class="panel-subtitle">Income percentage based on your total income.</p>

                <div class="bar-box">
                    <div class="bar-label">
                        <span>Today Income</span>
                        <span><%= todayPercent %>%</span>
                    </div>
                    <div class="bar">
                        <div class="bar-fill" style="width:<%= todayPercent %>%;"></div>
                    </div>
                </div>

                <div class="bar-box">
                    <div class="bar-label">
                        <span>Monthly Income</span>
                        <span><%= monthlyPercent %>%</span>
                    </div>
                    <div class="bar">
                        <div class="bar-fill blue" style="width:<%= monthlyPercent %>%;"></div>
                    </div>
                </div>

                <div class="bar-box">
                    <div class="bar-label">
                        <span>Paid Income</span>
                        <span><%= paidPercent %>%</span>
                    </div>
                    <div class="bar">
                        <div class="bar-fill dark" style="width:<%= paidPercent %>%;"></div>
                    </div>
                </div>

                <div class="bar-box">
                    <div class="bar-label">
                        <span>Pending Income</span>
                        <span><%= pendingPercent %>%</span>
                    </div>
                    <div class="bar">
                        <div class="bar-fill orange" style="width:<%= pendingPercent %>%;"></div>
                    </div>
                </div>

                <div class="bar-box">
                    <div class="bar-label">
                        <span>Failed Income</span>
                        <span><%= failedPercent %>%</span>
                    </div>
                    <div class="bar">
                        <div class="bar-fill red" style="width:<%= failedPercent %>%;"></div>
                    </div>
                </div>
            </section>

            <section class="panel">
                <h2 class="panel-title">Quick Actions</h2>
                <p class="panel-subtitle">Open related farmer pages quickly.</p>

                <div class="summary-row">
                    <span>Income Report</span>
                    <span>
                        <a class="btn btn-white" href="<%= contextPath %>/farmer?action=incomeReport">
                            Open
                        </a>
                    </span>
                </div>

                <div class="summary-row">
                    <span>Download Report</span>
                    <span>
                        <a class="btn btn-white" href="<%= contextPath %>/farmer?action=downloadIncomeReport">
                            Download
                        </a>
                    </span>
                </div>

                <div class="summary-row">
                    <span>Payments</span>
                    <span>
                        <a class="btn btn-white" href="<%= contextPath %>/farmer?action=payments">
                            Open
                        </a>
                    </span>
                </div>

                <div class="summary-row">
                    <span>Orders</span>
                    <span>
                        <a class="btn btn-white" href="<%= contextPath %>/farmer?action=orders">
                            Open
                        </a>
                    </span>
                </div>
            </section>

        </div>

    </div>
</div>

</body>
</html>
