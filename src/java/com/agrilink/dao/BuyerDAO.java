package com.agrilink.dao;

import com.agrilink.model.Buyer;
import com.agrilink.model.CartItem;
import com.agrilink.model.Order;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.List;

public class BuyerDAO {

    private static final double DELIVERY_FEE = 300.00;
    private static final double DISCOUNT = 0.00;

    /* =========================
       BUYER BASIC DETAILS
       ========================= */

    public int getBuyerIdByUserId(int userId) {

        int buyerId = 0;

        String sql = "SELECT buyer_id FROM buyers WHERE user_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                buyerId = rs.getInt("buyer_id");
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return buyerId;
    }

    public Buyer getBuyerProfileByUserId(int userId) {

        Buyer buyer = null;

        String sql = "SELECT "
                + "b.buyer_id, b.user_id, b.district, b.city, b.address_line, "
                + "u.full_name, u.email, u.phone, u.status, u.last_login, u.created_at, "

                + "(SELECT COUNT(*) FROM orders o "
                + "WHERE o.buyer_id = b.buyer_id) AS total_orders, "

                + "(SELECT COUNT(*) FROM orders o "
                + "WHERE o.buyer_id = b.buyer_id "
                + "AND o.order_status IN ('PENDING','ACCEPTED','PACKING','READY_FOR_DELIVERY','OUT_FOR_DELIVERY')) AS pending_orders, "

                + "(SELECT IFNULL(SUM(o.grand_total), 0) FROM orders o "
                + "WHERE o.buyer_id = b.buyer_id "
                + "AND o.order_status = 'DELIVERED') AS total_spent "

                + "FROM buyers b "
                + "INNER JOIN users u ON b.user_id = u.user_id "
                + "WHERE b.user_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                buyer = mapBuyer(rs);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return buyer;
    }

    public boolean updateProfile(int userId,
                                 String fullName,
                                 String phone,
                                 String district,
                                 String city,
                                 String addressLine) {

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psBuyer = null;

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

            String buyerSql = "UPDATE buyers "
                    + "SET district = ?, city = ?, address_line = ? "
                    + "WHERE user_id = ?";

            psBuyer = con.prepareStatement(buyerSql);
            psBuyer.setString(1, district);
            psBuyer.setString(2, city);
            psBuyer.setString(3, addressLine);
            psBuyer.setInt(4, userId);
            psBuyer.executeUpdate();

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
            close(psBuyer);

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
       DASHBOARD
       ========================= */

    public int getTotalOrders(int buyerId) {

        String sql = "SELECT COUNT(*) FROM orders WHERE buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    public int getPendingOrders(int buyerId) {

        String sql = "SELECT COUNT(*) FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status IN ('PENDING','ACCEPTED','PACKING','READY_FOR_DELIVERY','OUT_FOR_DELIVERY')";

        return getIntValue(sql, buyerId);
    }

    public int getCompletedOrders(int buyerId) {

        String sql = "SELECT COUNT(*) FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getIntValue(sql, buyerId);
    }

    public int getCartItemCount(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "WHERE c.buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    public double getTotalSpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getDoubleValue(sql, buyerId);
    }

    public double getMonthlySpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED' "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql, buyerId);
    }

    public List<Order> getRecentOrders(int buyerId) {

        String sql = "SELECT "
                + "o.order_id, o.order_no, o.buyer_id, "
                + "'' AS buyer_name, '' AS buyer_email, '' AS buyer_phone, "
                + "o.total_amount, o.delivery_fee, o.discount, o.grand_total, "
                + "o.payment_method, o.payment_status, o.order_status, "
                + "o.delivery_address, o.district, o.city, o.notes, "
                + "(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.order_id) AS total_items, "
                + "o.created_at, o.updated_at "
                + "FROM orders o "
                + "WHERE o.buyer_id = ? "
                + "ORDER BY o.order_id DESC "
                + "LIMIT 5";

        return getOrderList(sql, buyerId);
    }

    /* =========================
       CART
       ========================= */

