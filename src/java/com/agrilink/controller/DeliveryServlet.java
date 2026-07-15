package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/delivery")
public class DeliveryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isDeliveryOfficer(request, response)) {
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

            case "deliveries":
                showDeliveries(request, response);
                break;

            case "deliveryDetails":
            case "viewDelivery":
                showDeliveryDetails(request, response);
                break;

            case "profile":
                showProfile(request, response);
                break;

            case "markOutForDelivery":
            case "outForDelivery":
                updateDeliveryStatus(request, response, "OUT_FOR_DELIVERY");
                break;

            case "markDelivered":
                updateDeliveryStatus(request, response, "DELIVERED");
                break;

            case "markFailed":
            case "cancelDelivery":
                updateDeliveryStatus(request, response, "FAILED");
                break;

            default:
                showDashboard(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isDeliveryOfficer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (isEmpty(action)) {
            response.sendRedirect(request.getContextPath() + "/delivery?action=dashboard");
            return;
        }

        switch (action) {

            case "updateDeliveryStatus":
                updateDeliveryStatusFromForm(request, response);
                break;

            case "updateProfile":
                updateProfile(request, response);
                break;

            case "updateAvailability":
                updateAvailability(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/delivery?action=dashboard");
                break;
        }
    }

    private boolean isDeliveryOfficer(HttpServletRequest request,
                                      HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        String role = getSessionString(session, "role");

        if ("DELIVERY_OFFICER".equalsIgnoreCase(role)
                || "DELIVERY".equalsIgnoreCase(role)
                || "ADMIN".equalsIgnoreCase(role)) {
            return true;
        }

        response.sendRedirect(request.getContextPath() + "/login");
        return false;
    }

    private void showDashboard(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int userId = getCurrentUserId(session);
        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);

        Map<String, Object> profile = getDeliveryOfficerProfile(deliveryOfficerId, userId);
        List<Map<String, Object>> deliveryList = getDeliveryList(null, null, deliveryOfficerId);

        int totalDeliveries = deliveryList.size();
        int assignedDeliveries = 0;
        int outForDeliveryDeliveries = 0;
        int deliveredDeliveries = 0;
        int failedDeliveries = 0;
        int todayDeliveries = 0;

        String today = getTodayString();

        for (Map<String, Object> delivery : deliveryList) {
            String status = getMapString(delivery, "delivery_status");
            String createdAt = getMapString(delivery, "created_at");

            if ("ASSIGNED".equalsIgnoreCase(status)
                    || "PENDING".equalsIgnoreCase(status)
                    || "NOT_ASSIGNED".equalsIgnoreCase(status)) {
                assignedDeliveries++;
            } else if ("OUT_FOR_DELIVERY".equalsIgnoreCase(status)) {
                outForDeliveryDeliveries++;
            } else if ("DELIVERED".equalsIgnoreCase(status)) {
                deliveredDeliveries++;
            } else if ("FAILED".equalsIgnoreCase(status)
                    || "CANCELLED".equalsIgnoreCase(status)) {
                failedDeliveries++;
            }

            if (!isEmpty(createdAt) && createdAt.startsWith(today)) {
                todayDeliveries++;
            }
        }

        List<Map<String, Object>> recentDeliveries = new ArrayList<Map<String, Object>>();

        for (int i = 0; i < deliveryList.size() && i < 6; i++) {
            recentDeliveries.add(deliveryList.get(i));
        }

        request.setAttribute("profile", profile);
        request.setAttribute("deliveryOfficer", profile);

        request.setAttribute("totalDeliveries", totalDeliveries);
        request.setAttribute("assignedDeliveries", assignedDeliveries);
        request.setAttribute("outForDeliveryDeliveries", outForDeliveryDeliveries);
        request.setAttribute("deliveredDeliveries", deliveredDeliveries);
        request.setAttribute("failedDeliveries", failedDeliveries);
        request.setAttribute("todayDeliveries", todayDeliveries);

        request.setAttribute("recentDeliveries", recentDeliveries);
        request.setAttribute("deliveryList", recentDeliveries);

        request.getRequestDispatcher("/delivery/dashboard.jsp").forward(request, response);
    }

    private void showDeliveries(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int userId = getCurrentUserId(session);
        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);

        String keyword = request.getParameter("keyword");

        if (isEmpty(keyword)) {
            keyword = request.getParameter("search");
        }

        String status = request.getParameter("status");

