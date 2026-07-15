package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/officer")
public class OfficerServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!isOfficerLogged(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "dashboard";
        }

        action = action.trim();

        try {
            if ("dashboard".equalsIgnoreCase(action)) {
                showDashboard(request, response);

            } else if ("farmers".equalsIgnoreCase(action)) {
                showFarmers(request, response);

            } else if ("farmerDetails".equalsIgnoreCase(action)) {
                showFarmerDetails(request, response);

            } else if ("products".equalsIgnoreCase(action)) {
                showProducts(request, response);

            } else if ("productDetails".equalsIgnoreCase(action)) {
                showProductDetails(request, response);

            } else if ("approveProduct".equalsIgnoreCase(action)) {
                updateProductStatus(request, response, "ACTIVE");

            } else if ("rejectProduct".equalsIgnoreCase(action)) {
                updateProductStatus(request, response, "REJECTED");

            } else if ("pendingProduct".equalsIgnoreCase(action)) {
                updateProductStatus(request, response, "PENDING");

            } else if ("qualityInspections".equalsIgnoreCase(action)) {
                showQualityInspections(request, response);

            } else if ("addInspection".equalsIgnoreCase(action)) {
                showAddInspection(request, response);

            } else if ("marketPrices".equalsIgnoreCase(action)) {
                showMarketPrices(request, response);

            } else if ("deleteMarketPrice".equalsIgnoreCase(action)) {
                deleteMarketPrice(request, response);

            } else if ("notifications".equalsIgnoreCase(action)) {
                showNotifications(request, response);

            } else if ("readNotification".equalsIgnoreCase(action)) {
                markNotificationRead(request, response);

            } else if ("profile".equalsIgnoreCase(action)) {
                showProfile(request, response);

            } else {
                showDashboard(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath()
                    + "/officer?action=dashboard&error=server");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!isOfficerLogged(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "";
        }

        action = action.trim();

        try {
            if ("saveInspection".equalsIgnoreCase(action)) {
                saveInspection(request, response);

            } else if ("updateInspection".equalsIgnoreCase(action)) {
                updateInspection(request, response);

            } else if ("saveMarketPrice".equalsIgnoreCase(action)) {
                saveMarketPrice(request, response);

            } else if ("updateMarketPrice".equalsIgnoreCase(action)) {
                updateMarketPrice(request, response);

            } else if ("updateProductStatus".equalsIgnoreCase(action)) {
                String status = request.getParameter("status");
                updateProductStatus(request, response, status);

            } else if ("updateProfile".equalsIgnoreCase(action)) {
                updateProfile(request, response);

            } else {
                response.sendRedirect(request.getContextPath()
                        + "/officer?action=dashboard");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath()
                    + "/officer?action=dashboard&error=server");
        }
    }

    private boolean isOfficerLogged(HttpServletRequest request,
                                    HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        Object roleObj = session.getAttribute("role");
        String role = roleObj == null ? "" : roleObj.toString();

        if (!"AGRI_OFFICER".equalsIgnoreCase(role)
                && !"OFFICER".equalsIgnoreCase(role)
                && !"ADMIN".equalsIgnoreCase(role)) {

            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        return true;
    }

    private void showDashboard(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("totalFarmers", getTotalFarmers());
        request.setAttribute("activeFarmers", getActiveFarmers());

        request.setAttribute("totalProducts", getCount("products"));
        request.setAttribute("pendingProducts", getProductStatusCount("PENDING"));
        request.setAttribute("approvedProducts", getApprovedProductCount());
        request.setAttribute("rejectedProducts", getProductStatusCount("REJECTED"));
        request.setAttribute("lowStockProducts", getLowStockProductCount());

        request.setAttribute("totalInspections", getCount("quality_inspections"));
        request.setAttribute("pendingInspections", getInspectionStatusCount("PENDING"));
        request.setAttribute("passedInspections", getInspectionStatusCount("PASSED"));
        request.setAttribute("failedInspections", getInspectionStatusCount("FAILED"));
        request.setAttribute("todayInspections", getTodayInspectionCount());

        request.setAttribute("totalMarketPrices", getCount("market_prices"));
        request.setAttribute("notifications", getUnreadNotificationCount(request));

        request.setAttribute("recentProductList", getRecentProducts(8));
        request.setAttribute("recentInspectionList", getRecentInspections(6));
        request.setAttribute("marketPriceList", getRecentMarketPrices(6));

        request.getRequestDispatcher("/officer/dashboard.jsp").forward(request, response);
    }

    private void showFarmers(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        String status = trim(request.getParameter("status"));

        List<Map<String, Object>> farmerList = new ArrayList<Map<String, Object>>();

        if (tableExists("farmers")) {
            String sql = "SELECT "
                    + "f.farmer_id, "
                    + "f.user_id, "
                    + "u.full_name AS farmer_name, "
                    + "u.email, "
                    + "u.phone, "
                    + "u.status, "
                    + "u.created_at, "
                    + "(SELECT COUNT(*) FROM products p WHERE p.farmer_id = f.farmer_id) AS total_products "
                    + "FROM farmers f "
                    + "LEFT JOIN users u ON f.user_id = u.user_id "
                    + "WHERE 1=1 ";

            List<Object> params = new ArrayList<Object>();

            if (!keyword.isEmpty()) {
                sql += "AND (u.full_name LIKE ? OR u.email LIKE ? OR u.phone LIKE ?) ";
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            if (!status.isEmpty()) {
                sql += "AND u.status = ? ";
                params.add(status);
            }

            sql += "ORDER BY u.created_at DESC";

            farmerList = getList(sql, params.toArray());

        } else {
            String sql = "SELECT "
                    + "user_id AS farmer_id, "
                    + "user_id, "
                    + "full_name AS farmer_name, "
                    + "email, "
                    + "phone, "
                    + "status, "
                    + "created_at, "
                    + "0 AS total_products "
                    + "FROM users "
                    + "WHERE role = 'FARMER' ";

            List<Object> params = new ArrayList<Object>();

            if (!keyword.isEmpty()) {
                sql += "AND (full_name LIKE ? OR email LIKE ? OR phone LIKE ?) ";
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            if (!status.isEmpty()) {
                sql += "AND status = ? ";
                params.add(status);
            }

            sql += "ORDER BY created_at DESC";

            farmerList = getList(sql, params.toArray());
        }

        request.setAttribute("farmerList", farmerList);
        request.getRequestDispatcher("/officer/farmers.jsp").forward(request, response);
    }

    private void showFarmerDetails(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        int farmerId = getInt(request.getParameter("farmerId"));

        Map<String, Object> farmer = new LinkedHashMap<String, Object>();
        List<Map<String, Object>> productList = new ArrayList<Map<String, Object>>();

        if (farmerId > 0 && tableExists("farmers")) {
            farmer = getSingleRow(
                    "SELECT "
                    + "f.farmer_id, "
                    + "f.user_id, "
                    + "u.full_name AS farmer_name, "
                    + "u.email, "
                    + "u.phone, "
                    + "u.status, "
                    + "u.created_at "
                    + "FROM farmers f "
                    + "LEFT JOIN users u ON f.user_id = u.user_id "
                    + "WHERE f.farmer_id = ?",
                    farmerId
            );

            productList = getList(
                    "SELECT "
                    + "p.product_id, "
                    + "p.product_name, "
                    + "p.description, "
                    + "p.unit_type, "
                    + "p.price, "
                    + "p.quantity, "
                    + "p.reorder_level, "
                    + "p.status, "
                    + "p.created_at, "
                    + "c.category_name "
                    + "FROM products p "
                    + "LEFT JOIN categories c ON p.category_id = c.category_id "
                    + "WHERE p.farmer_id = ? "
                    + "ORDER BY p.created_at DESC",
                    farmerId
            );
        }

        request.setAttribute("farmer", farmer);
        request.setAttribute("productList", productList);
        request.getRequestDispatcher("/officer/farmer-details.jsp").forward(request, response);
    }

    private void showProducts(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        String status = trim(request.getParameter("status"));
        String categoryId = trim(request.getParameter("categoryId"));

        String sql = "SELECT "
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
                + getFarmerNameSelect() + " AS farmer_name, "
                + "(SELECT pi.image_path FROM product_images pi "
                + "WHERE pi.product_id = p.product_id "
                + "ORDER BY pi.is_primary DESC, pi.is_main DESC, pi.image_id ASC LIMIT 1) AS primary_image_path "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + getFarmerJoinSql()
                + "WHERE 1=1 ";

        List<Object> params = new ArrayList<Object>();

        if (!keyword.isEmpty()) {
            sql += "AND (p.product_name LIKE ? OR p.description LIKE ? OR c.category_name LIKE ?) ";
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }

        if (!status.isEmpty()) {
            sql += "AND p.status = ? ";
            params.add(status);
        }

        if (!categoryId.isEmpty()) {
            sql += "AND p.category_id = ? ";
            params.add(getInt(categoryId));
        }

        sql += "ORDER BY p.created_at DESC";

        request.setAttribute("productList", getList(sql, params.toArray()));
        request.setAttribute("categoryList", getCategoryList());

        request.getRequestDispatcher("/officer/products.jsp").forward(request, response);
    }

    private void showProductDetails(HttpServletRequest request,
                                    HttpServletResponse response)
            throws ServletException, IOException {

        int productId = getInt(request.getParameter("productId"));

        Map<String, Object> product = getSingleRow(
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
                + getFarmerNameSelect() + " AS farmer_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + getFarmerJoinSql()
                + "WHERE p.product_id = ?",
                productId
        );

        List<Map<String, Object>> imageList = getList(
                "SELECT image_id, product_id, image_path, is_main, is_primary, uploaded_at "
                + "FROM product_images "
                + "WHERE product_id = ? "
                + "ORDER BY is_primary DESC, is_main DESC, image_id ASC",
                productId
        );

        List<Map<String, Object>> inspectionList = new ArrayList<Map<String, Object>>();

        if (tableExists("quality_inspections")) {
            inspectionList = getList(
                    "SELECT "
                    + "qi.inspection_id, "
                    + "qi.product_id, "
                    + "qi.officer_id, "
                    + "qi.inspection_result, "
                    + "qi.quality_grade, "
                    + "qi.notes, "
                    + "qi.recommended_action, "
                    + "qi.created_at, "
                    + "u.full_name AS officer_name "
                    + "FROM quality_inspections qi "
                    + "LEFT JOIN users u ON qi.officer_id = u.user_id "
                    + "WHERE qi.product_id = ? "
                    + "ORDER BY qi.created_at DESC",
                    productId
            );
        }

        request.setAttribute("product", product);
        request.setAttribute("imageList", imageList);
        request.setAttribute("inspectionList", inspectionList);

        request.getRequestDispatcher("/officer/product-details.jsp").forward(request, response);
    }

    private void showQualityInspections(HttpServletRequest request,
                                        HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        String result = trim(request.getParameter("result"));

        List<Map<String, Object>> inspectionList = new ArrayList<Map<String, Object>>();

        if (tableExists("quality_inspections")) {
            String sql = "SELECT "
                    + "qi.inspection_id, "
                    + "qi.product_id, "
                    + "qi.officer_id, "
                    + "qi.inspection_result, "
                    + "qi.quality_grade, "
                    + "qi.notes, "
                    + "qi.recommended_action, "
                    + "qi.created_at, "
                    + "p.product_name, "
                    + "p.unit_type, "
                    + "p.price, "
                    + "p.quantity, "
                    + getFarmerNameSelect() + " AS farmer_name, "
                    + "u.full_name AS officer_name "
                    + "FROM quality_inspections qi "
                    + "LEFT JOIN products p ON qi.product_id = p.product_id "
                    + getFarmerJoinSql()
                    + "LEFT JOIN users u ON qi.officer_id = u.user_id "
                    + "WHERE 1=1 ";

            List<Object> params = new ArrayList<Object>();

            if (!keyword.isEmpty()) {
                sql += "AND (p.product_name LIKE ? OR qi.notes LIKE ? OR qi.quality_grade LIKE ?) ";
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            if (!result.isEmpty()) {
                sql += "AND qi.inspection_result = ? ";
                params.add(result);
            }

            sql += "ORDER BY qi.created_at DESC";

            inspectionList = getList(sql, params.toArray());
        }

        request.setAttribute("inspectionList", inspectionList);
        request.getRequestDispatcher("/officer/quality-inspections.jsp").forward(request, response);
    }

    private void showAddInspection(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("productList", getAllProductsForSelect());
        request.getRequestDispatcher("/officer/add-inspection.jsp").forward(request, response);
    }

    private void saveInspection(HttpServletRequest request,
                                HttpServletResponse response)
            throws IOException {

        if (!tableExists("quality_inspections")) {
            response.sendRedirect(request.getContextPath()
                    + "/officer?action=qualityInspections&error=missingTable");
            return;
        }

        int productId = getInt(request.getParameter("productId"));
        String inspectionResult = trim(request.getParameter("inspectionResult"));
        String qualityGrade = trim(request.getParameter("qualityGrade"));
        String notes = trim(request.getParameter("notes"));
        String recommendedAction = trim(request.getParameter("recommendedAction"));

        if (inspectionResult.isEmpty()) {
            inspectionResult = "PENDING";
        }

        int officerId = getLoggedUserId(request);

        executeUpdate(
                "INSERT INTO quality_inspections "
                + "(product_id, officer_id, inspection_result, quality_grade, notes, recommended_action, created_at) "
                + "VALUES (?, ?, ?, ?, ?, ?, NOW())",
                productId,
                officerId,
                inspectionResult,
                qualityGrade,
                notes,
                recommendedAction
        );

        if ("PASSED".equalsIgnoreCase(inspectionResult)) {
            executeUpdate("UPDATE products SET status = 'ACTIVE' WHERE product_id = ?", productId);
        } else if ("FAILED".equalsIgnoreCase(inspectionResult)
                || "REJECTED".equalsIgnoreCase(inspectionResult)) {
            executeUpdate("UPDATE products SET status = 'REJECTED' WHERE product_id = ?", productId);
        }

        response.sendRedirect(request.getContextPath()
                + "/officer?action=qualityInspections&success=save");
    }

    private void updateInspection(HttpServletRequest request,
                                  HttpServletResponse response)
            throws IOException {

        if (!tableExists("quality_inspections")) {
            response.sendRedirect(request.getContextPath()
                    + "/officer?action=qualityInspections&error=missingTable");
            return;
        }

        int inspectionId = getInt(request.getParameter("inspectionId"));
        String inspectionResult = trim(request.getParameter("inspectionResult"));
        String qualityGrade = trim(request.getParameter("qualityGrade"));
        String notes = trim(request.getParameter("notes"));
        String recommendedAction = trim(request.getParameter("recommendedAction"));

        executeUpdate(
                "UPDATE quality_inspections "
                + "SET inspection_result = ?, quality_grade = ?, notes = ?, recommended_action = ? "
                + "WHERE inspection_id = ?",
                inspectionResult,
                qualityGrade,
                notes,
                recommendedAction,
                inspectionId
        );

        response.sendRedirect(request.getContextPath()
                + "/officer?action=qualityInspections&success=update");
    }

    private void showMarketPrices(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));

        List<Map<String, Object>> marketPriceList = new ArrayList<Map<String, Object>>();

        if (tableExists("market_prices")) {
            String sql = "SELECT "
                    + "mp.price_id, "
                    + "mp.product_id, "
                    + "mp.category_id, "
                    + "mp.product_name, "
                    + "mp.unit_type, "
                    + "mp.market_price, "
                    + "mp.market_location, "
                    + "mp.price_date, "
                    + "mp.notes, "
                    + "mp.created_at, "
                    + "c.category_name "
                    + "FROM market_prices mp "
                    + "LEFT JOIN categories c ON mp.category_id = c.category_id "
                    + "WHERE 1=1 ";

            List<Object> params = new ArrayList<Object>();

            if (!keyword.isEmpty()) {
                sql += "AND (mp.product_name LIKE ? OR mp.market_location LIKE ? OR c.category_name LIKE ?) ";
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            sql += "ORDER BY mp.price_date DESC, mp.created_at DESC";

            marketPriceList = getList(sql, params.toArray());
        }

        request.setAttribute("marketPriceList", marketPriceList);
        request.setAttribute("productList", getAllProductsForSelect());
        request.setAttribute("categoryList", getCategoryList());

        request.getRequestDispatcher("/officer/market-prices.jsp").forward(request, response);
    }

    private void saveMarketPrice(HttpServletRequest request,
                                 HttpServletResponse response)
            throws IOException {

        if (!tableExists("market_prices")) {
            response.sendRedirect(request.getContextPath()
                    + "/officer?action=marketPrices&error=missingTable");
            return;
        }

        int productId = getInt(request.getParameter("productId"));
        int categoryId = getInt(request.getParameter("categoryId"));
        String productName = trim(request.getParameter("productName"));
        String unitType = trim(request.getParameter("unitType"));
        double marketPrice = getDouble(request.getParameter("marketPrice"));
        String marketLocation = trim(request.getParameter("marketLocation"));
        String priceDateText = trim(request.getParameter("priceDate"));
        String notes = trim(request.getParameter("notes"));

        if (productName.isEmpty() && productId > 0) {
            Map<String, Object> product = getSingleRow(
                    "SELECT product_name, category_id, unit_type FROM products WHERE product_id = ?",
                    productId
            );

            productName = objectToString(product.get("product_name"));

            if (categoryId <= 0) {
                categoryId = getIntObject(product.get("category_id"));
            }

            if (unitType.isEmpty()) {
                unitType = objectToString(product.get("unit_type"));
            }
        }

        Date priceDate = null;

        try {
            if (!priceDateText.isEmpty()) {
                priceDate = Date.valueOf(priceDateText);
            }
        } catch (Exception e) {
            priceDate = null;
        }

        executeUpdate(
                "INSERT INTO market_prices "
                + "(product_id, category_id, product_name, unit_type, market_price, market_location, price_date, notes, created_at) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())",
                productId,
                categoryId,
                productName,
                unitType,
                marketPrice,
                marketLocation,
                priceDate,
                notes
        );

        response.sendRedirect(request.getContextPath()
                + "/officer?action=marketPrices&success=save");
    }

    private void updateMarketPrice(HttpServletRequest request,
                                   HttpServletResponse response)
            throws IOException {

        if (!tableExists("market_prices")) {
            response.sendRedirect(request.getContextPath()
                    + "/officer?action=marketPrices&error=missingTable");
            return;
        }

        int priceId = getInt(request.getParameter("priceId"));
        int productId = getInt(request.getParameter("productId"));
        int categoryId = getInt(request.getParameter("categoryId"));
        String productName = trim(request.getParameter("productName"));
        String unitType = trim(request.getParameter("unitType"));
        double marketPrice = getDouble(request.getParameter("marketPrice"));
        String marketLocation = trim(request.getParameter("marketLocation"));
        String priceDateText = trim(request.getParameter("priceDate"));
        String notes = trim(request.getParameter("notes"));

        Date priceDate = null;

        try {
            if (!priceDateText.isEmpty()) {
                priceDate = Date.valueOf(priceDateText);
            }
        } catch (Exception e) {
            priceDate = null;
        }

        executeUpdate(
                "UPDATE market_prices "
                + "SET product_id = ?, category_id = ?, product_name = ?, unit_type = ?, "
                + "market_price = ?, market_location = ?, price_date = ?, notes = ? "
                + "WHERE price_id = ?",
                productId,
                categoryId,
                productName,
                unitType,
                marketPrice,
                marketLocation,
                priceDate,
                notes,
                priceId
        );

        response.sendRedirect(request.getContextPath()
                + "/officer?action=marketPrices&success=update");
    }

    private void deleteMarketPrice(HttpServletRequest request,
                                   HttpServletResponse response)
            throws IOException {

        int priceId = getInt(request.getParameter("priceId"));

        if (priceId > 0 && tableExists("market_prices")) {
            executeUpdate("DELETE FROM market_prices WHERE price_id = ?", priceId);
        }

        response.sendRedirect(request.getContextPath()
                + "/officer?action=marketPrices&success=delete");
    }

    private void showNotifications(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        List<Map<String, Object>> notificationList = new ArrayList<Map<String, Object>>();

        if (tableExists("notifications")) {
            int userId = getLoggedUserId(request);

            notificationList = getList(
                    "SELECT "
                    + "notification_id, "
                    + "user_id, "
                    + "title, "
                    + "message, "
                    + "notification_type, "
                    + "status, "
                    + "created_at "
                    + "FROM notifications "
                    + "WHERE user_id = ? OR user_id IS NULL "
                    + "ORDER BY created_at DESC",
                    userId
            );
        }

        request.setAttribute("notificationList", notificationList);
        request.getRequestDispatcher("/officer/notifications.jsp").forward(request, response);
    }

    private void markNotificationRead(HttpServletRequest request,
                                      HttpServletResponse response)
            throws IOException {

        int notificationId = getInt(request.getParameter("notificationId"));

        if (notificationId > 0 && tableExists("notifications")) {
            executeUpdate(
                    "UPDATE notifications SET status = 'READ' WHERE notification_id = ?",
                    notificationId
            );
        }

        response.sendRedirect(request.getContextPath()
                + "/officer?action=notifications&success=read");
    }

    private void showProfile(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        int userId = getLoggedUserId(request);

        Map<String, Object> profile = getSingleRow(
                "SELECT user_id, full_name, email, phone, role, status, created_at "
                + "FROM users WHERE user_id = ?",
                userId
        );

        request.setAttribute("profile", profile);
        request.getRequestDispatcher("/officer/profile.jsp").forward(request, response);
    }

    private void updateProfile(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        int userId = getLoggedUserId(request);
        String fullName = trim(request.getParameter("fullName"));
        String email = trim(request.getParameter("email"));
        String phone = trim(request.getParameter("phone"));

        executeUpdate(
                "UPDATE users SET full_name = ?, email = ?, phone = ? WHERE user_id = ?",
                fullName,
                email,
                phone,
                userId
        );

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.setAttribute("fullName", fullName);
        }

        response.sendRedirect(request.getContextPath()
                + "/officer?action=profile&success=update");
    }

    private void updateProductStatus(HttpServletRequest request,
                                     HttpServletResponse response,
                                     String status)
            throws IOException {

        int productId = getInt(request.getParameter("productId"));

        if (status == null || status.trim().isEmpty()) {
            status = "PENDING";
        }

        status = status.trim().toUpperCase();

        if (productId > 0) {
            executeUpdate(
                    "UPDATE products SET status = ? WHERE product_id = ?",
                    status,
                    productId
            );
        }

        response.sendRedirect(request.getContextPath()
                + "/officer?action=products&success=status");
    }

    private int getTotalFarmers() {
        if (tableExists("farmers")) {
            return getSingleInt("SELECT COUNT(*) FROM farmers");
        }

        return getSingleInt("SELECT COUNT(*) FROM users WHERE role = 'FARMER'");
    }

    private int getActiveFarmers() {
        if (tableExists("farmers")) {
            return getSingleInt(
                    "SELECT COUNT(*) "
                    + "FROM farmers f "
                    + "LEFT JOIN users u ON f.user_id = u.user_id "
                    + "WHERE u.status = 'ACTIVE'"
            );
        }

        return getSingleInt(
                "SELECT COUNT(*) FROM users WHERE role = 'FARMER' AND status = 'ACTIVE'"
        );
    }

    private int getProductStatusCount(String status) {
        return getSingleInt("SELECT COUNT(*) FROM products WHERE status = ?", status);
    }

    private int getApprovedProductCount() {
        return getSingleInt(
                "SELECT COUNT(*) FROM products "
                + "WHERE status IN ('ACTIVE', 'APPROVED', 'AVAILABLE')"
        );
    }

    private int getLowStockProductCount() {
        return getSingleInt(
                "SELECT COUNT(*) FROM products "
                + "WHERE quantity <= reorder_level"
        );
    }

    private int getInspectionStatusCount(String status) {
        if (!tableExists("quality_inspections")) {
            return 0;
        }

        return getSingleInt(
                "SELECT COUNT(*) FROM quality_inspections WHERE inspection_result = ?",
                status
        );
    }

    private int getTodayInspectionCount() {
        if (!tableExists("quality_inspections")) {
            return 0;
        }

        return getSingleInt(
                "SELECT COUNT(*) FROM quality_inspections WHERE DATE(created_at) = CURDATE()"
        );
    }

    private int getUnreadNotificationCount(HttpServletRequest request) {
        if (!tableExists("notifications")) {
            return 0;
        }

        int userId = getLoggedUserId(request);

        return getSingleInt(
                "SELECT COUNT(*) FROM notifications "
                + "WHERE (user_id = ? OR user_id IS NULL) "
                + "AND status IN ('NEW', 'UNREAD')",
                userId
        );
    }

    private List<Map<String, Object>> getRecentProducts(int limit) {
        String sql = "SELECT "
                + "p.product_id, "
                + "p.product_name, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.status, "
                + "p.created_at, "
                + "c.category_name, "
                + getFarmerNameSelect() + " AS farmer_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + getFarmerJoinSql()
                + "ORDER BY p.created_at DESC "
                + "LIMIT ?";

        return getList(sql, limit);
    }

    private List<Map<String, Object>> getRecentInspections(int limit) {
        if (!tableExists("quality_inspections")) {
            return new ArrayList<Map<String, Object>>();
        }

        String sql = "SELECT "
                + "qi.inspection_id, "
                + "qi.product_id, "
                + "qi.inspection_result, "
                + "qi.quality_grade, "
                + "qi.created_at, "
                + "p.product_name "
                + "FROM quality_inspections qi "
                + "LEFT JOIN products p ON qi.product_id = p.product_id "
                + "ORDER BY qi.created_at DESC "
                + "LIMIT ?";

        return getList(sql, limit);
    }

    private List<Map<String, Object>> getRecentMarketPrices(int limit) {
        if (!tableExists("market_prices")) {
            return new ArrayList<Map<String, Object>>();
        }

        String sql = "SELECT "
                + "price_id, "
                + "product_id, "
                + "product_name, "
                + "unit_type, "
                + "market_price, "
                + "market_location, "
                + "price_date, "
                + "created_at "
                + "FROM market_prices "
                + "ORDER BY price_date DESC, created_at DESC "
                + "LIMIT ?";

        return getList(sql, limit);
    }

    private List<Map<String, Object>> getAllProductsForSelect() {
        String sql = "SELECT "
                + "p.product_id, "
                + "p.product_name, "
                + "p.category_id, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + getFarmerNameSelect() + " AS farmer_name "
                + "FROM products p "
                + getFarmerJoinSql()
                + "ORDER BY p.product_name ASC";

        return getList(sql);
    }

    private List<Map<String, Object>> getCategoryList() {
        if (!tableExists("categories")) {
            return new ArrayList<Map<String, Object>>();
        }

        return getList(
                "SELECT category_id, category_name, description, status, created_at "
                + "FROM categories "
                + "ORDER BY category_name ASC"
        );
    }

    private String getFarmerJoinSql() {
        if (tableExists("farmers")) {
            return "LEFT JOIN farmers f ON p.farmer_id = f.farmer_id "
                    + "LEFT JOIN users fu ON f.user_id = fu.user_id ";
        }

        return "LEFT JOIN users fu ON p.farmer_id = fu.user_id ";
    }

    private String getFarmerNameSelect() {
        return "COALESCE(fu.full_name, 'Farmer')";
    }

    private int getCount(String tableName) {
        if (!tableExists(tableName)) {
            return 0;
        }

        return getSingleInt("SELECT COUNT(*) FROM " + tableName);
    }

    private boolean tableExists(String tableName) {
        Connection con = null;
        ResultSet rs = null;

        try {
            con = getConnection();

            rs = con.getMetaData().getTables(
                    con.getCatalog(),
                    null,
                    tableName,
                    null
            );

            if (rs.next()) {
                return true;
            }

            close(rs);
            rs = null;

            rs = con.getMetaData().getTables(
                    con.getCatalog(),
                    null,
                    tableName.toUpperCase(),
                    null
            );

            return rs.next();

        } catch (Exception e) {
            return false;

        } finally {
            close(rs);
            close(con);
        }
    }

    private int getSingleInt(String sql, Object... params) {
        Object value = getSingleValue(sql, params);
        return getIntObject(value);
    }

    private Object getSingleValue(String sql, Object... params) {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = getConnection();
            ps = con.prepareStatement(sql);
            setParams(ps, params);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getObject(1);
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return null;
    }

    private Map<String, Object> getSingleRow(String sql, Object... params) {
        List<Map<String, Object>> list = getList(sql, params);

        if (list.isEmpty()) {
            return new LinkedHashMap<String, Object>();
        }

        return list.get(0);
    }

    private List<Map<String, Object>> getList(String sql, Object... params) {
        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = getConnection();
            ps = con.prepareStatement(sql);
            setParams(ps, params);
            rs = ps.executeQuery();

            ResultSetMetaData meta = rs.getMetaData();
            int columnCount = meta.getColumnCount();

            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<String, Object>();

                for (int i = 1; i <= columnCount; i++) {
                    String label = meta.getColumnLabel(i);

                    if (label == null || label.trim().isEmpty()) {
                        label = meta.getColumnName(i);
                    }

                    row.put(label, rs.getObject(i));
                }

                list.add(row);
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return list;
    }

    private int executeUpdate(String sql, Object... params) {
        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = getConnection();
            ps = con.prepareStatement(sql);
            setParams(ps, params);
            return ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            close(ps);
            close(con);
        }

        return 0;
    }

    private void setParams(PreparedStatement ps, Object... params)
            throws SQLException {

        if (params == null) {
            return;
        }

        for (int i = 0; i < params.length; i++) {
            ps.setObject(i + 1, params[i]);
        }
    }

    private int getLoggedUserId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return 0;
        }

        Object userIdObj = session.getAttribute("userId");

        if (userIdObj == null) {
            userIdObj = session.getAttribute("loggedUserId");
        }

        if (userIdObj == null) {
            Object loggedUser = session.getAttribute("loggedUser");

            if (loggedUser instanceof Map) {
                Object id = ((Map) loggedUser).get("user_id");

                if (id == null) {
                    id = ((Map) loggedUser).get("userId");
                }

                return getIntObject(id);
            }
        }

        return getIntObject(userIdObj);
    }

    private int getInt(String value) {
        try {
            if (value == null || value.trim().isEmpty()) {
                return 0;
            }

            return Integer.parseInt(value.trim());

        } catch (Exception e) {
            return 0;
        }
    }

    private int getIntObject(Object value) {
        try {
            if (value == null) {
                return 0;
            }

            if (value instanceof Number) {
                return ((Number) value).intValue();
            }

            return Integer.parseInt(value.toString());

        } catch (Exception e) {
            return 0;
        }
    }

    private double getDouble(String value) {
        try {
            if (value == null || value.trim().isEmpty()) {
                return 0.0;
            }

            return Double.parseDouble(value.trim());

        } catch (Exception e) {
            return 0.0;
        }
    }

    private String trim(String value) {
        if (value == null) {
            return "";
        }

        return value.trim();
    }

    private String objectToString(Object value) {
        if (value == null) {
            return "";
        }

        return value.toString();
    }

    private void close(ResultSet rs) {
        try {
            if (rs != null) {
                rs.close();
            }
        } catch (Exception e) {
            // Ignore close error.
        }
    }

    private void close(Statement st) {
        try {
            if (st != null) {
                st.close();
            }
        } catch (Exception e) {
            // Ignore close error.
        }
    }

    private void close(Connection con) {
        try {
            if (con != null) {
                con.close();
            }
        } catch (Exception e) {
            // Ignore close error.
        }
    }
}