package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.PrintWriter;
import java.nio.file.Paths;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/farmer")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 25
)
public class FarmerServlet extends HttpServlet {

    private static final String PRODUCT_UPLOAD_FOLDER =
            "assets/uploads/products";

    // =========================================================
    // GET
    // =========================================================

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isFarmer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "dashboard";
        }

        switch (action) {

            case "dashboard":
                showDashboard(request, response);
                break;

            case "profile":
                showProfile(request, response);
                break;

            case "products":
                showProducts(request, response);
                break;

            case "addProduct":
                showAddProduct(request, response);
                break;

            case "editProduct":
                showEditProduct(request, response);
                break;

            case "lowStock":
                showLowStockProducts(request, response);
                break;

            case "orders":
                showOrders(request, response);
                break;

            case "orderDetails":
                showOrderDetails(request, response);
                break;

            case "deliveries":
                showDeliveries(request, response);
                break;

            case "payments":
                showPayments(request, response);
                break;

            case "incomeReport":
                showIncomeReport(request, response);
                break;

            case "downloadIncomeReport":
                downloadIncomeReport(request, response);
                break;

            case "reviews":
                showReviews(request, response);
                break;

            case "notifications":
                showNotifications(request, response);
                break;

            case "ai":
            case "aiInsights":
                showAIInsights(request, response);
                break;

            case "acceptItem":
                updateOrderItemStatus(
                        request,
                        response,
                        "ACCEPTED"
                );
                break;

            case "rejectItem":
                updateOrderItemStatus(
                        request,
                        response,
                        "REJECTED"
                );
                break;

            case "deliveredItem":
                updateOrderItemStatus(
                        request,
                        response,
                        "DELIVERED"
                );
                break;

            case "activateProduct":
                updateProductStatus(
                        request,
                        response,
                        "ACTIVE"
                );
                break;

            case "pendingProduct":
                updateProductStatus(
                        request,
                        response,
                        "PENDING"
                );
                break;

            case "outOfStockProduct":
                updateProductStatus(
                        request,
                        response,
                        "OUT_OF_STOCK"
                );
                break;

            default:
                showDashboard(request, response);
                break;
        }
    }

    // =========================================================
    // POST
    // =========================================================

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isFarmer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=dashboard"
            );

            return;
        }

        switch (action) {

            case "updateProfile":
                updateProfile(request, response);
                break;

            case "saveProduct":
                saveProduct(request, response);
                break;

            case "updateProduct":
                updateProduct(request, response);
                break;

            /*
             * FIX:
             * Handle delete form from products.jsp
             */
            case "deleteProduct":
                deleteProduct(request, response);
                break;

            case "updateOrderItemStatus":

                String status =
                        request.getParameter("status");

                if (isEmpty(status)) {

                    response.sendRedirect(
                            request.getContextPath()
                            + "/farmer?action=orders"
                            + "&error=invalid_status"
                    );

                    return;
                }

                updateOrderItemStatus(
                        request,
                        response,
                        status.trim().toUpperCase()
                );

                break;

            case "updateProductStatus":

                String productStatus =
                        request.getParameter("status");

                if (isEmpty(productStatus)) {

                    response.sendRedirect(
                            request.getContextPath()
                            + "/farmer?action=products"
                            + "&error=invalid_status"
                    );

                    return;
                }

                updateProductStatus(
                        request,
                        response,
                        productStatus.trim().toUpperCase()
                );

                break;

            default:

                response.sendRedirect(
                        request.getContextPath()
                        + "/farmer?action=dashboard"
                );

                break;
        }
    }

    // =========================================================
    // DASHBOARD
    // =========================================================

    private void showDashboard(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        int myProducts = getCount(
                "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ?",
                farmerId
        );

        int activeProducts = getCount(
                "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND status = 'ACTIVE'",
                farmerId
        );

        int pendingProducts = getCount(
                "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND status = 'PENDING'",
                farmerId
        );

        int outOfStockProducts = getCount(
                "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND status = 'OUT_OF_STOCK'",
                farmerId
        );

        int lowStockProducts = getCount(
                "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND quantity <= reorder_level",
                farmerId
        );

        int totalOrders = getCount(
                "SELECT COUNT(DISTINCT order_id) "
                + "FROM order_items "
                + "WHERE farmer_id = ?",
                farmerId
        );

        int pendingOrders = getCount(
                "SELECT COUNT(DISTINCT order_id) "
                + "FROM order_items "
                + "WHERE farmer_id = ? "
                + "AND item_status = 'PENDING'",
                farmerId
        );

        int acceptedOrders = getCount(
                "SELECT COUNT(DISTINCT order_id) "
                + "FROM order_items "
                + "WHERE farmer_id = ? "
                + "AND item_status = 'ACCEPTED'",
                farmerId
        );

        int completedOrders = getCount(
                "SELECT COUNT(DISTINCT order_id) "
                + "FROM order_items "
                + "WHERE farmer_id = ? "
                + "AND item_status = 'DELIVERED'",
                farmerId
        );

        double todayIncome = getDouble(
                "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "JOIN orders o "
                + "ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "AND DATE(o.created_at) = CURDATE()",
                farmerId
        );

        double monthlyIncome = getDouble(
                "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "JOIN orders o "
                + "ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "AND YEAR(o.created_at) = YEAR(CURDATE()) "
                + "AND MONTH(o.created_at) = MONTH(CURDATE())",
                farmerId
        );

        double totalIncome = getDouble(
                "SELECT IFNULL(SUM(total_price), 0) "
                + "FROM order_items "
                + "WHERE farmer_id = ? "
                + "AND item_status = 'DELIVERED'",
                farmerId
        );

        double averageRating = getDouble(
                "SELECT IFNULL(AVG(rating), 0) "
                + "FROM reviews "
                + "WHERE farmer_id = ? "
                + "AND status = 'VISIBLE'",
                farmerId
        );

        int reviewCount = getCount(
                "SELECT COUNT(*) "
                + "FROM reviews "
                + "WHERE farmer_id = ? "
                + "AND status = 'VISIBLE'",
                farmerId
        );

        String recentOrdersSql =
                "SELECT "
                + "o.order_id, "
                + "o.order_no, "
                + "o.total_amount, "
                + "o.delivery_fee, "
                + "o.discount, "
                + "o.grand_total, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.created_at, "
                + "u.full_name AS buyer_name, "
                + "u.email AS buyer_email, "
                + "u.phone AS buyer_phone, "
                + "COUNT(oi.order_item_id) AS farmer_item_count, "
                + "IFNULL(SUM(oi.total_price), 0) AS farmer_order_total "
                + "FROM orders o "
                + "JOIN order_items oi "
                + "ON o.order_id = oi.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "GROUP BY "
                + "o.order_id, "
                + "o.order_no, "
                + "o.total_amount, "
                + "o.delivery_fee, "
                + "o.discount, "
                + "o.grand_total, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.created_at, "
                + "u.full_name, "
                + "u.email, "
                + "u.phone "
                + "ORDER BY o.created_at DESC "
                + "LIMIT 5";

        String lowStockSql =
                "SELECT "
                + "p.product_id, "
                + "p.product_name, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.status, "
                + "c.category_name "
                + "FROM products p "
                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "
                + "WHERE p.farmer_id = ? "
                + "AND p.quantity <= p.reorder_level "
                + "ORDER BY p.quantity ASC "
                + "LIMIT 5";

        request.setAttribute(
                "farmerId",
                farmerId
        );

        request.setAttribute(
                "myProducts",
                myProducts
        );

        request.setAttribute(
                "activeProducts",
                activeProducts
        );

        request.setAttribute(
                "pendingProducts",
                pendingProducts
        );

        request.setAttribute(
                "outOfStockProducts",
                outOfStockProducts
        );

        request.setAttribute(
                "lowStockProducts",
                lowStockProducts
        );

        request.setAttribute(
                "totalOrders",
                totalOrders
        );

        request.setAttribute(
                "pendingOrders",
                pendingOrders
        );

        request.setAttribute(
                "acceptedOrders",
                acceptedOrders
        );

        request.setAttribute(
                "completedOrders",
                completedOrders
        );

        request.setAttribute(
                "todayIncome",
                todayIncome
        );

        request.setAttribute(
                "monthlyIncome",
                monthlyIncome
        );

        request.setAttribute(
                "totalIncome",
                totalIncome
        );

        request.setAttribute(
                "averageRating",
                averageRating
        );

        request.setAttribute(
                "reviewCount",
                reviewCount
        );

        request.setAttribute(
                "recentOrders",
                getList(recentOrdersSql, farmerId)
        );

        request.setAttribute(
                "lowStockList",
                getList(lowStockSql, farmerId)
        );

        request.setAttribute(
                "totalProducts",
                myProducts
        );

        request.setAttribute(
                "pendingItems",
                pendingOrders
        );

        request.setAttribute(
                "acceptedItems",
                acceptedOrders
        );

        request.setAttribute(
                "deliveredItems",
                completedOrders
        );

        request.setAttribute(
                "totalSales",
                totalIncome
        );

        request.getRequestDispatcher(
                "/farmer/dashboard.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // PRODUCTS
    // =========================================================

    private void showProducts(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.category_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.available_from, "
                + "p.status, "
                + "p.is_featured, "
                + "p.created_at, "
                + "c.category_name, "
                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS primary_image_path, "
                + "CASE "
                + "WHEN p.quantity <= p.reorder_level "
                + "THEN 'LOW_STOCK' "
                + "ELSE 'AVAILABLE' "
                + "END AS stock_status "
                + "FROM products p "
                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "
                + "WHERE p.farmer_id = ? "
                + "ORDER BY p.created_at DESC";

        request.setAttribute(
                "productList",
                getList(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/products.jsp"
        ).forward(request, response);
    }

    private void showAddProduct(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute(
                "categoryList",
                getActiveCategories()
        );

        request.getRequestDispatcher(
                "/farmer/add-product.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // SAVE PRODUCT
    // =========================================================

    private void saveProduct(HttpServletRequest request,
                             HttpServletResponse response)
            throws IOException, ServletException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        int categoryId =
                getIntParameter(request, "categoryId");

        String productName =
                request.getParameter("productName");

        String description =
                request.getParameter("description");

        String unitType =
                request.getParameter("unitType");

        double price =
                getDoubleParameter(request, "price");

        int quantity =
                getIntParameter(request, "quantity");

        int reorderLevel =
                getIntParameter(request, "reorderLevel");

        String availableFrom =
                trimOrNull(
                        request.getParameter("availableFrom")
                );

        String status =
                request.getParameter("status");

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        status =
                status.trim().toUpperCase();

        if (categoryId <= 0
                || isEmpty(productName)
                || isEmpty(unitType)
                || price <= 0
                || quantity < 0
                || reorderLevel < 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=addProduct"
                    + "&error=empty"
            );

            return;
        }

        if (!isValidProductStatus(status)) {
            status = "ACTIVE";
        }

        Connection con = null;

        try {

            con = DBConnection.getConnection();

            con.setAutoCommit(false);

            String productSql =
                    "INSERT INTO products "
                    + "(farmer_id, category_id, "
                    + "product_name, description, "
                    + "unit_type, price, quantity, "
                    + "reorder_level, available_from, "
                    + "status, created_at) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";

            int productId = 0;

            try (PreparedStatement ps =
                         con.prepareStatement(
                                 productSql,
                                 Statement.RETURN_GENERATED_KEYS
                         )) {

                ps.setInt(1, farmerId);
                ps.setInt(2, categoryId);
                ps.setString(3, productName.trim());
                ps.setString(4, trimOrNull(description));
                ps.setString(5, unitType.trim());
                ps.setDouble(6, price);
                ps.setInt(7, quantity);
                ps.setInt(8, reorderLevel);
                ps.setString(9, availableFrom);
                ps.setString(10, status);

                ps.executeUpdate();

                try (ResultSet rs =
                             ps.getGeneratedKeys()) {

                    if (rs.next()) {
                        productId = rs.getInt(1);
                    }
                }
            }

            if (productId <= 0) {

                con.rollback();

                response.sendRedirect(
                        request.getContextPath()
                        + "/farmer?action=addProduct"
                        + "&error=save_failed"
                );

                return;
            }

            saveProductImages(
                    request,
                    con,
                    productId
            );

            con.commit();

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&success=product_added"
            );

        } catch (Exception e) {

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (Exception ex) {

                ex.printStackTrace();
            }

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=addProduct"
                    + "&error=save_failed"
            );

        } finally {

            try {

                if (con != null) {

                    con.setAutoCommit(true);
                    con.close();
                }

            } catch (Exception e) {

                e.printStackTrace();
            }
        }
    }

    // =========================================================
    // SAVE PRODUCT IMAGES
    // =========================================================

    private void saveProductImages(HttpServletRequest request,
                                   Connection con,
                                   int productId)
            throws Exception {

        String realUploadPath =
                getServletContext()
                        .getRealPath(
                                "/" + PRODUCT_UPLOAD_FOLDER
                        );

        if (realUploadPath == null
                || realUploadPath.trim().isEmpty()) {

            realUploadPath =
                    System.getProperty("user.home")
                    + File.separator
                    + "AgriLinkLKUploads"
                    + File.separator
                    + "products";
        }

        File uploadDir =
                new File(realUploadPath);

        if (!uploadDir.exists()) {

            boolean created =
                    uploadDir.mkdirs();

            if (!created && !uploadDir.exists()) {

                throw new IOException(
                        "Upload folder cannot be created: "
                        + realUploadPath
                );
            }
        }

        Collection<Part> parts =
                request.getParts();

        int imageCount = 0;

        for (Part part : parts) {

            if (part == null) {
                continue;
            }

            String partName =
                    part.getName();

            if (!"productImages".equals(partName)
                    && !"productImage".equals(partName)) {

                continue;
            }

            String submittedFileName =
                    getSubmittedFileName(part);

            if (submittedFileName == null
                    || submittedFileName.trim().isEmpty()) {

                continue;
            }

            if (part.getSize() <= 0) {
                continue;
            }

            String cleanFileName =
                    new File(submittedFileName)
                            .getName();

            String lowerName =
                    cleanFileName.toLowerCase();

            if (!lowerName.endsWith(".jpg")
                    && !lowerName.endsWith(".jpeg")
                    && !lowerName.endsWith(".png")
                    && !lowerName.endsWith(".webp")) {

                continue;
            }

            String extension =
                    lowerName.substring(
                            lowerName.lastIndexOf(".")
                    );

            String newFileName =
                    "product_"
                    + productId
                    + "_"
                    + System.currentTimeMillis()
                    + "_"
                    + imageCount
                    + extension;

            File savedFile =
                    new File(
                            uploadDir,
                            newFileName
                    );

            try (
                InputStream input =
                        part.getInputStream();

                OutputStream output =
                        new FileOutputStream(savedFile)
            ) {

                byte[] buffer =
                        new byte[8192];

                int bytesRead;

                while ((bytesRead =
                        input.read(buffer)) != -1) {

                    output.write(
                            buffer,
                            0,
                            bytesRead
                    );
                }
            }

            String imagePath =
                    PRODUCT_UPLOAD_FOLDER
                    + "/"
                    + newFileName;

            String imageSql =
                    "INSERT INTO product_images "
                    + "(product_id, image_path, "
                    + "is_main, is_primary, uploaded_at) "
                    + "VALUES (?, ?, ?, ?, NOW())";

            int primaryValue =
                    imageCount == 0 ? 1 : 0;

            try (PreparedStatement ps =
                         con.prepareStatement(imageSql)) {

                ps.setInt(1, productId);
                ps.setString(2, imagePath);
                ps.setInt(3, primaryValue);
                ps.setInt(4, primaryValue);

                ps.executeUpdate();
            }

            imageCount++;
        }
    }

    private String getSubmittedFileName(Part part) {

        String contentDisposition =
                part.getHeader("content-disposition");

        if (contentDisposition == null) {
            return null;
        }

        String[] tokens =
                contentDisposition.split(";");

        for (String token : tokens) {

            token = token.trim();

            if (token.startsWith("filename")) {

                String fileName =
                        token.substring(
                                token.indexOf("=") + 1
                        ).trim();

                fileName =
                        fileName.replace("\"", "");

                return Paths.get(fileName)
                        .getFileName()
                        .toString();
            }
        }

        return null;
    }

    // =========================================================
    // EDIT PRODUCT
    // =========================================================

    private void showEditProduct(HttpServletRequest request,
                                 HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        int productId =
                getIntParameter(request, "productId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        if (productId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=invalid_product"
            );

            return;
        }

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.farmer_id, "
                + "p.category_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.available_from, "
                + "p.status, "
                + "p.is_featured, "
                + "p.created_at, "
                + "c.category_name, "
                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS primary_image_path "
                + "FROM products p "
                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "
                + "WHERE p.product_id = ? "
                + "AND p.farmer_id = ? "
                + "LIMIT 1";

        Map<String, Object> product =
                getSingleRow(
                        sql,
                        productId,
                        farmerId
                );

        if (product.isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=product_not_found"
            );

            return;
        }

        request.setAttribute(
                "product",
                product
        );

        request.setAttribute(
                "categoryList",
                getActiveCategories()
        );

        request.getRequestDispatcher(
                "/farmer/edit-product.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // UPDATE PRODUCT
    // =========================================================

    private void updateProduct(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        int productId =
                getIntParameter(request, "productId");

        int categoryId =
                getIntParameter(request, "categoryId");

        String productName =
                request.getParameter("productName");

        String description =
                request.getParameter("description");

        String unitType =
                request.getParameter("unitType");

        double price =
                getDoubleParameter(request, "price");

        int quantity =
                getIntParameter(request, "quantity");

        int reorderLevel =
                getIntParameter(request, "reorderLevel");

        String availableFrom =
                trimOrNull(
                        request.getParameter("availableFrom")
                );

        String status =
                request.getParameter("status");

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        status =
                status.trim().toUpperCase();

        if (productId <= 0
                || categoryId <= 0
                || isEmpty(productName)
                || isEmpty(unitType)
                || price <= 0
                || quantity < 0
                || reorderLevel < 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=editProduct"
                    + "&productId="
                    + productId
                    + "&error=empty"
            );

            return;
        }

        if (!isValidProductStatus(status)) {
            status = "ACTIVE";
        }

        String sql =
                "UPDATE products "
                + "SET category_id = ?, "
                + "product_name = ?, "
                + "description = ?, "
                + "unit_type = ?, "
                + "price = ?, "
                + "quantity = ?, "
                + "reorder_level = ?, "
                + "available_from = ?, "
                + "status = ? "
                + "WHERE product_id = ? "
                + "AND farmer_id = ?";

        boolean success =
                executeUpdate(
                        sql,
                        categoryId,
                        productName.trim(),
                        trimOrNull(description),
                        unitType.trim(),
                        price,
                        quantity,
                        reorderLevel,
                        availableFrom,
                        status,
                        productId,
                        farmerId
                );

        if (success) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&success=product_updated"
            );

        } else {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=editProduct"
                    + "&productId="
                    + productId
                    + "&error=update_failed"
            );
        }
    }

    // =========================================================
    // DELETE PRODUCT - FIXED
    // =========================================================

    private void deleteProduct(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        int productId =
                getIntParameter(request, "productId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        if (productId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=invalid_product"
            );

            return;
        }

        Connection con = null;

        List<String> imagePaths =
                new ArrayList<String>();

        try {

            con = DBConnection.getConnection();

            con.setAutoCommit(false);

            // -------------------------------------------------
            // 1. Verify product belongs to logged-in farmer
            // -------------------------------------------------

            String checkProductSql =
                    "SELECT product_id "
                    + "FROM products "
                    + "WHERE product_id = ? "
                    + "AND farmer_id = ? "
                    + "LIMIT 1";

            try (PreparedStatement ps =
                         con.prepareStatement(checkProductSql)) {

                ps.setInt(1, productId);
                ps.setInt(2, farmerId);

                try (ResultSet rs =
                             ps.executeQuery()) {

                    if (!rs.next()) {

                        con.rollback();

                        response.sendRedirect(
                                request.getContextPath()
                                + "/farmer?action=products"
                                + "&error=product_not_found"
                        );

                        return;
                    }
                }
            }

            // -------------------------------------------------
            // 2. Prevent deletion when order history exists
            // -------------------------------------------------

            if (tableExists(con, "order_items")
                    && columnExists(
                            con,
                            "order_items",
                            "product_id"
                    )) {

                String checkOrderSql =
                        "SELECT COUNT(*) AS total "
                        + "FROM order_items "
                        + "WHERE product_id = ?";

                try (PreparedStatement ps =
                             con.prepareStatement(
                                     checkOrderSql
                             )) {

                    ps.setInt(1, productId);

                    try (ResultSet rs =
                                 ps.executeQuery()) {

                        if (rs.next()
                                && rs.getInt("total") > 0) {

                            con.rollback();

                            response.sendRedirect(
                                    request.getContextPath()
                                    + "/farmer?action=products"
                                    + "&error=cannot_delete_ordered"
                            );

                            return;
                        }
                    }
                }
            }

            // -------------------------------------------------
            // 3. Save image paths before deleting DB records
            // -------------------------------------------------

            if (tableExists(con, "product_images")
                    && columnExists(
                            con,
                            "product_images",
                            "product_id"
                    )) {

                String imageSql =
                        "SELECT image_path "
                        + "FROM product_images "
                        + "WHERE product_id = ?";

                try (PreparedStatement ps =
                             con.prepareStatement(imageSql)) {

                    ps.setInt(1, productId);

                    try (ResultSet rs =
                                 ps.executeQuery()) {

                        while (rs.next()) {

                            String imagePath =
                                    rs.getString(
                                            "image_path"
                                    );

                            if (!isEmpty(imagePath)) {

                                imagePaths.add(
                                        imagePath.trim()
                                );
                            }
                        }
                    }
                }
            }

            // -------------------------------------------------
            // 4. Delete buyer cart references
            // -------------------------------------------------

            deleteRowsByProductId(
                    con,
                    "cart_items",
                    productId
            );

            // -------------------------------------------------
            // 5. Delete reviews
            // -------------------------------------------------

            deleteRowsByProductId(
                    con,
                    "reviews",
                    productId
            );

            // -------------------------------------------------
            // 6. Delete quality inspections
            // -------------------------------------------------

            deleteRowsByProductId(
                    con,
                    "quality_inspections",
                    productId
            );

            // -------------------------------------------------
            // 7. Delete market prices where product_id exists
            // -------------------------------------------------

            deleteRowsByProductId(
                    con,
                    "market_prices",
                    productId
            );

            // -------------------------------------------------
            // 8. Delete price history
            // -------------------------------------------------

            deleteRowsByProductId(
                    con,
                    "price_history",
                    productId
            );

            // -------------------------------------------------
            // 9. Delete AI predictions by entity ID
            // -------------------------------------------------

            if (tableExists(con, "ai_predictions")
                    && columnExists(
                            con,
                            "ai_predictions",
                            "entity_type"
                    )
                    && columnExists(
                            con,
                            "ai_predictions",
                            "entity_id"
                    )) {

                String aiSql =
                        "DELETE FROM ai_predictions "
                        + "WHERE entity_type = 'PRODUCT' "
                        + "AND entity_id = ?";

                try (PreparedStatement ps =
                             con.prepareStatement(aiSql)) {

                    ps.setInt(1, productId);

                    ps.executeUpdate();
                }
            }

            // Support ai_predictions.product_id when present

            deleteRowsByProductId(
                    con,
                    "ai_predictions",
                    productId
            );

            // -------------------------------------------------
            // 10. Delete product image database rows
            // -------------------------------------------------

            deleteRowsByProductId(
                    con,
                    "product_images",
                    productId
            );

            // -------------------------------------------------
            // 11. Delete actual product
            // -------------------------------------------------

            String deleteProductSql =
                    "DELETE FROM products "
                    + "WHERE product_id = ? "
                    + "AND farmer_id = ?";

            int deletedRows;

            try (PreparedStatement ps =
                         con.prepareStatement(
                                 deleteProductSql
                         )) {

                ps.setInt(1, productId);
                ps.setInt(2, farmerId);

                deletedRows =
                        ps.executeUpdate();
            }

            if (deletedRows <= 0) {

                con.rollback();

                response.sendRedirect(
                        request.getContextPath()
                        + "/farmer?action=products"
                        + "&error=product_delete_failed"
                );

                return;
            }

            // -------------------------------------------------
            // 12. Commit transaction
            // -------------------------------------------------

            con.commit();

            // -------------------------------------------------
            // 13. Delete physical image files
            // -------------------------------------------------

            deleteProductImageFiles(
                    imagePaths
            );

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&success=product_deleted"
            );

        } catch (Exception e) {

            System.out.println(
                    "Product Delete Error: "
                    + e.getMessage()
            );

            e.printStackTrace();

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (Exception rollbackException) {

                rollbackException.printStackTrace();
            }

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=product_delete_failed"
            );

        } finally {

            if (con != null) {

                try {

                    con.setAutoCommit(true);
                    con.close();

                } catch (Exception e) {

                    e.printStackTrace();
                }
            }
        }
    }

    // =========================================================
    // PROFILE
    // =========================================================

    private void showProfile(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "f.farmer_id, "
                + "f.user_id, "
                + "f.farm_name, "
                + "f.nic, "
                + "f.district, "
                + "f.city, "
                + "f.address_line, "
                + "f.farm_description, "
                + "f.latitude, "
                + "f.longitude, "
                + "f.verification_status, "
                + "f.created_at, "
                + "u.full_name, "
                + "u.email, "
                + "u.phone, "
                + "u.status AS user_status "
                + "FROM farmers f "
                + "JOIN users u "
                + "ON f.user_id = u.user_id "
                + "WHERE f.farmer_id = ? "
                + "LIMIT 1";

        request.setAttribute(
                "farmer",
                getSingleRow(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/profile.jsp"
        ).forward(request, response);
    }

    private void updateProfile(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        int userId =
                getUserIdFromSession(session);

        if (farmerId <= 0 || userId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String fullName =
                request.getParameter("fullName");

        String phone =
                request.getParameter("phone");

        String farmName =
                request.getParameter("farmName");

        String nic =
                request.getParameter("nic");

        String district =
                request.getParameter("district");

        String city =
                request.getParameter("city");

        String addressLine =
                request.getParameter("addressLine");

        String farmDescription =
                request.getParameter("farmDescription");

        Double latitude =
                getDoubleParameterObject(
                        request,
                        "latitude"
                );

        Double longitude =
                getDoubleParameterObject(
                        request,
                        "longitude"
                );

        if (isEmpty(fullName)
                || isEmpty(phone)
                || isEmpty(farmName)
                || isEmpty(district)
                || isEmpty(city)
                || isEmpty(addressLine)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=profile"
                    + "&error=empty"
            );

            return;
        }

        Connection con = null;

        try {

            con = DBConnection.getConnection();

            con.setAutoCommit(false);

            String userSql =
                    "UPDATE users "
                    + "SET full_name = ?, phone = ? "
                    + "WHERE user_id = ?";

            try (PreparedStatement ps =
                         con.prepareStatement(userSql)) {

                ps.setString(1, fullName.trim());
                ps.setString(2, phone.trim());
                ps.setInt(3, userId);

                ps.executeUpdate();
            }

            String farmerSql =
                    "UPDATE farmers "
                    + "SET farm_name = ?, "
                    + "nic = ?, "
                    + "district = ?, "
                    + "city = ?, "
                    + "address_line = ?, "
                    + "farm_description = ?, "
                    + "latitude = ?, "
                    + "longitude = ? "
                    + "WHERE farmer_id = ?";

            try (PreparedStatement ps =
                         con.prepareStatement(farmerSql)) {

                ps.setString(
                        1,
                        farmName.trim()
                );

                ps.setString(
                        2,
                        trimOrNull(nic)
                );

                ps.setString(
                        3,
                        district.trim()
                );

                ps.setString(
                        4,
                        city.trim()
                );

                ps.setString(
                        5,
                        addressLine.trim()
                );

                ps.setString(
                        6,
                        trimOrNull(farmDescription)
                );

                if (latitude == null) {

                    ps.setNull(
                            7,
                            java.sql.Types.DECIMAL
                    );

                } else {

                    ps.setDouble(
                            7,
                            latitude
                    );
                }

                if (longitude == null) {

                    ps.setNull(
                            8,
                            java.sql.Types.DECIMAL
                    );

                } else {

                    ps.setDouble(
                            8,
                            longitude
                    );
                }

                ps.setInt(
                        9,
                        farmerId
                );

                ps.executeUpdate();
            }

            con.commit();

            session.setAttribute(
                    "fullName",
                    fullName.trim()
            );

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=profile"
                    + "&success=updated"
            );

        } catch (Exception e) {

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (Exception ex) {

                ex.printStackTrace();
            }

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=profile"
                    + "&error=update_failed"
            );

        } finally {

            try {

                if (con != null) {

                    con.setAutoCommit(true);
                    con.close();
                }

            } catch (Exception e) {

                e.printStackTrace();
            }
        }
    }

    // =========================================================
    // LOW STOCK
    // =========================================================

    private void showLowStockProducts(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.status, "
                + "c.category_name, "
                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS primary_image_path "
                + "FROM products p "
                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "
                + "WHERE p.farmer_id = ? "
                + "AND p.quantity <= p.reorder_level "
                + "ORDER BY p.quantity ASC";

        request.setAttribute(
                "productList",
                getList(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/low-stock.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // ORDERS
    // =========================================================

    private void showOrders(HttpServletRequest request,
                            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "o.order_id, "
                + "o.order_no, "
                + "o.total_amount, "
                + "o.delivery_fee, "
                + "o.discount, "
                + "o.grand_total, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at, "
                + "u.full_name AS buyer_name, "
                + "u.email AS buyer_email, "
                + "u.phone AS buyer_phone, "
                + "COUNT(oi.order_item_id) AS farmer_item_count, "
                + "IFNULL(SUM(oi.total_price), 0) AS farmer_order_total "
                + "FROM orders o "
                + "JOIN order_items oi "
                + "ON o.order_id = oi.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "GROUP BY "
                + "o.order_id, "
                + "o.order_no, "
                + "o.total_amount, "
                + "o.delivery_fee, "
                + "o.discount, "
                + "o.grand_total, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at, "
                + "u.full_name, "
                + "u.email, "
                + "u.phone "
                + "ORDER BY o.created_at DESC";

        request.setAttribute(
                "orderList",
                getList(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/orders.jsp"
        ).forward(request, response);
    }

    private void showOrderDetails(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        int orderId =
                getIntParameter(request, "orderId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        if (orderId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=orders"
                    + "&error=invalid_order"
            );

            return;
        }

        String orderSql =
                "SELECT "
                + "o.order_id, "
                + "o.order_no, "
                + "o.total_amount, "
                + "o.delivery_fee, "
                + "o.discount, "
                + "o.grand_total, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at, "
                + "u.full_name AS buyer_name, "
                + "u.email AS buyer_email, "
                + "u.phone AS buyer_phone, "
                + "COUNT(oi.order_item_id) AS farmer_item_count, "
                + "IFNULL(SUM(oi.total_price), 0) AS farmer_order_total "
                + "FROM orders o "
                + "JOIN order_items oi "
                + "ON o.order_id = oi.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE o.order_id = ? "
                + "AND oi.farmer_id = ? "
                + "GROUP BY "
                + "o.order_id, "
                + "o.order_no, "
                + "o.total_amount, "
                + "o.delivery_fee, "
                + "o.discount, "
                + "o.grand_total, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at, "
                + "u.full_name, "
                + "u.email, "
                + "u.phone "
                + "LIMIT 1";

        String itemSql =
                "SELECT "
                + "oi.order_item_id, "
                + "oi.order_id, "
                + "oi.product_id, "
                + "oi.product_name, "
                + "oi.quantity, "
                + "oi.unit_type, "
                + "oi.unit_price, "
                + "oi.total_price, "
                + "oi.item_status, "
                + "p.product_name AS current_product_name "
                + "FROM order_items oi "
                + "LEFT JOIN products p "
                + "ON oi.product_id = p.product_id "
                + "WHERE oi.order_id = ? "
                + "AND oi.farmer_id = ? "
                + "ORDER BY oi.order_item_id ASC";

        Map<String, Object> order =
                getSingleRow(
                        orderSql,
                        orderId,
                        farmerId
                );

        if (order.isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=orders"
                    + "&error=order_not_found"
            );

            return;
        }

        request.setAttribute(
                "order",
                order
        );

        request.setAttribute(
                "orderItemList",
                getList(
                        itemSql,
                        orderId,
                        farmerId
                )
        );

        request.getRequestDispatcher(
                "/farmer/order-details.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // DELIVERIES
    // =========================================================

    private void showDeliveries(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "o.order_id, "
                + "o.order_no, "
                + "o.delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.order_status, "
                + "o.payment_status, "
                + "o.created_at, "
                + "u.full_name AS buyer_name, "
                + "u.phone AS buyer_phone, "
                + "COUNT(oi.order_item_id) AS farmer_item_count, "
                + "IFNULL(SUM(oi.total_price), 0) AS farmer_order_total "
                + "FROM orders o "
                + "JOIN order_items oi "
                + "ON o.order_id = oi.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status IN ('ACCEPTED', 'DELIVERED') "
                + "GROUP BY "
                + "o.order_id, "
                + "o.order_no, "
                + "o.delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.order_status, "
                + "o.payment_status, "
                + "o.created_at, "
                + "u.full_name, "
                + "u.phone "
                + "ORDER BY o.created_at DESC";

        request.setAttribute(
                "deliveryList",
                getList(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/deliveries.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // PAYMENTS
    // =========================================================

    private void showPayments(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "o.order_id, "
                + "o.order_no, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.created_at, "
                + "u.full_name AS buyer_name, "
                + "IFNULL(SUM(oi.total_price), 0) AS farmer_payment_amount "
                + "FROM orders o "
                + "JOIN order_items oi "
                + "ON o.order_id = oi.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "GROUP BY "
                + "o.order_id, "
                + "o.order_no, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.order_status, "
                + "o.created_at, "
                + "u.full_name "
                + "ORDER BY o.created_at DESC";

        request.setAttribute(
                "paymentList",
                getList(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/payments.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // INCOME REPORT
    // =========================================================

    private void showIncomeReport(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        double todayIncome = getDouble(
                "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "JOIN orders o "
                + "ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "AND DATE(o.created_at) = CURDATE()",
                farmerId
        );

        double monthlyIncome = getDouble(
                "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "JOIN orders o "
                + "ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "AND YEAR(o.created_at) = YEAR(CURDATE()) "
                + "AND MONTH(o.created_at) = MONTH(CURDATE())",
                farmerId
        );

        double totalIncome = getDouble(
                "SELECT IFNULL(SUM(total_price), 0) "
                + "FROM order_items "
                + "WHERE farmer_id = ? "
                + "AND item_status = 'DELIVERED'",
                farmerId
        );

        String sql =
                "SELECT "
                + "oi.order_item_id, "
                + "oi.order_id, "
                + "oi.product_id, "
                + "oi.product_name, "
                + "oi.quantity, "
                + "oi.unit_type, "
                + "oi.unit_price, "
                + "oi.total_price, "
                + "oi.item_status, "
                + "o.order_no, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.created_at, "
                + "u.full_name AS buyer_name "
                + "FROM order_items oi "
                + "JOIN orders o "
                + "ON oi.order_id = o.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "ORDER BY o.created_at DESC";

        request.setAttribute(
                "todayIncome",
                todayIncome
        );

        request.setAttribute(
                "monthlyIncome",
                monthlyIncome
        );

        request.setAttribute(
                "totalIncome",
                totalIncome
        );

        request.setAttribute(
                "incomeList",
                getList(sql, farmerId)
        );

        request.getRequestDispatcher(
                "/farmer/income-report.jsp"
        ).forward(request, response);
    }

    private void downloadIncomeReport(HttpServletRequest request,
                                      HttpServletResponse response)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String keyword =
                request.getParameter("keyword");

        String paymentStatus =
                request.getParameter("paymentStatus");

        String paymentMethod =
                request.getParameter("paymentMethod");

        String dateFrom =
                request.getParameter("dateFrom");

        String dateTo =
                request.getParameter("dateTo");

        if (keyword == null) {
            keyword = "";
        }

        if (paymentStatus == null) {
            paymentStatus = "";
        }

        if (paymentMethod == null) {
            paymentMethod = "";
        }

        if (dateFrom == null) {
            dateFrom = "";
        }

        if (dateTo == null) {
            dateTo = "";
        }

        keyword = keyword.trim();
        paymentStatus = paymentStatus.trim();
        paymentMethod = paymentMethod.trim();
        dateFrom = dateFrom.trim();
        dateTo = dateTo.trim();

        StringBuilder sql =
                new StringBuilder();

        sql.append(
                "SELECT "
                + "oi.order_item_id, "
                + "oi.order_id, "
                + "oi.product_id, "
                + "oi.product_name, "
                + "oi.quantity, "
                + "oi.unit_type, "
                + "oi.unit_price, "
                + "oi.total_price, "
                + "oi.item_status, "
                + "o.order_no, "
                + "o.payment_method, "
                + "o.payment_status, "
                + "o.created_at, "
                + "u.full_name AS buyer_name "
                + "FROM order_items oi "
                + "JOIN orders o "
                + "ON oi.order_id = o.order_id "
                + "JOIN buyers b "
                + "ON o.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
        );

        List<Object> params =
                new ArrayList<Object>();

        params.add(farmerId);

        if (!keyword.isEmpty()) {

            sql.append(
                    "AND ("
                    + "o.order_no LIKE ? "
                    + "OR u.full_name LIKE ? "
                    + "OR oi.product_name LIKE ? "
                    + "OR o.payment_method LIKE ? "
                    + "OR o.payment_status LIKE ? "
                    + "OR oi.item_status LIKE ?) "
            );

            String likeKeyword =
                    "%" + keyword + "%";

            for (int i = 0; i < 6; i++) {
                params.add(likeKeyword);
            }
        }

        if (!paymentStatus.isEmpty()) {

            sql.append(
                    "AND o.payment_status = ? "
            );

            params.add(paymentStatus);
        }

        if (!paymentMethod.isEmpty()) {

            sql.append(
                    "AND o.payment_method = ? "
            );

            params.add(paymentMethod);
        }

        if (!dateFrom.isEmpty()) {

            sql.append(
                    "AND DATE(o.created_at) >= ? "
            );

            params.add(dateFrom);
        }

        if (!dateTo.isEmpty()) {

            sql.append(
                    "AND DATE(o.created_at) <= ? "
            );

            params.add(dateTo);
        }

        sql.append(
                "ORDER BY o.created_at DESC"
        );

        List<Map<String, Object>> incomeList =
                getList(
                        sql.toString(),
                        params.toArray()
                );

        response.reset();

        response.setContentType("text/csv");

        response.setCharacterEncoding("UTF-8");

        response.setHeader(
                "Content-Disposition",
                "attachment; "
                + "filename=\"farmer_income_report.csv\""
        );

        try (PrintWriter out =
                     response.getWriter()) {

            out.write('\ufeff');

            out.println(
                    "Order No,Order ID,Item ID,"
                    + "Buyer,Product,Product ID,"
                    + "Quantity,Unit Type,Unit Price,"
                    + "Income,Payment Method,"
                    + "Payment Status,Item Status,"
                    + "Created At"
            );

            for (Map<String, Object> income
                    : incomeList) {

                out.println(
                        csvValue(
                                income.get("order_no")
                        )
                        + ","
                        + csvValue(
                                income.get("order_id")
                        )
                        + ","
                        + csvValue(
                                income.get("order_item_id")
                        )
                        + ","
                        + csvValue(
                                income.get("buyer_name")
                        )
                        + ","
                        + csvValue(
                                income.get("product_name")
                        )
                        + ","
                        + csvValue(
                                income.get("product_id")
                        )
                        + ","
                        + csvValue(
                                income.get("quantity")
                        )
                        + ","
                        + csvValue(
                                income.get("unit_type")
                        )
                        + ","
                        + csvValue(
                                income.get("unit_price")
                        )
                        + ","
                        + csvValue(
                                income.get("total_price")
                        )
                        + ","
                        + csvValue(
                                income.get("payment_method")
                        )
                        + ","
                        + csvValue(
                                income.get("payment_status")
                        )
                        + ","
                        + csvValue(
                                income.get("item_status")
                        )
                        + ","
                        + csvValue(
                                income.get("created_at")
                        )
                );
            }

            out.flush();
        }
    }

    private String csvValue(Object value) {

        if (value == null) {
            return "\"\"";
        }

        String text =
                value.toString()
                        .replace("\"", "\"\"")
                        .replace("\r", " ")
                        .replace("\n", " ");

        return "\"" + text + "\"";
    }

    // =========================================================
    // ORDER ITEM STATUS
    // =========================================================

    private void updateOrderItemStatus(HttpServletRequest request,
                                       HttpServletResponse response,
                                       String status)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        int orderItemId =
                getIntParameter(request, "orderItemId");

        int orderId =
                getIntParameter(request, "orderId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        if (orderItemId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=orders"
                    + "&error=invalid_item"
            );

            return;
        }

        status =
                status.trim().toUpperCase();

        if (!isValidOrderItemStatus(status)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=orders"
                    + "&error=invalid_status"
            );

            return;
        }

        String sql =
                "UPDATE order_items "
                + "SET item_status = ? "
                + "WHERE order_item_id = ? "
                + "AND farmer_id = ?";

        boolean success =
                executeUpdate(
                        sql,
                        status,
                        orderItemId,
                        farmerId
                );

        if (success) {

            int finalOrderId =
                    orderId;

            if (finalOrderId <= 0) {

                finalOrderId =
                        getOrderIdByOrderItemId(
                                orderItemId
                        );
            }

            if (finalOrderId > 0) {

                recalculateOrderStatus(
                        finalOrderId
                );
            }

            if (finalOrderId > 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/farmer?action=orderDetails"
                        + "&orderId="
                        + finalOrderId
                        + "&success=item_updated"
                );

            } else {

                response.sendRedirect(
                        request.getContextPath()
                        + "/farmer?action=orders"
                        + "&success=item_updated"
                );
            }

        } else {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=orders"
                    + "&error=item_update_failed"
            );
        }
    }

    // =========================================================
    // PRODUCT STATUS
    // =========================================================

    private void updateProductStatus(HttpServletRequest request,
                                     HttpServletResponse response,
                                     String status)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        int productId =
                getIntParameter(request, "productId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        if (productId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=invalid_product"
            );

            return;
        }

        status =
                status.trim().toUpperCase();

        if (!isValidProductStatus(status)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=invalid_status"
            );

            return;
        }

        String sql =
                "UPDATE products "
                + "SET status = ? "
                + "WHERE product_id = ? "
                + "AND farmer_id = ?";

        boolean success =
                executeUpdate(
                        sql,
                        status,
                        productId,
                        farmerId
                );

        if (success) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&success=product_status_updated"
            );

        } else {

            response.sendRedirect(
                    request.getContextPath()
                    + "/farmer?action=products"
                    + "&error=product_update_failed"
            );
        }
    }

    // =========================================================
    // REVIEWS
    // =========================================================

    private void showReviews(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "r.review_id, "
                + "r.order_id, "
                + "r.buyer_id, "
                + "r.farmer_id, "
                + "r.product_id, "
                + "r.rating, "
                + "r.review_text, "
                + "r.status, "
                + "r.created_at, "
                + "o.order_no, "
                + "p.product_name, "
                + "u.full_name AS buyer_name "
                + "FROM reviews r "
                + "JOIN orders o "
                + "ON r.order_id = o.order_id "
                + "JOIN buyers b "
                + "ON r.buyer_id = b.buyer_id "
                + "JOIN users u "
                + "ON b.user_id = u.user_id "
                + "LEFT JOIN products p "
                + "ON r.product_id = p.product_id "
                + "WHERE r.farmer_id = ? "
                + "ORDER BY r.created_at DESC";

        request.setAttribute(
                "reviewList",
                getList(sql, farmerId)
        );

        request.setAttribute(
                "averageRating",
                getDouble(
                        "SELECT IFNULL(AVG(rating), 0) "
                        + "FROM reviews "
                        + "WHERE farmer_id = ? "
                        + "AND status = 'VISIBLE'",
                        farmerId
                )
        );

        request.setAttribute(
                "reviewCount",
                getCount(
                        "SELECT COUNT(*) "
                        + "FROM reviews "
                        + "WHERE farmer_id = ? "
                        + "AND status = 'VISIBLE'",
                        farmerId
                )
        );

        request.getRequestDispatcher(
                "/farmer/reviews.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // NOTIFICATIONS
    // =========================================================

    private void showNotifications(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int userId =
                getUserIdFromSession(session);

        if (userId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "notification_id, "
                + "user_id, "
                + "title, "
                + "message, "
                + "type, "
                + "status, "
                + "created_at "
                + "FROM notifications "
                + "WHERE user_id = ? "
                + "ORDER BY created_at DESC";

        request.setAttribute(
                "notificationList",
                getList(sql, userId)
        );

        request.getRequestDispatcher(
                "/farmer/notifications.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // AI INSIGHTS
    // =========================================================

    private void showAIInsights(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        int farmerId =
                getSessionInt(session, "farmerId");

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return;
        }

        String sql =
                "SELECT "
                + "prediction_id, "
                + "prediction_type, "
                + "entity_type, "
                + "entity_id, "
                + "prediction_message, "
                + "predicted_value, "
                + "confidence_score, "
                + "created_at "
                + "FROM ai_predictions "
                + "WHERE "
                + "(entity_type = 'FARMER' "
                + "AND entity_id = ?) "
                + "OR "
                + "(entity_type = 'PRODUCT' "
                + "AND entity_id IN "
                + "(SELECT product_id "
                + "FROM products "
                + "WHERE farmer_id = ?)) "
                + "OR "
                + "(entity_type = 'SYSTEM') "
                + "ORDER BY created_at DESC";

        request.setAttribute(
                "aiInsightList",
                getList(
                        sql,
                        farmerId,
                        farmerId
                )
        );

        request.getRequestDispatcher(
                "/farmer/ai-insights.jsp"
        ).forward(request, response);
    }

    // =========================================================
    // AUTHENTICATION
    // =========================================================

    private boolean isFarmer(HttpServletRequest request,
                             HttpServletResponse response)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        if (session == null
                || session.getAttribute("loggedUser") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return false;
        }

        String role =
                getRoleFromSession(session);

        if (role == null
                || !role.trim()
                        .equalsIgnoreCase("FARMER")) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/dashboard"
            );

            return false;
        }

        int userId =
                getUserIdFromSession(session);

        if (userId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return false;
        }

        int farmerId =
                getFarmerIdByUserId(userId);

        if (farmerId > 0) {

            session.setAttribute(
                    "farmerId",
                    farmerId
            );
        }

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath() + "/logout"
            );

            return false;
        }

        return true;
    }

    private String getRoleFromSession(
            HttpSession session) {

        if (session == null) {
            return "";
        }

        Object roleObj =
                session.getAttribute("role");

        if (roleObj != null) {

            return roleObj.toString();
        }

        Object loggedUser =
                session.getAttribute("loggedUser");

        if (loggedUser != null) {

            Object role =
                    getObjectValue(
                            loggedUser,
                            "getRole"
                    );

            if (role != null) {

                return role.toString();
            }
        }

        return "";
    }

    private int getUserIdFromSession(
            HttpSession session) {

        int userId =
                getSessionInt(
                        session,
                        "userId"
                );

        if (userId <= 0) {

            userId =
                    getSessionInt(
                            session,
                            "user_id"
                    );
        }

        if (userId > 0) {

            return userId;
        }

        if (session == null) {
            return 0;
        }

        Object loggedUser =
                session.getAttribute("loggedUser");

        if (loggedUser == null) {
            return 0;
        }

        Object value =
                getObjectValue(
                        loggedUser,
                        "getUserId"
                );

        if (value == null) {

            value =
                    getObjectValue(
                            loggedUser,
                            "getId"
                    );
        }

        if (value == null) {
            return 0;
        }

        try {

            userId =
                    Integer.parseInt(
                            value.toString()
                    );

            session.setAttribute(
                    "userId",
                    userId
            );

            return userId;

        } catch (Exception e) {

            return 0;
        }
    }

    private Object getObjectValue(Object object,
                                  String methodName) {

        if (object == null
                || methodName == null) {

            return null;
        }

        try {

            return object
                    .getClass()
                    .getMethod(methodName)
                    .invoke(object);

        } catch (Exception e) {

            return null;
        }
    }

    private int getFarmerIdByUserId(int userId) {

        if (userId <= 0) {
            return 0;
        }

        String sql =
                "SELECT farmer_id "
                + "FROM farmers "
                + "WHERE user_id = ? "
                + "LIMIT 1";

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            ps.setInt(1, userId);

            try (ResultSet rs =
                         ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt(
                            "farmer_id"
                    );
                }
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }

    // =========================================================
    // ORDER STATUS HELPERS
    // =========================================================

    private int getOrderIdByOrderItemId(
            int orderItemId) {

        String sql =
                "SELECT order_id "
                + "FROM order_items "
                + "WHERE order_item_id = ? "
                + "LIMIT 1";

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            ps.setInt(1, orderItemId);

            try (ResultSet rs =
                         ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt(
                            "order_id"
                    );
                }
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }

    private void recalculateOrderStatus(
            int orderId) {

        int totalItems = getCount(
                "SELECT COUNT(*) "
                + "FROM order_items "
                + "WHERE order_id = ?",
                orderId
        );

        int pendingItems = getCount(
                "SELECT COUNT(*) "
                + "FROM order_items "
                + "WHERE order_id = ? "
                + "AND item_status = 'PENDING'",
                orderId
        );

        int acceptedItems = getCount(
                "SELECT COUNT(*) "
                + "FROM order_items "
                + "WHERE order_id = ? "
                + "AND item_status = 'ACCEPTED'",
                orderId
        );

        int rejectedItems = getCount(
                "SELECT COUNT(*) "
                + "FROM order_items "
                + "WHERE order_id = ? "
                + "AND item_status = 'REJECTED'",
                orderId
        );

        int deliveredItems = getCount(
                "SELECT COUNT(*) "
                + "FROM order_items "
                + "WHERE order_id = ? "
                + "AND item_status = 'DELIVERED'",
                orderId
        );

        String orderStatus;

        if (totalItems > 0
                && rejectedItems == totalItems) {

            orderStatus = "REJECTED";

        } else if (totalItems > 0
                && deliveredItems == totalItems) {

            orderStatus = "DELIVERED";

        } else if (deliveredItems > 0) {

            orderStatus = "OUT_FOR_DELIVERY";

        } else if (acceptedItems > 0) {

            orderStatus = "ACCEPTED";

        } else if (pendingItems > 0) {

            orderStatus = "PENDING";

        } else {

            orderStatus = "PENDING";
        }

        executeUpdate(
                "UPDATE orders "
                + "SET order_status = ? "
                + "WHERE order_id = ?",
                orderStatus,
                orderId
        );
    }

    // =========================================================
    // PRODUCT DELETE HELPERS
    // =========================================================

    private void deleteRowsByProductId(Connection con,
                                       String tableName,
                                       int productId)
            throws Exception {

        if (con == null
                || isEmpty(tableName)
                || productId <= 0) {

            return;
        }

        if (!tableExists(
                con,
                tableName
        )) {

            return;
        }

        if (!columnExists(
                con,
                tableName,
                "product_id"
        )) {

            return;
        }

        String sql =
                "DELETE FROM "
                + tableName
                + " WHERE product_id = ?";

        try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            ps.executeUpdate();
        }
    }

    private boolean tableExists(Connection con,
                                String tableName) {

        if (con == null
                || isEmpty(tableName)) {

            return false;
        }

        String sql =
                "SELECT COUNT(*) AS total "
                + "FROM information_schema.tables "
                + "WHERE table_schema = DATABASE() "
                + "AND table_name = ?";

        try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setString(
                    1,
                    tableName.trim()
            );

            try (ResultSet rs =
                         ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt("total") > 0;
                }
            }

        } catch (Exception e) {

            System.out.println(
                    "Table check error: "
                    + e.getMessage()
            );

            e.printStackTrace();
        }

        return false;
    }

    private boolean columnExists(Connection con,
                                 String tableName,
                                 String columnName) {

        if (con == null
                || isEmpty(tableName)
                || isEmpty(columnName)) {

            return false;
        }

        String sql =
                "SELECT COUNT(*) AS total "
                + "FROM information_schema.columns "
                + "WHERE table_schema = DATABASE() "
                + "AND table_name = ? "
                + "AND column_name = ?";

        try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setString(
                    1,
                    tableName.trim()
            );

            ps.setString(
                    2,
                    columnName.trim()
            );

            try (ResultSet rs =
                         ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt("total") > 0;
                }
            }

        } catch (Exception e) {

            System.out.println(
                    "Column check error: "
                    + e.getMessage()
            );

            e.printStackTrace();
        }

        return false;
    }

    private void deleteProductImageFiles(
            List<String> imagePaths) {

        if (imagePaths == null
                || imagePaths.isEmpty()) {

            return;
        }

        for (String imagePath : imagePaths) {

            if (isEmpty(imagePath)) {
                continue;
            }

            try {

                String cleanPath =
                        imagePath.trim()
                                .replace("\\", "/");

                while (cleanPath.startsWith("/")) {

                    cleanPath =
                            cleanPath.substring(1);
                }

                /*
                 * Try deployed web application's
                 * assets/uploads/products folder.
                 */
                String realPath =
                        getServletContext()
                                .getRealPath(
                                        "/"
                                        + cleanPath
                                );

                if (realPath != null) {

                    File imageFile =
                            new File(realPath);

                    if (imageFile.exists()
                            && imageFile.isFile()) {

                        boolean deleted =
                                imageFile.delete();

                        System.out.println(
                                "Deleted product image: "
                                + imageFile.getAbsolutePath()
                                + " -> "
                                + deleted
                        );

                        if (deleted) {
                            continue;
                        }
                    }
                }

                /*
                 * Fallback folder used by
                 * saveProductImages().
                 */
                String fileName =
                        new File(cleanPath)
                                .getName();

                File fallbackFile =
                        new File(
                                System.getProperty(
                                        "user.home"
                                )
                                + File.separator
                                + "AgriLinkLKUploads"
                                + File.separator
                                + "products"
                                + File.separator
                                + fileName
                        );

                if (fallbackFile.exists()
                        && fallbackFile.isFile()) {

                    boolean deleted =
                            fallbackFile.delete();

                    System.out.println(
                            "Deleted fallback image: "
                            + fallbackFile.getAbsolutePath()
                            + " -> "
                            + deleted
                    );
                }

            } catch (Exception e) {

                System.out.println(
                        "Image delete error: "
                        + e.getMessage()
                );

                e.printStackTrace();
            }
        }
    }

    // =========================================================
    // CATEGORY HELPERS
    // =========================================================

    private List<Map<String, Object>>
            getActiveCategories() {

        String sql =
                "SELECT "
                + "category_id, "
                + "category_name, "
                + "description, "
                + "status "
                + "FROM categories "
                + "WHERE status = 'ACTIVE' "
                + "ORDER BY category_name ASC";

        return getList(sql);
    }

    // =========================================================
    // DATABASE HELPERS
    // =========================================================

    private Map<String, Object> getSingleRow(
            String sql,
            Object... params) {

        List<Map<String, Object>> list =
                getList(sql, params);

        if (list.isEmpty()) {

            return new HashMap<String, Object>();
        }

        return list.get(0);
    }

    private List<Map<String, Object>> getList(
            String sql,
            Object... params) {

        List<Map<String, Object>> list =
                new ArrayList<Map<String, Object>>();

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            setParameters(
                    ps,
                    params
            );

            try (ResultSet rs =
                         ps.executeQuery()) {

                ResultSetMetaData metaData =
                        rs.getMetaData();

                int columnCount =
                        metaData.getColumnCount();

                while (rs.next()) {

                    Map<String, Object> row =
                            new HashMap<String, Object>();

                    for (int i = 1;
                         i <= columnCount;
                         i++) {

                        String columnName =
                                metaData.getColumnLabel(i);

                        row.put(
                                columnName,
                                rs.getObject(i)
                        );
                    }

                    list.add(row);
                }
            }

        } catch (Exception e) {

            System.out.println(
                    "SQL Error: "
                    + e.getMessage()
            );

            System.out.println(
                    "SQL: "
                    + sql
            );

            e.printStackTrace();
        }

        return list;
    }

    private int getCount(
            String sql,
            Object... params) {

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            setParameters(
                    ps,
                    params
            );

            try (ResultSet rs =
                         ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt(1);
                }
            }

        } catch (Exception e) {

            System.out.println(
                    "SQL Count Error: "
                    + e.getMessage()
            );

            e.printStackTrace();
        }

        return 0;
    }

    private double getDouble(
            String sql,
            Object... params) {

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            setParameters(
                    ps,
                    params
            );

            try (ResultSet rs =
                         ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getDouble(1);
                }
            }

        } catch (Exception e) {

            System.out.println(
                    "SQL Double Error: "
                    + e.getMessage()
            );

            e.printStackTrace();
        }

        return 0.0;
    }

    private boolean executeUpdate(
            String sql,
            Object... params) {

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            setParameters(
                    ps,
                    params
            );

            return ps.executeUpdate() > 0;

        } catch (Exception e) {

            System.out.println(
                    "SQL Update Error: "
                    + e.getMessage()
            );

            System.out.println(
                    "SQL: "
                    + sql
            );

            e.printStackTrace();
        }

        return false;
    }

    private void setParameters(
            PreparedStatement ps,
            Object... params)
            throws Exception {

        if (params == null) {
            return;
        }

        for (int i = 0;
             i < params.length;
             i++) {

            Object value =
                    params[i];

            if (value == null) {

                ps.setNull(
                        i + 1,
                        java.sql.Types.NULL
                );

            } else if (value instanceof Integer) {

                ps.setInt(
                        i + 1,
                        ((Integer) value).intValue()
                );

            } else if (value instanceof Double) {

                ps.setDouble(
                        i + 1,
                        ((Double) value).doubleValue()
                );

            } else if (value instanceof Float) {

                ps.setFloat(
                        i + 1,
                        ((Float) value).floatValue()
                );

            } else if (value instanceof Long) {

                ps.setLong(
                        i + 1,
                        ((Long) value).longValue()
                );

            } else {

                ps.setString(
                        i + 1,
                        String.valueOf(value)
                );
            }
        }
    }

    // =========================================================
    // PARAMETER HELPERS
    // =========================================================

    private int getIntParameter(
            HttpServletRequest request,
            String name) {

        try {

            String value =
                    request.getParameter(name);

            if (value == null
                    || value.trim().isEmpty()) {

                return 0;
            }

            return Integer.parseInt(
                    value.trim()
            );

        } catch (Exception e) {

            return 0;
        }
    }

    private double getDoubleParameter(
            HttpServletRequest request,
            String name) {

        try {

            String value =
                    request.getParameter(name);

            if (value == null
                    || value.trim().isEmpty()) {

                return 0.0;
            }

            return Double.parseDouble(
                    value.trim()
            );

        } catch (Exception e) {

            return 0.0;
        }
    }

    private Double getDoubleParameterObject(
            HttpServletRequest request,
            String name) {

        try {

            String value =
                    request.getParameter(name);

            if (value == null
                    || value.trim().isEmpty()) {

                return null;
            }

            return Double.parseDouble(
                    value.trim()
            );

        } catch (Exception e) {

            return null;
        }
    }

    private int getSessionInt(
            HttpSession session,
            String name) {

        try {

            if (session == null) {
                return 0;
            }

            Object value =
                    session.getAttribute(name);

            if (value == null) {
                return 0;
            }

            if (value instanceof Integer) {

                return ((Integer) value)
                        .intValue();
            }

            return Integer.parseInt(
                    value.toString()
            );

        } catch (Exception e) {

            return 0;
        }
    }

    private String trimOrNull(
            String value) {

        if (value == null
                || value.trim().isEmpty()) {

            return null;
        }

        return value.trim();
    }

    private boolean isEmpty(
            String value) {

        return value == null
                || value.trim().isEmpty();
    }

    // =========================================================
    // VALIDATION HELPERS
    // =========================================================

    private boolean isValidOrderItemStatus(
            String status) {

        if (status == null) {
            return false;
        }

        status =
                status.trim().toUpperCase();

        return status.equals("PENDING")
                || status.equals("ACCEPTED")
                || status.equals("REJECTED")
                || status.equals("DELIVERED");
    }

    private boolean isValidProductStatus(
            String status) {

        if (status == null) {
            return false;
        }

        status =
                status.trim().toUpperCase();

        return status.equals("ACTIVE")
                || status.equals("OUT_OF_STOCK")
                || status.equals("PENDING");
    }
}