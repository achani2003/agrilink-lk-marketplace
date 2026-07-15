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

@WebServlet("/buyer")
public class BuyerServlet extends HttpServlet {

    private static final String NOTIFICATION_TYPE_ACCOUNT = "ACCOUNT";

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isBuyer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (isEmpty(action)) {
            action = "dashboard";
        }

        switch (action) {

            case "dashboard":
                showDashboard(request, response);
                break;

            case "profile":
                showProfile(request, response);
                break;

            case "orders":
                showOrders(request, response);
                break;

            case "orderDetails":
                showOrderDetails(request, response);
                break;

            case "reviews":
                showReviews(request, response);
                break;

            case "reviewForm":
                showReviewForm(request, response);
                break;

            case "notifications":
                showNotifications(request, response);
                break;

            case "markNotificationRead":
                markNotificationRead(request, response);
                break;

            case "marketplace":
                response.sendRedirect(request.getContextPath()
                        + "/marketplace?action=list");
                break;

            case "cart":
                response.sendRedirect(request.getContextPath()
                        + "/cart?action=view");
                break;

            /*
             * Cancel order should NOT run using GET.
             * Use POST form from JSP.
             */
            case "cancelOrder":
                response.sendRedirect(request.getContextPath()
                        + "/buyer?action=orders&error=use_post_cancel");
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/buyer?action=dashboard");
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

        if (isEmpty(action)) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=dashboard");
            return;
        }

        switch (action) {

            case "updateProfile":
                updateProfile(request, response);
                break;

            case "addReview":
                addReview(request, response);
                break;

            case "cancelOrder":
                cancelOrder(request, response);
                break;

            case "markNotificationRead":
                markNotificationRead(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/buyer?action=dashboard");
                break;
        }
    }

