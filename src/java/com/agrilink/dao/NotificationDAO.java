package com.agrilink.dao;

import com.agrilink.model.Notification;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

public class NotificationDAO {

    /* =========================
       ADMIN / ALL NOTIFICATIONS
       ========================= */

    public List<Notification> getNotifications(String keyword,
                                               String type,
                                               String readStatus) {

        List<Object> params = new ArrayList<Object>();

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT ");
        sql.append("n.notification_id, n.user_id, n.notification_type, ");
        sql.append("n.title, n.message, n.is_read, n.created_at, ");
        sql.append("u.full_name AS user_full_name, ");
        sql.append("u.email AS user_email, ");
        sql.append("r.role_name ");
        sql.append("FROM notifications n ");
        sql.append("LEFT JOIN users u ON n.user_id = u.user_id ");
        sql.append("LEFT JOIN roles r ON u.role_id = r.role_id ");
        sql.append("WHERE 1=1 ");

        appendCommonFilters(sql, params, keyword, type, readStatus);

        sql.append("ORDER BY n.notification_id DESC");

        return getNotificationList(sql.toString(), params);
    }

    public Notification getNotificationById(int notificationId) {

        Notification notification = null;

        String sql = "SELECT "
                + "n.notification_id, n.user_id, n.notification_type, "
                + "n.title, n.message, n.is_read, n.created_at, "
                + "u.full_name AS user_full_name, "
                + "u.email AS user_email, "
                + "r.role_name "
                + "FROM notifications n "
                + "LEFT JOIN users u ON n.user_id = u.user_id "
                + "LEFT JOIN roles r ON u.role_id = r.role_id "
                + "WHERE n.notification_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, notificationId);

            rs = ps.executeQuery();

            if (rs.next()) {
                notification = mapNotification(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return notification;
    }

    public List<Notification> getRecentNotifications(int limit) {

        if (limit <= 0) {
            limit = 5;
        }

        List<Object> params = new ArrayList<Object>();

        String sql = "SELECT "
                + "n.notification_id, n.user_id, n.notification_type, "
                + "n.title, n.message, n.is_read, n.created_at, "
                + "u.full_name AS user_full_name, "
                + "u.email AS user_email, "
                + "r.role_name "
                + "FROM notifications n "
                + "LEFT JOIN users u ON n.user_id = u.user_id "
                + "LEFT JOIN roles r ON u.role_id = r.role_id "
                + "ORDER BY n.notification_id DESC "
                + "LIMIT ?";

        params.add(limit);

        return getNotificationList(sql, params);
    }

    /* =========================
       USER NOTIFICATIONS
       ========================= */

    public List<Notification> getUserNotifications(int userId,
                                                   String keyword,
                                                   String type,
                                                   String readStatus) {

        List<Object> params = new ArrayList<Object>();

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT ");
        sql.append("n.notification_id, n.user_id, n.notification_type, ");
        sql.append("n.title, n.message, n.is_read, n.created_at, ");
        sql.append("u.full_name AS user_full_name, ");
        sql.append("u.email AS user_email, ");
        sql.append("r.role_name ");
        sql.append("FROM notifications n ");
        sql.append("LEFT JOIN users u ON n.user_id = u.user_id ");
        sql.append("LEFT JOIN roles r ON u.role_id = r.role_id ");
        sql.append("WHERE n.user_id = ? ");

        params.add(userId);

        appendCommonFilters(sql, params, keyword, type, readStatus);

        sql.append("ORDER BY n.notification_id DESC");

        return getNotificationList(sql.toString(), params);
    }

    public List<Notification> getUnreadUserNotifications(int userId) {

        return getUserNotifications(userId, null, null, "0");
    }

    public List<Notification> getRecentUserNotifications(int userId, int limit) {

        if (limit <= 0) {
            limit = 5;
        }

        List<Object> params = new ArrayList<Object>();

        String sql = "SELECT "
                + "n.notification_id, n.user_id, n.notification_type, "
                + "n.title, n.message, n.is_read, n.created_at, "
                + "u.full_name AS user_full_name, "
                + "u.email AS user_email, "
                + "r.role_name "
                + "FROM notifications n "
                + "LEFT JOIN users u ON n.user_id = u.user_id "
                + "LEFT JOIN roles r ON u.role_id = r.role_id "
                + "WHERE n.user_id = ? "
                + "ORDER BY n.notification_id DESC "
                + "LIMIT ?";

        params.add(userId);
        params.add(limit);

        return getNotificationList(sql, params);
    }

    /* =========================
       COUNTS
       ========================= */

    public int getTotalNotificationCount() {

        String sql = "SELECT COUNT(*) FROM notifications";

        return getIntValue(sql);
    }

    public int getUnreadNotificationCount() {

        String sql = "SELECT COUNT(*) FROM notifications WHERE is_read = 0";

        return getIntValue(sql);
    }

    public int getReadNotificationCount() {

        String sql = "SELECT COUNT(*) FROM notifications WHERE is_read = 1";

        return getIntValue(sql);
    }

    public int getUserNotificationCount(int userId) {

        String sql = "SELECT COUNT(*) "
                + "FROM notifications "
                + "WHERE user_id = ?";

        return getIntValue(sql, userId);
    }

    public int getUserUnreadNotificationCount(int userId) {

        String sql = "SELECT COUNT(*) "
                + "FROM notifications "
                + "WHERE user_id = ? "
                + "AND is_read = 0";

        return getIntValue(sql, userId);
    }

    public int getNotificationCountByType(String type) {

        if (isEmpty(type)) {
            return 0;
        }

        String sql = "SELECT COUNT(*) "
                + "FROM notifications "
                + "WHERE notification_type = ?";

        return getIntValue(sql, type.trim());
    }

    /* =========================
       CREATE NOTIFICATIONS
       ========================= */

    public boolean addNotification(int userId,
                                   String type,
                                   String title,
                                   String message) {

        if (userId <= 0 || isEmpty(type) || isEmpty(title) || isEmpty(message)) {
            return false;
        }

        String sql = "INSERT INTO notifications "
                + "(user_id, notification_type, title, message, is_read, created_at) "
                + "VALUES (?, ?, ?, ?, 0, NOW())";

        return executeUpdate(
                sql,
                userId,
                type.trim(),
                title.trim(),
                message.trim()
        );
    }

    public boolean createOrderNotification(int userId,
                                           String orderNo,
                                           String orderStatus) {

        if (userId <= 0 || isEmpty(orderNo) || isEmpty(orderStatus)) {
            return false;
        }

        String title = "Order Update";
        String message = "Your order " + orderNo + " status is now " + orderStatus + ".";

        return addNotification(userId, "ORDER", title, message);
    }

    public boolean createPaymentNotification(int userId,
                                             String orderNo,
                                             String paymentStatus) {

        if (userId <= 0 || isEmpty(orderNo) || isEmpty(paymentStatus)) {
            return false;
        }

        String title = "Payment Update";
        String message = "Payment status for order " + orderNo + " is " + paymentStatus + ".";

        return addNotification(userId, "PAYMENT", title, message);
    }

    public boolean createDeliveryNotification(int userId,
                                              String orderNo,
                                              String deliveryStatus) {

        if (userId <= 0 || isEmpty(orderNo) || isEmpty(deliveryStatus)) {
            return false;
        }

        String title = "Delivery Update";
        String message = "Delivery status for order " + orderNo + " is " + deliveryStatus + ".";

        return addNotification(userId, "DELIVERY", title, message);
    }

    public boolean createLowStockNotification(int userId,
                                              String productName,
                                              double quantity) {

        if (userId <= 0 || isEmpty(productName)) {
            return false;
        }

        String title = "Low Stock Alert";
        String message = "Product " + productName
                + " is low in stock. Current quantity: " + quantity + ".";

        return addNotification(userId, "LOW_STOCK", title, message);
    }

    public boolean createFarmerVerificationNotification(int userId,
                                                        String verificationStatus) {

        if (userId <= 0 || isEmpty(verificationStatus)) {
            return false;
        }

        String title = "Farmer Verification Update";
        String message = "Your farmer account verification status is "
                + verificationStatus + ".";

        return addNotification(userId, "FARMER_VERIFICATION", title, message);
    }

    public boolean createSystemNotification(int userId,
                                            String title,
                                            String message) {

        if (userId <= 0 || isEmpty(title) || isEmpty(message)) {
            return false;
        }

        return addNotification(userId, "SYSTEM", title, message);
    }

    /* =========================
       UPDATE READ STATUS
       ========================= */

    public boolean markNotificationRead(int notificationId) {

        if (notificationId <= 0) {
            return false;
        }

        String sql = "UPDATE notifications "
                + "SET is_read = 1 "
                + "WHERE notification_id = ?";

        return executeUpdate(sql, notificationId);
    }

    public boolean markNotificationUnread(int notificationId) {

        if (notificationId <= 0) {
            return false;
        }

        String sql = "UPDATE notifications "
                + "SET is_read = 0 "
                + "WHERE notification_id = ?";

        return executeUpdate(sql, notificationId);
    }

    public boolean markAllNotificationsRead() {

        String sql = "UPDATE notifications SET is_read = 1";

        executeUpdate(sql);
        return true;
    }

    public boolean markUserNotificationsRead(int userId) {

        if (userId <= 0) {
            return false;
        }

        String sql = "UPDATE notifications "
                + "SET is_read = 1 "
                + "WHERE user_id = ?";

        executeUpdate(sql, userId);
        return true;
    }

    public boolean markUserNotificationRead(int userId, int notificationId) {

        if (userId <= 0 || notificationId <= 0) {
            return false;
        }

        String sql = "UPDATE notifications "
                + "SET is_read = 1 "
                + "WHERE user_id = ? "
                + "AND notification_id = ?";

        return executeUpdate(sql, userId, notificationId);
    }

    /* =========================
       DELETE NOTIFICATIONS
       ========================= */

    public boolean deleteNotification(int notificationId) {

        if (notificationId <= 0) {
            return false;
        }

        String sql = "DELETE FROM notifications "
                + "WHERE notification_id = ?";

        return executeUpdate(sql, notificationId);
    }

    public boolean deleteUserNotification(int userId, int notificationId) {

        if (userId <= 0 || notificationId <= 0) {
            return false;
        }

        String sql = "DELETE FROM notifications "
                + "WHERE user_id = ? "
                + "AND notification_id = ?";

        return executeUpdate(sql, userId, notificationId);
    }

    public boolean clearUserNotifications(int userId) {

        if (userId <= 0) {
            return false;
        }

        String sql = "DELETE FROM notifications "
                + "WHERE user_id = ?";

        executeUpdate(sql, userId);
        return true;
    }

    public boolean clearReadNotifications() {

        String sql = "DELETE FROM notifications "
                + "WHERE is_read = 1";

        executeUpdate(sql);
        return true;
    }

    public boolean clearOldNotifications() {

        String sql = "DELETE FROM notifications "
                + "WHERE is_read = 1 "
                + "AND created_at < DATE_SUB(NOW(), INTERVAL 30 DAY)";

        executeUpdate(sql);
        return true;
    }

    /* =========================
       MAPPING
       ========================= */

    private Notification mapNotification(ResultSet rs) throws SQLException {

        Notification notification = new Notification();

        notification.setNotificationId(rs.getInt("notification_id"));
        notification.setUserId(rs.getInt("user_id"));

        notification.setUserFullName(rs.getString("user_full_name"));
        notification.setUserEmail(rs.getString("user_email"));
        notification.setRoleName(rs.getString("role_name"));

        notification.setNotificationType(rs.getString("notification_type"));
        notification.setTitle(rs.getString("title"));
        notification.setMessage(rs.getString("message"));

        notification.setIsRead(rs.getInt("is_read"));
        notification.setCreatedAt(rs.getString("created_at"));

        return notification;
    }

    /* =========================
       QUERY HELPERS
       ========================= */

    private void appendCommonFilters(StringBuilder sql,
                                     List<Object> params,
                                     String keyword,
                                     String type,
                                     String readStatus) {

        if (!isEmpty(keyword)) {
            sql.append("AND (n.title LIKE ? ");
            sql.append("OR n.message LIKE ? ");
            sql.append("OR u.full_name LIKE ? ");
            sql.append("OR u.email LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(type)) {
            sql.append("AND n.notification_type = ? ");
            params.add(type.trim());
        }

        if (!isEmpty(readStatus)) {
            int statusValue = 0;

            try {
                statusValue = Integer.parseInt(readStatus.trim());
            } catch (Exception e) {
                statusValue = 0;
            }

            sql.append("AND n.is_read = ? ");
            params.add(statusValue);
        }
    }

    private List<Notification> getNotificationList(String sql, List<Object> params) {

        List<Notification> list = new ArrayList<Notification>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapNotification(rs));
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

    /* =========================
       COMMON DB HELPERS
       ========================= */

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

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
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