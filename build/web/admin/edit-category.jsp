<%@page contentType="text/html" pageEncoding="UTF-8"%>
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

    Object categoryObj = request.getAttribute("category");

    if (categoryObj == null) {
        categoryObj = request.getAttribute("selectedCategory");
    }

    if (categoryObj == null) {
        response.sendRedirect(contextPath + "/admin?action=categories&error=notfound");
        return;
    }

    String categoryId = text(getAnyValue(categoryObj, new String[]{
            "categoryId", "category_id", "id"
    }));

    String categoryName = text(getAnyValue(categoryObj, new String[]{
            "categoryName", "category_name", "name"
    }));

    String description = text(getAnyValue(categoryObj, new String[]{
            "description", "categoryDescription", "category_description"
    }));

    String status = text(getAnyValue(categoryObj, new String[]{
            "status", "categoryStatus", "category_status"
    }));

    if (status.trim().isEmpty()) {
        status = "ACTIVE";
    }

    String error = request.getParameter("error");

    if (error == null) {
        error = "";
    }

    request.setAttribute("pageTitle", "Edit Category");
    request.setAttribute("pageSubtitle", "Update product category details");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Category - AgriLink LK</title>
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

        .form-card {
            background: #ffffff;
            border-radius: 15px;
            padding: 24px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
            max-width: 1250px;
        }

        .form-title {
            margin: 0 0 18px 0;
            font-size: 20px;
            color: #14532d;
        }

        .alert {
            padding: 13px 15px;
            border-radius: 10px;
            margin-bottom: 18px;
            font-size: 14px;
            font-weight: bold;
        }

        .alert-error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }

        .form-group {
            margin-bottom: 16px;
        }

        label {
            display: block;
            margin-bottom: 7px;
            color: #374151;
            font-weight: bold;
            font-size: 14px;
        }

        .required {
            color: #dc2626;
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

        textarea.form-control {
            min-height: 120px;
            resize: vertical;
        }

        .form-control:focus {
            border-color: #16a34a;
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15);
        }

        .button-row {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 10px;
        }

        .btn {
            display: inline-block;
            padding: 12px 18px;
            border-radius: 10px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 14px;
            font-weight: bold;
            transition: 0.25s;
            text-align: center;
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

        @media(max-width: 700px) {
            .page-content {
                padding: 15px;
            }

            .form-card {
                padding: 18px;
            }

            .button-row .btn {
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
            <h2>Edit Category</h2>
            <p>Update category name, description and status.</p>
        </div>

        <div class="form-card">

            <h3 class="form-title">Category Details</h3>

            <% if ("required".equalsIgnoreCase(error)) { %>
                <div class="alert alert-error">
                    Please fill category name.
                </div>
            <% } else if ("failed".equalsIgnoreCase(error)) { %>
                <div class="alert alert-error">
                    Failed to update category. Please try again.
                </div>
            <% } %>

            <form action="<%= contextPath %>/admin" method="post" onsubmit="return validateCategoryForm();">
                <input type="hidden" name="action" value="updateCategory">
                <input type="hidden" name="categoryId" value="<%= categoryId %>">
                <input type="hidden" name="id" value="<%= categoryId %>">

                <div class="form-group">
                    <label>Category Name <span class="required">*</span></label>
                    <input class="form-control"
                           type="text"
                           name="categoryName"
                           id="categoryName"
                           value="<%= categoryName %>"
                           placeholder="Enter category name"
                           required>
                </div>

                <div class="form-group">
                    <label>Description</label>
                    <textarea class="form-control"
                              name="description"
                              id="description"
                              placeholder="Enter category description"><%= description %></textarea>
                </div>

                <div class="form-group">
                    <label>Status</label>
                    <select class="form-control" name="status" id="status">
                        <option value="ACTIVE" <%= selected("ACTIVE", status) %>>ACTIVE</option>
                        <option value="INACTIVE" <%= selected("INACTIVE", status) %>>INACTIVE</option>
                    </select>
                </div>

                <div class="button-row">
                    <button type="submit" class="btn btn-primary">
                        Update Category
                    </button>

                    <a href="<%= contextPath %>/admin?action=categories" class="btn btn-light">
                        Cancel
                    </a>
                </div>
            </form>

        </div>

    </div>

</div>

<script>
    function validateCategoryForm() {
        var categoryName = document.getElementById("categoryName").value.trim();

        if (categoryName.length === 0) {
            alert("Please enter category name.");
            return false;
        }

        return true;
    }
</script>

</body>
</html>