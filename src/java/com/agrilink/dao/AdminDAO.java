package com.agrilink.dao;

import com.agrilink.model.Buyer;
import com.agrilink.model.Delivery;
import com.agrilink.model.Farmer;
import com.agrilink.model.Notification;
import com.agrilink.model.Order;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AdminDAO {

    /* =========================
       FARMER MANAGEMENT
       ========================= */

    public List<Farmer> getFarmers(String keyword, String status, String verification) {

        List<Farmer> list = new ArrayList<Farmer>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("f.farmer_id, f.user_id, f.farm_name, f.nic, f.district, f.city, ");
        sql.append("f.address_line, f.farm_description, f.verification_status, ");
        sql.append("IFNULL(f.latitude, 0) AS latitude, IFNULL(f.longitude, 0) AS longitude, ");
        sql.append("u.full_name, u.email, u.phone, u.status, u.last_login, u.created_at, ");

        sql.append("(SELECT COUNT(*) FROM products p ");
        sql.append("WHERE p.farmer_id = f.farmer_id) AS total_products, ");

        sql.append("(SELECT COUNT(DISTINCT oi.order_id) ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = f.farmer_id) AS total_orders, ");

        sql.append("(SELECT IFNULL(SUM(oi.total_price), 0) ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = f.farmer_id ");
        sql.append("AND o.order_status = 'DELIVERED') AS total_income ");

        sql.append("FROM farmers f ");
        sql.append("INNER JOIN users u ON f.user_id = u.user_id ");
        sql.append("WHERE 1=1 ");

        if (!isEmpty(keyword)) {
            sql.append("AND (u.full_name LIKE ? OR u.email LIKE ? OR u.phone LIKE ? ");
            sql.append("OR f.farm_name LIKE ? OR f.nic LIKE ? OR f.district LIKE ? OR f.city LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(status)) {
            sql.append("AND u.status = ? ");
            params.add(status.trim());
        }

        if (!isEmpty(verification)) {
            sql.append("AND f.verification_status = ? ");
            params.add(verification.trim());
        }

        sql.append("ORDER BY f.farmer_id DESC");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapFarmer(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean approveFarmer(int farmerId) {

        String sql = "UPDATE farmers f "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "SET f.verification_status = 'VERIFIED', u.status = 'ACTIVE' "
                + "WHERE f.farmer_id = ?";

        return executeUpdate(sql, farmerId);
    }

    public boolean rejectFarmer(int farmerId) {

        String sql = "UPDATE farmers f "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "SET f.verification_status = 'REJECTED', u.status = 'BLOCKED' "
                + "WHERE f.farmer_id = ?";

        return executeUpdate(sql, farmerId);
    }

    public boolean blockFarmer(int farmerId) {

        String sql = "UPDATE users u "
                + "INNER JOIN farmers f ON u.user_id = f.user_id "
                + "SET u.status = 'BLOCKED' "
                + "WHERE f.farmer_id = ?";

        return executeUpdate(sql, farmerId);
    }

    public boolean activateFarmer(int farmerId) {

        String sql = "UPDATE users u "
                + "INNER JOIN farmers f ON u.user_id = f.user_id "
                + "SET u.status = 'ACTIVE' "
                + "WHERE f.farmer_id = ?";

        return executeUpdate(sql, farmerId);
    }

    public boolean deleteFarmer(int farmerId) {
        String sql = "DELETE FROM farmers WHERE farmer_id = ?";
        return executeUpdate(sql, farmerId);
    }

    /* =========================
       BUYER MANAGEMENT
       ========================= */

    public List<Buyer> getBuyers(String keyword, String status) {

        List<Buyer> list = new ArrayList<Buyer>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("b.buyer_id, b.user_id, b.district, b.city, b.address_line, ");
        sql.append("u.full_name, u.email, u.phone, u.status, u.last_login, u.created_at, ");

        sql.append("(SELECT COUNT(*) FROM orders o ");
        sql.append("WHERE o.buyer_id = b.buyer_id) AS total_orders, ");

        sql.append("(SELECT COUNT(*) FROM orders o ");
        sql.append("WHERE o.buyer_id = b.buyer_id ");
        sql.append("AND o.order_status IN ('PENDING', 'ACCEPTED', 'PACKING', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY')) AS pending_orders, ");

        sql.append("(SELECT IFNULL(SUM(o.grand_total), 0) FROM orders o ");
        sql.append("WHERE o.buyer_id = b.buyer_id ");
        sql.append("AND o.order_status = 'DELIVERED') AS total_spent ");

        sql.append("FROM buyers b ");
        sql.append("INNER JOIN users u ON b.user_id = u.user_id ");
        sql.append("WHERE 1=1 ");

        if (!isEmpty(keyword)) {
            sql.append("AND (u.full_name LIKE ? OR u.email LIKE ? OR u.phone LIKE ? ");
            sql.append("OR b.district LIKE ? OR b.city LIKE ? OR b.address_line LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(status)) {
            sql.append("AND u.status = ? ");
            params.add(status.trim());
        }

        sql.append("ORDER BY b.buyer_id DESC");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapBuyer(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean blockBuyer(int buyerId) {

        String sql = "UPDATE users u "
                + "INNER JOIN buyers b ON u.user_id = b.user_id "
                + "SET u.status = 'BLOCKED' "
                + "WHERE b.buyer_id = ?";

        return executeUpdate(sql, buyerId);
    }

    public boolean activateBuyer(int buyerId) {

        String sql = "UPDATE users u "
                + "INNER JOIN buyers b ON u.user_id = b.user_id "
                + "SET u.status = 'ACTIVE' "
                + "WHERE b.buyer_id = ?";

        return executeUpdate(sql, buyerId);
    }

    public boolean deleteBuyer(int buyerId) {
        String sql = "DELETE FROM buyers WHERE buyer_id = ?";
        return executeUpdate(sql, buyerId);
    }

    /* =========================
   OFFICER MANAGEMENT
   ========================= */

public List<Map<String, Object>> getOfficers(String keyword, String status, String officerType) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

    if (isEmpty(officerType) || "AGRI_OFFICER".equalsIgnoreCase(officerType)) {
        list.addAll(getAgriOfficers(keyword, status));
    }

    if (isEmpty(officerType) || "DELIVERY_OFFICER".equalsIgnoreCase(officerType)) {
        list.addAll(getDeliveryOfficers(keyword, status));
    }

    return list;
}

private List<Map<String, Object>> getAgriOfficers(String keyword, String status) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();
    List<Object> params = new ArrayList<Object>();

    StringBuilder sql = new StringBuilder();

    sql.append("SELECT ");
    sql.append("ao.officer_id AS officer_id, ");
    sql.append("ao.user_id, ");
    sql.append("'AGRI_OFFICER' AS officer_type, ");
    sql.append("u.full_name, ");
    sql.append("u.email, ");
    sql.append("u.phone, ");
    sql.append("u.status, ");
    sql.append("u.created_at, ");
    sql.append("IFNULL(ao.assigned_district, '-') AS assigned_district ");
    sql.append("FROM agri_officers ao ");
    sql.append("INNER JOIN users u ON ao.user_id = u.user_id ");
    sql.append("WHERE 1=1 ");

    if (!isEmpty(keyword)) {
        sql.append("AND (u.full_name LIKE ? ");
        sql.append("OR u.email LIKE ? ");
        sql.append("OR u.phone LIKE ? ");
        sql.append("OR ao.assigned_district LIKE ?) ");

        String searchText = "%" + keyword.trim() + "%";

        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
    }

    if (!isEmpty(status)) {
        sql.append("AND u.status = ? ");
        params.add(status.trim());
    }

    sql.append("ORDER BY ao.officer_id DESC");

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(sql.toString());

        setParameters(ps, params);

        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> map = new HashMap<String, Object>();

            map.put("officerId", rs.getInt("officer_id"));
            map.put("userId", rs.getInt("user_id"));
            map.put("officerType", rs.getString("officer_type"));
            map.put("fullName", rs.getString("full_name"));
            map.put("email", rs.getString("email"));
            map.put("phone", rs.getString("phone"));
            map.put("status", rs.getString("status"));

            map.put("district", rs.getString("assigned_district"));
            map.put("assignedDistrict", rs.getString("assigned_district"));
            map.put("area", "-");
            map.put("addressLine", "-");
            map.put("vehicleNo", "-");
            map.put("availabilityStatus", "-");

            map.put("createdAt", rs.getString("created_at"));

            list.add(map);
        }

        rs.close();
        ps.close();
        con.close();

    } catch (SQLException e) {
        e.printStackTrace();
    }

    return list;
}

private List<Map<String, Object>> getDeliveryOfficers(String keyword, String status) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();
    List<Object> params = new ArrayList<Object>();

    StringBuilder sql = new StringBuilder();

    sql.append("SELECT ");
    sql.append("doff.delivery_officer_id AS officer_id, ");
    sql.append("doff.user_id, ");
    sql.append("'DELIVERY_OFFICER' AS officer_type, ");
    sql.append("u.full_name, ");
    sql.append("u.email, ");
    sql.append("u.phone, ");
    sql.append("u.status, ");
    sql.append("u.created_at, ");
    sql.append("IFNULL(doff.vehicle_no, '-') AS vehicle_no, ");
    sql.append("IFNULL(doff.assigned_district, '-') AS assigned_district, ");
    sql.append("IFNULL(doff.availability_status, '-') AS availability_status ");
    sql.append("FROM delivery_officers doff ");
    sql.append("INNER JOIN users u ON doff.user_id = u.user_id ");
    sql.append("WHERE 1=1 ");

    if (!isEmpty(keyword)) {
        sql.append("AND (u.full_name LIKE ? ");
        sql.append("OR u.email LIKE ? ");
        sql.append("OR u.phone LIKE ? ");
        sql.append("OR doff.vehicle_no LIKE ? ");
        sql.append("OR doff.assigned_district LIKE ? ");
        sql.append("OR doff.availability_status LIKE ?) ");

        String searchText = "%" + keyword.trim() + "%";

        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
    }

    if (!isEmpty(status)) {
        sql.append("AND u.status = ? ");
        params.add(status.trim());
    }

    sql.append("ORDER BY doff.delivery_officer_id DESC");

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(sql.toString());

        setParameters(ps, params);

        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> map = new HashMap<String, Object>();

            map.put("officerId", rs.getInt("officer_id"));
            map.put("userId", rs.getInt("user_id"));
            map.put("officerType", rs.getString("officer_type"));
            map.put("fullName", rs.getString("full_name"));
            map.put("email", rs.getString("email"));
            map.put("phone", rs.getString("phone"));
            map.put("status", rs.getString("status"));

            map.put("district", rs.getString("assigned_district"));
            map.put("assignedDistrict", rs.getString("assigned_district"));
            map.put("area", rs.getString("availability_status"));
            map.put("addressLine", rs.getString("vehicle_no"));
            map.put("vehicleNo", rs.getString("vehicle_no"));
            map.put("availabilityStatus", rs.getString("availability_status"));

            map.put("createdAt", rs.getString("created_at"));

            list.add(map);
        }

        rs.close();
        ps.close();
        con.close();

    } catch (SQLException e) {
        e.printStackTrace();
    }

    return list;
}

public boolean blockOfficer(int userId) {
    String sql = "UPDATE users SET status = 'BLOCKED', updated_at = NOW() WHERE user_id = ?";
    return executeUpdate(sql, userId);
}

