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

    private String dateOnly(Object value) {
        if (value == null) {
            return "";
        }

        String text = value.toString();

        if (text.length() >= 10) {
            return text.substring(0, 10);
        }

        return "";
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

    private boolean matchesKeyword(Map<String, Object> price, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(price, "product_name") + " "
                + getString(price, "category_name") + " "
                + getString(price, "unit_type") + " "
                + getString(price, "market_location") + " "
                + getString(price, "notes");

        return containsIgnoreCase(data, keyword);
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

    List<Map<String, Object>> marketPriceList =
            (List<Map<String, Object>>) request.getAttribute("marketPriceList");

    List<Map<String, Object>> productList =
            (List<Map<String, Object>>) request.getAttribute("productList");

    List<Map<String, Object>> categoryList =
            (List<Map<String, Object>>) request.getAttribute("categoryList");

    if (marketPriceList == null) {
        response.sendRedirect(contextPath + "/officer?action=marketPrices");
        return;
    }

    if (productList == null) {
        productList = new ArrayList<Map<String, Object>>();
    }

    if (categoryList == null) {
        categoryList = new ArrayList<Map<String, Object>>();
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Agri Officer";
    }

    String keyword = request.getParameter("keyword");

    if (keyword == null) {
        keyword = "";
    }

    List<Map<String, Object>> filteredMarketPriceList =
            new ArrayList<Map<String, Object>>();

    double highestPrice = 0.0;
    double lowestPrice = 0.0;
    double totalPrice = 0.0;

    int priceCount = 0;
    int locationCount = 0;

    List<String> locationList = new ArrayList<String>();

    for (Map<String, Object> price : marketPriceList) {
        double marketPrice = getDouble(price, "market_price");
        String location = getString(price, "market_location");

        if (priceCount == 0) {
            highestPrice = marketPrice;
            lowestPrice = marketPrice;
        }

        if (marketPrice > highestPrice) {
            highestPrice = marketPrice;
        }

        if (marketPrice < lowestPrice) {
            lowestPrice = marketPrice;
        }

        totalPrice += marketPrice;
        priceCount++;

        if (!location.trim().isEmpty() && !locationList.contains(location)) {
            locationList.add(location);
            locationCount++;
        }

        if (matchesKeyword(price, keyword)) {
            filteredMarketPriceList.add(price);
        }
    }

    double averagePrice = priceCount == 0 ? 0.0 : totalPrice / priceCount;

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Market Prices - AgriLink LK Officer</title>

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
            max-width: 780px;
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
            grid-template-columns: repeat(5, minmax(0, 1fr));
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
            min-height: 95px;
            resize: vertical;
            line-height: 1.6;
        }

        input:focus,
        select:focus,
        textarea:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }

        .form-group {
            margin-bottom: 16px;
        }

        .form-group.full {
            grid-column: 1 / -1;
        }

        .help-text {
            color: #6b7280;
            font-size: 12px;
            margin-top: 6px;
            line-height: 1.5;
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
            grid-template-columns: 1fr auto auto;
            gap: 12px;
            align-items: end;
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
            font-size: 15px;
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

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-orange {
            background: #ffedd5;
            color: #9a3412;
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
            width: 460px;
            max-width: 100%;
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
        }

        @media (max-width: 992px) {
            .officer-main-content {
                margin-left: 230px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .filter-form {
                grid-template-columns: 1fr 1fr;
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
            .form-grid,
            .filter-form {
                grid-template-columns: 1fr;
            }

            .form-group.full {
                grid-column: auto;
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
                    <div class="hero-badge">💹 Market Price Support</div>
                    <h1>Market Prices</h1>
                    <p>
                        Welcome, <%= fullName %>. Add and manage agricultural market price records
                        to support farmers and buyers with transparent reference prices.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/officer?action=products">
                        🥬 Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=qualityInspections">
                        ✅ Inspections
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/officer?action=dashboard">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">

            <div class="stat-card">
                <div class="stat-icon blue">💹</div>
                <div class="stat-title">Price Records</div>
                <div class="stat-value"><%= marketPriceList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">📍</div>
                <div class="stat-title">Locations</div>
                <div class="stat-value"><%= locationCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon orange">📈</div>
                <div class="stat-title">Highest Price</div>
                <div class="stat-value">Rs. <%= money(highestPrice) %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">📉</div>
                <div class="stat-title">Lowest Price</div>
                <div class="stat-value">Rs. <%= money(lowestPrice) %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon blue">⚖️</div>
                <div class="stat-title">Average Price</div>
                <div class="stat-value">Rs. <%= money(averagePrice) %></div>
            </div>

        </section>

        <% if (success != null) { %>
            <div class="message message-success">
                Action completed successfully.
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="message message-error">
                Something went wrong. Please check details and try again.
            </div>
        <% } %>

        <div class="content-grid">

            <aside>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Add Market Price</h2>
                            <p class="panel-subtitle">
                                Add a new reference price for a product.
                            </p>
                        </div>
                    </div>

                    <form action="<%= contextPath %>/officer" method="post">
                        <input type="hidden" name="action" value="saveMarketPrice">

                        <div class="form-grid">

                            <div class="form-group full">
                                <label>Select Existing Product</label>
                                <select name="productId" id="productSelect">
                                    <option value="0"
                                            data-name=""
                                            data-category="0"
                                            data-unit="">
                                        Manual Product
                                    </option>

                                    <%
                                        for (Map<String, Object> product : productList) {
                                            int productId = getInt(product, "product_id");
                                            int categoryId = getInt(product, "category_id");
                                            String productName = getString(product, "product_name");
                                            String unitType = getString(product, "unit_type");
                                            String farmerName = getString(product, "farmer_name");
                                    %>
                                        <option value="<%= productId %>"
                                                data-name="<%= safe(productName) %>"
                                                data-category="<%= categoryId %>"
                                                data-unit="<%= safe(unitType) %>">
                                            #<%= productId %> - <%= safe(productName) %>
                                            <% if (!farmerName.trim().isEmpty()) { %>
                                                | Farmer: <%= safe(farmerName) %>
                                            <% } %>
                                        </option>
                                    <%
                                        }
                                    %>
                                </select>

                                <div class="help-text">
                                    Select a product to auto-fill product name, category, and unit type.
                                </div>
                            </div>

                            <div class="form-group">
                                <label>Product Name</label>
                                <input type="text"
                                       name="productName"
                                       id="productName"
                                       placeholder="Example: Carrot"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>Category</label>
                                <select name="categoryId" id="categoryId">
                                    <option value="0">No Category</option>

                                    <%
                                        for (Map<String, Object> category : categoryList) {
                                            int categoryId = getInt(category, "category_id");
                                            String categoryName = getString(category, "category_name");
                                    %>
                                        <option value="<%= categoryId %>">
                                            <%= safe(categoryName) %>
                                        </option>
                                    <%
                                        }
                                    %>
                                </select>
                            </div>

                            <div class="form-group">
                                <label>Unit Type</label>
                                <input type="text"
                                       name="unitType"
                                       id="unitType"
                                       placeholder="kg / bunch / item"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>Market Price</label>
                                <input type="number"
                                       name="marketPrice"
                                       step="0.01"
                                       min="0"
                                       placeholder="0.00"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>Market Location</label>
                                <input type="text"
                                       name="marketLocation"
                                       placeholder="Example: Colombo Market">
                            </div>

                            <div class="form-group">
                                <label>Price Date</label>
                                <input type="date" name="priceDate">
                            </div>

                            <div class="form-group full">
                                <label>Notes</label>
                                <textarea name="notes"
                                          placeholder="Example: Average wholesale price today."></textarea>
                            </div>

                        </div>

                        <button type="submit" class="btn btn-primary">
                            💹 Save Market Price
                        </button>
                    </form>
                </section>

            </aside>

            <main>

                <section class="panel">

                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Market Price Records</h2>
                            <p class="panel-subtitle">
                                Search, update, and delete market price records.
                            </p>
                        </div>

                        <div class="count-pill">
                            🔎 Showing <%= filteredMarketPriceList.size() %> of <%= marketPriceList.size() %>
                        </div>
                    </div>

                    <div class="filter-box">
                        <form class="filter-form" action="<%= contextPath %>/officer" method="get">
                            <input type="hidden" name="action" value="marketPrices">

                            <div>
                                <label>Search</label>
                                <input type="text"
                                       name="keyword"
                                       value="<%= safe(keyword) %>"
                                       placeholder="Search product, category, location, notes...">
                            </div>

                            <button type="submit" class="btn btn-primary">
                                Search
                            </button>

                            <a href="<%= contextPath %>/officer?action=marketPrices" class="btn btn-gray">
                                Reset
                            </a>
                        </form>
                    </div>

                    <div class="table-wrap">
                        <table>
                            <thead>
                            <tr>
                                <th>Product</th>
                                <th>Category</th>
                                <th>Unit</th>
                                <th>Price</th>
                                <th>Location</th>
                                <th>Price Date</th>
                                <th>Notes</th>
                                <th>Created</th>
                                <th>Actions</th>
                            </tr>
                            </thead>

                            <tbody>
                            <% if (filteredMarketPriceList.isEmpty()) { %>

                                <tr>
                                    <td colspan="9">
                                        <div class="empty-state">
                                            <div class="empty-icon">💹</div>
                                            <div class="empty-title">No Market Prices Found</div>
                                            <div class="empty-text">
                                                Market price records will appear here after adding prices.
                                            </div>
                                        </div>
                                    </td>
                                </tr>

                            <% } else { %>

                                <%
                                    for (Map<String, Object> price : filteredMarketPriceList) {
                                        int priceId = getInt(price, "price_id");
                                        int productId = getInt(price, "product_id");
                                        int categoryId = getInt(price, "category_id");

                                        String productName = getString(price, "product_name");
                                        String categoryName = getString(price, "category_name");
                                        String unitType = getString(price, "unit_type");
                                        String marketLocation = getString(price, "market_location");
                                        String notes = getString(price, "notes");
                                %>

                                    <tr>
                                        <td>
                                            <div class="main-text">
                                                <%= productName.trim().isEmpty() ? "Product" : safe(productName) %>
                                            </div>

                                            <div class="small-text">
                                                Price ID: #<%= priceId %><br>
                                                Product ID: #<%= productId %>
                                            </div>
                                        </td>

                                        <td>
                                            <%= categoryName.trim().isEmpty() ? "-" : safe(categoryName) %>
                                        </td>

                                        <td>
                                            <span class="badge badge-blue">
                                                <%= unitType.trim().isEmpty() ? "UNIT" : safe(unitType) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="amount">
                                                Rs. <%= money(price.get("market_price")) %>
                                            </span>
                                        </td>

                                        <td>
                                            <%= marketLocation.trim().isEmpty() ? "-" : safe(marketLocation) %>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= dateOnly(price.get("price_date")).trim().isEmpty()
                                                        ? "-"
                                                        : safe(dateOnly(price.get("price_date"))) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= notes.trim().isEmpty() ? "-" : safe(notes) %>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="small-text">
                                                <%= safe(dateText(price.get("created_at"))) %>
                                            </span>
                                        </td>

                                        <td>
                                            <div class="actions">

                                                <details>
                                                    <summary>Edit</summary>

                                                    <div class="edit-box">
                                                        <form action="<%= contextPath %>/officer" method="post">
                                                            <input type="hidden" name="action" value="updateMarketPrice">
                                                            <input type="hidden" name="priceId" value="<%= priceId %>">

                                                            <div class="form-grid">
                                                                <div class="form-group full">
                                                                    <label>Product</label>
                                                                    <select name="productId">
                                                                        <option value="0">Manual Product</option>

                                                                        <%
                                                                            for (Map<String, Object> product : productList) {
                                                                                int pId = getInt(product, "product_id");
                                                                                String pName = getString(product, "product_name");
                                                                        %>
                                                                            <option value="<%= pId %>"
                                                                                    <%= pId == productId ? "selected" : "" %>>
                                                                                #<%= pId %> - <%= safe(pName) %>
                                                                            </option>
                                                                        <%
                                                                            }
                                                                        %>
                                                                    </select>
                                                                </div>

                                                                <div class="form-group">
                                                                    <label>Product Name</label>
                                                                    <input type="text"
                                                                           name="productName"
                                                                           value="<%= safe(productName) %>"
                                                                           required>
                                                                </div>

                                                                <div class="form-group">
                                                                    <label>Category</label>
                                                                    <select name="categoryId">
                                                                        <option value="0">No Category</option>

                                                                        <%
                                                                            for (Map<String, Object> category : categoryList) {
                                                                                int cId = getInt(category, "category_id");
                                                                                String cName = getString(category, "category_name");
                                                                        %>
                                                                            <option value="<%= cId %>"
                                                                                    <%= cId == categoryId ? "selected" : "" %>>
                                                                                <%= safe(cName) %>
                                                                            </option>
                                                                        <%
                                                                            }
                                                                        %>
                                                                    </select>
                                                                </div>

                                                                <div class="form-group">
                                                                    <label>Unit Type</label>
                                                                    <input type="text"
                                                                           name="unitType"
                                                                           value="<%= safe(unitType) %>"
                                                                           required>
                                                                </div>

                                                                <div class="form-group">
                                                                    <label>Market Price</label>
                                                                    <input type="number"
                                                                           name="marketPrice"
                                                                           step="0.01"
                                                                           min="0"
                                                                           value="<%= getDouble(price, "market_price") %>"
                                                                           required>
                                                                </div>

                                                                <div class="form-group">
                                                                    <label>Location</label>
                                                                    <input type="text"
                                                                           name="marketLocation"
                                                                           value="<%= safe(marketLocation) %>">
                                                                </div>

                                                                <div class="form-group">
                                                                    <label>Price Date</label>
                                                                    <input type="date"
                                                                           name="priceDate"
                                                                           value="<%= safe(dateOnly(price.get("price_date"))) %>">
                                                                </div>

                                                                <div class="form-group full">
                                                                    <label>Notes</label>
                                                                    <textarea name="notes"><%= safe(notes) %></textarea>
                                                                </div>
                                                            </div>

                                                            <button type="submit" class="btn btn-primary">
                                                                Update
                                                            </button>
                                                        </form>
                                                    </div>
                                                </details>

                                                <a class="btn btn-red"
                                                   href="<%= contextPath %>/officer?action=deleteMarketPrice&priceId=<%= priceId %>"
                                                   onclick="return confirm('Are you sure you want to delete this market price?');">
                                                    Delete
                                                </a>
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

<script>
    (function () {
        var productSelect = document.getElementById("productSelect");
        var productName = document.getElementById("productName");
        var categoryId = document.getElementById("categoryId");
        var unitType = document.getElementById("unitType");

        if (!productSelect) {
            return;
        }

        productSelect.addEventListener("change", function () {
            var option = productSelect.options[productSelect.selectedIndex];

            var name = option.getAttribute("data-name") || "";
            var category = option.getAttribute("data-category") || "0";
            var unit = option.getAttribute("data-unit") || "";

            if (name !== "") {
                productName.value = name;
            }

            if (category !== "") {
                categoryId.value = category;
            }

            if (unit !== "") {
                unitType.value = unit;
            }
        });
    })();
</script>

</body>
</html>