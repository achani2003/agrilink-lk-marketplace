<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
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
%>

<%
    String catAdd_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(catAdd_contextPath + "/login");
        return;
    }

    Object catAdd_roleObj = session.getAttribute("role");
    String catAdd_role = catAdd_roleObj == null ? "" : catAdd_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(catAdd_role)) {
        response.sendRedirect(catAdd_contextPath + "/login");
        return;
    }

    String catAdd_error = request.getParameter("error");
    String catAdd_success = request.getParameter("success");

    if (catAdd_error == null) {
        catAdd_error = "";
    }

    if (catAdd_success == null) {
        catAdd_success = "";
    }

    String catAdd_categoryName = request.getParameter("categoryName");
    String catAdd_description = request.getParameter("description");
    String catAdd_status = request.getParameter("status");

    if (catAdd_categoryName == null) {
        catAdd_categoryName = "";
    }

    if (catAdd_description == null) {
        catAdd_description = "";
    }

    if (catAdd_status == null || catAdd_status.trim().isEmpty()) {
        catAdd_status = "ACTIVE";
    }

    request.setAttribute("pageTitle", "Add Category");
    request.setAttribute("pageSubtitle", "Create a new agriculture product category");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Category - AgriLink LK</title>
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

        .top-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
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

        .form-layout {
            display: grid;
            grid-template-columns: 1fr 0.55fr;
            gap: 22px;
        }

        .form-card,
        .help-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.07);
            border: 1px solid #e5e7eb;
        }

        .card-header {
            margin-bottom: 20px;
            padding-bottom: 14px;
            border-bottom: 1px solid #e5e7eb;
        }

        .card-header h3 {
            margin: 0;
            color: #14532d;
            font-size: 20px;
        }

        .card-header p {
            margin: 6px 0 0 0;
            color: #6b7280;
            font-size: 13px;
        }

        .form-group {
            margin-bottom: 18px;
        }

        .form-group label {
            display: block;
            font-size: 14px;
            color: #374151;
            font-weight: bold;
            margin-bottom: 7px;
        }

        .required {
            color: #dc2626;
        }

        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: #ffffff;
            color: #111827;
            box-sizing: border-box;
        }

        .form-group textarea {
            min-height: 130px;
            resize: vertical;
            line-height: 1.6;
        }

        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            border-color: #16a34a;
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15);
        }

        .form-help {
            display: block;
            margin-top: 5px;
            color: #6b7280;
            font-size: 12px;
            line-height: 1.5;
        }

        .btn {
            display: inline-block;
            padding: 11px 16px;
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

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .button-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 8px;
        }

        .help-list {
            margin: 0;
            padding-left: 20px;
            color: #374151;
            font-size: 14px;
            line-height: 1.9;
        }

        .sample-box {
            margin-top: 18px;
            background: #ecfdf5;
            border: 1px solid #bbf7d0;
            border-radius: 12px;
            padding: 15px;
        }

        .sample-box h4 {
            margin: 0 0 10px 0;
            color: #14532d;
            font-size: 16px;
        }

        .sample-tags {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .sample-tag {
            background: #ffffff;
            color: #166534;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            border: 1px solid #86efac;
        }

        @media(max-width: 1000px) {
            .form-layout {
                grid-template-columns: 1fr;
            }

            .top-panel {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media(max-width: 600px) {
            .page-content {
                padding: 15px;
            }

            .form-card,
            .help-card {
                padding: 18px;
            }

            .top-actions,
            .button-row {
                width: 100%;
            }

            .top-actions .btn,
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
            <div>
                <h2>Add New Category</h2>
                <p>Create a new category for agriculture products such as vegetables, fruits, grains, and spices.</p>
            </div>

            <div class="top-actions">
                <a href="<%= catAdd_contextPath %>/admin?action=categories" class="btn btn-light">
                    Back to Categories
                </a>
            </div>
        </div>

        <% if ("required".equalsIgnoreCase(catAdd_error)) { %>
            <div class="alert alert-danger">
                Please enter category name.
            </div>
        <% } else if ("failed".equalsIgnoreCase(catAdd_error)) { %>
            <div class="alert alert-danger">
                Failed to create category. Please try again.
            </div>
        <% } else if (!catAdd_error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <%= text(catAdd_error) %>
            </div>
        <% } %>

        <% if ("created".equalsIgnoreCase(catAdd_success)) { %>
            <div class="alert alert-success">
                Category created successfully.
            </div>
        <% } else if (!catAdd_success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <%= text(catAdd_success) %>
            </div>
        <% } %>

        <div class="form-layout">

            <div class="form-card">
                <div class="card-header">
                    <h3>Category Details</h3>
                    <p>Fill the form below to add a new product category.</p>
                </div>

                <form action="<%= catAdd_contextPath %>/admin"
                      method="post"
                      onsubmit="return validateCategoryForm();">

                    <input type="hidden" name="action" value="insertCategory">

                    <div class="form-group">
                        <label>
                            Category Name <span class="required">*</span>
                        </label>

                        <input type="text"
                               name="categoryName"
                               id="categoryName"
                               value="<%= text(catAdd_categoryName) %>"
                               placeholder="Example: Vegetables"
                               maxlength="100"
                               required>

                        <span class="form-help">
                            Enter a clear category name. Example: Vegetables, Fruits, Rice & Grains.
                        </span>
                    </div>

                    <div class="form-group">
                        <label>Description</label>

                        <textarea name="description"
                                  id="description"
                                  placeholder="Write a short description about this category"><%= text(catAdd_description) %></textarea>

                        <span class="form-help">
                            Description is optional, but useful for admin and marketplace users.
                        </span>
                    </div>

                    <div class="form-group">
                        <label>Status <span class="required">*</span></label>

                        <select name="status" id="status" required>
                            <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(catAdd_status) ? "selected" : "" %>>
                                ACTIVE
                            </option>

                            <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(catAdd_status) ? "selected" : "" %>>
                                INACTIVE
                            </option>
                        </select>

                        <span class="form-help">
                            ACTIVE categories can be used for products.
                        </span>
                    </div>

                    <div class="button-row">
                        <button type="submit" class="btn btn-primary">
                            Save Category
                        </button>

                        <button type="reset" class="btn btn-warning">
                            Clear Form
                        </button>

                        <a href="<%= catAdd_contextPath %>/admin?action=categories" class="btn btn-light">
                            Cancel
                        </a>
                    </div>

                </form>
            </div>

            <div class="help-card">
                <div class="card-header">
                    <h3>Category Guide</h3>
                    <p>Use simple and meaningful names.</p>
                </div>

                <ul class="help-list">
                    <li>Category name is required.</li>
                    <li>Do not add duplicate category names.</li>
                    <li>Use short names that farmers can understand easily.</li>
                    <li>Use ACTIVE status for available categories.</li>
                    <li>Use INACTIVE status to temporarily hide a category.</li>
                </ul>

                <div class="sample-box">
                    <h4>Sample Categories</h4>

                    <div class="sample-tags">
                        <span class="sample-tag">Vegetables</span>
                        <span class="sample-tag">Fruits</span>
                        <span class="sample-tag">Rice & Grains</span>
                        <span class="sample-tag">Spices</span>
                        <span class="sample-tag">Seeds</span>
                        <span class="sample-tag">Fertilizers</span>
                    </div>
                </div>
            </div>

        </div>

    </div>

</div>

<script>
    function validateCategoryForm() {
        var categoryName = document.getElementById("categoryName").value;
        var status = document.getElementById("status").value;

        if (categoryName.trim() === "") {
            alert("Please enter category name.");
            document.getElementById("categoryName").focus();
            return false;
        }

        if (categoryName.trim().length < 2) {
            alert("Category name must contain at least 2 characters.");
            document.getElementById("categoryName").focus();
            return false;
        }

        if (status.trim() === "") {
            alert("Please select category status.");
            document.getElementById("status").focus();
            return false;
        }

        return true;
    }
</script>

</body>
</html>