public boolean activateOfficer(int userId) {
    String sql = "UPDATE users SET status = 'ACTIVE', updated_at = NOW() WHERE user_id = ?";
    return executeUpdate(sql, userId);
}

    /* =========================
       CATEGORY MANAGEMENT
       ========================= */

    public List<Map<String, Object>> getCategories(String keyword, String status) {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("c.category_id, c.category_name, c.description, c.status, c.created_at, ");
        sql.append("(SELECT COUNT(*) FROM products p WHERE p.category_id = c.category_id) AS product_count ");
        sql.append("FROM categories c ");
        sql.append("WHERE 1=1 ");

        if (!isEmpty(keyword)) {
            sql.append("AND (c.category_name LIKE ? OR c.description LIKE ? OR c.status LIKE ?) ");
            String searchText = "%" + keyword.trim() + "%";
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(status)) {
            sql.append("AND c.status = ? ");
            params.add(status.trim());
        }

        sql.append("ORDER BY c.category_id DESC");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<String, Object>();

                map.put("categoryId", rs.getInt("category_id"));
                map.put("categoryName", rs.getString("category_name"));
                map.put("description", rs.getString("description"));
                map.put("status", rs.getString("status"));
                map.put("createdAt", rs.getString("created_at"));
                map.put("productCount", rs.getInt("product_count"));

                list.add(map);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public Map<String, Object> getCategoryById(int categoryId) {

        Map<String, Object> map = null;

        String sql = "SELECT category_id, category_name, description, status, created_at "
                + "FROM categories WHERE category_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, categoryId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                map = new HashMap<String, Object>();

                map.put("categoryId", rs.getInt("category_id"));
                map.put("categoryName", rs.getString("category_name"));
                map.put("description", rs.getString("description"));
                map.put("status", rs.getString("status"));
                map.put("createdAt", rs.getString("created_at"));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return map;
    }

    public boolean insertCategory(String categoryName, String description, String status) {

        String sql = "INSERT INTO categories "
                + "(category_name, description, status, created_at) "
                + "VALUES (?, ?, ?, NOW())";

        return executeUpdate(sql, categoryName, description, status);
    }

    public boolean updateCategory(int categoryId, String categoryName, String description, String status) {

        String sql = "UPDATE categories "
                + "SET category_name = ?, description = ?, status = ? "
                + "WHERE category_id = ?";

        return executeUpdate(sql, categoryName, description, status, categoryId);
    }

    public boolean activateCategory(int categoryId) {
        String sql = "UPDATE categories SET status = 'ACTIVE' WHERE category_id = ?";
        return executeUpdate(sql, categoryId);
    }

    public boolean deactivateCategory(int categoryId) {
        String sql = "UPDATE categories SET status = 'INACTIVE' WHERE category_id = ?";
        return executeUpdate(sql, categoryId);
    }

    public boolean deleteCategory(int categoryId) {
        String sql = "DELETE FROM categories WHERE category_id = ?";
        return executeUpdate(sql, categoryId);
    }
/* =========================
   PRODUCT MANAGEMENT
   Compatible with:
   products.unit_type
   product_images.is_main
   ========================= */

public List<Map<String, Object>> getProducts(String keyword, String status, String categoryId) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

    StringBuilder sql = new StringBuilder();
    List<Object> params = new ArrayList<Object>();

    sql.append("SELECT ");
    sql.append("p.product_id, ");
    sql.append("p.farmer_id, ");
    sql.append("p.category_id, ");
    sql.append("'' AS product_code, ");
    sql.append("p.product_name, ");
    sql.append("IFNULL(p.description, '') AS description, ");
    sql.append("IFNULL(p.unit_type, 'KG') AS unit_type, ");
    sql.append("IFNULL(p.price, 0) AS price, ");
    sql.append("IFNULL(p.quantity, 0) AS quantity, ");
    sql.append("IFNULL(p.reorder_level, 0) AS reorder_level, ");
    sql.append("p.available_from, ");
    sql.append("IFNULL(p.status, 'ACTIVE') AS status, ");
    sql.append("IFNULL(p.is_featured, 0) AS is_featured, ");
    sql.append("p.created_at, ");
    sql.append("p.updated_at, ");
    sql.append("c.category_name, ");
    sql.append("f.district AS district, ");
    sql.append("f.city AS city, ");
    sql.append("f.farm_name AS farm_name, ");
    sql.append("u.full_name AS farmer_name, ");
    sql.append("(SELECT pi.image_path FROM product_images pi ");
    sql.append(" WHERE pi.product_id = p.product_id ");
    sql.append(" ORDER BY pi.is_main DESC, pi.image_id ASC LIMIT 1) AS image_path ");
    sql.append("FROM products p ");
    sql.append("LEFT JOIN categories c ON p.category_id = c.category_id ");
    sql.append("LEFT JOIN farmers f ON p.farmer_id = f.farmer_id ");
    sql.append("LEFT JOIN users u ON f.user_id = u.user_id ");
    sql.append("WHERE 1=1 ");

    if (!isEmpty(keyword)) {
        sql.append("AND (p.product_name LIKE ? ");
        sql.append("OR p.description LIKE ? ");
        sql.append("OR c.category_name LIKE ? ");
        sql.append("OR u.full_name LIKE ? ");
        sql.append("OR f.farm_name LIKE ? ");
        sql.append("OR f.district LIKE ? ");
        sql.append("OR f.city LIKE ? ");
        sql.append("OR p.status LIKE ?) ");

        String searchText = "%" + keyword.trim() + "%";

        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
    }

    if (!isEmpty(status)) {
        sql.append("AND p.status = ? ");
        params.add(normalizeProductStatus(status));
    }

    if (!isEmpty(categoryId)) {
        try {
            sql.append("AND p.category_id = ? ");
            params.add(Integer.parseInt(categoryId.trim()));
        } catch (NumberFormatException e) {
            // Ignore invalid category filter
        }
    }

    sql.append("ORDER BY p.product_id DESC");

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(sql.toString());

        setParameters(ps, params);

        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            list.add(mapProduct(rs));
        }

        rs.close();
        ps.close();
        con.close();

    } catch (SQLException e) {
        e.printStackTrace();
    }

    return list;
}

public Map<String, Object> getProductById(int productId) {

    Map<String, Object> map = null;

    StringBuilder sql = new StringBuilder();

    sql.append("SELECT ");
    sql.append("p.product_id, ");
    sql.append("p.farmer_id, ");
    sql.append("p.category_id, ");
    sql.append("'' AS product_code, ");
    sql.append("p.product_name, ");
    sql.append("IFNULL(p.description, '') AS description, ");
    sql.append("IFNULL(p.unit_type, 'KG') AS unit_type, ");
    sql.append("IFNULL(p.price, 0) AS price, ");
    sql.append("IFNULL(p.quantity, 0) AS quantity, ");
    sql.append("IFNULL(p.reorder_level, 0) AS reorder_level, ");
    sql.append("p.available_from, ");
    sql.append("IFNULL(p.status, 'ACTIVE') AS status, ");
    sql.append("IFNULL(p.is_featured, 0) AS is_featured, ");
    sql.append("p.created_at, ");
    sql.append("p.updated_at, ");
    sql.append("c.category_name, ");
    sql.append("f.district AS district, ");
    sql.append("f.city AS city, ");
    sql.append("f.farm_name AS farm_name, ");
    sql.append("u.full_name AS farmer_name, ");
    sql.append("(SELECT pi.image_path FROM product_images pi ");
    sql.append(" WHERE pi.product_id = p.product_id ");
    sql.append(" ORDER BY pi.is_main DESC, pi.image_id ASC LIMIT 1) AS image_path ");
    sql.append("FROM products p ");
    sql.append("LEFT JOIN categories c ON p.category_id = c.category_id ");
    sql.append("LEFT JOIN farmers f ON p.farmer_id = f.farmer_id ");
    sql.append("LEFT JOIN users u ON f.user_id = u.user_id ");
    sql.append("WHERE p.product_id = ?");

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(sql.toString());

        ps.setInt(1, productId);

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            map = mapProduct(rs);
        }

        rs.close();
        ps.close();
        con.close();

    } catch (SQLException e) {
        e.printStackTrace();
    }

    return map;
}

/*
   Keep old method signature because AdminServlet calls this method.
   productCode and district are ignored because your products table does not have those columns.
*/
public boolean insertProduct(String productCode, String productName, int categoryId, int farmerId,
                             double price, int quantity, String unit, String district,
                             String description, String imagePath, String status) {

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();

        String sql = "INSERT INTO products "
                + "(farmer_id, category_id, product_name, description, unit_type, price, quantity, "
                + "reorder_level, available_from, status, is_featured, created_at) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, 5.00, CURDATE(), ?, 0, NOW())";

        ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

        ps.setInt(1, farmerId);
        ps.setInt(2, categoryId);
        ps.setString(3, productName);
        ps.setString(4, description);
        ps.setString(5, normalizeUnitType(unit));
        ps.setDouble(6, price);
        ps.setDouble(7, quantity);
        ps.setString(8, normalizeProductStatus(status));

        int rows = ps.executeUpdate();

        if (rows <= 0) {
            return false;
        }

        rs = ps.getGeneratedKeys();

        int productId = 0;

        if (rs.next()) {
            productId = rs.getInt(1);
        }

        if (productId > 0 && !isEmpty(imagePath)) {
            insertProductImage(productId, imagePath);
        }

        return true;

    } catch (SQLException e) {
        e.printStackTrace();
        return false;

    } finally {
        close(rs);
        close(ps);
        close(con);
    }
}

/*
   Keep old method signature because AdminServlet calls this method.
   productCode and district are ignored because your products table does not have those columns.
*/
public boolean updateProduct(int productId, String productCode, String productName, int categoryId,
                             int farmerId, double price, int quantity, String unit, String district,
                             String description, String imagePath, String status) {

    String sql = "UPDATE products "
            + "SET farmer_id = ?, category_id = ?, product_name = ?, description = ?, "
            + "unit_type = ?, price = ?, quantity = ?, status = ?, updated_at = NOW() "
            + "WHERE product_id = ?";

    boolean result = executeUpdate(sql,
            farmerId,
            categoryId,
            productName,
            description,
            normalizeUnitType(unit),
            price,
            quantity,
            normalizeProductStatus(status),
            productId
    );

    if (result && !isEmpty(imagePath)) {
        deleteProductImages(productId);
        insertProductImage(productId, imagePath);
    }

    return result;
}

/*
   Your products.status enum does not have APPROVED.
   So approveProduct changes status to ACTIVE.
*/
public boolean approveProduct(int productId) {
    String sql = "UPDATE products SET status = 'ACTIVE', updated_at = NOW() WHERE product_id = ?";
    return executeUpdate(sql, productId);
}

public boolean activateProduct(int productId) {
    String sql = "UPDATE products SET status = 'ACTIVE', updated_at = NOW() WHERE product_id = ?";
    return executeUpdate(sql, productId);
}

/*
   Your products.status enum does not have INACTIVE.
   So deactivateProduct changes status to BLOCKED.
*/
public boolean deactivateProduct(int productId) {
    String sql = "UPDATE products SET status = 'BLOCKED', updated_at = NOW() WHERE product_id = ?";
    return executeUpdate(sql, productId);
}

public boolean markProductOutOfStock(int productId) {
    String sql = "UPDATE products SET status = 'OUT_OF_STOCK', updated_at = NOW() WHERE product_id = ?";
    return executeUpdate(sql, productId);
}

public boolean deleteProduct(int productId) {
    deleteProductImages(productId);
    String sql = "DELETE FROM products WHERE product_id = ?";
    return executeUpdate(sql, productId);
}

private boolean insertProductImage(int productId, String imagePath) {

    String sql = "INSERT INTO product_images "
            + "(product_id, image_path, is_main, uploaded_at) "
            + "VALUES (?, ?, 1, NOW())";

    return executeUpdate(sql, productId, imagePath);
}

private boolean deleteProductImages(int productId) {
    String sql = "DELETE FROM product_images WHERE product_id = ?";
    return executeUpdate(sql, productId);
}

private Map<String, Object> mapProduct(ResultSet rs) throws SQLException {

    Map<String, Object> map = new HashMap<String, Object>();

    map.put("productId", rs.getInt("product_id"));
    map.put("productCode", rs.getString("product_code"));
    map.put("productName", rs.getString("product_name"));

    map.put("categoryId", rs.getInt("category_id"));
    map.put("categoryName", rs.getString("category_name"));

    map.put("farmerId", rs.getInt("farmer_id"));
    map.put("farmerName", rs.getString("farmer_name"));
    map.put("farmName", rs.getString("farm_name"));

    map.put("description", rs.getString("description"));

    map.put("unit", rs.getString("unit_type"));
    map.put("unitType", rs.getString("unit_type"));
    map.put("unit_type", rs.getString("unit_type"));

    map.put("price", rs.getDouble("price"));
    map.put("quantity", rs.getDouble("quantity"));
    map.put("reorderLevel", rs.getDouble("reorder_level"));
    map.put("reorder_level", rs.getDouble("reorder_level"));

    map.put("availableFrom", rs.getString("available_from"));
    map.put("available_from", rs.getString("available_from"));

    map.put("status", rs.getString("status"));

    map.put("isFeatured", rs.getInt("is_featured"));
    map.put("is_featured", rs.getInt("is_featured"));

    map.put("district", rs.getString("district"));
    map.put("city", rs.getString("city"));

    map.put("createdAt", rs.getString("created_at"));
    map.put("created_at", rs.getString("created_at"));

    map.put("updatedAt", rs.getString("updated_at"));
    map.put("updated_at", rs.getString("updated_at"));

    map.put("imagePath", rs.getString("image_path"));
    map.put("image_path", rs.getString("image_path"));

    return map;
}

private String normalizeUnitType(String unit) {

    if (unit == null || unit.trim().isEmpty()) {
        return "KG";
    }

    String value = unit.trim().toUpperCase();

    if ("KILO".equals(value) || "KILOGRAM".equals(value) || "KG".equals(value)) {
        return "KG";
    }

    if ("G".equals(value) || "GRAM".equals(value) || "GRAMS".equals(value)) {
        return "GRAM";
    }

    if ("BUNCH".equals(value)) {
        return "BUNCH";
    }

    if ("PACKET".equals(value) || "PKT".equals(value)) {
        return "PACKET";
    }

    if ("BOX".equals(value)) {
        return "BOX";
    }

    if ("PIECE".equals(value) || "PCS".equals(value) || "PC".equals(value)) {
        return "PIECE";
    }

    return "KG";
}

private String normalizeProductStatus(String status) {

    if (status == null || status.trim().isEmpty()) {
        return "ACTIVE";
    }

    String value = status.trim().toUpperCase();

    if ("APPROVED".equals(value)) {
        return "ACTIVE";
    }

    if ("INACTIVE".equals(value) || "DEACTIVATED".equals(value)) {
        return "BLOCKED";
    }

    if ("PENDING".equals(value)) {
        return "PENDING";
    }

    if ("OUT_OF_STOCK".equals(value)) {
        return "OUT_OF_STOCK";
    }

    if ("BLOCKED".equals(value)) {
        return "BLOCKED";
    }

    return "ACTIVE";
}

    /* =========================
   PAYMENT MANAGEMENT
   ========================= */

