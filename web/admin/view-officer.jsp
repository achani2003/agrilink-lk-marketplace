<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>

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

    private String officerBadgeClass(String officerType) {
        if (officerType == null) {
            return "badge-secondary";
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

    private String readableOfficerType(String officerType) {
        if (officerType == null || officerType.trim().isEmpty()) {
            return "OFFICER";
        }

        String s = officerType.trim().toUpperCase();

        if ("AGRI_OFFICER".equals(s)) {
            return "AGRI OFFICER";
        }

        if ("DELIVERY_OFFICER".equals(s)) {
            return "DELIVERY OFFICER";
        }

        return officerType;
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

    Object officerObj = request.getAttribute("officer");

    if (officerObj == null) {
        officerObj = request.getAttribute("selectedOfficer");
    }

    if (officerObj == null) {
        response.sendRedirect(contextPath + "/admin?action=officers&error=notfound");
        return;
    }

    String officerId = text(getAnyValue(officerObj, new String[]{
            "officerId", "officer_id", "id"
    }));

    String userId = text(getAnyValue(officerObj, new String[]{
            "userId", "user_id"
    }));

    String officerType = text(getAnyValue(officerObj, new String[]{
            "officerType", "officer_type", "role", "type"
    }));

    String fullName = text(getAnyValue(officerObj, new String[]{
            "fullName", "full_name", "name", "officerName", "officer_name"
    }));

    String email = text(getAnyValue(officerObj, new String[]{
            "email", "emailAddress", "email_address"
    }));

    String phone = text(getAnyValue(officerObj, new String[]{
            "phone", "phoneNumber", "phone_number", "contactNo", "contact_no"
    }));

    String status = text(getAnyValue(officerObj, new String[]{
            "status", "accountStatus", "account_status"
    }));

    if (status.trim().isEmpty()) {
        status = "ACTIVE";
    }

    String district = text(getAnyValue(officerObj, new String[]{
            "district", "assignedDistrict", "assigned_district"
    }));

    String area = text(getAnyValue(officerObj, new String[]{
            "area", "serviceArea", "service_area", "availabilityStatus", "availability_status"
    }));

    String addressLine = text(getAnyValue(officerObj, new String[]{
            "addressLine", "address_line", "address", "officeAddress", "office_address"
    }));

    String vehicleNo = text(getAnyValue(officerObj, new String[]{
            "vehicleNo", "vehicle_no"
    }));

    String availabilityStatus = text(getAnyValue(officerObj, new String[]{
            "availabilityStatus", "availability_status"
    }));

    String createdAt = text(getAnyValue(officerObj, new String[]{
            "createdAt", "created_at", "registeredDate", "registered_date"
    }));

    request.setAttribute("pageTitle", "View Officer");
    request.setAttribute("pageSubtitle", "Officer account details");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>View Officer - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f7f4;
            color: #1f2937;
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
            box-shadow: 0 8px 22px rgba(124, 58, 237, 0.20);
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

        .details-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 24px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
            max-width: 1250px;
        }

        .profile-header {
            display: flex;
            align-items: center;
            gap: 18px;
            padding-bottom: 22px;
            border-bottom: 1px solid #e5e7eb;
            margin-bottom: 22px;
        }

        .avatar {
            width: 78px;
            height: 78px;
            border-radius: 50%;
            background: linear-gradient(135deg, #14532d, #7c3aed);
            color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            font-weight: bold;
            flex-shrink: 0;
        }

        .profile-info h3 {
            margin: 0;
            color: #111827;
            font-size: 22px;
        }

        .profile-info p {
            margin: 6px 0 0 0;
            color: #6b7280;
            font-size: 14px;
        }

        .badge-row {
            margin-top: 10px;
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .badge {
            display: inline-block;
            padding: 5px 11px;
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

        .details-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 18px;
        }

        .detail-box {
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 12px;
            padding: 16px;
        }

        .detail-box label {
            display: block;
            color: #6b7280;
            font-size: 12px;
            font-weight: bold;
            text-transform: uppercase;
            margin-bottom: 7px;
        }

        .detail-box span {
            color: #111827;
            font-size: 15px;
            font-weight: bold;
            word-break: break-word;
        }

        .section-title {
            margin: 25px 0 14px 0;
            color: #14532d;
            font-size: 18px;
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

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
        }

        .btn-danger {
            background: #dc2626;
            color: #ffffff;
        }

        .btn-danger:hover {
            background: #b91c1c;
        }

        .button-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid #e5e7eb;
        }

        @media(max-width: 700px) {
            .page-content {
                padding: 15px;
            }

            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .profile-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .details-grid {
                grid-template-columns: 1fr;
            }

            .button-row .btn,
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
                <h2>Officer Details</h2>
                <p>View agri officer or delivery officer account information.</p>
            </div>

            <div class="top-actions">
                <a href="<%= contextPath %>/admin?action=officers" class="btn btn-light">
                    Back to Officers
                </a>
            </div>
        </div>

        <div class="details-card">

            <div class="profile-header">
                <div class="avatar">
                    <%= fullName.trim().isEmpty() ? "O" : fullName.substring(0, 1).toUpperCase() %>
                </div>

                <div class="profile-info">
                    <h3><%= fullName.trim().isEmpty() ? "Officer" : fullName %></h3>
                    <p><%= email.trim().isEmpty() ? "-" : email %></p>

                    <div class="badge-row">
                        <span class="badge <%= officerBadgeClass(officerType) %>">
                            <%= text(readableOfficerType(officerType)) %>
                        </span>

                        <span class="badge <%= statusBadgeClass(status) %>">
                            <%= status %>
                        </span>
                    </div>
                </div>
            </div>

            <h4 class="section-title">Account Information</h4>

            <div class="details-grid">

                <div class="detail-box">
                    <label>User ID</label>
                    <span><%= userId.trim().isEmpty() ? "-" : userId %></span>
                </div>

                <div class="detail-box">
                    <label>Officer ID</label>
                    <span><%= officerId.trim().isEmpty() ? "-" : officerId %></span>
                </div>

                <div class="detail-box">
                    <label>Full Name</label>
                    <span><%= fullName.trim().isEmpty() ? "-" : fullName %></span>
                </div>

                <div class="detail-box">
                    <label>Email</label>
                    <span><%= email.trim().isEmpty() ? "-" : email %></span>
                </div>

                <div class="detail-box">
                    <label>Phone</label>
                    <span><%= phone.trim().isEmpty() ? "-" : phone %></span>
                </div>

                <div class="detail-box">
                    <label>Account Status</label>
                    <span><%= status.trim().isEmpty() ? "-" : status %></span>
                </div>

                <div class="detail-box">
                    <label>Registered Date</label>
                    <span><%= createdAt.trim().isEmpty() ? "-" : createdAt %></span>
                </div>

                <div class="detail-box">
                    <label>Officer Type</label>
                    <span><%= text(readableOfficerType(officerType)) %></span>
                </div>

            </div>

            <h4 class="section-title">Officer Work Information</h4>

            <div class="details-grid">

                <div class="detail-box">
                    <label>Assigned District</label>
                    <span><%= district.trim().isEmpty() ? "-" : district %></span>
                </div>

                <div class="detail-box">
                    <label>Area / Availability</label>
                    <span><%= area.trim().isEmpty() ? "-" : area %></span>
                </div>

                <div class="detail-box">
                    <label>Vehicle No</label>
                    <span><%= vehicleNo.trim().isEmpty() ? "-" : vehicleNo %></span>
                </div>

                <div class="detail-box">
                    <label>Availability Status</label>
                    <span><%= availabilityStatus.trim().isEmpty() ? "-" : availabilityStatus %></span>
                </div>

                <div class="detail-box">
                    <label>Address / Note</label>
                    <span><%= addressLine.trim().isEmpty() ? "-" : addressLine %></span>
                </div>

            </div>

            <div class="button-row">

                <a href="<%= contextPath %>/admin?action=officers" class="btn btn-light">
                    Back
                </a>

                <% if ("BLOCKED".equalsIgnoreCase(status)) { %>
                    <a href="<%= contextPath %>/admin?action=activateOfficer&id=<%= userId %>&userId=<%= userId %>&officerId=<%= officerId %>&officerType=<%= officerType %>"
                       class="btn btn-success"
                       onclick="return confirm('Are you sure you want to activate this officer?');">
                        Activate Officer
                    </a>
                <% } else { %>
                    <a href="<%= contextPath %>/admin?action=blockOfficer&id=<%= userId %>&userId=<%= userId %>&officerId=<%= officerId %>&officerType=<%= officerType %>"
                       class="btn btn-warning"
                       onclick="return confirm('Are you sure you want to block this officer?');">
                        Block Officer
                    </a>
                <% } %>

                <a href="<%= contextPath %>/admin?action=deleteOfficer&id=<%= userId %>&userId=<%= userId %>&officerId=<%= officerId %>&officerType=<%= officerType %>"
                   class="btn btn-danger"
                   onclick="return confirm('Are you sure you want to delete this officer? This action cannot be undone.');">
                    Delete Officer
                </a>

            </div>

        </div>

    </div>

</div>

</body>
</html>