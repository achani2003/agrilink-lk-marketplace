<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String sidebar_contextPath = request.getContextPath();

    String sidebar_action = request.getParameter("action");
    String sidebar_uri = request.getRequestURI();
    String sidebar_query = request.getQueryString();

    if (sidebar_action == null) {
        sidebar_action = "";
    }

    if (sidebar_uri == null) {
        sidebar_uri = "";
    }

    String sidebar_currentUrl = sidebar_uri;

    if (sidebar_query != null && !sidebar_query.trim().isEmpty()) {
        sidebar_currentUrl = sidebar_currentUrl + "?" + sidebar_query;
    }

    String sidebar_lowerUrl = sidebar_currentUrl.toLowerCase();
    String sidebar_actionLower = sidebar_action.toLowerCase();

    Object sidebar_fullNameObj = session.getAttribute("fullName");
    Object sidebar_roleObj = session.getAttribute("role");

    String sidebar_adminName = sidebar_fullNameObj == null ? "Administrator" : sidebar_fullNameObj.toString();
    String sidebar_adminRole = sidebar_roleObj == null ? "ADMIN" : sidebar_roleObj.toString();

    boolean sidebar_dashboardActive =
            sidebar_actionLower.equals("dashboard")
            || sidebar_lowerUrl.endsWith("/admin")
            || sidebar_lowerUrl.contains("action=dashboard");

    boolean sidebar_farmersActive =
            sidebar_actionLower.equals("farmers")
            || sidebar_actionLower.equals("approvefarmer")
            || sidebar_actionLower.equals("rejectfarmer")
            || sidebar_actionLower.equals("blockfarmer")
            || sidebar_actionLower.equals("activatefarmer")
            || sidebar_actionLower.equals("deletefarmer")
            || sidebar_actionLower.equals("viewfarmer");

    boolean sidebar_buyersActive =
            sidebar_actionLower.equals("buyers")
            || sidebar_actionLower.equals("blockbuyer")
            || sidebar_actionLower.equals("activatebuyer")
            || sidebar_actionLower.equals("deletebuyer")
            || sidebar_actionLower.equals("viewbuyer");

    boolean sidebar_officersActive =
            sidebar_actionLower.equals("officers")
            || sidebar_actionLower.equals("addofficer")
            || sidebar_actionLower.equals("editofficer")
            || sidebar_actionLower.equals("blockofficer")
            || sidebar_actionLower.equals("activateofficer")
            || sidebar_actionLower.equals("deleteofficer");

    boolean sidebar_categoriesActive =
            sidebar_actionLower.equals("categories")
            || sidebar_actionLower.equals("addcategory")
            || sidebar_actionLower.equals("editcategory")
            || sidebar_actionLower.equals("insertcategory")
            || sidebar_actionLower.equals("updatecategory")
            || sidebar_actionLower.equals("activatecategory")
            || sidebar_actionLower.equals("deactivatecategory")
            || sidebar_actionLower.equals("deletecategory");

    boolean sidebar_productsActive =
            sidebar_actionLower.equals("products")
            || sidebar_actionLower.equals("addproduct")
            || sidebar_actionLower.equals("editproduct")
            || sidebar_actionLower.equals("viewproduct")
            || sidebar_actionLower.equals("insertproduct")
            || sidebar_actionLower.equals("updateproduct")
            || sidebar_actionLower.equals("approveproduct")
            || sidebar_actionLower.equals("activateproduct")
            || sidebar_actionLower.equals("deactivateproduct")
            || sidebar_actionLower.equals("deleteproduct")
            || sidebar_actionLower.equals("lowstockproducts");

    boolean sidebar_ordersActive =
            sidebar_actionLower.equals("orders")
            || sidebar_actionLower.equals("acceptorder")
            || sidebar_actionLower.equals("confirmorder")
            || sidebar_actionLower.equals("processorder")
            || sidebar_actionLower.equals("completeorder")
            || sidebar_actionLower.equals("cancelorder")
            || sidebar_actionLower.equals("sendtodelivery")
            || sidebar_actionLower.equals("vieworder");

    boolean sidebar_paymentsActive =
            sidebar_actionLower.equals("payments")
            || sidebar_actionLower.equals("viewpayment")
            || sidebar_actionLower.equals("updatepaymentstatus")
            || sidebar_actionLower.equals("markpaymentpaid")
            || sidebar_actionLower.equals("refundpayment")
            || sidebar_actionLower.equals("cancelpayment");

    boolean sidebar_deliveriesActive =
            sidebar_actionLower.equals("deliveries")
            || sidebar_actionLower.equals("assigndelivery")
            || sidebar_actionLower.equals("markpickedup")
            || sidebar_actionLower.equals("outfordelivery")
            || sidebar_actionLower.equals("markdelivered")
            || sidebar_actionLower.equals("markdeliveryfailed")
            || sidebar_actionLower.equals("updatedeliverystatus")
            || sidebar_actionLower.equals("viewdelivery");

    boolean sidebar_reviewsActive =
            sidebar_actionLower.equals("reviews")
            || sidebar_actionLower.equals("hidereview")
            || sidebar_actionLower.equals("showreview")
            || sidebar_actionLower.equals("deletereview");

    boolean sidebar_aiActive =
            sidebar_actionLower.equals("aidashboard")
            || sidebar_actionLower.equals("ai")
            || sidebar_actionLower.equals("aiinsights")
            || sidebar_actionLower.equals("generateai")
            || sidebar_actionLower.equals("deleteaiprediction")
            || sidebar_actionLower.equals("markaialertread")
            || sidebar_actionLower.equals("deleteaialert");

    boolean sidebar_reportsActive =
            sidebar_actionLower.equals("reports")
            || sidebar_actionLower.equals("salesreport")
            || sidebar_actionLower.equals("incomereport")
            || sidebar_actionLower.equals("downloadreport");

    boolean sidebar_notificationsActive =
            sidebar_actionLower.equals("notifications")
            || sidebar_actionLower.equals("marknotificationread")
            || sidebar_actionLower.equals("marknotificationunread")
            || sidebar_actionLower.equals("markallnotificationsread")
            || sidebar_actionLower.equals("deletenotification")
            || sidebar_actionLower.equals("clearnotifications")
            || sidebar_actionLower.equals("clearreadnotifications");

    boolean sidebar_settingsActive =
            sidebar_actionLower.equals("settings")
            || sidebar_actionLower.equals("updateadminprofile")
            || sidebar_actionLower.equals("changeadminpassword")
            || sidebar_actionLower.equals("changepassword")
            || sidebar_actionLower.equals("updatesystemsettings")
            || sidebar_actionLower.equals("updatemarketplacesettings")
            || sidebar_actionLower.equals("updateaccountsettings")
            || sidebar_actionLower.equals("updatesecuritysettings");
