package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Types;

import java.text.SimpleDateFormat;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "OrderServlet", urlPatterns = {"/order", "/OrderServlet"})
public class OrderServlet extends HttpServlet {

    private static final double DEFAULT_DELIVERY_FEE = 250.00;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "list";
        }

        switch (action) {

            case "list":
                listOrders(request, response);
                break;

            case "myOrders":
                listBuyerOrders(request, response);
                break;

            case "checkout":
                showCheckout(request, response);
                break;

            case "details":
            case "view":
                viewOrder(request, response);
                break;

            case "cancel":
                cancelOrder(request, response);
                break;

            case "accept":
                updateOrderStatus(request, response, "ACCEPTED");
                break;

            case "reject":
                updateOrderStatus(request, response, "REJECTED");
                break;

            case "packing":
                updateOrderStatus(request, response, "PACKING");
                break;

            case "ready":
                updateOrderStatus(request, response, "READY_FOR_DELIVERY");
                break;

            case "outForDelivery":
                updateOrderStatus(request, response, "OUT_FOR_DELIVERY");
                break;

            case "delivered":
                updateOrderStatus(request, response, "DELIVERED");
                break;

            default:
                listOrders(request, response);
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
            action = "placeOrder";
        }

        switch (action) {

            case "placeOrder":
                placeOrder(request, response);
                break;

            case "cancel":
                cancelOrder(request, response);
                break;

            case "updateStatus":
                String status = request.getParameter("orderStatus");

                if (isEmpty(status)) {
                    response.sendRedirect(request.getContextPath()
                            + "/order?action=list&error=invalid_status");
                    return;
                }

                updateOrderStatus(request, response, status.trim().toUpperCase());
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/order?action=list");
                break;
        }
    }

    private void listOrders(HttpServletRequest request,
                            HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);

        if ("BUYER".equals(role)) {
            listBuyerOrders(request, response);
            return;
        }

        if ("FARMER".equals(role)) {
            listFarmerOrders(request, response);
            return;
        }

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"DELIVERY_OFFICER".equals(role)) {

            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String sql = "SELECT o.order_id AS orderId, "
                + "o.order_id AS order_id, "
                + "o.order_no AS orderNo, "
                + "o.order_no AS order_no, "
                + "o.buyer_id AS buyerId, "
                + "o.buyer_id AS buyer_id, "
                + "o.total_amount AS totalAmount, "
                + "o.total_amount AS total_amount, "
                + "o.delivery_fee AS deliveryFee, "
                + "o.delivery_fee AS delivery_fee, "
                + "o.discount, "
                + "o.grand_total AS grandTotal, "
                + "o.grand_total AS grand_total, "
                + "o.payment_method AS paymentMethod, "
                + "o.payment_method AS payment_method, "
                + "o.payment_status AS paymentStatus, "
                + "o.payment_status AS payment_status, "
                + "o.order_status AS orderStatus, "
                + "o.order_status AS order_status, "
                + "o.delivery_address AS deliveryAddress, "
                + "o.delivery_address AS delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at AS createdAt, "
                + "o.created_at AS created_at, "
                + "o.updated_at AS updatedAt, "
                + "o.updated_at AS updated_at, "
                + "u.full_name AS buyerName, "
                + "u.full_name AS buyer_name, "
                + "u.email AS buyerEmail, "
                + "u.email AS buyer_email, "
                + "u.phone AS buyerPhone, "
                + "u.phone AS buyer_phone "
                + "FROM orders o "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "JOIN users u ON b.user_id = u.user_id "
                + "ORDER BY o.created_at DESC";

        request.setAttribute("orderList", getList(sql));
        request.getRequestDispatcher("/order/list.jsp").forward(request, response);
    }

    private void listBuyerOrders(HttpServletRequest request,
                                 HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        int buyerId = getBuyerIdFromSession(session);

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String status = request.getParameter("status");
        List<Object> params = new ArrayList<Object>();

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT order_id AS orderId, ");
        sql.append("order_id AS order_id, ");
        sql.append("order_no AS orderNo, ");
        sql.append("order_no AS order_no, ");
        sql.append("buyer_id AS buyerId, ");
        sql.append("buyer_id AS buyer_id, ");
        sql.append("total_amount AS totalAmount, ");
        sql.append("total_amount AS total_amount, ");
        sql.append("delivery_fee AS deliveryFee, ");
        sql.append("delivery_fee AS delivery_fee, ");
        sql.append("discount, ");
        sql.append("grand_total AS grandTotal, ");
        sql.append("grand_total AS grand_total, ");
        sql.append("payment_method AS paymentMethod, ");
        sql.append("payment_method AS payment_method, ");
        sql.append("payment_status AS paymentStatus, ");
        sql.append("payment_status AS payment_status, ");
        sql.append("order_status AS orderStatus, ");
        sql.append("order_status AS order_status, ");
        sql.append("delivery_address AS deliveryAddress, ");
        sql.append("delivery_address AS delivery_address, ");
        sql.append("district, ");
        sql.append("city, ");
        sql.append("notes, ");
        sql.append("created_at AS createdAt, ");
        sql.append("created_at AS created_at, ");
        sql.append("updated_at AS updatedAt, ");
        sql.append("updated_at AS updated_at ");
        sql.append("FROM orders ");
        sql.append("WHERE buyer_id = ? ");

        params.add(buyerId);

        if (!isEmpty(status) && !"ALL".equalsIgnoreCase(status)) {
            status = status.trim().toUpperCase();
            sql.append("AND order_status = ? ");
            params.add(status);
            request.setAttribute("selectedStatus", status);
        } else {
            request.setAttribute("selectedStatus", "ALL");
        }

        sql.append("ORDER BY created_at DESC");

        request.setAttribute("orderList", getList(sql.toString(), params.toArray()));

        request.getRequestDispatcher("/buyer/orders.jsp").forward(request, response);
    }

    private void listFarmerOrders(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        int farmerId = getSessionInt(session, "farmerId");

        if (farmerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT DISTINCT o.order_id AS orderId, "
                + "o.order_id AS order_id, "
                + "o.order_no AS orderNo, "
                + "o.order_no AS order_no, "
                + "o.buyer_id AS buyerId, "
                + "o.buyer_id AS buyer_id, "
                + "o.total_amount AS totalAmount, "
                + "o.total_amount AS total_amount, "
                + "o.delivery_fee AS deliveryFee, "
                + "o.delivery_fee AS delivery_fee, "
                + "o.discount, "
                + "o.grand_total AS grandTotal, "
                + "o.grand_total AS grand_total, "
                + "o.payment_method AS paymentMethod, "
                + "o.payment_method AS payment_method, "
                + "o.payment_status AS paymentStatus, "
                + "o.payment_status AS payment_status, "
                + "o.order_status AS orderStatus, "
                + "o.order_status AS order_status, "
                + "o.delivery_address AS deliveryAddress, "
                + "o.delivery_address AS delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at AS createdAt, "
                + "o.created_at AS created_at, "
                + "o.updated_at AS updatedAt, "
                + "o.updated_at AS updated_at, "
                + "u.full_name AS buyerName, "
                + "u.full_name AS buyer_name, "
                + "u.email AS buyerEmail, "
                + "u.email AS buyer_email, "
                + "u.phone AS buyerPhone, "
                + "u.phone AS buyer_phone "
                + "FROM orders o "
                + "JOIN order_items oi ON o.order_id = oi.order_id "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE oi.farmer_id = ? "
                + "ORDER BY o.created_at DESC";

        request.setAttribute("orderList", getList(sql, farmerId));
        request.getRequestDispatcher("/order/list.jsp").forward(request, response);
    }

    private void showCheckout(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        if (!isBuyerRole(request, response)) {
            return;
        }

        HttpSession session = request.getSession(false);
        int buyerId = getBuyerIdFromSession(session);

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

        String cartSql = "SELECT ci.cart_item_id AS cartItemId, "
                + "ci.cart_item_id AS cart_item_id, "
                + "ci.product_id AS productId, "
                + "ci.product_id AS product_id, "
                + "ci.quantity AS cartQuantity, "
                + "ci.quantity AS quantity, "
                + "p.product_name AS productName, "
                + "p.product_name AS product_name, "
                + "p.unit_type AS unitType, "
                + "p.unit_type AS unit_type, "
                + "p.price, "
                + "p.price AS unitPrice, "
                + "p.price AS unit_price, "
                + "p.quantity AS availableQuantity, "
                + "p.quantity AS available_quantity, "
                + "p.farmer_id AS farmerId, "
                + "p.farmer_id AS farmer_id, "
                + "f.farm_name AS farmName, "
                + "f.farm_name AS farm_name, "
                + "u.full_name AS farmerName, "
                + "u.full_name AS farmer_name, "
                + "(ci.quantity * p.price) AS itemTotal, "
                + "(ci.quantity * p.price) AS totalPrice, "
                + "(ci.quantity * p.price) AS total_price "
                + "FROM cart_items ci "
                + "JOIN products p ON ci.product_id = p.product_id "
                + "JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE ci.cart_id = ? "
                + "ORDER BY ci.cart_item_id ASC";

        double cartTotal = getCartTotal(cartId);
        double deliveryFee = cartTotal > 0 ? DEFAULT_DELIVERY_FEE : 0.00;
        double discount = 0.00;
        double grandTotal = cartTotal + deliveryFee - discount;

        request.setAttribute("cartId", cartId);
        request.setAttribute("cartItemList", getList(cartSql, cartId));
        request.setAttribute("cartTotal", cartTotal);
        request.setAttribute("subTotal", cartTotal);
        request.setAttribute("subtotal", cartTotal);
        request.setAttribute("deliveryFee", deliveryFee);
        request.setAttribute("discount", discount);
        request.setAttribute("grandTotal", grandTotal);
        request.setAttribute("buyer", getBuyerInfo(buyerId));

        request.getRequestDispatcher("/buyer/checkout.jsp").forward(request, response);
    }

    private void placeOrder(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException, ServletException {

        if (!isBuyerRole(request, response)) {
            return;
        }

        HttpSession session = request.getSession(false);
        int buyerId = getBuyerIdFromSession(session);
        int userId = getSessionInt(session, "userId");

        if (buyerId <= 0 || userId <= 0) {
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

        String deliveryAddress = request.getParameter("deliveryAddress");
        String district = request.getParameter("district");
        String city = request.getParameter("city");
        String notes = request.getParameter("notes");
        String paymentMethod = request.getParameter("paymentMethod");

        Map<String, Object> buyer = getBuyerInfo(buyerId);

        if (isEmpty(deliveryAddress)) {
            deliveryAddress = getMapString(buyer, "addressLine");
        }

        if (isEmpty(deliveryAddress)) {
            deliveryAddress = getMapString(buyer, "address_line");
        }

        if (isEmpty(district)) {
            district = getMapString(buyer, "district");
        }

        if (isEmpty(city)) {
            city = getMapString(buyer, "city");
        }

        if (isEmpty(deliveryAddress) || isEmpty(district) || isEmpty(city)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=checkout&error=delivery_required");
            return;
        }

        paymentMethod = normalizePaymentMethod(paymentMethod);

        double totalAmount = getCartTotal(cartId);
        double deliveryFee = getDoubleParameter(request, "deliveryFee");
        double discount = getDoubleParameter(request, "discount");

        if (isEmpty(request.getParameter("deliveryFee")) && totalAmount > 0) {
            deliveryFee = DEFAULT_DELIVERY_FEE;
        }

        if (deliveryFee < 0) {
            deliveryFee = 0.0;
        }

        if (discount < 0) {
            discount = 0.0;
        }

        double grandTotal = totalAmount + deliveryFee - discount;

        if (grandTotal < 0) {
            grandTotal = 0.0;
        }

        String orderNo = generateOrderNo();

        Connection con = null;
        PreparedStatement orderPs = null;
        ResultSet generatedKeys = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String orderSql = "INSERT INTO orders "
                    + "(order_no, buyer_id, total_amount, delivery_fee, discount, "
                    + "grand_total, payment_method, payment_status, order_status, "
                    + "delivery_address, district, city, notes) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING', 'PENDING', ?, ?, ?, ?)";

            orderPs = con.prepareStatement(orderSql, PreparedStatement.RETURN_GENERATED_KEYS);

            orderPs.setString(1, orderNo);
            orderPs.setInt(2, buyerId);
            orderPs.setDouble(3, totalAmount);
            orderPs.setDouble(4, deliveryFee);
            orderPs.setDouble(5, discount);
            orderPs.setDouble(6, grandTotal);
            orderPs.setString(7, paymentMethod);
            orderPs.setString(8, deliveryAddress.trim());
            orderPs.setString(9, district.trim());
            orderPs.setString(10, city.trim());
            orderPs.setString(11, trimOrNull(notes));

            int orderRows = orderPs.executeUpdate();

            if (orderRows <= 0) {
                con.rollback();
                response.sendRedirect(request.getContextPath()
                        + "/order?action=checkout&error=order_failed");
                return;
            }

            generatedKeys = orderPs.getGeneratedKeys();

            if (!generatedKeys.next()) {
                con.rollback();
                response.sendRedirect(request.getContextPath()
                        + "/order?action=checkout&error=order_id_failed");
                return;
            }

            int orderId = generatedKeys.getInt(1);

            List<Map<String, Object>> cartItems = getCartItemsForOrder(con, cartId);

            if (cartItems.isEmpty()) {
                con.rollback();
                response.sendRedirect(request.getContextPath()
                        + "/cart?action=view&error=cart_empty");
                return;
            }

            for (Map<String, Object> item : cartItems) {

                int productId = getMapInt(item, "productId");
                int farmerId = getMapInt(item, "farmerId");
                String productName = getMapString(item, "productName");
                String unitType = getMapString(item, "unitType");
                double quantity = getMapDouble(item, "cartQuantity");
                double unitPrice = getMapDouble(item, "price");
                double totalPrice = quantity * unitPrice;

                insertOrderItem(
                        con,
                        orderId,
                        productId,
                        farmerId,
                        productName,
                        quantity,
                        unitType,
                        unitPrice,
                        totalPrice
                );

                reduceProductStock(con, productId, quantity);
            }

            insertPayment(con, orderId, paymentMethod, grandTotal);
            insertDelivery(con, orderId, deliveryAddress.trim());

            clearCartItems(con, cartId);
            updateCartTime(con, cartId);

            tryInsertNotification(
                    con,
                    userId,
                    "Order Placed",
                    "Your order " + orderNo + " has been placed successfully.",
                    "ORDER"
            );

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&success=ordered");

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
                    + "/order?action=checkout&error=server");

        } finally {

            try {
                if (generatedKeys != null) {
                    generatedKeys.close();
                }

                if (orderPs != null) {
                    orderPs.close();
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

    private void viewOrder(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        int orderId = getIntParameter(request, "orderId");

        if (orderId <= 0) {
            orderId = getIntParameter(request, "id");
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=invalid_order");
            return;
        }

        if (!canAccessOrder(request, orderId)) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard");
            return;
        }

        String orderSql = "SELECT o.order_id AS orderId, "
                + "o.order_id AS order_id, "
                + "o.order_no AS orderNo, "
                + "o.order_no AS order_no, "
                + "o.buyer_id AS buyerId, "
                + "o.buyer_id AS buyer_id, "
                + "o.total_amount AS totalAmount, "
                + "o.total_amount AS total_amount, "
                + "o.delivery_fee AS deliveryFee, "
                + "o.delivery_fee AS delivery_fee, "
                + "o.discount, "
                + "o.grand_total AS grandTotal, "
                + "o.grand_total AS grand_total, "
                + "o.payment_method AS paymentMethod, "
                + "o.payment_method AS payment_method, "
                + "o.payment_status AS paymentStatus, "
                + "o.payment_status AS payment_status, "
                + "o.order_status AS orderStatus, "
                + "o.order_status AS order_status, "
                + "o.delivery_address AS deliveryAddress, "
                + "o.delivery_address AS delivery_address, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at AS createdAt, "
                + "o.created_at AS created_at, "
                + "o.updated_at AS updatedAt, "
                + "o.updated_at AS updated_at, "
                + "u.full_name AS buyerName, "
                + "u.full_name AS buyer_name, "
                + "u.email AS buyerEmail, "
                + "u.email AS buyer_email, "
                + "u.phone AS buyerPhone, "
                + "u.phone AS buyer_phone "
                + "FROM orders o "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE o.order_id = ? "
                + "LIMIT 1";

        String itemSql = "SELECT oi.order_item_id AS orderItemId, "
                + "oi.order_item_id AS order_item_id, "
                + "oi.order_id AS orderId, "
                + "oi.order_id AS order_id, "
                + "oi.product_id AS productId, "
                + "oi.product_id AS product_id, "
                + "oi.farmer_id AS farmerId, "
                + "oi.farmer_id AS farmer_id, "
                + "oi.product_name AS productName, "
                + "oi.product_name AS product_name, "
                + "oi.quantity, "
                + "oi.unit_type AS unitType, "
                + "oi.unit_type AS unit_type, "
                + "oi.unit_price AS unitPrice, "
                + "oi.unit_price AS unit_price, "
                + "oi.total_price AS totalPrice, "
                + "oi.total_price AS total_price, "
                + "oi.item_status AS itemStatus, "
                + "oi.item_status AS item_status, "
                + "f.farm_name AS farmName, "
                + "f.farm_name AS farm_name, "
                + "u.full_name AS farmerName, "
                + "u.full_name AS farmer_name "
                + "FROM order_items oi "
                + "JOIN farmers f ON oi.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE oi.order_id = ? "
                + "ORDER BY oi.order_item_id ASC";

        String paymentSql = "SELECT payment_id AS paymentId, "
                + "payment_id AS payment_id, "
                + "order_id AS orderId, "
                + "order_id AS order_id, "
                + "payment_method AS paymentMethod, "
                + "payment_method AS payment_method, "
                + "amount, "
                + "transaction_reference AS transactionReference, "
                + "transaction_reference AS transaction_reference, "
                + "payment_status AS paymentStatus, "
                + "payment_status AS payment_status, "
                + "paid_at AS paidAt, "
                + "paid_at AS paid_at, "
                + "created_at AS createdAt, "
                + "created_at AS created_at "
                + "FROM payments "
                + "WHERE order_id = ? "
                + "LIMIT 1";

        String deliverySql = "SELECT delivery_id AS deliveryId, "
                + "delivery_id AS delivery_id, "
                + "order_id AS orderId, "
                + "order_id AS order_id, "
                + "delivery_officer_id AS deliveryOfficerId, "
                + "delivery_officer_id AS delivery_officer_id, "
                + "delivery_status AS deliveryStatus, "
                + "delivery_status AS delivery_status, "
                + "pickup_address AS pickupAddress, "
                + "pickup_address AS pickup_address, "
                + "delivery_address AS deliveryAddress, "
                + "delivery_address AS delivery_address, "
                + "delivery_note AS deliveryNote, "
                + "delivery_note AS delivery_note, "
                + "assigned_at AS assignedAt, "
                + "assigned_at AS assigned_at, "
                + "delivered_at AS deliveredAt, "
                + "delivered_at AS delivered_at, "
                + "created_at AS createdAt, "
                + "created_at AS created_at "
                + "FROM deliveries "
                + "WHERE order_id = ? "
                + "LIMIT 1";

        request.setAttribute("order", getSingleRow(orderSql, orderId));
        request.setAttribute("orderItemList", getList(itemSql, orderId));
        request.setAttribute("payment", getSingleRow(paymentSql, orderId));
        request.setAttribute("delivery", getSingleRow(deliverySql, orderId));

        String role = getRole(request);

        if ("BUYER".equals(role)) {
            request.getRequestDispatcher("/buyer/order-details.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/order/details.jsp").forward(request, response);
        }
    }

    private void cancelOrder(HttpServletRequest request,
                             HttpServletResponse response)
            throws IOException {

        int orderId = getIntParameter(request, "orderId");

        if (orderId <= 0) {
            orderId = getIntParameter(request, "id");
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=invalid_order");
            return;
        }

        if (!canAccessOrder(request, orderId)) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard");
            return;
        }

        String currentStatus = getStringValue(
                "SELECT order_status FROM orders WHERE order_id = ?",
                orderId
        );

        if (isEmpty(currentStatus)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=order_not_found");
            return;
        }

        currentStatus = currentStatus.trim().toUpperCase();

        if (!currentStatus.equals("PENDING")
                && !currentStatus.equals("ACCEPTED")) {

            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&error=cannot_cancel");
            return;
        }

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            restoreStockForOrder(con, orderId);

            executeUpdate(con,
                    "UPDATE order_items SET item_status = 'CANCELLED' WHERE order_id = ?",
                    orderId);

            executeUpdate(con,
                    "UPDATE orders SET order_status = 'CANCELLED', updated_at = NOW() WHERE order_id = ?",
                    orderId);

            executeUpdateIgnore(con,
                    "UPDATE deliveries SET delivery_status = 'FAILED' WHERE order_id = ?",
                    orderId);

            int buyerUserId = getOrderBuyerUserId(con, orderId);

            if (buyerUserId > 0) {
                tryInsertNotification(
                        con,
                        buyerUserId,
                        "Order Cancelled",
                        "Your order has been cancelled successfully.",
                        "ORDER"
                );
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&success=cancelled");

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
                    + "/order?action=details&orderId=" + orderId
                    + "&error=cancel_failed");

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

    private void updateOrderStatus(HttpServletRequest request,
                                   HttpServletResponse response,
                                   String status)
            throws IOException {

        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"FARMER".equals(role)
                && !"DELIVERY_OFFICER".equals(role)
                && !"AGRI_OFFICER".equals(role)) {

            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        int orderId = getIntParameter(request, "orderId");

        if (orderId <= 0) {
            orderId = getIntParameter(request, "id");
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=invalid_order");
            return;
        }

        if (!canAccessOrder(request, orderId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        status = normalizeOrderStatus(status);

        String currentStatus = getStringValue(
                "SELECT order_status FROM orders WHERE order_id = ?",
                orderId
        );

        if (isEmpty(currentStatus)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=order_not_found");
            return;
        }

        currentStatus = currentStatus.trim().toUpperCase();

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            if (("REJECTED".equals(status) || "CANCELLED".equals(status))
                    && !"REJECTED".equals(currentStatus)
                    && !"CANCELLED".equals(currentStatus)) {

                restoreStockForOrder(con, orderId);

                executeUpdate(con,
                        "UPDATE order_items SET item_status = ? WHERE order_id = ?",
                        status,
                        orderId);
            }

            executeUpdate(con,
                    "UPDATE orders SET order_status = ?, updated_at = NOW() WHERE order_id = ?",
                    status,
                    orderId);

            if ("ACCEPTED".equals(status)) {
                executeUpdateIgnore(con,
                        "UPDATE order_items SET item_status = 'ACCEPTED' WHERE order_id = ?",
                        orderId);
            }

            if ("PACKING".equals(status)) {
                executeUpdateIgnore(con,
                        "UPDATE order_items SET item_status = 'PACKING' WHERE order_id = ?",
                        orderId);
            }

            if ("READY_FOR_DELIVERY".equals(status)) {
                executeUpdateIgnore(con,
                        "UPDATE deliveries SET delivery_status = 'READY_FOR_DELIVERY' WHERE order_id = ?",
                        orderId);
            }

            if ("OUT_FOR_DELIVERY".equals(status)) {
                executeUpdateIgnore(con,
                        "UPDATE deliveries SET delivery_status = 'OUT_FOR_DELIVERY' WHERE order_id = ?",
                        orderId);
            }

            if ("DELIVERED".equals(status)) {
                executeUpdateIgnore(con,
                        "UPDATE order_items SET item_status = 'DELIVERED' WHERE order_id = ?",
                        orderId);

                executeUpdateIgnore(con,
                        "UPDATE deliveries SET delivery_status = 'DELIVERED', delivered_at = NOW() WHERE order_id = ?",
                        orderId);
            }

            int buyerUserId = getOrderBuyerUserId(con, orderId);

            if (buyerUserId > 0) {
                tryInsertNotification(
                        con,
                        buyerUserId,
                        "Order Status Updated",
                        "Your order status has been updated to " + status + ".",
                        "ORDER"
                );
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&success=status_updated");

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
                    + "/order?action=details&orderId=" + orderId
                    + "&error=status_failed");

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

    private List<Map<String, Object>> getCartItemsForOrder(Connection con,
                                                           int cartId)
            throws Exception {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        String sql = "SELECT ci.cart_item_id AS cartItemId, "
                + "ci.product_id AS productId, "
                + "ci.quantity AS cartQuantity, "
                + "p.farmer_id AS farmerId, "
                + "p.product_name AS productName, "
                + "p.unit_type AS unitType, "
                + "p.price, "
                + "p.quantity AS availableQuantity "
                + "FROM cart_items ci "
                + "JOIN products p ON ci.product_id = p.product_id "
                + "WHERE ci.cart_id = ? "
                + "AND p.status = 'ACTIVE'";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {

                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                while (rs.next()) {

                    Map<String, Object> row = new HashMap<String, Object>();

                    for (int i = 1; i <= columnCount; i++) {
                        row.put(metaData.getColumnLabel(i), rs.getObject(i));
                    }

                    list.add(row);
                }
            }
        }

        return list;
    }

    private void insertOrderItem(Connection con,
                                 int orderId,
                                 int productId,
                                 int farmerId,
                                 String productName,
                                 double quantity,
                                 String unitType,
                                 double unitPrice,
                                 double totalPrice)
            throws Exception {

        String sql = "INSERT INTO order_items "
                + "(order_id, product_id, farmer_id, product_name, quantity, "
                + "unit_type, unit_price, total_price, item_status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setInt(2, productId);
            ps.setInt(3, farmerId);
            ps.setString(4, productName);
            ps.setDouble(5, quantity);
            ps.setString(6, unitType);
            ps.setDouble(7, unitPrice);
            ps.setDouble(8, totalPrice);

            ps.executeUpdate();
        }
    }

    private void reduceProductStock(Connection con,
                                    int productId,
                                    double quantity)
            throws Exception {

        String sql = "UPDATE products "
                + "SET quantity = quantity - ? "
                + "WHERE product_id = ? "
                + "AND quantity >= ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setDouble(1, quantity);
            ps.setInt(2, productId);
            ps.setDouble(3, quantity);

            int rows = ps.executeUpdate();

            if (rows <= 0) {
                throw new Exception("Stock update failed for product_id: " + productId);
            }
        }
    }

    private void restoreStockForOrder(Connection con,
                                      int orderId)
            throws Exception {

        String sql = "SELECT product_id, quantity "
                + "FROM order_items "
                + "WHERE order_id = ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    int productId = rs.getInt("product_id");
                    double quantity = rs.getDouble("quantity");

                    executeUpdate(con,
                            "UPDATE products SET quantity = quantity + ? WHERE product_id = ?",
                            quantity,
                            productId);
                }
            }
        }
    }

    private void insertPayment(Connection con,
                               int orderId,
                               String paymentMethod,
                               double amount)
            throws Exception {

        String sql = "INSERT INTO payments "
                + "(order_id, payment_method, amount, payment_status) "
                + "VALUES (?, ?, ?, 'PENDING')";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setString(2, paymentMethod);
            ps.setDouble(3, amount);

            ps.executeUpdate();
        }
    }

    private void insertDelivery(Connection con,
                                int orderId,
                                String deliveryAddress)
            throws Exception {

        String sql = "INSERT INTO deliveries "
                + "(order_id, delivery_status, delivery_address) "
                + "VALUES (?, 'NOT_ASSIGNED', ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setString(2, deliveryAddress);

            ps.executeUpdate();
        }
    }

    private void clearCartItems(Connection con,
                                int cartId)
            throws Exception {

        String sql = "DELETE FROM cart_items WHERE cart_id = ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    private void updateCartTime(Connection con,
                                int cartId)
            throws Exception {

        String sql = "UPDATE carts SET updated_at = CURRENT_TIMESTAMP WHERE cart_id = ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    private void insertNotification(Connection con,
                                    int userId,
                                    String title,
                                    String message,
                                    String type)
            throws Exception {

        String sql = "INSERT INTO notifications "
                + "(user_id, title, message, notification_type) "
                + "VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, type);

            ps.executeUpdate();
        }
    }

    private void tryInsertNotification(Connection con,
                                       int userId,
                                       String title,
                                       String message,
                                       String type) {

        try {
            insertNotification(con, userId, title, message, type);
        } catch (Exception e) {
            try {
                insertNotification(con, userId, title, message, "ACCOUNT");
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }
    }

    private boolean canAccessOrder(HttpServletRequest request, int orderId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        HttpSession session = request.getSession(false);

        if ("BUYER".equals(role)) {

            int buyerId = getBuyerIdFromSession(session);

            return exists(
                    "SELECT order_id FROM orders WHERE order_id = ? AND buyer_id = ? LIMIT 1",
                    orderId,
                    buyerId
            );
        }

        if ("FARMER".equals(role)) {

            int farmerId = getSessionInt(session, "farmerId");

            return exists(
                    "SELECT order_item_id FROM order_items WHERE order_id = ? AND farmer_id = ? LIMIT 1",
                    orderId,
                    farmerId
            );
        }

        if ("DELIVERY_OFFICER".equals(role)) {

            int deliveryOfficerId = getSessionInt(session, "deliveryOfficerId");

            return exists(
                    "SELECT delivery_id FROM deliveries "
                    + "WHERE order_id = ? "
                    + "AND (delivery_officer_id = ? OR delivery_officer_id IS NULL) "
                    + "LIMIT 1",
                    orderId,
                    deliveryOfficerId
            );
        }

        return false;
    }

    private Map<String, Object> getBuyerInfo(int buyerId) {

        String sql = "SELECT b.buyer_id AS buyerId, "
                + "b.buyer_id AS buyer_id, "
                + "b.user_id AS userId, "
                + "b.user_id AS user_id, "
                + "b.district, "
                + "b.city, "
                + "b.address_line AS addressLine, "
                + "b.address_line AS address_line, "
                + "u.full_name AS fullName, "
                + "u.full_name AS full_name, "
                + "u.email, "
                + "u.phone "
                + "FROM buyers b "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE b.buyer_id = ? "
                + "LIMIT 1";

        return getSingleRow(sql, buyerId);
    }

    private int getCartIdByBuyerId(int buyerId) {

        String sql = "SELECT cart_id FROM carts WHERE buyer_id = ? LIMIT 1";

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

    private int getCartItemCount(int cartId) {

        String sql = "SELECT COUNT(*) FROM cart_items WHERE cart_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private double getCartTotal(int cartId) {

        String sql = "SELECT IFNULL(SUM(ci.quantity * p.price), 0) "
                + "FROM cart_items ci "
                + "JOIN products p ON ci.product_id = p.product_id "
                + "WHERE ci.cart_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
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

                boolean hasItems = false;

                while (rs.next()) {

                    hasItems = true;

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

                return hasItems;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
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

    private boolean isBuyerRole(HttpServletRequest request,
                                HttpServletResponse response)
            throws IOException {

        if (!isLoggedIn(request, response)) {
            return false;
        }

        String role = getRole(request);

        if (!"BUYER".equals(role)) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard");
            return false;
        }

        HttpSession session = request.getSession(false);
        int buyerId = getBuyerIdFromSession(session);

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/logout");
            return false;
        }

        return true;
    }

    private int getBuyerIdFromSession(HttpSession session) {

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId > 0) {
            return buyerId;
        }

        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            return 0;
        }

        buyerId = getBuyerIdByUserId(userId);

        if (buyerId > 0 && session != null) {
            session.setAttribute("buyerId", buyerId);
        }

        return buyerId;
    }

    private int getBuyerIdByUserId(int userId) {

        if (userId <= 0) {
            return 0;
        }

        String sql = "SELECT buyer_id FROM buyers WHERE user_id = ? LIMIT 1";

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

    private int getOrderBuyerUserId(Connection con, int orderId) {

        String sql = "SELECT b.user_id "
                + "FROM orders o "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "WHERE o.order_id = ? "
                + "LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("user_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private Map<String, Object> getSingleRow(String sql, Object... params) {

        List<Map<String, Object>> list = getList(sql, params);

        if (list.isEmpty()) {
            return new HashMap<String, Object>();
        }

        return list.get(0);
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
                        row.put(metaData.getColumnLabel(i), rs.getObject(i));
                    }

                    list.add(row);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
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

    private String getStringValue(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getString(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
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

    private boolean executeUpdate(Connection con, String sql, Object... params)
            throws Exception {

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            return ps.executeUpdate() > 0;
        }
    }

    private void executeUpdateIgnore(Connection con, String sql, Object... params) {

        try {
            executeUpdate(con, sql, params);
        } catch (Exception e) {
            e.printStackTrace();
        }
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

    private String generateOrderNo() {

        String datePart = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
        int randomNumber = new Random().nextInt(900) + 100;

        return "ORD-" + datePart + "-" + randomNumber;
    }

    private String normalizePaymentMethod(String paymentMethod) {

        if (isEmpty(paymentMethod)) {
            return "CASH_ON_DELIVERY";
        }

        paymentMethod = paymentMethod.trim().toUpperCase();

        if (paymentMethod.equals("CASH_ON_DELIVERY")
                || paymentMethod.equals("BANK_TRANSFER")
                || paymentMethod.equals("ONLINE_PAYMENT")) {

            return paymentMethod;
        }

        return "CASH_ON_DELIVERY";
    }

    private String normalizeOrderStatus(String status) {

        if (isEmpty(status)) {
            return "PENDING";
        }

        status = status.trim().toUpperCase();

        if (status.equals("PENDING")
                || status.equals("ACCEPTED")
                || status.equals("REJECTED")
                || status.equals("PACKING")
                || status.equals("READY_FOR_DELIVERY")
                || status.equals("OUT_FOR_DELIVERY")
                || status.equals("DELIVERED")
                || status.equals("CANCELLED")) {

            return status;
        }

        return "PENDING";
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

    private int getMapInt(Map<String, Object> map, String key) {

        try {
            Object value = map.get(key);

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

    private double getMapDouble(Map<String, Object> map, String key) {

        try {
            Object value = map.get(key);

            if (value == null) {
                return 0.0;
            }

            if (value instanceof Double) {
                return (Double) value;
            }

            if (value instanceof Number) {
                return ((Number) value).doubleValue();
            }

            return Double.parseDouble(value.toString());

        } catch (Exception e) {
            return 0.0;
        }
    }

    private String getMapString(Map<String, Object> map, String key) {

        try {
            Object value = map.get(key);

            if (value == null) {
                return "";
            }

            return value.toString();

        } catch (Exception e) {
            return "";
        }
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