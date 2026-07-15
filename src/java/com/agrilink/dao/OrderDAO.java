package com.agrilink.dao;

import com.agrilink.model.CartItem;
import com.agrilink.model.Order;
import com.agrilink.model.OrderItem;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.List;

public class OrderDAO {

    private static final double DELIVERY_FEE = 300.00;
    private static final double DISCOUNT = 0.00;

    /* =========================
       ORDER LISTS
       ========================= */

    public List<Order> getAllOrders(String keyword,
                                    String status,
                                    String paymentStatus) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append(getOrderSelectSql());
        sql.append("WHERE 1=1 ");

        appendOrderFilters(sql, params, keyword, status, paymentStatus);

        sql.append("ORDER BY o.order_id DESC");

        return getOrderList(sql.toString(), params);
    }

    public List<Order> getBuyerOrders(int buyerId,
                                      String keyword,
                                      String status,
                                      String paymentStatus) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append(getOrderSelectSql());
        sql.append("WHERE o.buyer_id = ? ");

        params.add(buyerId);

        appendOrderFilters(sql, params, keyword, status, paymentStatus);

        sql.append("ORDER BY o.order_id DESC");

        return getOrderList(sql.toString(), params);
    }

    public List<Order> getFarmerOrders(int farmerId,
                                       String keyword,
                                       String status,
                                       String paymentStatus) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DISTINCT ");
        sql.append("o.order_id, o.order_no, o.buyer_id, ");
        sql.append("u.full_name AS buyer_name, u.email AS buyer_email, u.phone AS buyer_phone, ");
        sql.append("o.total_amount, o.delivery_fee, o.discount, o.grand_total, ");
        sql.append("o.payment_method, o.payment_status, o.order_status, ");
        sql.append("o.delivery_address, o.district, o.city, o.notes, ");
        sql.append("o.created_at, o.updated_at, ");
        sql.append("(SELECT COUNT(*) FROM order_items oi2 WHERE oi2.order_id = o.order_id) AS total_items ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("INNER JOIN users u ON b.user_id = u.user_id ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");

        params.add(farmerId);

        appendOrderFilters(sql, params, keyword, status, paymentStatus);

        sql.append("ORDER BY o.order_id DESC");

        return getOrderList(sql.toString(), params);
    }

    public List<Order> getRecentOrders(int limit) {

        if (limit <= 0) {
            limit = 5;
        }

        String sql = getOrderSelectSql()
                + "WHERE 1=1 "
                + "ORDER BY o.order_id DESC "
                + "LIMIT ?";

        List<Object> params = new ArrayList<Object>();
        params.add(limit);

        return getOrderList(sql, params);
    }

    public List<Order> getRecentBuyerOrders(int buyerId, int limit) {

        if (limit <= 0) {
            limit = 5;
        }

        String sql = getOrderSelectSql()
                + "WHERE o.buyer_id = ? "
                + "ORDER BY o.order_id DESC "
                + "LIMIT ?";

        List<Object> params = new ArrayList<Object>();
        params.add(buyerId);
        params.add(limit);

        return getOrderList(sql, params);
    }

    public Order getOrderById(int orderId) {

        Order order = null;

        String sql = getOrderSelectSql()
                + "WHERE o.order_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, orderId);

            rs = ps.executeQuery();

            if (rs.next()) {
                order = mapOrder(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return order;
    }

    public Order getOrderByOrderNo(String orderNo) {

        Order order = null;

        if (isEmpty(orderNo)) {
            return null;
        }

        String sql = getOrderSelectSql()
                + "WHERE o.order_no = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, orderNo.trim());

            rs = ps.executeQuery();

            if (rs.next()) {
                order = mapOrder(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return order;
    }

    /* =========================
       ORDER ITEMS
       ========================= */

    public List<OrderItem> getOrderItems(int orderId) {

        String sql = getOrderItemSelectSql()
                + "WHERE oi.order_id = ? "
                + "ORDER BY oi.item_id ASC";

        List<Object> params = new ArrayList<Object>();
        params.add(orderId);

        return getOrderItemList(sql, params);
    }

    public List<OrderItem> getFarmerOrderItems(int orderId, int farmerId) {

        String sql = getOrderItemSelectSql()
                + "WHERE oi.order_id = ? "
                + "AND p.farmer_id = ? "
                + "ORDER BY oi.item_id ASC";

        List<Object> params = new ArrayList<Object>();
        params.add(orderId);
        params.add(farmerId);

        return getOrderItemList(sql, params);
    }

    public int getOrderItemCount(int orderId) {

        String sql = "SELECT COUNT(*) "
                + "FROM order_items "
                + "WHERE order_id = ?";

        return getIntValue(sql, orderId);
    }

    /* =========================
       PLACE ORDER FROM CART
       ========================= */

    public boolean placeOrderFromCart(int buyerId,
                                      String paymentMethod,
                                      String district,
                                      String city,
                                      String deliveryAddress,
                                      String notes) {

        if (buyerId <= 0
                || isEmpty(paymentMethod)
                || isEmpty(district)
                || isEmpty(city)
                || isEmpty(deliveryAddress)) {

            return false;
        }

        List<CartItem> cartItems = getCartItemsForOrder(buyerId);

        if (cartItems.isEmpty()) {
            return false;
        }

        if (!isCartStockAvailable(buyerId)) {
            return false;
        }

        double subtotal = getCartSubtotal(buyerId);
        double deliveryFee = subtotal > 0 ? DELIVERY_FEE : 0;
        double discount = DISCOUNT;
        double grandTotal = subtotal + deliveryFee - discount;

        if (grandTotal < 0) {
            grandTotal = 0;
        }

        Connection con = null;
        PreparedStatement orderPs = null;
        PreparedStatement itemPs = null;
        PreparedStatement stockPs = null;
        PreparedStatement clearPs = null;
        ResultSet keyRs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String orderNo = generateOrderNo();

            String orderSql = "INSERT INTO orders "
                    + "(order_no, buyer_id, total_amount, delivery_fee, discount, grand_total, "
                    + "payment_method, payment_status, order_status, delivery_address, district, city, notes, created_at, updated_at) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING', 'PENDING', ?, ?, ?, ?, NOW(), NOW())";

            orderPs = con.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS);

            orderPs.setString(1, orderNo);
            orderPs.setInt(2, buyerId);
            orderPs.setDouble(3, subtotal);
            orderPs.setDouble(4, deliveryFee);
            orderPs.setDouble(5, discount);
            orderPs.setDouble(6, grandTotal);
            orderPs.setString(7, paymentMethod.trim());
            orderPs.setString(8, deliveryAddress.trim());
            orderPs.setString(9, district.trim());
            orderPs.setString(10, city.trim());
            orderPs.setString(11, clean(notes));

            orderPs.executeUpdate();

            keyRs = orderPs.getGeneratedKeys();

            int orderId = 0;

            if (keyRs.next()) {
                orderId = keyRs.getInt(1);
            }

            if (orderId <= 0) {
                con.rollback();
                return false;
            }

            String itemSql = "INSERT INTO order_items "
                    + "(order_id, product_id, quantity, unit_price, total_price) "
                    + "VALUES (?, ?, ?, ?, ?)";

            itemPs = con.prepareStatement(itemSql);

            String stockSql = "UPDATE products "
                    + "SET quantity = quantity - ?, "
                    + "status = CASE WHEN (quantity - ?) <= 0 THEN 'OUT_OF_STOCK' ELSE status END, "
                    + "updated_at = NOW() "
                    + "WHERE product_id = ? "
                    + "AND quantity >= ?";

            stockPs = con.prepareStatement(stockSql);

            for (CartItem item : cartItems) {

                itemPs.setInt(1, orderId);
                itemPs.setInt(2, item.getProductId());
                itemPs.setDouble(3, item.getQuantity());
                itemPs.setDouble(4, item.getPrice());
                itemPs.setDouble(5, item.getTotalPrice());
                itemPs.addBatch();

                stockPs.setDouble(1, item.getQuantity());
                stockPs.setDouble(2, item.getQuantity());
                stockPs.setInt(3, item.getProductId());
                stockPs.setDouble(4, item.getQuantity());
                stockPs.addBatch();
            }

            itemPs.executeBatch();

            int[] stockRows = stockPs.executeBatch();

            for (int i = 0; i < stockRows.length; i++) {
                if (stockRows[i] == 0) {
                    con.rollback();
                    return false;
                }
            }

            String clearSql = "DELETE ci FROM cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "WHERE c.buyer_id = ?";

            clearPs = con.prepareStatement(clearSql);
            clearPs.setInt(1, buyerId);
            clearPs.executeUpdate();

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            rollback(con);
            return false;

        } finally {
            close(keyRs);
            close(orderPs);
            close(itemPs);
            close(stockPs);
            close(clearPs);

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

    /* =========================
       STATUS UPDATE METHODS
       ========================= */

    public boolean acceptOrder(int orderId) {

        String sql = "UPDATE orders "
                + "SET order_status = 'ACCEPTED', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'PENDING'";

        return executeUpdate(sql, orderId);
    }

    public boolean rejectOrder(int orderId) {

        return rejectOrCancelOrder(orderId, "REJECTED");
    }

    public boolean cancelOrder(int orderId) {

        return rejectOrCancelOrder(orderId, "CANCELLED");
    }

    public boolean buyerCancelOrder(int buyerId, int orderId) {

        if (buyerId <= 0 || orderId <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement itemsPs = null;
        PreparedStatement stockPs = null;
        PreparedStatement orderPs = null;
        ResultSet checkRs = null;
        ResultSet itemRs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String checkSql = "SELECT COUNT(*) "
                    + "FROM orders "
                    + "WHERE buyer_id = ? "
                    + "AND order_id = ? "
                    + "AND order_status = 'PENDING'";

            checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, buyerId);
            checkPs.setInt(2, orderId);

            checkRs = checkPs.executeQuery();

            int count = 0;

            if (checkRs.next()) {
                count = checkRs.getInt(1);
            }

            if (count == 0) {
                con.rollback();
                return false;
            }

            String itemSql = "SELECT product_id, quantity "
                    + "FROM order_items "
                    + "WHERE order_id = ?";

            itemsPs = con.prepareStatement(itemSql);
            itemsPs.setInt(1, orderId);

            itemRs = itemsPs.executeQuery();

            String stockSql = "UPDATE products "
                    + "SET quantity = quantity + ?, "
                    + "status = CASE WHEN status = 'OUT_OF_STOCK' THEN 'ACTIVE' ELSE status END, "
                    + "updated_at = NOW() "
                    + "WHERE product_id = ?";

            stockPs = con.prepareStatement(stockSql);

            while (itemRs.next()) {
                stockPs.setDouble(1, itemRs.getDouble("quantity"));
                stockPs.setInt(2, itemRs.getInt("product_id"));
                stockPs.addBatch();
            }

            stockPs.executeBatch();

            String orderSql = "UPDATE orders "
                    + "SET order_status = 'CANCELLED', updated_at = NOW() "
                    + "WHERE buyer_id = ? "
                    + "AND order_id = ? "
                    + "AND order_status = 'PENDING'";

            orderPs = con.prepareStatement(orderSql);
            orderPs.setInt(1, buyerId);
            orderPs.setInt(2, orderId);

            int rows = orderPs.executeUpdate();

            if (rows == 0) {
                con.rollback();
                return false;
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            rollback(con);
            return false;

        } finally {
            close(checkRs);
            close(itemRs);
            close(checkPs);
            close(itemsPs);
            close(stockPs);
            close(orderPs);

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

    public boolean markPacking(int orderId) {

        String sql = "UPDATE orders "
                + "SET order_status = 'PACKING', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'ACCEPTED'";

        return executeUpdate(sql, orderId);
    }

    public boolean markReadyForDelivery(int orderId) {

        String sql = "UPDATE orders "
                + "SET order_status = 'READY_FOR_DELIVERY', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status IN ('ACCEPTED', 'PACKING')";

        return executeUpdate(sql, orderId);
    }

    public boolean markOutForDelivery(int orderId) {

        String sql = "UPDATE orders "
                + "SET order_status = 'OUT_FOR_DELIVERY', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status = 'READY_FOR_DELIVERY'";

        return executeUpdate(sql, orderId);
    }

    public boolean markDelivered(int orderId) {

        String sql = "UPDATE orders "
                + "SET order_status = 'DELIVERED', payment_status = 'PAID', updated_at = NOW() "
                + "WHERE order_id = ? "
                + "AND order_status IN ('OUT_FOR_DELIVERY', 'READY_FOR_DELIVERY')";

        return executeUpdate(sql, orderId);
    }

    public boolean updatePaymentStatus(int orderId, String paymentStatus) {

        if (orderId <= 0 || isEmpty(paymentStatus)) {
            return false;
        }

        String sql = "UPDATE orders "
                + "SET payment_status = ?, updated_at = NOW() "
                + "WHERE order_id = ?";

        return executeUpdate(sql, paymentStatus.trim(), orderId);
    }

    public boolean updateOrderStatus(int orderId, String orderStatus) {

        if (orderId <= 0 || isEmpty(orderStatus)) {
            return false;
        }

        String sql = "UPDATE orders "
                + "SET order_status = ?, updated_at = NOW() "
                + "WHERE order_id = ?";

        return executeUpdate(sql, orderStatus.trim(), orderId);
    }

    /* =========================
       DELIVERY CREATE
       ========================= */

    public boolean sendToDelivery(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement ps1 = null;
        PreparedStatement ps2 = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String insertSql = "INSERT INTO deliveries "
                    + "(order_id, delivery_status, pickup_address, delivery_address, delivery_note, created_at) "
                    + "SELECT o.order_id, 'NOT_ASSIGNED', '-', o.delivery_address, "
                    + "'Waiting for delivery officer assignment', NOW() "
                    + "FROM orders o "
                    + "WHERE o.order_id = ? "
                    + "AND NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id)";

            ps1 = con.prepareStatement(insertSql);
            ps1.setInt(1, orderId);
            ps1.executeUpdate();

            String updateSql = "UPDATE orders "
                    + "SET order_status = 'READY_FOR_DELIVERY', updated_at = NOW() "
                    + "WHERE order_id = ?";

            ps2 = con.prepareStatement(updateSql);
            ps2.setInt(1, orderId);
            ps2.executeUpdate();

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            rollback(con);
            return false;

        } finally {
            close(ps1);
            close(ps2);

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

    /* =========================
       COUNTS / REPORTS
       ========================= */

    public int getTotalOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders");
    }

    public int getBuyerTotalOrders(int buyerId) {

        String sql = "SELECT COUNT(*) FROM orders WHERE buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    public int getPendingOrders() {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE order_status = 'PENDING'";

        return getIntValue(sql);
    }

    public int getBuyerPendingOrders(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status IN ('PENDING', 'ACCEPTED', 'PACKING', 'READY_FOR_DELIVERY', 'OUT_FOR_DELIVERY')";

        return getIntValue(sql, buyerId);
    }

    public int getCompletedOrders() {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED'";

        return getIntValue(sql);
    }

    public int getBuyerCompletedOrders(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getIntValue(sql, buyerId);
    }

    public int getCancelledOrders() {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE order_status = 'CANCELLED'";

        return getIntValue(sql);
    }

    public double getTotalRevenue() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED'";

        return getDoubleValue(sql);
    }

    public double getTodayRevenue() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED' "
                + "AND DATE(created_at) = CURDATE()";

        return getDoubleValue(sql);
    }

    public double getMonthlyRevenue() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED' "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql);
    }

    public double getBuyerTotalSpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getDoubleValue(sql, buyerId);
    }

    public double getBuyerMonthlySpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED' "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql, buyerId);
    }

    /* =========================
       CHART DATA
       ========================= */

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

    public String getMonthlySalesLabels() {

        String sql = "SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, "
                + "IFNULL(SUM(grand_total), 0) AS value "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED' "
                + "GROUP BY DATE_FORMAT(created_at, '%Y-%m') "
                + "ORDER BY label ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getMonthlySalesData() {

        String sql = "SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, "
                + "IFNULL(SUM(grand_total), 0) AS value "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED' "
                + "GROUP BY DATE_FORMAT(created_at, '%Y-%m') "
                + "ORDER BY label ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    /* =========================
       MAPPING
       ========================= */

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

    private OrderItem mapOrderItem(ResultSet rs) throws SQLException {

        OrderItem item = new OrderItem();

        item.setItemId(rs.getInt("item_id"));
        item.setOrderItemId(rs.getInt("item_id"));
        item.setOrderId(rs.getInt("order_id"));
        item.setOrderNo(rs.getString("order_no"));

        item.setProductId(rs.getInt("product_id"));
        item.setFarmerId(rs.getInt("farmer_id"));

        item.setProductName(rs.getString("product_name"));
        item.setCategoryName(rs.getString("category_name"));
        item.setFarmerName(rs.getString("farmer_name"));
        item.setFarmName(rs.getString("farm_name"));
        item.setUnitType(rs.getString("unit_type"));

        item.setQuantity(rs.getDouble("quantity"));
        item.setUnitPrice(rs.getDouble("unit_price"));
        item.setTotalPrice(rs.getDouble("total_price"));

        item.setCreatedAt(rs.getString("created_at"));

        return item;
    }

    private CartItem mapCartItem(ResultSet rs) throws SQLException {

        CartItem item = new CartItem();

        item.setCartItemId(rs.getInt("cart_item_id"));
        item.setCartId(rs.getInt("cart_id"));
        item.setBuyerId(rs.getInt("buyer_id"));

        item.setProductId(rs.getInt("product_id"));
        item.setFarmerId(rs.getInt("farmer_id"));

        item.setProductName(rs.getString("product_name"));
        item.setCategoryName(rs.getString("category_name"));
        item.setFarmerName(rs.getString("farmer_name"));
        item.setFarmName(rs.getString("farm_name"));
        item.setUnitType(rs.getString("unit_type"));
        item.setStatus(rs.getString("status"));

        item.setPrice(rs.getDouble("price"));
        item.setQuantity(rs.getDouble("quantity"));
        item.setTotalPrice(rs.getDouble("total_price"));
        item.setAvailableQuantity(rs.getDouble("available_quantity"));

        item.setCreatedAt(rs.getString("created_at"));

        return item;
    }

    /* =========================
       SQL HELPERS
       ========================= */

    private String getOrderSelectSql() {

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
                + "INNER JOIN users u ON b.user_id = u.user_id ";

        return sql;
    }

    private String getOrderItemSelectSql() {

        String sql = "SELECT "
                + "oi.item_id, oi.order_id, o.order_no, "
                + "oi.product_id, p.farmer_id, "
                + "p.product_name, c.category_name, p.unit_type, "
                + "u.full_name AS farmer_name, f.farm_name, "
                + "oi.quantity, oi.unit_price, oi.total_price, "
                + "'' AS created_at "
                + "FROM order_items oi "
                + "INNER JOIN orders o ON oi.order_id = o.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "LEFT JOIN users u ON f.user_id = u.user_id ";

        return sql;
    }

    private void appendOrderFilters(StringBuilder sql,
                                    List<Object> params,
                                    String keyword,
                                    String status,
                                    String paymentStatus) {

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
            params.add(status.trim());
        }

        if (!isEmpty(paymentStatus)) {
            sql.append("AND o.payment_status = ? ");
            params.add(paymentStatus.trim());
        }
    }

    /* =========================
       PRIVATE TRANSACTION HELPERS
       ========================= */

    private boolean rejectOrCancelOrder(int orderId, String newStatus) {

        if (orderId <= 0 || isEmpty(newStatus)) {
            return false;
        }

        Connection con = null;
        PreparedStatement itemPs = null;
        PreparedStatement stockPs = null;
        PreparedStatement orderPs = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String itemSql = "SELECT product_id, quantity "
                    + "FROM order_items "
                    + "WHERE order_id = ?";

            itemPs = con.prepareStatement(itemSql);
            itemPs.setInt(1, orderId);

            rs = itemPs.executeQuery();

            String stockSql = "UPDATE products "
                    + "SET quantity = quantity + ?, "
                    + "status = CASE WHEN status = 'OUT_OF_STOCK' THEN 'ACTIVE' ELSE status END, "
                    + "updated_at = NOW() "
                    + "WHERE product_id = ?";

            stockPs = con.prepareStatement(stockSql);

            while (rs.next()) {
                stockPs.setDouble(1, rs.getDouble("quantity"));
                stockPs.setInt(2, rs.getInt("product_id"));
                stockPs.addBatch();
            }

            stockPs.executeBatch();

            String orderSql = "UPDATE orders "
                    + "SET order_status = ?, updated_at = NOW() "
                    + "WHERE order_id = ? "
                    + "AND order_status IN ('PENDING', 'ACCEPTED')";

            orderPs = con.prepareStatement(orderSql);
            orderPs.setString(1, newStatus);
            orderPs.setInt(2, orderId);

            int rows = orderPs.executeUpdate();

            if (rows == 0) {
                con.rollback();
                return false;
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            rollback(con);
            return false;

        } finally {
            close(rs);
            close(itemPs);
            close(stockPs);
            close(orderPs);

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

    private List<CartItem> getCartItemsForOrder(int buyerId) {

        String sql = "SELECT "
                + "ci.cart_item_id, ci.cart_id, c.buyer_id, "
                + "p.product_id, p.farmer_id, "
                + "p.product_name, cat.category_name, p.unit_type, "
                + "p.price, p.quantity AS available_quantity, p.status, "
                + "u.full_name AS farmer_name, f.farm_name, "
                + "ci.quantity, (ci.quantity * p.price) AS total_price, "
                + "ci.created_at "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "INNER JOIN products p ON ci.product_id = p.product_id "
                + "LEFT JOIN categories cat ON p.category_id = cat.category_id "
                + "LEFT JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "LEFT JOIN users u ON f.user_id = u.user_id "
                + "WHERE c.buyer_id = ? "
                + "ORDER BY ci.cart_item_id ASC";

        List<CartItem> list = new ArrayList<CartItem>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, buyerId);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapCartItem(rs));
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

    private double getCartSubtotal(int buyerId) {

        String sql = "SELECT IFNULL(SUM(ci.quantity * p.price), 0) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "INNER JOIN products p ON ci.product_id = p.product_id "
                + "WHERE c.buyer_id = ?";

        return getDoubleValue(sql, buyerId);
    }

    private boolean isCartStockAvailable(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "INNER JOIN products p ON ci.product_id = p.product_id "
                + "WHERE c.buyer_id = ? "
                + "AND (ci.quantity > p.quantity OR p.status <> 'ACTIVE')";

        int count = getIntValue(sql, buyerId);

        return count == 0;
    }

    /* =========================
       COMMON DB HELPERS
       ========================= */

    private List<Order> getOrderList(String sql, List<Object> params) {

        List<Order> list = new ArrayList<Order>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapOrder(rs));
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

    private List<OrderItem> getOrderItemList(String sql, List<Object> params) {

        List<OrderItem> list = new ArrayList<OrderItem>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapOrderItem(rs));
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

    private boolean executeUpdate(String sql, Object... params) {

        boolean result = false;

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            int rows = ps.executeUpdate();

            if (rows > 0) {
                result = true;
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(ps);
            close(con);
        }

        return result;
    }

    private int getIntValue(String sql, Object... params) {

        int value = 0;

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            rs = ps.executeQuery();

            if (rs.next()) {
                value = rs.getInt(1);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return value;
    }

    private double getDoubleValue(String sql, Object... params) {

        double value = 0;

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            rs = ps.executeQuery();

            if (rs.next()) {
                value = rs.getDouble(1);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return value;
    }

    private String getJsonLabels(String sql, List<Object> params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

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

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        json.append("]");

        return json.toString();
    }

    private String getJsonValues(String sql, List<Object> params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            boolean first = true;

            while (rs.next()) {

                if (!first) {
                    json.append(",");
                }

                json.append(rs.getDouble("value"));

                first = false;
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        json.append("]");

        return json.toString();
    }

    private void setParameters(PreparedStatement ps,
                               List<Object> params)
            throws SQLException {

        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    private void rollback(Connection con) {

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private String generateOrderNo() {
        return "ORD" + System.currentTimeMillis();
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String clean(String value) {

        if (value == null) {
            return "";
        }

        return value.trim();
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

    private void close(ResultSet rs) {

        try {
            if (rs != null) {
                rs.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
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