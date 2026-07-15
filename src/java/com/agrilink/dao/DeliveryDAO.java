package com.agrilink.dao;

import com.agrilink.model.Delivery;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

public class DeliveryDAO {

    /* =========================
       DELIVERY OFFICER BASIC
       ========================= */

    public int getDeliveryOfficerIdByUserId(int userId) {

        int deliveryOfficerId = 0;

        String sql = "SELECT delivery_officer_id "
                + "FROM delivery_officers "
                + "WHERE user_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            rs = ps.executeQuery();

            if (rs.next()) {
                deliveryOfficerId = rs.getInt("delivery_officer_id");
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return deliveryOfficerId;
    }

    /* =========================
       DELIVERY LISTS
       ========================= */

    public List<Delivery> getAllDeliveries(String keyword, String status) {

        List<Delivery> list = new ArrayList<Delivery>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append(getDeliverySelectSql());
        sql.append("WHERE 1=1 ");

        appendSearchFilter(sql, params, keyword);
        appendStatusFilter(sql, params, status);

        sql.append("ORDER BY d.delivery_id DESC");

        return getDeliveryList(sql.toString(), params);
    }

    public List<Delivery> getAssignedDeliveries(int deliveryOfficerId,
                                                String keyword,
                                                String status) {

        List<Object> params = new ArrayList<Object>();

        StringBuilder sql = new StringBuilder();

        sql.append(getDeliverySelectSql());
        sql.append("WHERE d.delivery_officer_id = ? ");

        params.add(deliveryOfficerId);

        appendSearchFilter(sql, params, keyword);
        appendStatusFilter(sql, params, status);

        sql.append("ORDER BY d.delivery_id DESC");

        return getDeliveryList(sql.toString(), params);
    }

    public Delivery getDeliveryById(int deliveryId) {

        Delivery delivery = null;

        String sql = getDeliverySelectSql()
                + "WHERE d.delivery_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryId);

            rs = ps.executeQuery();

            if (rs.next()) {
                delivery = mapDelivery(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return delivery;
    }

    public Delivery getDeliveryByOrderId(int orderId) {

        Delivery delivery = null;

        String sql = getDeliverySelectSql()
                + "WHERE d.order_id = ? "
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
                delivery = mapDelivery(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return delivery;
    }

    /* =========================
       DELIVERY OFFICER DASHBOARD COUNTS
       ========================= */

    public int getTotalDeliveries(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ?";

        return getIntValue(sql, deliveryOfficerId);
    }

    public int getAssignedCount(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = 'ASSIGNED'";

        return getIntValue(sql, deliveryOfficerId);
    }

    public int getPickedUpCount(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = 'PICKED_UP'";

        return getIntValue(sql, deliveryOfficerId);
    }

    public int getOutForDeliveryCount(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = 'OUT_FOR_DELIVERY'";

        return getIntValue(sql, deliveryOfficerId);
    }

    public int getDeliveredCount(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = 'DELIVERED'";

        return getIntValue(sql, deliveryOfficerId);
    }

    public int getFailedCount(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = 'FAILED'";

        return getIntValue(sql, deliveryOfficerId);
    }

    public int getTodayDeliveredCount(int deliveryOfficerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = 'DELIVERED' "
                + "AND DATE(delivered_at) = CURDATE()";

        return getIntValue(sql, deliveryOfficerId);
    }

    public List<Delivery> getRecentDeliveries(int deliveryOfficerId) {

        String sql = getDeliverySelectSql()
                + "WHERE d.delivery_officer_id = ? "
                + "ORDER BY d.delivery_id DESC "
                + "LIMIT 5";

        List<Object> params = new ArrayList<Object>();
        params.add(deliveryOfficerId);

        return getDeliveryList(sql, params);
    }

    /* =========================
       DELIVERY STATUS ACTIONS
       ========================= */

    public boolean markPickedUp(int deliveryOfficerId, int deliveryId) {

        if (deliveryOfficerId <= 0 || deliveryId <= 0) {
            return false;
        }

        String sql = "UPDATE deliveries "
                + "SET delivery_status = 'PICKED_UP' "
                + "WHERE delivery_id = ? "
                + "AND delivery_officer_id = ? "
                + "AND delivery_status = 'ASSIGNED'";

        return executeUpdate(sql, deliveryId, deliveryOfficerId);
    }

    public boolean markOutForDelivery(int deliveryOfficerId, int deliveryId) {

        if (deliveryOfficerId <= 0 || deliveryId <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement ps1 = null;
        PreparedStatement ps2 = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql1 = "UPDATE deliveries "
                    + "SET delivery_status = 'OUT_FOR_DELIVERY' "
                    + "WHERE delivery_id = ? "
                    + "AND delivery_officer_id = ? "
                    + "AND delivery_status IN ('ASSIGNED', 'PICKED_UP')";

            ps1 = con.prepareStatement(sql1);
            ps1.setInt(1, deliveryId);
            ps1.setInt(2, deliveryOfficerId);

            int rows1 = ps1.executeUpdate();

            if (rows1 == 0) {
                con.rollback();
                return false;
            }

            String sql2 = "UPDATE orders o "
                    + "INNER JOIN deliveries d ON o.order_id = d.order_id "
                    + "SET o.order_status = 'OUT_FOR_DELIVERY', "
                    + "o.updated_at = NOW() "
                    + "WHERE d.delivery_id = ? "
                    + "AND d.delivery_officer_id = ?";

            ps2 = con.prepareStatement(sql2);
            ps2.setInt(1, deliveryId);
            ps2.setInt(2, deliveryOfficerId);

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

    public boolean markDelivered(int deliveryOfficerId, int deliveryId) {

        if (deliveryOfficerId <= 0 || deliveryId <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement ps1 = null;
        PreparedStatement ps2 = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql1 = "UPDATE deliveries "
                    + "SET delivery_status = 'DELIVERED', "
                    + "delivered_at = NOW() "
                    + "WHERE delivery_id = ? "
                    + "AND delivery_officer_id = ? "
                    + "AND delivery_status IN ('OUT_FOR_DELIVERY', 'PICKED_UP', 'ASSIGNED')";

            ps1 = con.prepareStatement(sql1);
            ps1.setInt(1, deliveryId);
            ps1.setInt(2, deliveryOfficerId);

            int rows1 = ps1.executeUpdate();

            if (rows1 == 0) {
                con.rollback();
                return false;
            }

            String sql2 = "UPDATE orders o "
                    + "INNER JOIN deliveries d ON o.order_id = d.order_id "
                    + "SET o.order_status = 'DELIVERED', "
                    + "o.payment_status = 'PAID', "
                    + "o.updated_at = NOW() "
                    + "WHERE d.delivery_id = ? "
                    + "AND d.delivery_officer_id = ?";

            ps2 = con.prepareStatement(sql2);
            ps2.setInt(1, deliveryId);
            ps2.setInt(2, deliveryOfficerId);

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

    public boolean markDeliveryFailed(int deliveryOfficerId, int deliveryId) {

        if (deliveryOfficerId <= 0 || deliveryId <= 0) {
            return false;
        }

        Connection con = null;
        PreparedStatement ps1 = null;
        PreparedStatement ps2 = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql1 = "UPDATE deliveries "
                    + "SET delivery_status = 'FAILED' "
                    + "WHERE delivery_id = ? "
                    + "AND delivery_officer_id = ? "
                    + "AND delivery_status <> 'DELIVERED'";

            ps1 = con.prepareStatement(sql1);
            ps1.setInt(1, deliveryId);
            ps1.setInt(2, deliveryOfficerId);

            int rows1 = ps1.executeUpdate();

            if (rows1 == 0) {
                con.rollback();
                return false;
            }

            String sql2 = "UPDATE orders o "
                    + "INNER JOIN deliveries d ON o.order_id = d.order_id "
                    + "SET o.order_status = 'CANCELLED', "
                    + "o.updated_at = NOW() "
                    + "WHERE d.delivery_id = ? "
                    + "AND d.delivery_officer_id = ?";

            ps2 = con.prepareStatement(sql2);
            ps2.setInt(1, deliveryId);
            ps2.setInt(2, deliveryOfficerId);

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

    public boolean updateDeliveryNote(int deliveryOfficerId,
                                      int deliveryId,
                                      String deliveryNote) {

        if (deliveryOfficerId <= 0 || deliveryId <= 0) {
            return false;
        }

        String sql = "UPDATE deliveries "
                + "SET delivery_note = ? "
                + "WHERE delivery_id = ? "
                + "AND delivery_officer_id = ?";

        return executeUpdate(sql, clean(deliveryNote), deliveryId, deliveryOfficerId);
    }

    /* =========================
       ADMIN / SYSTEM ASSIGNMENT
       ========================= */

    public boolean assignDeliveryOfficer(int deliveryId, int deliveryOfficerId) {

        if (deliveryId <= 0 || deliveryOfficerId <= 0) {
            return false;
        }

        String sql = "UPDATE deliveries "
                + "SET delivery_officer_id = ?, "
                + "delivery_status = 'ASSIGNED', "
                + "assigned_at = NOW() "
                + "WHERE delivery_id = ?";

        return executeUpdate(sql, deliveryOfficerId, deliveryId);
    }

    public boolean autoAssignDeliveryOfficer(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        String sql = "UPDATE deliveries d "
                + "SET d.delivery_officer_id = ("
                + "    SELECT dof.delivery_officer_id "
                + "    FROM delivery_officers dof "
                + "    INNER JOIN users u ON dof.user_id = u.user_id "
                + "    WHERE u.status = 'ACTIVE' "
                + "    ORDER BY dof.delivery_officer_id ASC "
                + "    LIMIT 1"
                + "), "
                + "d.delivery_status = 'ASSIGNED', "
                + "d.assigned_at = NOW() "
                + "WHERE d.delivery_id = ?";

        return executeUpdate(sql, deliveryId);
    }

    public boolean createDeliveryForOrder(int orderId,
                                          String pickupAddress,
                                          String deliveryAddress,
                                          String deliveryNote) {

        if (orderId <= 0) {
            return false;
        }

        String sql = "INSERT INTO deliveries "
                + "(order_id, delivery_status, pickup_address, delivery_address, delivery_note, created_at) "
                + "VALUES (?, 'NOT_ASSIGNED', ?, ?, ?, NOW())";

        return executeUpdate(
                sql,
                orderId,
                clean(pickupAddress),
                clean(deliveryAddress),
                clean(deliveryNote)
        );
    }

    public boolean isDeliveryBelongsToOfficer(int deliveryOfficerId, int deliveryId) {

        String sql = "SELECT COUNT(*) "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_id = ?";

        return getIntValue(sql, deliveryOfficerId, deliveryId) > 0;
    }

    /* =========================
       MAPPING
       ========================= */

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

    /* =========================
       SQL HELPERS
       ========================= */

    private String getDeliverySelectSql() {

        String sql = "SELECT "
                + "d.delivery_id, d.order_id, d.delivery_officer_id, "
                + "d.delivery_status, d.pickup_address, d.delivery_address, d.delivery_note, "
                + "d.assigned_at, d.delivered_at, d.created_at, "
                + "o.order_no, o.order_status, o.grand_total, "
                + "bu.full_name AS buyer_name, bu.email AS buyer_email, bu.phone AS buyer_phone, "
                + "du.full_name AS delivery_officer_name, du.phone AS delivery_officer_phone, "
                + "'-' AS vehicle_no "
                + "FROM deliveries d "
                + "INNER JOIN orders o ON d.order_id = o.order_id "
                + "INNER JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "INNER JOIN users bu ON b.user_id = bu.user_id "
                + "LEFT JOIN delivery_officers dof ON d.delivery_officer_id = dof.delivery_officer_id "
                + "LEFT JOIN users du ON dof.user_id = du.user_id ";

        return sql;
    }

    private void appendSearchFilter(StringBuilder sql,
                                    List<Object> params,
                                    String keyword) {

        if (!isEmpty(keyword)) {
            sql.append("AND (o.order_no LIKE ? ");
            sql.append("OR bu.full_name LIKE ? ");
            sql.append("OR bu.email LIKE ? ");
            sql.append("OR bu.phone LIKE ? ");
            sql.append("OR du.full_name LIKE ? ");
            sql.append("OR d.delivery_address LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }
    }

    private void appendStatusFilter(StringBuilder sql,
                                    List<Object> params,
                                    String status) {

        if (!isEmpty(status)) {
            sql.append("AND d.delivery_status = ? ");
            params.add(status.trim());
        }
    }

    /* =========================
       COMMON DB HELPERS
       ========================= */

    private List<Delivery> getDeliveryList(String sql, List<Object> params) {

        List<Delivery> list = new ArrayList<Delivery>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapDelivery(rs));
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

    private String clean(String value) {

        if (value == null) {
            return "";
        }

        return value.trim();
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