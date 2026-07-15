<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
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

    private boolean blank(Object value) {
        return value == null || value.toString().trim().length() == 0;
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

        if ("PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("ACCEPTED".equals(status)) {
            return "badge-blue";
        }

        if ("OUT_FOR_DELIVERY".equals(status)) {
            return "badge-purple";
        }

        if ("DELIVERED".equals(status) || "PAID".equals(status)) {
            return "badge-green";
        }

        if ("REJECTED".equals(status)
                || "CANCELLED".equals(status)
                || "FAILED".equals(status)
                || "REFUNDED".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String statusText(String status) {
        if (status == null || status.trim().length() == 0) {
            return "PENDING";
        }

        return status.trim().replace("_", " ").toUpperCase();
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

    Map<String, Object> order = null;
    List<Map<String, Object>> orderItemList = null;

    try {
        order = (Map<String, Object>) request.getAttribute("order");
        orderItemList = (List<Map<String, Object>>) request.getAttribute("orderItemList");
    } catch (Exception e) {
        order = null;
        orderItemList = null;
    }

    if (order == null || order.isEmpty() || orderItemList == null) {
        response.sendRedirect(contextPath + "/farmer?action=orders");
        return;
    }

    String fullName = session.getAttribute("fullName") == null
            ? "Farmer"
            : session.getAttribute("fullName").toString();

    if (fullName.trim().length() == 0) {
        fullName = "Farmer";
    }

    int orderId = getInt(order, "order_id");
    String orderNo = getString(order, "order_no");
    String orderStatus = getString(order, "order_status");
    String paymentStatus = getString(order, "payment_status");
    String paymentMethod = getString(order, "payment_method");

    String buyerName = getString(order, "buyer_name");
    String buyerEmail = getString(order, "buyer_email");
    String buyerPhone = getString(order, "buyer_phone");

    String deliveryAddress = getString(order, "delivery_address");
    String district = getString(order, "district");
    String city = getString(order, "city");
    String notes = getString(order, "notes");

    int farmerItemCount = getInt(order, "farmer_item_count");
    double farmerOrderTotal = getDouble(order, "farmer_order_total");

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    String view = request.getParameter("view");

    if (view == null || view.trim().length() == 0) {
        view = "buyer";
    }

    if (!"buyer".equalsIgnoreCase(view)
            && !"payment".equalsIgnoreCase(view)
            && !"info".equalsIgnoreCase(view)) {
        view = "buyer";
    }

    int pendingItems = 0;
    int acceptedItems = 0;
    int deliveredItems = 0;
    int rejectedItems = 0;

    for (Map<String, Object> item : orderItemList) {
        String itemStatus = getString(item, "item_status");

        if ("PENDING".equalsIgnoreCase(itemStatus)) {
            pendingItems++;
        } else if ("ACCEPTED".equalsIgnoreCase(itemStatus)) {
            acceptedItems++;
        } else if ("DELIVERED".equalsIgnoreCase(itemStatus)) {
            deliveredItems++;
        } else if ("REJECTED".equalsIgnoreCase(itemStatus)) {
            rejectedItems++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Order Details - AgriLink LK</title>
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
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.13), transparent 30%),
                radial-gradient(circle at bottom right, rgba(59, 130, 246, 0.09), transparent 28%),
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
                linear-gradient(135deg, rgba(6, 78, 59, 0.96), rgba(22, 163, 74, 0.92)),
                url("https://images.unsplash.com/photo-1581093458791-9d15482442f6?auto=format&fit=crop&w=1400&q=80");
            background-size: cover;
            background-position: center;
            border-radius: 26px;
            padding: 28px;
            color: white;
            box-shadow: 0 16px 35px rgba(6, 95, 70, 0.22);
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
            background: rgba(255, 255, 255, 0.14);
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 18px;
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

        .hero h1 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
        }

        .hero p {
            margin: 8px 0 0;
            color: #dcfce7;
            font-size: 14px;
            line-height: 1.55;
            max-width: 740px;
        }

        .hero-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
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

        .btn-green {
            background: #16a34a;
            color: white;
        }

        .btn-green:hover {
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

        .btn-purple {
            background: #7c3aed;
            color: white;
        }

        .btn-purple:hover {
            background: #6d28d9;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 14px;
            margin-bottom: 20px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.95);
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 16px;
            box-shadow: 0 12px 25px rgba(15, 23, 42, 0.055);
            min-height: 125px;
        }

        .stat-icon {
            width: 40px;
            height: 40px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #dcfce7;
            color: #047857;
            font-size: 19px;
            margin-bottom: 10px;
        }

        .stat-title {
            color: #6b7280;
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .stat-value {
            margin-top: 5px;
            color: #111827;
            font-size: 23px;
            font-weight: 950;
            letter-spacing: -0.5px;
        }

        .stat-money {
            font-size: 18px;
            line-height: 1.3;
        }

        .content-grid {
            display: grid;
            grid-template-columns: 1.3fr 0.7fr;
            gap: 20px;
            align-items: start;
        }

        .panel {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
            margin-bottom: 20px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 14px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .panel-title {
            margin: 0;
            font-size: 20px;
            color: #111827;
            letter-spacing: -0.35px;
        }

        .panel-subtitle {
            margin: 5px 0 0;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .message {
            padding: 12px 14px;
            border-radius: 15px;
            font-size: 13px;
            font-weight: 800;
            margin-bottom: 16px;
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

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 5px 9px;
            border-radius: 999px;
            font-size: 10px;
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

        .badge-blue {
            background: #dbeafe;
            color: #1e40af;
        }

        .badge-purple {
            background: #ede9fe;
            color: #5b21b6;
        }

        .badge-red {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border-radius: 18px;
            border: 1px solid #e5e7eb;
        }

        table {
            width: 100%;
            min-width: 900px;
            border-collapse: collapse;
            background: white;
        }

        th {
            background: #f0fdf4;
            color: #166534;
            padding: 12px 12px;
            text-align: left;
            border-bottom: 1px solid #d1fae5;
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            white-space: nowrap;
        }

        td {
            padding: 13px 12px;
            border-bottom: 1px solid #f3f4f6;
            color: #374151;
            font-size: 13px;
            vertical-align: top;
        }

        tr:hover {
            background: #fafafa;
        }

        tr:last-child td {
            border-bottom: none;
        }

        .product-name {
            color: #111827;
            font-weight: 950;
            font-size: 14px;
        }

        .small-text {
            color: #6b7280;
            font-size: 11px;
            line-height: 1.65;
        }

        .main-amount {
            color: #047857;
            font-weight: 950;
            font-size: 14px;
        }

        .action-stack {
            display: flex;
            flex-direction: column;
            gap: 7px;
        }

        .action-stack .btn {
            width: 125px;
            min-width: 125px;
            height: 32px;
            padding: 0;
            font-size: 11px;
            border-radius: 11px;
        }

        .detail-page-buttons {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 9px;
            margin-bottom: 14px;
        }

        .detail-page-btn {
            text-decoration: none;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 10px 8px;
            border-radius: 14px;
            border: 1px solid #bbf7d0;
            background: #ffffff;
            color: #047857;
            font-size: 11px;
            font-weight: 950;
            transition: 0.2s ease;
            text-align: center;
            min-height: 42px;
        }

        .detail-page-btn:hover {
            background: #ecfdf5;
            transform: translateY(-1px);
        }

        .detail-page-btn.active {
            background: #16a34a;
            color: white;
            border-color: #16a34a;
            box-shadow: 0 10px 22px rgba(22, 163, 74, 0.20);
        }

        .info-list {
            display: flex;
            flex-direction: column;
            gap: 11px;
        }

        .info-row {
            display: grid;
            grid-template-columns: 120px 1fr;
            gap: 10px;
            padding-bottom: 11px;
            border-bottom: 1px solid #f3f4f6;
        }

        .info-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .info-label {
            color: #6b7280;
            font-size: 11px;
            font-weight: 900;
            text-transform: uppercase;
        }

        .info-value {
            color: #111827;
            font-size: 13px;
            font-weight: 700;
            line-height: 1.5;
            word-break: break-word;
        }

        .summary-card {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 18px;
            padding: 16px;
        }

        .summary-title {
            font-size: 13px;
            font-weight: 950;
            color: #166534;
            margin-bottom: 10px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            gap: 14px;
            padding: 8px 0;
            border-bottom: 1px solid #bbf7d0;
            font-size: 13px;
        }

        .summary-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .summary-row span:first-child {
            color: #4b5563;
            font-weight: 700;
        }

        .summary-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
        }

        .summary-total {
            font-size: 16px;
            color: #047857 !important;
        }

        .empty-state {
            text-align: center;
            padding: 42px 20px;
            color: #6b7280;
        }

        .empty-icon {
            font-size: 48px;
            margin-bottom: 12px;
        }

        .empty-title {
            color: #111827;
            font-size: 18px;
            font-weight: 950;
            margin-bottom: 6px;
        }

        @media (max-width: 1200px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .content-grid {
                grid-template-columns: 1fr;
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

            .info-row {
                grid-template-columns: 1fr;
            }

            .detail-page-buttons {
                grid-template-columns: 1fr;
            }
        }
        
        /* ===== FIX RIGHT SIDE BUYER / PAYMENT / ORDER DETAILS WIDTH ===== */

.content-grid {
    grid-template-columns: minmax(0, 1fr) minmax(380px, 430px) !important;
    align-items: start !important;
}

.content-grid aside {
    width: 100% !important;
    min-width: 380px !important;
}

.detail-page-buttons {
    grid-template-columns: repeat(3, minmax(0, 1fr)) !important;
}

.detail-page-btn {
    min-height: 46px !important;
    padding: 10px 8px !important;
    font-size: 11px !important;
    line-height: 1.2 !important;
}

/* Important fix */
.info-row {
    grid-template-columns: 1fr !important;
    gap: 5px !important;
    padding-bottom: 13px !important;
}

.info-label {
    font-size: 11px !important;
    color: #6b7280 !important;
}

.info-value {
    font-size: 14px !important;
    font-weight: 800 !important;
    line-height: 1.5 !important;
    word-break: normal !important;
    overflow-wrap: break-word !important;
    white-space: normal !important;
}

/* Payment summary also fix */
.summary-row {
    align-items: flex-start !important;
}

.summary-row span:first-child {
    min-width: 120px !important;
}

.summary-row span:last-child {
    word-break: normal !important;
    overflow-wrap: break-word !important;
}

/* Tablet size */
@media (max-width: 1200px) {
    .content-grid {
        grid-template-columns: 1fr !important;
    }

    .content-grid aside {
        min-width: 0 !important;
        width: 100% !important;
    }
}

/* Mobile size */
@media (max-width: 768px) {
    .detail-page-buttons {
        grid-template-columns: 1fr !important;
    }

    .content-grid aside {
        min-width: 0 !important;
    }

    .info-row {
        grid-template-columns: 1fr !important;
    }
}
    
        /* ===== Bootstrap 5 responsive enhancement ===== */
        :root {
            --sidebar-width: 270px;
            --agrilink-green: #16a34a;
            --agrilink-dark-green: #047857;
            --agrilink-page-bg: #f5f7fb;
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
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 14px;
        }

        .stat-card {
            height: 100%;
            border-radius: 22px;
        }

        .content-grid {
            display: grid !important;
            grid-template-columns: minmax(0, 1fr) minmax(380px, 430px) !important;
            gap: 20px !important;
            align-items: start !important;
        }

        .content-grid > section,
        .content-grid > aside {
            min-width: 0;
        }

        .content-grid aside {
            width: 100% !important;
            min-width: 380px !important;
        }

        .panel {
            border-radius: 24px;
        }

        .detail-page-buttons {
            display: grid !important;
            grid-template-columns: repeat(3, minmax(0, 1fr)) !important;
            gap: 9px !important;
        }

        .detail-page-btn {
            min-height: 46px !important;
            padding: 10px 8px !important;
            border-radius: 14px !important;
            font-size: 11px !important;
            line-height: 1.2 !important;
        }

        .info-row {
            display: grid !important;
            grid-template-columns: 1fr !important;
            gap: 5px !important;
            padding-bottom: 13px !important;
        }

        .info-value {
            font-size: 14px !important;
            font-weight: 800 !important;
            line-height: 1.5 !important;
            word-break: normal !important;
            overflow-wrap: break-word !important;
            white-space: normal !important;
        }

        .summary-row {
            align-items: flex-start !important;
        }

        .summary-row span:first-child {
            min-width: 120px !important;
        }

        .summary-row span:last-child {
            overflow-wrap: break-word !important;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
        }

        .action-stack .btn {
            border-radius: 11px;
            font-weight: 800;
        }

        @media (max-width: 1199.98px) {
            .stats-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }

            .content-grid {
                grid-template-columns: 1fr !important;
            }

            .content-grid aside {
                width: 100% !important;
                min-width: 0 !important;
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

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .detail-page-buttons {
                grid-template-columns: 1fr !important;
            }

            .content-grid aside {
                min-width: 0 !important;
            }

            .summary-row {
                flex-direction: column;
                gap: 4px;
            }

            .summary-row span:first-child {
                min-width: 0 !important;
            }

            .summary-row span:last-child {
                text-align: left !important;
            }

            .action-stack .btn {
                width: 100% !important;
                min-width: 0 !important;
            }
        }

        @media (max-width: 479.98px) {
            .page-wrapper {
                padding-left: 10px !important;
                padding-right: 10px !important;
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
                    <div class="hero-badge">📦 Order Details</div>
                    <h1><%= blank(orderNo) ? "Order Details" : safe(orderNo) %></h1>
                    <p>
                        Welcome, <%= safe(fullName) %>. Manage this order's product items,
                        buyer information, payment status, and delivery details.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=orders">
                        <i class="bi bi-arrow-left"></i> Back to Orders
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=deliveries">
                        <i class="bi bi-truck"></i> Deliveries
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>
                </div>
            </div>
        </section>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">🥬</div>
                <div class="stat-title">Your Items</div>
                <div class="stat-value"><%= farmerItemCount %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">⏳</div>
                <div class="stat-title">Pending</div>
                <div class="stat-value"><%= pendingItems %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div class="stat-title">Accepted</div>
                <div class="stat-value"><%= acceptedItems %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🏁</div>
                <div class="stat-title">Delivered</div>
                <div class="stat-value"><%= deliveredItems %></div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">💰</div>
                <div class="stat-title">Your Amount</div>
                <div class="stat-value stat-money">
                    Rs. <%= String.format(Locale.US, "%,.2f", farmerOrderTotal) %>
                </div>
            </div>
        </section>

        <div class="content-grid">

            <section class="panel">

                <div class="panel-header">
                    <div>
                        <h2 class="panel-title">Order Items</h2>
                        <p class="panel-subtitle">
                            Accept, reject, or mark your product items as delivered.
                        </p>
                    </div>

                    <div>
                        <span class="badge <%= badgeClass(orderStatus) %>">
                            <%= statusText(orderStatus) %>
                        </span>
                    </div>
                </div>

                <% if ("item_updated".equals(success)) { %>
                    <div class="message message-success">
                        Order item status updated successfully.
                    </div>
                <% } else if (success != null) { %>
                    <div class="message message-success">
                        Action completed successfully.
                    </div>
                <% } %>

                <% if ("invalid_item".equals(error)) { %>
                    <div class="message message-error">
                        Invalid order item.
                    </div>
                <% } else if ("invalid_status".equals(error)) { %>
                    <div class="message message-error">
                        Invalid item status.
                    </div>
                <% } else if ("item_update_failed".equals(error)) { %>
                    <div class="message message-error">
                        Item status update failed. Please try again.
                    </div>
                <% } else if (error != null) { %>
                    <div class="message message-error">
                        Something went wrong. Please try again.
                    </div>
                <% } %>

                <div class="table-wrap">
                    <table>
                        <thead>
                        <tr>
                            <th>Product</th>
                            <th>Quantity</th>
                            <th>Unit Price</th>
                            <th>Total</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                        </thead>

                        <tbody>
                        <% if (orderItemList.isEmpty()) { %>
                            <tr>
                                <td colspan="6">
                                    <div class="empty-state">
                                        <div class="empty-icon">📭</div>
                                        <div class="empty-title">No Items Found</div>
                                        <div class="small-text">No product items are available for this order.</div>
                                    </div>
                                </td>
                            </tr>
                        <% } else { %>

                            <%
                                for (Map<String, Object> item : orderItemList) {
                                    int orderItemId = getInt(item, "order_item_id");
                                    int productId = getInt(item, "product_id");
                                    String productName = getString(item, "product_name");
                                    String currentProductName = getString(item, "current_product_name");
                                    String unitType = getString(item, "unit_type");
                                    String itemStatus = getString(item, "item_status");
                                    double itemQuantity = getDouble(item, "quantity");
                            %>

                                <tr>
                                    <td>
                                        <div class="product-name">
                                            <%= blank(productName) ? "Product" : safe(productName) %>
                                        </div>
                                        <div class="small-text">
                                            Product ID: #<%= productId %><br>
                                            Current Name:
                                            <%= blank(currentProductName) ? safe(productName) : safe(currentProductName) %>
                                        </div>
                                    </td>

                                    <td>
                                        <div class="main-amount">
                                            <%= String.format(Locale.US, "%,.2f", itemQuantity) %>
                                            <%= safe(unitType) %>
                                        </div>
                                    </td>

                                    <td>
                                        Rs. <%= money(item.get("unit_price")) %>
                                    </td>

                                    <td>
                                        <div class="main-amount">
                                            Rs. <%= money(item.get("total_price")) %>
                                        </div>
                                    </td>

                                    <td>
                                        <span class="badge <%= badgeClass(itemStatus) %>">
                                            <%= statusText(itemStatus) %>
                                        </span>
                                    </td>

                                    <td>
                                        <div class="action-stack">

                                            <% if ("PENDING".equalsIgnoreCase(itemStatus)) { %>

                                                <a class="btn btn-green"
                                                   href="<%= contextPath %>/farmer?action=acceptItem&amp;orderItemId=<%= orderItemId %>&amp;orderId=<%= orderId %>&amp;view=<%= safe(view) %>"
                                                   onclick="return confirm('Accept this item?');">
                                                    Accept
                                                </a>

                                                <a class="btn btn-red"
                                                   href="<%= contextPath %>/farmer?action=rejectItem&amp;orderItemId=<%= orderItemId %>&amp;orderId=<%= orderId %>&amp;view=<%= safe(view) %>"
                                                   onclick="return confirm('Reject this item?');">
                                                    Reject
                                                </a>

                                            <% } else if ("ACCEPTED".equalsIgnoreCase(itemStatus)
                                                    || "OUT_FOR_DELIVERY".equalsIgnoreCase(itemStatus)) { %>

                                                <a class="btn btn-purple"
                                                   href="<%= contextPath %>/farmer?action=deliveredItem&amp;orderItemId=<%= orderItemId %>&amp;orderId=<%= orderId %>&amp;view=<%= safe(view) %>"
                                                   onclick="return confirm('Mark this item as delivered?');">
                                                    Mark Delivered
                                                </a>

                                                <a class="btn btn-red"
                                                   href="<%= contextPath %>/farmer?action=rejectItem&amp;orderItemId=<%= orderItemId %>&amp;orderId=<%= orderId %>&amp;view=<%= safe(view) %>"
                                                   onclick="return confirm('Reject this item?');">
                                                    Reject
                                                </a>

                                            <% } else if ("DELIVERED".equalsIgnoreCase(itemStatus)) { %>

                                                <span class="badge badge-green">
                                                    Completed
                                                </span>

                                            <% } else if ("REJECTED".equalsIgnoreCase(itemStatus)) { %>

                                                <span class="badge badge-red">
                                                    Rejected
                                                </span>

                                            <% } else { %>

                                                <span class="badge badge-gray">
                                                    No Action
                                                </span>

                                            <% } %>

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

            <aside>

                <div class="detail-page-buttons">
                    <a class="detail-page-btn <%= "buyer".equalsIgnoreCase(view) ? "active" : "" %>"
                       href="<%= contextPath %>/farmer?action=orderDetails&amp;orderId=<%= orderId %>&amp;view=buyer">
                        <i class="bi bi-person"></i> Buyer
                    </a>

                    <a class="detail-page-btn <%= "payment".equalsIgnoreCase(view) ? "active" : "" %>"
                       href="<%= contextPath %>/farmer?action=orderDetails&amp;orderId=<%= orderId %>&amp;view=payment">
                        <i class="bi bi-credit-card"></i> Payment
                    </a>

                    <a class="detail-page-btn <%= "info".equalsIgnoreCase(view) ? "active" : "" %>"
                       href="<%= contextPath %>/farmer?action=orderDetails&amp;orderId=<%= orderId %>&amp;view=info">
                        <i class="bi bi-box-seam"></i> Order Info
                    </a>
                </div>

                <% if ("buyer".equalsIgnoreCase(view)) { %>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Buyer Details</h2>
                                <p class="panel-subtitle">
                                    Contact and delivery information.
                                </p>
                            </div>
                        </div>

                        <div class="info-list">
                            <div class="info-row">
                                <div class="info-label">Buyer</div>
                                <div class="info-value"><%= blank(buyerName) ? "-" : safe(buyerName) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Email</div>
                                <div class="info-value"><%= blank(buyerEmail) ? "-" : safe(buyerEmail) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Phone</div>
                                <div class="info-value"><%= blank(buyerPhone) ? "-" : safe(buyerPhone) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">District</div>
                                <div class="info-value"><%= blank(district) ? "-" : safe(district) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">City</div>
                                <div class="info-value"><%= blank(city) ? "-" : safe(city) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Address</div>
                                <div class="info-value"><%= blank(deliveryAddress) ? "-" : safe(deliveryAddress) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Notes</div>
                                <div class="info-value"><%= blank(notes) ? "-" : safe(notes) %></div>
                            </div>
                        </div>
                    </section>

                <% } else if ("payment".equalsIgnoreCase(view)) { %>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Payment Summary</h2>
                                <p class="panel-subtitle">
                                    Order payment and farmer amount.
                                </p>
                            </div>
                        </div>

                        <div class="summary-card">
                            <div class="summary-title">Order Payment</div>

                            <div class="summary-row">
                                <span>Payment Method</span>
                                <span><%= blank(paymentMethod) ? "-" : safe(paymentMethod) %></span>
                            </div>

                            <div class="summary-row">
                                <span>Payment Status</span>
                                <span>
                                    <span class="badge <%= badgeClass(paymentStatus) %>">
                                        <%= statusText(paymentStatus) %>
                                    </span>
                                </span>
                            </div>

                            <div class="summary-row">
                                <span>Order Total</span>
                                <span>Rs. <%= money(order.get("total_amount")) %></span>
                            </div>

                            <div class="summary-row">
                                <span>Delivery Fee</span>
                                <span>Rs. <%= money(order.get("delivery_fee")) %></span>
                            </div>

                            <div class="summary-row">
                                <span>Discount</span>
                                <span>Rs. <%= money(order.get("discount")) %></span>
                            </div>

                            <div class="summary-row">
                                <span>Grand Total</span>
                                <span>Rs. <%= money(order.get("grand_total")) %></span>
                            </div>

                            <div class="summary-row">
                                <span>Your Amount</span>
                                <span class="summary-total">
                                    Rs. <%= money(order.get("farmer_order_total")) %>
                                </span>
                            </div>
                        </div>
                    </section>

                <% } else if ("info".equalsIgnoreCase(view)) { %>

                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h2 class="panel-title">Order Info</h2>
                                <p class="panel-subtitle">
                                    Basic order details.
                                </p>
                            </div>
                        </div>

                        <div class="info-list">
                            <div class="info-row">
                                <div class="info-label">Order No</div>
                                <div class="info-value"><%= blank(orderNo) ? "-" : safe(orderNo) %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Order ID</div>
                                <div class="info-value">#<%= orderId %></div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Order Status</div>
                                <div class="info-value">
                                    <span class="badge <%= badgeClass(orderStatus) %>">
                                        <%= statusText(orderStatus) %>
                                    </span>
                                </div>
                            </div>

                            <div class="info-row">
                                <div class="info-label">Created At</div>
                                <div class="info-value">
                                    <%= safe(dateText(order.get("created_at"))) %>
                                </div>
                            </div>
                        </div>
                    </section>

                <% } %>

            </aside>

        </div>

    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>