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

    private double getDoubleValue(Object value) {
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

    private String jsText(Object value) {
        if (value == null) {
            return "";
        }

        String s = value.toString();

        s = s.replace("\\", "\\\\");
        s = s.replace("\"", "\\\"");
        s = s.replace("'", "\\'");
        s = s.replace("\n", "\\n");
        s = s.replace("\r", "");

        return s;
    }

    private String getStringArray(Object value) {
        if (value == null) {
            return "[]";
        }

        if (value instanceof String) {
            String s = value.toString().trim();

            if (s.startsWith("[") && s.endsWith("]")) {
                return s;
            }

            return "[\"" + jsText(s) + "\"]";
        }

        if (value instanceof List) {
            List list = (List) value;
            StringBuffer sb = new StringBuffer();

            sb.append("[");

            for (int i = 0; i < list.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }

                sb.append("\"").append(jsText(list.get(i))).append("\"");
            }

            sb.append("]");

            return sb.toString();
        }

        return "[]";
    }

    private String getNumberArray(Object value) {
        if (value == null) {
            return "[]";
        }

        if (value instanceof String) {
            String s = value.toString().trim();

            if (s.startsWith("[") && s.endsWith("]")) {
                return s;
            }

            return "[" + getDoubleValue(s) + "]";
        }

        if (value instanceof List) {
            List list = (List) value;
            StringBuffer sb = new StringBuffer();

            sb.append("[");

            for (int i = 0; i < list.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }

                sb.append(getDoubleValue(list.get(i)));
            }

            sb.append("]");

            return sb.toString();
        }

        return "[]";
    }

    private String predictionBadgeClass(String type) {
        if (type == null) {
            return "badge-info";
        }

        String s = type.trim().toUpperCase();

        if (s.contains("RESTOCK") || s.contains("DEMAND") || s.contains("GOOD") || s.contains("FAST")) {
            return "badge-success";
        }

        if (s.contains("LOW") || s.contains("WARNING") || s.contains("RISK") || s.contains("SLOW")) {
            return "badge-warning";
        }

        if (s.contains("OUT") || s.contains("DEAD") || s.contains("DANGER") || s.contains("CRITICAL")) {
            return "badge-danger";
        }

        return "badge-info";
    }

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("ACTIVE".equals(s) || "NEW".equals(s) || "VISIBLE".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s) || "WARNING".equals(s)) {
            return "badge-warning";
        }

        if ("READ".equals(s) || "CLOSED".equals(s)) {
            return "badge-secondary";
        }

        if ("DANGER".equals(s) || "CRITICAL".equals(s)) {
            return "badge-danger";
        }

        return "badge-info";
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

    Object predictionsObj = request.getAttribute("aiPredictions");

    if (predictionsObj == null) {
        predictionsObj = request.getAttribute("predictions");
    }

    if (predictionsObj == null) {
        predictionsObj = request.getAttribute("predictionList");
    }

    List predictions = null;

    if (predictionsObj != null && predictionsObj instanceof List) {
        predictions = (List) predictionsObj;
    }

    Object latestPredictionsObj = request.getAttribute("latestPredictions");
    List latestPredictions = null;

    if (latestPredictionsObj != null && latestPredictionsObj instanceof List) {
        latestPredictions = (List) latestPredictionsObj;
    }

    if (latestPredictions == null) {
        latestPredictions = predictions;
    }

    Object alertsObj = request.getAttribute("aiAlerts");

    if (alertsObj == null) {
        alertsObj = request.getAttribute("alerts");
    }

    List alerts = null;

    if (alertsObj != null && alertsObj instanceof List) {
        alerts = (List) alertsObj;
    }

    Object lowStockObj = request.getAttribute("lowStockProducts");
    Object fastMovingObj = request.getAttribute("fastMovingProducts");
    Object slowMovingObj = request.getAttribute("slowMovingProducts");
    Object deadStockObj = request.getAttribute("deadStockProducts");

    List lowStockList = null;
    List fastMovingList = null;
    List slowMovingList = null;
    List deadStockList = null;

    if (lowStockObj != null && lowStockObj instanceof List) {
        lowStockList = (List) lowStockObj;
    }

    if (fastMovingObj != null && fastMovingObj instanceof List) {
        fastMovingList = (List) fastMovingObj;
    }

    if (slowMovingObj != null && slowMovingObj instanceof List) {
        slowMovingList = (List) slowMovingObj;
    }

    if (deadStockObj != null && deadStockObj instanceof List) {
        deadStockList = (List) deadStockObj;
    }

    int totalPredictions = predictions == null ? 0 : predictions.size();
    int latestPredictionCount = latestPredictions == null ? 0 : latestPredictions.size();
    int totalAlerts = alerts == null ? 0 : alerts.size();
    int lowStockCount = lowStockList == null ? 0 : lowStockList.size();
    int fastMovingCount = fastMovingList == null ? 0 : fastMovingList.size();
    int slowMovingCount = slowMovingList == null ? 0 : slowMovingList.size();
    int deadStockCount = deadStockList == null ? 0 : deadStockList.size();

    Object totalPredictionsObj = request.getAttribute("totalAIPredictions");

    if (totalPredictionsObj != null) {
        totalPredictions = getIntValue(totalPredictionsObj);
    }

    Object lowStockCountObj = request.getAttribute("lowStockCount");

    if (lowStockCountObj != null) {
        lowStockCount = getIntValue(lowStockCountObj);
    }

    Object trendMessageObj = request.getAttribute("trendMessage");
    Object recommendationMessageObj = request.getAttribute("recommendationMessage");

    String trendMessage = trendMessageObj == null
            ? "AI sales trend insight is not available yet."
            : trendMessageObj.toString();

    String recommendationMessage = recommendationMessageObj == null
            ? "Generate AI insights to view smart recommendations."
            : recommendationMessageObj.toString();

    Object predictionLabelsObj = request.getAttribute("predictionLabels");
    Object predictionDataObj = request.getAttribute("predictionData");

    Object demandLabelsObj = request.getAttribute("demandLabels");
    Object demandDataObj = request.getAttribute("demandData");

    Object stockRiskLabelsObj = request.getAttribute("stockRiskLabels");
    Object stockRiskDataObj = request.getAttribute("stockRiskData");

    if (predictionLabelsObj == null) {
        predictionLabelsObj = "[\"Predictions\",\"Low Stock\",\"Fast Moving\",\"Slow Moving\",\"Dead Stock\"]";
    }

    if (predictionDataObj == null) {
        predictionDataObj = "[" + totalPredictions + "," + lowStockCount + "," + fastMovingCount + "," + slowMovingCount + "," + deadStockCount + "]";
    }

    if (demandLabelsObj == null) {
        demandLabelsObj = "[\"Fast Moving\",\"Slow Moving\",\"Low Stock\",\"Dead Stock\"]";
    }

    if (demandDataObj == null) {
        demandDataObj = "[" + fastMovingCount + "," + slowMovingCount + "," + lowStockCount + "," + deadStockCount + "]";
    }

    if (stockRiskLabelsObj == null) {
        stockRiskLabelsObj = "[\"Low Stock\",\"AI Alerts\",\"Dead Stock\"]";
    }

    if (stockRiskDataObj == null) {
        stockRiskDataObj = "[" + lowStockCount + "," + totalAlerts + "," + deadStockCount + "]";
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    request.setAttribute("pageTitle", "AI Insights");
    request.setAttribute("pageSubtitle", "Smart restock predictions, product movement analysis, and system alerts");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>AI Insights - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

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
            background: linear-gradient(135deg, #14532d, #7c3aed);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(124, 58, 237, 0.22);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #ede9fe;
            font-size: 14px;
        }

        .top-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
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
            background: #7c3aed;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #6d28d9;
        }

        .btn-green {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-green:hover {
            background: #15803d;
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

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 25px;
        }

        .summary-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 21px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
            border-left: 6px solid #7c3aed;
        }

        .summary-card.green {
            border-left-color: #16a34a;
        }

        .summary-card.orange {
            border-left-color: #f59e0b;
        }

        .summary-card.red {
            border-left-color: #dc2626;
        }

        .summary-card.blue {
            border-left-color: #0284c7;
        }

        .summary-card h3 {
            margin: 0;
            color: #6b7280;
            font-size: 14px;
        }

        .summary-card strong {
            display: block;
            margin-top: 10px;
            color: #14532d;
            font-size: 28px;
        }

        .summary-card span {
            display: block;
            margin-top: 7px;
            color: #6b7280;
            font-size: 13px;
        }

        .insight-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
            margin-bottom: 25px;
        }

        .insight-card,
        .chart-card,
        .table-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 18px;
        }

        .card-header h3 {
            margin: 0;
            font-size: 20px;
            color: #14532d;
        }

        .card-header span {
            color: #6b7280;
            font-size: 13px;
        }

        .ai-message {
            background: #f5f3ff;
            border: 1px solid #ddd6fe;
            border-left: 5px solid #7c3aed;
            border-radius: 13px;
            padding: 17px;
            color: #374151;
            line-height: 1.7;
            font-size: 14px;
        }

        .ai-message strong {
            color: #5b21b6;
        }

        .chart-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
            margin-bottom: 25px;
        }

        .chart-box {
            height: 310px;
            position: relative;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1050px;
        }

        .data-table th {
            background: #f5f3ff;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #ddd6fe;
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

        .prediction-title {
            font-weight: bold;
            color: #111827;
            display: block;
            margin-bottom: 5px;
        }

        .prediction-message {
            color: #4b5563;
            font-size: 13px;
            line-height: 1.5;
            max-width: 430px;
        }

        .prediction-sub {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
        }

        .value-text {
            font-weight: bold;
            color: #14532d;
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

        .badge-info {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-secondary {
            background: #e5e7eb;
            color: #374151;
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

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
        }

        @media(max-width: 1150px) {
            .summary-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .insight-grid,
            .chart-grid {
                grid-template-columns: 1fr;
            }
        }

        @media(max-width: 800px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .summary-grid {
                grid-template-columns: 1fr;
            }

            .insight-card,
            .chart-card,
            .table-card {
                padding: 15px;
            }

            .top-actions {
                width: 100%;
            }

            .top-actions .btn {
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
                <h2>AI Insight Dashboard</h2>
                <p>Smart restock prediction, fast/slow moving product detection, trend analysis, and intelligent alerts.</p>
            </div>

            <div class="top-actions">
                <a href="<%= contextPath %>/admin?action=generateAI"
                   class="btn btn-green"
                   onclick="return confirm('Generate latest AI insights now?');">
                    Generate AI Insights
                </a>

                <a href="<%= contextPath %>/admin?action=aiDashboard" class="btn btn-light">
                    Refresh
                </a>
            </div>
        </div>

        <% if (success != null && !success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                AI action completed successfully.
            </div>
        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                AI action failed. Please try again.
            </div>
        <% } %>

        <div class="summary-grid">

            <div class="summary-card">
                <h3>Total AI Predictions</h3>
                <strong><%= totalPredictions %></strong>
                <span>All prediction records</span>
            </div>

            <div class="summary-card red">
                <h3>Low Stock Products</h3>
                <strong><%= lowStockCount %></strong>
                <span>Products below reorder level</span>
            </div>

            <div class="summary-card green">
                <h3>Fast Moving</h3>
                <strong><%= fastMovingCount %></strong>
                <span>High demand products</span>
            </div>

            <div class="summary-card orange">
                <h3>Slow Moving</h3>
                <strong><%= slowMovingCount %></strong>
                <span>Low demand products</span>
            </div>

            <div class="summary-card red">
                <h3>Dead Stock</h3>
                <strong><%= deadStockCount %></strong>
                <span>Products with no sales movement</span>
            </div>

            <div class="summary-card blue">
                <h3>AI Alerts</h3>
                <strong><%= totalAlerts %></strong>
                <span>System-generated alerts</span>
            </div>

            <div class="summary-card">
                <h3>Latest Predictions</h3>
                <strong><%= latestPredictionCount %></strong>
                <span>Recently generated insights</span>
            </div>

            <div class="summary-card green">
                <h3>AI Status</h3>
                <strong>Active</strong>
                <span>Rule-based AI module</span>
            </div>

        </div>

        <div class="insight-grid">

            <div class="insight-card">
                <div class="card-header">
                    <div>
                        <h3>Sales Trend Insight</h3>
                        <span>AI sales trend analysis</span>
                    </div>
                </div>

                <div class="ai-message">
                    <strong>Trend:</strong><br>
                    <%= text(trendMessage) %>
                </div>
            </div>

            <div class="insight-card">
                <div class="card-header">
                    <div>
                        <h3>Smart Recommendation</h3>
                        <span>AI recommendation message</span>
                    </div>
                </div>

                <div class="ai-message">
                    <strong>Recommendation:</strong><br>
                    <%= text(recommendationMessage) %>
                </div>
            </div>

        </div>

        <div class="chart-grid">

            <div class="chart-card">
                <div class="card-header">
                    <div>
                        <h3>AI Prediction Overview</h3>
                        <span>Prediction category summary</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="aiPredictionChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="card-header">
                    <div>
                        <h3>Product Demand Analysis</h3>
                        <span>Fast, slow, low stock, and dead stock</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="aiDemandChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="card-header">
                    <div>
                        <h3>Stock Risk Analysis</h3>
                        <span>Stock and alert risk levels</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="aiStockRiskChart"></canvas>
                </div>
            </div>

            <div class="chart-card">
                <div class="card-header">
                    <div>
                        <h3>AI Alert Summary</h3>
                        <span>Alerts and product risks</span>
                    </div>
                </div>

                <div class="chart-box">
                    <canvas id="aiAlertChart"></canvas>
                </div>
            </div>

        </div>

        <div class="table-card">
            <div class="card-header">
                <div>
                    <h3>Latest AI Predictions</h3>
                    <span>Recently generated AI prediction records</span>
                </div>
            </div>

            <% if (latestPredictions == null || latestPredictions.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No AI Predictions Found</h3>
                    <p>Click “Generate AI Insights” to create prediction records.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Prediction</th>
                                <th>Product</th>
                                <th>Prediction Type</th>
                                <th>Predicted Value</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < latestPredictions.size(); i++) {
                                    Object prediction = latestPredictions.get(i);

                                    Object predictionIdObj = getAnyValue(prediction, new String[]{
                                            "predictionId", "prediction_id", "id"
                                    });

                                    String predictionId = predictionIdObj == null ? "" : predictionIdObj.toString();

                                    Object productIdObj = getAnyValue(prediction, new String[]{
                                            "productId", "product_id"
                                    });

                                    String productId = productIdObj == null ? "" : productIdObj.toString();

                                    String productName = text(getAnyValue(prediction, new String[]{
                                            "productName", "product_name"
                                    }));

                                    if (productName.trim().isEmpty()) {
                                        productName = "Product";
                                    }

                                    String predictionType = text(getAnyValue(prediction, new String[]{
                                            "predictionType", "prediction_type", "type"
                                    }));

                                    if (predictionType.trim().isEmpty()) {
                                        predictionType = "AI_PREDICTION";
                                    }

                                    String predictionMessage = text(getAnyValue(prediction, new String[]{
                                            "predictionMessage", "prediction_message", "message", "description"
                                    }));

                                    if (predictionMessage.trim().isEmpty()) {
                                        predictionMessage = "No prediction message available.";
                                    }

                                    Object predictedValueObj = getAnyValue(prediction, new String[]{
                                            "predictedValue", "predicted_value", "value"
                                    });

                                    String status = text(getAnyValue(prediction, new String[]{
                                            "status", "predictionStatus", "prediction_status"
                                    }));

                                    if (status.trim().isEmpty()) {
                                        status = "ACTIVE";
                                    }

                                    String createdAt = text(getAnyValue(prediction, new String[]{
                                            "createdAt", "created_at", "predictionDate", "prediction_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="prediction-title">AI Prediction #<%= text(predictionId) %></span>
                                    <div class="prediction-message"><%= predictionMessage %></div>
                                </td>

                                <td>
                                    <span class="prediction-title"><%= productName %></span>

                                    <% if (!productId.trim().isEmpty()) { %>
                                        <span class="prediction-sub">Product ID: <%= text(productId) %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="badge <%= predictionBadgeClass(predictionType) %>">
                                        <%= readable(predictionType) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="value-text">
                                        <%= predictedValueObj == null || predictedValueObj.toString().trim().isEmpty()
                                                ? "-"
                                                : text(predictedValueObj) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(status) %>">
                                        <%= readable(status) %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "-" : createdAt %></td>

                                <td>
                                    <div class="actions">
                                        <a class="btn btn-danger btn-sm"
                                           href="<%= contextPath %>/admin?action=deleteAIPrediction&predictionId=<%= text(predictionId) %>"
                                           onclick="return confirm('Delete this AI prediction?');">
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

        <br>

        <div class="table-card">
            <div class="card-header">
                <div>
                    <h3>AI Alerts</h3>
                    <span>Important system alerts created by AI rules</span>
                </div>
            </div>

            <% if (alerts == null || alerts.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No AI Alerts Found</h3>
                    <p>No alert records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Alert</th>
                                <th>Product</th>
                                <th>Alert Type</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < alerts.size(); i++) {
                                    Object alert = alerts.get(i);

                                    Object alertIdObj = getAnyValue(alert, new String[]{
                                            "alertId", "alert_id", "id"
                                    });

                                    String alertId = alertIdObj == null ? "" : alertIdObj.toString();

                                    Object productIdObj = getAnyValue(alert, new String[]{
                                            "productId", "product_id"
                                    });

                                    String productId = productIdObj == null ? "" : productIdObj.toString();

                                    String productName = text(getAnyValue(alert, new String[]{
                                            "productName", "product_name"
                                    }));

                                    if (productName.trim().isEmpty()) {
                                        productName = "Product";
                                    }

                                    String alertType = text(getAnyValue(alert, new String[]{
                                            "alertType", "alert_type", "type"
                                    }));

                                    if (alertType.trim().isEmpty()) {
                                        alertType = "AI_ALERT";
                                    }

                                    String message = text(getAnyValue(alert, new String[]{
                                            "message", "alertMessage", "alert_message", "description"
                                    }));

                                    if (message.trim().isEmpty()) {
                                        message = "No alert message available.";
                                    }

                                    String status = text(getAnyValue(alert, new String[]{
                                            "status", "alertStatus", "alert_status"
                                    }));

                                    if (status.trim().isEmpty()) {
                                        status = "NEW";
                                    }

                                    String createdAt = text(getAnyValue(alert, new String[]{
                                            "createdAt", "created_at", "alertDate", "alert_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="prediction-title">Alert #<%= text(alertId) %></span>
                                    <div class="prediction-message"><%= message %></div>
                                </td>

                                <td>
                                    <span class="prediction-title"><%= productName %></span>

                                    <% if (!productId.trim().isEmpty()) { %>
                                        <span class="prediction-sub">Product ID: <%= text(productId) %></span>
                                    <% } %>
                                </td>

                                <td>
                                    <span class="badge <%= predictionBadgeClass(alertType) %>">
                                        <%= readable(alertType) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(status) %>">
                                        <%= readable(status) %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "-" : createdAt %></td>

                                <td>
                                    <div class="actions">
                                        <% if (!"READ".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-green btn-sm"
                                               href="<%= contextPath %>/admin?action=markAIAlertRead&alertId=<%= text(alertId) %>">
                                                Mark Read
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= contextPath %>/admin?action=deleteAIAlert&alertId=<%= text(alertId) %>"
                                           onclick="return confirm('Delete this AI alert?');">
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

<script>
    var aiPredictionLabels = <%= getStringArray(predictionLabelsObj) %>;
    var aiPredictionData = <%= getNumberArray(predictionDataObj) %>;

    var aiDemandLabels = <%= getStringArray(demandLabelsObj) %>;
    var aiDemandData = <%= getNumberArray(demandDataObj) %>;

    var aiStockRiskLabels = <%= getStringArray(stockRiskLabelsObj) %>;
    var aiStockRiskData = <%= getNumberArray(stockRiskDataObj) %>;

    function createAICharts() {
        var predictionCanvas = document.getElementById("aiPredictionChart");
        var demandCanvas = document.getElementById("aiDemandChart");
        var stockRiskCanvas = document.getElementById("aiStockRiskChart");
        var alertCanvas = document.getElementById("aiAlertChart");

        if (predictionCanvas) {
            new Chart(predictionCanvas, {
                type: "bar",
                data: {
                    labels: aiPredictionLabels,
                    datasets: [{
                        label: "AI Predictions",
                        data: aiPredictionData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        if (demandCanvas) {
            new Chart(demandCanvas, {
                type: "doughnut",
                data: {
                    labels: aiDemandLabels,
                    datasets: [{
                        label: "Product Demand",
                        data: aiDemandData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });
        }

        if (stockRiskCanvas) {
            new Chart(stockRiskCanvas, {
                type: "bar",
                data: {
                    labels: aiStockRiskLabels,
                    datasets: [{
                        label: "Risk Count",
                        data: aiStockRiskData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    indexAxis: "y",
                    scales: {
                        x: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        if (alertCanvas) {
            new Chart(alertCanvas, {
                type: "polarArea",
                data: {
                    labels: aiStockRiskLabels,
                    datasets: [{
                        label: "AI Alerts",
                        data: aiStockRiskData,
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });
        }
    }

    if (typeof Chart !== "undefined") {
        createAICharts();
    }
</script>

</body>
</html>