package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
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

@WebServlet(name = "CartServlet", urlPatterns = {"/cart", "/CartServlet"})
public class CartServlet extends HttpServlet {

    private static final double DEFAULT_DELIVERY_FEE = 250.00;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isBuyer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "view";
        }

        switch (action) {

            case "view":
                viewCart(request, response);
                break;

            case "add":
                addToCart(request, response);
                break;

            case "update":
                updateQuantity(request, response);
                break;

            case "remove":
                removeItem(request, response);
                break;

            case "clear":
                clearCart(request, response);
                break;

            case "checkout":
                checkout(request, response);
                break;

            default:
                viewCart(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isBuyer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "view";
        }

        switch (action) {

            case "add":
                addToCart(request, response);
                break;

            case "update":
                updateQuantity(request, response);
                break;

            case "remove":
                removeItem(request, response);
                break;

            case "clear":
                clearCart(request, response);
                break;

            case "checkout":
                checkout(request, response);
                break;

            default:
                viewCart(request, response);
                break;
        }
    }

    private void viewCart(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        int cartId = getOrCreateCartId(buyerId);

        if (cartId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/marketplace?action=list&error=cart_failed");
            return;
        }

        String sql = "SELECT ci.cart_item_id AS cartItemId, "
                + "ci.cart_item_id AS cart_item_id, "
                + "ci.cart_id AS cartId, "
                + "ci.cart_id AS cart_id, "
                + "ci.product_id AS productId, "
                + "ci.product_id AS product_id, "
                + "ci.quantity AS cartQuantity, "
                + "ci.quantity AS quantity, "
                + "ci.added_at AS addedAt, "
                + "ci.added_at AS added_at, "
                + "p.product_name AS productName, "
                + "p.product_name AS product_name, "
                + "p.description, "
                + "p.unit_type AS unitType, "
                + "p.unit_type AS unit_type, "
                + "p.price, "
                + "p.quantity AS availableQuantity, "
                + "p.quantity AS available_quantity, "
                + "p.status AS productStatus, "
                + "p.status AS product_status, "
                + "c.category_name AS categoryName, "
                + "c.category_name AS category_name, "
                + "f.farmer_id AS farmerId, "
                + "f.farmer_id AS farmer_id, "
                + "f.farm_name AS farmName, "
                + "f.farm_name AS farm_name, "
                + "f.district, "
                + "f.city, "
                + "u.full_name AS farmerName, "
                + "u.full_name AS farmer_name, "
                + "(ci.quantity * p.price) AS itemTotal, "
                + "(ci.quantity * p.price) AS totalPrice, "
                + "(ci.quantity * p.price) AS total_price, "
                + "(SELECT image_path FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY pi.is_main DESC, pi.image_id ASC LIMIT 1) AS mainImage, "
                + "(SELECT image_path FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY pi.is_main DESC, pi.image_id ASC LIMIT 1) AS image_path "
                + "FROM cart_items ci "
                + "JOIN products p ON ci.product_id = p.product_id "
                + "JOIN categories c ON p.category_id = c.category_id "
                + "JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE ci.cart_id = ? "
                + "ORDER BY ci.added_at DESC";

        List<Map<String, Object>> cartItemList = getList(sql, cartId);

        double subTotal = getCartTotal(cartId);
        double deliveryFee = 0.00;

        if (subTotal > 0) {
            deliveryFee = DEFAULT_DELIVERY_FEE;
        }

        double discount = 0.00;
        double grandTotal = subTotal + deliveryFee - discount;

        request.setAttribute("cartId", cartId);
        request.setAttribute("cartItemList", cartItemList);
        request.setAttribute("cartItems", cartItemList);
        request.setAttribute("cartItemCount", getCartItemCount(cartId));

        request.setAttribute("cartTotal", subTotal);
        request.setAttribute("subTotal", subTotal);
        request.setAttribute("subtotal", subTotal);
        request.setAttribute("deliveryFee", deliveryFee);
        request.setAttribute("discount", discount);
        request.setAttribute("grandTotal", grandTotal);

        request.getRequestDispatcher("/buyer/cart.jsp").forward(request, response);
    }

    private void addToCart(HttpServletRequest request,
                           HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int productId = getIntParameter(request, "productId");
        double quantity = getDoubleParameter(request, "quantity");

        if (productId <= 0) {
            productId = getIntParameter(request, "id");
        }

        if (quantity <= 0) {
            quantity = 1.00;
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/marketplace?action=list&error=invalid_product");
            return;
        }

        if (!isProductAvailable(productId)) {
            response.sendRedirect(request.getContextPath()
                    + "/marketplace?action=details&productId=" + productId
                    + "&error=product_not_available");
            return;
        }

        double availableQuantity = getAvailableQuantity(productId);

        if (quantity > availableQuantity) {
            response.sendRedirect(request.getContextPath()
                    + "/marketplace?action=details&productId=" + productId
                    + "&error=not_enough_stock");
            return;
        }

        int cartId = getOrCreateCartId(buyerId);

        if (cartId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/marketplace?action=details&productId=" + productId
                    + "&error=cart_failed");
            return;
        }

        double existingQuantity = getExistingCartQuantity(cartId, productId);
        double newQuantity = existingQuantity + quantity;

        if (newQuantity > availableQuantity) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=quantity_high");
            return;
        }

        boolean success;

        if (existingQuantity > 0) {
            String updateSql = "UPDATE cart_items "
                    + "SET quantity = ? "
                    + "WHERE cart_id = ? "
                    + "AND product_id = ?";

            success = executeUpdate(updateSql, newQuantity, cartId, productId);

        } else {
            String insertSql = "INSERT INTO cart_items "
                    + "(cart_id, product_id, quantity) "
                    + "VALUES (?, ?, ?)";

            success = executeUpdate(insertSql, cartId, productId, quantity);
        }

        if (success) {
            updateCartTime(cartId);

            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&success=added");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/marketplace?action=details&productId=" + productId
                    + "&error=add_failed");
        }
    }

    private void updateQuantity(HttpServletRequest request,
                                HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int cartItemId = getIntParameter(request, "cartItemId");
        double quantity = getDoubleParameter(request, "quantity");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (cartItemId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=invalid_item");
            return;
        }

        if (quantity <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=invalid_quantity");
            return;
        }

        int cartId = getCartIdByBuyerId(buyerId);

        if (cartId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=cart_not_found");
            return;
        }

        int productId = getProductIdByCartItem(cartItemId, cartId);

        if (productId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=item_not_found");
            return;
        }

        double availableQuantity = getAvailableQuantity(productId);

        if (quantity > availableQuantity) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=quantity_high");
            return;
        }

        String sql = "UPDATE cart_items "
                + "SET quantity = ? "
                + "WHERE cart_item_id = ? "
                + "AND cart_id = ?";

        boolean success = executeUpdate(sql, quantity, cartItemId, cartId);

        if (success) {
            updateCartTime(cartId);

            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&success=updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=update_failed");
        }
    }

    private void removeItem(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int cartItemId = getIntParameter(request, "cartItemId");

        if (cartItemId <= 0) {
            cartItemId = getIntParameter(request, "id");
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (cartItemId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=invalid_item");
            return;
        }

        int cartId = getCartIdByBuyerId(buyerId);

        if (cartId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=cart_not_found");
            return;
        }

        String sql = "DELETE FROM cart_items "
                + "WHERE cart_item_id = ? "
                + "AND cart_id = ?";

        boolean success = executeUpdate(sql, cartItemId, cartId);

        if (success) {
            updateCartTime(cartId);

            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&success=removed");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=remove_failed");
        }
    }

    private void clearCart(HttpServletRequest request,
                           HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        int cartId = getCartIdByBuyerId(buyerId);

        if (cartId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&success=cleared");
            return;
        }

        String sql = "DELETE FROM cart_items WHERE cart_id = ?";

        boolean success = executeUpdate(sql, cartId);

        if (success) {
            updateCartTime(cartId);

            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&success=cleared");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=clear_failed");
        }
    }

    private void checkout(HttpServletRequest request,
                          HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        int cartId = getCartIdByBuyerId(buyerId);

        if (cartId <= 0 || getCartItemCount(cartId) <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=cart_empty");
            return;
        }

        if (!isCartStockValid(cartId)) {
            response.sendRedirect(request.getContextPath()
                    + "/cart?action=view&error=quantity_high");
            return;
        }

        response.sendRedirect(request.getContextPath()
                + "/order?action=checkout");
    }

    private int getOrCreateCartId(int buyerId) {

        int cartId = getCartIdByBuyerId(buyerId);

        if (cartId > 0) {
            return cartId;
        }

        String sql = "INSERT INTO carts (buyer_id) VALUES (?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, buyerId);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private int getCartIdByBuyerId(int buyerId) {

        String sql = "SELECT cart_id FROM carts "
                + "WHERE buyer_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, buyerId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("cart_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private int getProductIdByCartItem(int cartItemId, int cartId) {

        String sql = "SELECT product_id FROM cart_items "
                + "WHERE cart_item_id = ? "
                + "AND cart_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartItemId);
            ps.setInt(2, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("product_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private boolean isProductAvailable(int productId) {

        String sql = "SELECT product_id FROM products "
                + "WHERE product_id = ? "
                + "AND status = 'ACTIVE' "
                + "AND quantity > 0 "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private double getAvailableQuantity(int productId) {

        String sql = "SELECT quantity FROM products "
                + "WHERE product_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("quantity");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private double getExistingCartQuantity(int cartId, int productId) {

        String sql = "SELECT quantity FROM cart_items "
                + "WHERE cart_id = ? "
                + "AND product_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);
            ps.setInt(2, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("quantity");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private boolean isCartStockValid(int cartId) {

        String sql = "SELECT ci.quantity AS cart_quantity, "
                + "p.quantity AS available_quantity, "
                + "p.status AS product_status "
                + "FROM cart_items ci "
                + "JOIN products p ON ci.product_id = p.product_id "
                + "WHERE ci.cart_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    double cartQuantity = rs.getDouble("cart_quantity");
                    double availableQuantity = rs.getDouble("available_quantity");
                    String productStatus = rs.getString("product_status");

                    if (!"ACTIVE".equalsIgnoreCase(productStatus)) {
                        return false;
                    }

                    if (cartQuantity <= 0 || cartQuantity > availableQuantity) {
                        return false;
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }

        return true;
    }

    private int getCartItemCount(int cartId) {

        String sql = "SELECT COUNT(*) AS item_count "
                + "FROM cart_items "
                + "WHERE cart_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("item_count");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private double getCartTotal(int cartId) {

        String sql = "SELECT IFNULL(SUM(ci.quantity * p.price), 0) AS cart_total "
                + "FROM cart_items ci "
                + "JOIN products p ON ci.product_id = p.product_id "
                + "WHERE ci.cart_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("cart_total");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private void updateCartTime(int cartId) {

        String sql = "UPDATE carts SET updated_at = CURRENT_TIMESTAMP "
                + "WHERE cart_id = ?";

        executeUpdate(sql, cartId);
    }

    private boolean isBuyer(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        String role = getRole(request);

        if (!"BUYER".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            int userId = getSessionInt(session, "userId");
            buyerId = getBuyerIdByUserId(userId);

            if (buyerId > 0) {
                session.setAttribute("buyerId", buyerId);
            }
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return false;
        }

        return true;
    }

    private int getBuyerIdByUserId(int userId) {

        if (userId <= 0) {
            return 0;
        }

        String sql = "SELECT buyer_id FROM buyers "
                + "WHERE user_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("buyer_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private List<Map<String, Object>> getList(String sql, Object... params) {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {

                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                while (rs.next()) {

                    Map<String, Object> row = new HashMap<String, Object>();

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

            } else {
                ps.setString(i + 1, String.valueOf(value));
            }
        }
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
}