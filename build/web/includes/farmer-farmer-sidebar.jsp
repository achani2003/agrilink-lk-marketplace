<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
    private String safeSidebar(Object value) {

        if (value == null) {
            return "";
        }

        String text = value.toString();

        return text
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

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

    String farmerName = fullNameObj == null
            ? "Farmer"
            : fullNameObj.toString();

    String farmerRole = roleObj == null
            ? "FARMER"
            : roleObj.toString();


    boolean dashboardActive =
            lowerUrl.contains("action=dashboard")
            || lowerUrl.contains("/farmer/dashboard");


    boolean productsActive =
            lowerUrl.contains("action=products")
            || lowerUrl.contains("action=myproducts")
            || lowerUrl.contains("action=editproduct")
            || lowerUrl.contains("/farmer/products")
            || lowerUrl.contains("/farmer/edit-product");


    boolean addProductActive =
            lowerUrl.contains("action=addproduct")
            || lowerUrl.contains("/farmer/add-product");


    boolean lowStockActive =
            lowerUrl.contains("action=lowstock")
            || lowerUrl.contains("/farmer/low-stock");


    boolean ordersActive =
            lowerUrl.contains("action=orders")
            || lowerUrl.contains("action=orderdetails")
            || lowerUrl.contains("/farmer/orders")
            || lowerUrl.contains("/farmer/order-details");


    boolean deliveriesActive =
            lowerUrl.contains("action=deliveries")
            || lowerUrl.contains("/farmer/deliveries");


    boolean paymentsActive =
            lowerUrl.contains("action=payments")
            || lowerUrl.contains("/farmer/payments");


    boolean incomeReportActive =
            lowerUrl.contains("action=incomereport")
            || lowerUrl.contains("/farmer/income-report");


    boolean reviewsActive =
            lowerUrl.contains("action=reviews")
            || lowerUrl.contains("/farmer/reviews");


    boolean notificationsActive =
            lowerUrl.contains("action=notifications")
            || lowerUrl.contains("/farmer/notifications");


    boolean aiInsightsActive =
            lowerUrl.contains("action=aiinsights")
            || lowerUrl.contains("action=ai")
            || lowerUrl.contains("/farmer/ai-insights");


    boolean profileActive =
            lowerUrl.contains("action=profile")
            || lowerUrl.contains("/farmer/profile");
%>


<style>

    :root {
        --farmer-sidebar-width: 270px;

        --farmer-green: #16a34a;
        --farmer-dark: #064e3b;
        --farmer-darkest: #052e25;
        --farmer-medium: #047857;

        --farmer-light: #ecfdf5;
        --farmer-border: #d1fae5;

        --farmer-white: #ffffff;
        --farmer-muted-light: #bbf7d0;
    }


    /* =====================================================
       MAIN CONTENT POSITION
       ===================================================== */

    .farmer-main-content {
        margin-left: var(--farmer-sidebar-width) !important;
        min-height: 100vh;
        transition: margin-left 0.25s ease;
    }


    /* =====================================================
       DESKTOP SIDEBAR
       ===================================================== */

    .farmer-desktop-sidebar {
        position: fixed;

        top: 0;
        left: 0;

        width: var(--farmer-sidebar-width);
        height: 100vh;

        z-index: 1040;

        display: flex;
        flex-direction: column;

        color: var(--farmer-white);

        background:
            radial-gradient(
                circle at top left,
                rgba(255, 255, 255, 0.14),
                transparent 27%
            ),
            linear-gradient(
                180deg,
                var(--farmer-darkest) 0%,
                var(--farmer-dark) 45%,
                var(--farmer-medium) 100%
            );

        box-shadow:
            10px 0 35px
            rgba(15, 23, 42, 0.22);

        overflow: hidden;
    }


    .farmer-sidebar-scroll {
        flex: 1;

        overflow-y: auto;
        overflow-x: hidden;

        scrollbar-width: thin;

        scrollbar-color:
            rgba(255, 255, 255, 0.42)
            rgba(255, 255, 255, 0.08);
    }


    .farmer-sidebar-scroll::-webkit-scrollbar {
        width: 6px;
    }


    .farmer-sidebar-scroll::-webkit-scrollbar-track {
        background:
            rgba(255, 255, 255, 0.08);
    }


    .farmer-sidebar-scroll::-webkit-scrollbar-thumb {
        background:
            rgba(255, 255, 255, 0.38);

        border-radius: 20px;
    }


    /* =====================================================
       BRAND
       ===================================================== */

    .farmer-brand {
        min-height: 82px;

        padding: 18px;

        display: flex;
        align-items: center;

        gap: 11px;

        border-bottom:
            1px solid
            rgba(255, 255, 255, 0.14);

        flex-shrink: 0;
    }


    .farmer-brand-icon {
        width: 44px;
        height: 44px;

        display: flex;
        align-items: center;
        justify-content: center;

        flex-shrink: 0;

        border-radius: 15px;

        background:
            rgba(255, 255, 255, 0.16);

        border:
            1px solid
            rgba(255, 255, 255, 0.18);

        font-size: 22px;

        box-shadow:
            0 10px 20px
            rgba(0, 0, 0, 0.14);
    }


    .farmer-brand-title {
        margin: 0;

        color: white;

        font-size: 18px;

        font-weight: 900;

        letter-spacing: 0.2px;
    }


    .farmer-brand-subtitle {
        margin: 3px 0 0;

        color: var(--farmer-muted-light);

        font-size: 11px;

        font-weight: 700;
    }


    /* =====================================================
       USER CARD
       ===================================================== */

    .farmer-user-card {
        margin: 14px 14px 7px;

        padding: 13px;

        border-radius: 17px;

        background:
            rgba(255, 255, 255, 0.12);

        border:
            1px solid
            rgba(255, 255, 255, 0.16);

        box-shadow:
            inset 0 1px 0
            rgba(255, 255, 255, 0.08);
    }


    .farmer-user-avatar {
        width: 40px;
        height: 40px;

        display: flex;
        align-items: center;
        justify-content: center;

        flex-shrink: 0;

        border-radius: 13px;

        background: #dcfce7;

        color: #065f46;

        font-size: 19px;
    }


    .farmer-user-name {
        max-width: 155px;

        margin-bottom: 4px;

        color: white;

        font-size: 13px;

        font-weight: 900;

        line-height: 1.3;

        overflow: hidden;

        text-overflow: ellipsis;

        white-space: nowrap;
    }


    .farmer-user-role {
        display: inline-block;

        padding: 3px 8px;

        border-radius: 999px;

        background:
            rgba(34, 197, 94, 0.25);

        color: #dcfce7;

        font-size: 9px;

        font-weight: 900;

        letter-spacing: 0.45px;
    }


    /* =====================================================
       MENU
       ===================================================== */

    .farmer-menu {
        padding: 7px 12px 25px;
    }


    .farmer-menu-title {
        margin-top: 4px;

        padding: 12px 10px 6px;

        color: #a7f3d0;

        font-size: 9px;

        font-weight: 900;

        letter-spacing: 0.9px;

        text-transform: uppercase;
    }


    .farmer-nav-link {
        display: flex;

        align-items: center;

        gap: 10px;

        min-height: 45px;

        margin: 3px 0;

        padding: 8px 11px;

        position: relative;

        color: #ecfdf5;

        text-decoration: none;

        border-radius: 13px;

        border: 1px solid transparent;

        font-size: 13px;

        font-weight: 800;

        transition:
            background 0.2s ease,
            color 0.2s ease,
            transform 0.2s ease,
            box-shadow 0.2s ease;
    }


    .farmer-nav-link:hover {
        color: white;

        background:
            rgba(255, 255, 255, 0.13);

        border-color:
            rgba(255, 255, 255, 0.12);

        transform: translateX(3px);
    }


    .farmer-nav-link.active {
        color: #065f46;

        background: white;

        box-shadow:
            0 10px 22px
            rgba(0, 0, 0, 0.16);
    }


    .farmer-nav-link.active::before {
        content: "";

        position: absolute;

        left: -12px;

        width: 4px;
        height: 24px;

        border-radius: 999px;

        background: #86efac;
    }


    .farmer-menu-icon {
        width: 29px;
        height: 29px;

        display: flex;

        align-items: center;
        justify-content: center;

        flex-shrink: 0;

        border-radius: 9px;

        background:
            rgba(255, 255, 255, 0.14);

        font-size: 14px;
    }


    .farmer-nav-link.active
    .farmer-menu-icon {
        color: #065f46;

        background: #dcfce7;
    }


    .farmer-menu-text {
        flex: 1;
    }


    .farmer-menu-badge {
        padding: 3px 7px;

        border-radius: 999px;

        color: #dcfce7;

        background:
            rgba(255, 255, 255, 0.14);

        font-size: 9px;

        font-weight: 900;
    }


    .farmer-nav-link.active
    .farmer-menu-badge {
        color: #065f46;

        background: #dcfce7;
    }


    /* =====================================================
       LOGOUT
       ===================================================== */

    .farmer-logout-area {
        margin-top: 12px;

        padding-top: 12px;

        border-top:
            1px solid
            rgba(255, 255, 255, 0.14);
    }


    .farmer-logout-link {
        color: #fee2e2;
    }


    .farmer-logout-link
    .farmer-menu-icon {
        background:
            rgba(220, 38, 38, 0.18);
    }


    .farmer-logout-link:hover {
        color: white;

        background:
            rgba(220, 38, 38, 0.20);
    }


    /* =====================================================
       MOBILE TOP NAVBAR
       ===================================================== */

    .farmer-mobile-navbar {
        display: none;

        position: fixed;

        top: 0;
        left: 0;
        right: 0;

        min-height: 68px;

        z-index: 1035;

        padding:
            9px
            14px;

        color: white;

        background:
            linear-gradient(
                135deg,
                #052e25,
                #047857
            );

        box-shadow:
            0 5px 20px
            rgba(15, 23, 42, 0.20);
    }


    .farmer-mobile-brand {
        display: flex;

        align-items: center;

        gap: 9px;
    }


    .farmer-mobile-brand-icon {
        width: 40px;
        height: 40px;

        display: flex;

        align-items: center;

        justify-content: center;

        border-radius: 13px;

        background:
            rgba(255, 255, 255, 0.15);

        font-size: 20px;
    }


    .farmer-mobile-brand-title {
        color: white;

        font-size: 15px;

        font-weight: 900;

        line-height: 1.2;
    }


    .farmer-mobile-brand-subtitle {
        margin-top: 2px;

        color: #bbf7d0;

        font-size: 10px;

        font-weight: 700;
    }


    .farmer-menu-toggle {
        width: 43px;
        height: 43px;

        display: flex;

        align-items: center;

        justify-content: center;

        padding: 0;

        border: 1px solid
            rgba(255, 255, 255, 0.20);

        border-radius: 13px;

        color: white;

        background:
            rgba(255, 255, 255, 0.13);

        font-size: 23px;
    }


    .farmer-menu-toggle:hover,
    .farmer-menu-toggle:focus {
        color: white;

        background:
            rgba(255, 255, 255, 0.22);

        box-shadow: none;
    }


    /* =====================================================
       MOBILE OFFCANVAS
       ===================================================== */

    .farmer-mobile-offcanvas {
        width: min(330px, 88vw) !important;

        color: white;

        background:
            radial-gradient(
                circle at top left,
                rgba(255, 255, 255, 0.12),
                transparent 28%
            ),
            linear-gradient(
                180deg,
                #052e25,
                #064e3b 48%,
                #047857
            );
    }


    .farmer-mobile-offcanvas
    .offcanvas-header {
        min-height: 74px;

        padding: 15px 17px;

        border-bottom:
            1px solid
            rgba(255, 255, 255, 0.14);
    }


    .farmer-mobile-offcanvas
    .offcanvas-body {
        padding: 0;

        overflow-y: auto;
    }


    .farmer-offcanvas-close {
        filter: invert(1);

        opacity: 0.9;
    }


    /* =====================================================
       RESPONSIVE
       ===================================================== */

    @media (max-width: 991.98px) {

        .farmer-desktop-sidebar {
            display: none !important;
        }


        .farmer-mobile-navbar {
            display: flex;

            align-items: center;

            justify-content: space-between;
        }


        .farmer-main-content {
            margin-left: 0 !important;

            padding-top: 68px;
        }


        .farmer-nav-link:hover {
            transform: none;
        }

    }


    @media (max-width: 575.98px) {

        .farmer-mobile-navbar {
            padding:
                8px
                10px;
        }


        .farmer-mobile-brand-title {
            font-size: 14px;
        }


        .farmer-menu-toggle {
            width: 40px;
            height: 40px;

            font-size: 21px;
        }

    }

</style>


<!-- =====================================================
     DESKTOP SIDEBAR
     ===================================================== -->

<aside class="farmer-desktop-sidebar d-none d-lg-flex">

    <div class="farmer-brand">

        <div class="farmer-brand-icon">

            <i class="bi bi-flower1"></i>

        </div>


        <div>

            <h2 class="farmer-brand-title">
                AgriLink LK
            </h2>

            <p class="farmer-brand-subtitle">
                Farmer Panel
            </p>

        </div>

    </div>


    <div class="farmer-sidebar-scroll">


        <!-- User -->

        <div class="farmer-user-card">

            <div class="d-flex align-items-center gap-2">

                <div class="farmer-user-avatar">

                    <i class="bi bi-person-fill"></i>

                </div>


                <div class="min-w-0">

                    <div class="farmer-user-name">

                        <%= safeSidebar(farmerName) %>

                    </div>


                    <span class="farmer-user-role">

                        <%= safeSidebar(farmerRole) %>

                    </span>

                </div>

            </div>

        </div>


        <!-- Menu -->

        <nav class="farmer-menu">


            <div class="farmer-menu-title">
                Main Menu
            </div>


            <a href="<%= contextPath %>/farmer?action=dashboard"
               class="farmer-nav-link
               <%= dashboardActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-grid-1x2-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Dashboard
                </span>

            </a>


            <div class="farmer-menu-title">
                Product Management
            </div>


            <a href="<%= contextPath %>/farmer?action=products"
               class="farmer-nav-link
               <%= productsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-box-seam-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    My Products
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=addProduct"
               class="farmer-nav-link
               <%= addProductActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-plus-circle-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Add Product
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=lowStock"
               class="farmer-nav-link
               <%= lowStockActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Low Stock
                </span>

            </a>


            <div class="farmer-menu-title">
                Orders & Sales
            </div>


            <a href="<%= contextPath %>/farmer?action=orders"
               class="farmer-nav-link
               <%= ordersActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-receipt-cutoff"></i>
                </span>

                <span class="farmer-menu-text">
                    Orders
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=deliveries"
               class="farmer-nav-link
               <%= deliveriesActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-truck"></i>
                </span>

                <span class="farmer-menu-text">
                    Deliveries
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=payments"
               class="farmer-nav-link
               <%= paymentsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-credit-card-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Payments
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=incomeReport"
               class="farmer-nav-link
               <%= incomeReportActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-graph-up-arrow"></i>
                </span>

                <span class="farmer-menu-text">
                    Income Report
                </span>

            </a>


            <div class="farmer-menu-title">
                Smart Tools
            </div>


            <a href="<%= contextPath %>/farmer?action=aiInsights"
               class="farmer-nav-link
               <%= aiInsightsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-robot"></i>
                </span>

                <span class="farmer-menu-text">
                    AI Insights
                </span>

                <span class="farmer-menu-badge">
                    AI
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=reviews"
               class="farmer-nav-link
               <%= reviewsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-star-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Reviews
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=notifications"
               class="farmer-nav-link
               <%= notificationsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-bell-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Notifications
                </span>

            </a>


            <div class="farmer-menu-title">
                Account
            </div>


            <a href="<%= contextPath %>/farmer?action=profile"
               class="farmer-nav-link
               <%= profileActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-person-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Profile
                </span>

            </a>


            <div class="farmer-logout-area">

                <a href="<%= contextPath %>/logout"
                   class="farmer-nav-link farmer-logout-link">

                    <span class="farmer-menu-icon">
                        <i class="bi bi-box-arrow-right"></i>
                    </span>

                    <span class="farmer-menu-text">
                        Logout
                    </span>

                </a>

            </div>

        </nav>

    </div>

</aside>


<!-- =====================================================
     MOBILE TOP NAVBAR
     ===================================================== -->

<header class="farmer-mobile-navbar d-lg-none">

    <div class="farmer-mobile-brand">

        <div class="farmer-mobile-brand-icon">

            <i class="bi bi-flower1"></i>

        </div>


        <div>

            <div class="farmer-mobile-brand-title">
                AgriLink LK
            </div>

            <div class="farmer-mobile-brand-subtitle">
                Farmer Panel
            </div>

        </div>

    </div>


    <button type="button"
            class="btn farmer-menu-toggle"
            data-bs-toggle="offcanvas"
            data-bs-target="#farmerMobileMenu"
            aria-controls="farmerMobileMenu"
            aria-label="Open farmer menu">

        <i class="bi bi-list"></i>

    </button>

</header>


<!-- =====================================================
     MOBILE OFFCANVAS SIDEBAR
     ===================================================== -->

<div class="offcanvas offcanvas-start farmer-mobile-offcanvas"
     tabindex="-1"
     id="farmerMobileMenu"
     aria-labelledby="farmerMobileMenuLabel">


    <div class="offcanvas-header">

        <div class="d-flex align-items-center gap-2">

            <div class="farmer-brand-icon">

                <i class="bi bi-flower1"></i>

            </div>


            <div>

                <h5 class="farmer-brand-title mb-0"
                    id="farmerMobileMenuLabel">

                    AgriLink LK

                </h5>

                <div class="farmer-brand-subtitle">

                    Farmer Panel

                </div>

            </div>

        </div>


        <button type="button"
                class="btn-close farmer-offcanvas-close"
                data-bs-dismiss="offcanvas"
                aria-label="Close">

        </button>

    </div>


    <div class="offcanvas-body">


        <!-- Mobile User -->

        <div class="farmer-user-card">

            <div class="d-flex align-items-center gap-2">

                <div class="farmer-user-avatar">

                    <i class="bi bi-person-fill"></i>

                </div>


                <div class="min-w-0">

                    <div class="farmer-user-name">

                        <%= safeSidebar(farmerName) %>

                    </div>


                    <span class="farmer-user-role">

                        <%= safeSidebar(farmerRole) %>

                    </span>

                </div>

            </div>

        </div>


        <!-- Mobile Menu -->

        <nav class="farmer-menu">


            <div class="farmer-menu-title">
                Main Menu
            </div>


            <a href="<%= contextPath %>/farmer?action=dashboard"
               class="farmer-nav-link
               <%= dashboardActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-grid-1x2-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Dashboard
                </span>

            </a>


            <div class="farmer-menu-title">
                Product Management
            </div>


            <a href="<%= contextPath %>/farmer?action=products"
               class="farmer-nav-link
               <%= productsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-box-seam-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    My Products
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=addProduct"
               class="farmer-nav-link
               <%= addProductActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-plus-circle-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Add Product
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=lowStock"
               class="farmer-nav-link
               <%= lowStockActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Low Stock
                </span>

            </a>


            <div class="farmer-menu-title">
                Orders & Sales
            </div>


            <a href="<%= contextPath %>/farmer?action=orders"
               class="farmer-nav-link
               <%= ordersActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-receipt-cutoff"></i>
                </span>

                <span class="farmer-menu-text">
                    Orders
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=deliveries"
               class="farmer-nav-link
               <%= deliveriesActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-truck"></i>
                </span>

                <span class="farmer-menu-text">
                    Deliveries
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=payments"
               class="farmer-nav-link
               <%= paymentsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-credit-card-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Payments
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=incomeReport"
               class="farmer-nav-link
               <%= incomeReportActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-graph-up-arrow"></i>
                </span>

                <span class="farmer-menu-text">
                    Income Report
                </span>

            </a>


            <div class="farmer-menu-title">
                Smart Tools
            </div>


            <a href="<%= contextPath %>/farmer?action=aiInsights"
               class="farmer-nav-link
               <%= aiInsightsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-robot"></i>
                </span>

                <span class="farmer-menu-text">
                    AI Insights
                </span>

                <span class="farmer-menu-badge">
                    AI
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=reviews"
               class="farmer-nav-link
               <%= reviewsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-star-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Reviews
                </span>

            </a>


            <a href="<%= contextPath %>/farmer?action=notifications"
               class="farmer-nav-link
               <%= notificationsActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-bell-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Notifications
                </span>

            </a>


            <div class="farmer-menu-title">
                Account
            </div>


            <a href="<%= contextPath %>/farmer?action=profile"
               class="farmer-nav-link
               <%= profileActive ? "active" : "" %>">

                <span class="farmer-menu-icon">
                    <i class="bi bi-person-fill"></i>
                </span>

                <span class="farmer-menu-text">
                    Profile
                </span>

            </a>


            <div class="farmer-logout-area">

                <a href="<%= contextPath %>/logout"
                   class="farmer-nav-link farmer-logout-link">

                    <span class="farmer-menu-icon">
                        <i class="bi bi-box-arrow-right"></i>
                    </span>

                    <span class="farmer-menu-text">
                        Logout
                    </span>

                </a>

            </div>

        </nav>

    </div>

</div>