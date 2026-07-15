package com.agrilink.dao;

import com.agrilink.model.Payment;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

public class PaymentDAO {

    public static final String PAYMENT_PENDING = "PENDING";
    public static final String PAYMENT_PAID = "PAID";
    public static final String PAYMENT_FAILED = "FAILED";
    public static final String PAYMENT_REFUNDED = "REFUNDED";

    public static final String CASH_ON_DELIVERY = "CASH_ON_DELIVERY";
    public static final String BANK_TRANSFER = "BANK_TRANSFER";
    public static final String CARD = "CARD";

    /* =========================
       PAYMENT LISTS
       ========================= */

    public List<Payment> getAllPayments(String keyword,
                                        String paymentMethod,
                                        String paymentStatus) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append(getPaymentSelectSql());
        sql.append("WHERE 1=1 ");

        appendPaymentFilters(sql, params, keyword, paymentMethod, paymentStatus);

        sql.append("ORDER BY p.payment_id DESC");

        return getPaymentList(sql.toString(), params);
    }

    public List<Payment> getBuyerPayments(int buyerId,
                                          String keyword,
                                          String paymentMethod,
                                          String paymentStatus) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append(getPaymentSelectSql());
        sql.append("WHERE o.buyer_id = ? ");

        params.add(buyerId);

        appendPaymentFilters(sql, params, keyword, paymentMethod, paymentStatus);

        sql.append("ORDER BY p.payment_id DESC");

        return getPaymentList(sql.toString(), params);
    }

    public List<Payment> getRecentPayments(int limit) {

        if (limit <= 0) {
            limit = 5;
        }

        String sql = getPaymentSelectSql()
                + "WHERE 1=1 "
                + "ORDER BY p.payment_id DESC "
                + "LIMIT ?";

        List<Object> params = new ArrayList<Object>();
        params.add(limit);

        return getPaymentList(sql, params);
    }

    public Payment getPaymentById(int paymentId) {

        Payment payment = null;

        String sql = getPaymentSelectSql()
                + "WHERE p.payment_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, paymentId);

            rs = ps.executeQuery();

            if (rs.next()) {
                payment = mapPayment(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return payment;
    }

    public Payment getPaymentByOrderId(int orderId) {

        Payment payment = null;

        String sql = getPaymentSelectSql()
                + "WHERE p.order_id = ? "
                + "LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, orderId);

            rs = ps.executeQuery();

            if (rs.next()) {
                payment = mapPayment(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return payment;
    }

    /* =========================
       CREATE PAYMENT
       ========================= */

    public boolean createPayment(int orderId,
                                 String paymentMethod,
                                 double amount,
                                 String paymentStatus) {

        if (orderId <= 0 || isEmpty(paymentMethod) || amount < 0) {
            return false;
        }

        if (isEmpty(paymentStatus)) {
            paymentStatus = PAYMENT_PENDING;
        }

        String sql = "INSERT INTO payments "
                + "(order_id, payment_method, amount, payment_status, created_at) "
                + "VALUES (?, ?, ?, ?, NOW())";

        return executeUpdate(
                sql,
                orderId,
                paymentMethod.trim(),
                amount,
                paymentStatus.trim()
        );
    }

    public boolean createPaymentForOrder(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        String sql = "INSERT INTO payments "
                + "(order_id, payment_method, amount, payment_status, created_at) "
                + "SELECT o.order_id, o.payment_method, o.grand_total, o.payment_status, NOW() "
                + "FROM orders o "
                + "WHERE o.order_id = ? "
                + "AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.order_id = o.order_id)";

        return executeUpdate(sql, orderId);
    }

    public boolean createPendingPaymentForOrder(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        String sql = "INSERT INTO payments "
                + "(order_id, payment_method, amount, payment_status, created_at) "
                + "SELECT o.order_id, o.payment_method, o.grand_total, 'PENDING', NOW() "
                + "FROM orders o "
                + "WHERE o.order_id = ? "
                + "AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.order_id = o.order_id)";

        return executeUpdate(sql, orderId);
    }

    /* =========================
       UPDATE PAYMENT STATUS
       ========================= */

    public boolean updatePaymentStatus(int paymentId, String paymentStatus) {

        if (paymentId <= 0 || isEmpty(paymentStatus)) {
            return false;
        }

        Connection con = null;
        PreparedStatement psPayment = null;
        PreparedStatement psOrder = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String paymentSql = "UPDATE payments "
                    + "SET payment_status = ? "
                    + "WHERE payment_id = ?";

            psPayment = con.prepareStatement(paymentSql);
            psPayment.setString(1, paymentStatus.trim());
            psPayment.setInt(2, paymentId);

            int rows = psPayment.executeUpdate();

            if (rows == 0) {
                con.rollback();
                return false;
            }

            String orderSql = "UPDATE orders o "
                    + "INNER JOIN payments p ON o.order_id = p.order_id "
                    + "SET o.payment_status = ?, o.updated_at = NOW() "
                    + "WHERE p.payment_id = ?";

            psOrder = con.prepareStatement(orderSql);
            psOrder.setString(1, paymentStatus.trim());
            psOrder.setInt(2, paymentId);

            psOrder.executeUpdate();

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            rollback(con);
            return false;

        } finally {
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

    public boolean updatePaymentStatusByOrderId(int orderId, String paymentStatus) {

        if (orderId <= 0 || isEmpty(paymentStatus)) {
            return false;
        }

        Connection con = null;
        PreparedStatement psPayment = null;
        PreparedStatement psOrder = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String paymentSql = "UPDATE payments "
                    + "SET payment_status = ? "
                    + "WHERE order_id = ?";

            psPayment = con.prepareStatement(paymentSql);
            psPayment.setString(1, paymentStatus.trim());
            psPayment.setInt(2, orderId);

            psPayment.executeUpdate();

            String orderSql = "UPDATE orders "
                    + "SET payment_status = ?, updated_at = NOW() "
                    + "WHERE order_id = ?";

            psOrder = con.prepareStatement(orderSql);
            psOrder.setString(1, paymentStatus.trim());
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
            rollback(con);
            return false;

        } finally {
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
        return updatePaymentStatus(paymentId, PAYMENT_PAID);
    }

    public boolean markPaymentPending(int paymentId) {
        return updatePaymentStatus(paymentId, PAYMENT_PENDING);
    }

    public boolean markPaymentFailed(int paymentId) {
        return updatePaymentStatus(paymentId, PAYMENT_FAILED);
    }

    public boolean markPaymentRefunded(int paymentId) {
        return updatePaymentStatus(paymentId, PAYMENT_REFUNDED);
    }

    public boolean markOrderPaymentPaid(int orderId) {
        return updatePaymentStatusByOrderId(orderId, PAYMENT_PAID);
    }

    public boolean markOrderPaymentPending(int orderId) {
        return updatePaymentStatusByOrderId(orderId, PAYMENT_PENDING);
    }

    public boolean markOrderPaymentFailed(int orderId) {
        return updatePaymentStatusByOrderId(orderId, PAYMENT_FAILED);
    }

    public boolean markOrderPaymentRefunded(int orderId) {
        return updatePaymentStatusByOrderId(orderId, PAYMENT_REFUNDED);
    }

    /* =========================
       DELETE PAYMENT
       ========================= */

    public boolean deletePayment(int paymentId) {

        if (paymentId <= 0) {
            return false;
        }

        String sql = "DELETE FROM payments "
                + "WHERE payment_id = ?";

        return executeUpdate(sql, paymentId);
    }

    public boolean deletePaymentByOrderId(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        String sql = "DELETE FROM payments "
                + "WHERE order_id = ?";

        return executeUpdate(sql, orderId);
    }

    /* =========================
       COUNTS
       ========================= */

    public int getTotalPaymentCount() {

        String sql = "SELECT COUNT(*) FROM payments";

        return getIntValue(sql);
    }

    public int getPendingPaymentCount() {

        String sql = "SELECT COUNT(*) "
                + "FROM payments "
                + "WHERE payment_status = 'PENDING'";

        return getIntValue(sql);
    }

    public int getPaidPaymentCount() {

        String sql = "SELECT COUNT(*) "
                + "FROM payments "
                + "WHERE payment_status = 'PAID'";

        return getIntValue(sql);
    }

    public int getFailedPaymentCount() {

        String sql = "SELECT COUNT(*) "
                + "FROM payments "
                + "WHERE payment_status = 'FAILED'";

        return getIntValue(sql);
    }

    public int getRefundedPaymentCount() {

        String sql = "SELECT COUNT(*) "
                + "FROM payments "
                + "WHERE payment_status = 'REFUNDED'";

        return getIntValue(sql);
    }

    public int getBuyerPaymentCount(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM payments p "
                + "INNER JOIN orders o ON p.order_id = o.order_id "
                + "WHERE o.buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    /* =========================
       TOTALS
       ========================= */

    public double getTotalPaymentAmount() {

        String sql = "SELECT IFNULL(SUM(amount), 0) "
                + "FROM payments "
                + "WHERE payment_status = 'PAID'";

        return getDoubleValue(sql);
    }

    public double getPendingPaymentAmount() {

        String sql = "SELECT IFNULL(SUM(amount), 0) "
                + "FROM payments "
                + "WHERE payment_status = 'PENDING'";

        return getDoubleValue(sql);
    }

    public double getTodayPaymentAmount() {

        String sql = "SELECT IFNULL(SUM(amount), 0) "
                + "FROM payments "
                + "WHERE payment_status = 'PAID' "
                + "AND DATE(created_at) = CURDATE()";

        return getDoubleValue(sql);
    }

    public double getMonthlyPaymentAmount() {

        String sql = "SELECT IFNULL(SUM(amount), 0) "
                + "FROM payments "
                + "WHERE payment_status = 'PAID' "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql);
    }

    public double getBuyerTotalPaidAmount(int buyerId) {

        String sql = "SELECT IFNULL(SUM(p.amount), 0) "
                + "FROM payments p "
                + "INNER JOIN orders o ON p.order_id = o.order_id "
                + "WHERE o.buyer_id = ? "
                + "AND p.payment_status = 'PAID'";

        return getDoubleValue(sql, buyerId);
    }

    /* =========================
       PAYMENT VALIDATION
       ========================= */

    public boolean isPaymentExistsForOrder(int orderId) {

        String sql = "SELECT COUNT(*) "
                + "FROM payments "
                + "WHERE order_id = ?";

        return getIntValue(sql, orderId) > 0;
    }

    public boolean isPaymentPaidForOrder(int orderId) {

        String sql = "SELECT COUNT(*) "
                + "FROM payments "
                + "WHERE order_id = ? "
                + "AND payment_status = 'PAID'";

        return getIntValue(sql, orderId) > 0;
    }

    public boolean isValidPaymentMethod(String paymentMethod) {

        if (isEmpty(paymentMethod)) {
            return false;
        }

        return CASH_ON_DELIVERY.equals(paymentMethod)
                || BANK_TRANSFER.equals(paymentMethod)
                || CARD.equals(paymentMethod);
    }

    public boolean isValidPaymentStatus(String paymentStatus) {

        if (isEmpty(paymentStatus)) {
            return false;
        }

        return PAYMENT_PENDING.equals(paymentStatus)
                || PAYMENT_PAID.equals(paymentStatus)
                || PAYMENT_FAILED.equals(paymentStatus)
                || PAYMENT_REFUNDED.equals(paymentStatus);
    }

    /* =========================
       CHART DATA
       ========================= */

    public String getPaymentStatusLabels() {

        String sql = "SELECT payment_status AS label, COUNT(*) AS value "
                + "FROM payments "
                + "GROUP BY payment_status "
                + "ORDER BY payment_status ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getPaymentStatusData() {

        String sql = "SELECT payment_status AS label, COUNT(*) AS value "
                + "FROM payments "
                + "GROUP BY payment_status "
                + "ORDER BY payment_status ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getPaymentMethodLabels() {

        String sql = "SELECT payment_method AS label, COUNT(*) AS value "
                + "FROM payments "
                + "GROUP BY payment_method "
                + "ORDER BY payment_method ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getPaymentMethodData() {

        String sql = "SELECT payment_method AS label, COUNT(*) AS value "
                + "FROM payments "
                + "GROUP BY payment_method "
                + "ORDER BY payment_method ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getMonthlyPaymentLabels() {

        String sql = "SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, "
                + "IFNULL(SUM(amount), 0) AS value "
                + "FROM payments "
                + "WHERE payment_status = 'PAID' "
                + "GROUP BY DATE_FORMAT(created_at, '%Y-%m') "
                + "ORDER BY label ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getMonthlyPaymentData() {

        String sql = "SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, "
                + "IFNULL(SUM(amount), 0) AS value "
                + "FROM payments "
                + "WHERE payment_status = 'PAID' "
                + "GROUP BY DATE_FORMAT(created_at, '%Y-%m') "
                + "ORDER BY label ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    /* =========================
       MAPPING
       ========================= */

    private Payment mapPayment(ResultSet rs) throws SQLException {

        Payment payment = new Payment();

        payment.setPaymentId(rs.getInt("payment_id"));
        payment.setOrderId(rs.getInt("order_id"));
        payment.setOrderNo(rs.getString("order_no"));

        payment.setBuyerId(rs.getInt("buyer_id"));
        payment.setBuyerName(rs.getString("buyer_name"));
        payment.setBuyerEmail(rs.getString("buyer_email"));

        payment.setPaymentMethod(rs.getString("payment_method"));
        payment.setPaymentStatus(rs.getString("payment_status"));
        payment.setTransactionId(rs.getString("transaction_id"));

        payment.setAmount(rs.getDouble("amount"));

        payment.setPaidAt(rs.getString("paid_at"));
        payment.setCreatedAt(rs.getString("created_at"));
        payment.setUpdatedAt(rs.getString("updated_at"));

        return payment;
    }

    /* =========================
       SQL HELPERS
       ========================= */

    private String getPaymentSelectSql() {

        String sql = "SELECT "
                + "p.payment_id, p.order_id, o.order_no, o.buyer_id, "
                + "u.full_name AS buyer_name, u.email AS buyer_email, "
                + "p.payment_method, p.payment_status, "
                + "'' AS transaction_id, "
                + "p.amount, "
                + "'' AS paid_at, "
                + "p.created_at, "
                + "'' AS updated_at "
                + "FROM payments p "
                + "INNER JOIN orders o ON p.order_id = o.order_id "
                + "INNER JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "INNER JOIN users u ON b.user_id = u.user_id ";

        return sql;
    }

    private void appendPaymentFilters(StringBuilder sql,
                                      List<Object> params,
                                      String keyword,
                                      String paymentMethod,
                                      String paymentStatus) {

        if (!isEmpty(keyword)) {
            sql.append("AND (o.order_no LIKE ? ");
            sql.append("OR u.full_name LIKE ? ");
            sql.append("OR u.email LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(paymentMethod)) {
            sql.append("AND p.payment_method = ? ");
            params.add(paymentMethod.trim());
        }

        if (!isEmpty(paymentStatus)) {
            sql.append("AND p.payment_status = ? ");
            params.add(paymentStatus.trim());
        }
    }

    /* =========================
       COMMON DB HELPERS
       ========================= */

    private List<Payment> getPaymentList(String sql, List<Object> params) {

        List<Payment> list = new ArrayList<Payment>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapPayment(rs));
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