%>

<style>
    * {
        box-sizing: border-box;
    }

    :root {
        --admin-sidebar-width: 265px;
        --admin-sidebar-green-dark: #064e3b;
        --admin-sidebar-green: #14532d;
        --admin-sidebar-green-light: #16a34a;
        --admin-sidebar-green-soft: #dcfce7;
        --admin-sidebar-text: #ecfdf5;
        --admin-sidebar-muted: #bbf7d0;
    }

    .admin-sidebar {
        width: var(--admin-sidebar-width);
        height: 100vh;
        max-height: 100vh;
        background:
            radial-gradient(circle at top left, rgba(34, 197, 94, 0.28), transparent 34%),
            linear-gradient(180deg, #064e3b 0%, #14532d 48%, #052e16 100%);
        color: #ffffff;
        position: fixed;
        left: 0;
        top: 0;
        overflow-y: auto;
        overflow-x: hidden;
        z-index: 1000;
        box-shadow: 5px 0 22px rgba(15, 23, 42, 0.24);
        scrollbar-width: thin;
        scrollbar-color: #22c55e #064e3b;
    }

    .admin-sidebar::-webkit-scrollbar {
        width: 6px;
    }

    .admin-sidebar::-webkit-scrollbar-track {
        background: #064e3b;
    }

    .admin-sidebar::-webkit-scrollbar-thumb {
        background: #22c55e;
        border-radius: 999px;
    }

    .admin-sidebar::-webkit-scrollbar-thumb:hover {
        background: #86efac;
    }

    .main,
    .admin-main-content {
        margin-left: var(--admin-sidebar-width);
        min-height: 100vh;
    }

    .admin-sidebar-brand {
        padding: 22px 18px 18px;
        text-align: center;
        background: rgba(6, 78, 59, 0.72);
        border-bottom: 1px solid rgba(255, 255, 255, 0.14);
        position: relative;
        overflow: hidden;
    }

    .admin-sidebar-brand::after {
        content: "";
        position: absolute;
        right: -45px;
        top: -45px;
        width: 120px;
        height: 120px;
        border-radius: 50%;
        background: rgba(255, 255, 255, 0.10);
    }

    .admin-logo-circle {
        width: 56px;
        height: 56px;
        margin: 0 auto 10px;
        border-radius: 19px;
        background: linear-gradient(135deg, #22c55e, #a3e635);
        display: flex;
        align-items: center;
        justify-content: center;
        color: #052e16;
        font-size: 27px;
        font-weight: 950;
        box-shadow: 0 12px 24px rgba(34, 197, 94, 0.30);
        position: relative;
        z-index: 2;
    }

    .admin-sidebar-brand h2 {
        margin: 0;
        font-size: 22px;
        color: #ffffff;
        font-weight: 950;
        letter-spacing: -0.3px;
        position: relative;
        z-index: 2;
    }

    .admin-sidebar-brand p {
        margin: 6px 0 0;
        font-size: 11px;
        color: var(--admin-sidebar-muted);
        line-height: 1.4;
        position: relative;
        z-index: 2;
    }

    .admin-sidebar-user {
        padding: 15px 16px;
        border-bottom: 1px solid rgba(255, 255, 255, 0.13);
    }

    .admin-user-card {
        display: grid;
        grid-template-columns: 42px 1fr;
        gap: 10px;
        align-items: center;
        padding: 12px;
        border-radius: 18px;
        background: rgba(255, 255, 255, 0.08);
        border: 1px solid rgba(255, 255, 255, 0.13);
    }

    .admin-user-avatar {
        width: 42px;
        height: 42px;
        border-radius: 15px;
        background: #dcfce7;
        color: #065f46;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 19px;
        font-weight: 950;
    }

    .admin-user-name {
        display: block;
        font-size: 13px;
        color: #ffffff;
        font-weight: 950;
        line-height: 1.3;
        word-break: break-word;
    }

    .admin-user-role {
        display: inline-flex;
        margin-top: 5px;
        padding: 4px 8px;
        border-radius: 999px;
        background: rgba(34, 197, 94, 0.18);
        color: #bbf7d0;
        font-size: 10px;
        font-weight: 950;
        text-transform: uppercase;
        letter-spacing: 0.4px;
    }

    .admin-sidebar-menu {
        padding: 12px 12px 22px;
    }

    .admin-menu-title {
        color: #bbf7d0;
        font-size: 10px;
        padding: 15px 10px 7px;
        text-transform: uppercase;
        letter-spacing: 1.2px;
        font-weight: 950;
    }

    .admin-menu-link {
        display: flex;
        align-items: center;
        gap: 11px;
        color: var(--admin-sidebar-text);
        padding: 11px 12px;
        margin-bottom: 5px;
        text-decoration: none;
        font-size: 13px;
        border-radius: 15px;
        border: 1px solid transparent;
        transition: 0.22s ease;
        line-height: 1.3;
        font-weight: 800;
    }

    .admin-menu-link:hover {
        background: rgba(255, 255, 255, 0.11);
        color: #ffffff;
        border-color: rgba(255, 255, 255, 0.14);
        transform: translateX(3px);
    }

    .admin-menu-link.active {
        background: #22c55e;
        color: #ffffff;
        border-color: rgba(255, 255, 255, 0.22);
        font-weight: 950;
        box-shadow: 0 10px 22px rgba(34, 197, 94, 0.22);
    }

    .admin-menu-icon {
        width: 31px;
        height: 31px;
        min-width: 31px;
        border-radius: 11px;
        background: rgba(255, 255, 255, 0.10);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 15px;
    }

    .admin-menu-link.active .admin-menu-icon {
        background: rgba(255, 255, 255, 0.20);
    }

    .admin-menu-text {
        flex: 1;
        word-break: break-word;
    }

    .admin-logout {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
        margin: 18px 0 0;
        padding: 12px 14px;
        background: linear-gradient(135deg, #dc2626, #991b1b);
        color: #ffffff;
        border-radius: 15px;
        text-decoration: none;
        font-size: 13px;
        font-weight: 950;
        transition: 0.22s ease;
        box-shadow: 0 12px 24px rgba(220, 38, 38, 0.22);
    }

    .admin-logout:hover {
        transform: translateY(-2px);
        box-shadow: 0 15px 28px rgba(220, 38, 38, 0.28);
    }

    @media(max-width: 1100px) {
        :root {
            --admin-sidebar-width: 230px;
        }

        .admin-sidebar-brand h2 {
            font-size: 20px;
        }

        .admin-menu-link {
            font-size: 12px;
            padding: 10px;
        }

        .admin-menu-icon {
            width: 29px;
            height: 29px;
            min-width: 29px;
        }
    }

    @media(max-width: 768px) {
        .admin-sidebar {
            position: relative;
            width: 100%;
            height: auto;
            max-height: none;
            overflow-y: visible;
            overflow-x: hidden;
        }

        .main,
        .admin-main-content {
            margin-left: 0;
        }

        .admin-sidebar-menu {
            display: grid;
            grid-template-columns: 1fr;
            padding-bottom: 14px;
        }

        .admin-sidebar-brand {
            padding: 18px 16px;
        }

        .admin-logo-circle {
            width: 48px;
            height: 48px;
            font-size: 22px;
        }

        .admin-user-card {
            grid-template-columns: 38px 1fr;
        }

        .admin-user-avatar {
            width: 38px;
            height: 38px;
            font-size: 17px;
        }
    }
</style>

<div class="admin-sidebar">

    <div class="admin-sidebar-brand">
        <div class="admin-logo-circle">🌾</div>
        <h2>AgriLink LK</h2>
        <p>Online Agriculture Marketplace</p>
    </div>

    <div class="admin-sidebar-user">
        <div class="admin-user-card">
            <div class="admin-user-avatar">👤</div>
            <div>
                <strong class="admin-user-name"><%= sidebar_adminName %></strong>
                <span class="admin-user-role"><%= sidebar_adminRole %></span>
            </div>
        </div>
    </div>

    <div class="admin-sidebar-menu">

        <div class="admin-menu-title">Main</div>

        <a class="admin-menu-link <%= sidebar_dashboardActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=dashboard">
            <span class="admin-menu-icon">🏠</span>
            <span class="admin-menu-text">Dashboard</span>
        </a>

        <div class="admin-menu-title">User Management</div>

        <a class="admin-menu-link <%= sidebar_farmersActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=farmers">
            <span class="admin-menu-icon">👨‍🌾</span>
            <span class="admin-menu-text">Manage Farmers</span>
        </a>

        <a class="admin-menu-link <%= sidebar_buyersActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=buyers">
            <span class="admin-menu-icon">🛒</span>
            <span class="admin-menu-text">Manage Buyers</span>
        </a>

        <a class="admin-menu-link <%= sidebar_officersActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=officers">
            <span class="admin-menu-icon">🧑‍💼</span>
            <span class="admin-menu-text">Manage Officers</span>
        </a>

        <div class="admin-menu-title">Marketplace</div>

        <a class="admin-menu-link <%= sidebar_categoriesActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=categories">
            <span class="admin-menu-icon">🗂️</span>
            <span class="admin-menu-text">Manage Categories</span>
        </a>

        <a class="admin-menu-link <%= sidebar_productsActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=products">
            <span class="admin-menu-icon">🥬</span>
            <span class="admin-menu-text">Manage Products</span>
        </a>

        <a class="admin-menu-link <%= sidebar_ordersActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=orders">
            <span class="admin-menu-icon">📦</span>
            <span class="admin-menu-text">Manage Orders</span>
        </a>

        <a class="admin-menu-link <%= sidebar_paymentsActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=payments">
            <span class="admin-menu-icon">💳</span>
            <span class="admin-menu-text">Payments</span>
        </a>

        <a class="admin-menu-link <%= sidebar_deliveriesActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=deliveries">
            <span class="admin-menu-icon">🚚</span>
            <span class="admin-menu-text">Deliveries</span>
        </a>

        <a class="admin-menu-link <%= sidebar_reviewsActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=reviews">
            <span class="admin-menu-icon">⭐</span>
            <span class="admin-menu-text">Reviews</span>
        </a>

        <div class="admin-menu-title">System</div>

        <a class="admin-menu-link <%= sidebar_aiActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=aiDashboard">
            <span class="admin-menu-icon">🤖</span>
            <span class="admin-menu-text">AI Insights</span>
        </a>

        <a class="admin-menu-link <%= sidebar_reportsActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=reports">
            <span class="admin-menu-icon">📊</span>
            <span class="admin-menu-text">Reports</span>
        </a>

        <a class="admin-menu-link <%= sidebar_notificationsActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=notifications">
            <span class="admin-menu-icon">🔔</span>
            <span class="admin-menu-text">Notifications</span>
        </a>

        <a class="admin-menu-link <%= sidebar_settingsActive ? "active" : "" %>"
           href="<%= sidebar_contextPath %>/admin?action=settings">
            <span class="admin-menu-icon">⚙️</span>
            <span class="admin-menu-text">Settings</span>
        </a>

        <a class="admin-logout"
           href="<%= sidebar_contextPath %>/logout">
            <span>🚪</span>
            <span>Logout</span>
        </a>

    </div>

</div>