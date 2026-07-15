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
%>

<%
    String productAdd_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(productAdd_contextPath + "/login");
        return;
    }

    Object productAdd_roleObj = session.getAttribute("role");
    String productAdd_role = productAdd_roleObj == null ? "" : productAdd_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(productAdd_role)) {
        response.sendRedirect(productAdd_contextPath + "/login");
        return;
    }

    Object productAdd_categoriesObj = request.getAttribute("categories");

    if (productAdd_categoriesObj == null) {
        productAdd_categoriesObj = request.getAttribute("categoryList");
    }

    if (productAdd_categoriesObj == null) {
        productAdd_categoriesObj = request.getAttribute("categoriesForDropdown");
    }

    List productAdd_categories = new ArrayList();

    if (productAdd_categoriesObj != null && productAdd_categoriesObj instanceof List) {
        productAdd_categories.addAll((List) productAdd_categoriesObj);
    }

    Object productAdd_farmersObj = request.getAttribute("farmers");

    if (productAdd_farmersObj == null) {
        productAdd_farmersObj = request.getAttribute("farmerList");
    }

    if (productAdd_farmersObj == null) {
        productAdd_farmersObj = request.getAttribute("farmersForDropdown");
    }

    List productAdd_farmers = new ArrayList();

    if (productAdd_farmersObj != null && productAdd_farmersObj instanceof List) {
        productAdd_farmers.addAll((List) productAdd_farmersObj);
    }

    String productAdd_error = request.getParameter("error");
    String productAdd_success = request.getParameter("success");

    if (productAdd_error == null) {
        productAdd_error = "";
    }

    if (productAdd_success == null) {
        productAdd_success = "";
    }

    String productName = request.getParameter("productName");
    String categoryId = request.getParameter("categoryId");
    String farmerId = request.getParameter("farmerId");
    String price = request.getParameter("price");
    String quantity = request.getParameter("quantity");
    String unit = request.getParameter("unit");
    String district = request.getParameter("district");
    String description = request.getParameter("description");
    String status = request.getParameter("status");

    if (productName == null) {
        productName = "";
    }

    if (categoryId == null) {
        categoryId = "";
    }

    if (farmerId == null) {
        farmerId = "";
    }

    if (price == null) {
        price = "";
    }

    if (quantity == null) {
        quantity = "";
    }

    if (unit == null || unit.trim().isEmpty()) {
        unit = "KG";
    }

    if (district == null) {
        district = "";
    }

    if (description == null) {
        description = "";
    }

    if (status == null || status.trim().isEmpty()) {
        status = "ACTIVE";
    }

    request.setAttribute("pageTitle", "Add Product");
    request.setAttribute("pageSubtitle", "Create a new agriculture product for the marketplace");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Product - AgriLink LK</title>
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

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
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

        .image-help-box {
            margin-top: 10px;
            background: #ecfdf5;
            border: 1px solid #bbf7d0;
            color: #166534;
            padding: 10px 12px;
            border-radius: 10px;
            font-size: 13px;
            line-height: 1.6;
        }

        .selected-files {
            margin-top: 10px;
            padding: 10px 12px;
            background: #f9fafb;
            border: 1px dashed #d1d5db;
            border-radius: 10px;
            color: #374151;
            font-size: 13px;
            display: none;
        }

        .selected-files ul {
            margin: 8px 0 0 0;
            padding-left: 18px;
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

        .btn-warning {
            background: #f59e0b;
            color: #ffffff;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .btn-light {
            background: #f3f4f6;
            color: #374151;
        }

        .btn-light:hover {
            background: #e5e7eb;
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

        @media(max-width: 700px) {
            .page-content {
                padding: 15px;
            }

            .form-row {
                grid-template-columns: 1fr;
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
                <h2>Add New Product</h2>
                <p>Create a new marketplace product with category, farmer, price, quantity, unit, and multiple images.</p>
            </div>

            <div class="top-actions">
                <a href="<%= productAdd_contextPath %>/admin?action=products" class="btn btn-light">
                    Back to Products
                </a>
            </div>
        </div>

        <% if ("required".equalsIgnoreCase(productAdd_error)) { %>
            <div class="alert alert-danger">
                Please fill all required fields.
            </div>
        <% } else if ("failed".equalsIgnoreCase(productAdd_error)) { %>
            <div class="alert alert-danger">
                Failed to create product. Please check your database fields and try again.
            </div>
        <% } else if (!productAdd_error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <%= text(productAdd_error) %>
            </div>
        <% } %>

        <% if ("created".equalsIgnoreCase(productAdd_success)) { %>
            <div class="alert alert-success">
                Product created successfully.
            </div>
        <% } else if (!productAdd_success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <%= text(productAdd_success) %>
            </div>
        <% } %>

        <div class="form-layout">

            <div class="form-card">
                <div class="card-header">
                    <h3>Product Details</h3>
                    <p>Fill the form below to add a new agriculture product.</p>
                </div>

                <form action="<%= productAdd_contextPath %>/admin"
                      method="post"
                      enctype="multipart/form-data"
                      onsubmit="return validateProductAddForm();">

                    <input type="hidden" name="action" value="insertProduct">
                    <input type="hidden" name="productCode" value="">

                    <div class="form-row">
                        <div class="form-group">
                            <label>Product Name <span class="required">*</span></label>

                            <input type="text"
                                   name="productName"
                                   id="productName"
                                   value="<%= text(productName) %>"
                                   placeholder="Example: Fresh Tomato"
                                   maxlength="120"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>Category <span class="required">*</span></label>

                            <select name="categoryId" id="categoryId" required>
                                <option value="">Select Category</option>

                                <%
                                    for (int i = 0; i < productAdd_categories.size(); i++) {
                                        Object category = productAdd_categories.get(i);

                                        String catId = text(getAnyValue(category, new String[]{
                                                "categoryId", "category_id", "id"
                                        }));

                                        String catName = text(getAnyValue(category, new String[]{
                                                "categoryName", "category_name", "name"
                                        }));

                                        if (!catId.trim().isEmpty()) {
                                %>

                                    <option value="<%= catId %>" <%= selected(catId, categoryId) %>>
                                        <%= catName.trim().isEmpty() ? ("Category " + catId) : catName %>
                                    </option>

                                <%
                                        }
                                    }
                                %>
                            </select>

                            <span class="form-help">
                                Select the correct product category.
                            </span>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Farmer <span class="required">*</span></label>

                        <select name="farmerId" id="farmerId" required>
                            <option value="">Select Farmer</option>

                            <%
                                for (int i = 0; i < productAdd_farmers.size(); i++) {
                                    Object farmer = productAdd_farmers.get(i);

                                    String fId = text(getAnyValue(farmer, new String[]{
                                            "farmerId", "farmer_id", "id"
                                    }));

                                    String farmerName = text(getAnyValue(farmer, new String[]{
                                            "farmerName", "farmer_name", "fullName", "full_name", "name"
                                    }));

                                    String farmName = text(getAnyValue(farmer, new String[]{
                                            "farmName", "farm_name"
                                    }));

                                    if (!fId.trim().isEmpty()) {
                            %>

                                <option value="<%= fId %>" <%= selected(fId, farmerId) %>>
                                    <%= farmerName.trim().isEmpty() ? ("Farmer " + fId) : farmerName %>
                                    <%= farmName.trim().isEmpty() ? "" : (" - " + farmName) %>
                                </option>

                            <%
                                    }
                                }
                            %>
                        </select>

                        <span class="form-help">
                            Select the farmer who owns this product.
                        </span>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label>Price <span class="required">*</span></label>

                            <input type="number"
                                   name="price"
                                   id="price"
                                   value="<%= text(price) %>"
                                   placeholder="Example: 250.00"
                                   min="0"
                                   step="0.01"
                                   required>

                            <span class="form-help">
                                Product selling price in Sri Lankan Rupees.
                            </span>
                        </div>

                        <div class="form-group">
                            <label>Quantity <span class="required">*</span></label>

                            <input type="number"
                                   name="quantity"
                                   id="quantity"
                                   value="<%= text(quantity) %>"
                                   placeholder="Example: 50"
                                   min="0"
                                   step="0.01"
                                   required>

                            <span class="form-help">
                                Available product quantity.
                            </span>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label>Unit <span class="required">*</span></label>

                            <select name="unit" id="unit" required>
                                <option value="KG" <%= selected("KG", unit) %>>KG</option>
                                <option value="GRAM" <%= selected("GRAM", unit) %>>GRAM</option>
                                <option value="BUNCH" <%= selected("BUNCH", unit) %>>BUNCH</option>
                                <option value="PACKET" <%= selected("PACKET", unit) %>>PACKET</option>
                                <option value="BOX" <%= selected("BOX", unit) %>>BOX</option>
                                <option value="PIECE" <%= selected("PIECE", unit) %>>PIECE</option>
                            </select>

                            <span class="form-help">
                                Matches your products.unit_type enum.
                            </span>
                        </div>

                        <div class="form-group">
                            <label>District / Location</label>

                            <input type="text"
                                   name="district"
                                   id="district"
                                   value="<%= text(district) %>"
                                   placeholder="Example: Badulla">

                            <span class="form-help">
                                This is used only for admin form/search. Product table does not store district directly.
                            </span>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Product Images</label>

                        <input type="file"
                               name="productImages"
                               id="productImages"
                               accept="image/*"
                               multiple
                               onchange="showSelectedImages();">

                        <div class="image-help-box">
                            You can select multiple images. First selected image will be saved as main image.
                            To select many images, hold Ctrl and click images.
                        </div>

                        <div id="selectedFiles" class="selected-files"></div>
                    </div>

                    <div class="form-group">
                        <label>Description</label>

                        <textarea name="description"
                                  id="description"
                                  placeholder="Write a short product description"><%= text(description) %></textarea>
                    </div>

                    <div class="form-group">
                        <label>Status <span class="required">*</span></label>

                        <select name="status" id="status" required>
                            <option value="ACTIVE" <%= selected("ACTIVE", status) %>>ACTIVE</option>
                            <option value="PENDING" <%= selected("PENDING", status) %>>PENDING</option>
                            <option value="OUT_OF_STOCK" <%= selected("OUT_OF_STOCK", status) %>>OUT_OF_STOCK</option>
                            <option value="BLOCKED" <%= selected("BLOCKED", status) %>>BLOCKED</option>
                        </select>

                        <span class="form-help">
                            These values match your products.status enum.
                        </span>
                    </div>

                    <div class="button-row">
                        <button type="submit" class="btn btn-primary">
                            Save Product
                        </button>

                        <button type="reset" class="btn btn-warning" onclick="clearSelectedImages();">
                            Clear Form
                        </button>

                        <a href="<%= productAdd_contextPath %>/admin?action=products" class="btn btn-light">
                            Cancel
                        </a>
                    </div>

                </form>
            </div>

            <div class="help-card">
                <div class="card-header">
                    <h3>Product Guide</h3>
                    <p>Use correct details for better marketplace results.</p>
                </div>

                <ul class="help-list">
                    <li>Product name, category, farmer, price, quantity, unit, and status are required.</li>
                    <li>Use clear product names like Fresh Tomato, Red Onion, Carrot.</li>
                    <li>Price should be added in Sri Lankan Rupees.</li>
                    <li>Quantity should match the selected unit.</li>
                    <li>You can upload multiple product images.</li>
                    <li>The first selected image will be saved as main image.</li>
                    <li>Use PENDING when the product needs approval.</li>
                    <li>Use BLOCKED to hide a product from the marketplace.</li>
                </ul>

                <div class="sample-box">
                    <h4>Sample Products</h4>

                    <div class="sample-tags">
                        <span class="sample-tag">Fresh Tomato</span>
                        <span class="sample-tag">Red Onion</span>
                        <span class="sample-tag">Carrot</span>
                        <span class="sample-tag">Banana</span>
                        <span class="sample-tag">Green Chili</span>
                        <span class="sample-tag">Rice</span>
                    </div>
                </div>
            </div>

        </div>

    </div>

</div>

<script>
    function validateProductAddForm() {
        var productName = document.getElementById("productName").value;
        var categoryId = document.getElementById("categoryId").value;
        var farmerId = document.getElementById("farmerId").value;
        var price = document.getElementById("price").value;
        var quantity = document.getElementById("quantity").value;
        var unit = document.getElementById("unit").value;
        var status = document.getElementById("status").value;

        if (productName.trim() === "") {
            alert("Please enter product name.");
            document.getElementById("productName").focus();
            return false;
        }

        if (productName.trim().length < 2) {
            alert("Product name must contain at least 2 characters.");
            document.getElementById("productName").focus();
            return false;
        }

        if (categoryId.trim() === "") {
            alert("Please select category.");
            document.getElementById("categoryId").focus();
            return false;
        }

        if (farmerId.trim() === "") {
            alert("Please select farmer.");
            document.getElementById("farmerId").focus();
            return false;
        }

        if (price.trim() === "" || parseFloat(price) <= 0) {
            alert("Please enter valid product price.");
            document.getElementById("price").focus();
            return false;
        }

        if (quantity.trim() === "" || parseFloat(quantity) < 0) {
            alert("Please enter valid quantity.");
            document.getElementById("quantity").focus();
            return false;
        }

        if (unit.trim() === "") {
            alert("Please select unit.");
            document.getElementById("unit").focus();
            return false;
        }

        if (status.trim() === "") {
            alert("Please select status.");
            document.getElementById("status").focus();
            return false;
        }

        return true;
    }

    function showSelectedImages() {
        var input = document.getElementById("productImages");
        var selectedFiles = document.getElementById("selectedFiles");

        if (!input || !selectedFiles) {
            return;
        }

        if (!input.files || input.files.length === 0) {
            selectedFiles.style.display = "none";
            selectedFiles.innerHTML = "";
            return;
        }

        var html = "<strong>" + input.files.length + " image(s) selected:</strong>";
        html += "<ul>";

        for (var i = 0; i < input.files.length; i++) {
            html += "<li>";

            if (i === 0) {
                html += input.files[i].name + " - Main Image";
            } else {
                html += input.files[i].name;
            }

            html += "</li>";
        }

        html += "</ul>";

        selectedFiles.innerHTML = html;
        selectedFiles.style.display = "block";
    }

    function clearSelectedImages() {
        setTimeout(function () {
            var selectedFiles = document.getElementById("selectedFiles");

            if (selectedFiles) {
                selectedFiles.style.display = "none";
                selectedFiles.innerHTML = "";
            }
        }, 50);
    }
</script>

</body>
</html>