    private void showDashboard(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int userId = getSessionInt(session, "userId");

        if (buyerId <= 0 || userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        request.setAttribute("buyerId", buyerId);

        request.setAttribute("totalOrders", getCount(
                "SELECT COUNT(*) FROM orders WHERE buyer_id = ?",
                buyerId));

        request.setAttribute("pendingOrders", getCount(
                "SELECT COUNT(*) FROM orders "
                + "WHERE buyer_id = ? AND order_status = 'PENDING'",
                buyerId));

        request.setAttribute("deliveredOrders", getCount(
                "SELECT COUNT(*) FROM orders "
                + "WHERE buyer_id = ? AND order_status = 'DELIVERED'",
                buyerId));

        request.setAttribute("cancelledOrders", getCount(
                "SELECT COUNT(*) FROM orders "
                + "WHERE buyer_id = ? AND order_status = 'CANCELLED'",
                buyerId));

        request.setAttribute("cartItemCount", getCount(
                "SELECT COUNT(ci.cart_item_id) "
                + "FROM carts c "
                + "JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "WHERE c.buyer_id = ?",
                buyerId));

        /*
         * IMPORTANT:
         * Revenue/spent amount is calculated from payments table
         * where payment_status = 'PAID'.
         */
        request.setAttribute("totalSpent", getDouble(
                "SELECT IFNULL(SUM(p.amount), 0) "
                + "FROM payments p "
                + "JOIN orders o ON p.order_id = o.order_id "
                + "WHERE o.buyer_id = ? "
                + "AND p.payment_status = 'PAID'",
                buyerId));

        request.setAttribute("reviewCount", getCount(
                "SELECT COUNT(*) FROM reviews WHERE buyer_id = ?",
                buyerId));

        request.setAttribute("unreadNotifications", getCount(
                "SELECT COUNT(*) FROM notifications "
                + "WHERE user_id = ? AND is_read = 0",
                userId));

        String recentOrdersSql = "SELECT order_id, order_no, total_amount, "
                + "delivery_fee, discount, grand_total, payment_method, "
                + "payment_status, order_status, district, city, created_at "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "ORDER BY created_at DESC "
                + "LIMIT 5";

        request.setAttribute("recentOrders", getList(recentOrdersSql, buyerId));

        String featuredProductsSql = "SELECT product_id, product_name, description, "
                + "unit_type, price, quantity, category_name, farm_name, "
                + "farmer_name, district, city "
                + "FROM view_marketplace_products "
                + "ORDER BY product_id DESC "
                + "LIMIT 6";

        request.setAttribute("featuredProducts", getList(featuredProductsSql));

        request.getRequestDispatcher("/buyer/dashboard.jsp")
                .forward(request, response);
    }

    private void showProfile(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT b.buyer_id, b.user_id, b.district, b.city, "
                + "b.address_line, b.created_at, "
                + "u.full_name, u.email, u.phone, u.status AS user_status "
                + "FROM buyers b "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE b.buyer_id = ? "
                + "LIMIT 1";

        request.setAttribute("buyer", getSingleRow(sql, buyerId));

        request.getRequestDispatcher("/buyer/profile.jsp")
                .forward(request, response);
    }

    private void updateProfile(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int userId = getSessionInt(session, "userId");

        if (buyerId <= 0 || userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String fullName = trimOrNull(request.getParameter("fullName"));
        String phone = trimOrNull(request.getParameter("phone"));
        String district = trimOrNull(request.getParameter("district"));
        String city = trimOrNull(request.getParameter("city"));
        String addressLine = trimOrNull(request.getParameter("addressLine"));

        if (isEmpty(fullName) || isEmpty(phone)
                || isEmpty(district) || isEmpty(city)
                || isEmpty(addressLine)) {

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=profile&error=empty");
            return;
        }

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String userSql = "UPDATE users "
                    + "SET full_name = ?, phone = ? "
                    + "WHERE user_id = ?";

            try (PreparedStatement ps = con.prepareStatement(userSql)) {
                ps.setString(1, fullName);
                ps.setString(2, phone);
                ps.setInt(3, userId);
                ps.executeUpdate();
            }

            String buyerSql = "UPDATE buyers "
                    + "SET district = ?, city = ?, address_line = ? "
                    + "WHERE buyer_id = ?";

            try (PreparedStatement ps = con.prepareStatement(buyerSql)) {
                ps.setString(1, district);
                ps.setString(2, city);
                ps.setString(3, addressLine);
                ps.setInt(4, buyerId);
                ps.executeUpdate();
            }

            insertBuyerNotification(con, userId,
                    "Profile Updated",
                    "Your buyer profile was updated successfully.");

            con.commit();

            session.setAttribute("fullName", fullName);

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=profile&success=updated");

        } catch (Exception e) {

            rollback(con);
            e.printStackTrace();

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=profile&error=update_failed");

        } finally {
            closeConnection(con);
        }
    }

    private void showOrders(HttpServletRequest request,
                            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String status = request.getParameter("status");

        String sql;

        if (isEmpty(status) || "ALL".equalsIgnoreCase(status)) {

            request.setAttribute("selectedStatus", "ALL");

            sql = "SELECT order_id, order_no, total_amount, delivery_fee, "
                    + "discount, grand_total, payment_method, payment_status, "
                    + "order_status, delivery_address, district, city, notes, "
                    + "created_at, updated_at "
                    + "FROM orders "
                    + "WHERE buyer_id = ? "
                    + "ORDER BY created_at DESC";

            request.setAttribute("orderList", getList(sql, buyerId));

        } else {

            status = status.trim().toUpperCase();

            if (!isValidOrderStatus(status)) {
                status = "ALL";
            }

            request.setAttribute("selectedStatus", status);

            if ("ALL".equals(status)) {

                sql = "SELECT order_id, order_no, total_amount, delivery_fee, "
                        + "discount, grand_total, payment_method, payment_status, "
                        + "order_status, delivery_address, district, city, notes, "
                        + "created_at, updated_at "
                        + "FROM orders "
                        + "WHERE buyer_id = ? "
                        + "ORDER BY created_at DESC";

                request.setAttribute("orderList", getList(sql, buyerId));

            } else {

                sql = "SELECT order_id, order_no, total_amount, delivery_fee, "
                        + "discount, grand_total, payment_method, payment_status, "
                        + "order_status, delivery_address, district, city, notes, "
                        + "created_at, updated_at "
                        + "FROM orders "
                        + "WHERE buyer_id = ? "
                        + "AND order_status = ? "
                        + "ORDER BY created_at DESC";

                request.setAttribute("orderList", getList(sql, buyerId, status));
            }
        }

        request.getRequestDispatcher("/buyer/orders.jsp")
                .forward(request, response);
    }

    private void showOrderDetails(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int orderId = getIntParameter(request, "orderId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=invalid_order");
            return;
        }

        String orderSql = "SELECT order_id, order_no, buyer_id, total_amount, "
                + "delivery_fee, discount, grand_total, payment_method, "
                + "payment_status, order_status, delivery_address, district, "
                + "city, notes, created_at, updated_at "
                + "FROM orders "
                + "WHERE order_id = ? AND buyer_id = ? "
                + "LIMIT 1";

        Map<String, Object> order = getSingleRow(orderSql, orderId, buyerId);

        if (order.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=order_not_found");
            return;
        }

        String itemSql = "SELECT oi.order_item_id, oi.order_id, oi.product_id, "
                + "oi.farmer_id, oi.product_name, oi.quantity, oi.unit_type, "
                + "oi.unit_price, oi.total_price, oi.item_status, "
                + "f.farm_name, u.full_name AS farmer_name "
                + "FROM order_items oi "
                + "JOIN farmers f ON oi.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE oi.order_id = ? "
                + "ORDER BY oi.order_item_id ASC";

        String paymentSql = "SELECT payment_id, order_id, payment_method, "
                + "amount, transaction_reference, payment_status, paid_at, created_at "
                + "FROM payments "
                + "WHERE order_id = ? "
                + "ORDER BY payment_id DESC "
                + "LIMIT 1";

        String deliverySql = "SELECT delivery_id, order_id, delivery_officer_id, "
                + "delivery_status, pickup_address, delivery_address, "
                + "delivery_note, assigned_at, delivered_at, created_at "
                + "FROM deliveries "
                + "WHERE order_id = ? "
                + "ORDER BY delivery_id DESC "
                + "LIMIT 1";

        request.setAttribute("order", order);
        request.setAttribute("orderItemList", getList(itemSql, orderId));
        request.setAttribute("payment", getSingleRow(paymentSql, orderId));
        request.setAttribute("delivery", getSingleRow(deliverySql, orderId));

        request.getRequestDispatcher("/buyer/order-details.jsp")
                .forward(request, response);
    }

