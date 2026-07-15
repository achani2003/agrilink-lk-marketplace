<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.HashMap"%>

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
            if (row == null || key == null) {
                return "";
            }

            Object value = row.get(key);
            return value == null ? "" : value.toString();
        } catch (Exception e) {
            return "";
        }
    }

    private int getInt(Map<String, Object> row, String key) {
        try {
            if (row == null || key == null) {
                return 0;
            }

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

    private String statusText(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "AVAILABLE";
        }

        return status.trim().replace("_", " ").toUpperCase();
    }

    private String availabilityBadgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("AVAILABLE".equals(status)) {
            return "badge-green";
        }

        if ("BUSY".equals(status)) {
            return "badge-orange";
        }

        if ("INACTIVE".equals(status) || "OFFLINE".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String accountBadgeClass(String status) {
        if (status == null) {
            return "badge-gray";
        }

        status = status.trim().toUpperCase();

        if ("ACTIVE".equals(status)) {
            return "badge-green";
        }

        if ("PENDING".equals(status)) {
            return "badge-orange";
        }

        if ("BLOCKED".equals(status) || "INACTIVE".equals(status)) {
            return "badge-red";
        }

        return "badge-gray";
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

    if (!"DELIVERY_OFFICER".equalsIgnoreCase(role)
            && !"DELIVERY".equalsIgnoreCase(role)
            && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(contextPath + "/login");
        return;
    }

    Map<String, Object> profile =
            (Map<String, Object>) request.getAttribute("profile");

    if (profile == null) {
        profile = (Map<String, Object>) request.getAttribute("deliveryOfficer");
    }

    if (profile == null) {
        profile = new HashMap<String, Object>();
    }

    String fullName = getString(profile, "full_name");

    if (fullName.trim().isEmpty()) {
        fullName = getString(profile, "fullName");
    }

    if (fullName.trim().isEmpty()) {
        Object sessionName = session.getAttribute("fullName");
        fullName = sessionName == null ? "Delivery Officer" : sessionName.toString();
    }

    String email = getString(profile, "email");

    if (email.trim().isEmpty()) {
        Object sessionEmail = session.getAttribute("email");
        email = sessionEmail == null ? "" : sessionEmail.toString();
    }

    String phone = getString(profile, "phone");

    if (phone.trim().isEmpty()) {
        Object sessionPhone = session.getAttribute("phone");
        phone = sessionPhone == null ? "" : sessionPhone.toString();
    }

    String vehicleNo = getString(profile, "vehicle_no");

    if (vehicleNo.trim().isEmpty()) {
        vehicleNo = getString(profile, "vehicleNo");
    }

    String assignedDistrict = getString(profile, "assigned_district");

    if (assignedDistrict.trim().isEmpty()) {
        assignedDistrict = getString(profile, "assignedDistrict");
    }

    String availabilityStatus = getString(profile, "availability_status");

    if (availabilityStatus.trim().isEmpty()) {
        availabilityStatus = getString(profile, "availabilityStatus");
    }

    if (availabilityStatus.trim().isEmpty()) {
        availabilityStatus = "AVAILABLE";
    }

    String accountStatus = getString(profile, "status");

    if (accountStatus.trim().isEmpty()) {
        accountStatus = "ACTIVE";
    }

    int deliveryOfficerId = getInt(profile, "delivery_officer_id");

    if (deliveryOfficerId <= 0) {
        deliveryOfficerId = getInt(profile, "deliveryOfficerId");
    }

    int userId = getInt(profile, "user_id");

    if (userId <= 0) {
        userId = getInt(profile, "userId");
    }

    String createdAt = getString(profile, "created_at");

    if (createdAt.trim().isEmpty()) {
        createdAt = getString(profile, "createdAt");
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Profile - AgriLink LK Delivery Officer</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(59, 130, 246, 0.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.12), transparent 28%),
                #f5f7fb;
            color: #111827;
        }

        .delivery-main-content {
            margin-left: 270px;
            min-height: 100vh;
        }

        .page-wrapper {
            padding: 28px;
        }

        .hero {
            background: linear-gradient(135deg, rgba(15, 23, 42, 0.96), rgba(6, 95, 70, 0.94));
            color: white;
            border-radius: 28px;
            padding: 30px;
            margin-bottom: 22px;
            box-shadow: 0 18px 40px rgba(15, 23, 42, 0.22);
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
            gap: 18px;
            flex-wrap: wrap;
        }

        .hero-badge {
            display: inline-flex;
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
            padding: 11px 14px;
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

        .btn-outline {
            background: rgba(255, 255, 255, 0.12);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.25);
        }

        .btn-primary {
            background: #16a34a;
            color: white;
        }

        .btn-blue {
            background: #2563eb;
            color: white;
        }

        .btn-orange {
            background: #f97316;
            color: white;
        }

        .btn-gray {
            background: #6b7280;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            opacity: 0.95;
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

        .content-grid {
            display: grid;
            grid-template-columns: 0.8fr 1.2fr;
            gap: 22px;
            align-items: start;
        }

        .panel {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 26px;
            padding: 24px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.07);
            margin-bottom: 22px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 15px;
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

        .profile-card {
            text-align: center;
        }

        .avatar {
            width: 110px;
            height: 110px;
            margin: 0 auto 16px;
            border-radius: 32px;
            background: linear-gradient(135deg, #dbeafe, #bbf7d0);
            color: #064e3b;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 48px;
            box-shadow: 0 14px 30px rgba(22, 163, 74, 0.18);
        }

        .profile-name {
            font-size: 24px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 8px;
            word-break: break-word;
        }

        .profile-role {
            color: #6b7280;
            font-size: 13px;
            font-weight: 800;
            margin-bottom: 14px;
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
            margin: 3px;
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

        .badge-red {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-gray {
            background: #f3f4f6;
            color: #4b5563;
        }

        .info-list {
            margin-top: 20px;
            text-align: left;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 13px 0;
            border-bottom: 1px solid #f3f4f6;
            font-size: 14px;
        }

        .info-row:last-child {
            border-bottom: none;
        }

        .info-row span:first-child {
            color: #6b7280;
            font-weight: 900;
        }

        .info-row span:last-child {
            color: #111827;
            font-weight: 950;
            text-align: right;
            word-break: break-word;
        }

        .quick-form {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            padding: 18px;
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
            font-family: Arial, Helvetica, sans-serif;
            transition: 0.2s ease;
        }

        input:focus,
        select:focus,
        textarea:focus {
            border-color: #22c55e;
            box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.12);
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
        }

        .form-group {
            margin-bottom: 16px;
        }

        .full {
            grid-column: 1 / -1;
        }

        .form-actions {
            margin-top: 18px;
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .help-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 20px;
            padding: 18px;
            margin-top: 18px;
        }

        .help-title {
            color: #166534;
            font-size: 15px;
            font-weight: 950;
            margin-bottom: 8px;
        }

        .help-text {
            color: #374151;
            font-size: 13px;
            line-height: 1.7;
        }

        .status-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 12px;
        }

        .status-card {
            padding: 16px;
            border-radius: 20px;
            border: 1px solid #e5e7eb;
            background: #f9fafb;
            text-align: center;
        }

        .status-icon {
            font-size: 30px;
            margin-bottom: 8px;
        }

        .status-title {
            font-size: 14px;
            font-weight: 950;
            color: #111827;
            margin-bottom: 5px;
        }

        .status-text {
            font-size: 12px;
            color: #6b7280;
            line-height: 1.5;
        }

        @media (max-width: 1200px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 992px) {
            .delivery-main-content {
                margin-left: 230px;
            }
        }

        @media (max-width: 768px) {
            .delivery-main-content {
                margin-left: 0;
            }

            .page-wrapper {
                padding: 16px;
            }

            .hero h1 {
                font-size: 26px;
            }

            .form-grid,
            .status-grid {
                grid-template-columns: 1fr;
            }

            .btn {
                width: 100%;
            }

            .info-row {
                flex-direction: column;
                gap: 4px;
            }

            .info-row span:last-child {
                text-align: left;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/delivery-sidebar.jsp" />

<div class="delivery-main-content">
    <div class="page-wrapper">

        <section class="hero">
            <div class="hero-content">
                <div>
                    <div class="hero-badge">👤 Delivery Officer Profile</div>
                    <h1>My Profile</h1>
                    <p>
                        Manage your personal details, vehicle number, assigned district,
                        and delivery availability status.
                    </p>
                </div>

                <div class="hero-actions">
                    <a class="btn btn-white" href="<%= contextPath %>/delivery?action=dashboard">
                        🏠 Dashboard
                    </a>

                    <a class="btn btn-outline" href="<%= contextPath %>/delivery?action=deliveries">
                        📦 My Deliveries
                    </a>
                </div>
            </div>
        </section>

        <% if (success != null) { %>
            <div class="message message-success">
                Profile updated successfully.
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="message message-error">
                Profile update failed. Please check your details and try again.
            </div>
        <% } %>

        <div class="content-grid">

            <aside>

                <section class="panel profile-card">
                    <div class="avatar">🚚</div>

                    <div class="profile-name">
                        <%= safe(fullName) %>
                    </div>

                    <div class="profile-role">
                        Delivery Officer
                    </div>

                    <div>
                        <span class="badge <%= availabilityBadgeClass(availabilityStatus) %>">
                            <%= statusText(availabilityStatus) %>
                        </span>

                        <span class="badge <%= accountBadgeClass(accountStatus) %>">
                            ACCOUNT <%= statusText(accountStatus) %>
                        </span>
                    </div>

                    <div class="info-list">

                        <div class="info-row">
                            <span>Officer ID</span>
                            <span>#<%= deliveryOfficerId %></span>
                        </div>

                        <div class="info-row">
                            <span>User ID</span>
                            <span>#<%= userId %></span>
                        </div>

                        <div class="info-row">
                            <span>Vehicle No</span>
                            <span><%= vehicleNo.trim().isEmpty() ? "-" : safe(vehicleNo) %></span>
                        </div>

                        <div class="info-row">
                            <span>District</span>
                            <span><%= assignedDistrict.trim().isEmpty() ? "-" : safe(assignedDistrict) %></span>
                        </div>

                        <div class="info-row">
                            <span>Phone</span>
                            <span><%= phone.trim().isEmpty() ? "-" : safe(phone) %></span>
                        </div>

                        <div class="info-row">
                            <span>Email</span>
                            <span><%= email.trim().isEmpty() ? "-" : safe(email) %></span>
                        </div>

                        <div class="info-row">
                            <span>Joined</span>
                            <span><%= safe(dateText(createdAt)) %></span>
                        </div>

                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Availability</h2>
                            <p class="panel-subtitle">
                                Quickly update your delivery availability.
                            </p>
                        </div>
                    </div>

                    <form class="quick-form" action="<%= contextPath %>/delivery" method="post">
                        <input type="hidden" name="action" value="updateAvailability">

                        <div class="form-group">
                            <label>Availability Status</label>
                            <select name="availabilityStatus" required>
                                <option value="AVAILABLE" <%= "AVAILABLE".equalsIgnoreCase(availabilityStatus) ? "selected" : "" %>>
                                    AVAILABLE
                                </option>
                                <option value="BUSY" <%= "BUSY".equalsIgnoreCase(availabilityStatus) ? "selected" : "" %>>
                                    BUSY
                                </option>
                                <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(availabilityStatus) ? "selected" : "" %>>
                                    INACTIVE
                                </option>
                            </select>
                        </div>

                        <button type="submit" class="btn btn-primary">
                            Update Availability
                        </button>
                    </form>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Status Guide</h2>
                            <p class="panel-subtitle">
                                Meaning of each availability status.
                            </p>
                        </div>
                    </div>

                    <div class="status-grid">
                        <div class="status-card">
                            <div class="status-icon">✅</div>
                            <div class="status-title">Available</div>
                            <div class="status-text">
                                Ready to accept delivery work.
                            </div>
                        </div>

                        <div class="status-card">
                            <div class="status-icon">🛣️</div>
                            <div class="status-title">Busy</div>
                            <div class="status-text">
                                Currently handling deliveries.
                            </div>
                        </div>

                        <div class="status-card">
                            <div class="status-icon">⛔</div>
                            <div class="status-title">Inactive</div>
                            <div class="status-text">
                                Not available for deliveries.
                            </div>
                        </div>
                    </div>
                </section>

            </aside>

            <main>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2 class="panel-title">Edit Profile</h2>
                            <p class="panel-subtitle">
                                Update your account and delivery officer information.
                            </p>
                        </div>
                    </div>

                    <form action="<%= contextPath %>/delivery" method="post">
                        <input type="hidden" name="action" value="updateProfile">

                        <div class="form-grid">

                            <div class="form-group full">
                                <label>Full Name</label>
                                <input type="text"
                                       name="fullName"
                                       value="<%= safe(fullName) %>"
                                       placeholder="Enter full name"
                                       required>
                            </div>

                            <div class="form-group">
                                <label>Email</label>
                                <input type="email"
                                       name="email"
                                       value="<%= safe(email) %>"
                                       placeholder="Enter email address">
                            </div>

                            <div class="form-group">
                                <label>Phone</label>
                                <input type="text"
                                       name="phone"
                                       value="<%= safe(phone) %>"
                                       placeholder="Enter phone number">
                            </div>

                            <div class="form-group">
                                <label>Vehicle No</label>
                                <input type="text"
                                       name="vehicleNo"
                                       value="<%= safe(vehicleNo) %>"
                                       placeholder="Example: WP ABC-1234">
                            </div>

                            <div class="form-group">
                                <label>Assigned District</label>
                                <input type="text"
                                       name="assignedDistrict"
                                       value="<%= safe(assignedDistrict) %>"
                                       placeholder="Example: Colombo">
                            </div>

                            <div class="form-group full">
                                <label>Availability Status</label>
                                <select name="availabilityStatus" required>
                                    <option value="AVAILABLE" <%= "AVAILABLE".equalsIgnoreCase(availabilityStatus) ? "selected" : "" %>>
                                        AVAILABLE
                                    </option>
                                    <option value="BUSY" <%= "BUSY".equalsIgnoreCase(availabilityStatus) ? "selected" : "" %>>
                                        BUSY
                                    </option>
                                    <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(availabilityStatus) ? "selected" : "" %>>
                                        INACTIVE
                                    </option>
                                </select>
                            </div>

                        </div>

                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">
                                Save Profile
                            </button>

                            <a class="btn btn-gray" href="<%= contextPath %>/delivery?action=profile">
                                Reset
                            </a>
                        </div>
                    </form>

                    <div class="help-box">
                        <div class="help-title">Note</div>
                        <div class="help-text">
                            Keep your phone number and vehicle number updated. Buyers and admins use these details
                            to track delivery progress and contact you when needed.
                        </div>
                    </div>

                </section>

            </main>

        </div>

    </div>
</div>

</body>
</html>