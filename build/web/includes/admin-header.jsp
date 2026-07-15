<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
    private String ahSafe(Object value) {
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
%>

<%
    /*
        Important:
        Variable names are prefixed with ah_ to avoid duplicate variable errors
        when this file is included inside other JSP pages.
    */

    String ah_contextPath = request.getContextPath();

    String ah_action = request.getParameter("action");
    String ah_uri = request.getRequestURI();

    if (ah_action == null || ah_action.trim().isEmpty()) {
        ah_action = "dashboard";
    }

    if (ah_uri == null) {
        ah_uri = "";
    }

    String ah_lowerUri = ah_uri.toLowerCase();
    String ah_actionLower = ah_action.toLowerCase();

    Object ah_fullNameObj = session.getAttribute("fullName");
    Object ah_roleObj = session.getAttribute("role");

    String ah_fullName = ah_fullNameObj == null ? "Administrator" : ah_fullNameObj.toString();
    String ah_role = ah_roleObj == null ? "ADMIN" : ah_roleObj.toString();

    if (ah_fullName.trim().isEmpty()) {
        ah_fullName = "Administrator";
    }

    String ah_pageTitle = "Admin Dashboard";
    String ah_pageSubtitle = "Manage AgriLink LK system";

    if ("dashboard".equalsIgnoreCase(ah_action)
            || ah_lowerUri.contains("dashboard")) {

        ah_pageTitle = "Admin Dashboard";
        ah_pageSubtitle = "Overview of marketplace activities";

    } else if ("farmers".equalsIgnoreCase(ah_action)
            || "viewfarmer".equalsIgnoreCase(ah_action)
            || "approvefarmer".equalsIgnoreCase(ah_action)
            || "rejectfarmer".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Manage Farmers";
        ah_pageSubtitle = "View, verify, approve, and manage registered farmers";

    } else if ("buyers".equalsIgnoreCase(ah_action)
            || "viewbuyer".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Manage Buyers";
        ah_pageSubtitle = "View and manage registered buyers";

    } else if ("officers".equalsIgnoreCase(ah_action)
            || "addofficer".equalsIgnoreCase(ah_action)
            || "editofficer".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Manage Officers";
        ah_pageSubtitle = "Manage agri officers and delivery officers";

    } else if ("categories".equalsIgnoreCase(ah_action)
            || "addcategory".equalsIgnoreCase(ah_action)
            || "editcategory".equalsIgnoreCase(ah_action)
            || ah_lowerUri.contains("category")) {

        ah_pageTitle = "Manage Categories";
        ah_pageSubtitle = "Add, edit, and manage product categories";

    } else if ("products".equalsIgnoreCase(ah_action)
            || "addproduct".equalsIgnoreCase(ah_action)
            || "editproduct".equalsIgnoreCase(ah_action)
            || "viewproduct".equalsIgnoreCase(ah_action)
            || "approveproduct".equalsIgnoreCase(ah_action)
            || ah_lowerUri.contains("product")) {

        ah_pageTitle = "Manage Products";
        ah_pageSubtitle = "View, approve, and manage marketplace products";

    } else if ("orders".equalsIgnoreCase(ah_action)
            || "vieworder".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Manage Orders";
        ah_pageSubtitle = "Track buyer orders and order status";

    } else if ("payments".equalsIgnoreCase(ah_action)
            || "viewpayment".equalsIgnoreCase(ah_action)
            || "updatepaymentstatus".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Payments";
        ah_pageSubtitle = "View and manage payment records";

    } else if ("deliveries".equalsIgnoreCase(ah_action)
            || "viewdelivery".equalsIgnoreCase(ah_action)
            || "assigndelivery".equalsIgnoreCase(ah_action)
            || "updatedeliverystatus".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Deliveries";
        ah_pageSubtitle = "Track product deliveries and delivery status";

    } else if ("reviews".equalsIgnoreCase(ah_action)
            || ah_lowerUri.contains("review")) {

        ah_pageTitle = "Reviews";
        ah_pageSubtitle = "Manage buyer reviews and ratings";

    } else if ("aidashboard".equalsIgnoreCase(ah_action)
            || "ai".equalsIgnoreCase(ah_action)
            || "aiinsights".equalsIgnoreCase(ah_action)
            || ah_lowerUri.contains("ai")) {

        ah_pageTitle = "AI Insights";
        ah_pageSubtitle = "View smart system predictions and insights";

    } else if ("reports".equalsIgnoreCase(ah_action)
            || "salesreport".equalsIgnoreCase(ah_action)
            || "incomereport".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Reports";
        ah_pageSubtitle = "View sales and marketplace reports";

    } else if ("notifications".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Notifications";
        ah_pageSubtitle = "View system notifications and alerts";

    } else if ("settings".equalsIgnoreCase(ah_action)
            || "updateadminprofile".equalsIgnoreCase(ah_action)
            || "changeadminpassword".equalsIgnoreCase(ah_action)) {

        ah_pageTitle = "Settings";
        ah_pageSubtitle = "Manage system and admin account settings";
    }

    Object ah_requestTitle = request.getAttribute("pageTitle");
    Object ah_requestSubtitle = request.getAttribute("pageSubtitle");

    if (ah_requestTitle != null && ah_requestTitle.toString().trim().length() > 0) {
        ah_pageTitle = ah_requestTitle.toString();
    }

    if (ah_requestSubtitle != null && ah_requestSubtitle.toString().trim().length() > 0) {
        ah_pageSubtitle = ah_requestSubtitle.toString();
    }

    Object ah_notificationCountObj = request.getAttribute("notificationCount");
    int ah_notificationCount = 0;

    if (ah_notificationCountObj != null) {
        try {
            ah_notificationCount = Integer.parseInt(ah_notificationCountObj.toString());
        } catch (Exception e) {
            ah_notificationCount = 0;
        }
    }

    String ah_firstLetter = "A";

    if (ah_fullName != null && ah_fullName.trim().length() > 0) {
        ah_firstLetter = ah_fullName.trim().substring(0, 1).toUpperCase();
    }
%>

<style>
    :root {
        --ah-sidebar-width: 265px;
        --ah-green-dark: #064e3b;
        --ah-green: #14532d;
        --ah-green-main: #16a34a;
        --ah-green-soft: #dcfce7;
        --ah-border: #e5e7eb;
        --ah-text-dark: #111827;
        --ah-muted: #6b7280;
    }

    .main,
    .main-content,
    .admin-main-content {
        margin-left: var(--ah-sidebar-width);
        min-height: 100vh;
        background: #f5f7fb;
    }

    .agri-admin-header {
        min-height: 78px;
        background:
            linear-gradient(135deg, rgba(255, 255, 255, 0.98), rgba(240, 253, 244, 0.94));
        border-bottom: 1px solid var(--ah-border);
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 18px;
        padding: 14px 26px;
        position: sticky;
        top: 0;
        z-index: 900;
        box-shadow: 0 8px 22px rgba(15, 23, 42, 0.055);
        backdrop-filter: blur(12px);
    }

    .agri-admin-header-left {
        display: flex;
        align-items: center;
        gap: 14px;
        min-width: 0;
    }

    .agri-admin-page-icon {
        width: 46px;
        height: 46px;
        min-width: 46px;
        border-radius: 16px;
        background: linear-gradient(135deg, #16a34a, #86efac);
        color: #052e16;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 22px;
        box-shadow: 0 10px 22px rgba(22, 163, 74, 0.22);
    }

    .agri-admin-title-box {
        min-width: 0;
    }

    .agri-admin-title-box h1 {
        margin: 0;
        font-size: 23px;
        color: var(--ah-green-dark);
        font-weight: 950;
        letter-spacing: -0.45px;
        line-height: 1.25;
    }

    .agri-admin-title-box p {
        margin: 5px 0 0;
        font-size: 13px;
        color: var(--ah-muted);
        line-height: 1.45;
    }

    .agri-admin-header-right {
        display: flex;
        align-items: center;
        justify-content: flex-end;
        gap: 12px;
        flex-wrap: wrap;
    }

    .agri-admin-date {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        font-size: 12px;
        color: #374151;
        background: #ffffff;
        padding: 10px 13px;
        border-radius: 14px;
        white-space: nowrap;
        border: 1px solid var(--ah-border);
        font-weight: 800;
        box-shadow: 0 6px 14px rgba(15, 23, 42, 0.04);
    }

    .agri-admin-notification {
        position: relative;
    }

    .agri-admin-notification a {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        background: #ecfdf5;
        color: var(--ah-green-dark);
        padding: 10px 13px;
        border-radius: 14px;
        text-decoration: none;
        font-size: 13px;
        font-weight: 950;
        border: 1px solid #bbf7d0;
        transition: 0.22s ease;
        white-space: nowrap;
    }

    .agri-admin-notification a:hover {
        background: #dcfce7;
        transform: translateY(-1px);
    }

    .agri-admin-notification-badge {
        position: absolute;
        top: -8px;
        right: -8px;
        background: #dc2626;
        color: #ffffff;
        font-size: 10px;
        min-width: 20px;
        height: 20px;
        padding: 0 5px;
        border-radius: 20px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 950;
        border: 2px solid #ffffff;
        box-shadow: 0 5px 12px rgba(220, 38, 38, 0.24);
    }

    .agri-admin-user-box {
        display: grid;
        grid-template-columns: 42px 1fr;
        align-items: center;
        gap: 10px;
        background: #ffffff;
        border: 1px solid var(--ah-border);
        padding: 8px 12px 8px 8px;
        border-radius: 16px;
        box-shadow: 0 6px 14px rgba(15, 23, 42, 0.045);
        max-width: 230px;
    }

    .agri-admin-user-avatar {
        width: 42px;
        height: 42px;
        border-radius: 15px;
        background: linear-gradient(135deg, #14532d, #22c55e);
        color: #ffffff;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 950;
        font-size: 17px;
        box-shadow: 0 7px 16px rgba(34, 197, 94, 0.24);
    }

    .agri-admin-user-info {
        min-width: 0;
        text-align: left;
    }

    .agri-admin-user-info strong {
        display: block;
        font-size: 13px;
        color: var(--ah-text-dark);
        margin-bottom: 4px;
        max-width: 155px;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
        font-weight: 950;
    }

    .agri-admin-user-info span {
        display: inline-flex;
        font-size: 10px;
        color: #166534;
        background: #dcfce7;
        padding: 3px 8px;
        border-radius: 999px;
        font-weight: 950;
        text-transform: uppercase;
        letter-spacing: 0.35px;
    }

    .agri-admin-logout {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 7px;
        color: #ffffff;
        background: linear-gradient(135deg, #dc2626, #991b1b);
        text-decoration: none;
        font-size: 13px;
        font-weight: 950;
        padding: 11px 14px;
        border-radius: 14px;
        transition: 0.22s ease;
        white-space: nowrap;
        box-shadow: 0 8px 18px rgba(220, 38, 38, 0.20);
    }

    .agri-admin-logout:hover {
        transform: translateY(-1px);
        box-shadow: 0 11px 22px rgba(220, 38, 38, 0.26);
    }

    @media(max-width: 1100px) {
        :root {
            --ah-sidebar-width: 230px;
        }

        .agri-admin-header {
            padding: 13px 18px;
        }

        .agri-admin-title-box h1 {
            font-size: 21px;
        }

        .agri-admin-date {
            display: none;
        }

        .agri-admin-user-info strong {
            max-width: 110px;
        }
    }

    @media(max-width: 768px) {
        .main,
        .main-content,
        .admin-main-content {
            margin-left: 0;
        }

        .agri-admin-header {
            position: relative;
            min-height: auto;
            padding: 15px;
            flex-direction: column;
            align-items: stretch;
        }

        .agri-admin-header-left {
            align-items: flex-start;
        }

        .agri-admin-page-icon {
            width: 42px;
            height: 42px;
            min-width: 42px;
            font-size: 20px;
        }

        .agri-admin-header-right {
            width: 100%;
            justify-content: space-between;
            gap: 10px;
        }

        .agri-admin-user-box {
            max-width: none;
        }
    }

    @media(max-width: 520px) {
        .agri-admin-notification a,
        .agri-admin-logout {
            font-size: 12px;
            padding: 9px 10px;
        }

        .agri-admin-user-info {
            display: none;
        }

        .agri-admin-user-box {
            grid-template-columns: 38px;
            padding: 7px;
        }

        .agri-admin-user-avatar {
            width: 38px;
            height: 38px;
            font-size: 16px;
        }
    }
</style>

<div class="agri-admin-header">

    <div class="agri-admin-header-left">
        <div class="agri-admin-page-icon">🌾</div>

        <div class="agri-admin-title-box">
            <h1><%= ahSafe(ah_pageTitle) %></h1>
            <p><%= ahSafe(ah_pageSubtitle) %></p>
        </div>
    </div>

    <div class="agri-admin-header-right">

        <div class="agri-admin-date" id="agriAdminDateTime">
            🕒 Loading...
        </div>

        <div class="agri-admin-notification">
            <a href="<%= ah_contextPath %>/admin?action=notifications">
                🔔 Notifications
            </a>

            <% if (ah_notificationCount > 0) { %>
                <span class="agri-admin-notification-badge"><%= ah_notificationCount %></span>
            <% } %>
        </div>

        <div class="agri-admin-user-box">
            <div class="agri-admin-user-avatar">
                <%= ahSafe(ah_firstLetter) %>
            </div>

            <div class="agri-admin-user-info">
                <strong><%= ahSafe(ah_fullName) %></strong>
                <span><%= ahSafe(ah_role) %></span>
            </div>
        </div>

        <a class="agri-admin-logout"
           href="<%= ah_contextPath %>/logout">
            🚪 Logout
        </a>

    </div>

</div>

<script>
    function updateAgriAdminDateTime() {
        var dateTimeBox = document.getElementById("agriAdminDateTime");

        if (dateTimeBox) {
            var now = new Date();

            var options = {
                year: "numeric",
                month: "short",
                day: "2-digit",
                hour: "2-digit",
                minute: "2-digit"
            };

            dateTimeBox.innerHTML = "🕒 " + now.toLocaleDateString("en-US", options);
        }
    }

    updateAgriAdminDateTime();
    setInterval(updateAgriAdminDateTime, 60000);
</script>