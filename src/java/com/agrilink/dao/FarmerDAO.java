package com.agrilink.dao;

import com.agrilink.model.Farmer;
import com.agrilink.model.Order;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

public class FarmerDAO {

    /* =========================
       BASIC FARMER DETAILS
       ========================= */

    public int getFarmerIdByUserId(int userId) {

        int farmerId = 0;

        String sql = "SELECT farmer_id FROM farmers WHERE user_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                farmerId = rs.getInt("farmer_id");
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return farmerId;
    }

    public Farmer getFarmerProfileByUserId(int userId) {

        Farmer farmer = null;

        String sql = "SELECT "
                + "f.farmer_id, f.user_id, f.farm_name, f.nic, f.district, f.city, "
                + "f.address_line, f.farm_description, f.verification_status, "
                + "IFNULL(f.latitude, 0) AS latitude, IFNULL(f.longitude, 0) AS longitude, "
                + "u.full_name, u.email, u.phone, u.status, u.last_login, u.created_at, "

                + "(SELECT COUNT(*) FROM products p "
                + "WHERE p.farmer_id = f.farmer_id) AS total_products, "

                + "(SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = f.farmer_id) AS total_orders, "

                + "(SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = f.farmer_id "
                + "AND o.order_status = 'DELIVERED') AS total_income "

                + "FROM farmers f "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "WHERE f.user_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                farmer = mapFarmer(rs);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return farmer;
    }

    public boolean updateProfile(int userId,
                                 String fullName,
                                 String phone,
                                 String farmName,
                                 String nic,
                                 String district,
                                 String city,
                                 String addressLine,
                                 String farmDescription) {

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psFarmer = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String userSql = "UPDATE users "
                    + "SET full_name = ?, phone = ?, updated_at = NOW() "
                    + "WHERE user_id = ?";

            psUser = con.prepareStatement(userSql);
            psUser.setString(1, fullName);
            psUser.setString(2, phone);
            psUser.setInt(3, userId);
            psUser.executeUpdate();

            String farmerSql = "UPDATE farmers "
                    + "SET farm_name = ?, nic = ?, district = ?, city = ?, "
                    + "address_line = ?, farm_description = ? "
                    + "WHERE user_id = ?";

            psFarmer = con.prepareStatement(farmerSql);
            psFarmer.setString(1, farmName);
            psFarmer.setString(2, nic);
            psFarmer.setString(3, district);
            psFarmer.setString(4, city);
            psFarmer.setString(5, addressLine);
            psFarmer.setString(6, farmDescription);
            psFarmer.setInt(7, userId);
            psFarmer.executeUpdate();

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
            close(psUser);
            close(psFarmer);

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

    public boolean changePassword(int userId, String currentPassword, String newPassword) {

        String sql = "UPDATE users "
                + "SET password_hash = SHA2(?, 256), updated_at = NOW() "
                + "WHERE user_id = ? "
                + "AND password_hash = SHA2(?, 256)";

        return executeUpdate(sql, newPassword, userId, currentPassword);
    }

    /* =========================
       DASHBOARD COUNTS
       ========================= */

    public int getMyProducts(int farmerId) {

        String sql = "SELECT COUNT(*) FROM products WHERE farmer_id = ?";

        return getIntValue(sql, farmerId);
    }

    public int getActiveProducts(int farmerId) {

        String sql = "SELECT COUNT(*) FROM products "
                + "WHERE farmer_id = ? AND status = 'ACTIVE'";

        return getIntValue(sql, farmerId);
    }

    public int getLowStockProducts(int farmerId) {

        String sql = "SELECT COUNT(*) FROM products "
                + "WHERE farmer_id = ? AND quantity <= reorder_level";

        return getIntValue(sql, farmerId);
    }

    public int getTotalOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ?";

        return getIntValue(sql, farmerId);
    }

    public int getPendingOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status IN ('PENDING', 'ACCEPTED', 'PACKING', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY')";

        return getIntValue(sql, farmerId);
    }

    public int getCompletedOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'";

