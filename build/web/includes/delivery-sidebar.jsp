<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String contextPath = request.getContextPath();

    String currentUrl = request.getRequestURI();
    String queryString = request.getQueryString();

    if (currentUrl == null) {
        currentUrl = "";
    }

    if (queryString != null && !queryString.trim().isEmpty()) {
        currentUrl = currentUrl + "?" + queryString;
    }

    String lowerUrl = currentUrl.toLowerCase();

    Object fullNameObj = session.getAttribute("fullName");
    Object roleObj = session.getAttribute("role");

    String deliveryName = fullNameObj == null ? "Delivery Officer" : fullNameObj.toString();
    String deliveryRole = roleObj == null ? "DELIVERY_OFFICER" : roleObj.toString();

    boolean dashboardActive =
            lowerUrl.contains("action=dashboard")
            || lowerUrl.endsWith("/delivery")
            || lowerUrl.contains("/delivery/dashboard");

    boolean deliveriesActive =
            lowerUrl.contains("action=deliveries")
            || lowerUrl.contains("action=deliverydetails")
            || lowerUrl.contains("action=viewdelivery")
            || lowerUrl.contains("/delivery/deliveries")
            || lowerUrl.contains("/delivery/delivery-details");

    boolean profileActive =
            lowerUrl.contains("action=profile")
            || lowerUrl.contains("/delivery/profile");
%>

