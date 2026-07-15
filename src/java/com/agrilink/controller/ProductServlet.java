package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Types;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "ProductServlet", urlPatterns = {"/product", "/ProductServlet"})
public class ProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "list";
        }

        switch (action) {

            case "list":
                listProducts(request, response);
                break;

            case "farmerList":
                listFarmerProducts(request, response);
                break;

            case "add":
                showAddForm(request, response);
                break;

            case "edit":
                showEditForm(request, response);
                break;

            case "view":
                viewProduct(request, response);
                break;

            case "activate":
                updateProductStatus(request, response, "ACTIVE");
                break;

            case "outOfStock":
                updateProductStatus(request, response, "OUT_OF_STOCK");
                break;

            case "block":
                updateProductStatus(request, response, "BLOCKED");
                break;

            case "pending":
                updateProductStatus(request, response, "PENDING");
                break;

            case "delete":
                updateProductStatus(request, response, "BLOCKED");
                break;

            case "feature":
                updateFeaturedStatus(request, response, 1);
                break;

            case "unfeature":
                updateFeaturedStatus(request, response, 0);
                break;

            default:
                listProducts(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "insert";
        }

        switch (action) {

            case "insert":
            case "add":
                insertProduct(request, response);
                break;

            case "update":
                updateProduct(request, response);
                break;

            case "activate":
                updateProductStatus(request, response, "ACTIVE");
                break;

            case "outOfStock":
                updateProductStatus(request, response, "OUT_OF_STOCK");
                break;

            case "block":
                updateProductStatus(request, response, "BLOCKED");
                break;

            case "pending":
                updateProductStatus(request, response, "PENDING");
                break;

            case "feature":
                updateFeaturedStatus(request, response, 1);
                break;

            case "unfeature":
                updateFeaturedStatus(request, response, 0);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/product?action=list");
                break;
        }
    }

    private void listProducts(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);
        int farmerId = getSessionInt(request.getSession(false), "farmerId");

        String keyword = request.getParameter("keyword");
        int categoryId = getIntParameter(request, "categoryId");
        String status = request.getParameter("status");

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT p.product_id AS productId, ");
        sql.append("p.farmer_id AS farmerId, ");
        sql.append("p.category_id AS categoryId, ");
        sql.append("p.product_name AS productName, ");
        sql.append("p.description, ");
        sql.append("p.unit_type AS unitType, ");
        sql.append("p.price, ");
        sql.append("p.quantity, ");
        sql.append("p.reorder_level AS reorderLevel, ");
        sql.append("p.available_from AS availableFrom, ");
        sql.append("p.status, ");
        sql.append("p.is_featured AS isFeatured, ");
        sql.append("p.created_at AS createdAt, ");
        sql.append("p.updated_at AS updatedAt, ");
        sql.append("c.category_name AS categoryName, ");
        sql.append("f.farm_name AS farmName, ");
        sql.append("u.full_name AS farmerName ");
        sql.append("FROM products p ");
        sql.append("JOIN categories c ON p.category_id = c.category_id ");
        sql.append("JOIN farmers f ON p.farmer_id = f.farmer_id ");
        sql.append("JOIN users u ON f.user_id = u.user_id ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        if ("FARMER".equals(role)) {
            sql.append("AND p.farmer_id = ? ");
            params.add(farmerId);
        }

        if (!isEmpty(keyword)) {
            sql.append("AND (p.product_name LIKE ? OR p.description LIKE ? OR c.category_name LIKE ?) ");
            String searchValue = "%" + keyword.trim() + "%";
            params.add(searchValue);
            params.add(searchValue);
            params.add(searchValue);
            request.setAttribute("keyword", keyword.trim());
        }

        if (categoryId > 0) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
            request.setAttribute("selectedCategoryId", categoryId);
        }

        if (!isEmpty(status) && !"ALL".equalsIgnoreCase(status)) {
            sql.append("AND p.status = ? ");
            params.add(status.trim().toUpperCase());
            request.setAttribute("selectedStatus", status.trim().toUpperCase());
        }

        sql.append("ORDER BY p.created_at DESC");

        request.setAttribute("productList", getList(sql.toString(), params.toArray()));
        request.setAttribute("categoryList", getActiveCategories());

        request.getRequestDispatcher("/product/list.jsp").forward(request, response);
    }

    private void listFarmerProducts(HttpServletRequest request,
                                    HttpServletResponse response)
            throws ServletException, IOException {

        int farmerId = getSessionInt(request.getSession(false), "farmerId");

        if (farmerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT p.product_id AS productId, "
                + "p.farmer_id AS farmerId, "
                + "p.category_id AS categoryId, "
                + "p.product_name AS productName, "
                + "p.description, "
                + "p.unit_type AS unitType, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level AS reorderLevel, "
                + "p.available_from AS availableFrom, "
                + "p.status, "
                + "p.is_featured AS isFeatured, "
                + "p.created_at AS createdAt, "
                + "p.updated_at AS updatedAt, "
                + "c.category_name AS categoryName, "
                + "CASE "
                + "WHEN p.quantity <= p.reorder_level THEN 'LOW_STOCK' "
                + "ELSE 'AVAILABLE' "
                + "END AS stockStatus "
                + "FROM products p "
                + "JOIN categories c ON p.category_id = c.category_id "
                + "WHERE p.farmer_id = ? "
                + "ORDER BY p.created_at DESC";

        request.setAttribute("productList", getList(sql, farmerId));
        request.setAttribute("categoryList", getActiveCategories());

        request.getRequestDispatcher("/product/list.jsp").forward(request, response);
    }

    private void showAddForm(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);

        if (!"FARMER".equals(role) && !"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        request.setAttribute("categoryList", getActiveCategories());

        if ("ADMIN".equals(role)) {
            request.setAttribute("farmerList", getVerifiedFarmers());
        }

        request.getRequestDispatcher("/product/add.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        int productId = getProductIdFromRequest(request);

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=invalid_product");
            return;
        }

        Map<String, Object> product = getProductById(productId);

        if (product.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=product_not_found");
            return;
        }

        if (!canAccessProduct(request, productId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        request.setAttribute("product", product);
        request.setAttribute("categoryList", getActiveCategories());

        if ("ADMIN".equals(getRole(request))) {
            request.setAttribute("farmerList", getVerifiedFarmers());
        }

        request.getRequestDispatcher("/product/edit.jsp").forward(request, response);
    }

    private void viewProduct(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        int productId = getProductIdFromRequest(request);

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=invalid_product");
            return;
        }

        Map<String, Object> product = getProductById(productId);

        if (product.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=product_not_found");
            return;
        }

        String imageSql = "SELECT image_id AS imageId, "
                + "product_id AS productId, "
                + "image_path AS imagePath, "
                + "is_main AS isMain, "
                + "uploaded_at AS uploadedAt "
                + "FROM product_images "
                + "WHERE product_id = ? "
                + "ORDER BY is_main DESC, image_id ASC";

        String priceSql = "SELECT price_history_id AS priceHistoryId, "
                + "product_id AS productId, "
                + "old_price AS oldPrice, "
                + "new_price AS newPrice, "
                + "changed_at AS changedAt "
                + "FROM price_history "
                + "WHERE product_id = ? "
                + "ORDER BY changed_at DESC";

        request.setAttribute("product", product);
        request.setAttribute("imageList", getList(imageSql, productId));
        request.setAttribute("priceHistoryList", getList(priceSql, productId));

        request.getRequestDispatcher("/product/view.jsp").forward(request, response);
    }

    private void insertProduct(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);

        if (!"FARMER".equals(role) && !"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        int farmerId;

        if ("ADMIN".equals(role)) {
            farmerId = getIntParameter(request, "farmerId");
        } else {
            farmerId = getSessionInt(request.getSession(false), "farmerId");
        }

        int categoryId = getIntParameter(request, "categoryId");
        String productName = request.getParameter("productName");
        String description = request.getParameter("description");
        String unitType = request.getParameter("unitType");
        double price = getDoubleParameter(request, "price");
        double quantity = getDoubleParameter(request, "quantity");
        double reorderLevel = getDoubleParameter(request, "reorderLevel");
        Date availableFrom = getDateParameter(request, "availableFrom");
        String status = request.getParameter("status");
        int isFeatured = getCheckboxValue(request, "isFeatured");
        String imagePath = request.getParameter("imagePath");

        if (farmerId <= 0 || categoryId <= 0 || isEmpty(productName)
                || price < 0 || quantity < 0) {

            request.setAttribute("errorMessage", "Please fill all required product details correctly.");
            keepProductFormData(request);
            request.setAttribute("categoryList", getActiveCategories());

            if ("ADMIN".equals(role)) {
                request.setAttribute("farmerList", getVerifiedFarmers());
            }

            request.getRequestDispatcher("/product/add.jsp").forward(request, response);
            return;
        }

        if (reorderLevel < 0) {
            reorderLevel = 5.00;
        }

        unitType = normalizeUnitType(unitType);

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        status = normalizeProductStatus(status);

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet generatedKeys = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "INSERT INTO products "
                    + "(farmer_id, category_id, product_name, description, "
                    + "unit_type, price, quantity, reorder_level, available_from, "
                    + "status, is_featured) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            ps = con.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);

            ps.setInt(1, farmerId);
            ps.setInt(2, categoryId);
            ps.setString(3, productName.trim());
            ps.setString(4, trimOrNull(description));
            ps.setString(5, unitType);
            ps.setDouble(6, price);
            ps.setDouble(7, quantity);
            ps.setDouble(8, reorderLevel);

            if (availableFrom == null) {
                ps.setNull(9, Types.DATE);
            } else {
                ps.setDate(9, availableFrom);
            }

            ps.setString(10, status);
            ps.setInt(11, isFeatured);

            int rows = ps.executeUpdate();

            if (rows <= 0) {
                con.rollback();
                request.setAttribute("errorMessage", "Product save failed.");
                keepProductFormData(request);
                request.setAttribute("categoryList", getActiveCategories());

                if ("ADMIN".equals(role)) {
                    request.setAttribute("farmerList", getVerifiedFarmers());
                }

                request.getRequestDispatcher("/product/add.jsp").forward(request, response);
                return;
            }

            generatedKeys = ps.getGeneratedKeys();

            int productId = 0;

            if (generatedKeys.next()) {
                productId = generatedKeys.getInt(1);
            }

            if (productId > 0) {
                insertPriceHistory(con, productId, null, price);

                if (!isEmpty(imagePath)) {
                    insertProductImage(con, productId, imagePath.trim(), 1);
                }
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&success=added");

        } catch (Exception e) {

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

            request.setAttribute("errorMessage", "Server error while saving product.");
            keepProductFormData(request);
            request.setAttribute("categoryList", getActiveCategories());

            if ("ADMIN".equals(role)) {
                request.setAttribute("farmerList", getVerifiedFarmers());
            }

            request.getRequestDispatcher("/product/add.jsp").forward(request, response);

        } finally {

            try {
                if (generatedKeys != null) {
                    generatedKeys.close();
                }

                if (ps != null) {
                    ps.close();
                }

                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void updateProduct(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        int productId = getProductIdFromRequest(request);

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=invalid_product");
            return;
        }

        if (!canAccessProduct(request, productId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String role = getRole(request);

        int farmerId;

        if ("ADMIN".equals(role)) {
            farmerId = getIntParameter(request, "farmerId");
        } else {
            farmerId = getSessionInt(request.getSession(false), "farmerId");
        }

        int categoryId = getIntParameter(request, "categoryId");
        String productName = request.getParameter("productName");
        String description = request.getParameter("description");
        String unitType = request.getParameter("unitType");
        double price = getDoubleParameter(request, "price");
        double quantity = getDoubleParameter(request, "quantity");
        double reorderLevel = getDoubleParameter(request, "reorderLevel");
        Date availableFrom = getDateParameter(request, "availableFrom");
        String status = request.getParameter("status");
        int isFeatured = getCheckboxValue(request, "isFeatured");
        String imagePath = request.getParameter("imagePath");

        if (farmerId <= 0 || categoryId <= 0 || isEmpty(productName)
                || price < 0 || quantity < 0) {

            response.sendRedirect(request.getContextPath()
                    + "/product?action=edit&productId=" + productId
                    + "&error=invalid");
            return;
        }

        if (reorderLevel < 0) {
            reorderLevel = 5.00;
        }

        unitType = normalizeUnitType(unitType);

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        status = normalizeProductStatus(status);

        double oldPrice = getProductPrice(productId);

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "UPDATE products SET "
                    + "farmer_id = ?, "
                    + "category_id = ?, "
                    + "product_name = ?, "
                    + "description = ?, "
                    + "unit_type = ?, "
                    + "price = ?, "
                    + "quantity = ?, "
                    + "reorder_level = ?, "
                    + "available_from = ?, "
                    + "status = ?, "
                    + "is_featured = ? "
                    + "WHERE product_id = ?";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, farmerId);
                ps.setInt(2, categoryId);
                ps.setString(3, productName.trim());
                ps.setString(4, trimOrNull(description));
                ps.setString(5, unitType);
                ps.setDouble(6, price);
                ps.setDouble(7, quantity);
                ps.setDouble(8, reorderLevel);

                if (availableFrom == null) {
                    ps.setNull(9, Types.DATE);
                } else {
                    ps.setDate(9, availableFrom);
                }

                ps.setString(10, status);
                ps.setInt(11, isFeatured);
                ps.setInt(12, productId);

                ps.executeUpdate();
            }

            if (Double.compare(oldPrice, price) != 0) {
                insertPriceHistory(con, productId, oldPrice, price);
            }

            if (!isEmpty(imagePath)) {
                if (!productHasImages(con, productId)) {
                    insertProductImage(con, productId, imagePath.trim(), 1);
                } else {
                    insertProductImage(con, productId, imagePath.trim(), 0);
                }
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&success=updated");

        } catch (Exception e) {

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

            response.sendRedirect(request.getContextPath()
                    + "/product?action=edit&productId=" + productId
                    + "&error=update_failed");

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

    private void updateProductStatus(HttpServletRequest request,
                                     HttpServletResponse response,
                                     String status)
            throws IOException {

        int productId = getProductIdFromRequest(request);

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=invalid_product");
            return;
        }

        if (!canAccessProduct(request, productId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        status = normalizeProductStatus(status);

        boolean success = executeUpdate(
                "UPDATE products SET status = ? WHERE product_id = ?",
                status,
                productId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&success=status_updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=status_failed");
        }
    }

    private void updateFeaturedStatus(HttpServletRequest request,
                                      HttpServletResponse response,
                                      int featured)
            throws IOException {

        String role = getRole(request);

        if (!"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        int productId = getProductIdFromRequest(request);

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=invalid_product");
            return;
        }

        boolean success = executeUpdate(
                "UPDATE products SET is_featured = ? WHERE product_id = ?",
                featured,
                productId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&success=featured_updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/product?action=list&error=featured_failed");
        }
    }

    private Map<String, Object> getProductById(int productId) {

        String sql = "SELECT p.product_id AS productId, "
                + "p.farmer_id AS farmerId, "
                + "p.category_id AS categoryId, "
                + "p.product_name AS productName, "
                + "p.description, "
                + "p.unit_type AS unitType, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level AS reorderLevel, "
                + "p.available_from AS availableFrom, "
                + "p.status, "
                + "p.is_featured AS isFeatured, "
                + "p.created_at AS createdAt, "
                + "p.updated_at AS updatedAt, "
                + "c.category_name AS categoryName, "
                + "f.farm_name AS farmName, "
                + "u.full_name AS farmerName, "
                + "f.district, "
                + "f.city "
                + "FROM products p "
                + "JOIN categories c ON p.category_id = c.category_id "
                + "JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.product_id = ? "
                + "LIMIT 1";

        List<Map<String, Object>> list = getList(sql, productId);

        if (list.isEmpty()) {
            return new HashMap<>();
        }

        return list.get(0);
    }

    private List<Map<String, Object>> getActiveCategories() {

        String sql = "SELECT category_id AS categoryId, "
                + "category_name AS categoryName, "
                + "description, status "
                + "FROM categories "
                + "WHERE status = 'ACTIVE' "
                + "ORDER BY category_name ASC";

        return getList(sql);
    }

    private List<Map<String, Object>> getVerifiedFarmers() {

        String sql = "SELECT f.farmer_id AS farmerId, "
                + "f.farm_name AS farmName, "
                + "u.full_name AS farmerName, "
                + "u.email "
                + "FROM farmers f "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE f.verification_status = 'VERIFIED' "
                + "ORDER BY f.farm_name ASC";

        return getList(sql);
    }

    private boolean canAccessProduct(HttpServletRequest request, int productId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        if ("FARMER".equals(role)) {

            int farmerId = getSessionInt(request.getSession(false), "farmerId");

            if (farmerId <= 0) {
                return false;
            }

            String sql = "SELECT product_id FROM products "
                    + "WHERE product_id = ? "
                    + "AND farmer_id = ? "
                    + "LIMIT 1";

            return exists(sql, productId, farmerId);
        }

        return false;
    }

    private boolean exists(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private double getProductPrice(int productId) {

        String sql = "SELECT price FROM products WHERE product_id = ? LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("price");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private void insertPriceHistory(Connection con,
                                    int productId,
                                    Double oldPrice,
                                    double newPrice)
            throws Exception {

        String sql = "INSERT INTO price_history "
                + "(product_id, old_price, new_price) "
                + "VALUES (?, ?, ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            if (oldPrice == null) {
                ps.setNull(2, Types.DECIMAL);
            } else {
                ps.setDouble(2, oldPrice);
            }

            ps.setDouble(3, newPrice);

            ps.executeUpdate();
        }
    }

    private void insertProductImage(Connection con,
                                    int productId,
                                    String imagePath,
                                    int isMain)
            throws Exception {

        String sql = "INSERT INTO product_images "
                + "(product_id, image_path, is_main) "
                + "VALUES (?, ?, ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);
            ps.setString(2, imagePath);
            ps.setInt(3, isMain);

            ps.executeUpdate();
        }
    }

    private boolean productHasImages(Connection con, int productId)
            throws Exception {

        String sql = "SELECT image_id FROM product_images "
                + "WHERE product_id = ? "
                + "LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private List<Map<String, Object>> getList(String sql, Object... params) {

        List<Map<String, Object>> list = new ArrayList<>();

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {

                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                while (rs.next()) {

                    Map<String, Object> row = new HashMap<>();

                    for (int i = 1; i <= columnCount; i++) {
                        String columnName = metaData.getColumnLabel(i);
                        row.put(columnName, rs.getObject(i));
                    }

                    list.add(row);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    private boolean executeUpdate(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private void setParameters(PreparedStatement ps, Object... params)
            throws Exception {

        if (params == null) {
            return;
        }

        for (int i = 0; i < params.length; i++) {

            Object value = params[i];

            if (value == null) {
                ps.setNull(i + 1, Types.NULL);

            } else if (value instanceof Integer) {
                ps.setInt(i + 1, (Integer) value);

            } else if (value instanceof Double) {
                ps.setDouble(i + 1, (Double) value);

            } else if (value instanceof java.sql.Date) {
                ps.setDate(i + 1, (java.sql.Date) value);

            } else {
                ps.setString(i + 1, String.valueOf(value));
            }
        }
    }

    private boolean isLoggedIn(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        return true;
    }

    private String getRole(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null) {
            return "";
        }

        Object roleObj = session.getAttribute("role");

        if (roleObj == null) {
            roleObj = session.getAttribute("roleName");
        }

        if (roleObj == null) {
            return "";
        }

        return roleObj.toString().trim().toUpperCase();
    }

    private int getProductIdFromRequest(HttpServletRequest request) {

        int productId = getIntParameter(request, "productId");

        if (productId <= 0) {
            productId = getIntParameter(request, "id");
        }

        return productId;
    }

    private int getIntParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return 0;
            }

            return Integer.parseInt(value.trim());

        } catch (Exception e) {
            return 0;
        }
    }

    private double getDoubleParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return 0.0;
            }

            return Double.parseDouble(value.trim());

        } catch (Exception e) {
            return 0.0;
        }
    }

    private Date getDateParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return null;
            }

            return Date.valueOf(value.trim());

        } catch (Exception e) {
            return null;
        }
    }

    private int getCheckboxValue(HttpServletRequest request, String name) {

        String value = request.getParameter(name);

        if (value == null) {
            return 0;
        }

        if ("1".equals(value) || "true".equalsIgnoreCase(value)
                || "on".equalsIgnoreCase(value) || "yes".equalsIgnoreCase(value)) {
            return 1;
        }

        return 0;
    }

    private int getSessionInt(HttpSession session, String name) {

        try {
            if (session == null) {
                return 0;
            }

            Object value = session.getAttribute(name);

            if (value == null) {
                return 0;
            }

            if (value instanceof Integer) {
                return (Integer) value;
            }

            return Integer.parseInt(value.toString());

        } catch (Exception e) {
            return 0;
        }
    }

    private String normalizeUnitType(String unitType) {

        if (isEmpty(unitType)) {
            return "KG";
        }

        unitType = unitType.trim().toUpperCase();

        if (unitType.equals("KG")
                || unitType.equals("GRAM")
                || unitType.equals("BUNCH")
                || unitType.equals("PACKET")
                || unitType.equals("BOX")
                || unitType.equals("PIECE")) {

            return unitType;
        }

        return "KG";
    }

    private String normalizeProductStatus(String status) {

        if (isEmpty(status)) {
            return "ACTIVE";
        }

        status = status.trim().toUpperCase();

        if (status.equals("PENDING")
                || status.equals("ACTIVE")
                || status.equals("OUT_OF_STOCK")
                || status.equals("BLOCKED")) {

            return status;
        }

        return "ACTIVE";
    }

    private void keepProductFormData(HttpServletRequest request) {

        request.setAttribute("farmerId", request.getParameter("farmerId"));
        request.setAttribute("categoryId", request.getParameter("categoryId"));
        request.setAttribute("productName", request.getParameter("productName"));
        request.setAttribute("description", request.getParameter("description"));
        request.setAttribute("unitType", request.getParameter("unitType"));
        request.setAttribute("price", request.getParameter("price"));
        request.setAttribute("quantity", request.getParameter("quantity"));
        request.setAttribute("reorderLevel", request.getParameter("reorderLevel"));
        request.setAttribute("availableFrom", request.getParameter("availableFrom"));
        request.setAttribute("status", request.getParameter("status"));
        request.setAttribute("isFeatured", request.getParameter("isFeatured"));
        request.setAttribute("imagePath", request.getParameter("imagePath"));
    }

    private String trimOrNull(String value) {

        if (value == null || value.trim().isEmpty()) {
            return null;
        }

        return value.trim();
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}