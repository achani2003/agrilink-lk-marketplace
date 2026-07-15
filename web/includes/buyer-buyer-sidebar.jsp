<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String contextPath = request.getContextPath();

    String currentUrl = request.getRequestURI();
    String queryString = request.getQueryString();

    if (queryString != null && !queryString.trim().isEmpty()) {
        currentUrl = currentUrl + "?" + queryString;
    }

    Object fullNameObj = session.getAttribute("fullName");
    Object roleObj = session.getAttribute("role");

    String buyerName = fullNameObj == null ? "Buyer" : fullNameObj.toString();
    String buyerRole = roleObj == null ? "BUYER" : roleObj.toString();

    String action = request.getParameter("action");

    if (action == null) {
        action = "";
    }

    boolean dashboardActive = action.equals("dashboard")
            || currentUrl.contains("/buyer/dashboard.jsp");

    boolean marketplaceActive = action.equals("marketplace")
            || currentUrl.contains("/marketplace");

    boolean cartActive = action.equals("cart")
            || currentUrl.contains("/cart");

    boolean ordersActive = action.equals("orders")
            || action.equals("orderDetails")
            || currentUrl.contains("/buyer/orders.jsp")
            || currentUrl.contains("/buyer/order-details.jsp");

    boolean reviewsActive = action.equals("reviews")
            || action.equals("reviewForm")
            || currentUrl.contains("/buyer/reviews.jsp")
            || currentUrl.contains("/buyer/add-review.jsp");

    boolean notificationsActive = action.equals("notifications")
            || currentUrl.contains("/buyer/notifications.jsp");

    boolean profileActive = action.equals("profile")
            || currentUrl.contains("/buyer/profile.jsp");
%>

<style>
    .buyer-sidebar {
        width: 230px;
        height: 100vh;
        background: #1b5e20;
        position: fixed;
        top: 0;
        left: 0;
        color: white;
        overflow-y: auto;
        box-shadow: 2px 0 8px rgba(0,0,0,0.15);
        z-index: 1000;
    }

    .buyer-sidebar-logo {
        padding: 22px 18px;
        border-bottom: 1px solid rgba(255,255,255,0.18);
        text-align: center;
    }

    .buyer-sidebar-logo h2 {
        margin: 0;
        font-size: 22px;
        color: #ffffff;
        letter-spacing: 0.5px;
    }

    .buyer-sidebar-logo p {
        margin: 6px 0 0;
        font-size: 12px;
        color: #c8e6c9;
    }

    .buyer-user-box {
        padding: 18px;
        border-bottom: 1px solid rgba(255,255,255,0.18);
        background: rgba(0,0,0,0.12);
    }

    .buyer-user-name {
        font-size: 15px;
        font-weight: bold;
        color: #ffffff;
        margin-bottom: 5px;
        word-break: break-word;
    }

    .buyer-user-role {
        font-size: 12px;
        color: #c8e6c9;
        text-transform: uppercase;
        letter-spacing: 0.5px;
    }

    .buyer-menu {
        padding: 15px 0;
    }

    .buyer-menu-title {
        padding: 10px 20px 6px;
        font-size: 11px;
        color: #a5d6a7;
        text-transform: uppercase;
        letter-spacing: 0.8px;
        font-weight: bold;
    }

    .buyer-menu a {
        display: block;
        padding: 13px 20px;
        color: #ffffff;
        text-decoration: none;
        font-size: 14px;
        border-left: 4px solid transparent;
        transition: 0.2s ease;
    }

    .buyer-menu a:hover {
        background: rgba(255,255,255,0.12);
        border-left-color: #a5d6a7;
    }

    .buyer-menu a.active {
        background: #2e7d32;
        border-left-color: #ffffff;
        font-weight: bold;
    }

    .buyer-menu-icon {
        display: inline-block;
        width: 24px;
        text-align: center;
        margin-right: 8px;
    }

    .buyer-logout {
        margin-top: 10px;
        border-top: 1px solid rgba(255,255,255,0.18);
        padding-top: 12px;
    }

    .buyer-logout a {
        color: #ffcdd2;
    }

    .buyer-logout a:hover {
        background: rgba(198,40,40,0.25);
        border-left-color: #ffcdd2;
    }

    @media(max-width: 1000px) {
        .buyer-sidebar {
            width: 190px;
        }

        .buyer-menu a {
            padding: 12px 14px;
            font-size: 13px;
        }

        .buyer-sidebar-logo h2 {
            font-size: 19px;
        }
    }
</style>

<div class="buyer-sidebar">

    <div class="buyer-sidebar-logo">
        <h2>AgriLink LK</h2>
        <p>Buyer Panel</p>
    </div>

    <div class="buyer-user-box">
        <div class="buyer-user-name"><%= buyerName %></div>
        <div class="buyer-user-role"><%= buyerRole %></div>
    </div>

    <div class="buyer-menu">

        <div class="buyer-menu-title">Main</div>

        <a href="<%= contextPath %>/buyer?action=dashboard"
           class="<%= dashboardActive ? "active" : "" %>">
            <span class="buyer-menu-icon">🏠</span>
            Dashboard
        </a>

        <a href="<%= contextPath %>/buyer?action=marketplace"
           class="<%= marketplaceActive ? "active" : "" %>">
            <span class="buyer-menu-icon">🛒</span>
            Marketplace
        </a>

        <a href="<%= contextPath %>/buyer?action=cart"
           class="<%= cartActive ? "active" : "" %>">
            <span class="buyer-menu-icon">🧺</span>
            My Cart
        </a>

        <a href="<%= contextPath %>/buyer?action=orders"
           class="<%= ordersActive ? "active" : "" %>">
            <span class="buyer-menu-icon">📦</span>
            My Orders
        </a>

        <div class="buyer-menu-title">Account</div>

        <a href="<%= contextPath %>/buyer?action=reviews"
           class="<%= reviewsActive ? "active" : "" %>">
            <span class="buyer-menu-icon">⭐</span>
            My Reviews
        </a>

        <a href="<%= contextPath %>/buyer?action=notifications"
           class="<%= notificationsActive ? "active" : "" %>">
            <span class="buyer-menu-icon">🔔</span>
            Notifications
        </a>

        <a href="<%= contextPath %>/buyer?action=profile"
           class="<%= profileActive ? "active" : "" %>">
            <span class="buyer-menu-icon">👤</span>
            My Profile
        </a>

        <div class="buyer-logout">
            <a href="<%= contextPath %>/logout">
                <span class="buyer-menu-icon">🚪</span>
                Logout
            </a>
        </div>

    </div>

</div>