    private void cancelOrder(HttpServletRequest request,
                             HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int userId = getSessionInt(session, "userId");
        int orderId = getIntParameter(request, "orderId");

        if (buyerId <= 0 || userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=invalid_order");
            return;
        }

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String currentStatus = null;
            String orderNo = null;

            String checkSql = "SELECT order_no, order_status "
                    + "FROM orders "
                    + "WHERE order_id = ? AND buyer_id = ? "
                    + "LIMIT 1 "
                    + "FOR UPDATE";

            try (PreparedStatement ps = con.prepareStatement(checkSql)) {
                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        orderNo = rs.getString("order_no");
                        currentStatus = rs.getString("order_status");
                    }
                }
            }

            if (isEmpty(currentStatus)) {
                rollback(con);
                response.sendRedirect(request.getContextPath()
                        + "/buyer?action=orders&error=order_not_found");
                return;
            }

            currentStatus = currentStatus.trim().toUpperCase();

            /*
             * Buyer can cancel only before packing/delivery flow starts.
             */
            if (!"PENDING".equals(currentStatus)
                    && !"ACCEPTED".equals(currentStatus)) {

                rollback(con);
                response.sendRedirect(request.getContextPath()
                        + "/buyer?action=orders&error=cannot_cancel");
                return;
            }

            String orderUpdateSql = "UPDATE orders "
                    + "SET order_status = 'CANCELLED', updated_at = NOW() "
                    + "WHERE order_id = ? AND buyer_id = ?";

            try (PreparedStatement ps = con.prepareStatement(orderUpdateSql)) {
                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.executeUpdate();
            }

            /*
             * Update order items also.
             */
            String itemUpdateSql = "UPDATE order_items "
                    + "SET item_status = 'CANCELLED' "
                    + "WHERE order_id = ?";

            try (PreparedStatement ps = con.prepareStatement(itemUpdateSql)) {
                ps.setInt(1, orderId);
                ps.executeUpdate();
            }

            /*
             * Restore product stock.
             * This is useful when stock was reduced during checkout/order placement.
             */
            String stockRestoreSql = "UPDATE products p "
                    + "JOIN order_items oi ON p.product_id = oi.product_id "
                    + "SET p.quantity = p.quantity + oi.quantity "
                    + "WHERE oi.order_id = ?";

            try (PreparedStatement ps = con.prepareStatement(stockRestoreSql)) {
                ps.setInt(1, orderId);
                ps.executeUpdate();
            }

            insertBuyerNotification(con, userId,
                    "Order Cancelled",
                    "Your order " + safeText(orderNo) + " has been cancelled.");

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&success=cancelled");

        } catch (Exception e) {

            rollback(con);
            e.printStackTrace();

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=cancel_failed");

        } finally {
            closeConnection(con);
        }
    }

    private void showReviews(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT r.review_id, r.order_id, r.buyer_id, r.farmer_id, "
                + "r.product_id, r.rating, r.review_text, r.status, r.created_at, "
                + "o.order_no, p.product_name, "
                + "f.farm_name, u.full_name AS farmer_name "
                + "FROM reviews r "
                + "JOIN orders o ON r.order_id = o.order_id "
                + "JOIN farmers f ON r.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "LEFT JOIN products p ON r.product_id = p.product_id "
                + "WHERE r.buyer_id = ? "
                + "ORDER BY r.created_at DESC";

        request.setAttribute("reviewList", getList(sql, buyerId));

        request.getRequestDispatcher("/buyer/reviews.jsp")
                .forward(request, response);
    }

    private void showReviewForm(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int orderId = getIntParameter(request, "orderId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=invalid_order");
            return;
        }

        String orderSql = "SELECT order_id, order_no, buyer_id, grand_total, "
                + "payment_status, order_status, created_at "
                + "FROM orders "
                + "WHERE order_id = ? AND buyer_id = ? "
                + "LIMIT 1";

        Map<String, Object> order = getSingleRow(orderSql, orderId, buyerId);

        if (order.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=order_not_found");
            return;
        }

        Object orderStatusObj = order.get("order_status");
        String orderStatus = orderStatusObj == null ? "" : orderStatusObj.toString();

        if (!"DELIVERED".equalsIgnoreCase(orderStatus)) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orderDetails&orderId=" + orderId
                    + "&error=review_after_delivery_only");
            return;
        }

        /*
         * Do not filter using oi.item_status = 'DELIVERED'.
         * Your main delivery flow uses orders.order_status.
         */
        String itemSql = "SELECT oi.order_item_id, oi.order_id, oi.product_id, "
                + "oi.farmer_id, oi.product_name, oi.quantity, oi.unit_type, "
                + "oi.unit_price, oi.total_price, oi.item_status, "
                + "f.farm_name, u.full_name AS farmer_name "
                + "FROM order_items oi "
                + "JOIN farmers f ON oi.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE oi.order_id = ? "
                + "ORDER BY oi.order_item_id ASC";

        request.setAttribute("order", order);
        request.setAttribute("orderItemList", getList(itemSql, orderId));

        request.getRequestDispatcher("/buyer/add-review.jsp")
                .forward(request, response);
    }

    private void addReview(HttpServletRequest request,
                           HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int userId = getSessionInt(session, "userId");

        int orderId = getIntParameter(request, "orderId");
        int farmerId = getIntParameter(request, "farmerId");
        Integer productId = getIntegerParameter(request, "productId");
        int rating = getIntParameter(request, "rating");

        String reviewText = trimOrNull(request.getParameter("reviewText"));

        if (isEmpty(reviewText)) {
            reviewText = trimOrNull(request.getParameter("comment"));
        }

        if (buyerId <= 0 || userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (orderId <= 0 || farmerId <= 0 || rating < 1 || rating > 5) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=invalid_review");
            return;
        }

        if (!isOrderBelongsToBuyer(orderId, buyerId)) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orders&error=order_not_found");
            return;
        }

        if (!isOrderDelivered(orderId)) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orderDetails&orderId=" + orderId
                    + "&error=review_after_delivery_only");
            return;
        }

        if (!isValidReviewTarget(orderId, buyerId, farmerId, productId)) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orderDetails&orderId=" + orderId
                    + "&error=invalid_review_item");
            return;
        }

        if (hasReview(orderId, buyerId, farmerId, productId)) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orderDetails&orderId=" + orderId
                    + "&error=already_reviewed");
            return;
        }

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "INSERT INTO reviews "
                    + "(order_id, buyer_id, farmer_id, product_id, rating, review_text, status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, 'VISIBLE')";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.setInt(3, farmerId);

                if (productId == null || productId <= 0) {
                    ps.setNull(4, Types.INTEGER);
                } else {
                    ps.setInt(4, productId);
                }

                ps.setInt(5, rating);
                ps.setString(6, reviewText);

                ps.executeUpdate();
            }

            insertBuyerNotification(con, userId,
                    "Review Added",
                    "Your review was submitted successfully.");

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orderDetails&orderId=" + orderId
                    + "&success=review_added");

        } catch (Exception e) {

            rollback(con);
            e.printStackTrace();

            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=orderDetails&orderId=" + orderId
                    + "&error=review_failed");

        } finally {
            closeConnection(con);
        }
    }

    private void showNotifications(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT notification_id, user_id, title, message, "
                + "notification_type, is_read, created_at "
                + "FROM notifications "
                + "WHERE user_id = ? "
                + "ORDER BY created_at DESC";

        request.setAttribute("notificationList", getList(sql, userId));

        request.getRequestDispatcher("/buyer/notifications.jsp")
                .forward(request, response);
    }

    private void markNotificationRead(HttpServletRequest request,
                                      HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int userId = getSessionInt(session, "userId");
        int notificationId = getIntParameter(request, "notificationId");

        if (userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (notificationId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=notifications&error=invalid_notification");
            return;
        }

        boolean success = executeUpdate(
                "UPDATE notifications SET is_read = 1 "
                + "WHERE notification_id = ? AND user_id = ?",
                notificationId,
                userId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=notifications&success=read");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/buyer?action=notifications&error=read_failed");
        }
    }

    private boolean isBuyer(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        String role = null;

        Object roleObj = session.getAttribute("role");

        if (roleObj != null) {
            role = roleObj.toString();
        }

        if (role == null || !"BUYER".equalsIgnoreCase(role.trim())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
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

    private boolean isOrderBelongsToBuyer(int orderId, int buyerId) {

        String sql = "SELECT order_id FROM orders "
                + "WHERE order_id = ? AND buyer_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setInt(2, buyerId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private boolean isOrderDelivered(int orderId) {

        String sql = "SELECT order_status FROM orders "
                + "WHERE order_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String status = rs.getString("order_status");
                    return "DELIVERED".equalsIgnoreCase(status);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private boolean isValidReviewTarget(int orderId,
                                        int buyerId,
                                        int farmerId,
                                        Integer productId) {

        String sql;

        if (productId == null || productId <= 0) {

            sql = "SELECT oi.order_item_id "
                    + "FROM order_items oi "
                    + "JOIN orders o ON oi.order_id = o.order_id "
                    + "WHERE oi.order_id = ? "
                    + "AND o.buyer_id = ? "
                    + "AND o.order_status = 'DELIVERED' "
                    + "AND oi.farmer_id = ? "
                    + "LIMIT 1";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.setInt(3, farmerId);

                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }

        } else {

            sql = "SELECT oi.order_item_id "
                    + "FROM order_items oi "
                    + "JOIN orders o ON oi.order_id = o.order_id "
                    + "WHERE oi.order_id = ? "
                    + "AND o.buyer_id = ? "
                    + "AND o.order_status = 'DELIVERED' "
                    + "AND oi.farmer_id = ? "
                    + "AND oi.product_id = ? "
                    + "LIMIT 1";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.setInt(3, farmerId);
                ps.setInt(4, productId);

                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return false;
    }

    private boolean hasReview(int orderId,
                              int buyerId,
                              int farmerId,
                              Integer productId) {

        String sql;

        if (productId == null || productId <= 0) {

            sql = "SELECT review_id FROM reviews "
                    + "WHERE order_id = ? "
                    + "AND buyer_id = ? "
                    + "AND farmer_id = ? "
                    + "AND product_id IS NULL "
                    + "LIMIT 1";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.setInt(3, farmerId);

                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }

        } else {

            sql = "SELECT review_id FROM reviews "
                    + "WHERE order_id = ? "
                    + "AND buyer_id = ? "
                    + "AND farmer_id = ? "
                    + "AND product_id = ? "
                    + "LIMIT 1";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.setInt(3, farmerId);
                ps.setInt(4, productId);

                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return false;
    }

    private void insertBuyerNotification(Connection con,
                                         int userId,
                                         String title,
                                         String message)
            throws Exception {

        if (con == null || userId <= 0) {
            return;
        }

        String sql = "INSERT INTO notifications "
                + "(user_id, title, message, notification_type, is_read, created_at) "
                + "VALUES (?, ?, ?, ?, 0, NOW())";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, NOTIFICATION_TYPE_ACCOUNT);
            ps.executeUpdate();
        }
    }

    private boolean isValidOrderStatus(String status) {

        if (status == null) {
            return false;
        }

        status = status.trim().toUpperCase();

        return "ALL".equals(status)
                || "PENDING".equals(status)
                || "ACCEPTED".equals(status)
                || "PACKING".equals(status)
                || "READY_FOR_DELIVERY".equals(status)
                || "OUT_FOR_DELIVERY".equals(status)
                || "DELIVERED".equals(status)
                || "CANCELLED".equals(status)
                || "REJECTED".equals(status);
    }

    private Map<String, Object> getSingleRow(String sql, Object... params) {

        List<Map<String, Object>> list = getList(sql, params);

        if (list.isEmpty()) {
            return new HashMap<>();
        }

        return list.get(0);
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

    private int getCount(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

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

    private double getDouble(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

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

            } else if (value instanceof Long) {
                ps.setLong(i + 1, (Long) value);

            } else if (value instanceof Double) {
                ps.setDouble(i + 1, (Double) value);

            } else if (value instanceof Float) {
                ps.setFloat(i + 1, (Float) value);

            } else {
                ps.setString(i + 1, String.valueOf(value));
            }
        }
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

    private Integer getIntegerParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return null;
            }

            int number = Integer.parseInt(value.trim());

            if (number <= 0) {
                return null;
            }

            return number;

        } catch (Exception e) {
            return null;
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

    private String trimOrNull(String value) {

        if (value == null || value.trim().isEmpty()) {
            return null;
        }

        return value.trim();
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String safeText(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "";
        }
        return value.trim();
    }

    private void rollback(Connection con) {
        try {
            if (con != null) {
                con.rollback();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void closeConnection(Connection con) {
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