    public int getOrCreateCartId(int buyerId) {

        int cartId = 0;

        String selectSql = "SELECT cart_id FROM carts WHERE buyer_id = ? LIMIT 1";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(selectSql);

            ps.setInt(1, buyerId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                cartId = rs.getInt("cart_id");
            }

            rs.close();
            ps.close();

            if (cartId == 0) {
                String insertSql = "INSERT INTO carts (buyer_id, created_at) VALUES (?, NOW())";

                PreparedStatement insertPs = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
                insertPs.setInt(1, buyerId);
                insertPs.executeUpdate();

                ResultSet keyRs = insertPs.getGeneratedKeys();

                if (keyRs.next()) {
                    cartId = keyRs.getInt(1);
                }

                keyRs.close();
                insertPs.close();
            }

            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return cartId;
    }

    public boolean addToCart(int buyerId, int productId, double quantity) {

        if (quantity <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            double availableQuantity = getAvailableQuantity(con, productId);

            if (availableQuantity <= 0 || quantity > availableQuantity) {
                con.rollback();
                return false;
            }

            int cartId = getOrCreateCartId(buyerId);

            if (cartId == 0) {
                con.rollback();
                return false;
            }

            int existingCartItemId = 0;
            double existingQuantity = 0;

            String checkSql = "SELECT ci.cart_item_id, ci.quantity "
                    + "FROM cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "WHERE c.buyer_id = ? AND ci.product_id = ?";

            ps = con.prepareStatement(checkSql);
            ps.setInt(1, buyerId);
            ps.setInt(2, productId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                existingCartItemId = rs.getInt("cart_item_id");
                existingQuantity = rs.getDouble("quantity");
            }

            rs.close();
            ps.close();

            double newQuantity = existingQuantity + quantity;

            if (newQuantity > availableQuantity) {
                con.rollback();
                return false;
            }

            if (existingCartItemId > 0) {
                String updateSql = "UPDATE cart_items SET quantity = ? WHERE cart_item_id = ?";

                ps = con.prepareStatement(updateSql);
                ps.setDouble(1, newQuantity);
                ps.setInt(2, existingCartItemId);
                ps.executeUpdate();
                ps.close();

            } else {
                String insertSql = "INSERT INTO cart_items (cart_id, product_id, quantity, created_at) "
                        + "VALUES (?, ?, ?, NOW())";

                ps = con.prepareStatement(insertSql);
                ps.setInt(1, cartId);
                ps.setInt(2, productId);
                ps.setDouble(3, quantity);
                ps.executeUpdate();
                ps.close();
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
            close(ps);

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

    public boolean updateCartItem(int buyerId, int cartItemId, double quantity) {

        if (quantity <= 0) {
            return false;
        }

        String checkSql = "SELECT p.quantity AS available_quantity "
                + "FROM cart_items ci "
                + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                + "INNER JOIN products p ON ci.product_id = p.product_id "
                + "WHERE c.buyer_id = ? AND ci.cart_item_id = ? "
                + "AND p.status = 'ACTIVE'";

        double availableQuantity = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement checkPs = con.prepareStatement(checkSql);

            checkPs.setInt(1, buyerId);
            checkPs.setInt(2, cartItemId);

            ResultSet rs = checkPs.executeQuery();

            if (rs.next()) {
                availableQuantity = rs.getDouble("available_quantity");
            }

            rs.close();
            checkPs.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }

        if (availableQuantity <= 0 || quantity > availableQuantity) {
            return false;
        }

        String updateSql = "UPDATE cart_items ci "
                + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                + "SET ci.quantity = ? "
                + "WHERE c.buyer_id = ? AND ci.cart_item_id = ?";

        return executeUpdate(updateSql, quantity, buyerId, cartItemId);
    }

    public boolean removeCartItem(int buyerId, int cartItemId) {

        String sql = "DELETE ci FROM cart_items ci "
                + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                + "WHERE c.buyer_id = ? AND ci.cart_item_id = ?";

        return executeUpdate(sql, buyerId, cartItemId);
    }

    public boolean clearCart(int buyerId) {

        String sql = "DELETE ci FROM cart_items ci "
                + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                + "WHERE c.buyer_id = ?";

        executeUpdate(sql, buyerId);
        return true;
    }

    public List<CartItem> getCartItems(int buyerId) {

        List<CartItem> list = new ArrayList<CartItem>();

        String sql = "SELECT "
                + "ci.cart_item_id, ci.cart_id, c.buyer_id, "
                + "p.product_id, p.farmer_id, p.product_name, p.unit_type, p.price, "
                + "p.quantity AS available_quantity, p.status, "
                + "cat.category_name, "
                + "u.full_name AS farmer_name, f.farm_name, "
                + "ci.quantity, (ci.quantity * p.price) AS total_price, "
                + "ci.created_at "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "INNER JOIN products p ON ci.product_id = p.product_id "
                + "INNER JOIN categories cat ON p.category_id = cat.category_id "
                + "INNER JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "WHERE c.buyer_id = ? "
                + "ORDER BY ci.cart_item_id DESC";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, buyerId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapCartItem(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public double getCartSubtotal(int buyerId) {

        String sql = "SELECT IFNULL(SUM(ci.quantity * p.price), 0) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "INNER JOIN products p ON ci.product_id = p.product_id "
                + "WHERE c.buyer_id = ?";

        return getDoubleValue(sql, buyerId);
    }

    public double getDeliveryFee(double subtotal) {

        if (subtotal <= 0) {
            return 0;
        }

        return DELIVERY_FEE;
    }

    public double getDiscount() {
        return DISCOUNT;
    }

    public double getGrandTotal(double subtotal) {

        if (subtotal <= 0) {
            return 0;
        }

        return subtotal + DELIVERY_FEE - DISCOUNT;
    }

    public boolean isCartStockAvailable(int buyerId) {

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
       ORDER METHODS
       ========================= */

    public boolean placeOrder(int buyerId,
                              String paymentMethod,
                              String district,
                              String city,
                              String deliveryAddress,
                              String notes) {

        List<CartItem> cartItems = getCartItems(buyerId);

        if (cartItems.isEmpty()) {
            return false;
        }

        if (!isCartStockAvailable(buyerId)) {
            return false;
        }

        double subtotal = getCartSubtotal(buyerId);
        double deliveryFee = getDeliveryFee(subtotal);
        double discount = getDiscount();
        double grandTotal = getGrandTotal(subtotal);

        Connection con = null;
        PreparedStatement psOrder = null;
        PreparedStatement psItem = null;
        PreparedStatement psStock = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String orderNo = generateOrderNo();

            String orderSql = "INSERT INTO orders "
                    + "(order_no, buyer_id, total_amount, delivery_fee, discount, grand_total, "
                    + "payment_method, payment_status, order_status, delivery_address, district, city, notes, created_at, updated_at) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING', 'PENDING', ?, ?, ?, ?, NOW(), NOW())";

            psOrder = con.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS);

            psOrder.setString(1, orderNo);
            psOrder.setInt(2, buyerId);
            psOrder.setDouble(3, subtotal);
            psOrder.setDouble(4, deliveryFee);
            psOrder.setDouble(5, discount);
            psOrder.setDouble(6, grandTotal);
            psOrder.setString(7, paymentMethod);
            psOrder.setString(8, deliveryAddress);
            psOrder.setString(9, district);
            psOrder.setString(10, city);
            psOrder.setString(11, notes);

            psOrder.executeUpdate();

            ResultSet keyRs = psOrder.getGeneratedKeys();

            int orderId = 0;

            if (keyRs.next()) {
                orderId = keyRs.getInt(1);
            }

            keyRs.close();

            if (orderId == 0) {
                con.rollback();
                return false;
            }

            String itemSql = "INSERT INTO order_items "
                    + "(order_id, product_id, quantity, unit_price, total_price) "
                    + "VALUES (?, ?, ?, ?, ?)";

            String stockSql = "UPDATE products "
                    + "SET quantity = quantity - ?, "
                    + "status = CASE WHEN (quantity - ?) <= 0 THEN 'OUT_OF_STOCK' ELSE status END, "
                    + "updated_at = NOW() "
                    + "WHERE product_id = ? AND quantity >= ?";

            psItem = con.prepareStatement(itemSql);
            psStock = con.prepareStatement(stockSql);

            for (CartItem item : cartItems) {

                psItem.setInt(1, orderId);
                psItem.setInt(2, item.getProductId());
                psItem.setDouble(3, item.getQuantity());
                psItem.setDouble(4, item.getPrice());
                psItem.setDouble(5, item.getTotalPrice());
                psItem.addBatch();

                psStock.setDouble(1, item.getQuantity());
                psStock.setDouble(2, item.getQuantity());
                psStock.setInt(3, item.getProductId());
                psStock.setDouble(4, item.getQuantity());
                psStock.addBatch();
            }

            psItem.executeBatch();

            int[] stockRows = psStock.executeBatch();

            for (int i = 0; i < stockRows.length; i++) {
                if (stockRows[i] == 0) {
                    con.rollback();
                    return false;
                }
            }

            String clearSql = "DELETE ci FROM cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "WHERE c.buyer_id = ?";

            PreparedStatement clearPs = con.prepareStatement(clearSql);
            clearPs.setInt(1, buyerId);
            clearPs.executeUpdate();
            clearPs.close();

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
            close(psOrder);
            close(psItem);
            close(psStock);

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

    public List<Order> getBuyerOrders(int buyerId,
                                      String keyword,
                                      String status,
                                      String paymentStatus) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("o.order_id, o.order_no, o.buyer_id, ");
        sql.append("'' AS buyer_name, '' AS buyer_email, '' AS buyer_phone, ");
        sql.append("o.total_amount, o.delivery_fee, o.discount, o.grand_total, ");
        sql.append("o.payment_method, o.payment_status, o.order_status, ");
        sql.append("o.delivery_address, o.district, o.city, o.notes, ");
        sql.append("(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.order_id) AS total_items, ");
        sql.append("o.created_at, o.updated_at ");
        sql.append("FROM orders o ");
        sql.append("WHERE o.buyer_id = ? ");

        params.add(buyerId);

        if (!isEmpty(keyword)) {
            sql.append("AND (o.order_no LIKE ? OR o.city LIKE ? OR o.district LIKE ? OR o.delivery_address LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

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

        sql.append("ORDER BY o.order_id DESC");

        return getOrderList(sql.toString(), params);
    }

    public boolean cancelOrder(int buyerId, int orderId) {

        Connection con = null;
        PreparedStatement psItems = null;
        PreparedStatement psStock = null;
        PreparedStatement psOrder = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String checkSql = "SELECT COUNT(*) FROM orders "
                    + "WHERE buyer_id = ? AND order_id = ? AND order_status = 'PENDING'";

            PreparedStatement checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, buyerId);
            checkPs.setInt(2, orderId);

            ResultSet checkRs = checkPs.executeQuery();

            int count = 0;

            if (checkRs.next()) {
                count = checkRs.getInt(1);
            }

            checkRs.close();
            checkPs.close();

            if (count == 0) {
                con.rollback();
                return false;
            }

            String itemsSql = "SELECT product_id, quantity FROM order_items WHERE order_id = ?";

            psItems = con.prepareStatement(itemsSql);
            psItems.setInt(1, orderId);

            ResultSet rs = psItems.executeQuery();

            String stockSql = "UPDATE products "
                    + "SET quantity = quantity + ?, "
                    + "status = CASE WHEN status = 'OUT_OF_STOCK' THEN 'ACTIVE' ELSE status END, "
                    + "updated_at = NOW() "
                    + "WHERE product_id = ?";

            psStock = con.prepareStatement(stockSql);

            while (rs.next()) {
                psStock.setDouble(1, rs.getDouble("quantity"));
                psStock.setInt(2, rs.getInt("product_id"));
                psStock.addBatch();
            }

            rs.close();

            psStock.executeBatch();

            String orderSql = "UPDATE orders "
                    + "SET order_status = 'CANCELLED', updated_at = NOW() "
                    + "WHERE buyer_id = ? AND order_id = ? AND order_status = 'PENDING'";

            psOrder = con.prepareStatement(orderSql);
            psOrder.setInt(1, buyerId);
            psOrder.setInt(2, orderId);

            int rows = psOrder.executeUpdate();

            if (rows == 0) {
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
            close(psItems);
            close(psStock);
            close(psOrder);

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

    /* =========================
       MAPPING
       ========================= */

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

    private double getAvailableQuantity(Connection con, int productId) throws SQLException {

        double quantity = 0;

        String sql = "SELECT quantity FROM products "
                + "WHERE product_id = ? AND status = 'ACTIVE'";

        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, productId);

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            quantity = rs.getDouble("quantity");
        }

        rs.close();
        ps.close();

        return quantity;
    }

    private List<Order> getOrderList(String sql, Object... params) {

        List<Order> list = new ArrayList<Order>();

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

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

    private List<Order> getOrderList(String sql, List<Object> params) {

        List<Order> list = new ArrayList<Order>();

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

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

    private void setParameters(PreparedStatement ps, List<Object> params) throws SQLException {

        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    private String generateOrderNo() {
        return "ORD" + System.currentTimeMillis();
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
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