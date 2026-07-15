package com.agrilink.dao;

import com.agrilink.model.Cart;
import com.agrilink.model.CartItem;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.List;

public class CartDAO {

    private static final double DELIVERY_FEE = 300.00;
    private static final double DISCOUNT = 0.00;

    /* =========================
       CART BASIC METHODS
       ========================= */

    public int getOrCreateCartId(int buyerId) {

        int cartId = 0;

        String selectSql = "SELECT cart_id FROM carts WHERE buyer_id = ? LIMIT 1";

        Connection con = null;
        PreparedStatement selectPs = null;
        PreparedStatement insertPs = null;
        ResultSet rs = null;
        ResultSet keyRs = null;

        try {
            con = DBConnection.getConnection();

            selectPs = con.prepareStatement(selectSql);
            selectPs.setInt(1, buyerId);

            rs = selectPs.executeQuery();

            if (rs.next()) {
                cartId = rs.getInt("cart_id");
            }

            if (cartId == 0) {

                String insertSql = "INSERT INTO carts (buyer_id, created_at) VALUES (?, NOW())";

                insertPs = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
                insertPs.setInt(1, buyerId);

                insertPs.executeUpdate();

                keyRs = insertPs.getGeneratedKeys();

                if (keyRs.next()) {
                    cartId = keyRs.getInt(1);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(keyRs);
            close(rs);
            close(selectPs);
            close(insertPs);
            close(con);
        }

        return cartId;
    }

    public Cart getCartByBuyerId(int buyerId) {

        Cart cart = null;

        String sql = "SELECT "
                + "c.cart_id, c.buyer_id, "
                + "u.full_name AS buyer_name, u.email AS buyer_email, "
                + "'ACTIVE' AS status, "
                + "IFNULL(COUNT(ci.cart_item_id), 0) AS total_items, "
                + "IFNULL(SUM(ci.quantity * p.price), 0) AS subtotal, "
                + "c.created_at, '' AS updated_at "
                + "FROM carts c "
                + "INNER JOIN buyers b ON c.buyer_id = b.buyer_id "
                + "INNER JOIN users u ON b.user_id = u.user_id "
                + "LEFT JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "LEFT JOIN products p ON ci.product_id = p.product_id "
                + "WHERE c.buyer_id = ? "
                + "GROUP BY c.cart_id, c.buyer_id, u.full_name, u.email, c.created_at "
                + "LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, buyerId);

            rs = ps.executeQuery();

            if (rs.next()) {
                cart = mapCart(rs);

                double subtotal = cart.getSubtotal();
                double deliveryFee = getDeliveryFee(subtotal);
                double grandTotal = getGrandTotal(subtotal);

                cart.setDeliveryFee(deliveryFee);
                cart.setDiscount(DISCOUNT);
                cart.setGrandTotal(grandTotal);
                cart.setCartItems(getCartItems(buyerId));
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return cart;
    }

    public boolean createCartForBuyer(int buyerId) {

        if (buyerId <= 0) {
            return false;
        }

        int cartId = getOrCreateCartId(buyerId);

        return cartId > 0;
    }

    public boolean deleteCartByBuyerId(int buyerId) {

        if (buyerId <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement psItems = null;
        PreparedStatement psCart = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String deleteItemsSql = "DELETE ci FROM cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "WHERE c.buyer_id = ?";

            psItems = con.prepareStatement(deleteItemsSql);
            psItems.setInt(1, buyerId);
            psItems.executeUpdate();

            String deleteCartSql = "DELETE FROM carts WHERE buyer_id = ?";

            psCart = con.prepareStatement(deleteCartSql);
            psCart.setInt(1, buyerId);
            psCart.executeUpdate();

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();

            rollback(con);
            return false;

        } finally {
            close(psItems);
            close(psCart);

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
       CART ITEM METHODS
       ========================= */

    public boolean addToCart(int buyerId, int productId, double quantity) {

        if (buyerId <= 0 || productId <= 0 || quantity <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement updatePs = null;
        PreparedStatement insertPs = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            double availableQuantity = getAvailableQuantity(con, productId);

            if (availableQuantity <= 0 || quantity > availableQuantity) {
                con.rollback();
                return false;
            }

            int cartId = getOrCreateCartId(buyerId);

            if (cartId <= 0) {
                con.rollback();
                return false;
            }

            int existingCartItemId = 0;
            double existingQuantity = 0;

            String checkSql = "SELECT ci.cart_item_id, ci.quantity "
                    + "FROM cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "WHERE c.buyer_id = ? AND ci.product_id = ?";

            checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, buyerId);
            checkPs.setInt(2, productId);

            rs = checkPs.executeQuery();

            if (rs.next()) {
                existingCartItemId = rs.getInt("cart_item_id");
                existingQuantity = rs.getDouble("quantity");
            }

            double newQuantity = existingQuantity + quantity;

            if (newQuantity > availableQuantity) {
                con.rollback();
                return false;
            }

            if (existingCartItemId > 0) {

                String updateSql = "UPDATE cart_items "
                        + "SET quantity = ? "
                        + "WHERE cart_item_id = ?";

                updatePs = con.prepareStatement(updateSql);
                updatePs.setDouble(1, newQuantity);
                updatePs.setInt(2, existingCartItemId);

                updatePs.executeUpdate();

            } else {

                String insertSql = "INSERT INTO cart_items "
                        + "(cart_id, product_id, quantity, created_at) "
                        + "VALUES (?, ?, ?, NOW())";

                insertPs = con.prepareStatement(insertSql);
                insertPs.setInt(1, cartId);
                insertPs.setInt(2, productId);
                insertPs.setDouble(3, quantity);

                insertPs.executeUpdate();
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();

            rollback(con);
            return false;

        } finally {
            close(rs);
            close(checkPs);
            close(updatePs);
            close(insertPs);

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

    public boolean updateCartItem(int buyerId, int cartItemId, double quantity) {

        if (buyerId <= 0 || cartItemId <= 0 || quantity <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();

            String checkSql = "SELECT p.quantity AS available_quantity "
                    + "FROM cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "INNER JOIN products p ON ci.product_id = p.product_id "
                    + "WHERE c.buyer_id = ? "
                    + "AND ci.cart_item_id = ? "
                    + "AND p.status = 'ACTIVE'";

            checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, buyerId);
            checkPs.setInt(2, cartItemId);

            rs = checkPs.executeQuery();

            double availableQuantity = 0;

            if (rs.next()) {
                availableQuantity = rs.getDouble("available_quantity");
            }

            if (availableQuantity <= 0 || quantity > availableQuantity) {
                return false;
            }

            String updateSql = "UPDATE cart_items ci "
                    + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                    + "SET ci.quantity = ? "
                    + "WHERE c.buyer_id = ? "
                    + "AND ci.cart_item_id = ?";

            updatePs = con.prepareStatement(updateSql);
            updatePs.setDouble(1, quantity);
            updatePs.setInt(2, buyerId);
            updatePs.setInt(3, cartItemId);

            int rows = updatePs.executeUpdate();

            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            close(rs);
            close(checkPs);
            close(updatePs);
            close(con);
        }
    }

    public boolean removeCartItem(int buyerId, int cartItemId) {

        if (buyerId <= 0 || cartItemId <= 0) {
            return false;
        }

        String sql = "DELETE ci FROM cart_items ci "
                + "INNER JOIN carts c ON ci.cart_id = c.cart_id "
                + "WHERE c.buyer_id = ? "
                + "AND ci.cart_item_id = ?";

        return executeUpdate(sql, buyerId, cartItemId);
    }

    public boolean clearCart(int buyerId) {

        if (buyerId <= 0) {
            return false;
        }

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
                + "ORDER BY ci.cart_item_id DESC";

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

    public CartItem getCartItemById(int buyerId, int cartItemId) {

        CartItem item = null;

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
                + "AND ci.cart_item_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, buyerId);
            ps.setInt(2, cartItemId);

            rs = ps.executeQuery();

            if (rs.next()) {
                item = mapCartItem(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return item;
    }

    public boolean isProductAlreadyInCart(int buyerId, int productId) {

        String sql = "SELECT COUNT(*) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "WHERE c.buyer_id = ? "
                + "AND ci.product_id = ?";

        return getIntValue(sql, buyerId, productId) > 0;
    }

    /* =========================
       CART TOTALS
       ========================= */

    public int getCartItemCount(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "WHERE c.buyer_id = ?";

        return getIntValue(sql, buyerId);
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

        double grandTotal = subtotal + DELIVERY_FEE - DISCOUNT;

        if (grandTotal < 0) {
            return 0;
        }

        return grandTotal;
    }

    public boolean isCartEmpty(int buyerId) {
        return getCartItemCount(buyerId) == 0;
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

    public boolean validateCartForCheckout(int buyerId) {

        if (buyerId <= 0) {
            return false;
        }

        if (isCartEmpty(buyerId)) {
            return false;
        }

        return isCartStockAvailable(buyerId);
    }

    /* =========================
       MAPPING METHODS
       ========================= */

    private Cart mapCart(ResultSet rs) throws SQLException {

        Cart cart = new Cart();

        cart.setCartId(rs.getInt("cart_id"));
        cart.setBuyerId(rs.getInt("buyer_id"));

        cart.setBuyerName(rs.getString("buyer_name"));
        cart.setBuyerEmail(rs.getString("buyer_email"));
        cart.setStatus(rs.getString("status"));

        cart.setTotalItems(rs.getInt("total_items"));
        cart.setSubtotal(rs.getDouble("subtotal"));

        cart.setCreatedAt(rs.getString("created_at"));
        cart.setUpdatedAt(rs.getString("updated_at"));

        return cart;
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
       HELPER METHODS
       ========================= */

    private double getAvailableQuantity(Connection con, int productId) throws SQLException {

        double quantity = 0;

        String sql = "SELECT quantity "
                + "FROM products "
                + "WHERE product_id = ? "
                + "AND status = 'ACTIVE'";

        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            ps = con.prepareStatement(sql);
            ps.setInt(1, productId);

            rs = ps.executeQuery();

            if (rs.next()) {
                quantity = rs.getDouble("quantity");
            }

        } finally {
            close(rs);
            close(ps);
        }

        return quantity;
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

    private void rollback(Connection con) {

        try {
            if (con != null) {
                con.rollback();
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