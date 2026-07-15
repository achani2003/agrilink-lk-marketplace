<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.HashMap"%>
<%@page import="com.agrilink.util.DBConnection"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.ResultSetMetaData"%>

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

    private String getString(Map<String, Object> map, String key) {
        if (map == null || key == null) {
            return "";
        }

        Object value = map.get(key);
        return value == null ? "" : value.toString();
    }

    private int getInt(Map<String, Object> map, String key) {
        try {
            if (map == null || key == null) {
                return 0;
            }

            Object value = map.get(key);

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


    private int parseInt(Object value) {
        try {
            if (value == null) {
                return 0;
            }

            if (value instanceof Number) {
                return ((Number) value).intValue();
            }

            String text = value.toString();

            if (text == null || text.trim().isEmpty()) {
                return 0;
            }

            return Integer.parseInt(text.trim());
        } catch (Exception e) {
            return 0;
        }
    }

    private int getSessionInt(javax.servlet.http.HttpSession session, String name) {
        if (session == null || name == null) {
            return 0;
        }

        return parseInt(session.getAttribute(name));
    }

    private Object getObjectValue(Object object, String methodName) {
        if (object == null || methodName == null) {
            return null;
        }

        try {
            return object.getClass().getMethod(methodName).invoke(object);
        } catch (Exception e) {
            return null;
        }
    }

    private int getUserIdByEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return 0;
        }

        String sql = "SELECT user_id FROM users WHERE email = ? LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);
            ps.setString(1, email.trim());

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("user_id");
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return 0;
    }

    private int getUserIdFromSession(javax.servlet.http.HttpSession session) {
        if (session == null) {
            return 0;
        }

        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            userId = getSessionInt(session, "user_id");
        }

        if (userId <= 0) {
            userId = getSessionInt(session, "id");
        }

        if (userId > 0) {
            session.setAttribute("userId", userId);
            session.setAttribute("user_id", userId);
            return userId;
        }

        Object loggedUser = session.getAttribute("loggedUser");

        if (loggedUser instanceof Map) {
            Map map = (Map) loggedUser;

            Object value = map.get("userId");

            if (value == null) {
                value = map.get("user_id");
            }

            if (value == null) {
                value = map.get("id");
            }

            userId = parseInt(value);

            if (userId > 0) {
                session.setAttribute("userId", userId);
                session.setAttribute("user_id", userId);
                return userId;
            }

            Object email = map.get("email");

            if (email != null) {
                userId = getUserIdByEmail(email.toString());

                if (userId > 0) {
                    session.setAttribute("userId", userId);
                    session.setAttribute("user_id", userId);
                    return userId;
                }
            }
        }

        Object value = getObjectValue(loggedUser, "getUserId");

        if (value == null) {
            value = getObjectValue(loggedUser, "getUser_id");
        }

        if (value == null) {
            value = getObjectValue(loggedUser, "getId");
        }

        userId = parseInt(value);

        if (userId > 0) {
            session.setAttribute("userId", userId);
            session.setAttribute("user_id", userId);
            return userId;
        }

        Object email = getObjectValue(loggedUser, "getEmail");

        if (email != null) {
            userId = getUserIdByEmail(email.toString());

            if (userId > 0) {
                session.setAttribute("userId", userId);
                session.setAttribute("user_id", userId);
                return userId;
            }
        }

        return 0;
    }

    private Map<String, Object> loadFarmerFromDatabase(javax.servlet.http.HttpSession session) {
        Map<String, Object> farmer = new HashMap<String, Object>();

        int userId = getUserIdFromSession(session);

        if (userId <= 0) {
            return farmer;
        }

        String sql = "SELECT "
                + "u.user_id, u.full_name, u.email, u.phone, r.role_name AS role, u.status AS user_status, "
                + "f.farmer_id, f.farm_name, f.nic, f.district, f.city, "
                + "f.address_line, f.farm_description, f.latitude, f.longitude, "
                + "f.verification_status, f.created_at "
                + "FROM users u "
                + "INNER JOIN roles r ON u.role_id = r.role_id "
                + "LEFT JOIN farmers f ON u.user_id = f.user_id "
                + "WHERE u.user_id = ? "
                + "LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);

            rs = ps.executeQuery();

            if (rs.next()) {
                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                for (int i = 1; i <= columnCount; i++) {
                    farmer.put(metaData.getColumnLabel(i), rs.getObject(i));
                }
            }

            int farmerId = parseInt(farmer.get("farmer_id"));

            if (farmerId > 0 && session != null) {
                session.setAttribute("farmerId", farmerId);
                session.setAttribute("farmer_id", farmerId);
            }

            Object fullNameObj = farmer.get("full_name");

            if (fullNameObj != null && session != null) {
                session.setAttribute("fullName", fullNameObj.toString());
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return farmer;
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

    Map<String, Object> farmer = null;

    Object farmerObj = request.getAttribute("farmer");

    if (farmerObj instanceof Map) {
        farmer = (Map<String, Object>) farmerObj;
    }

    if (farmer == null) {
        Object profileObj = request.getAttribute("profile");

        if (profileObj instanceof Map) {
            farmer = (Map<String, Object>) profileObj;
        }
    }

    if (farmer == null) {
        Object farmerProfileObj = request.getAttribute("farmerProfile");

        if (farmerProfileObj instanceof Map) {
            farmer = (Map<String, Object>) farmerProfileObj;
        }
    }

    if (farmer == null || farmer.isEmpty()) {
        farmer = loadFarmerFromDatabase(session);
    }

    if (farmer == null) {
        farmer = new HashMap<String, Object>();
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
    String message = request.getParameter("message");

    String fullName = getString(farmer, "full_name");

    if (fullName.trim().isEmpty()) {
        Object sessionNameObj = session.getAttribute("fullName");
        fullName = sessionNameObj == null ? "Farmer" : sessionNameObj.toString();
    }

    String email = getString(farmer, "email");
    String phone = getString(farmer, "phone");
    String farmName = getString(farmer, "farm_name");
    String nic = getString(farmer, "nic");
    String district = getString(farmer, "district");
    String city = getString(farmer, "city");
    String addressLine = getString(farmer, "address_line");
    String farmDescription = getString(farmer, "farm_description");
    String latitude = getString(farmer, "latitude");
    String longitude = getString(farmer, "longitude");

    String userStatus = getString(farmer, "user_status");

    if (userStatus.trim().isEmpty()) {
        userStatus = "ACTIVE";
    }

    String verificationStatus = getString(farmer, "verification_status");

    if (verificationStatus.trim().isEmpty()) {
        verificationStatus = "PENDING";
    }

    String createdAt = getString(farmer, "created_at");

    int farmerId = getInt(farmer, "farmer_id");

    if (farmerId <= 0) {
        Object farmerIdObj = session.getAttribute("farmerId");

        try {
            if (farmerIdObj != null) {
                farmerId = Integer.parseInt(farmerIdObj.toString());
            }
        } catch (Exception e) {
            farmerId = 0;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Farmer Profile - AgriLink LK</title>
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
                radial-gradient(circle at top left, rgba(34, 197, 94, 0.16), transparent 30%),
                radial-gradient(circle at bottom right, rgba(37, 99, 235, 0.10), transparent 28%),
                #f4f7fb;
            color: #0f172a;
        }

        .farmer-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 24px 32px;
        }

        .hero {
            background:
                radial-gradient(circle at 96% 15%, rgba(255, 255, 255, 0.20), transparent 18%),
                linear-gradient(110deg, rgba(120, 45, 45, 0.96) 0%, rgba(72, 94, 61, 0.94) 45%, rgba(22, 163, 74, 0.96) 100%),
                url("https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=1400&q=80");
            background-size: cover;
            background-position: center;
            border-radius: 30px;
            padding: 32px 36px;
            color: white;
            box-shadow: 0 22px 48px rgba(15, 23, 42, 0.16);
            margin-bottom: 24px;
            position: relative;
            overflow: hidden;
        }

        .hero::after {
            content: "";
            width: 250px;
            height: 250px;
            position: absolute;
            right: -35px;
            top: -55px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.16);
        }

        .hero-content {
            position: relative;
            z-index: 2;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 15px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.23);
            font-size: 12px;
            font-weight: 900;
            margin-bottom: 17px;
        }

        .hero h1 {
            margin: 0;
            font-size: 39px;
            line-height: 1.12;
            letter-spacing: -0.8px;
            font-weight: 950;
        }

        .hero p {
            margin: 12px 0 0;
            color: #f0fdf4;
            font-size: 15px;
            line-height: 1.58;
            max-width: 820px;
            font-weight: 500;
        }

        .hero-actions {
            display: flex;
            gap: 11px;
            flex-wrap: wrap;
            margin-top: 23px;
        }

        .btn {
            border: none;
            outline: none;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
            padding: 11px 15px;
            border-radius: 14px;
            font-size: 13px;
            font-weight: 900;
            cursor: pointer;
            transition: 0.22s ease;
            white-space: nowrap;
        }

        .btn:hover {
            transform: translateY(-2px);
        }

        .btn-white {
            background: white;
            color: #065f46;
            box-shadow: 0 10px 22px rgba(15, 23, 42, 0.14);
        }

        .btn-outline {
            background: rgba(255, 255, 255, 0.14);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-primary {
            background: linear-gradient(135deg, #16a34a, #22c55e);
            color: white;
            box-shadow: 0 10px 22px rgba(22, 163, 74, 0.25);
        }

        .btn-gray {
            background: #64748b;
            color: white;
        }

        .profile-grid {
            display: grid;
            grid-template-columns: 1.3fr 0.7fr;
            gap: 22px;
        }

        .panel {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid rgba(226, 232, 240, 0.95);
            border-radius: 26px;
            padding: 20px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
            margin-bottom: 22px;
        }

        .panel-header {
            margin-bottom: 18px;
        }

        .panel-title-row {
            display: flex;
            align-items: center;
            gap: 11px;
        }

        .panel-icon {
            width: 42px;
            height: 42px;
            border-radius: 15px;
            background: #dcfce7;
            color: #047857;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
            flex-shrink: 0;
        }

        .panel-title {
            margin: 0;
            font-size: 18px;
            color: #0f172a;
            letter-spacing: -0.35px;
        }

        .panel-subtitle {
            margin: 5px 0 0;
            color: #64748b;
            font-size: 12px;
            line-height: 1.45;
        }

        .message {
            padding: 12px 14px;
            border-radius: 15px;
            font-size: 13px;
            font-weight: 900;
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

        .message-warning {
            background: #ffedd5;
            color: #9a3412;
            border: 1px solid #fed7aa;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 15px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .form-group.full {
            grid-column: 1 / -1;
        }

        label {
            font-size: 12px;
            font-weight: 950;
            color: #334155;
            display: flex;
            align-items: center;
            gap: 7px;
        }

        .label-icon {
            width: 23px;
            height: 23px;
            border-radius: 8px;
            background: #ecfdf5;
            color: #047857;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
        }

        .required {
            color: #dc2626;
        }

        input,
        textarea {
            width: 100%;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            padding: 11px 12px;
            outline: none;
            font-size: 13px;
            background: white;
            color: #0f172a;
            transition: 0.2s ease;
            font-family: Arial, Helvetica, sans-serif;
        }

        textarea {
            min-height: 110px;
            resize: vertical;
            line-height: 1.55;
        }

        input:focus,
        textarea:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        input[readonly] {
            background: #f8fafc;
            color: #64748b;
            cursor: not-allowed;
        }

        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 20px;
            padding-top: 18px;
            border-top: 1px solid #e5e7eb;
        }

        .profile-card {
            text-align: center;
            border: 1px solid #d1fae5;
            background:
                radial-gradient(circle at top right, rgba(34, 197, 94, 0.12), transparent 30%),
                #f0fdf4;
            border-radius: 22px;
            padding: 18px;
            margin-bottom: 16px;
        }

        .avatar {
            width: 78px;
            height: 78px;
            border-radius: 24px;
            background: linear-gradient(135deg, #16a34a, #22c55e);
            color: white;
            font-size: 36px;
            display: flex;
            justify-content: center;
            align-items: center;
            margin: 0 auto 13px;
            box-shadow: 0 12px 25px rgba(22, 163, 74, 0.22);
        }

        .profile-name {
            font-size: 18px;
            font-weight: 950;
            color: #0f172a;
            margin-bottom: 5px;
        }

        .profile-email {
            color: #64748b;
            font-size: 12px;
            word-break: break-word;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
            padding: 12px 0;
            border-bottom: 1px solid #e5e7eb;
        }

        .info-row:last-child {
            border-bottom: none;
        }

        .info-label {
            color: #64748b;
            font-weight: 900;
            font-size: 12px;
        }

        .info-value {
            color: #0f172a;
            font-size: 12px;
            font-weight: 800;
            text-align: right;
            word-break: break-word;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 6px 9px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 950;
            white-space: nowrap;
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

        .note-box {
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-left: 5px solid #16a34a;
            padding: 14px;
            border-radius: 16px;
            margin-top: 12px;
        }

        .note-box h3 {
            margin: 0 0 8px;
            color: #0f172a;
            font-size: 15px;
        }

        .note-box ul {
            margin: 0;
            color: #64748b;
            line-height: 1.7;
            padding-left: 20px;
            font-size: 12px;
        }

        @media (max-width: 1200px) {
            .profile-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .farmer-main-content {
                margin-left: 230px;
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
                padding: 24px;
                border-radius: 24px;
            }

            .hero h1 {
                font-size: 30px;
            }

            .hero p {
                font-size: 14px;
            }

            .hero-actions {
                width: 100%;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-actions {
                justify-content: stretch;
            }

            .form-actions .btn {
                width: 100%;
            }
        }
    
        /* ===== Bootstrap 5 responsive enhancement ===== */
        :root {
            --sidebar-width: 270px;
            --agrilink-green: #16a34a;
            --agrilink-dark-green: #047857;
            --agrilink-bg: #f4f7fb;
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

        .profile-grid {
            display: grid;
            grid-template-columns: minmax(0, 1.3fr) minmax(340px, 0.7fr);
            gap: 22px;
            align-items: start;
        }

        .profile-grid > div {
            min-width: 0;
        }

        .panel {
            border-radius: 24px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 15px;
        }

        .form-group.full {
            grid-column: 1 / -1;
        }

        input,
        textarea {
            min-height: 44px;
            border-radius: 14px;
        }

        textarea {
            min-height: 120px;
        }

        .info-row {
            align-items: flex-start;
        }

        .info-value {
            max-width: 60%;
            overflow-wrap: break-word;
        }

        @media (max-width: 1199.98px) {
            .profile-grid {
                grid-template-columns: 1fr;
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
                font-size: 30px !important;
            }

            .hero-actions {
                width: 100%;
            }

            .hero-actions .btn {
                width: 100%;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-group.full {
                grid-column: auto;
            }

            .form-actions {
                flex-direction: column;
                align-items: stretch;
            }

            .form-actions .btn {
                width: 100%;
            }

            .panel {
                padding: 16px !important;
                border-radius: 20px;
            }

            .info-row {
                flex-direction: column;
                gap: 5px;
            }

            .info-value {
                max-width: 100%;
                text-align: left !important;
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
                <div class="hero-badge">👤 Farmer Account</div>

                <h1>My Profile</h1>

                <p>
                    Welcome, <%= safe(fullName) %>. Manage your personal details,
                    farm information, address, and verification details.
                </p>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/farmer?action=dashboard">
                        <i class="bi bi-house-door"></i> Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/farmer?action=products">
                        <i class="bi bi-box-seam"></i> My Products
                    </a>
                </div>
            </div>
        </section>

        <% if ("updated".equals(success) || "profile".equals(success)) { %>
            <div class="message message-success">
                ✅ Profile updated successfully.
            </div>
        <% } %>

        <% if ("complete_profile".equals(message)) { %>
            <div class="message message-warning">
                ⚠️ Please complete your farmer profile before using farmer panel features.
            </div>
        <% } %>

        <% if ("empty".equals(error)) { %>
            <div class="message message-error">
                ❌ Please fill all required fields.
            </div>
        <% } else if ("update_failed".equals(error) || "failed".equals(error)) { %>
            <div class="message message-error">
                ❌ Profile update failed. Please check your details and try again.
            </div>
        <% } else if (error != null) { %>
            <div class="message message-error">
                ❌ Something went wrong. Please try again.
            </div>
        <% } %>

        <div class="profile-grid">

            <div>

                <section class="panel">
                    <div class="panel-header">
                        <div class="panel-title-row">
                            <div class="panel-icon">📝</div>

                            <div>
                                <h2 class="panel-title">Update Profile Details</h2>
                                <p class="panel-subtitle">
                                    Update your personal details and farm information.
                                </p>
                            </div>
                        </div>
                    </div>

                    <form action="<%= contextPath %>/farmer" method="post">
                        <input type="hidden" name="action" value="updateProfile">

                        <div class="form-grid">

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">👤</span>
                                    Full Name <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="fullName"
                                       value="<%= safe(fullName) %>"
                                       placeholder="Enter full name"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">📧</span>
                                    Email
                                </label>

                                <input type="email"
                                       value="<%= safe(email) %>"
                                       readonly>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">📞</span>
                                    Phone <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="phone"
                                       value="<%= safe(phone) %>"
                                       placeholder="Enter phone number"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">🪪</span>
                                    NIC
                                </label>

                                <input type="text"
                                       name="nic"
                                       value="<%= safe(nic) %>"
                                       placeholder="Enter NIC number">
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">🌾</span>
                                    Farm Name <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="farmName"
                                       value="<%= safe(farmName) %>"
                                       placeholder="Enter farm name"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">📍</span>
                                    District <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="district"
                                       value="<%= safe(district) %>"
                                       placeholder="Enter district"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">🏙️</span>
                                    City <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="city"
                                       value="<%= safe(city) %>"
                                       placeholder="Enter city"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">🏡</span>
                                    Address Line <span class="required">*</span>
                                </label>

                                <input type="text"
                                       name="addressLine"
                                       value="<%= safe(addressLine) %>"
                                       placeholder="Enter address"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">🧭</span>
                                    Latitude
                                </label>

                                <input type="text"
                                       name="latitude"
                                       value="<%= safe(latitude) %>"
                                       placeholder="Example: 6.8725">
                            </div>

                            <div class="form-group">
                                <label>
                                    <span class="label-icon">🧭</span>
                                    Longitude
                                </label>

                                <input type="text"
                                       name="longitude"
                                       value="<%= safe(longitude) %>"
                                       placeholder="Example: 81.0465">
                            </div>

                            <div class="form-group full">
                                <label>
                                    <span class="label-icon">📄</span>
                                    Farm Description
                                </label>

                                <textarea name="farmDescription"
                                          placeholder="Describe your farm, products, quality, and harvest details..."><%= safe(farmDescription) %></textarea>
                            </div>

                        </div>

                        <div class="form-actions">
                            <a href="<%= contextPath %>/farmer?action=dashboard"
                               class="btn btn-gray">
                                <i class="bi bi-arrow-left"></i> Back
                            </a>

                            <button type="submit" class="btn btn-primary">
                                <i class="bi bi-floppy"></i> Save Profile
                            </button>
                        </div>
                    </form>
                </section>

            </div>

            <div>

                <section class="panel">
                    <div class="profile-card">
                        <div class="avatar">👨‍🌾</div>

                        <div class="profile-name">
                            <%= safe(fullName) %>
                        </div>

                        <div class="profile-email">
                            <%= safe(email) %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Farmer ID</div>
                        <div class="info-value">
                            <%= farmerId > 0 ? farmerId : 0 %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Farm Name</div>
                        <div class="info-value">
                            <%= farmName.trim().isEmpty() ? "-" : safe(farmName) %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Phone</div>
                        <div class="info-value">
                            <%= phone.trim().isEmpty() ? "-" : safe(phone) %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">District</div>
                        <div class="info-value">
                            <%= district.trim().isEmpty() ? "-" : safe(district) %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">City</div>
                        <div class="info-value">
                            <%= city.trim().isEmpty() ? "-" : safe(city) %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Account Status</div>
                        <div class="info-value">
                            <% if ("ACTIVE".equalsIgnoreCase(userStatus)) { %>
                                <span class="badge badge-green">ACTIVE</span>
                            <% } else if ("PENDING".equalsIgnoreCase(userStatus)) { %>
                                <span class="badge badge-orange">PENDING</span>
                            <% } else { %>
                                <span class="badge badge-red"><%= safe(userStatus) %></span>
                            <% } %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Verification</div>
                        <div class="info-value">
                            <% if ("VERIFIED".equalsIgnoreCase(verificationStatus)) { %>
                                <span class="badge badge-green">VERIFIED</span>
                            <% } else if ("REJECTED".equalsIgnoreCase(verificationStatus)) { %>
                                <span class="badge badge-red">REJECTED</span>
                            <% } else { %>
                                <span class="badge badge-orange">PENDING</span>
                            <% } %>
                        </div>
                    </div>

                    <div class="info-row">
                        <div class="info-label">Registered</div>
                        <div class="info-value">
                            <%= createdAt.trim().isEmpty() ? "-" : safe(createdAt) %>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div class="panel-title-row">
                            <div class="panel-icon">💡</div>

                            <div>
                                <h2 class="panel-title">Profile Notes</h2>
                                <p class="panel-subtitle">
                                    Important points for farmer profile.
                                </p>
                            </div>
                        </div>
                    </div>

                    <div class="note-box">
                        <h3>Important</h3>

                        <ul>
                            <li>Keep your farm details updated.</li>
                            <li>Correct address helps delivery planning.</li>
                            <li>Admin can verify your farmer account.</li>
                            <li>Email cannot be changed from this page.</li>
                        </ul>
                    </div>
                </section>

            </div>

        </div>

    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>