        Map<String, Object> profile = getDeliveryOfficerProfile(deliveryOfficerId, userId);
        List<Map<String, Object>> deliveryList = getDeliveryList(keyword, status, deliveryOfficerId);

        int assignedCount = 0;
        int outForDeliveryCount = 0;
        int deliveredCount = 0;
        int failedCount = 0;

        for (Map<String, Object> delivery : deliveryList) {
            String deliveryStatus = getMapString(delivery, "delivery_status");

            if ("ASSIGNED".equalsIgnoreCase(deliveryStatus)
                    || "PENDING".equalsIgnoreCase(deliveryStatus)
                    || "NOT_ASSIGNED".equalsIgnoreCase(deliveryStatus)) {
                assignedCount++;
            } else if ("OUT_FOR_DELIVERY".equalsIgnoreCase(deliveryStatus)) {
                outForDeliveryCount++;
            } else if ("DELIVERED".equalsIgnoreCase(deliveryStatus)) {
                deliveredCount++;
            } else if ("FAILED".equalsIgnoreCase(deliveryStatus)
                    || "CANCELLED".equalsIgnoreCase(deliveryStatus)) {
                failedCount++;
            }
        }

        request.setAttribute("profile", profile);
        request.setAttribute("deliveryOfficer", profile);

        request.setAttribute("deliveryList", deliveryList);
        request.setAttribute("deliveries", deliveryList);

        request.setAttribute("assignedCount", assignedCount);
        request.setAttribute("outForDeliveryCount", outForDeliveryCount);
        request.setAttribute("deliveredCount", deliveredCount);
        request.setAttribute("failedCount", failedCount);