        return getIntValue(sql, farmerId);
    }

    public double getTodayIncome(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED' "
                + "AND DATE(o.created_at) = CURDATE()";

        return getDoubleValue(sql, farmerId);
    }

    public double getMonthlyIncome(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED' "
                + "AND MONTH(o.created_at) = MONTH(CURDATE()) "
                + "AND YEAR(o.created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql, farmerId);
    }

    public double getTotalIncome(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'";

        return getDoubleValue(sql, farmerId);
    }

    public double getTotalIncome(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(SUM(oi.total_price), 0) ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        return getDoubleValue(sql.toString(), params);
    }

    /* =========================
       FARMER ORDERS
       ========================= */

    public List<Order> getFarmerOrders(int farmerId,
                                       String keyword,
                                       String status,
                                       String paymentStatus) {

        List<Order> list = new ArrayList<Order>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("o.order_id, o.order_no, o.buyer_id, ");
        sql.append("u.full_name AS buyer_name, u.email AS buyer_email, u.phone AS buyer_phone, ");

        sql.append("IFNULL(SUM(oi.total_price), 0) AS total_amount, ");
        sql.append("0 AS delivery_fee, ");
        sql.append("0 AS discount, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS grand_total, ");

        sql.append("o.payment_method, o.payment_status, o.order_status, ");
        sql.append("o.delivery_address, o.district, o.city, o.notes, ");
        sql.append("COUNT(oi.product_id) AS total_items, ");
        sql.append("o.created_at, o.updated_at ");

        sql.append("FROM orders o ");
        sql.append("INNER JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("INNER JOIN users u ON b.user_id = u.user_id ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");

        params.add(farmerId);

        if (!isEmpty(keyword)) {
            sql.append("AND (o.order_no LIKE ? OR u.full_name LIKE ? OR u.email LIKE ? ");
            sql.append("OR u.phone LIKE ? OR o.city LIKE ? OR o.district LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(status)) {
            sql.append("AND o.order_status = ? ");
            params.add(status.trim());
        }

        if (!isEmpty(paymentStatus)) {
            sql.append("AND o.payment_status = ? ");
            params.add(paymentStatus.trim());
        }

        sql.append("GROUP BY ");
        sql.append("o.order_id, o.order_no, o.buyer_id, u.full_name, u.email, u.phone, ");
        sql.append("o.payment_method, o.payment_status, o.order_status, ");
        sql.append("o.delivery_address, o.district, o.city, o.notes, o.created_at, o.updated_at ");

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

    public boolean acceptOrder(int farmerId, int orderId) {

        if (!isOrderBelongsToFarmer(farmerId, orderId)) {
            return false;
        }

        String sql = "UPDATE orders "
                + "SET order_status = 'ACCEPTED', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'PENDING'";

        return executeUpdate(sql, orderId);
    }

    public boolean rejectOrder(int farmerId, int orderId) {

        if (!isOrderBelongsToFarmer(farmerId, orderId)) {
            return false;
        }

        String sql = "UPDATE orders "
                + "SET order_status = 'REJECTED', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'PENDING'";

        return executeUpdate(sql, orderId);
    }

    public boolean markPacking(int farmerId, int orderId) {

        if (!isOrderBelongsToFarmer(farmerId, orderId)) {
            return false;
        }

        String sql = "UPDATE orders "
                + "SET order_status = 'PACKING', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'ACCEPTED'";

        return executeUpdate(sql, orderId);
    }

    public boolean markReady(int farmerId, int orderId) {

        if (!isOrderBelongsToFarmer(farmerId, orderId)) {
            return false;
        }

        String sql = "UPDATE orders "
                + "SET order_status = 'READY_FOR_DELIVERY', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'PACKING'";

        return executeUpdate(sql, orderId);
    }

    private boolean isOrderBelongsToFarmer(int farmerId, int orderId) {

        String sql = "SELECT COUNT(*) "
                + "FROM order_items oi "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND oi.order_id = ?";

        int count = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, farmerId);
            ps.setInt(2, orderId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return count > 0;
    }

    /* =========================
       INCOME REPORT
       ========================= */

    public int getTotalProductsSold(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(SUM(oi.quantity), 0) ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        return getIntValue(sql.toString(), params);
    }

    public double getAverageOrderIncome(int farmerId, String dateFrom, String dateTo) {

        double totalIncome = getTotalIncome(farmerId, dateFrom, dateTo);
        int completedOrders = getCompletedOrders(farmerId, dateFrom, dateTo);

        if (completedOrders == 0) {
            return 0;
        }

        return totalIncome / completedOrders;
    }

    public int getCompletedOrders(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT COUNT(DISTINCT o.order_id) ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        return getIntValue(sql.toString(), params);
    }

    public List<Order> getIncomeOrderList(int farmerId, String dateFrom, String dateTo) {

        List<Order> list = new ArrayList<Order>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("o.order_id, o.order_no, o.buyer_id, ");
        sql.append("u.full_name AS buyer_name, u.email AS buyer_email, u.phone AS buyer_phone, ");

        sql.append("IFNULL(SUM(oi.total_price), 0) AS total_amount, ");
        sql.append("0 AS delivery_fee, ");
        sql.append("0 AS discount, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS grand_total, ");

        sql.append("o.payment_method, o.payment_status, o.order_status, ");
        sql.append("o.delivery_address, o.district, o.city, o.notes, ");
        sql.append("COUNT(oi.product_id) AS total_items, ");
        sql.append("o.created_at, o.updated_at ");

        sql.append("FROM orders o ");
        sql.append("INNER JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("INNER JOIN users u ON b.user_id = u.user_id ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY ");
        sql.append("o.order_id, o.order_no, o.buyer_id, u.full_name, u.email, u.phone, ");
        sql.append("o.payment_method, o.payment_status, o.order_status, ");
        sql.append("o.delivery_address, o.district, o.city, o.notes, o.created_at, o.updated_at ");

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

    /* =========================
       CHART DATA
       ========================= */

    public String getMonthlyIncomeLabels(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(o.created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS value ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(o.created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonLabels(sql.toString(), params);
    }

    public String getMonthlyIncomeData(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(o.created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS value ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(o.created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonValues(sql.toString(), params);
    }

    public String getTopProductLabels(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY p.product_id, p.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 5");

        return getJsonLabels(sql.toString(), params);
    }

    public String getTopProductData(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY p.product_id, p.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 5");

        return getJsonValues(sql.toString(), params);
    }

    public String getOrderStatusLabels(int farmerId) {

        String sql = "SELECT o.order_status AS label, COUNT(DISTINCT o.order_id) AS value "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "GROUP BY o.order_status "
                + "ORDER BY o.order_status ASC";

        return getJsonLabels(sql, farmerId);
    }

    public String getOrderStatusData(int farmerId) {

        String sql = "SELECT o.order_status AS label, COUNT(DISTINCT o.order_id) AS value "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "GROUP BY o.order_status "
                + "ORDER BY o.order_status ASC";

        return getJsonValues(sql, farmerId);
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

    private int getIntValue(String sql, Object... params) {

        int value = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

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

    private int getIntValue(String sql, List<Object> params) {

        int value = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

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

    private double getDoubleValue(String sql, Object... params) {

        double value = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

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

    private String getJsonLabels(String sql, Object... params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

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

    private String getJsonValues(String sql, Object... params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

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

    private void appendDateFilter(StringBuilder sql,
                                  List<Object> params,
                                  String columnName,
                                  String dateFrom,
                                  String dateTo) {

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
}