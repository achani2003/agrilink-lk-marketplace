package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String role = (String) session.getAttribute("role");

        if (role == null || role.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        role = role.trim().toUpperCase();

        switch (role) {

            case "ADMIN":
                loadAdminDashboard(request);
                request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
                break;

            case "FARMER":
                loadFarmerDashboard(request, session);
                request.getRequestDispatcher("/farmer/dashboard.jsp").forward(request, response);
                break;

            case "BUYER":
                loadBuyerDashboard(request, session);
                request.getRequestDispatcher("/buyer/dashboard.jsp").forward(request, response);
                break;

            case "DELIVERY_OFFICER":
                loadDeliveryDashboard(request, session);
                request.getRequestDispatcher("/delivery/dashboard.jsp").forward(request, response);
                break;

            case "AGRI_OFFICER":
                loadAgriOfficerDashboard(request, session);
                request.getRequestDispatcher("/officer/dashboard.jsp").forward(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/logout");
                break;
        }
    }

    private void loadAdminDashboard(HttpServletRequest request) {

        String sql = "SELECT * FROM view_admin_dashboard";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                request.setAttribute("totalUsers", rs.getInt("total_users"));
                request.setAttribute("totalFarmers", rs.getInt("total_farmers"));
                request.setAttribute("totalBuyers", rs.getInt("total_buyers"));
                request.setAttribute("totalProducts", rs.getInt("total_products"));
                request.setAttribute("totalOrders", rs.getInt("total_orders"));
                request.setAttribute("totalSalesIncome", rs.getDouble("total_sales_income"));
                request.setAttribute("pendingOrders", rs.getInt("pending_orders"));
            }

        } catch (Exception e) {
            e.printStackTrace();

            request.setAttribute("totalUsers", 0);
            request.setAttribute("totalFarmers", 0);
            request.setAttribute("totalBuyers", 0);
            request.setAttribute("totalProducts", 0);
            request.setAttribute("totalOrders", 0);
            request.setAttribute("totalSalesIncome", 0.0);
            request.setAttribute("pendingOrders", 0);
        }
    }

    private void loadFarmerDashboard(HttpServletRequest request,
                                     HttpSession session) {

        int farmerId = getSessionInt(session, "farmerId");

        request.setAttribute("farmerId", farmerId);

        if (farmerId <= 0) {
            setFarmerDefaultValues(request);
            return;
        }

        request.setAttribute("totalProducts", getFarmerTotalProducts(farmerId));
        request.setAttribute("activeProducts", getFarmerActiveProducts(farmerId));
        request.setAttribute("lowStockProducts", getFarmerLowStockProducts(farmerId));
        request.setAttribute("pendingOrders", getFarmerOrdersByStatus(farmerId, "PENDING"));
        request.setAttribute("acceptedOrders", getFarmerOrdersByStatus(farmerId, "ACCEPTED"));
        request.setAttribute("deliveredOrders", getFarmerDeliveredOrders(farmerId));
        request.setAttribute("totalSales", getFarmerTotalSales(farmerId));
        request.setAttribute("averageRating", getFarmerAverageRating(farmerId));
        request.setAttribute("reviewCount", getFarmerReviewCount(farmerId));
    }

    private void loadBuyerDashboard(HttpServletRequest request,
                                    HttpSession session) {

        int buyerId = getSessionInt(session, "buyerId");

        request.setAttribute("buyerId", buyerId);

        if (buyerId <= 0) {
            request.setAttribute("totalOrders", 0);
            request.setAttribute("pendingOrders", 0);
            request.setAttribute("deliveredOrders", 0);
            request.setAttribute("cartItemCount", 0);
            request.setAttribute("totalSpent", 0.0);
            return;
        }

        request.setAttribute("totalOrders", getBuyerTotalOrders(buyerId));
        request.setAttribute("pendingOrders", getBuyerOrdersByStatus(buyerId, "PENDING"));
        request.setAttribute("deliveredOrders", getBuyerOrdersByStatus(buyerId, "DELIVERED"));
        request.setAttribute("cartItemCount", getBuyerCartItemCount(buyerId));
        request.setAttribute("totalSpent", getBuyerTotalSpent(buyerId));
    }

    private void loadDeliveryDashboard(HttpServletRequest request,
                                       HttpSession session) {

        int deliveryOfficerId = getSessionInt(session, "deliveryOfficerId");

        request.setAttribute("deliveryOfficerId", deliveryOfficerId);

        if (deliveryOfficerId <= 0) {
            request.setAttribute("assignedDeliveries", 0);
            request.setAttribute("outForDelivery", 0);
            request.setAttribute("deliveredDeliveries", 0);
            request.setAttribute("failedDeliveries", 0);
            return;
        }

        request.setAttribute("assignedDeliveries",
                getDeliveryCountByStatus(deliveryOfficerId, "ASSIGNED"));

        request.setAttribute("outForDelivery",
                getDeliveryCountByStatus(deliveryOfficerId, "OUT_FOR_DELIVERY"));

        request.setAttribute("deliveredDeliveries",
                getDeliveryCountByStatus(deliveryOfficerId, "DELIVERED"));

        request.setAttribute("failedDeliveries",
                getDeliveryCountByStatus(deliveryOfficerId, "FAILED"));
    }

    private void loadAgriOfficerDashboard(HttpServletRequest request,
                                          HttpSession session) {

        request.setAttribute("pendingFarmers", getPendingFarmerCount());
        request.setAttribute("verifiedFarmers", getVerifiedFarmerCount());
        request.setAttribute("rejectedFarmers", getRejectedFarmerCount());
        request.setAttribute("pendingProducts", getPendingProductCount());
    }

    private void setFarmerDefaultValues(HttpServletRequest request) {
        request.setAttribute("totalProducts", 0);
        request.setAttribute("activeProducts", 0);
        request.setAttribute("lowStockProducts", 0);
        request.setAttribute("pendingOrders", 0);
        request.setAttribute("acceptedOrders", 0);
        request.setAttribute("deliveredOrders", 0);
        request.setAttribute("totalSales", 0.0);
        request.setAttribute("averageRating", 0.0);
        request.setAttribute("reviewCount", 0);
    }

    private int getFarmerTotalProducts(int farmerId) {

        String sql = "SELECT COUNT(*) AS count_value FROM products WHERE farmer_id = ?";

        return getIntValue(sql, farmerId);
    }

    private int getFarmerActiveProducts(int farmerId) {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM products "
                + "WHERE farmer_id = ? AND status = 'ACTIVE'";

        return getIntValue(sql, farmerId);
    }

    private int getFarmerLowStockProducts(int farmerId) {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND quantity <= reorder_level";

        return getIntValue(sql, farmerId);
    }

    private int getFarmerOrdersByStatus(int farmerId, String status) {

        String sql = "SELECT COUNT(DISTINCT oi.order_id) AS count_value "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND o.order_status = ?";

        return getIntValue(sql, farmerId, status);
    }

    private int getFarmerDeliveredOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT oi.order_id) AS count_value "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'";

        return getIntValue(sql, farmerId);
    }

    private double getFarmerTotalSales(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) AS double_value "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'";

        return getDoubleValue(sql, farmerId);
    }

    private double getFarmerAverageRating(int farmerId) {

        String sql = "SELECT IFNULL(AVG(rating), 0) AS double_value "
                + "FROM reviews "
                + "WHERE farmer_id = ? "
                + "AND status = 'VISIBLE'";

        return getDoubleValue(sql, farmerId);
    }

    private int getFarmerReviewCount(int farmerId) {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM reviews "
                + "WHERE farmer_id = ? "
                + "AND status = 'VISIBLE'";

        return getIntValue(sql, farmerId);
    }

    private int getBuyerTotalOrders(int buyerId) {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM orders "
                + "WHERE buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    private int getBuyerOrdersByStatus(int buyerId, String status) {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = ?";

        return getIntValue(sql, buyerId, status);
    }

    private int getBuyerCartItemCount(int buyerId) {

        String sql = "SELECT COUNT(ci.cart_item_id) AS count_value "
                + "FROM carts c "
                + "JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "WHERE c.buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    private double getBuyerTotalSpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) AS double_value "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getDoubleValue(sql, buyerId);
    }

    private int getDeliveryCountByStatus(int deliveryOfficerId, String status) {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "AND delivery_status = ?";

        return getIntValue(sql, deliveryOfficerId, status);
    }

    private int getPendingFarmerCount() {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM farmers "
                + "WHERE verification_status = 'PENDING'";

        return getIntValue(sql);
    }

    private int getVerifiedFarmerCount() {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM farmers "
                + "WHERE verification_status = 'VERIFIED'";

        return getIntValue(sql);
    }

    private int getRejectedFarmerCount() {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM farmers "
                + "WHERE verification_status = 'REJECTED'";

        return getIntValue(sql);
    }

    private int getPendingProductCount() {

        String sql = "SELECT COUNT(*) AS count_value "
                + "FROM products "
                + "WHERE status = 'PENDING'";

        return getIntValue(sql);
    }

    private int getIntValue(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("count_value");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private double getDoubleValue(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("double_value");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private void setParameters(PreparedStatement ps, Object... params)
            throws Exception {

        if (params == null) {
            return;
        }

        for (int i = 0; i < params.length; i++) {

            Object value = params[i];

            if (value instanceof Integer) {
                ps.setInt(i + 1, (Integer) value);

            } else if (value instanceof Double) {
                ps.setDouble(i + 1, (Double) value);

            } else {
                ps.setString(i + 1, String.valueOf(value));
            }
        }
    }

    private int getSessionInt(HttpSession session, String name) {

        try {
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