        request.getRequestDispatcher("/delivery/deliveries.jsp").forward(request, response);
    }

    private void showDeliveryDetails(HttpServletRequest request,
                                     HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int userId = getCurrentUserId(session);
        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);

        int deliveryId = getIdParameter(request, "deliveryId", "id");

        if (deliveryId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=deliveries&error=invalid_delivery");
            return;
        }

        Map<String, Object> profile = getDeliveryOfficerProfile(deliveryOfficerId, userId);
        Map<String, Object> delivery = getDeliveryById(deliveryId, deliveryOfficerId);

        if (delivery == null || delivery.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=deliveries&error=not_found");
            return;
        }

        int orderId = getMapInt(delivery, "order_id");

        List<Map<String, Object>> itemList = getDeliveryOrderItems(orderId);

        request.setAttribute("profile", profile);
        request.setAttribute("deliveryOfficer", profile);

        request.setAttribute("delivery", delivery);
        request.setAttribute("selectedDelivery", delivery);
        request.setAttribute("orderItemList", itemList);
        request.setAttribute("itemList", itemList);

        request.getRequestDispatcher("/delivery/delivery-details.jsp").forward(request, response);
    }

    private void showProfile(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        int userId = getCurrentUserId(session);
        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);

        Map<String, Object> profile = getDeliveryOfficerProfile(deliveryOfficerId, userId);

        if (profile == null || profile.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/delivery?action=dashboard");
            return;
        }

        request.setAttribute("profile", profile);
        request.setAttribute("deliveryOfficer", profile);

        request.getRequestDispatcher("/delivery/profile.jsp").forward(request, response);
    }

    private void updateDeliveryStatusFromForm(HttpServletRequest request,
                                              HttpServletResponse response)
            throws IOException {

        int deliveryId = getIdParameter(request, "deliveryId", "id");
        String status = request.getParameter("deliveryStatus");

        if (isEmpty(status)) {
            status = request.getParameter("status");
        }

        updateDeliveryStatus(request, response, status, deliveryId);
    }

    private void updateDeliveryStatus(HttpServletRequest request,
                                      HttpServletResponse response,
                                      String status)
            throws IOException {

        int deliveryId = getIdParameter(request, "deliveryId", "id");

        updateDeliveryStatus(request, response, status, deliveryId);
    }

    private void updateDeliveryStatus(HttpServletRequest request,
                                      HttpServletResponse response,
                                      String status,
                                      int deliveryId)
            throws IOException {

        HttpSession session = request.getSession(false);

        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);
        String notes = request.getParameter("notes");

        if (deliveryId <= 0 || isEmpty(status)) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=deliveries&error=failed");
            return;
        }

        boolean result = updateDeliveryStatusInDatabase(
                deliveryId,
                deliveryOfficerId,
                status,
                notes
        );

        if (result) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=deliveries&success=updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=deliveries&error=failed");
        }
    }

    private void updateProfile(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int userId = getCurrentUserId(session);
        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String vehicleNo = request.getParameter("vehicleNo");
        String assignedDistrict = request.getParameter("assignedDistrict");
        String availabilityStatus = request.getParameter("availabilityStatus");

        if (deliveryOfficerId <= 0 || userId <= 0 || isEmpty(fullName)) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=profile&error=failed");
            return;
        }

        if (isEmpty(availabilityStatus)) {
            availabilityStatus = "AVAILABLE";
        }

        availabilityStatus = normalizeAvailabilityStatus(availabilityStatus);

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psOfficer = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String userSql = "UPDATE users "
                    + "SET full_name = ?, email = ?, phone = ?, updated_at = NOW() "
                    + "WHERE user_id = ?";

            psUser = con.prepareStatement(userSql);
            psUser.setString(1, fullName);
            psUser.setString(2, email);
            psUser.setString(3, phone);
            psUser.setInt(4, userId);

            int userRows = psUser.executeUpdate();

            String officerSql = "UPDATE delivery_officers "
                    + "SET vehicle_no = ?, assigned_district = ?, availability_status = ? "
                    + "WHERE delivery_officer_id = ?";

            psOfficer = con.prepareStatement(officerSql);
            psOfficer.setString(1, vehicleNo);
            psOfficer.setString(2, assignedDistrict);
            psOfficer.setString(3, availabilityStatus);
            psOfficer.setInt(4, deliveryOfficerId);

            int officerRows = psOfficer.executeUpdate();

            if (userRows <= 0 || officerRows <= 0) {
                con.rollback();
                response.sendRedirect(request.getContextPath()
                        + "/delivery?action=profile&error=failed");
                return;
            }

            con.commit();

            if (session != null) {
                session.setAttribute("fullName", fullName);
                session.setAttribute("email", email);
                session.setAttribute("phone", phone);
            }

            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=profile&success=updated");

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=profile&error=failed");

        } finally {
            close(psUser);
            close(psOfficer);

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

    private void updateAvailability(HttpServletRequest request,
                                    HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int deliveryOfficerId = getCurrentDeliveryOfficerId(session);
        String availabilityStatus = request.getParameter("availabilityStatus");

        if (deliveryOfficerId <= 0 || isEmpty(availabilityStatus)) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=profile&error=failed");
            return;
        }

        availabilityStatus = normalizeAvailabilityStatus(availabilityStatus);

        String sql = "UPDATE delivery_officers "
                + "SET availability_status = ? "
                + "WHERE delivery_officer_id = ?";

        boolean result = executeUpdate(sql, availabilityStatus, deliveryOfficerId);

        if (result) {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=profile&success=availability");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/delivery?action=profile&error=failed");
        }
    }

    private List<Map<String, Object>> getDeliveryList(String keyword,
                                                      String status,
                                                      int deliveryOfficerId) {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();
        List<Object> params = new ArrayList<Object>();

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT ");
        sql.append("d.delivery_id, ");
        sql.append("d.order_id, ");
        sql.append("IFNULL(d.delivery_officer_id, 0) AS delivery_officer_id, ");
        sql.append("IFNULL(d.delivery_status, 'NOT_ASSIGNED') AS actual_delivery_status, ");
        sql.append("IFNULL(d.pickup_address, '-') AS pickup_address, ");
        sql.append("IFNULL(d.delivery_address, o.delivery_address) AS delivery_address, ");
        sql.append("IFNULL(d.delivery_note, '-') AS delivery_note, ");
        sql.append("d.assigned_at, ");
        sql.append("d.delivered_at, ");
        sql.append("d.created_at, ");

        sql.append("o.order_no, ");
        sql.append("o.order_status, ");
        sql.append("o.total_amount, ");
        sql.append("o.delivery_fee, ");
        sql.append("o.discount, ");
        sql.append("o.grand_total, ");
        sql.append("o.payment_method, ");
        sql.append("o.payment_status, ");
        sql.append("o.district, ");
        sql.append("o.city, ");
        sql.append("o.notes AS order_notes, ");
        sql.append("o.created_at AS order_created_at, ");

        sql.append("bu.full_name AS buyer_name, ");
        sql.append("bu.email AS buyer_email, ");
        sql.append("bu.phone AS buyer_phone, ");

        sql.append("IFNULL(du.full_name, '-') AS delivery_officer_name, ");
        sql.append("IFNULL(du.phone, '-') AS delivery_officer_phone, ");
        sql.append("IFNULL(dof.vehicle_no, '-') AS vehicle_no, ");
        sql.append("IFNULL(dof.assigned_district, '-') AS assigned_district, ");
        sql.append("IFNULL(dof.availability_status, '-') AS availability_status, ");

        sql.append("(SELECT GROUP_CONCAT(DISTINCT fu.full_name SEPARATOR ', ') ");
        sql.append(" FROM order_items oi ");
        sql.append(" LEFT JOIN farmers f ON oi.farmer_id = f.farmer_id ");
        sql.append(" LEFT JOIN users fu ON f.user_id = fu.user_id ");
        sql.append(" WHERE oi.order_id = o.order_id) AS farmer_name, ");

        sql.append("(SELECT GROUP_CONCAT(DISTINCT fu.phone SEPARATOR ', ') ");
        sql.append(" FROM order_items oi ");
        sql.append(" LEFT JOIN farmers f ON oi.farmer_id = f.farmer_id ");
        sql.append(" LEFT JOIN users fu ON f.user_id = fu.user_id ");
        sql.append(" WHERE oi.order_id = o.order_id) AS farmer_phone, ");

        sql.append("(SELECT COUNT(*) FROM order_items oi ");
        sql.append(" WHERE oi.order_id = o.order_id) AS item_count ");

        sql.append("FROM deliveries d ");
        sql.append("INNER JOIN orders o ON d.order_id = o.order_id ");
        sql.append("INNER JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("INNER JOIN users bu ON b.user_id = bu.user_id ");
        sql.append("LEFT JOIN delivery_officers dof ON d.delivery_officer_id = dof.delivery_officer_id ");
        sql.append("LEFT JOIN users du ON dof.user_id = du.user_id ");
        sql.append("WHERE 1=1 ");

        if (deliveryOfficerId > 0) {
            sql.append("AND d.delivery_officer_id = ? ");
            params.add(deliveryOfficerId);
        }

        if (!isEmpty(keyword)) {
            sql.append("AND (CAST(d.delivery_id AS CHAR) LIKE ? ");
            sql.append("OR CAST(o.order_id AS CHAR) LIKE ? ");
            sql.append("OR o.order_no LIKE ? ");
            sql.append("OR bu.full_name LIKE ? ");
            sql.append("OR bu.email LIKE ? ");
            sql.append("OR bu.phone LIKE ? ");
            sql.append("OR o.delivery_address LIKE ? ");
            sql.append("OR o.city LIKE ? ");
            sql.append("OR o.district LIKE ? ");
            sql.append("OR d.delivery_status LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(status)) {
            String dbStatus = normalizeDeliveryStatusForDB(status);

            if ("ASSIGNED".equalsIgnoreCase(status)
                    || "PENDING".equalsIgnoreCase(status)
                    || "NOT_ASSIGNED".equalsIgnoreCase(status)) {
                sql.append("AND d.delivery_status IN ('NOT_ASSIGNED', 'ASSIGNED', 'PENDING') ");
            } else {
                sql.append("AND d.delivery_status = ? ");
                params.add(dbStatus);
            }
        }

        sql.append("ORDER BY ");
        sql.append("CASE ");
        sql.append("WHEN d.delivery_status IN ('NOT_ASSIGNED', 'ASSIGNED', 'PENDING') THEN 1 ");
        sql.append("WHEN d.delivery_status = 'OUT_FOR_DELIVERY' THEN 2 ");
        sql.append("WHEN d.delivery_status = 'DELIVERED' THEN 3 ");
        sql.append("ELSE 4 END, ");
        sql.append("d.delivery_id DESC");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = mapRow(rs);

                String actualStatus = getMapString(map, "actual_delivery_status");
                int officerId = getMapInt(map, "delivery_officer_id");

                String displayStatus = getDisplayDeliveryStatus(actualStatus, officerId);

                map.put("deliveryStatus", displayStatus);
                map.put("delivery_status", displayStatus);

                map.put("status", displayStatus);

                map.put("orderTotal", getMapDouble(map, "grand_total"));
                map.put("order_total", getMapDouble(map, "grand_total"));

                map.put("driverName", getMapString(map, "delivery_officer_name"));
                map.put("driver_name", getMapString(map, "delivery_officer_name"));

                map.put("driverPhone", getMapString(map, "delivery_officer_phone"));
                map.put("driver_phone", getMapString(map, "delivery_officer_phone"));

                map.put("trackingNo", "DLV-" + getMapInt(map, "delivery_id"));
                map.put("tracking_no", "DLV-" + getMapInt(map, "delivery_id"));

                map.put("expectedDate", getMapString(map, "assigned_at"));
                map.put("expected_date", getMapString(map, "assigned_at"));

                map.put("deliveredDate", getMapString(map, "delivered_at"));
                map.put("delivered_date", getMapString(map, "delivered_at"));

                map.put("notes", getMapString(map, "delivery_note"));

                list.add(map);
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

    private Map<String, Object> getDeliveryById(int deliveryId, int deliveryOfficerId) {

        List<Map<String, Object>> allDeliveries =
                getDeliveryList(null, null, deliveryOfficerId);

        for (Map<String, Object> delivery : allDeliveries) {
            if (getMapInt(delivery, "delivery_id") == deliveryId) {
                return delivery;
            }
        }

        return new HashMap<String, Object>();
    }

    private List<Map<String, Object>> getDeliveryOrderItems(int orderId) {

        String sql = "SELECT "
                + "oi.order_item_id, "
                + "oi.order_id, "
                + "oi.product_id, "
                + "oi.product_name, "
                + "oi.quantity, "
                + "oi.unit_type, "
                + "oi.unit_price, "
                + "oi.total_price, "
                + "oi.item_status, "
                + "p.product_name AS current_product_name, "
                + "fu.full_name AS farmer_name, "
                + "fu.phone AS farmer_phone "
                + "FROM order_items oi "
                + "LEFT JOIN products p ON oi.product_id = p.product_id "
                + "LEFT JOIN farmers f ON oi.farmer_id = f.farmer_id "
                + "LEFT JOIN users fu ON f.user_id = fu.user_id "
                + "WHERE oi.order_id = ? "
                + "ORDER BY oi.order_item_id ASC";

        return getList(sql, orderId);
    }

    private Map<String, Object> getDeliveryOfficerProfile(int deliveryOfficerId, int userId) {

        Map<String, Object> map = new HashMap<String, Object>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("dof.delivery_officer_id, ");
        sql.append("dof.user_id, ");
        sql.append("IFNULL(dof.vehicle_no, '-') AS vehicle_no, ");
        sql.append("IFNULL(dof.assigned_district, '-') AS assigned_district, ");
        sql.append("IFNULL(dof.availability_status, 'AVAILABLE') AS availability_status, ");
        sql.append("u.full_name, ");
        sql.append("u.email, ");
        sql.append("u.phone, ");
        sql.append("u.status, ");
        sql.append("u.created_at ");
        sql.append("FROM delivery_officers dof ");
        sql.append("INNER JOIN users u ON dof.user_id = u.user_id ");
        sql.append("WHERE 1=1 ");

        if (deliveryOfficerId > 0) {
            sql.append("AND dof.delivery_officer_id = ? ");
            params.add(deliveryOfficerId);
        } else if (userId > 0) {
            sql.append("AND dof.user_id = ? ");
            params.add(userId);
        } else {
            sql.append("ORDER BY dof.delivery_officer_id ASC LIMIT 1 ");
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            rs = ps.executeQuery();

            if (rs.next()) {
                map = mapRow(rs);

                map.put("deliveryOfficerId", rs.getInt("delivery_officer_id"));
                map.put("delivery_officer_id", rs.getInt("delivery_officer_id"));

                map.put("userId", rs.getInt("user_id"));
                map.put("user_id", rs.getInt("user_id"));

                map.put("fullName", rs.getString("full_name"));
                map.put("full_name", rs.getString("full_name"));

                map.put("vehicleNo", rs.getString("vehicle_no"));
                map.put("vehicle_no", rs.getString("vehicle_no"));

                map.put("assignedDistrict", rs.getString("assigned_district"));
                map.put("assigned_district", rs.getString("assigned_district"));

                map.put("availabilityStatus", rs.getString("availability_status"));
                map.put("availability_status", rs.getString("availability_status"));
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            close(rs);
            close(ps);
            close(con);
        }

        return map;
    }

    private boolean updateDeliveryStatusInDatabase(int deliveryId,
                                                   int deliveryOfficerId,
                                                   String requestedStatus,
                                                   String notes) {

        if (deliveryId <= 0) {
            return false;
        }

        String deliveryStatus = normalizeDeliveryStatusForDB(requestedStatus);
        String orderStatus = normalizeOrderStatusFromDeliveryStatus(deliveryStatus);

        Connection con = null;
        PreparedStatement psFind = null;
        PreparedStatement psDelivery = null;
        PreparedStatement psOrder = null;
        PreparedStatement psOrderPayment = null;
        PreparedStatement psPayment = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            int orderId = 0;

            String findSql = "SELECT order_id FROM deliveries WHERE delivery_id = ? ";

            if (deliveryOfficerId > 0) {
                findSql += "AND delivery_officer_id = ? ";
            }

            psFind = con.prepareStatement(findSql);
            psFind.setInt(1, deliveryId);

            if (deliveryOfficerId > 0) {
                psFind.setInt(2, deliveryOfficerId);
            }

            rs = psFind.executeQuery();

            if (rs.next()) {
                orderId = rs.getInt("order_id");
            }

            if (orderId <= 0) {
                con.rollback();
                return false;
            }

            String deliveryNote = notes;

            if (isEmpty(deliveryNote)) {
                if ("OUT_FOR_DELIVERY".equals(deliveryStatus)) {
                    deliveryNote = "Delivery started";
                } else if ("DELIVERED".equals(deliveryStatus)) {
                    deliveryNote = "Delivered successfully";
                } else if ("FAILED".equals(deliveryStatus)) {
                    deliveryNote = "Delivery failed or cancelled";
                } else {
                    deliveryNote = "Assigned to delivery officer";
                }
            }

            String updateDeliverySql;

            if ("DELIVERED".equals(deliveryStatus)) {
                updateDeliverySql = "UPDATE deliveries "
                        + "SET delivery_status = ?, "
                        + "delivered_at = NOW(), "
                        + "delivery_note = ? "
                        + "WHERE delivery_id = ?";
            } else if ("OUT_FOR_DELIVERY".equals(deliveryStatus)) {
                updateDeliverySql = "UPDATE deliveries "
                        + "SET delivery_status = ?, "
                        + "assigned_at = IFNULL(assigned_at, NOW()), "
                        + "delivered_at = NULL, "
                        + "delivery_note = ? "
                        + "WHERE delivery_id = ?";
            } else {
                updateDeliverySql = "UPDATE deliveries "
                        + "SET delivery_status = ?, "
                        + "delivery_note = ? "
                        + "WHERE delivery_id = ?";
            }

            psDelivery = con.prepareStatement(updateDeliverySql);
            psDelivery.setString(1, deliveryStatus);
            psDelivery.setString(2, deliveryNote);
            psDelivery.setInt(3, deliveryId);

            int deliveryRows = psDelivery.executeUpdate();

            if (deliveryRows <= 0) {
                con.rollback();
                return false;
            }

            String updateOrderSql = "UPDATE orders "
                    + "SET order_status = ?, updated_at = NOW() "
                    + "WHERE order_id = ?";

            psOrder = con.prepareStatement(updateOrderSql);
            psOrder.setString(1, orderStatus);
            psOrder.setInt(2, orderId);
            psOrder.executeUpdate();

            if ("DELIVERED".equals(deliveryStatus)) {
                String updateOrderPaymentSql = "UPDATE orders "
                        + "SET payment_status = 'PAID', updated_at = NOW() "
                        + "WHERE order_id = ? "
                        + "AND payment_method = 'CASH_ON_DELIVERY'";

                psOrderPayment = con.prepareStatement(updateOrderPaymentSql);
                psOrderPayment.setInt(1, orderId);
                psOrderPayment.executeUpdate();

                String updatePaymentSql = "UPDATE payments p "
                        + "INNER JOIN orders o ON p.order_id = o.order_id "
                        + "SET p.payment_status = 'PAID', "
                        + "p.paid_at = IFNULL(p.paid_at, NOW()) "
                        + "WHERE p.order_id = ? "
                        + "AND o.payment_method = 'CASH_ON_DELIVERY' "
                        + "AND p.payment_status <> 'PAID'";

                psPayment = con.prepareStatement(updatePaymentSql);
                psPayment.setInt(1, orderId);
                psPayment.executeUpdate();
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
            close(rs);
            close(psFind);
            close(psDelivery);
            close(psOrder);
            close(psOrderPayment);
            close(psPayment);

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

    private int getCurrentDeliveryOfficerId(HttpSession session) {

        int deliveryOfficerId = getSessionInt(session, "deliveryOfficerId");

        if (deliveryOfficerId <= 0) {
            deliveryOfficerId = getSessionInt(session, "delivery_officer_id");
        }

        if (deliveryOfficerId <= 0) {
            deliveryOfficerId = getSessionInt(session, "officerId");
        }

        if (deliveryOfficerId > 0) {
            return deliveryOfficerId;
        }

        int userId = getCurrentUserId(session);

        if (userId <= 0) {
            return 0;
        }

        String sql = "SELECT delivery_officer_id "
                + "FROM delivery_officers "
                + "WHERE user_id = ? "
                + "LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("delivery_officer_id");
            }

            return 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return 0;

        } finally {
            close(rs);
            close(ps);
            close(con);
        }
    }

    private int getCurrentUserId(HttpSession session) {

        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            userId = getSessionInt(session, "user_id");
        }

        if (userId <= 0) {
            userId = getSessionInt(session, "id");
        }

        if (userId > 0) {
            return userId;
        }

        if (session != null && session.getAttribute("loggedUser") != null) {
            Object loggedUser = session.getAttribute("loggedUser");

            try {
                Object value = loggedUser.getClass().getMethod("getUserId").invoke(loggedUser);

                if (value != null) {
                    return Integer.parseInt(value.toString());
                }
            } catch (Exception e) {
                // Ignore
            }

            try {
                Object value = loggedUser.getClass().getMethod("getId").invoke(loggedUser);

                if (value != null) {
                    return Integer.parseInt(value.toString());
                }
            } catch (Exception e) {
                // Ignore
            }
        }

        return 0;
    }

    private String getDisplayDeliveryStatus(String actualStatus, int officerId) {

        if (isEmpty(actualStatus)) {
            return "PENDING";
        }

        String value = actualStatus.trim().toUpperCase();

        if ("NOT_ASSIGNED".equals(value)) {
            if (officerId > 0) {
                return "ASSIGNED";
            }

            return "PENDING";
        }

        if ("PENDING".equals(value)) {
            return "PENDING";
        }

        if ("ASSIGNED".equals(value)) {
            return "ASSIGNED";
        }

        if ("OUT_FOR_DELIVERY".equals(value)
                || "ON_THE_WAY".equals(value)
                || "PICKED_UP".equals(value)
                || "SHIPPED".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
            return "DELIVERED";
        }

        if ("FAILED".equals(value)
                || "CANCELLED".equals(value)
                || "CANCELED".equals(value)
                || "REJECTED".equals(value)) {
            return "FAILED";
        }

        return value;
    }

    private String normalizeDeliveryStatusForDB(String status) {

        if (isEmpty(status)) {
            return "NOT_ASSIGNED";
        }

        String value = status.trim().toUpperCase();

        if ("PENDING".equals(value)
                || "ASSIGNED".equals(value)
                || "NOT_ASSIGNED".equals(value)) {
            return "NOT_ASSIGNED";
        }

        if ("PICKED_UP".equals(value)
                || "ON_THE_WAY".equals(value)
                || "OUT_FOR_DELIVERY".equals(value)
                || "SHIPPED".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
            return "DELIVERED";
        }

        if ("FAILED".equals(value)
                || "CANCELLED".equals(value)
                || "CANCELED".equals(value)
                || "REJECTED".equals(value)) {
            return "FAILED";
        }

        return "NOT_ASSIGNED";
    }

    private String normalizeOrderStatusFromDeliveryStatus(String deliveryStatus) {

        if (isEmpty(deliveryStatus)) {
            return "READY_FOR_DELIVERY";
        }

        String value = deliveryStatus.trim().toUpperCase();

        if ("OUT_FOR_DELIVERY".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        if ("DELIVERED".equals(value)) {
            return "DELIVERED";
        }

        if ("FAILED".equals(value)
                || "CANCELLED".equals(value)
                || "CANCELED".equals(value)) {
            return "CANCELLED";
        }

        return "READY_FOR_DELIVERY";
    }

    private String normalizeAvailabilityStatus(String status) {

        if (isEmpty(status)) {
            return "AVAILABLE";
        }

        String value = status.trim().toUpperCase();

        if ("AVAILABLE".equals(value)) {
            return "AVAILABLE";
        }

        if ("BUSY".equals(value)) {
            return "BUSY";
        }

        if ("INACTIVE".equals(value)
                || "OFFLINE".equals(value)
                || "NOT_AVAILABLE".equals(value)) {
            return "INACTIVE";
        }

        return "AVAILABLE";
    }

    private List<Map<String, Object>> getList(String sql, Object... params) {

        List<Map<String, Object>> list = new ArrayList<Map<String, Object>>();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs));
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

    private Map<String, Object> mapRow(ResultSet rs) throws SQLException {

        Map<String, Object> map = new HashMap<String, Object>();

        ResultSetMetaData metaData = rs.getMetaData();
        int columnCount = metaData.getColumnCount();

        for (int i = 1; i <= columnCount; i++) {
            String columnName = metaData.getColumnLabel(i);
            Object value = rs.getObject(i);

            map.put(columnName, value);
            map.put(toCamelCase(columnName), value);
        }

        return map;
    }

    private String toCamelCase(String text) {

        if (text == null || text.trim().isEmpty()) {
            return "";
        }

        StringBuilder result = new StringBuilder();
        boolean upperNext = false;

        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);

            if (ch == '_') {
                upperNext = true;
            } else if (upperNext) {
                result.append(Character.toUpperCase(ch));
                upperNext = false;
            } else {
                result.append(ch);
            }
        }

        return result.toString();
    }

    private boolean executeUpdate(String sql, Object... params) {

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            close(ps);
            close(con);
        }
    }

    private void setParameters(PreparedStatement ps, List<Object> params)
            throws SQLException {

        if (params == null || params.isEmpty()) {
            return;
        }

        for (int i = 0; i < params.size(); i++) {
            setParameter(ps, i + 1, params.get(i));
        }
    }

    private void setParameters(PreparedStatement ps, Object... params)
            throws SQLException {

        if (params == null || params.length == 0) {
            return;
        }

        for (int i = 0; i < params.length; i++) {
            setParameter(ps, i + 1, params[i]);
        }
    }

    private void setParameter(PreparedStatement ps, int index, Object value)
            throws SQLException {

        if (value == null) {
            ps.setObject(index, null);
            return;
        }

        if (value instanceof Integer) {
            ps.setInt(index, ((Integer) value).intValue());
        } else if (value instanceof Double) {
            ps.setDouble(index, ((Double) value).doubleValue());
        } else if (value instanceof Long) {
            ps.setLong(index, ((Long) value).longValue());
        } else {
            ps.setString(index, value.toString());
        }
    }

    private int getIdParameter(HttpServletRequest request, String name1, String name2) {

        int value = getIntParameter(request, name1);

        if (value <= 0) {
            value = getIntParameter(request, name2);
        }

        return value;
    }

    private int getIntParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (isEmpty(value)) {
                return 0;
            }

            return Integer.parseInt(value.trim());

        } catch (Exception e) {
            return 0;
        }
    }

    private int getSessionInt(HttpSession session, String key) {

        try {
            if (session == null || key == null || session.getAttribute(key) == null) {
                return 0;
            }

            return Integer.parseInt(session.getAttribute(key).toString());

        } catch (Exception e) {
            return 0;
        }
    }

    private String getSessionString(HttpSession session, String key) {

        if (session == null || key == null || session.getAttribute(key) == null) {
            return "";
        }

        return session.getAttribute(key).toString();
    }

    private int getMapInt(Map<String, Object> map, String key) {

        try {
            if (map == null || key == null || map.get(key) == null) {
                return 0;
            }

            Object value = map.get(key);

            if (value instanceof Number) {
                return ((Number) value).intValue();
            }

            return Integer.parseInt(value.toString());

        } catch (Exception e) {
            return 0;
        }
    }

    private double getMapDouble(Map<String, Object> map, String key) {

        try {
            if (map == null || key == null || map.get(key) == null) {
                return 0.0;
            }

            Object value = map.get(key);

            if (value instanceof Number) {
                return ((Number) value).doubleValue();
            }

            return Double.parseDouble(value.toString());

        } catch (Exception e) {
            return 0.0;
        }
    }

    private String getMapString(Map<String, Object> map, String key) {

        if (map == null || key == null || map.get(key) == null) {
            return "";
        }

        return map.get(key).toString();
    }

    private String getTodayString() {
        java.text.SimpleDateFormat sdf =
                new java.text.SimpleDateFormat("yyyy-MM-dd");

        return sdf.format(new java.util.Date());
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private void close(AutoCloseable closeable) {

        if (closeable != null) {
            try {
                closeable.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}