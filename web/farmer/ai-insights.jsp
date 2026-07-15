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

    private String typeText(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "AI INSIGHT";
        }

        return value.trim().replace("_", " ").toUpperCase();
    }

    private String badgeClass(String value) {
        if (value == null) {
            return "badge-gray";
        }

        value = value.trim().toUpperCase();

        if (value.contains("RESTOCK")
                || value.contains("DEMAND")
                || value.contains("FAST")
                || value.contains("RECOMMEND")) {
            return "badge-green";
        }

        if (value.contains("LOW")
                || value.contains("STOCK")
                || value.contains("WARNING")
                || value.contains("ALERT")) {
            return "badge-orange";
        }

        if (value.contains("SLOW")
                || value.contains("DEAD")
                || value.contains("RISK")) {
            return "badge-red";
        }

        if (value.contains("TREND")
                || value.contains("SALES")
                || value.contains("FORECAST")) {
            return "badge-blue";
        }

        return "badge-purple";
    }

    private String entityClass(String entityType) {
        if (entityType == null) {
            return "entity-gray";
        }

        entityType = entityType.trim().toUpperCase();

        if ("PRODUCT".equals(entityType)) {
            return "entity-green";
        }

        if ("FARMER".equals(entityType)) {
            return "entity-blue";
        }

        if ("SYSTEM".equals(entityType)) {
            return "entity-purple";
        }

        return "entity-gray";
    }

    private String confidenceClass(double confidence) {
        if (confidence >= 80) {
            return "confidence-high";
        }

        if (confidence >= 50) {
            return "confidence-medium";
        }

        return "confidence-low";
    }

    private String confidenceText(double confidence) {
        if (confidence >= 80) {
            return "High Confidence";
        }

        if (confidence >= 50) {
            return "Medium Confidence";
        }

        return "Low Confidence";
    }

    private String insightIcon(String type) {
        if (type == null) {
            return "🤖";
        }

        type = type.trim().toUpperCase();

        if (type.contains("RESTOCK") || type.contains("STOCK")) {
            return "📦";
        }

        if (type.contains("DEMAND") || type.contains("FORECAST")) {
            return "📈";
        }

        if (type.contains("FAST")) {
            return "🚀";
        }

        if (type.contains("SLOW") || type.contains("DEAD")) {
            return "🐢";
        }

        if (type.contains("SALES") || type.contains("TREND")) {
            return "📊";
        }

        if (type.contains("ALERT") || type.contains("WARNING")) {
            return "⚠️";
        }

        return "🤖";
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

    private boolean matchesKeyword(Map<String, Object> insight, String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return true;
        }

        String data = getString(insight, "prediction_type") + " "
                + getString(insight, "entity_type") + " "
                + getString(insight, "prediction_message") + " "
                + getString(insight, "predicted_value");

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

    private boolean matchesConfidence(double confidence, String filter) {
        if (filter == null || filter.trim().isEmpty()) {
            return true;
        }

        filter = filter.trim().toUpperCase();

        if ("HIGH".equals(filter)) {
            return confidence >= 80;
        }

        if ("MEDIUM".equals(filter)) {
            return confidence >= 50 && confidence < 80;
        }

        if ("LOW".equals(filter)) {
            return confidence < 50;
        }

        return true;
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

    List<Map<String, Object>> aiInsightList =
            (List<Map<String, Object>>) request.getAttribute("aiInsightList");

    if (aiInsightList == null) {
        response.sendRedirect(contextPath + "/farmer?action=aiInsights");
        return;
    }

    String fullName = safe(session.getAttribute("fullName"));

    if (fullName.trim().isEmpty()) {
        fullName = "Farmer";
    }

    String keyword = request.getParameter("keyword");
    String typeFilter = request.getParameter("predictionType");
    String entityFilter = request.getParameter("entityType");
    String confidenceFilter = request.getParameter("confidence");

    if (keyword == null) {
        keyword = "";
    }

    if (typeFilter == null) {
        typeFilter = "";
    }

    if (entityFilter == null) {
        entityFilter = "";
    }

    if (confidenceFilter == null) {
        confidenceFilter = "";
    }

    List<Map<String, Object>> filteredInsights = new ArrayList<Map<String, Object>>();

    int productInsightCount = 0;
    int farmerInsightCount = 0;
    int systemInsightCount = 0;
    int highConfidenceCount = 0;
    int mediumConfidenceCount = 0;
    int lowConfidenceCount = 0;

    double totalConfidence = 0.0;

    for (Map<String, Object> insight : aiInsightList) {
        String entityType = getString(insight, "entity_type");
        String predictionType = getString(insight, "prediction_type");
        double confidence = getDouble(insight, "confidence_score");

        totalConfidence += confidence;

        if ("PRODUCT".equalsIgnoreCase(entityType)) {
            productInsightCount++;
        } else if ("FARMER".equalsIgnoreCase(entityType)) {
            farmerInsightCount++;
        } else if ("SYSTEM".equalsIgnoreCase(entityType)) {
            systemInsightCount++;
        }

        if (confidence >= 80) {
            highConfidenceCount++;
        } else if (confidence >= 50) {
            mediumConfidenceCount++;
        } else {
            lowConfidenceCount++;
        }

        if (matchesKeyword(insight, keyword)
                && matchesFilter(predictionType, typeFilter)
                && matchesFilter(entityType, entityFilter)
                && matchesConfidence(confidence, confidenceFilter)) {
            filteredInsights.add(insight);
        }
    }

    double averageConfidence = 0.0;

    if (!aiInsightList.isEmpty()) {
        averageConfidence = totalConfidence / aiInsightList.size();
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>AI Insights - AgriLink LK</title>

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
                radial-gradient(circle at bottom right, rgba(124, 58, 237, 0.12), transparent 28%),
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
                linear-gradient(135deg, rgba(88, 28, 135, 0.95), rgba(22, 163, 74, 0.92));
            border-radius: 28px;
            padding: 30px;
            color: white;
            box-shadow: 0 18px 40px rgba(88, 28, 135, 0.22);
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
            color: #ede9fe;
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
            background: #ede9fe;
            color: #6d28d9;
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
            background: #f5f3ff;
            color: #6d28d9;
            border: 1px solid #ddd6fe;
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
            grid-template-columns: 2fr 1fr 1fr 1fr auto auto;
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
            border-color: #8b5cf6;
            box-shadow: 0 0 0 4px rgba(139, 92, 246, 0.12);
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

        .insight-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 18px;
        }

        .insight-card {
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 20px;
            box-shadow: 0 10px 22px rgba(15, 23, 42, 0.05);
            transition: 0.2s ease;
        }

        .insight-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.09);
        }

        .insight-top {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            align-items: flex-start;
            margin-bottom: 14px;
        }

        .icon-box {
            width: 52px;
            height: 52px;
            border-radius: 18px;
            background: #f5f3ff;
            color: #6d28d9;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            flex-shrink: 0;
        }

        .insight-title {
            margin: 0;
            color: #111827;
            font-size: 16px;
            font-weight: 950;
            line-height: 1.4;
        }

        .insight-message {
            background: #f9fafb;
            border: 1px solid #f3f4f6;
            border-radius: 16px;
            padding: 14px;
            color: #374151;
            font-size: 14px;
            line-height: 1.7;
            min-height: 90px;
            margin-bottom: 14px;
        }

        .insight-value {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 16px;
            padding: 13px;
            color: #047857;
            font-size: 14px;
            font-weight: 950;
            margin-bottom: 14px;
        }

        .confidence-box {
            margin-bottom: 14px;
        }

        .confidence-top {
            display: flex;
            justify-content: space-between;
            color: #374151;
            font-size: 13px;
            font-weight: 900;
            margin-bottom: 8px;
        }

        .progress {
            height: 10px;
            border-radius: 999px;
            background: #f3f4f6;
            overflow: hidden;
        }

        .progress-fill {
            height: 100%;
            border-radius: 999px;
        }

        .confidence-high {
            background: #22c55e;
        }

        .confidence-medium {
            background: #f59e0b;
        }

        .confidence-low {
            background: #ef4444;
        }

        .meta-list {
            display: flex;
            flex-direction: column;
            gap: 8px;
            color: #6b7280;
            font-size: 12px;
        }

        .meta-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            padding-bottom: 8px;
            border-bottom: 1px solid #f3f4f6;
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
            color: #111827;
            font-weight: 800;
            text-align: right;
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

        .badge-purple {
            background: #ede9fe;
            color: #5b21b6;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .entity-green {
            background: #dcfce7;
            color: #166534;
        }

        .entity-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .entity-purple {
            background: #ede9fe;
            color: #5b21b6;
        }

        .entity-gray {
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

            .insight-grid {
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

            .insight-grid {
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
            --agrilink-purple: #7c3aed;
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
            grid-template-columns: 2fr 1fr 1fr 1fr auto auto;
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

        .insight-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 18px;
        }

        .insight-card {
            height: 100%;
            border-radius: 22px;
        }

        .progress {
            height: 10px;
            border-radius: 999px;
            overflow: hidden;
        }

        @media (max-width: 1249.98px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .insight-grid {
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
            .insight-grid {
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

            .insight-card {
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
                    <div class="hero-badge">🤖 AI Insights</div>
                    <h1>Smart Farm Insights</h1>
                    <p>
                        Welcome, <%= fullName %>. View AI predictions, restock suggestions,
                        product demand alerts, trend messages, and system recommendations.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=products">
                        <i class="bi bi-basket2"></i> Products
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=lowStock">
                        <i class="bi bi-exclamation-triangle"></i> Low Stock
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">🤖</div>
                <div class="stat-title">All Insights</div>
                <div class="stat-value"><%= aiInsightList.size() %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🥬</div>
                <div class="stat-title">Product Insights</div>
                <div class="stat-value"><%= productInsightCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">👨‍🌾</div>
                <div class="stat-title">Farmer Insights</div>
                <div class="stat-value"><%= farmerInsightCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">⚙️</div>
                <div class="stat-title">System Insights</div>
                <div class="stat-value"><%= systemInsightCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">High Confidence</div>
                <div class="stat-value"><%= highConfidenceCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">📊</div>
                <div class="stat-title">Avg Confidence</div>
                <div class="stat-value" style="font-size:20px;">
                    <%= String.format(Locale.US, "%.1f", averageConfidence) %>%
                </div>
            </div>
        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 class="panel-title">AI Insight List</h2>
                    <p class="panel-subtitle">
                        Showing predictions generated for your farmer account and products.
                    </p>
                </div>

                <div class="count-pill">
                    🔎 Showing <%= filteredInsights.size() %> of <%= aiInsightList.size() %>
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
                    <input type="hidden" name="action" value="aiInsights">

                    <div>
                        <label><i class="bi bi-search"></i> Search</label>
                        <input type="text"
                               name="keyword"
                               value="<%= safe(keyword) %>"
                               placeholder="Search prediction type, message, value...">
                    </div>

                    <div>
                        <label>Entity Type</label>
                        <select name="entityType">
                            <option value="">All Entities</option>
                            <option value="PRODUCT" <%= "PRODUCT".equalsIgnoreCase(entityFilter) ? "selected" : "" %>>
                                PRODUCT
                            </option>
                            <option value="FARMER" <%= "FARMER".equalsIgnoreCase(entityFilter) ? "selected" : "" %>>
                                FARMER
                            </option>
                            <option value="SYSTEM" <%= "SYSTEM".equalsIgnoreCase(entityFilter) ? "selected" : "" %>>
                                SYSTEM
                            </option>
                        </select>
                    </div>

                    <div>
                        <label>Prediction Type</label>
                        <select name="predictionType">
                            <option value="">All Types</option>
                            <option value="RESTOCK" <%= "RESTOCK".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                RESTOCK
                            </option>
                            <option value="DEMAND" <%= "DEMAND".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                DEMAND
                            </option>
                            <option value="SALES_TREND" <%= "SALES_TREND".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                SALES TREND
                            </option>
                            <option value="FAST_MOVING" <%= "FAST_MOVING".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                FAST MOVING
                            </option>
                            <option value="SLOW_MOVING" <%= "SLOW_MOVING".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                SLOW MOVING
                            </option>
                            <option value="LOW_STOCK" <%= "LOW_STOCK".equalsIgnoreCase(typeFilter) ? "selected" : "" %>>
                                LOW STOCK
                            </option>
                        </select>
                    </div>

                    <div>
                        <label>Confidence</label>
                        <select name="confidence">
                            <option value="">All Confidence</option>
                            <option value="HIGH" <%= "HIGH".equalsIgnoreCase(confidenceFilter) ? "selected" : "" %>>
                                HIGH 80%+
                            </option>
                            <option value="MEDIUM" <%= "MEDIUM".equalsIgnoreCase(confidenceFilter) ? "selected" : "" %>>
                                MEDIUM 50%-79%
                            </option>
                            <option value="LOW" <%= "LOW".equalsIgnoreCase(confidenceFilter) ? "selected" : "" %>>
                                LOW BELOW 50%
                            </option>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        Search
                    </button>

                    <a href="<%= contextPath %>/farmer?action=aiInsights" class="btn btn-gray">
                        Reset
                    </a>
                </form>
            </div>

            <div class="insight-grid">

                <% if (filteredInsights.isEmpty()) { %>

                    <div class="empty-state">
                        <div class="empty-icon">🤖</div>
                        <div class="empty-title">No AI Insights Found</div>
                        <div class="empty-text">
                            AI insights will appear here after predictions are generated.
                        </div>
                    </div>

                <% } else { %>

                    <%
                        for (Map<String, Object> insight : filteredInsights) {
                            int predictionId = getInt(insight, "prediction_id");
                            int entityId = getInt(insight, "entity_id");

                            String predictionType = getString(insight, "prediction_type");
                            String entityType = getString(insight, "entity_type");
                            String predictionMessage = getString(insight, "prediction_message");
                            String predictedValue = getString(insight, "predicted_value");

                            double confidence = getDouble(insight, "confidence_score");

                            int confidenceWidth = (int) Math.round(confidence);

                            if (confidenceWidth < 0) {
                                confidenceWidth = 0;
                            }

                            if (confidenceWidth > 100) {
                                confidenceWidth = 100;
                            }
                    %>

                        <div class="insight-card">

                            <div class="insight-top">
                                <div class="icon-box">
                                    <%= insightIcon(predictionType) %>
                                </div>

                                <div>
                                    <h3 class="insight-title">
                                        <%= typeText(predictionType) %>
                                    </h3>

                                    <span class="badge <%= badgeClass(predictionType) %>">
                                        <%= typeText(predictionType) %>
                                    </span>
                                </div>
                            </div>

                            <div class="insight-message">
                                <%= predictionMessage.trim().isEmpty()
                                        ? "No prediction message available."
                                        : safe(predictionMessage) %>
                            </div>

                            <div class="insight-value">
                                Predicted Value:
                                <%= predictedValue.trim().isEmpty()
                                        ? "N/A"
                                        : safe(predictedValue) %>
                            </div>

                            <div class="confidence-box">
                                <div class="confidence-top">
                                    <span><%= confidenceText(confidence) %></span>
                                    <span><%= String.format(Locale.US, "%.1f", confidence) %>%</span>
                                </div>

                                <div class="progress">
                                    <div class="progress-fill <%= confidenceClass(confidence) %>"
                                         style="width:<%= confidenceWidth %>%;"></div>
                                </div>
                            </div>

                            <div class="meta-list">
                                <div class="meta-row">
                                    <span>Prediction ID</span>
                                    <span>#<%= predictionId %></span>
                                </div>

                                <div class="meta-row">
                                    <span>Entity Type</span>
                                    <span class="badge <%= entityClass(entityType) %>">
                                        <%= typeText(entityType) %>
                                    </span>
                                </div>

                                <div class="meta-row">
                                    <span>Entity ID</span>
                                    <span>#<%= entityId %></span>
                                </div>

                                <div class="meta-row">
                                    <span>Created At</span>
                                    <span><%= safe(dateText(insight.get("created_at"))) %></span>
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