public List<Map<String, Object>> getPayments(String keyword, String status, String method) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

    StringBuilder sql = new StringBuilder();
    List<Object> params = new ArrayList<Object>();

    sql.append("SELECT ");
    sql.append("p.payment_id, ");
    sql.append("p.order_id, ");
    sql.append("p.payment_method, ");
    sql.append("p.amount, ");
    sql.append("IFNULL(p.transaction_reference, '-') AS transaction_reference, ");
    sql.append("p.payment_status, ");
    sql.append("p.paid_at, ");
    sql.append("p.created_at, ");

    sql.append("o.order_no, ");
    sql.append("o.payment_method AS order_payment_method, ");
    sql.append("o.payment_status AS order_payment_status, ");
    sql.append("o.grand_total, ");

    sql.append("u.full_name AS buyer_name, ");
    sql.append("u.email AS buyer_email, ");
    sql.append("u.phone AS buyer_phone ");

    sql.append("FROM payments p ");
    sql.append("LEFT JOIN orders o ON p.order_id = o.order_id ");
    sql.append("LEFT JOIN buyers b ON o.buyer_id = b.buyer_id ");
    sql.append("LEFT JOIN users u ON b.user_id = u.user_id ");
    sql.append("WHERE 1=1 ");

    if (!isEmpty(keyword)) {
        sql.append("AND (CAST(p.payment_id AS CHAR) LIKE ? ");
        sql.append("OR CAST(p.order_id AS CHAR) LIKE ? ");
        sql.append("OR o.order_no LIKE ? ");
        sql.append("OR u.full_name LIKE ? ");
        sql.append("OR u.email LIKE ? ");
        sql.append("OR u.phone LIKE ? ");
        sql.append("OR p.transaction_reference LIKE ?) ");

        String searchText = "%" + keyword.trim() + "%";

        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
    }

    if (!isEmpty(status)) {
        sql.append("AND p.payment_status = ? ");
        params.add(normalizePaymentStatusForDB(status));
    }

    if (!isEmpty(method)) {
        sql.append("AND p.payment_method = ? ");
        params.add(normalizePaymentMethodForDB(method));
    }

    sql.append("ORDER BY p.payment_id DESC");

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();
        ps = con.prepareStatement(sql.toString());

        setParameters(ps, params);

        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> map = new HashMap<String, Object>();

            map.put("paymentId", rs.getInt("payment_id"));
            map.put("payment_id", rs.getInt("payment_id"));

            map.put("orderId", rs.getInt("order_id"));
            map.put("order_id", rs.getInt("order_id"));

            map.put("amount", rs.getDouble("amount"));

            map.put("paymentMethod", rs.getString("payment_method"));
            map.put("payment_method", rs.getString("payment_method"));

            map.put("transactionReference", rs.getString("transaction_reference"));
            map.put("transaction_reference", rs.getString("transaction_reference"));

            /*
               Keep transactionId also because some JSP code may read this key.
            */
            map.put("transactionId", rs.getString("transaction_reference"));
            map.put("transaction_id", rs.getString("transaction_reference"));

            map.put("paymentStatus", rs.getString("payment_status"));
            map.put("payment_status", rs.getString("payment_status"));

            map.put("paidAt", rs.getString("paid_at"));
            map.put("paid_at", rs.getString("paid_at"));

            map.put("createdAt", rs.getString("created_at"));
            map.put("created_at", rs.getString("created_at"));

            map.put("orderNo", rs.getString("order_no"));
            map.put("order_no", rs.getString("order_no"));
            map.put("orderNumber", rs.getString("order_no"));
            map.put("order_number", rs.getString("order_no"));

            map.put("buyerName", rs.getString("buyer_name"));
            map.put("buyer_name", rs.getString("buyer_name"));

            map.put("buyerEmail", rs.getString("buyer_email"));
            map.put("buyer_email", rs.getString("buyer_email"));

            map.put("buyerPhone", rs.getString("buyer_phone"));
            map.put("buyer_phone", rs.getString("buyer_phone"));

            list.add(map);
        }

    } catch (SQLException e) {
        e.printStackTrace();

    } finally {
        close(rs);
        close(ps);
        close(con);
    }

    return list;
}

public boolean updatePaymentStatus(int paymentId, String status) {

    String paymentStatus = normalizePaymentStatusForDB(status);

    if (paymentId <= 0 || isEmpty(paymentStatus)) {
        return false;
    }

    Connection con = null;
    PreparedStatement psFind = null;
    PreparedStatement psPayment = null;
    PreparedStatement psOrder = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        int orderId = 0;

        String findSql = "SELECT order_id FROM payments WHERE payment_id = ?";

        psFind = con.prepareStatement(findSql);
        psFind.setInt(1, paymentId);

        rs = psFind.executeQuery();

        if (rs.next()) {
            orderId = rs.getInt("order_id");
        }

        if (orderId <= 0) {
            con.rollback();
            return false;
        }

        String updatePaymentSql;

        if ("PAID".equalsIgnoreCase(paymentStatus)) {
            updatePaymentSql = "UPDATE payments "
                    + "SET payment_status = ?, paid_at = NOW() "
                    + "WHERE payment_id = ?";
        } else if ("PENDING".equalsIgnoreCase(paymentStatus)
                || "FAILED".equalsIgnoreCase(paymentStatus)) {
            updatePaymentSql = "UPDATE payments "
                    + "SET payment_status = ?, paid_at = NULL "
                    + "WHERE payment_id = ?";
        } else {
            updatePaymentSql = "UPDATE payments "
                    + "SET payment_status = ? "
                    + "WHERE payment_id = ?";
        }

        psPayment = con.prepareStatement(updatePaymentSql);
        psPayment.setString(1, paymentStatus);
        psPayment.setInt(2, paymentId);

        int paymentRows = psPayment.executeUpdate();

        if (paymentRows <= 0) {
            con.rollback();
            return false;
        }

        String updateOrderSql = "UPDATE orders "
                + "SET payment_status = ?, updated_at = NOW() "
                + "WHERE order_id = ?";

        psOrder = con.prepareStatement(updateOrderSql);
        psOrder.setString(1, paymentStatus);
        psOrder.setInt(2, orderId);
        psOrder.executeUpdate();

        con.commit();
        return true;

    } catch (SQLException e) {
        e.printStackTrace();

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }

        return false;

    } finally {
        close(rs);
        close(psFind);
        close(psPayment);
        close(psOrder);

        try {
            if (con != null) {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        close(con);
    }
}

public boolean markPaymentPaid(int paymentId) {
    return updatePaymentStatus(paymentId, "PAID");
}

public boolean refundPayment(int paymentId) {
    return updatePaymentStatus(paymentId, "REFUNDED");
}

public boolean cancelPayment(int paymentId) {
    /*
       Your database has no CANCELLED payment status.
       Use FAILED instead.
    */
    return updatePaymentStatus(paymentId, "FAILED");
}

private String normalizePaymentStatusForDB(String status) {

    if (status == null || status.trim().isEmpty()) {
        return "PENDING";
    }

    String value = status.trim().toUpperCase();

    if ("PENDING".equals(value)) {
        return "PENDING";
    }

    if ("PAID".equals(value)
            || "SUCCESS".equals(value)
            || "SUCCESSFUL".equals(value)
            || "COMPLETED".equals(value)) {
        return "PAID";
    }

    if ("FAILED".equals(value)
            || "CANCELLED".equals(value)
            || "CANCELED".equals(value)
            || "REJECTED".equals(value)) {
        return "FAILED";
    }

    if ("REFUNDED".equals(value)) {
        return "REFUNDED";
    }

    return "PENDING";
}

private String normalizePaymentMethodForDB(String method) {

    if (method == null || method.trim().isEmpty()) {
        return "";
    }

    String value = method.trim().toUpperCase();

    if ("CASH".equals(value)
            || "COD".equals(value)
            || "CASH_ON_DELIVERY".equals(value)) {
        return "CASH_ON_DELIVERY";
    }

    if ("BANK".equals(value)
            || "BANK_TRANSFER".equals(value)) {
        return "BANK_TRANSFER";
    }

    if ("ONLINE".equals(value)
            || "ONLINE_PAYMENT".equals(value)
            || "CARD".equals(value)) {
        return "ONLINE_PAYMENT";
    }

    return value;
}

    /* =========================
   ORDER MANAGEMENT
   ========================= */

public List<Order> getOrders(String keyword, String status, String paymentStatus) {

    List<Order> list = new ArrayList<Order>();

    StringBuilder sql = new StringBuilder();
    List<Object> params = new ArrayList<Object>();

    sql.append("SELECT ");
    sql.append("o.order_id, ");
    sql.append("o.order_no, ");
    sql.append("o.buyer_id, ");
    sql.append("u.full_name AS buyer_name, ");
    sql.append("u.email AS buyer_email, ");
    sql.append("u.phone AS buyer_phone, ");
    sql.append("o.total_amount, ");
    sql.append("o.delivery_fee, ");
    sql.append("o.discount, ");
    sql.append("o.grand_total, ");
    sql.append("o.payment_method, ");
    sql.append("o.payment_status, ");
    sql.append("o.order_status, ");
    sql.append("o.delivery_address, ");
    sql.append("o.district, ");
    sql.append("o.city, ");
    sql.append("o.notes, ");
    sql.append("o.created_at, ");
    sql.append("o.updated_at, ");
    sql.append("(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.order_id) AS total_items ");
    sql.append("FROM orders o ");
    sql.append("INNER JOIN buyers b ON o.buyer_id = b.buyer_id ");
    sql.append("INNER JOIN users u ON b.user_id = u.user_id ");
    sql.append("WHERE 1=1 ");

    if (!isEmpty(keyword)) {
        sql.append("AND (o.order_no LIKE ? ");
        sql.append("OR u.full_name LIKE ? ");
        sql.append("OR u.email LIKE ? ");
        sql.append("OR u.phone LIKE ? ");
        sql.append("OR o.city LIKE ? ");
        sql.append("OR o.district LIKE ? ");
        sql.append("OR o.delivery_address LIKE ?) ");

        String searchText = "%" + keyword.trim() + "%";

        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
        params.add(searchText);
    }

    if (!isEmpty(status)) {
        sql.append("AND o.order_status = ? ");
        params.add(normalizeOrderStatus(status));
    }

    if (!isEmpty(paymentStatus)) {
        sql.append("AND o.payment_status = ? ");
        params.add(normalizePaymentStatus(paymentStatus));
    }

    sql.append("ORDER BY o.order_id DESC");

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(sql.toString());

        setParameters(ps, params);

        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            list.add(mapOrder(rs));
        }

        rs.close();
        ps.close();
        con.close();

    } catch (SQLException e) {
        e.printStackTrace();
    }

    return list;
}

/*
   Admin button: Confirm
   Database status should become ACCEPTED.
*/
public boolean acceptOrder(int orderId) {
    return confirmOrder(orderId);
}

public boolean confirmOrder(int orderId) {

    String sql = "UPDATE orders "
            + "SET order_status = 'ACCEPTED', updated_at = NOW() "
            + "WHERE order_id = ? "
            + "AND order_status IN ('PENDING', 'REJECTED')";

    return executeUpdate(sql, orderId);
}

/*
   Admin button: Process
   Your database does not have PROCESSING.
   So use PACKING.
*/
public boolean processOrder(int orderId) {

    String sql = "UPDATE orders "
            + "SET order_status = 'PACKING', updated_at = NOW() "
            + "WHERE order_id = ? "
            + "AND order_status IN ('PENDING', 'ACCEPTED')";

    return executeUpdate(sql, orderId);
}