<style>
    .delivery-sidebar {
        width: 270px;
        height: 100vh;
        max-height: 100vh;
        position: fixed;
        left: 0;
        top: 0;
        background:
            linear-gradient(180deg, rgba(15, 23, 42, 0.98), rgba(6, 78, 59, 0.98));
        color: white;
        z-index: 1000;
        overflow-y: scroll;
        overflow-x: hidden;
        box-shadow: 12px 0 35px rgba(15, 23, 42, 0.25);
    }

    .delivery-sidebar::-webkit-scrollbar {
        width: 7px;
    }

    .delivery-sidebar::-webkit-scrollbar-track {
        background: rgba(255, 255, 255, 0.08);
    }

    .delivery-sidebar::-webkit-scrollbar-thumb {
        background: rgba(34, 197, 94, 0.75);
        border-radius: 999px;
    }

    .delivery-sidebar-header {
        padding: 24px 20px 18px;
        border-bottom: 1px solid rgba(255, 255, 255, 0.12);
    }

    .delivery-logo-box {
        display: flex;
        align-items: center;
        gap: 13px;
    }

    .delivery-logo-icon {
        width: 48px;
        height: 48px;
        border-radius: 17px;
        background: linear-gradient(135deg, #22c55e, #3b82f6);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
        box-shadow: 0 12px 25px rgba(34, 197, 94, 0.25);
    }

    .delivery-logo-title {
        font-size: 18px;
        font-weight: 950;
        letter-spacing: -0.4px;
        margin: 0;
        color: white;
    }

    .delivery-logo-subtitle {
        margin: 4px 0 0;
        color: #bbf7d0;
        font-size: 12px;
        font-weight: 800;
    }

    .delivery-user-card {
        margin: 18px 0 0;
        padding: 14px;
        border-radius: 18px;
        background: rgba(255, 255, 255, 0.10);
        border: 1px solid rgba(255, 255, 255, 0.13);
    }

    .delivery-user-name {
        color: white;
        font-size: 14px;
        font-weight: 950;
        margin-bottom: 4px;
        word-break: break-word;
    }

    .delivery-user-role {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        padding: 5px 9px;
        border-radius: 999px;
        background: rgba(34, 197, 94, 0.18);
        color: #dcfce7;
        font-size: 11px;
        font-weight: 900;
    }

    .delivery-menu {
        padding: 18px 14px 22px;
    }

    .delivery-menu-section {
        color: #86efac;
        font-size: 11px;
        font-weight: 950;
        text-transform: uppercase;
        letter-spacing: 0.8px;
        margin: 18px 10px 9px;
    }

    .delivery-menu-section:first-child {
        margin-top: 0;
    }

    .delivery-menu-item {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 13px 14px;
        border-radius: 16px;
        text-decoration: none;
        color: #d1d5db;
        font-size: 14px;
        font-weight: 850;
        margin-bottom: 8px;
        transition: 0.2s ease;
        position: relative;
    }

    .delivery-menu-item:hover {
        background: rgba(255, 255, 255, 0.10);
        color: white;
        transform: translateX(4px);
    }

    .delivery-menu-item.active {
        background: linear-gradient(135deg, #22c55e, #16a34a);
        color: white;
        box-shadow: 0 12px 25px rgba(34, 197, 94, 0.22);
    }

    .delivery-menu-item.active::before {
        content: "";
        position: absolute;
        left: -14px;
        top: 50%;
        transform: translateY(-50%);
        width: 5px;
        height: 28px;
        border-radius: 999px;
        background: #bbf7d0;
    }

    .delivery-menu-icon {
        width: 28px;
        height: 28px;
        border-radius: 10px;
        background: rgba(255, 255, 255, 0.10);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 15px;
        flex-shrink: 0;
    }

    .delivery-menu-item.active .delivery-menu-icon {
        background: rgba(255, 255, 255, 0.22);
    }

    .delivery-menu-text {
        flex: 1;
    }

    .delivery-quick-box {
        margin: 18px 14px 22px;
        padding: 16px;
        border-radius: 20px;
        background: rgba(255, 255, 255, 0.09);
        border: 1px solid rgba(255, 255, 255, 0.13);
    }

    .delivery-quick-title {
        color: white;
        font-size: 14px;
        font-weight: 950;
        margin-bottom: 7px;
    }

    .delivery-quick-text {
        color: #d1fae5;
        font-size: 12px;
        line-height: 1.6;
        margin-bottom: 12px;
    }

    .delivery-quick-btn {
        display: flex;
        justify-content: center;
        text-decoration: none;
        padding: 10px 12px;
        border-radius: 13px;
        background: white;
        color: #047857;
        font-size: 12px;
        font-weight: 950;
        transition: 0.2s ease;
    }

    .delivery-quick-btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 12px 22px rgba(0, 0, 0, 0.18);
    }

    .delivery-logout {
        color: #fecaca !important;
    }

    .delivery-logout:hover {
        background: rgba(220, 38, 38, 0.16) !important;
        color: white !important;
    }

    .delivery-main-content {
        margin-left: 270px;
        min-height: 100vh;
    }

    @media (max-width: 992px) {
        .delivery-sidebar {
            width: 230px;
        }

        .delivery-main-content {
            margin-left: 230px;
        }

        .delivery-menu-item {
            font-size: 13px;
            padding: 12px;
        }
    }

    @media (max-width: 768px) {
        .delivery-sidebar {
            position: relative;
            width: 100%;
            height: auto;
            max-height: none;
            overflow: visible;
        }

        .delivery-main-content {
            margin-left: 0;
        }

        .delivery-menu {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 8px;
        }

        .delivery-menu-section {
            grid-column: 1 / -1;
            margin-top: 12px;
        }

        .delivery-menu-item {
            margin-bottom: 0;
        }

        .delivery-quick-box {
            display: none;
        }
    }

    @media (max-width: 520px) {
        .delivery-menu {
            grid-template-columns: 1fr;
        }
    }
</style>

<aside class="delivery-sidebar">

    <div class="delivery-sidebar-header">
        <div class="delivery-logo-box">
            <div class="delivery-logo-icon">
                🚚
            </div>

            <div>
                <h2 class="delivery-logo-title">AgriLink LK</h2>
                <p class="delivery-logo-subtitle">Delivery Officer Panel</p>
            </div>
        </div>

        <div class="delivery-user-card">
            <div class="delivery-user-name">
                <%= deliveryName %>
            </div>

            <div class="delivery-user-role">
                ● <%= deliveryRole.replace("_", " ") %>
            </div>
        </div>
    </div>

    <nav class="delivery-menu">

        <div class="delivery-menu-section">Main</div>

        <a class="delivery-menu-item <%= dashboardActive ? "active" : "" %>"
           href="<%= contextPath %>/delivery?action=dashboard">
            <span class="delivery-menu-icon">🏠</span>
            <span class="delivery-menu-text">Dashboard</span>
        </a>

        <a class="delivery-menu-item <%= deliveriesActive ? "active" : "" %>"
           href="<%= contextPath %>/delivery?action=deliveries">
            <span class="delivery-menu-icon">📦</span>
            <span class="delivery-menu-text">My Deliveries</span>
        </a>

        <div class="delivery-menu-section">Account</div>

        <a class="delivery-menu-item <%= profileActive ? "active" : "" %>"
           href="<%= contextPath %>/delivery?action=profile">
            <span class="delivery-menu-icon">👤</span>
            <span class="delivery-menu-text">My Profile</span>
        </a>

        <a class="delivery-menu-item delivery-logout"
           href="<%= contextPath %>/logout">
            <span class="delivery-menu-icon">🚪</span>
            <span class="delivery-menu-text">Logout</span>
        </a>

    </nav>

    <div class="delivery-quick-box">
        <div class="delivery-quick-title">Quick Delivery Check</div>
        <div class="delivery-quick-text">
            View your assigned deliveries and update the delivery status after pickup or delivery.
        </div>

        <a class="delivery-quick-btn"
           href="<%= contextPath %>/delivery?action=deliveries">
            Open Deliveries
        </a>
    </div>

</aside>