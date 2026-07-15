<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
    private String safeOfficer(Object value) {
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

    String officerName = fullNameObj == null ? "Agri Officer" : fullNameObj.toString();
    String officerRole = roleObj == null ? "AGRI_OFFICER" : roleObj.toString();

    boolean dashboardActive =
            lowerUrl.contains("action=dashboard")
            || lowerUrl.contains("/officer/dashboard");

    boolean farmersActive =
            lowerUrl.contains("action=farmers")
            || lowerUrl.contains("action=farmerdetails")
            || lowerUrl.contains("/officer/farmers")
            || lowerUrl.contains("/officer/farmer-details");

    boolean productsActive =
            lowerUrl.contains("action=products")
            || lowerUrl.contains("action=productdetails")
            || lowerUrl.contains("/officer/products")
            || lowerUrl.contains("/officer/product-details");

    boolean qualityInspectionsActive =
            lowerUrl.contains("action=qualityinspections")
            || lowerUrl.contains("/officer/quality-inspections");

    boolean addInspectionActive =
            lowerUrl.contains("action=addinspection")
            || lowerUrl.contains("/officer/add-inspection");

    boolean marketPricesActive =
            lowerUrl.contains("action=marketprices")
            || lowerUrl.contains("/officer/market-prices");

    boolean notificationsActive =
            lowerUrl.contains("action=notifications")
            || lowerUrl.contains("/officer/notifications");

    boolean profileActive =
            lowerUrl.contains("action=profile")
            || lowerUrl.contains("/officer/profile");
%>

<style>
    :root {
        --officer-green: #16a34a;
        --officer-dark: #064e3b;
        --officer-blue: #2563eb;
        --officer-light: #ecfdf5;
        --officer-border: #d1fae5;
        --officer-text: #1f2937;
        --officer-muted: #6b7280;
        --officer-white: #ffffff;
        --officer-danger: #dc2626;
    }

    .officer-sidebar {
        width: 270px;
        height: 100vh;
        max-height: 100vh;
        background: linear-gradient(180deg, #0f172a 0%, #064e3b 48%, #047857 100%);
        color: var(--officer-white);
        position: fixed;
        top: 0;
        left: 0;
        z-index: 1000;
        box-shadow: 8px 0 30px rgba(0, 0, 0, 0.18);
        overflow-y: scroll;
        overflow-x: hidden;
        scrollbar-width: thin;
        scrollbar-color: rgba(255, 255, 255, 0.45) rgba(255, 255, 255, 0.08);
    }

    .officer-sidebar::-webkit-scrollbar {
        width: 8px;
    }

    .officer-sidebar::-webkit-scrollbar-track {
        background: rgba(255, 255, 255, 0.08);
    }

    .officer-sidebar::-webkit-scrollbar-thumb {
        background: rgba(255, 255, 255, 0.40);
        border-radius: 20px;
    }

    .officer-sidebar::-webkit-scrollbar-thumb:hover {
        background: rgba(255, 255, 255, 0.60);
    }

    .officer-brand {
        padding: 24px 22px;
        border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .officer-brand-icon {
        width: 46px;
        height: 46px;
        border-radius: 16px;
        background: rgba(255, 255, 255, 0.16);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
        flex-shrink: 0;
    }

    .officer-brand-text h2 {
        margin: 0;
        font-size: 20px;
        font-weight: 800;
        letter-spacing: 0.2px;
    }

    .officer-brand-text p {
        margin: 3px 0 0;
        font-size: 12px;
        color: #bbf7d0;
    }

    .officer-user-box {
        margin: 18px 18px 10px;
        padding: 16px;
        background: rgba(255, 255, 255, 0.12);
        border: 1px solid rgba(255, 255, 255, 0.16);
        border-radius: 18px;
    }

    .officer-user-name {
        font-size: 15px;
        font-weight: 700;
        margin-bottom: 4px;
        word-break: break-word;
        line-height: 1.4;
    }

    .officer-user-role {
        display: inline-block;
        padding: 4px 10px;
        border-radius: 999px;
        background: rgba(59, 130, 246, 0.25);
        color: #dbeafe;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.5px;
    }

    .officer-menu {
        padding: 12px 14px 35px;
    }

    .officer-menu-title {
        padding: 14px 12px 8px;
        font-size: 11px;
        font-weight: 800;
        color: #a7f3d0;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    .officer-menu a {
        text-decoration: none;
        display: block;
    }

    .officer-menu-item {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 12px 14px;
        margin: 5px 0;
        border-radius: 14px;
        color: #ecfdf5;
        font-size: 14px;
        font-weight: 600;
        transition: all 0.2s ease;
        border: 1px solid transparent;
    }

    .officer-menu-item:hover {
        background: rgba(255, 255, 255, 0.13);
        transform: translateX(4px);
    }

    .officer-menu-item.active {
        background: #ffffff;
        color: #065f46;
        box-shadow: 0 10px 24px rgba(0, 0, 0, 0.16);
    }

    .officer-menu-icon {
        width: 28px;
        height: 28px;
        border-radius: 10px;
        background: rgba(255, 255, 255, 0.14);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 15px;
        flex-shrink: 0;
    }

    .officer-menu-item.active .officer-menu-icon {
        background: #dcfce7;
    }

    .officer-menu-text {
        flex: 1;
    }

    .officer-menu-badge {
        padding: 3px 7px;
        border-radius: 999px;
        background: rgba(255, 255, 255, 0.14);
        color: #dcfce7;
        font-size: 10px;
        font-weight: 800;
    }

    .officer-menu-item.active .officer-menu-badge {
        background: #dcfce7;
        color: #065f46;
    }

    .officer-logout {
        margin-top: 14px;
        border-top: 1px solid rgba(255, 255, 255, 0.14);
        padding-top: 14px;
    }

    .officer-logout .officer-menu-item {
        color: #fee2e2;
    }

    .officer-logout .officer-menu-item:hover {
        background: rgba(220, 38, 38, 0.18);
    }

    .officer-main-content {
        margin-left: 270px;
    }

    @media (max-width: 992px) {
        .officer-sidebar {
            width: 230px;
            height: 100vh;
            max-height: 100vh;
            overflow-y: scroll;
            overflow-x: hidden;
        }

        .officer-main-content {
            margin-left: 230px;
        }

        .officer-brand {
            padding: 22px 18px;
        }

        .officer-menu-item {
            padding: 11px 12px;
            font-size: 13px;
        }
    }

    @media (max-width: 768px) {
        .officer-sidebar {
            position: relative;
            width: 100%;
            height: auto;
            max-height: none;
            overflow-y: visible;
            overflow-x: hidden;
        }

        .officer-main-content {
            margin-left: 0;
        }

        .officer-menu {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 6px;
            padding: 12px;
        }

        .officer-menu-title,
        .officer-user-box,
        .officer-logout {
            grid-column: 1 / -1;
        }

        .officer-brand {
            padding: 18px;
        }

        .officer-menu-item:hover {
            transform: none;
        }
    }

    @media (max-width: 480px) {
        .officer-menu {
            grid-template-columns: 1fr;
        }
    }
</style>

<aside class="officer-sidebar">

    <div class="officer-brand">
        <div class="officer-brand-icon">🛡️</div>

        <div class="officer-brand-text">
            <h2>AgriLink LK</h2>
            <p>Agri Officer Panel</p>
        </div>
    </div>

    <div class="officer-user-box">
        <div class="officer-user-name"><%= safeOfficer(officerName) %></div>
        <span class="officer-user-role"><%= safeOfficer(officerRole) %></span>
    </div>

    <nav class="officer-menu">

        <div class="officer-menu-title">Main Menu</div>

        <a href="<%= contextPath %>/officer?action=dashboard">
            <div class="officer-menu-item <%= dashboardActive ? "active" : "" %>">
                <span class="officer-menu-icon">🏠</span>
                <span class="officer-menu-text">Dashboard</span>
            </div>
        </a>

        <div class="officer-menu-title">Farmer Monitoring</div>

        <a href="<%= contextPath %>/officer?action=farmers">
            <div class="officer-menu-item <%= farmersActive ? "active" : "" %>">
                <span class="officer-menu-icon">👨‍🌾</span>
                <span class="officer-menu-text">Farmers</span>
            </div>
        </a>

        <a href="<%= contextPath %>/officer?action=products">
            <div class="officer-menu-item <%= productsActive ? "active" : "" %>">
                <span class="officer-menu-icon">🥬</span>
                <span class="officer-menu-text">Products</span>
            </div>
        </a>

        <div class="officer-menu-title">Quality Control</div>

        <a href="<%= contextPath %>/officer?action=qualityInspections">
            <div class="officer-menu-item <%= qualityInspectionsActive ? "active" : "" %>">
                <span class="officer-menu-icon">✅</span>
                <span class="officer-menu-text">Quality Inspections</span>
            </div>
        </a>

        <a href="<%= contextPath %>/officer?action=addInspection">
            <div class="officer-menu-item <%= addInspectionActive ? "active" : "" %>">
                <span class="officer-menu-icon">➕</span>
                <span class="officer-menu-text">Add Inspection</span>
            </div>
        </a>

        <div class="officer-menu-title">Market Support</div>

        <a href="<%= contextPath %>/officer?action=marketPrices">
            <div class="officer-menu-item <%= marketPricesActive ? "active" : "" %>">
                <span class="officer-menu-icon">💹</span>
                <span class="officer-menu-text">Market Prices</span>
            </div>
        </a>

        <a href="<%= contextPath %>/officer?action=notifications">
            <div class="officer-menu-item <%= notificationsActive ? "active" : "" %>">
                <span class="officer-menu-icon">🔔</span>
                <span class="officer-menu-text">Notifications</span>
            </div>
        </a>

        <div class="officer-menu-title">Account</div>

        <a href="<%= contextPath %>/officer?action=profile">
            <div class="officer-menu-item <%= profileActive ? "active" : "" %>">
                <span class="officer-menu-icon">👤</span>
                <span class="officer-menu-text">Profile</span>
            </div>
        </a>

        <div class="officer-logout">
            <a href="<%= contextPath %>/logout">
                <div class="officer-menu-item">
                    <span class="officer-menu-icon">🚪</span>
                    <span class="officer-menu-text">Logout</span>
                </div>
            </a>
        </div>

    </nav>

</aside>