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

@WebServlet(name = "NotificationServlet", urlPatterns = {"/notification", "/NotificationServlet"})
public class NotificationServlet extends HttpServlet {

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
            case "my":
                listMyNotifications(request, response);
                break;

            case "unread":
                listUnreadNotifications(request, response);
                break;

            case "all":
            case "adminList":
                listAllNotifications(request, response);
                break;

            case "view":
            case "read":
                viewNotification(request, response);
                break;

            case "sendForm":
                showSendForm(request, response);
                break;

            case "markRead":
                markAsRead(request, response);
                break;

            case "markUnread":
                markAsUnread(request, response);
                break;

            case "markAllRead":
                markAllAsRead(request, response);
                break;

            case "delete":
                deleteNotification(request, response);
                break;

            default:
                listMyNotifications(request, response);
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
            action = "send";
        }

        switch (action) {

            case "send":
                sendNotification(request, response);
                break;

            case "markRead":
                markAsRead(request, response);
                break;

            case "markUnread":
                markAsUnread(request, response);
                break;

            case "markAllRead":
                markAllAsRead(request, response);
                break;

            case "delete":
                deleteNotification(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/notification?action=list");
                break;
        }
    }

    private void listMyNotifications(HttpServletRequest request,
                                     HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT notification_id AS notificationId, "
                + "user_id AS userId, "
                + "title, "
                + "message, "
                + "notification_type AS notificationType, "
                + "is_read AS isRead, "
                + "created_at AS createdAt "
                + "FROM notifications "
                + "WHERE user_id = ? "
                + "ORDER BY created_at DESC";

        request.setAttribute("notificationList", getList(sql, userId));
        request.setAttribute("unreadCount", getUnreadCount(userId));

        request.getRequestDispatcher("/notification/list.jsp").forward(request, response);
    }

    private void listUnreadNotifications(HttpServletRequest request,
                                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        String sql = "SELECT notification_id AS notificationId, "
                + "user_id AS userId, "
                + "title, "
                + "message, "
                + "notification_type AS notificationType, "
                + "is_read AS isRead, "
                + "created_at AS createdAt "
                + "FROM notifications "
                + "WHERE user_id = ? "
                + "AND is_read = 0 "
                + "ORDER BY created_at DESC";

        request.setAttribute("notificationList", getList(sql, userId));
        request.setAttribute("unreadOnly", true);
        request.setAttribute("unreadCount", getUnreadCount(userId));

        request.getRequestDispatcher("/notification/list.jsp").forward(request, response);
    }

    private void listAllNotifications(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String type = request.getParameter("type");
        String readStatus = request.getParameter("readStatus");

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT n.notification_id AS notificationId, ");
        sql.append("n.user_id AS userId, ");
        sql.append("n.title, ");
        sql.append("n.message, ");
        sql.append("n.notification_type AS notificationType, ");
        sql.append("n.is_read AS isRead, ");
        sql.append("n.created_at AS createdAt, ");
        sql.append("u.full_name AS fullName, ");
        sql.append("u.email, ");
        sql.append("r.role_name AS roleName ");
        sql.append("FROM notifications n ");
        sql.append("JOIN users u ON n.user_id = u.user_id ");
        sql.append("JOIN roles r ON u.role_id = r.role_id ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        if (!isEmpty(type) && !"ALL".equalsIgnoreCase(type)) {
            type = normalizeNotificationType(type);
            sql.append("AND n.notification_type = ? ");
            params.add(type);
            request.setAttribute("selectedType", type);
        }

        if (!isEmpty(readStatus) && !"ALL".equalsIgnoreCase(readStatus)) {

            if ("READ".equalsIgnoreCase(readStatus)) {
                sql.append("AND n.is_read = 1 ");
                request.setAttribute("selectedReadStatus", "READ");

            } else if ("UNREAD".equalsIgnoreCase(readStatus)) {
                sql.append("AND n.is_read = 0 ");
                request.setAttribute("selectedReadStatus", "UNREAD");
            }
        }

        sql.append("ORDER BY n.created_at DESC");

        request.setAttribute("notificationList", getList(sql.toString(), params.toArray()));
        request.setAttribute("totalNotifications", getCount("SELECT COUNT(*) FROM notifications"));
        request.setAttribute("totalUnread", getCount("SELECT COUNT(*) FROM notifications WHERE is_read = 0"));

        request.getRequestDispatcher("/notification/admin-list.jsp").forward(request, response);
    }

    private void viewNotification(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        int notificationId = getIntParameter(request, "notificationId");

        if (notificationId <= 0) {
            notificationId = getIntParameter(request, "id");
        }

        if (notificationId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=invalid_notification");
            return;
        }

        if (!canAccessNotification(request, notificationId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String sql = "SELECT n.notification_id AS notificationId, "
                + "n.user_id AS userId, "
                + "n.title, "
                + "n.message, "
                + "n.notification_type AS notificationType, "
                + "n.is_read AS isRead, "
                + "n.created_at AS createdAt, "
                + "u.full_name AS fullName, "
                + "u.email "
                + "FROM notifications n "
                + "JOIN users u ON n.user_id = u.user_id "
                + "WHERE n.notification_id = ? "
                + "LIMIT 1";

        Map<String, Object> notification = getSingleRow(sql, notificationId);

        if (notification.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=not_found");
            return;
        }

        markNotificationRead(notificationId);

        request.setAttribute("notification", notification);
        request.getRequestDispatcher("/notification/view.jsp").forward(request, response);
    }

    private void showSendForm(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String userSql = "SELECT u.user_id AS userId, "
                + "u.full_name AS fullName, "
                + "u.email, "
                + "r.role_name AS roleName "
                + "FROM users u "
                + "JOIN roles r ON u.role_id = r.role_id "
                + "WHERE u.status = 'ACTIVE' "
                + "ORDER BY u.full_name ASC";

        request.setAttribute("userList", getList(userSql));
        request.getRequestDispatcher("/notification/send.jsp").forward(request, response);
    }

    private void sendNotification(HttpServletRequest request,
                                  HttpServletResponse response)
            throws IOException, ServletException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        int userId = getIntParameter(request, "userId");

        String sendToAll = request.getParameter("sendToAll");
        String title = request.getParameter("title");
        String message = request.getParameter("message");
        String notificationType = request.getParameter("notificationType");

        if (isEmpty(title) || isEmpty(message)) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=sendForm&error=empty");
            return;
        }

        notificationType = normalizeNotificationType(notificationType);

        boolean success = false;

        if ("1".equals(sendToAll)
                || "true".equalsIgnoreCase(sendToAll)
                || "on".equalsIgnoreCase(sendToAll)) {

            success = sendNotificationToAll(title.trim(), message.trim(), notificationType);

        } else {

            if (userId <= 0) {
                response.sendRedirect(request.getContextPath()
                        + "/notification?action=sendForm&error=invalid_user");
                return;
            }

            success = insertNotification(userId, title.trim(), message.trim(), notificationType);
        }

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=all&success=sent");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=sendForm&error=send_failed");
        }
    }

    private void markAsRead(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        int notificationId = getIntParameter(request, "notificationId");

        if (notificationId <= 0) {
            notificationId = getIntParameter(request, "id");
        }

        if (notificationId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=invalid_notification");
            return;
        }

        if (!canAccessNotification(request, notificationId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        boolean success = markNotificationRead(notificationId);

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&success=read");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=read_failed");
        }
    }

    private void markAsUnread(HttpServletRequest request,
                              HttpServletResponse response)
            throws IOException {

        int notificationId = getIntParameter(request, "notificationId");

        if (notificationId <= 0) {
            notificationId = getIntParameter(request, "id");
        }

        if (notificationId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=invalid_notification");
            return;
        }

        if (!canAccessNotification(request, notificationId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        boolean success = executeUpdate(
                "UPDATE notifications SET is_read = 0 WHERE notification_id = ?",
                notificationId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&success=unread");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=unread_failed");
        }
    }

    private void markAllAsRead(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        boolean success = executeUpdate(
                "UPDATE notifications SET is_read = 1 WHERE user_id = ?",
                userId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&success=all_read");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=all_read_failed");
        }
    }

    private void deleteNotification(HttpServletRequest request,
                                    HttpServletResponse response)
            throws IOException {

        int notificationId = getIntParameter(request, "notificationId");

        if (notificationId <= 0) {
            notificationId = getIntParameter(request, "id");
        }

        if (notificationId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=invalid_notification");
            return;
        }

        if (!canAccessNotification(request, notificationId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        boolean success = executeUpdate(
                "DELETE FROM notifications WHERE notification_id = ?",
                notificationId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&success=deleted");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/notification?action=list&error=delete_failed");
        }
    }

    private boolean insertNotification(int userId,
                                       String title,
                                       String message,
                                       String notificationType) {

        String sql = "INSERT INTO notifications "
                + "(user_id, title, message, notification_type) "
                + "VALUES (?, ?, ?, ?)";

        return executeUpdate(sql, userId, title, message, notificationType);
    }

    private boolean sendNotificationToAll(String title,
                                          String message,
                                          String notificationType) {

        String userSql = "SELECT user_id FROM users WHERE status = 'ACTIVE'";

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            List<Integer> userIds = new ArrayList<>();

            try (PreparedStatement ps = con.prepareStatement(userSql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    userIds.add(rs.getInt("user_id"));
                }
            }

            if (userIds.isEmpty()) {
                con.rollback();
                return false;
            }

            String insertSql = "INSERT INTO notifications "
                    + "(user_id, title, message, notification_type) "
                    + "VALUES (?, ?, ?, ?)";

            try (PreparedStatement ps = con.prepareStatement(insertSql)) {

                for (Integer userId : userIds) {
                    ps.setInt(1, userId);
                    ps.setString(2, title);
                    ps.setString(3, message);
                    ps.setString(4, notificationType);
                    ps.addBatch();
                }

                ps.executeBatch();
            }

            con.commit();
            return true;

        } catch (Exception e) {

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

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

        return false;
    }

    private boolean markNotificationRead(int notificationId) {

        String sql = "UPDATE notifications "
                + "SET is_read = 1 "
                + "WHERE notification_id = ?";

        return executeUpdate(sql, notificationId);
    }

    private boolean canAccessNotification(HttpServletRequest request,
                                          int notificationId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        HttpSession session = request.getSession(false);
        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            return false;
        }

        String sql = "SELECT notification_id "
                + "FROM notifications "
                + "WHERE notification_id = ? "
                + "AND user_id = ? "
                + "LIMIT 1";

        return exists(sql, notificationId, userId);
    }

    private int getUnreadCount(int userId) {

        String sql = "SELECT COUNT(*) "
                + "FROM notifications "
                + "WHERE user_id = ? "
                + "AND is_read = 0";

        return getCount(sql, userId);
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

    private boolean isAdminOrOfficer(HttpServletRequest request,
                                     HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        String role = getRole(request);

        if (!"ADMIN".equals(role) && !"AGRI_OFFICER".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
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

    private String normalizeNotificationType(String type) {

        if (isEmpty(type)) {
            return "SYSTEM";
        }

        type = type.trim().toUpperCase();

        if (type.equals("ORDER")
                || type.equals("PAYMENT")
                || type.equals("DELIVERY")
                || type.equals("PRODUCT")
                || type.equals("ACCOUNT")
                || type.equals("AI_ALERT")
                || type.equals("SYSTEM")) {

            return type;
        }

        return "SYSTEM";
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

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}