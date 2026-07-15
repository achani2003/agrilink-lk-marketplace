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

@WebServlet(name = "PaymentServlet", urlPatterns = {"/payment", "/PaymentServlet"})
public class PaymentServlet extends HttpServlet {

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
                listPayments(request, response);
                break;

            case "myPayments":
                listBuyerPayments(request, response);
                break;

            case "view":
            case "details":
                viewPayment(request, response);
                break;

            case "form":
            case "pay":
                showPaymentForm(request, response);
                break;

            case "markPaid":
                updatePaymentStatus(request, response, "PAID");
                break;

            case "markFailed":
                updatePaymentStatus(request, response, "FAILED");
                break;

            case "refund":
                updatePaymentStatus(request, response, "REFUNDED");
                break;

            case "pending":
                updatePaymentStatus(request, response, "PENDING");
                break;

            default:
                listPayments(request, response);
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
            action = "save";
        }

        switch (action) {

            case "save":
            case "pay":
                savePayment(request, response);
                break;

            case "updateStatus":
                String status = request.getParameter("paymentStatus");

                if (isEmpty(status)) {
                    response.sendRedirect(request.getContextPath()
                            + "/payment?action=list&error=invalid_status");
                    return;
                }

                updatePaymentStatus(request, response, status.trim().toUpperCase());
                break;

            case "markPaid":
                updatePaymentStatus(request, response, "PAID");
                break;

            case "markFailed":
                updatePaymentStatus(request, response, "FAILED");
                break;

            case "refund":
                updatePaymentStatus(request, response, "REFUNDED");
                break;

            case "pending":
                updatePaymentStatus(request, response, "PENDING");
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/payment?action=list");
                break;
        }
    }

    private void listPayments(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);

        if ("BUYER".equals(role)) {
            listBuyerPayments(request, response);
            return;
        }

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"DELIVERY_OFFICER".equals(role)) {

            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String status = request.getParameter("status");

        String sql;

        if (isEmpty(status) || "ALL".equalsIgnoreCase(status)) {

            sql = "SELECT p.payment_id AS paymentId, "
                    + "p.order_id AS orderId, "
                    + "p.payment_method AS paymentMethod, "
                    + "p.amount, "
                    + "p.transaction_reference AS transactionReference, "
                    + "p.payment_status AS paymentStatus, "
                    + "p.paid_at AS paidAt, "
                    + "p.created_at AS createdAt, "
                    + "o.order_no AS orderNo, "
                    + "o.order_status AS orderStatus, "
                    + "o.grand_total AS grandTotal, "
                    + "u.full_name AS buyerName, "
                    + "u.email AS buyerEmail, "
                    + "u.phone AS buyerPhone "
                    + "FROM payments p "
                    + "JOIN orders o ON p.order_id = o.order_id "
                    + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                    + "JOIN users u ON b.user_id = u.user_id "
                    + "ORDER BY p.created_at DESC";

            request.setAttribute("paymentList", getList(sql));

        } else {

            status = normalizePaymentStatus(status);

            sql = "SELECT p.payment_id AS paymentId, "
                    + "p.order_id AS orderId, "
                    + "p.payment_method AS paymentMethod, "
                    + "p.amount, "
                    + "p.transaction_reference AS transactionReference, "
                    + "p.payment_status AS paymentStatus, "
                    + "p.paid_at AS paidAt, "
                    + "p.created_at AS createdAt, "
                    + "o.order_no AS orderNo, "
                    + "o.order_status AS orderStatus, "
                    + "o.grand_total AS grandTotal, "
                    + "u.full_name AS buyerName, "
                    + "u.email AS buyerEmail, "
                    + "u.phone AS buyerPhone "
                    + "FROM payments p "
                    + "JOIN orders o ON p.order_id = o.order_id "
                    + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                    + "JOIN users u ON b.user_id = u.user_id "
                    + "WHERE p.payment_status = ? "
                    + "ORDER BY p.created_at DESC";

            request.setAttribute("paymentList", getList(sql, status));
            request.setAttribute("selectedStatus", status);
        }

        request.getRequestDispatcher("/payment/list.jsp").forward(request, response);
    }

    private void listBuyerPayments(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        int buyerId = getSessionInt(session, "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT p.payment_id AS paymentId, "
                + "p.order_id AS orderId, "
                + "p.payment_method AS paymentMethod, "
                + "p.amount, "
                + "p.transaction_reference AS transactionReference, "
                + "p.payment_status AS paymentStatus, "
                + "p.paid_at AS paidAt, "
                + "p.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "o.order_status AS orderStatus, "
                + "o.grand_total AS grandTotal "
                + "FROM payments p "
                + "JOIN orders o ON p.order_id = o.order_id "
                + "WHERE o.buyer_id = ? "
                + "ORDER BY p.created_at DESC";

        request.setAttribute("paymentList", getList(sql, buyerId));
        request.getRequestDispatcher("/payment/list.jsp").forward(request, response);
    }

    private void viewPayment(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        int paymentId = getIntParameter(request, "paymentId");
        int orderId = getIntParameter(request, "orderId");

        Map<String, Object> payment;

        if (paymentId > 0) {
            payment = getPaymentById(paymentId);
        } else if (orderId > 0) {
            payment = getPaymentByOrderId(orderId);
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/payment?action=list&error=invalid_payment");
            return;
        }

        if (payment.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/payment?action=list&error=payment_not_found");
            return;
        }

        int foundOrderId = getMapInt(payment, "orderId");

        if (!canAccessOrder(request, foundOrderId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String orderSql = "SELECT o.order_id AS orderId, "
                + "o.order_no AS orderNo, "
                + "o.buyer_id AS buyerId, "
                + "o.total_amount AS totalAmount, "
                + "o.delivery_fee AS deliveryFee, "
                + "o.discount, "
                + "o.grand_total AS grandTotal, "
                + "o.payment_method AS paymentMethod, "
                + "o.payment_status AS paymentStatus, "
                + "o.order_status AS orderStatus, "
                + "o.delivery_address AS deliveryAddress, "
                + "o.district, "
                + "o.city, "
                + "o.notes, "
                + "o.created_at AS createdAt, "
                + "u.full_name AS buyerName, "
                + "u.email AS buyerEmail, "
                + "u.phone AS buyerPhone "
                + "FROM orders o "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE o.order_id = ? "
                + "LIMIT 1";

        request.setAttribute("payment", payment);
        request.setAttribute("order", getSingleRow(orderSql, foundOrderId));

        request.getRequestDispatcher("/payment/details.jsp").forward(request, response);
    }

    private void showPaymentForm(HttpServletRequest request,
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
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String orderSql = "SELECT o.order_id AS orderId, "
                + "o.order_no AS orderNo, "
                + "o.buyer_id AS buyerId, "
                + "o.total_amount AS totalAmount, "
                + "o.delivery_fee AS deliveryFee, "
                + "o.discount, "
                + "o.grand_total AS grandTotal, "
                + "o.payment_method AS paymentMethod, "
                + "o.payment_status AS paymentStatus, "
                + "o.order_status AS orderStatus, "
                + "o.delivery_address AS deliveryAddress, "
                + "o.district, "
                + "o.city, "
                + "o.created_at AS createdAt "
                + "FROM orders o "
                + "WHERE o.order_id = ? "
                + "LIMIT 1";

        Map<String, Object> order = getSingleRow(orderSql, orderId);

        if (order.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=order_not_found");
            return;
        }

        request.setAttribute("order", order);
        request.setAttribute("payment", getPaymentByOrderId(orderId));

        request.getRequestDispatcher("/payment/form.jsp").forward(request, response);
    }

    private void savePayment(HttpServletRequest request,
                             HttpServletResponse response)
            throws IOException {

        int orderId = getIntParameter(request, "orderId");

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=invalid_order");
            return;
        }

        if (!canAccessOrder(request, orderId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String paymentMethod = request.getParameter("paymentMethod");
        String transactionReference = request.getParameter("transactionReference");
        String paymentStatus = request.getParameter("paymentStatus");

        paymentMethod = normalizePaymentMethod(paymentMethod);

        double amount = getDoubleParameter(request, "amount");

        if (amount <= 0) {
            amount = getOrderGrandTotal(orderId);
        }

        if (amount <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/payment?action=form&orderId=" + orderId
                    + "&error=invalid_amount");
            return;
        }

        if (isEmpty(paymentStatus)) {
            if ("CASH_ON_DELIVERY".equals(paymentMethod)) {
                paymentStatus = "PENDING";
            } else {
                paymentStatus = "PAID";
            }
        }

        paymentStatus = normalizePaymentStatus(paymentStatus);

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            if (paymentExistsByOrderId(con, orderId)) {

                String updateSql = "UPDATE payments SET "
                        + "payment_method = ?, "
                        + "amount = ?, "
                        + "transaction_reference = ?, "
                        + "payment_status = ?, "
                        + "paid_at = CASE WHEN ? = 'PAID' THEN NOW() ELSE paid_at END "
                        + "WHERE order_id = ?";

                try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                    ps.setString(1, paymentMethod);
                    ps.setDouble(2, amount);
                    ps.setString(3, trimOrNull(transactionReference));
                    ps.setString(4, paymentStatus);
                    ps.setString(5, paymentStatus);
                    ps.setInt(6, orderId);
                    ps.executeUpdate();
                }

            } else {

                String insertSql = "INSERT INTO payments "
                        + "(order_id, payment_method, amount, transaction_reference, "
                        + "payment_status, paid_at) "
                        + "VALUES (?, ?, ?, ?, ?, CASE WHEN ? = 'PAID' THEN NOW() ELSE NULL END)";

                try (PreparedStatement ps = con.prepareStatement(insertSql)) {
                    ps.setInt(1, orderId);
                    ps.setString(2, paymentMethod);
                    ps.setDouble(3, amount);
                    ps.setString(4, trimOrNull(transactionReference));
                    ps.setString(5, paymentStatus);
                    ps.setString(6, paymentStatus);
                    ps.executeUpdate();
                }
            }

            updateOrderPayment(con, orderId, paymentMethod, paymentStatus);

            int buyerUserId = getBuyerUserIdByOrderId(con, orderId);

            if (buyerUserId > 0) {
                insertNotification(
                        con,
                        buyerUserId,
                        "Payment Updated",
                        "Your payment status has been updated to " + paymentStatus + ".",
                        "PAYMENT"
                );
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/payment?action=view&orderId=" + orderId
                    + "&success=saved");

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
                    + "/payment?action=form&orderId=" + orderId
                    + "&error=save_failed");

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

    private void updatePaymentStatus(HttpServletRequest request,
                                     HttpServletResponse response,
                                     String status)
            throws IOException {

        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"DELIVERY_OFFICER".equals(role)) {

            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        int paymentId = getIntParameter(request, "paymentId");
        int orderId = getIntParameter(request, "orderId");

        if (paymentId <= 0 && orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/payment?action=list&error=invalid_payment");
            return;
        }

        status = normalizePaymentStatus(status);

        Map<String, Object> payment;

        if (paymentId > 0) {
            payment = getPaymentById(paymentId);
        } else {
            payment = getPaymentByOrderId(orderId);
        }

        if (payment.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/payment?action=list&error=payment_not_found");
            return;
        }

        int foundOrderId = getMapInt(payment, "orderId");

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "UPDATE payments SET "
                    + "payment_status = ?, "
                    + "paid_at = CASE WHEN ? = 'PAID' THEN NOW() ELSE paid_at END "
                    + "WHERE order_id = ?";

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, status);
                ps.setString(2, status);
                ps.setInt(3, foundOrderId);
                ps.executeUpdate();
            }

            String paymentMethod = getMapString(payment, "paymentMethod");

            updateOrderPayment(con, foundOrderId, paymentMethod, status);

            int buyerUserId = getBuyerUserIdByOrderId(con, foundOrderId);

            if (buyerUserId > 0) {
                insertNotification(
                        con,
                        buyerUserId,
                        "Payment Status Changed",
                        "Your payment status has been changed to " + status + ".",
                        "PAYMENT"
                );
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/payment?action=view&orderId=" + foundOrderId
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
                    + "/payment?action=view&orderId=" + foundOrderId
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

    private Map<String, Object> getPaymentById(int paymentId) {

        String sql = "SELECT p.payment_id AS paymentId, "
                + "p.order_id AS orderId, "
                + "p.payment_method AS paymentMethod, "
                + "p.amount, "
                + "p.transaction_reference AS transactionReference, "
                + "p.payment_status AS paymentStatus, "
                + "p.paid_at AS paidAt, "
                + "p.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "o.grand_total AS grandTotal, "
                + "o.order_status AS orderStatus "
                + "FROM payments p "
                + "JOIN orders o ON p.order_id = o.order_id "
                + "WHERE p.payment_id = ? "
                + "LIMIT 1";

        return getSingleRow(sql, paymentId);
    }

    private Map<String, Object> getPaymentByOrderId(int orderId) {

        String sql = "SELECT p.payment_id AS paymentId, "
                + "p.order_id AS orderId, "
                + "p.payment_method AS paymentMethod, "
                + "p.amount, "
                + "p.transaction_reference AS transactionReference, "
                + "p.payment_status AS paymentStatus, "
                + "p.paid_at AS paidAt, "
                + "p.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "o.grand_total AS grandTotal, "
                + "o.order_status AS orderStatus "
                + "FROM payments p "
                + "JOIN orders o ON p.order_id = o.order_id "
                + "WHERE p.order_id = ? "
                + "LIMIT 1";

        return getSingleRow(sql, orderId);
    }

    private boolean paymentExistsByOrderId(Connection con, int orderId)
            throws Exception {

        String sql = "SELECT payment_id FROM payments "
                + "WHERE order_id = ? "
                + "LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private double getOrderGrandTotal(int orderId) {

        String sql = "SELECT grand_total FROM orders "
                + "WHERE order_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("grand_total");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private void updateOrderPayment(Connection con,
                                    int orderId,
                                    String paymentMethod,
                                    String paymentStatus)
            throws Exception {

        String sql = "UPDATE orders SET "
                + "payment_method = ?, "
                + "payment_status = ? "
                + "WHERE order_id = ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, normalizePaymentMethod(paymentMethod));
            ps.setString(2, normalizePaymentStatus(paymentStatus));
            ps.setInt(3, orderId);
            ps.executeUpdate();
        }
    }

    private int getBuyerUserIdByOrderId(Connection con, int orderId)
            throws Exception {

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
        }

        return 0;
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

    private boolean canAccessOrder(HttpServletRequest request, int orderId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        HttpSession session = request.getSession(false);

        if ("BUYER".equals(role)) {

            int buyerId = getSessionInt(session, "buyerId");

            return exists(
                    "SELECT order_id FROM orders "
                    + "WHERE order_id = ? AND buyer_id = ? "
                    + "LIMIT 1",
                    orderId,
                    buyerId
            );
        }

        if ("FARMER".equals(role)) {

            int farmerId = getSessionInt(session, "farmerId");

            return exists(
                    "SELECT order_item_id FROM order_items "
                    + "WHERE order_id = ? AND farmer_id = ? "
                    + "LIMIT 1",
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

    private String normalizePaymentStatus(String paymentStatus) {

        if (isEmpty(paymentStatus)) {
            return "PENDING";
        }

        paymentStatus = paymentStatus.trim().toUpperCase();

        if (paymentStatus.equals("PENDING")
                || paymentStatus.equals("PAID")
                || paymentStatus.equals("FAILED")
                || paymentStatus.equals("REFUNDED")) {

            return paymentStatus;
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