/*
   Admin button: Send Delivery
   Creates delivery row if not exists.
   Then order status becomes READY_FOR_DELIVERY.
*/
public boolean sendToDelivery(int orderId) {

    Connection con = null;
    PreparedStatement ps1 = null;
    PreparedStatement ps2 = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        String insertDeliverySql = "INSERT INTO deliveries "
                + "(order_id, delivery_status, pickup_address, delivery_address, delivery_note, created_at) "
                + "SELECT o.order_id, 'NOT_ASSIGNED', '-', o.delivery_address, "
                + "'Waiting for delivery officer assignment', NOW() "
                + "FROM orders o "
                + "WHERE o.order_id = ? "
                + "AND NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id)";

        ps1 = con.prepareStatement(insertDeliverySql);
        ps1.setInt(1, orderId);
        ps1.executeUpdate();

        String updateOrderSql = "UPDATE orders "
                + "SET order_status = 'READY_FOR_DELIVERY', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status IN ('ACCEPTED', 'PACKING', 'READY_FOR_DELIVERY')";

        ps2 = con.prepareStatement(updateOrderSql);
        ps2.setInt(1, orderId);

        int rows = ps2.executeUpdate();

        if (rows <= 0) {
            con.rollback();
            return false;
        }

        con.commit();
        return true;

    } catch (SQLException e) {
        e.printStackTrace();

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }

        return false;

    } finally {
        close(ps1);
        close(ps2);

        try {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

/*
   Admin button: Complete
   Order status becomes DELIVERED.
   If delivery row exists, delivery_status also becomes DELIVERED.
*/
public boolean completeOrder(int orderId) {

    Connection con = null;
    PreparedStatement ps1 = null;
    PreparedStatement ps2 = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        String updateOrderSql = "UPDATE orders "
                + "SET order_status = 'DELIVERED', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status IN ('READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY', 'PACKING', 'ACCEPTED')";

        ps1 = con.prepareStatement(updateOrderSql);
        ps1.setInt(1, orderId);

        int rows = ps1.executeUpdate();

        if (rows <= 0) {
            con.rollback();
            return false;
        }

        String updateDeliverySql = "UPDATE deliveries "
                + "SET delivery_status = 'DELIVERED', delivered_at = NOW() "
                + "WHERE order_id = ?";

        ps2 = con.prepareStatement(updateDeliverySql);
        ps2.setInt(1, orderId);
        ps2.executeUpdate();

        con.commit();
        return true;

    } catch (SQLException e) {
        e.printStackTrace();

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }

        return false;

    } finally {
        close(ps1);
        close(ps2);

        try {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

/*
   Admin button: Cancel
*/
public boolean cancelOrder(int orderId) {

    Connection con = null;
    PreparedStatement ps1 = null;
    PreparedStatement ps2 = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        String updateOrderSql = "UPDATE orders "
                + "SET order_status = 'CANCELLED', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status NOT IN ('DELIVERED', 'CANCELLED')";

        ps1 = con.prepareStatement(updateOrderSql);
        ps1.setInt(1, orderId);

        int rows = ps1.executeUpdate();

        if (rows <= 0) {
            con.rollback();
            return false;
        }

        String updateDeliverySql = "UPDATE deliveries "
                + "SET delivery_status = 'FAILED' "
                + "WHERE order_id = ? "
                + "AND delivery_status NOT IN ('DELIVERED', 'FAILED')";

        ps2 = con.prepareStatement(updateDeliverySql);
        ps2.setInt(1, orderId);
        ps2.executeUpdate();

        con.commit();
        return true;

    } catch (SQLException e) {
        e.printStackTrace();

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }

        return false;

    } finally {
        close(ps1);
        close(ps2);

        try {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

private String normalizeOrderStatus(String status) {

    if (status == null || status.trim().isEmpty()) {
        return "";
    }

    String value = status.trim().toUpperCase();

    if ("CONFIRMED".equals(value)) {
        return "ACCEPTED";
    }

    if ("PROCESSING".equals(value)) {
        return "PACKING";
    }

    if ("PENDING".equals(value)) {
        return "PENDING";
    }

    if ("ACCEPTED".equals(value)) {
        return "ACCEPTED";
    }

    if ("REJECTED".equals(value)) {
        return "REJECTED";
    }

    if ("PACKING".equals(value)) {
        return "PACKING";
    }

    if ("READY_FOR_DELIVERY".equals(value)) {
        return "READY_FOR_DELIVERY";
    }

    if ("OUT_FOR_DELIVERY".equals(value)) {
        return "OUT_FOR_DELIVERY";
    }

    if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
        return "DELIVERED";
    }

    if ("CANCELLED".equals(value)) {
        return "CANCELLED";
    }

    return "PENDING";
}

private String normalizePaymentStatus(String status) {

    if (status == null || status.trim().isEmpty()) {
        return "";
    }

    String value = status.trim().toUpperCase();

    if ("PENDING".equals(value)) {
        return "PENDING";
    }

    if ("PAID".equals(value) || "SUCCESS".equals(value) || "COMPLETED".equals(value)) {
        return "PAID";
    }

    if ("FAILED".equals(value)) {
        return "FAILED";
    }

    if ("REFUNDED".equals(value)) {
        return "REFUNDED";
    }

    return "PENDING";
}
        /* =========================
       DELIVERY MANAGEMENT
       ========================= */

    public List<Map<String, Object>> getDeliveries(String keyword, String status) {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        boolean hasDeliveryOfficerId = columnExists("deliveries", "delivery_officer_id");
        boolean hasDeliveryStatus = columnExists("deliveries", "delivery_status");
        boolean hasStatusColumn = columnExists("deliveries", "status");
        boolean hasPickupAddress = columnExists("deliveries", "pickup_address");
        boolean hasDeliveryAddress = columnExists("deliveries", "delivery_address");
        boolean hasDeliveryNote = columnExists("deliveries", "delivery_note");
        boolean hasNotes = columnExists("deliveries", "notes");
        boolean hasAssignedAt = columnExists("deliveries", "assigned_at");
        boolean hasDeliveredAt = columnExists("deliveries", "delivered_at");
        boolean hasDeliveredDate = columnExists("deliveries", "delivered_date");
        boolean hasExpectedDate = columnExists("deliveries", "expected_date");
        boolean hasCreatedAt = columnExists("deliveries", "created_at");
        boolean hasUpdatedAt = columnExists("deliveries", "updated_at");
        boolean hasDriverName = columnExists("deliveries", "driver_name");
        boolean hasDriverPhone = columnExists("deliveries", "driver_phone");
        boolean hasTrackingNo = columnExists("deliveries", "tracking_no");
        boolean hasDeliveryFee = columnExists("deliveries", "delivery_fee");

        String deliveryStatusExpr;

        if (hasDeliveryStatus) {
            deliveryStatusExpr = "IFNULL(d.delivery_status, 'NOT_ASSIGNED')";
        } else if (hasStatusColumn) {
            deliveryStatusExpr = "IFNULL(d.status, 'NOT_ASSIGNED')";
        } else {
            deliveryStatusExpr = "'NOT_ASSIGNED'";
        }

        String deliveryOfficerIdExpr = hasDeliveryOfficerId
                ? "IFNULL(d.delivery_officer_id, 0)"
                : "0";

        String pickupAddressExpr = hasPickupAddress
                ? "IFNULL(d.pickup_address, '-')"
                : "'-'";

        String deliveryAddressExpr = hasDeliveryAddress
                ? "IFNULL(d.delivery_address, o.delivery_address)"
                : "o.delivery_address";

        String deliveryNoteExpr;

        if (hasDeliveryNote) {
            deliveryNoteExpr = "IFNULL(d.delivery_note, IFNULL(o.notes, '-'))";
        } else if (hasNotes) {
            deliveryNoteExpr = "IFNULL(d.notes, IFNULL(o.notes, '-'))";
        } else {
            deliveryNoteExpr = "IFNULL(o.notes, '-')";
        }

        String notesExpr;

        if (hasNotes) {
            notesExpr = "IFNULL(d.notes, IFNULL(o.notes, '-'))";
        } else if (hasDeliveryNote) {
            notesExpr = "IFNULL(d.delivery_note, IFNULL(o.notes, '-'))";
        } else {
            notesExpr = "IFNULL(o.notes, '-')";
        }

        String assignedAtExpr = hasAssignedAt
                ? "d.assigned_at"
                : "NULL";

        String deliveredAtExpr;

        if (hasDeliveredDate) {
            deliveredAtExpr = "d.delivered_date";
        } else if (hasDeliveredAt) {
            deliveredAtExpr = "d.delivered_at";
        } else {
            deliveredAtExpr = "NULL";
        }

        String expectedDateExpr = hasExpectedDate
                ? "d.expected_date"
                : "DATE_ADD(IFNULL(" + (hasCreatedAt ? "d.created_at" : "NULL") + ", o.created_at), INTERVAL 2 DAY)";

        String createdAtExpr = hasCreatedAt
                ? "IFNULL(d.created_at, o.created_at)"
                : "o.created_at";

        String updatedAtExpr = hasUpdatedAt
                ? "IFNULL(d.updated_at, o.updated_at)"
                : "o.updated_at";

        String driverNameExpr;

        if (hasDriverName && hasDeliveryOfficerId) {
            driverNameExpr = "IFNULL(NULLIF(d.driver_name, ''), IFNULL(du.full_name, 'Not Assigned'))";
        } else if (hasDriverName) {
            driverNameExpr = "IFNULL(NULLIF(d.driver_name, ''), 'Not Assigned')";
        } else if (hasDeliveryOfficerId) {
            driverNameExpr = "IFNULL(du.full_name, 'Not Assigned')";
        } else {
            driverNameExpr = "'Not Assigned'";
        }

        String driverPhoneExpr;

        if (hasDriverPhone && hasDeliveryOfficerId) {
            driverPhoneExpr = "IFNULL(NULLIF(d.driver_phone, ''), IFNULL(du.phone, '-'))";
        } else if (hasDriverPhone) {
            driverPhoneExpr = "IFNULL(NULLIF(d.driver_phone, ''), '-')";
        } else if (hasDeliveryOfficerId) {
            driverPhoneExpr = "IFNULL(du.phone, '-')";
        } else {
            driverPhoneExpr = "'-'";
        }

        String trackingNoExpr = hasTrackingNo
                ? "IFNULL(NULLIF(d.tracking_no, ''), CONCAT('DLV-', IFNULL(d.delivery_id, o.order_id)))"
                : "CONCAT('DLV-', IFNULL(d.delivery_id, o.order_id))";

        String deliveryFeeExpr = hasDeliveryFee
                ? "IFNULL(d.delivery_fee, IFNULL(o.delivery_fee, 0))"
                : "IFNULL(o.delivery_fee, 0)";

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("IFNULL(d.delivery_id, 0) AS delivery_id, ");
        sql.append("o.order_id, ");
        sql.append(deliveryOfficerIdExpr).append(" AS delivery_officer_id, ");
        sql.append(deliveryStatusExpr).append(" AS actual_delivery_status, ");
        sql.append(pickupAddressExpr).append(" AS pickup_address, ");
        sql.append(deliveryAddressExpr).append(" AS delivery_address, ");
        sql.append(deliveryNoteExpr).append(" AS delivery_note, ");
        sql.append(notesExpr).append(" AS notes, ");
        sql.append(assignedAtExpr).append(" AS assigned_at, ");
        sql.append(deliveredAtExpr).append(" AS delivered_date, ");
        sql.append(deliveredAtExpr).append(" AS delivered_at, ");
        sql.append(expectedDateExpr).append(" AS expected_date, ");
        sql.append(createdAtExpr).append(" AS created_at, ");
        sql.append(updatedAtExpr).append(" AS updated_at, ");
        sql.append(driverNameExpr).append(" AS driver_name, ");
        sql.append(driverPhoneExpr).append(" AS driver_phone, ");
        sql.append(trackingNoExpr).append(" AS tracking_no, ");
        sql.append(deliveryFeeExpr).append(" AS delivery_fee, ");

        sql.append("o.order_no, ");
        sql.append("o.order_status, ");
        sql.append("o.total_amount, ");
        sql.append("o.discount, ");
        sql.append("o.grand_total, ");
        sql.append("o.grand_total AS order_total, ");
        sql.append("o.payment_method, ");
        sql.append("o.payment_status, ");
        sql.append("o.district, ");
        sql.append("o.city, ");
        sql.append("o.created_at AS order_created_at, ");

        sql.append("bu.full_name AS buyer_name, ");
        sql.append("bu.email AS buyer_email, ");
        sql.append("bu.phone AS buyer_phone, ");

        sql.append("(SELECT IFNULL(GROUP_CONCAT(DISTINCT fu.full_name SEPARATOR ', '), '-') ");
        sql.append(" FROM order_items oi ");
        sql.append(" LEFT JOIN products fp ON oi.product_id = fp.product_id ");
        sql.append(" LEFT JOIN farmers ff ON fp.farmer_id = ff.farmer_id ");
        sql.append(" LEFT JOIN users fu ON ff.user_id = fu.user_id ");
        sql.append(" WHERE oi.order_id = o.order_id) AS farmer_name, ");

        sql.append("(SELECT IFNULL(GROUP_CONCAT(DISTINCT fu.phone SEPARATOR ', '), '-') ");
        sql.append(" FROM order_items oi ");
        sql.append(" LEFT JOIN products fp ON oi.product_id = fp.product_id ");
        sql.append(" LEFT JOIN farmers ff ON fp.farmer_id = ff.farmer_id ");
        sql.append(" LEFT JOIN users fu ON ff.user_id = fu.user_id ");
        sql.append(" WHERE oi.order_id = o.order_id) AS farmer_phone, ");

        if (hasDeliveryOfficerId) {
            sql.append("IFNULL(du.full_name, 'Not Assigned') AS delivery_officer_name, ");
            sql.append("IFNULL(du.phone, '-') AS delivery_officer_phone, ");
            sql.append("IFNULL(dof.vehicle_no, '-') AS vehicle_no ");
        } else {
            sql.append("'Not Assigned' AS delivery_officer_name, ");
            sql.append("'-' AS delivery_officer_phone, ");
            sql.append("'-' AS vehicle_no ");
        }

        sql.append("FROM orders o ");
        sql.append("INNER JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("INNER JOIN users bu ON b.user_id = bu.user_id ");
        sql.append("LEFT JOIN deliveries d ON o.order_id = d.order_id ");

        if (hasDeliveryOfficerId) {
            sql.append("LEFT JOIN delivery_officers dof ON d.delivery_officer_id = dof.delivery_officer_id ");
            sql.append("LEFT JOIN users du ON dof.user_id = du.user_id ");
        }

        sql.append("WHERE ( ");
        sql.append("o.order_status IN ('READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY', 'DELIVERED') ");
        sql.append("OR d.delivery_id IS NOT NULL ");
        sql.append(") ");

        if (!isEmpty(keyword)) {
            sql.append("AND (CAST(o.order_id AS CHAR) LIKE ? ");
            sql.append("OR o.order_no LIKE ? ");
            sql.append("OR bu.full_name LIKE ? ");
            sql.append("OR bu.email LIKE ? ");
            sql.append("OR bu.phone LIKE ? ");
            sql.append("OR o.delivery_address LIKE ? ");
            sql.append("OR o.city LIKE ? ");
            sql.append("OR o.district LIKE ? ");
            sql.append("OR o.payment_method LIKE ? ");
            sql.append("OR o.payment_status LIKE ? ");

            if (hasDeliveryOfficerId) {
                sql.append("OR du.full_name LIKE ? ");
            }

            if (hasTrackingNo) {
                sql.append("OR d.tracking_no LIKE ? ");
            }

            if (hasDriverName) {
                sql.append("OR d.driver_name LIKE ? ");
            }

            if (hasDriverPhone) {
                sql.append("OR d.driver_phone LIKE ? ");
            }

            sql.append(") ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);

            if (hasDeliveryOfficerId) {
                params.add(searchText);
            }

            if (hasTrackingNo) {
                params.add(searchText);
            }

            if (hasDriverName) {
                params.add(searchText);
            }

            if (hasDriverPhone) {
                params.add(searchText);
            }
        }

        sql.append("ORDER BY o.order_id DESC");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                String dbDeliveryStatus = rs.getString("actual_delivery_status");
                String orderStatus = rs.getString("order_status");
                String displayStatus = normalizeDeliveryDisplayStatus(dbDeliveryStatus, orderStatus);

                if (!isEmpty(status) && !statusMatches(displayStatus, status)) {
                    continue;
                }

                Map<String, Object> map = new HashMap<String, Object>();

                map.put("deliveryId", rs.getInt("delivery_id"));
                map.put("delivery_id", rs.getInt("delivery_id"));

                map.put("orderId", rs.getInt("order_id"));
                map.put("order_id", rs.getInt("order_id"));

                map.put("deliveryOfficerId", rs.getInt("delivery_officer_id"));
                map.put("delivery_officer_id", rs.getInt("delivery_officer_id"));

                map.put("deliveryStatus", displayStatus);
                map.put("delivery_status", displayStatus);
                map.put("status", displayStatus);

                map.put("actualDeliveryStatus", dbDeliveryStatus);
                map.put("actual_delivery_status", dbDeliveryStatus);

                map.put("pickupAddress", rs.getString("pickup_address"));
                map.put("pickup_address", rs.getString("pickup_address"));

                map.put("deliveryAddress", rs.getString("delivery_address"));
                map.put("delivery_address", rs.getString("delivery_address"));

                map.put("deliveryNote", rs.getString("delivery_note"));
                map.put("delivery_note", rs.getString("delivery_note"));

                map.put("notes", rs.getString("notes"));

                map.put("assignedAt", rs.getString("assigned_at"));
                map.put("assigned_at", rs.getString("assigned_at"));

                map.put("expectedDate", rs.getString("expected_date"));
                map.put("expected_date", rs.getString("expected_date"));

                map.put("deliveredAt", rs.getString("delivered_at"));
                map.put("delivered_at", rs.getString("delivered_at"));

                map.put("deliveredDate", rs.getString("delivered_date"));
                map.put("delivered_date", rs.getString("delivered_date"));

                map.put("createdAt", rs.getString("created_at"));
                map.put("created_at", rs.getString("created_at"));

                map.put("updatedAt", rs.getString("updated_at"));
                map.put("updated_at", rs.getString("updated_at"));

                map.put("driverName", rs.getString("driver_name"));
                map.put("driver_name", rs.getString("driver_name"));

                map.put("driverPhone", rs.getString("driver_phone"));
                map.put("driver_phone", rs.getString("driver_phone"));

                map.put("trackingNo", rs.getString("tracking_no"));
                map.put("tracking_no", rs.getString("tracking_no"));

                map.put("orderNo", rs.getString("order_no"));
                map.put("order_no", rs.getString("order_no"));
                map.put("orderNumber", rs.getString("order_no"));
                map.put("order_number", rs.getString("order_no"));

                map.put("orderStatus", rs.getString("order_status"));
                map.put("order_status", rs.getString("order_status"));

                map.put("totalAmount", rs.getDouble("total_amount"));
                map.put("total_amount", rs.getDouble("total_amount"));

                map.put("deliveryFee", rs.getDouble("delivery_fee"));
                map.put("delivery_fee", rs.getDouble("delivery_fee"));

                map.put("discount", rs.getDouble("discount"));

                map.put("grandTotal", rs.getDouble("grand_total"));
                map.put("grand_total", rs.getDouble("grand_total"));
                map.put("orderTotal", rs.getDouble("order_total"));
                map.put("order_total", rs.getDouble("order_total"));
                map.put("amount", rs.getDouble("grand_total"));

                map.put("paymentMethod", rs.getString("payment_method"));
                map.put("payment_method", rs.getString("payment_method"));

                map.put("paymentStatus", rs.getString("payment_status"));
                map.put("payment_status", rs.getString("payment_status"));

                map.put("district", rs.getString("district"));
                map.put("city", rs.getString("city"));

                map.put("orderDate", rs.getString("order_created_at"));
                map.put("order_date", rs.getString("order_created_at"));

                map.put("buyerName", rs.getString("buyer_name"));
                map.put("buyer_name", rs.getString("buyer_name"));

                map.put("buyerEmail", rs.getString("buyer_email"));
                map.put("buyer_email", rs.getString("buyer_email"));

                map.put("buyerPhone", rs.getString("buyer_phone"));
                map.put("buyer_phone", rs.getString("buyer_phone"));

                map.put("farmerName", rs.getString("farmer_name"));
                map.put("farmer_name", rs.getString("farmer_name"));

                map.put("farmerPhone", rs.getString("farmer_phone"));
                map.put("farmer_phone", rs.getString("farmer_phone"));

                map.put("deliveryOfficerName", rs.getString("delivery_officer_name"));
                map.put("delivery_officer_name", rs.getString("delivery_officer_name"));

                map.put("officerName", rs.getString("delivery_officer_name"));
                map.put("officer_name", rs.getString("delivery_officer_name"));

                map.put("deliveryOfficerPhone", rs.getString("delivery_officer_phone"));
                map.put("delivery_officer_phone", rs.getString("delivery_officer_phone"));

                map.put("vehicleNo", rs.getString("vehicle_no"));
                map.put("vehicle_no", rs.getString("vehicle_no"));

                list.add(map);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return list;
    }

    public boolean updateDeliveryStatus(int orderId, String status) {

        String orderStatus = normalizeOrderStatusForDelivery(status);
        String deliveryStatus = normalizeDeliveryStatusForDB(status);

        if (orderId <= 0 || isEmpty(orderStatus) || isEmpty(deliveryStatus)) {
            return false;
        }

        Connection con = null;
        PreparedStatement psInsertDelivery = null;
        PreparedStatement psUpdateOrder = null;
        PreparedStatement psUpdateDelivery = null;
        PreparedStatement psUpdateOrderPayment = null;
        PreparedStatement psUpdatePayment = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String insertDeliverySql = "INSERT INTO deliveries "
                    + "(order_id, delivery_status, pickup_address, delivery_address, delivery_note, created_at) "
                    + "SELECT o.order_id, 'NOT_ASSIGNED', '-', o.delivery_address, "
                    + "'Waiting for delivery process', NOW() "
                    + "FROM orders o "
                    + "WHERE o.order_id = ? "
                    + "AND NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id)";

            psInsertDelivery = con.prepareStatement(insertDeliverySql);
            psInsertDelivery.setInt(1, orderId);
            psInsertDelivery.executeUpdate();

            String updateOrderSql;

            if ("OUT_FOR_DELIVERY".equals(orderStatus)) {
                updateOrderSql = "UPDATE orders "
                        + "SET order_status = 'OUT_FOR_DELIVERY', updated_at = NOW() "
                        + "WHERE order_id = ? "
                        + "AND order_status IN ('READY_FOR_DELIVERY', 'PACKING', 'ACCEPTED', 'OUT_FOR_DELIVERY')";

            } else if ("DELIVERED".equals(orderStatus)) {
                updateOrderSql = "UPDATE orders "
                        + "SET order_status = 'DELIVERED', updated_at = NOW() "
                        + "WHERE order_id = ? "
                        + "AND order_status IN ('READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY', 'PACKING', 'ACCEPTED')";

            } else if ("CANCELLED".equals(orderStatus)) {
                updateOrderSql = "UPDATE orders "
                        + "SET order_status = 'CANCELLED', updated_at = NOW() "
                        + "WHERE order_id = ? "
                        + "AND order_status NOT IN ('DELIVERED', 'CANCELLED')";

            } else {
                updateOrderSql = "UPDATE orders "
                        + "SET order_status = 'READY_FOR_DELIVERY', updated_at = NOW() "
                        + "WHERE order_id = ? "
                        + "AND order_status IN ('PACKING', 'ACCEPTED', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY')";
            }

            psUpdateOrder = con.prepareStatement(updateOrderSql);
            psUpdateOrder.setInt(1, orderId);

            int orderRows = psUpdateOrder.executeUpdate();

            if (orderRows <= 0) {
                con.rollback();
                return false;
            }

            StringBuilder updateDeliverySql = new StringBuilder();
            List<Object> deliveryParams = new ArrayList<Object>();

            updateDeliverySql.append("UPDATE deliveries SET ");

            int setCount = 0;

            if (columnExists("deliveries", "delivery_status")) {
                setCount = appendSetPart(updateDeliverySql, deliveryParams, setCount, "delivery_status", deliveryStatus);
            } else if (columnExists("deliveries", "status")) {
                setCount = appendSetPart(updateDeliverySql, deliveryParams, setCount, "status", deliveryStatus);
            }

            String note = "Waiting for delivery process";

            if ("OUT_FOR_DELIVERY".equals(orderStatus)) {
                note = "Delivery started";
            } else if ("DELIVERED".equals(orderStatus)) {
                note = "Delivered successfully";
            } else if ("CANCELLED".equals(orderStatus)) {
                note = "Delivery cancelled";
            }

            if (columnExists("deliveries", "delivery_note")) {
                setCount = appendSetPart(updateDeliverySql, deliveryParams, setCount, "delivery_note", note);
            } else if (columnExists("deliveries", "notes")) {
                setCount = appendSetPart(updateDeliverySql, deliveryParams, setCount, "notes", note);
            }

            if ("OUT_FOR_DELIVERY".equals(orderStatus) && columnExists("deliveries", "assigned_at")) {
                if (setCount > 0) {
                    updateDeliverySql.append(", ");
                }
                updateDeliverySql.append("assigned_at = IFNULL(assigned_at, NOW())");
                setCount++;
            }

            if ("DELIVERED".equals(orderStatus)) {
                if (columnExists("deliveries", "delivered_at")) {
                    if (setCount > 0) {
                        updateDeliverySql.append(", ");
                    }
                    updateDeliverySql.append("delivered_at = NOW()");
                    setCount++;
                }

                if (columnExists("deliveries", "delivered_date")) {
                    if (setCount > 0) {
                        updateDeliverySql.append(", ");
                    }
                    updateDeliverySql.append("delivered_date = NOW()");
                    setCount++;
                }
            }

            if (!"DELIVERED".equals(orderStatus)) {
                if (columnExists("deliveries", "delivered_at")) {
                    if (setCount > 0) {
                        updateDeliverySql.append(", ");
                    }
                    updateDeliverySql.append("delivered_at = NULL");
                    setCount++;
                }

                if (columnExists("deliveries", "delivered_date")) {
                    if (setCount > 0) {
                        updateDeliverySql.append(", ");
                    }
                    updateDeliverySql.append("delivered_date = NULL");
                    setCount++;
                }
            }

            if (columnExists("deliveries", "updated_at")) {
                if (setCount > 0) {
                    updateDeliverySql.append(", ");
                }
                updateDeliverySql.append("updated_at = NOW()");
                setCount++;
            }

            if (setCount <= 0) {
                con.rollback();
                return false;
            }

            updateDeliverySql.append(" WHERE order_id = ?");

            psUpdateDelivery = con.prepareStatement(updateDeliverySql.toString());

            int index = 1;

            for (Object param : deliveryParams) {
                psUpdateDelivery.setObject(index, param);
                index++;
            }

            psUpdateDelivery.setInt(index, orderId);
            psUpdateDelivery.executeUpdate();

            if ("DELIVERED".equals(orderStatus)) {

                String updateOrderPaymentSql = "UPDATE orders "
                        + "SET payment_status = 'PAID', updated_at = NOW() "
                        + "WHERE order_id = ? "
                        + "AND payment_method = 'CASH_ON_DELIVERY'";

                psUpdateOrderPayment = con.prepareStatement(updateOrderPaymentSql);
                psUpdateOrderPayment.setInt(1, orderId);
                psUpdateOrderPayment.executeUpdate();

                String updatePaymentSql = "UPDATE payments p "
                        + "INNER JOIN orders o ON p.order_id = o.order_id "
                        + "SET p.payment_status = 'PAID', "
                        + "p.paid_at = IFNULL(p.paid_at, NOW()) "
                        + "WHERE p.order_id = ? "
                        + "AND o.payment_method = 'CASH_ON_DELIVERY' "
                        + "AND p.payment_status <> 'PAID'";

                psUpdatePayment = con.prepareStatement(updatePaymentSql);
                psUpdatePayment.setInt(1, orderId);
                psUpdatePayment.executeUpdate();
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            return false;

        } finally {
            close(psInsertDelivery);
            close(psUpdateOrder);
            close(psUpdateDelivery);
            close(psUpdateOrderPayment);
            close(psUpdatePayment);

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            close(con);
        }
    }

    public boolean updateDeliveryStatusByDeliveryId(int deliveryId, String status) {

        if (deliveryId <= 0) {
            return false;
        }

        int orderId = getOrderIdByDeliveryId(deliveryId);

        if (orderId <= 0) {
            return false;
        }

        return updateDeliveryStatus(orderId, status);
    }

    public int getOrderIdByDeliveryId(int deliveryId) {

        if (deliveryId <= 0) {
            return 0;
        }

        int orderId = 0;

        String sql = "SELECT order_id FROM deliveries WHERE delivery_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryId);

            rs = ps.executeQuery();

            if (rs.next()) {
                orderId = rs.getInt("order_id");
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return orderId;
    }

    public boolean assignDelivery(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        String sql = "UPDATE deliveries d "
                + "SET d.delivery_officer_id = ("
                + "    SELECT delivery_officer_id FROM ("
                + "        SELECT dof.delivery_officer_id "
                + "        FROM delivery_officers dof "
                + "        INNER JOIN users u ON dof.user_id = u.user_id "
                + "        WHERE u.status = 'ACTIVE' "
                + "        ORDER BY dof.delivery_officer_id ASC "
                + "        LIMIT 1"
                + "    ) AS selected_officer"
                + "), "
                + "d.assigned_at = NOW(), "
                + "d.delivery_note = 'Delivery officer assigned' "
                + "WHERE d.delivery_id = ?";

        return executeUpdate(sql, deliveryId);
    }

    public boolean markPickedUp(int deliveryId) {
        return markOutForDelivery(deliveryId);
    }

    public boolean markOutForDelivery(int deliveryId) {
        return updateDeliveryStatusByDeliveryId(deliveryId, "OUT_FOR_DELIVERY");
    }

    public boolean markDelivered(int deliveryId) {
        return updateDeliveryStatusByDeliveryId(deliveryId, "DELIVERED");
    }

    public boolean markDeliveryFailed(int deliveryId) {
        return updateDeliveryStatusByDeliveryId(deliveryId, "CANCELLED");
    }

    public boolean cancelDelivery(int deliveryId) {
        return updateDeliveryStatusByDeliveryId(deliveryId, "CANCELLED");
    }

    private String normalizeOrderStatusForDelivery(String status) {

        if (status == null || status.trim().isEmpty()) {
            return "READY_FOR_DELIVERY";
        }

        String value = status.trim().toUpperCase();

        if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
            return "DELIVERED";
        }

        if ("CANCELLED".equals(value)
                || "CANCELED".equals(value)
                || "FAILED".equals(value)
                || "REJECTED".equals(value)) {
            return "CANCELLED";
        }

        if ("OUT_FOR_DELIVERY".equals(value)
                || "ON_THE_WAY".equals(value)
                || "PICKED_UP".equals(value)
                || "SHIPPED".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        return "READY_FOR_DELIVERY";
    }

    private String normalizeDeliveryStatusForDB(String status) {

        if (status == null || status.trim().isEmpty()) {
            return "NOT_ASSIGNED";
        }

        String value = status.trim().toUpperCase();

        if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
            return "DELIVERED";
        }

        if ("CANCELLED".equals(value)
                || "CANCELED".equals(value)
                || "FAILED".equals(value)
                || "REJECTED".equals(value)) {
            return "FAILED";
        }

        if ("OUT_FOR_DELIVERY".equals(value)
                || "ON_THE_WAY".equals(value)
                || "PICKED_UP".equals(value)
                || "SHIPPED".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        return "NOT_ASSIGNED";
    }

    private String normalizeDeliveryDisplayStatus(String deliveryStatus, String orderStatus) {

        String deliveryValue = deliveryStatus == null ? "" : deliveryStatus.trim().toUpperCase();
        String orderValue = orderStatus == null ? "" : orderStatus.trim().toUpperCase();

        if ("DELIVERED".equals(deliveryValue) || "DELIVERED".equals(orderValue)) {
            return "DELIVERED";
        }

        if ("FAILED".equals(deliveryValue)
                || "CANCELLED".equals(deliveryValue)
                || "CANCELLED".equals(orderValue)) {
            return "CANCELLED";
        }

        if ("OUT_FOR_DELIVERY".equals(deliveryValue)
                || "PICKED_UP".equals(deliveryValue)
                || "SHIPPED".equals(deliveryValue)
                || "OUT_FOR_DELIVERY".equals(orderValue)) {
            return "ON_THE_WAY";
        }

        if ("ASSIGNED".equals(deliveryValue)) {
            return "ASSIGNED";
        }

        return "PENDING";
    }

    private boolean statusMatches(String displayStatus, String filterStatus) {

        if (isEmpty(filterStatus)) {
            return true;
        }

        String display = displayStatus == null ? "" : displayStatus.trim().toUpperCase();
        String filter = filterStatus.trim().toUpperCase();

        if (display.equals(filter)) {
            return true;
        }

        if ("ON_THE_WAY".equals(filter) && "OUT_FOR_DELIVERY".equals(display)) {
            return true;
        }

        if ("OUT_FOR_DELIVERY".equals(filter) && "ON_THE_WAY".equals(display)) {
            return true;
        }

        if ("CANCELLED".equals(filter) && "FAILED".equals(display)) {
            return true;
        }

        return false;
    }

    private int appendSetPart(StringBuilder sql,
                              List<Object> params,
                              int setCount,
                              String columnName,
                              Object value) {

        if (setCount > 0) {
            sql.append(", ");
        }

        sql.append(columnName).append(" = ?");
        params.add(value);

        return setCount + 1;
    }

    private boolean columnExists(String tableName, String columnName) {

        if (isEmpty(tableName) || isEmpty(columnName)) {
            return false;
        }

        String sql = "SELECT COUNT(*) AS total "
                + "FROM information_schema.columns "
                + "WHERE table_schema = DATABASE() "
                + "AND table_name = ? "
                + "AND column_name = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, tableName);
            ps.setString(2, columnName);

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("total") > 0;
            }

            return false;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            close(rs);
            close(ps);
            close(con);
        }
    }

    /* =========================
       REVIEW MANAGEMENT
       ========================= */

    public List<Map<String, Object>> getReviews(String keyword, String status, String rating) {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("r.review_id, ");
        sql.append("r.order_id, ");
        sql.append("r.buyer_id, ");
        sql.append("r.farmer_id, ");
        sql.append("r.product_id, ");
        sql.append("IFNULL(r.rating, 0) AS rating, ");
        sql.append("IFNULL(r.review_text, '') AS review_text, ");
        sql.append("IFNULL(r.status, 'VISIBLE') AS status, ");
        sql.append("r.created_at, ");

        sql.append("IFNULL(bu.full_name, '-') AS buyer_name, ");
        sql.append("IFNULL(fu.full_name, '-') AS farmer_name, ");
        sql.append("IFNULL(p.product_name, '-') AS product_name ");

        sql.append("FROM reviews r ");
        sql.append("LEFT JOIN buyers b ON r.buyer_id = b.buyer_id ");
        sql.append("LEFT JOIN users bu ON b.user_id = bu.user_id ");
        sql.append("LEFT JOIN farmers f ON r.farmer_id = f.farmer_id ");
        sql.append("LEFT JOIN users fu ON f.user_id = fu.user_id ");
        sql.append("LEFT JOIN products p ON r.product_id = p.product_id ");
        sql.append("WHERE 1=1 ");

        if (!isEmpty(keyword)) {
            sql.append("AND (CAST(r.review_id AS CHAR) LIKE ? ");
            sql.append("OR CAST(r.order_id AS CHAR) LIKE ? ");
            sql.append("OR r.review_text LIKE ? ");
            sql.append("OR bu.full_name LIKE ? ");
            sql.append("OR fu.full_name LIKE ? ");
            sql.append("OR p.product_name LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(status)) {
            sql.append("AND r.status = ? ");
            params.add(normalizeReviewStatus(status));
        }

        if (!isEmpty(rating)) {
            try {
                int ratingValue = Integer.parseInt(rating.trim());

                if (ratingValue >= 1 && ratingValue <= 5) {
                    sql.append("AND r.rating = ? ");
                    params.add(ratingValue);
                }

            } catch (NumberFormatException e) {
                // Ignore invalid rating filter
            }
        }

        sql.append("ORDER BY r.review_id DESC");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<String, Object>();

                map.put("reviewId", rs.getInt("review_id"));
                map.put("review_id", rs.getInt("review_id"));

                map.put("orderId", rs.getInt("order_id"));
                map.put("order_id", rs.getInt("order_id"));

                map.put("buyerId", rs.getInt("buyer_id"));
                map.put("buyer_id", rs.getInt("buyer_id"));

                map.put("farmerId", rs.getInt("farmer_id"));
                map.put("farmer_id", rs.getInt("farmer_id"));

                map.put("productId", rs.getInt("product_id"));
                map.put("product_id", rs.getInt("product_id"));

                map.put("rating", rs.getInt("rating"));

                map.put("reviewText", rs.getString("review_text"));
                map.put("review_text", rs.getString("review_text"));

                map.put("status", rs.getString("status"));
                map.put("reviewStatus", rs.getString("status"));
                map.put("review_status", rs.getString("status"));

                map.put("createdAt", rs.getString("created_at"));
                map.put("created_at", rs.getString("created_at"));

                map.put("buyerName", rs.getString("buyer_name"));
                map.put("buyer_name", rs.getString("buyer_name"));

                map.put("farmerName", rs.getString("farmer_name"));
                map.put("farmer_name", rs.getString("farmer_name"));

                map.put("productName", rs.getString("product_name"));
                map.put("product_name", rs.getString("product_name"));

                list.add(map);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return list;
    }

    public boolean hideReview(int reviewId) {
        String sql = "UPDATE reviews SET status = 'HIDDEN' WHERE review_id = ?";
        return executeUpdate(sql, reviewId);
    }

    public boolean showReview(int reviewId) {
        String sql = "UPDATE reviews SET status = 'VISIBLE' WHERE review_id = ?";
        return executeUpdate(sql, reviewId);
    }

    public boolean deleteReview(int reviewId) {
        String sql = "DELETE FROM reviews WHERE review_id = ?";
        return executeUpdate(sql, reviewId);
    }

    private String normalizeReviewStatus(String status) {

        if (status == null || status.trim().isEmpty()) {
            return "";
        }

        String value = status.trim().toUpperCase();

        if ("VISIBLE".equals(value) || "ACTIVE".equals(value) || "APPROVED".equals(value)) {
            return "VISIBLE";
        }

        if ("HIDDEN".equals(value) || "BLOCKED".equals(value) || "REJECTED".equals(value)) {
            return "HIDDEN";
        }

        if ("PENDING".equals(value)) {
            return "PENDING";
        }

        return "VISIBLE";
    }
    /* =========================
       NOTIFICATION MANAGEMENT
       ========================= */

    public List<Notification> getNotifications(String keyword, String type, String readStatus) {

        List<Notification> list = new ArrayList<Notification>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("n.notification_id, n.user_id, n.notification_type, n.title, n.message, ");
        sql.append("n.is_read, n.created_at, ");
        sql.append("u.full_name AS user_full_name, u.email AS user_email, r.role_name ");
        sql.append("FROM notifications n ");
        sql.append("LEFT JOIN users u ON n.user_id = u.user_id ");
        sql.append("LEFT JOIN roles r ON u.role_id = r.role_id ");
        sql.append("WHERE 1=1 ");

        if (!isEmpty(keyword)) {
            sql.append("AND (n.title LIKE ? OR n.message LIKE ? OR u.full_name LIKE ? OR u.email LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(type)) {
            sql.append("AND n.notification_type = ? ");
            params.add(type.trim());
        }

        if (!isEmpty(readStatus)) {
            sql.append("AND n.is_read = ? ");
            params.add(Integer.parseInt(readStatus));
        }

        sql.append("ORDER BY n.notification_id DESC");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapNotification(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean markNotificationRead(int notificationId) {
        String sql = "UPDATE notifications SET is_read = 1 WHERE notification_id = ?";
        return executeUpdate(sql, notificationId);
    }

    public boolean markNotificationUnread(int notificationId) {
        String sql = "UPDATE notifications SET is_read = 0 WHERE notification_id = ?";
        return executeUpdate(sql, notificationId);
    }

    public boolean markAllNotificationsRead() {
        String sql = "UPDATE notifications SET is_read = 1";
        return executeUpdate(sql);
    }

    public boolean deleteNotification(int notificationId) {
        String sql = "DELETE FROM notifications WHERE notification_id = ?";
        return executeUpdate(sql, notificationId);
    }

    public boolean clearOldNotifications() {
        String sql = "DELETE FROM notifications WHERE is_read = 1";
        return executeUpdate(sql);
    }

    public boolean addNotification(int userId, String type, String title, String message) {

        String sql = "INSERT INTO notifications "
                + "(user_id, notification_type, title, message, is_read, created_at) "
                + "VALUES (?, ?, ?, ?, 0, NOW())";

        return executeUpdate(sql, userId, type, title, message);
    }

    /* =========================
       REPORT COUNTS
       ========================= */

    public int getTotalFarmers() {
        return getIntValue("SELECT COUNT(*) FROM farmers");
    }

    public int getTotalBuyers() {
        return getIntValue("SELECT COUNT(*) FROM buyers");
    }

    public int getTotalProducts() {
        return getIntValue("SELECT COUNT(*) FROM products");
    }

    public int getActiveProducts() {
        return getIntValue("SELECT COUNT(*) FROM products WHERE status IN ('ACTIVE', 'APPROVED')");
    }

    public int getLowStockProducts() {
        return getIntValue("SELECT COUNT(*) FROM products WHERE quantity <= reorder_level");
    }

    public int getTotalOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders");
    }

    public int getPendingOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'PENDING'");
    }

    public int getCompletedOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'DELIVERED'");
    }

    public int getCancelledOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'CANCELLED'");
    }

    public int getTotalCategories() {
        return getIntValue("SELECT COUNT(*) FROM categories");
    }

    public int getTotalDeliveries() {
        return getIntValue("SELECT COUNT(*) FROM deliveries");
    }

    public int getPendingDeliveries() {
        return getIntValue("SELECT COUNT(*) FROM deliveries WHERE delivery_status IN ('PENDING', 'NOT_ASSIGNED', 'ASSIGNED')");
    }

    public int getTotalPayments() {
        return getIntValue("SELECT COUNT(*) FROM payments");
    }

    public int getTotalReviews() {
        return getIntValue("SELECT COUNT(*) FROM reviews");
    }

    public int getUnreadNotifications() {
        return getIntValue("SELECT COUNT(*) FROM notifications WHERE is_read = 0");
    }

    public int getTotalAIPredictions() {
        return getIntValue("SELECT COUNT(*) FROM ai_predictions");
    }

    public double getTotalRevenue(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(SUM(p.amount), 0) ");
        sql.append("FROM payments p ");
        sql.append("WHERE p.payment_status = 'PAID' ");

        if (!isEmpty(dateFrom)) {
            sql.append("AND DATE(IFNULL(p.paid_at, p.created_at)) >= ? ");
            params.add(dateFrom.trim());
        }

        if (!isEmpty(dateTo)) {
            sql.append("AND DATE(IFNULL(p.paid_at, p.created_at)) <= ? ");
            params.add(dateTo.trim());
        }

        return getDoubleValue(sql.toString(), params);
    }

    public double getTotalRevenue() {
        return getTotalRevenue(null, null);
    }

    public double getMonthlyRevenue() {

        String sql = "SELECT IFNULL(SUM(p.amount), 0) "
                + "FROM payments p "
                + "WHERE p.payment_status = 'PAID' "
                + "AND MONTH(IFNULL(p.paid_at, p.created_at)) = MONTH(CURDATE()) "
                + "AND YEAR(IFNULL(p.paid_at, p.created_at)) = YEAR(CURDATE())";

        return getDoubleValue(sql, new ArrayList<Object>());
    }

    public double getTodayRevenue() {

        String sql = "SELECT IFNULL(SUM(p.amount), 0) "
                + "FROM payments p "
                + "WHERE p.payment_status = 'PAID' "
                + "AND DATE(IFNULL(p.paid_at, p.created_at)) = CURDATE()";

        return getDoubleValue(sql, new ArrayList<Object>());
    }

    /* =========================
       REPORT CHART DATA
       ========================= */

    public String getMonthlySalesLabels(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(IFNULL(p.paid_at, p.created_at), '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(p.amount), 0) AS value ");
        sql.append("FROM payments p ");
        sql.append("WHERE p.payment_status = 'PAID' ");

        if (!isEmpty(dateFrom)) {
            sql.append("AND DATE(IFNULL(p.paid_at, p.created_at)) >= ? ");
            params.add(dateFrom.trim());
        }

        if (!isEmpty(dateTo)) {
            sql.append("AND DATE(IFNULL(p.paid_at, p.created_at)) <= ? ");
            params.add(dateTo.trim());
        }

        sql.append("GROUP BY DATE_FORMAT(IFNULL(p.paid_at, p.created_at), '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonLabels(sql.toString(), params);
    }

    public String getMonthlySalesData(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(IFNULL(p.paid_at, p.created_at), '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(p.amount), 0) AS value ");
        sql.append("FROM payments p ");
        sql.append("WHERE p.payment_status = 'PAID' ");

        if (!isEmpty(dateFrom)) {
            sql.append("AND DATE(IFNULL(p.paid_at, p.created_at)) >= ? ");
            params.add(dateFrom.trim());
        }

        if (!isEmpty(dateTo)) {
            sql.append("AND DATE(IFNULL(p.paid_at, p.created_at)) <= ? ");
            params.add(dateTo.trim());
        }

        sql.append("GROUP BY DATE_FORMAT(IFNULL(p.paid_at, p.created_at), '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonValues(sql.toString(), params);
    }

    public String getCategoryLabels() {

        String sql = "SELECT c.category_name AS label, COUNT(p.product_id) AS value "
                + "FROM categories c "
                + "LEFT JOIN products p ON c.category_id = p.category_id "
                + "GROUP BY c.category_id, c.category_name "
                + "ORDER BY c.category_name ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getCategoryProductData() {

        String sql = "SELECT c.category_name AS label, COUNT(p.product_id) AS value "
                + "FROM categories c "
                + "LEFT JOIN products p ON c.category_id = p.category_id "
                + "GROUP BY c.category_id, c.category_name "
                + "ORDER BY c.category_name ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getCategoryStockData() {

        String sql = "SELECT c.category_name AS label, IFNULL(SUM(p.quantity), 0) AS value "
                + "FROM categories c "
                + "LEFT JOIN products p ON c.category_id = p.category_id "
                + "GROUP BY c.category_id, c.category_name "
                + "ORDER BY c.category_name ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getOrderStatusLabels() {

        String sql = "SELECT order_status AS label, COUNT(*) AS value "
                + "FROM orders "
                + "GROUP BY order_status "
                + "ORDER BY order_status ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getOrderStatusData() {

        String sql = "SELECT order_status AS label, COUNT(*) AS value "
                + "FROM orders "
                + "GROUP BY order_status "
                + "ORDER BY order_status ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getTopProductLabels() {

        String sql = "SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value "
                + "FROM order_items oi "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "GROUP BY p.product_id, p.product_name "
                + "ORDER BY value DESC "
                + "LIMIT 5";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getTopProductData() {

        String sql = "SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value "
                + "FROM order_items oi "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "GROUP BY p.product_id, p.product_name "
                + "ORDER BY value DESC "
                + "LIMIT 5";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public List<Order> getRecentOrders(int limit) {

        List<Order> list = new ArrayList<Order>();

        String sql = "SELECT "
                + "o.order_id, o.order_no, o.buyer_id, "
                + "u.full_name AS buyer_name, u.email AS buyer_email, u.phone AS buyer_phone, "
                + "o.total_amount, o.delivery_fee, o.discount, o.grand_total, "
                + "o.payment_method, o.payment_status, o.order_status, "
                + "o.delivery_address, o.district, o.city, o.notes, "
                + "o.created_at, o.updated_at, "
                + "(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.order_id) AS total_items "
                + "FROM orders o "
                + "INNER JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "INNER JOIN users u ON b.user_id = u.user_id "
                + "ORDER BY o.order_id DESC "
                + "LIMIT ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, limit);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapOrder(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    /* =========================
   AI DASHBOARD
   ========================= */

public List<Map<String, Object>> getAIPredictions() {
    return getLatestAIPredictions(100);
}

public List<Map<String, Object>> getLatestAIPredictions(int limit) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

    String sql = "SELECT "
            + "ap.prediction_id, "
            + "IFNULL(ap.entity_id, 0) AS product_id, "
            + "ap.prediction_type, "
            + "ap.prediction_message, "
            + "ap.predicted_value, "
            + "ap.confidence_score, "
            + "ap.created_at, "
            + "p.product_name "
            + "FROM ai_predictions ap "
            + "LEFT JOIN products p ON ap.entity_type = 'PRODUCT' AND ap.entity_id = p.product_id "
            + "ORDER BY ap.prediction_id DESC "
            + "LIMIT ?";

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();
        ps = con.prepareStatement(sql);

        ps.setInt(1, limit);

        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> map = new HashMap<String, Object>();

            map.put("predictionId", rs.getInt("prediction_id"));
            map.put("productId", rs.getInt("product_id"));
            map.put("productName", rs.getString("product_name"));
            map.put("predictionType", rs.getString("prediction_type"));
            map.put("predictionMessage", rs.getString("prediction_message"));
            map.put("predictedValue", rs.getDouble("predicted_value"));
            map.put("confidenceScore", rs.getDouble("confidence_score"));
            map.put("status", "ACTIVE");
            map.put("createdAt", rs.getString("created_at"));

            list.add(map);
        }

    } catch (SQLException e) {
        e.printStackTrace();

    } finally {
        closeResultSetOnly(rs);
        closeStatementOnly(ps);
        closeConnectionOnly(con);
    }

    return list;
}

public List<Map<String, Object>> getAIAlerts() {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

    String sql = "SELECT notification_id, user_id, notification_type, title, message, is_read, created_at "
            + "FROM notifications "
            + "WHERE notification_type = 'AI_ALERT' "
            + "OR title LIKE '%Stock%' "
            + "OR title LIKE '%AI%' "
            + "ORDER BY notification_id DESC";

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();
        ps = con.prepareStatement(sql);

        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> map = new HashMap<String, Object>();

            map.put("alertId", rs.getInt("notification_id"));
            map.put("userId", rs.getInt("user_id"));
            map.put("alertType", rs.getString("notification_type"));
            map.put("title", rs.getString("title"));
            map.put("message", rs.getString("message"));
            map.put("status", rs.getInt("is_read") == 1 ? "READ" : "NEW");
            map.put("createdAt", rs.getString("created_at"));

            /*
                JSP uses productName column.
                For notification alerts, show title as productName.
            */
            map.put("productName", rs.getString("title"));

            list.add(map);
        }

    } catch (SQLException e) {
        e.printStackTrace();

    } finally {
        closeResultSetOnly(rs);
        closeStatementOnly(ps);
        closeConnectionOnly(con);
    }

    return list;
}

public List<Map<String, Object>> getLowStockProductList() {

    String sql = "SELECT product_id, product_name, quantity, reorder_level, status, 0 AS sold_qty "
            + "FROM products "
            + "WHERE quantity <= reorder_level "
            + "ORDER BY quantity ASC";

    return getSimpleProductMovementList(sql);
}

public List<Map<String, Object>> getFastMovingProducts() {

    String sql = "SELECT p.product_id, p.product_name, p.quantity, p.reorder_level, p.status, "
            + "IFNULL(SUM(oi.quantity), 0) AS sold_qty "
            + "FROM products p "
            + "INNER JOIN order_items oi ON p.product_id = oi.product_id "
            + "GROUP BY p.product_id, p.product_name, p.quantity, p.reorder_level, p.status "
            + "HAVING sold_qty >= 10 "
            + "ORDER BY sold_qty DESC";

    return getSimpleProductMovementList(sql);
}

public List<Map<String, Object>> getSlowMovingProducts() {

    String sql = "SELECT p.product_id, p.product_name, p.quantity, p.reorder_level, p.status, "
            + "IFNULL(SUM(oi.quantity), 0) AS sold_qty "
            + "FROM products p "
            + "LEFT JOIN order_items oi ON p.product_id = oi.product_id "
            + "GROUP BY p.product_id, p.product_name, p.quantity, p.reorder_level, p.status "
            + "HAVING sold_qty > 0 AND sold_qty < 10 "
            + "ORDER BY sold_qty ASC";

    return getSimpleProductMovementList(sql);
}

public List<Map<String, Object>> getDeadStockProducts() {

    String sql = "SELECT p.product_id, p.product_name, p.quantity, p.reorder_level, p.status, "
            + "0 AS sold_qty "
            + "FROM products p "
            + "WHERE NOT EXISTS ( "
            + "    SELECT 1 FROM order_items oi "
            + "    WHERE oi.product_id = p.product_id "
            + ") "
            + "ORDER BY p.product_id DESC";

    return getSimpleProductMovementList(sql);
}

private List<Map<String, Object>> getSimpleProductMovementList(String sql) {

    List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();
        ps = con.prepareStatement(sql);

        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> map = new HashMap<String, Object>();

            map.put("productId", rs.getInt("product_id"));
            map.put("productName", rs.getString("product_name"));
            map.put("quantity", rs.getInt("quantity"));
            map.put("reorderLevel", rs.getInt("reorder_level"));
            map.put("status", rs.getString("status"));

            try {
                map.put("soldQty", rs.getInt("sold_qty"));
            } catch (SQLException ignored) {
                map.put("soldQty", 0);
            }

            list.add(map);
        }

    } catch (SQLException e) {
        e.printStackTrace();

    } finally {
        closeResultSetOnly(rs);
        closeStatementOnly(ps);
        closeConnectionOnly(con);
    }

    return list;
}

public String getTrendMessage() {

    double currentMonth = getMonthlyRevenue();

    String sql = "SELECT IFNULL(SUM(p.amount), 0) "
            + "FROM payments p "
            + "WHERE p.payment_status = 'PAID' "
            + "AND MONTH(IFNULL(p.paid_at, p.created_at)) = MONTH(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
            + "AND YEAR(IFNULL(p.paid_at, p.created_at)) = YEAR(DATE_SUB(CURDATE(), INTERVAL 1 MONTH))";

    double previousMonth = getDoubleValue(sql, new ArrayList<Object>());

    if (currentMonth > previousMonth) {
        return "Sales are increasing compared to the previous month. Keep promoting fast-moving products.";
    }

    if (currentMonth < previousMonth) {
        return "Sales are lower than the previous month. Check slow-moving products and improve promotions.";
    }

    return "Sales are stable compared to the previous month.";
}

public String getRecommendationMessage() {

    int lowStock = getLowStockProducts();
    int pendingOrders = getPendingOrders();

    if (lowStock > 0) {
        return "There are " + lowStock + " low-stock products. Restock these products soon to avoid missed orders.";
    }

    if (pendingOrders > 0) {
        return "There are " + pendingOrders + " pending orders. Process them quickly to improve buyer satisfaction.";
    }

    return "System looks healthy. Keep monitoring stock levels and order performance.";
}

public boolean generateLowStockNotifications() {

    Connection con = null;
    PreparedStatement ps = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        /*
            1. Low stock AI predictions
        */
        String lowStockPredictionSql = "INSERT INTO ai_predictions "
                + "(entity_type, entity_id, prediction_type, prediction_message, predicted_value, confidence_score, created_at) "
                + "SELECT "
                + "'PRODUCT', "
                + "p.product_id, "
                + "'LOW_STOCK', "
                + "CONCAT('Product ', p.product_name, ' is low in stock. Current quantity: ', p.quantity, '. Reorder level: ', p.reorder_level), "
                + "p.quantity, "
                + "0.90, "
                + "NOW() "
                + "FROM products p "
                + "WHERE p.quantity <= p.reorder_level "
                + "AND NOT EXISTS ( "
                + "    SELECT 1 FROM ai_predictions ap "
                + "    WHERE ap.entity_type = 'PRODUCT' "
                + "    AND ap.entity_id = p.product_id "
                + "    AND ap.prediction_type = 'LOW_STOCK' "
                + "    AND DATE(ap.created_at) = CURDATE() "
                + ")";

        ps = con.prepareStatement(lowStockPredictionSql);
        ps.executeUpdate();
        closeStatementOnly(ps);
        ps = null;

        /*
            2. Low stock AI notifications
            notification_type must be AI_ALERT.
        */
        String lowStockNotificationSql = "INSERT INTO notifications "
                + "(user_id, notification_type, title, message, is_read, created_at) "
                + "SELECT "
                + "f.user_id, "
                + "'AI_ALERT', "
                + "'Low Stock Alert', "
                + "CONCAT('Product ', p.product_name, ' is low in stock. Current quantity: ', p.quantity, '. Reorder level: ', p.reorder_level), "
                + "0, "
                + "NOW() "
                + "FROM products p "
                + "INNER JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "WHERE p.quantity <= p.reorder_level "
                + "AND NOT EXISTS ( "
                + "    SELECT 1 FROM notifications n "
                + "    WHERE n.user_id = f.user_id "
                + "    AND n.notification_type = 'AI_ALERT' "
                + "    AND n.title = 'Low Stock Alert' "
                + "    AND n.message = CONCAT('Product ', p.product_name, ' is low in stock. Current quantity: ', p.quantity, '. Reorder level: ', p.reorder_level) "
                + "    AND DATE(n.created_at) = CURDATE() "
                + ")";

        ps = con.prepareStatement(lowStockNotificationSql);
        ps.executeUpdate();
        closeStatementOnly(ps);
        ps = null;

        /*
            3. Fast moving AI predictions
        */
        String fastMovingPredictionSql = "INSERT INTO ai_predictions "
                + "(entity_type, entity_id, prediction_type, prediction_message, predicted_value, confidence_score, created_at) "
                + "SELECT "
                + "'PRODUCT', "
                + "x.product_id, "
                + "'FAST_MOVING', "
                + "CONCAT('Product ', x.product_name, ' is fast moving. Sold quantity: ', x.sold_qty), "
                + "x.sold_qty, "
                + "0.85, "
                + "NOW() "
                + "FROM ( "
                + "    SELECT p.product_id, p.product_name, IFNULL(SUM(oi.quantity), 0) AS sold_qty "
                + "    FROM products p "
                + "    INNER JOIN order_items oi ON p.product_id = oi.product_id "
                + "    GROUP BY p.product_id, p.product_name "
                + ") x "
                + "WHERE x.sold_qty >= 10 "
                + "AND NOT EXISTS ( "
                + "    SELECT 1 FROM ai_predictions ap "
                + "    WHERE ap.entity_type = 'PRODUCT' "
                + "    AND ap.entity_id = x.product_id "
                + "    AND ap.prediction_type = 'FAST_MOVING' "
                + "    AND DATE(ap.created_at) = CURDATE() "
                + ")";

        ps = con.prepareStatement(fastMovingPredictionSql);
        ps.executeUpdate();
        closeStatementOnly(ps);
        ps = null;

        /*
            4. Slow moving AI predictions
        */
        String slowMovingPredictionSql = "INSERT INTO ai_predictions "
                + "(entity_type, entity_id, prediction_type, prediction_message, predicted_value, confidence_score, created_at) "
                + "SELECT "
                + "'PRODUCT', "
                + "x.product_id, "
                + "'SLOW_MOVING', "
                + "CONCAT('Product ', x.product_name, ' is slow moving. Sold quantity: ', x.sold_qty), "
                + "x.sold_qty, "
                + "0.75, "
                + "NOW() "
                + "FROM ( "
                + "    SELECT p.product_id, p.product_name, IFNULL(SUM(oi.quantity), 0) AS sold_qty "
                + "    FROM products p "
                + "    LEFT JOIN order_items oi ON p.product_id = oi.product_id "
                + "    GROUP BY p.product_id, p.product_name "
                + ") x "
                + "WHERE x.sold_qty > 0 "
                + "AND x.sold_qty < 10 "
                + "AND NOT EXISTS ( "
                + "    SELECT 1 FROM ai_predictions ap "
                + "    WHERE ap.entity_type = 'PRODUCT' "
                + "    AND ap.entity_id = x.product_id "
                + "    AND ap.prediction_type = 'SLOW_MOVING' "
                + "    AND DATE(ap.created_at) = CURDATE() "
                + ")";

        ps = con.prepareStatement(slowMovingPredictionSql);
        ps.executeUpdate();
        closeStatementOnly(ps);
        ps = null;

        /*
            5. Dead stock AI predictions
        */
        String deadStockPredictionSql = "INSERT INTO ai_predictions "
                + "(entity_type, entity_id, prediction_type, prediction_message, predicted_value, confidence_score, created_at) "
                + "SELECT "
                + "'PRODUCT', "
                + "p.product_id, "
                + "'DEAD_STOCK', "
                + "CONCAT('Product ', p.product_name, ' has no sales movement.'), "
                + "0, "
                + "0.70, "
                + "NOW() "
                + "FROM products p "
                + "WHERE NOT EXISTS ( "
                + "    SELECT 1 FROM order_items oi "
                + "    WHERE oi.product_id = p.product_id "
                + ") "
                + "AND NOT EXISTS ( "
                + "    SELECT 1 FROM ai_predictions ap "
                + "    WHERE ap.entity_type = 'PRODUCT' "
                + "    AND ap.entity_id = p.product_id "
                + "    AND ap.prediction_type = 'DEAD_STOCK' "
                + "    AND DATE(ap.created_at) = CURDATE() "
                + ")";

        ps = con.prepareStatement(deadStockPredictionSql);
        ps.executeUpdate();
        closeStatementOnly(ps);
        ps = null;

        con.commit();

        /*
            Very important:
            Return true even if 0 records were inserted.
            0 records means there was nothing new to generate today.
        */
        return true;

    } catch (Exception e) {
        e.printStackTrace();

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        return false;

    } finally {
        closeStatementOnly(ps);

        try {
            if (con != null) {
                con.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        closeConnectionOnly(con);
    }
}

public boolean deleteAIPrediction(int predictionId) {
    String sql = "DELETE FROM ai_predictions WHERE prediction_id = ?";
    return executeUpdate(sql, predictionId);
}

public boolean markAIAlertRead(int alertId) {
    return markNotificationRead(alertId);
}

public boolean deleteAIAlert(int alertId) {
    return deleteNotification(alertId);
}

/*
    These helper close methods are named uniquely to avoid conflict
    with your existing AdminDAO close methods.
*/
private void closeResultSetOnly(ResultSet rs) {

    if (rs != null) {
        try {
            rs.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

private void closeStatementOnly(PreparedStatement ps) {

    if (ps != null) {
        try {
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

private void closeConnectionOnly(Connection con) {

    if (con != null) {
        try {
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
    /* =========================
       ADMIN SETTINGS
       ========================= */

    public boolean updateAdminProfile(int userId, String fullName, String email, String phone) {

        String sql = "UPDATE users "
                + "SET full_name = ?, email = ?, phone = ?, updated_at = NOW() "
                + "WHERE user_id = ?";

        return executeUpdate(sql, fullName, email, phone, userId);
    }

    public boolean changePassword(int userId, String currentPassword, String newPassword) {

        String sql = "UPDATE users "
                + "SET password_hash = SHA2(?, 256), updated_at = NOW() "
                + "WHERE user_id = ? "
                + "AND password_hash = SHA2(?, 256)";

        return executeUpdate(sql, newPassword, userId, currentPassword);
    }

    public boolean updateMarketplaceSettings() {
        return true;
    }

    public boolean updateAccountSettings() {
        return true;
    }

    public boolean updateSecuritySettings() {
        return true;
    }

    /* =========================
       MAPPING METHODS
       ========================= */

    private Farmer mapFarmer(ResultSet rs) throws SQLException {

        Farmer farmer = new Farmer();

        farmer.setFarmerId(rs.getInt("farmer_id"));
        farmer.setUserId(rs.getInt("user_id"));
        farmer.setFullName(rs.getString("full_name"));
        farmer.setEmail(rs.getString("email"));
        farmer.setPhone(rs.getString("phone"));
        farmer.setStatus(rs.getString("status"));
        farmer.setLastLogin(rs.getString("last_login"));

        farmer.setFarmName(rs.getString("farm_name"));
        farmer.setNic(rs.getString("nic"));
        farmer.setDistrict(rs.getString("district"));
        farmer.setCity(rs.getString("city"));
        farmer.setAddressLine(rs.getString("address_line"));
        farmer.setFarmDescription(rs.getString("farm_description"));
        farmer.setVerificationStatus(rs.getString("verification_status"));

        farmer.setLatitude(rs.getDouble("latitude"));
        farmer.setLongitude(rs.getDouble("longitude"));

        farmer.setTotalProducts(rs.getInt("total_products"));
        farmer.setTotalOrders(rs.getInt("total_orders"));
        farmer.setTotalIncome(rs.getDouble("total_income"));

        farmer.setCreatedAt(rs.getString("created_at"));

        return farmer;
    }

    private Buyer mapBuyer(ResultSet rs) throws SQLException {

        Buyer buyer = new Buyer();

        buyer.setBuyerId(rs.getInt("buyer_id"));
        buyer.setUserId(rs.getInt("user_id"));
        buyer.setFullName(rs.getString("full_name"));
        buyer.setEmail(rs.getString("email"));
        buyer.setPhone(rs.getString("phone"));
        buyer.setStatus(rs.getString("status"));
        buyer.setLastLogin(rs.getString("last_login"));

        buyer.setDistrict(rs.getString("district"));
        buyer.setCity(rs.getString("city"));
        buyer.setAddressLine(rs.getString("address_line"));

        buyer.setTotalOrders(rs.getInt("total_orders"));
        buyer.setPendingOrders(rs.getInt("pending_orders"));
        buyer.setTotalSpent(rs.getDouble("total_spent"));

        buyer.setCreatedAt(rs.getString("created_at"));

        return buyer;
    }

    private Order mapOrder(ResultSet rs) throws SQLException {

        Order order = new Order();

        order.setOrderId(rs.getInt("order_id"));
        order.setOrderNo(rs.getString("order_no"));

        order.setBuyerId(rs.getInt("buyer_id"));
        order.setBuyerName(rs.getString("buyer_name"));
        order.setBuyerEmail(rs.getString("buyer_email"));
        order.setBuyerPhone(rs.getString("buyer_phone"));

        order.setTotalAmount(rs.getDouble("total_amount"));
        order.setDeliveryFee(rs.getDouble("delivery_fee"));
        order.setDiscount(rs.getDouble("discount"));
        order.setGrandTotal(rs.getDouble("grand_total"));

        order.setPaymentMethod(rs.getString("payment_method"));
        order.setPaymentStatus(rs.getString("payment_status"));
        order.setOrderStatus(rs.getString("order_status"));

        order.setDeliveryAddress(rs.getString("delivery_address"));
        order.setDistrict(rs.getString("district"));
        order.setCity(rs.getString("city"));
        order.setNotes(rs.getString("notes"));

        order.setTotalItems(rs.getInt("total_items"));

        order.setCreatedAt(rs.getString("created_at"));
        order.setUpdatedAt(rs.getString("updated_at"));

        return order;
    }

    private Delivery mapDelivery(ResultSet rs) throws SQLException {

        Delivery delivery = new Delivery();

        delivery.setDeliveryId(rs.getInt("delivery_id"));
        delivery.setOrderId(rs.getInt("order_id"));
        delivery.setOrderNo(rs.getString("order_no"));
        delivery.setOrderStatus(rs.getString("order_status"));
        delivery.setGrandTotal(rs.getDouble("grand_total"));

        delivery.setDeliveryOfficerId(rs.getInt("delivery_officer_id"));
        delivery.setDeliveryOfficerName(rs.getString("delivery_officer_name"));
        delivery.setDeliveryOfficerPhone(rs.getString("delivery_officer_phone"));
        delivery.setVehicleNo(rs.getString("vehicle_no"));

        delivery.setBuyerName(rs.getString("buyer_name"));
        delivery.setBuyerEmail(rs.getString("buyer_email"));
        delivery.setBuyerPhone(rs.getString("buyer_phone"));

        delivery.setDeliveryStatus(rs.getString("delivery_status"));
        delivery.setPickupAddress(rs.getString("pickup_address"));
        delivery.setDeliveryAddress(rs.getString("delivery_address"));
        delivery.setDeliveryNote(rs.getString("delivery_note"));

        delivery.setAssignedAt(rs.getString("assigned_at"));
        delivery.setDeliveredAt(rs.getString("delivered_at"));
        delivery.setCreatedAt(rs.getString("created_at"));

        return delivery;
    }

    private Notification mapNotification(ResultSet rs) throws SQLException {

        Notification notification = new Notification();

        notification.setNotificationId(rs.getInt("notification_id"));
        notification.setUserId(rs.getInt("user_id"));
        notification.setUserFullName(rs.getString("user_full_name"));
        notification.setUserEmail(rs.getString("user_email"));
        notification.setRoleName(rs.getString("role_name"));

        notification.setNotificationType(rs.getString("notification_type"));
        notification.setTitle(rs.getString("title"));
        notification.setMessage(rs.getString("message"));

        notification.setIsRead(rs.getInt("is_read"));
        notification.setCreatedAt(rs.getString("created_at"));

        return notification;
    }

    /* =========================
       HELPER METHODS
       ========================= */

    private boolean executeUpdate(String sql, Object... params) {

        boolean result = false;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            int rows = ps.executeUpdate();

            if (rows > 0) {
                result = true;
            }

            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return result;
    }

    private int getIntValue(String sql) {

        int value = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                value = rs.getInt(1);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return value;
    }

    private double getDoubleValue(String sql, List<Object> params) {

        double value = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                value = rs.getDouble(1);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return value;
    }

    private String getJsonLabels(String sql, List<Object> params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            boolean first = true;

            while (rs.next()) {
                if (!first) {
                    json.append(",");
                }

                json.append("\"");
                json.append(escapeJson(rs.getString("label")));
                json.append("\"");

                first = false;
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        json.append("]");

        return json.toString();
    }

    private String getJsonValues(String sql, List<Object> params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            boolean first = true;

            while (rs.next()) {
                if (!first) {
                    json.append(",");
                }

                json.append(rs.getDouble("value"));

                first = false;
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        json.append("]");

        return json.toString();
    }

    private void appendDateFilter(StringBuilder sql, List<Object> params,
                                  String columnName, String dateFrom, String dateTo) {

        if (!isEmpty(dateFrom)) {
            sql.append("AND DATE(").append(columnName).append(") >= ? ");
            params.add(dateFrom.trim());
        }

        if (!isEmpty(dateTo)) {
            sql.append("AND DATE(").append(columnName).append(") <= ? ");
            params.add(dateTo.trim());
        }
    }

    private void setParameters(PreparedStatement ps, List<Object> params) throws SQLException {

        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String escapeJson(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", " ")
                .replace("\r", " ");
    }

    private void close(PreparedStatement ps) {

        try {
            if (ps != null) {
                ps.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private void close(ResultSet rs) {

        try {
            if (rs != null) {
                rs.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private void close(Connection con) {

        try {
            if (con != null) {
                con.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}