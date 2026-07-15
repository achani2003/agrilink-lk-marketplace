<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.lang.reflect.Method"%>
<%@page import="java.net.URLEncoder"%>

<%!
    private Object getObjValue(Object obj, String key) {
        if (obj == null || key == null || key.trim().isEmpty()) {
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

    private String rawText(Object value) {
        if (value == null) {
            return "";
        }

        return value.toString();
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

    private String urlEncode(Object value) {
        if (value == null) {
            return "";
        }

        try {
            return URLEncoder.encode(value.toString(), "UTF-8");
        } catch (Exception e) {
            return "";
        }
    }

    private String productImageUrl(String contextPath, String imagePath) {
        if (imagePath == null || imagePath.trim().isEmpty()) {
            return "";
        }

        String path = imagePath.trim();

        if (path.startsWith("http://") || path.startsWith("https://")) {
            return path;
        }

        /*
            Image display fix:
            Use ProductImageServlet instead of direct file path.
            Correct format:
            /product-image?path=uploads/products/example.jpg
        */
        return contextPath + "/product-image?path=" + urlEncode(path);
    }

    private String selected(String currentValue, String optionValue) {
        if (currentValue == null || optionValue == null) {
            return "";
        }

        if (currentValue.equalsIgnoreCase(optionValue)) {
            return "selected";
        }

        return "";
    }

    private String statusBadgeClass(String status) {
        if (status == null) {
            return "badge-secondary";
        }

        String s = status.trim().toUpperCase();

        if ("ACTIVE".equals(s) || "APPROVED".equals(s) || "VERIFIED".equals(s)) {
            return "badge-success";
        }

        if ("PENDING".equals(s) || "WAITING".equals(s)) {
            return "badge-warning";
        }

        if ("REJECTED".equals(s) || "INACTIVE".equals(s) || "BLOCKED".equals(s) || "OUT_OF_STOCK".equals(s)) {
            return "badge-danger";
        }

        return "badge-secondary";
    }
%>

<%
    String editProduct_contextPath = request.getContextPath();

    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(editProduct_contextPath + "/login");
        return;
    }

    Object editProduct_roleObj = session.getAttribute("role");
    String editProduct_role = editProduct_roleObj == null ? "" : editProduct_roleObj.toString();

    if (!"ADMIN".equalsIgnoreCase(editProduct_role)
            && !"AGRI_OFFICER".equalsIgnoreCase(editProduct_role)) {
        response.sendRedirect(editProduct_contextPath + "/login");
        return;
    }

    /*
        Correct URL:
        /admin?action=editProduct&productId=1

        AdminServlet should send:
        request.setAttribute("product", product);
        request.setAttribute("categories", categories);
        request.setAttribute("farmers", farmers);
    */

    Object productObj = request.getAttribute("product");

    if (productObj == null) {
        productObj = request.getAttribute("selectedProduct");
    }

    if (productObj == null) {
        productObj = request.getAttribute("productObj");
    }

    if (productObj == null) {
        response.sendRedirect(editProduct_contextPath + "/admin?action=products&error=notfound");
        return;
    }

    Object categoriesObj = request.getAttribute("categories");

    if (categoriesObj == null) {
        categoriesObj = request.getAttribute("categoryList");
    }

    if (categoriesObj == null) {
        categoriesObj = request.getAttribute("categoriesForDropdown");
    }

    List categories = new ArrayList();

    if (categoriesObj != null && categoriesObj instanceof List) {
        categories = (List) categoriesObj;
    }

    Object farmersObj = request.getAttribute("farmers");

    if (farmersObj == null) {
        farmersObj = request.getAttribute("farmerList");
    }

    List farmers = new ArrayList();

    if (farmersObj != null && farmersObj instanceof List) {
        farmers = (List) farmersObj;
    }

    Object productIdObj = getAnyValue(productObj, new String[]{
            "productId", "product_id", "id"
    });

    String productId = productIdObj == null ? "" : productIdObj.toString();

    String productName = text(getAnyValue(productObj, new String[]{
            "productName", "product_name", "name"
    }));

    String productCode = text(getAnyValue(productObj, new String[]{
            "productCode", "product_code", "code"
    }));

    Object categoryIdObj = getAnyValue(productObj, new String[]{
            "categoryId", "category_id"
    });

    String categoryId = categoryIdObj == null ? "" : categoryIdObj.toString();

    Object farmerIdObj = getAnyValue(productObj, new String[]{
            "farmerId", "farmer_id"
    });

    String farmerId = farmerIdObj == null ? "" : farmerIdObj.toString();

    String price = text(getAnyValue(productObj, new String[]{
            "price", "unitPrice", "unit_price", "sellingPrice", "selling_price"
    }));

    String quantity = text(getAnyValue(productObj, new String[]{
            "quantity", "stock", "stockQuantity", "stock_quantity", "availableStock", "available_stock"
    }));

    String unit = text(getAnyValue(productObj, new String[]{
            "unit", "unitType", "unit_type", "measurementUnit", "measurement_unit"
    }));

    if (unit.trim().isEmpty()) {
        unit = "kg";
    }

    String district = text(getAnyValue(productObj, new String[]{
            "district", "city", "location"
    }));

    String description = text(getAnyValue(productObj, new String[]{
            "description", "productDescription", "product_description"
    }));

    String imagePathRaw = rawText(getAnyValue(productObj, new String[]{
            "primary_image_path", "imagePath", "image_path", "imageUrl", "image_url",
            "mainImage", "main_image", "productImage", "product_image"
    }));

    String imagePath = text(imagePathRaw);
    String imageSrc = productImageUrl(editProduct_contextPath, imagePathRaw);

    String status = text(getAnyValue(productObj, new String[]{
            "status", "productStatus", "product_status"
    }));

    if (status.trim().isEmpty()) {
        status = "ACTIVE";
    }

    String error = request.getParameter("error");
    String success = request.getParameter("success");

    if (error == null) {
        error = "";
    }

    if (success == null) {
        success = "";
    }

    request.setAttribute("pageTitle", "Edit Product");
    request.setAttribute("pageSubtitle", "Update product details, price, stock, status, and image");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Product - AgriLink LK</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background:
                radial-gradient(circle at top left, rgba(245, 158, 11, 0.13), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34, 197, 94, 0.10), transparent 26%),
                #f5f7fb;
            color: #111827;
        }

        .edit-product-content {
            padding: 24px;
        }

        .edit-hero {
            background:
                radial-gradient(circle at 92% 12%, rgba(255, 255, 255, 0.18), transparent 18%),
                linear-gradient(135deg, rgba(6, 78, 59, 0.98), rgba(245, 158, 11, 0.92));
            color: #ffffff;
            border-radius: 26px;
            padding: 28px;
            margin-bottom: 20px;
            box-shadow: 0 18px 38px rgba(245, 158, 11, 0.20);
            position: relative;
            overflow: hidden;
        }

        .edit-hero::after {
            content: "";
            position: absolute;
            right: -85px;
            top: -85px;
            width: 230px;
            height: 230px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.13);
        }

        .edit-hero-inner {
            position: relative;
            z-index: 2;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            flex-wrap: wrap;
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.20);
            font-size: 12px;
            font-weight: 900;
            margin-bottom: 11px;
        }

        .edit-hero h2 {
            margin: 0;
            font-size: 32px;
            letter-spacing: -0.7px;
            font-weight: 950;
        }

        .edit-hero p {
            margin: 8px 0 0;
            color: #fef3c7;
            font-size: 14px;
            line-height: 1.55;
            max-width: 760px;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
            padding: 11px 15px;
            border-radius: 14px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            font-size: 12px;
            font-weight: 950;
            transition: 0.22s ease;
            text-align: center;
            white-space: nowrap;
            line-height: 1.2;
        }

        .btn:hover {
            transform: translateY(-1px);
        }

        .btn-primary {
            background: #f59e0b;
            color: #ffffff;
            box-shadow: 0 8px 18px rgba(245, 158, 11, 0.18);
        }

        .btn-primary:hover {
            background: #d97706;
        }

        .btn-success {
            background: #16a34a;
            color: #ffffff;
        }

        .btn-success:hover {
            background: #15803d;
        }

        .btn-danger {
            background: #dc2626;
            color: #ffffff;
        }

        .btn-danger:hover {
            background: #b91c1c;
        }

        .btn-light {
            background: rgba(255, 255, 255, 0.95);
            color: #374151;
            border: 1px solid #e5e7eb;
        }

        .btn-light:hover {
            background: #f3f4f6;
        }

        .alert {
            display: grid;
            grid-template-columns: 38px 1fr;
            gap: 12px;
            align-items: center;
            padding: 14px;
            border-radius: 18px;
            margin-bottom: 16px;
            font-size: 13px;
            font-weight: 850;
            line-height: 1.5;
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

        .alert-icon {
            width: 38px;
            height: 38px;
            border-radius: 14px;
            background: rgba(255, 255, 255, 0.65);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
        }

        .form-layout {
            display: grid;
            grid-template-columns: minmax(0, 1fr) 390px;
            gap: 20px;
            align-items: start;
        }

        .form-card,
        .info-card {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid #e5e7eb;
            border-radius: 24px;
            padding: 22px;
            box-shadow: 0 14px 30px rgba(15, 23, 42, 0.065);
        }

        .card-header {
            margin-bottom: 18px;
            padding-bottom: 14px;
            border-bottom: 1px solid #e5e7eb;
        }

        .card-header h3 {
            margin: 0;
            color: #111827;
            font-size: 20px;
            letter-spacing: -0.35px;
        }

        .card-header p {
            margin: 6px 0 0;
            color: #6b7280;
            font-size: 12px;
            font-weight: 700;
            line-height: 1.5;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
        }

        .form-group {
            margin-bottom: 16px;
        }

        .form-group label {
            display: block;
            font-size: 12px;
            color: #374151;
            font-weight: 900;
            margin-bottom: 7px;
        }

        .required {
            color: #dc2626;
        }

        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 12px 13px;
            border: 1px solid #d1d5db;
            border-radius: 14px;
            font-size: 13px;
            outline: none;
            background: #ffffff;
            color: #111827;
        }

        .form-group textarea {
            min-height: 125px;
            resize: vertical;
            line-height: 1.6;
        }

        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            border-color: #f59e0b;
            box-shadow: 0 0 0 4px rgba(245, 158, 11, 0.12);
        }

        .form-help {
            display: block;
            margin-top: 6px;
            color: #6b7280;
            font-size: 11px;
            line-height: 1.5;
            font-weight: 700;
        }

        .button-row {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 8px;
            padding-top: 16px;
            border-top: 1px solid #e5e7eb;
        }

        .product-preview {
            width: 100%;
            min-height: 250px;
            border-radius: 22px;
            border: 1px solid #e5e7eb;
            background: #f9fafb;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-bottom: 18px;
            position: relative;
        }

        .product-preview img {
            width: 100%;
            height: 270px;
            object-fit: cover;
            display: block;
        }

        .image-placeholder {
            width: 100%;
            min-height: 250px;
            color: #92400e;
            font-weight: 950;
            text-align: center;
            padding: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-direction: column;
            background: #fffbeb;
        }

        .image-placeholder span {
            font-size: 38px;
            margin-bottom: 10px;
        }

        .image-error {
            display: none;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 5px 9px;
            border-radius: 999px;
            font-size: 10px;
            font-weight: 950;
            white-space: nowrap;
            text-transform: uppercase;
            letter-spacing: 0.25px;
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

        .info-list {
            display: grid;
            gap: 12px;
        }

        .info-item {
            padding: 14px;
            background: #f9fafb;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
        }

        .info-item strong {
            display: block;
            color: #6b7280;
            font-size: 11px;
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: 0.35px;
        }

        .info-item span {
            color: #111827;
            font-size: 14px;
            font-weight: 950;
            word-break: break-word;
        }

        .warning-box {
            margin-top: 18px;
            background: #fffbeb;
            border: 1px solid #fde68a;
            border-radius: 16px;
            padding: 15px;
            color: #92400e;
            font-size: 12px;
            line-height: 1.7;
            font-weight: 750;
        }

        @media(max-width: 1100px) {
            .form-layout {
                grid-template-columns: 1fr;
            }
        }

        @media(max-width: 768px) {
            .edit-product-content {
                padding: 16px;
            }

            .edit-hero {
                padding: 22px;
                border-radius: 22px;
            }

            .edit-hero h2 {
                font-size: 25px;
            }

            .edit-hero p {
                font-size: 13px;
            }

            .form-row {
                grid-template-columns: 1fr;
            }

            .form-card,
            .info-card {
                padding: 18px;
                border-radius: 20px;
            }

            .button-row .btn,
            .edit-hero .btn {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/includes/admin-sidebar.jsp" />

<div class="main admin-main-content">

    <jsp:include page="/includes/admin-header.jsp" />

    <div class="edit-product-content">

        <section class="edit-hero">
            <div class="edit-hero-inner">
                <div>
                    <div class="hero-badge">✏️ Product Update</div>
                    <h2>Edit Product</h2>
                    <p>
                        Update product name, category, farmer, price, stock, unit, location,
                        image, description, and marketplace status.
                    </p>
                </div>

                <a href="<%= editProduct_contextPath %>/admin?action=products" class="btn btn-light">
                    ← Back to Products
                </a>
            </div>
        </section>

        <% if (!success.trim().isEmpty()) { %>
            <div class="alert alert-success">
                <div class="alert-icon">✅</div>
                <div><%= text(success) %></div>
            </div>
        <% } %>

        <% if (!error.trim().isEmpty()) { %>
            <div class="alert alert-danger">
                <div class="alert-icon">⚠️</div>
                <div><%= text(error) %></div>
            </div>
        <% } %>

        <div class="form-layout">

            <div class="form-card">
                <div class="card-header">
                    <h3>Update Product Details</h3>
                    <p>Edit the selected product information and save changes.</p>
                </div>

                <form action="<%= editProduct_contextPath %>/admin"
                      method="post"
                      enctype="multipart/form-data"
                      onsubmit="return validateEditProductForm();">

                    <input type="hidden" name="action" value="updateProduct">
                    <input type="hidden" name="productId" value="<%= text(productId) %>">
                    <input type="hidden" name="id" value="<%= text(productId) %>">
                    <input type="hidden" name="currentImage" value="<%= imagePath %>">
                    <input type="hidden" name="imagePath" value="<%= imagePath %>">

                    <div class="form-row">
                        <div class="form-group">
                            <label>Product ID</label>
                            <input type="text" value="<%= text(productId) %>" readonly>
                            <span class="form-help">Product ID cannot be changed.</span>
                        </div>

                        <div class="form-group">
                            <label>Product Code</label>
                            <input type="text"
                                   name="productCode"
                                   value="<%= text(productCode) %>"
                                   placeholder="Example: PRD001">
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label>Product Name <span class="required">*</span></label>
                            <input type="text"
                                   name="productName"
                                   id="productName"
                                   value="<%= productName %>"
                                   placeholder="Example: Fresh Tomato"
                                   maxlength="150"
                                   required>
                        </div>

                        <div class="form-group">
                            <label>Category <span class="required">*</span></label>
                            <select name="categoryId" id="categoryId" required>
                                <option value="">Select Category</option>

                                <%
                                    for (int i = 0; i < categories.size(); i++) {
                                        Object category = categories.get(i);

                                        Object categoryIdOptionObj = getAnyValue(category, new String[]{
                                                "categoryId", "category_id", "id"
                                        });

                                        String categoryIdOption = categoryIdOptionObj == null ? "" : categoryIdOptionObj.toString();

                                        String categoryName = text(getAnyValue(category, new String[]{
                                                "categoryName", "category_name", "name"
                                        }));

                                        if (categoryName.trim().isEmpty()) {
                                            categoryName = "Category";
                                        }
                                %>

                                    <option value="<%= text(categoryIdOption) %>"
                                            <%= categoryIdOption.equals(categoryId) ? "selected" : "" %>>
                                        <%= categoryName %>
                                    </option>

                                <% } %>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Farmer <span class="required">*</span></label>
                        <select name="farmerId" id="farmerId" required>
                            <option value="">Select Farmer</option>

                            <%
                                for (int i = 0; i < farmers.size(); i++) {
                                    Object farmer = farmers.get(i);

                                    Object farmerIdOptionObj = getAnyValue(farmer, new String[]{
                                            "farmerId", "farmer_id", "id", "userId", "user_id"
                                    });

                                    String farmerIdOption = farmerIdOptionObj == null ? "" : farmerIdOptionObj.toString();

                                    String farmerName = text(getAnyValue(farmer, new String[]{
                                            "farmerName", "farmer_name", "fullName", "full_name", "name"
                                    }));

                                    if (farmerName.trim().isEmpty()) {
                                        farmerName = "Farmer";
                                    }
                            %>

                                <option value="<%= text(farmerIdOption) %>"
                                        <%= farmerIdOption.equals(farmerId) ? "selected" : "" %>>
                                    <%= farmerName %>
                                </option>

                            <% } %>
                        </select>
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
                        </div>

                        <div class="form-group">
                            <label>Quantity <span class="required">*</span></label>
                            <input type="number"
                                   name="quantity"
                                   id="quantity"
                                   value="<%= text(quantity) %>"
                                   placeholder="Example: 50"
                                   min="0"
                                   step="1"
                                   required>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label>Unit <span class="required">*</span></label>
                            <select name="unit" id="unit" required>
                                <option value="kg" <%= selected(unit, "kg") %>>kg</option>
                                <option value="g" <%= selected(unit, "g") %>>g</option>
                                <option value="bundle" <%= selected(unit, "bundle") %>>bundle</option>
                                <option value="piece" <%= selected(unit, "piece") %>>piece</option>
                                <option value="bag" <%= selected(unit, "bag") %>>bag</option>
                                <option value="box" <%= selected(unit, "box") %>>box</option>
                                <option value="liter" <%= selected(unit, "liter") %>>liter</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label>District / Location</label>
                            <input type="text"
                                   name="district"
                                   id="district"
                                   value="<%= district %>"
                                   placeholder="Example: Badulla">
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Change Product Image</label>
                        <input type="file"
                               name="productImage"
                               id="productImage"
                               accept="image/*"
                               onchange="previewSelectedImage(this);">

                        <span class="form-help">
                            Leave empty if you do not want to change the current image.
                        </span>
                    </div>

                    <div class="form-group">
                        <label>Description</label>
                        <textarea name="description"
                                  id="description"
                                  placeholder="Write short product description"><%= description %></textarea>
                    </div>

                    <div class="form-group">
                        <label>Status <span class="required">*</span></label>
                        <select name="status" id="status" required>
                            <option value="ACTIVE" <%= selected(status, "ACTIVE") %>>ACTIVE</option>
                            <option value="APPROVED" <%= selected(status, "APPROVED") %>>APPROVED</option>
                            <option value="PENDING" <%= selected(status, "PENDING") %>>PENDING</option>
                            <option value="REJECTED" <%= selected(status, "REJECTED") %>>REJECTED</option>
                            <option value="INACTIVE" <%= selected(status, "INACTIVE") %>>INACTIVE</option>
                            <option value="BLOCKED" <%= selected(status, "BLOCKED") %>>BLOCKED</option>
                            <option value="OUT_OF_STOCK" <%= selected(status, "OUT_OF_STOCK") %>>OUT_OF_STOCK</option>
                        </select>
                    </div>

                    <div class="button-row">
                        <button type="submit" class="btn btn-primary">
                            💾 Update Product
                        </button>

                        <a href="<%= editProduct_contextPath %>/admin?action=products" class="btn btn-light">
                            Cancel
                        </a>

                        <a href="<%= editProduct_contextPath %>/admin?action=deleteProduct&id=<%= text(productId) %>&amp;productId=<%= text(productId) %>"
                           class="btn btn-danger"
                           onclick="return confirm('Are you sure you want to delete this product?');">
                            🗑️ Delete Product
                        </a>
                    </div>

                </form>
            </div>

            <div class="info-card">
                <div class="card-header">
                    <h3>Current Product</h3>
                    <p>Selected product preview and important details.</p>
                </div>

                <div class="product-preview" id="previewBox">
                    <% if (!imageSrc.trim().isEmpty()) { %>
                        <img id="productPreviewImage"
                             src="<%= text(imageSrc) %>"
                             alt="Product Image"
                             onerror="showImageError();">

                        <div class="image-placeholder image-error" id="imageErrorBox">
                            <span>🖼️</span>
                            Image not found<br>
                            Check ProductImageServlet and image path.
                        </div>
                    <% } else { %>
                        <div class="image-placeholder" id="imageErrorBox">
                            <span>🖼️</span>
                            No Product Image
                        </div>
                    <% } %>
                </div>

                <div class="info-list">
                    <div class="info-item">
                        <strong>Product ID</strong>
                        <span><%= text(productId) %></span>
                    </div>

                    <div class="info-item">
                        <strong>Product Name</strong>
                        <span><%= productName.trim().isEmpty() ? "-" : productName %></span>
                    </div>

                    <div class="info-item">
                        <strong>Current Status</strong>
                        <span>
                            <span class="badge <%= statusBadgeClass(status) %>">
                                <%= text(status) %>
                            </span>
                        </span>
                    </div>

                    <div class="info-item">
                        <strong>Current Price</strong>
                        <span>Rs. <%= text(price) %></span>
                    </div>

                    <div class="info-item">
                        <strong>Current Stock</strong>
                        <span><%= text(quantity) %> <%= text(unit) %></span>
                    </div>

                    <div class="info-item">
                        <strong>Image Path</strong>
                        <span><%= imagePath.trim().isEmpty() ? "-" : imagePath %></span>
                    </div>
                </div>

                <div class="warning-box">
                    <strong>Note:</strong>
                    Updating product price, quantity, image, or status directly affects marketplace visibility and buyer ordering.
                </div>
            </div>

        </div>

    </div>

</div>

<script>
    function showImageError() {
        var img = document.getElementById("productPreviewImage");
        var errorBox = document.getElementById("imageErrorBox");

        if (img) {
            img.style.display = "none";
        }

        if (errorBox) {
            errorBox.style.display = "flex";
        }
    }

    function previewSelectedImage(input) {
        if (!input || !input.files || !input.files[0]) {
            return;
        }

        var file = input.files[0];

        if (!file.type.match("image.*")) {
            alert("Please select a valid image file.");
            input.value = "";
            return;
        }

        var reader = new FileReader();

        reader.onload = function(e) {
            var previewBox = document.getElementById("previewBox");
            var img = document.getElementById("productPreviewImage");
            var errorBox = document.getElementById("imageErrorBox");

            if (!img) {
                img = document.createElement("img");
                img.id = "productPreviewImage";
                img.alt = "Product Image";
                previewBox.innerHTML = "";
                previewBox.appendChild(img);
            }

            if (errorBox) {
                errorBox.style.display = "none";
            }

            img.style.display = "block";
            img.src = e.target.result;
        };

        reader.readAsDataURL(file);
    }

    function validateEditProductForm() {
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
            alert("Please enter valid price.");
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

        return confirm("Update this product?");
    }
</script>

</body>
</html>