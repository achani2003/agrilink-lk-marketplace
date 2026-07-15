<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>

<%!
    private Object getObjValue(Object obj, String key) {
        if (obj == null || key == null) {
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

    private String selected(String value, String selectedValue) {
        if (value == null || selectedValue == null) {
            return "";
        }

        if (value.equalsIgnoreCase(selectedValue)) {
            return "selected";
        }

        return "";
    }

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("ACTIVE".equals(s)) {
            return "badge-success";
        }

        if ("INACTIVE".equals(s) || "DISABLED".equals(s)) {
            return "badge-danger";
        }

        if ("PENDING".equals(s)) {
            return "badge-warning";
        }

        return "badge-secondary";
    }

    private String successMessage(String success) {
        if (success == null) {
            return "";
        }

        if ("created".equalsIgnoreCase(success)) {
            return "Category created successfully.";
        }

        if ("updated".equalsIgnoreCase(success)) {
            return "Category updated successfully.";
        }

        if ("activated".equalsIgnoreCase(success)) {
            return "Category activated successfully.";
        }

        if ("deactivated".equalsIgnoreCase(success)) {
            return "Category deactivated successfully.";
        }

        if ("deleted".equalsIgnoreCase(success)) {
            return "Category deleted successfully.";
        }

        return success;
    }

    private String errorMessage(String error) {
        if (error == null) {
            return "";
        }

        if ("failed".equalsIgnoreCase(error)) {
            return "Action failed. Please try again.";
        }

        if ("notfound".equalsIgnoreCase(error)) {
            return "Category not found.";
        }

        if ("required".equalsIgnoreCase(error)) {
            return "Please fill all required fields.";
        }

        return error;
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

    List categoryList = new ArrayList();

    Object categoryObj = request.getAttribute("categories");

    if (categoryObj == null) {
        categoryObj = request.getAttribute("categoryList");
    }

    if (categoryObj != null && categoryObj instanceof List) {
        categoryList.addAll((List) categoryObj);
    }

    String keyword = request.getParameter("keyword");
    String statusFilter = request.getParameter("status");

    if (keyword == null) {
        keyword = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");

    if (success == null) {
        success = "";
    }

    if (error == null) {
        error = "";
    }

    int activeCount = 0;
    int inactiveCount = 0;

    for (int i = 0; i < categoryList.size(); i++) {
        Object item = categoryList.get(i);

        String itemStatus = text(getAnyValue(item, new String[]{
                "status", "categoryStatus", "category_status"
        }));

        if (itemStatus.trim().isEmpty()) {
            itemStatus = "ACTIVE";
        }

        if ("ACTIVE".equalsIgnoreCase(itemStatus)) {
            activeCount++;
        } else {
            inactiveCount++;
        }
    }

    request.setAttribute("pageTitle", "Manage Categories");
    request.setAttribute("pageSubtitle", "Add, edit, activate, deactivate, and manage product categories");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Categories - AgriLink LK</title>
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
            background: linear-gradient(135deg, #14532d, #16a34a);
            color: #ffffff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            box-shadow: 0 8px 22px rgba(20, 83, 45, 0.22);
        }

        .top-panel h2 {
            margin: 0;
            font-size: 24px;
        }

        .top-panel p {
            margin: 7px 0 0 0;
            color: #dcfce7;
            font-size: 14px;
        }

        .top-stats {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .top-count {
            background: rgba(255, 255, 255, 0.18);
            padding: 14px 20px;
            border-radius: 13px;
            text-align: center;
            min-width: 120px;
        }

        .top-count strong {
            display: block;
            font-size: 26px;
        }

        .top-count span {
            font-size: 12px;
            color: #dcfce7;
        }

        .alert {
            padding: 14px 16px;
            border-radius: 12px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: bold;
        }

        .alert-success {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .filter-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .filter-form {
            display: grid;
            grid-template-columns: 1fr 180px auto auto;
            gap: 12px;
            align-items: center;
        }

        .form-control {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            box-sizing: border-box;
            background: #ffffff;
        }

        .form-control:focus {
            border-color: #16a34a;
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15);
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
            background: #16a34a;
            color: #ffffff;
        }

        .btn-primary:hover {
            background: #15803d;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
        }

        .btn-info {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-info:hover {
            background: #0369a1;
        }

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
        }

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .btn-danger {
            background: #dc2626;
            color: #ffffff;
        }

        .btn-danger:hover {
            background: #b91c1c;
        }

        .btn-sm {
            padding: 7px 10px;
            font-size: 12px;
        }

        .table-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 22px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 18px;
        }

        .table-header h3 {
            margin: 0;
            font-size: 20px;
            color: #14532d;
        }

        .table-header span {
            color: #6b7280;
            font-size: 13px;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 950px;
        }

        .data-table th {
            background: #ecfdf5;
            color: #14532d;
            padding: 13px;
            text-align: left;
            font-size: 14px;
            border-bottom: 1px solid #bbf7d0;
            white-space: nowrap;
        }

        .data-table td {
            padding: 13px;
            border-bottom: 1px solid #e5e7eb;
            font-size: 14px;
            color: #374151;
            vertical-align: middle;
        }

        .data-table tr:hover {
            background: #f9fafb;
        }

        .category-name {
            font-weight: bold;
            color: #111827;
        }

        .category-sub {
            display: block;
            color: #6b7280;
            font-size: 12px;
            margin-top: 4px;
        }

        .description-text {
            max-width: 420px;
            line-height: 1.5;
            color: #4b5563;
        }

        .badge {
            display: inline-block;
            padding: 5px 10px;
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

        .badge-secondary {
            background: #e5e7eb;
            color: #374151;
        }

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
        }

        .empty-box {
            text-align: center;
            padding: 45px 20px;
            color: #6b7280;
        }

        .empty-box h3 {
            color: #14532d;
            margin-bottom: 8px;
        }

        @media(max-width: 900px) {
            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }

            .filter-form {
                grid-template-columns: 1fr;
            }

            .table-header {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .table-card {
                padding: 15px;
            }

            .top-stats {
                width: 100%;
            }

            .top-count {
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
                <h2>Category Management</h2>
                <p>Manage agriculture product categories used by farmers and marketplace products.</p>
            </div>

            <div class="top-stats">
                <div class="top-count">
                    <strong><%= categoryList.size() %></strong>
                    <span>Total</span>
                </div>

                <div class="top-count">
                    <strong><%= activeCount %></strong>
                    <span>Active</span>
                </div>

                <div class="top-count">
                    <strong><%= inactiveCount %></strong>
                    <span>Inactive</span>
                </div>
            </div>
        </div>

        <% if (!success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <%= text(successMessage(success)) %>
            </div>
        <% } %>

        <% if (!error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <%= text(errorMessage(error)) %>
            </div>
        <% } %>

        <div class="filter-card">
            <form class="filter-form" action="<%= contextPath %>/admin" method="get">
                <input type="hidden" name="action" value="categories">

                <input class="form-control"
                       type="text"
                       name="keyword"
                       value="<%= text(keyword) %>"
                       placeholder="Search category by name, description, or status">

                <select class="form-control" name="status">
                    <option value="">All Status</option>
                    <option value="ACTIVE" <%= selected("ACTIVE", statusFilter) %>>ACTIVE</option>
                    <option value="INACTIVE" <%= selected("INACTIVE", statusFilter) %>>INACTIVE</option>
                </select>

                <button type="submit" class="btn btn-primary">
                    Search
                </button>

                <a href="<%= contextPath %>/admin?action=categories" class="btn btn-light">
                    Reset
                </a>
            </form>
        </div>

        <div class="table-card">

            <div class="table-header">
                <div>
                    <h3>Category List</h3>
                    <span>Showing <%= categoryList.size() %> category records</span>
                </div>

                <a href="<%= contextPath %>/admin?action=addCategory" class="btn btn-primary">
                    Add New Category
                </a>
            </div>

            <% if (categoryList == null || categoryList.isEmpty()) { %>

                <div class="empty-box">
                    <h3>No Categories Found</h3>
                    <p>No category records are available now.</p>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Category</th>
                                <th>Description</th>
                                <th>Products</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                            <%
                                for (int i = 0; i < categoryList.size(); i++) {
                                    Object category = categoryList.get(i);

                                    Object categoryIdObj = getAnyValue(category, new String[]{
                                            "categoryId", "category_id", "id"
                                    });

                                    String categoryId = categoryIdObj == null ? "" : categoryIdObj.toString();

                                    String categoryName = text(getAnyValue(category, new String[]{
                                            "categoryName", "category_name", "name"
                                    }));

                                    if (categoryName.trim().isEmpty()) {
                                        categoryName = "Category";
                                    }

                                    String description = text(getAnyValue(category, new String[]{
                                            "description", "categoryDescription", "category_description"
                                    }));

                                    String productCount = text(getAnyValue(category, new String[]{
                                            "productCount", "product_count"
                                    }));

                                    if (productCount.trim().isEmpty()) {
                                        productCount = "0";
                                    }

                                    String status = text(getAnyValue(category, new String[]{
                                            "status", "categoryStatus", "category_status"
                                    }));

                                    if (status.trim().isEmpty()) {
                                        status = "ACTIVE";
                                    }

                                    String createdAt = text(getAnyValue(category, new String[]{
                                            "createdAt", "created_at", "createdDate", "created_date"
                                    }));
                            %>

                            <tr>
                                <td><%= i + 1 %></td>

                                <td>
                                    <span class="category-name"><%= categoryName %></span>
                                    <span class="category-sub">Category ID: <%= text(categoryId) %></span>
                                </td>

                                <td>
                                    <div class="description-text">
                                        <%= description.trim().isEmpty() ? "-" : description %>
                                    </div>
                                </td>

                                <td><%= productCount %></td>

                                <td>
                                    <span class="badge <%= statusBadgeClass(status) %>">
                                        <%= status %>
                                    </span>
                                </td>

                                <td><%= createdAt.trim().isEmpty() ? "-" : createdAt %></td>

                                <td>
                                    <div class="actions">

                                        <a class="btn btn-warning btn-sm"
                                           href="<%= contextPath %>/admin?action=editCategory&id=<%= text(categoryId) %>&categoryId=<%= text(categoryId) %>">
                                            Edit
                                        </a>

                                        <% if ("ACTIVE".equalsIgnoreCase(status)) { %>
                                            <a class="btn btn-danger btn-sm"
                                               href="<%= contextPath %>/admin?action=deactivateCategory&id=<%= text(categoryId) %>&categoryId=<%= text(categoryId) %>"
                                               onclick="return confirm('Deactivate this category?');">
                                                Deactivate
                                            </a>
                                        <% } else { %>
                                            <a class="btn btn-success btn-sm"
                                               href="<%= contextPath %>/admin?action=activateCategory&id=<%= text(categoryId) %>&categoryId=<%= text(categoryId) %>"
                                               onclick="return confirm('Activate this category?');">
                                                Activate
                                            </a>
                                        <% } %>

                                        <a class="btn btn-danger btn-sm"
                                           href="<%= contextPath %>/admin?action=deleteCategory&id=<%= text(categoryId) %>&categoryId=<%= text(categoryId) %>"
                                           onclick="return confirm('Are you sure you want to delete this category?');">
                                            Delete
                                        </a>

                                    </div>
                                </td>
                            </tr>

                            <% } %>
                        </tbody>
                    </table>
                </div>

            <% } %>

        </div>

    </div>

</div>

</body>
</html>