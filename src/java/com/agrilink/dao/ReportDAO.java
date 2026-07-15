package com.agrilink.dao;

import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ReportDAO {

    /* =========================
       ADMIN DASHBOARD COUNTS
       ========================= */

    public int getTotalFarmers() {
        return getIntValue("SELECT COUNT(*) FROM farmers");
    }

    public int getVerifiedFarmers() {
        return getIntValue("SELECT COUNT(*) FROM farmers WHERE verification_status = 'VERIFIED'");
    }

    public int getPendingFarmers() {
        return getIntValue("SELECT COUNT(*) FROM farmers WHERE verification_status = 'PENDING'");
    }

    public int getTotalBuyers() {
        return getIntValue("SELECT COUNT(*) FROM buyers");
    }

    public int getTotalProducts() {
        return getIntValue("SELECT COUNT(*) FROM products");
    }

    public int getActiveProducts() {
        return getIntValue("SELECT COUNT(*) FROM products WHERE status = 'ACTIVE'");
    }

    public int getPendingProducts() {
        return getIntValue("SELECT COUNT(*) FROM products WHERE status = 'PENDING'");
    }

    public int getOutOfStockProducts() {
        return getIntValue("SELECT COUNT(*) FROM products WHERE status = 'OUT_OF_STOCK' OR quantity <= 0");
    }

    public int getLowStockProducts() {
        return getIntValue("SELECT COUNT(*) FROM products WHERE quantity <= reorder_level");
    }

    public int getTotalOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders");
    }

    public int getPendingOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'PENDING'");
    }

    public int getAcceptedOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'ACCEPTED'");
    }

    public int getCompletedOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'DELIVERED'");
    }

    public int getCancelledOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'CANCELLED'");
    }

    public int getRejectedOrders() {
        return getIntValue("SELECT COUNT(*) FROM orders WHERE order_status = 'REJECTED'");
    }

    public int getTodayOrders() {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE DATE(created_at) = CURDATE()";

        return getIntValue(sql);
    }

    public int getMonthlyOrders() {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getIntValue(sql);
    }

    /* =========================
       ADMIN REVENUE
       ========================= */

    public double getTotalRevenue() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED'";

        return getDoubleValue(sql);
    }

    public double getTotalRevenue(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(SUM(grand_total), 0) ");
        sql.append("FROM orders ");
        sql.append("WHERE order_status = 'DELIVERED' ");

        appendDateFilter(sql, params, "created_at", dateFrom, dateTo);

        return getDoubleValue(sql.toString(), params);
    }

    public double getTodayRevenue() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED' "
                + "AND DATE(created_at) = CURDATE()";

        return getDoubleValue(sql);
    }

    public double getMonthlyRevenue() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE order_status = 'DELIVERED' "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql);
    }

    public double getPendingPaymentAmount() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE payment_status = 'PENDING'";

        return getDoubleValue(sql);
    }

    public double getPaidPaymentAmount() {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE payment_status = 'PAID'";

        return getDoubleValue(sql);
    }

    /* =========================
       ADMIN REPORT MAPS
       ========================= */

    public Map<String, Object> getAdminDashboardReport() {

        Map<String, Object> report = new HashMap<String, Object>();

        report.put("totalFarmers", getTotalFarmers());
        report.put("verifiedFarmers", getVerifiedFarmers());
        report.put("pendingFarmers", getPendingFarmers());

        report.put("totalBuyers", getTotalBuyers());

        report.put("totalProducts", getTotalProducts());
        report.put("activeProducts", getActiveProducts());
        report.put("pendingProducts", getPendingProducts());
        report.put("lowStockProducts", getLowStockProducts());
        report.put("outOfStockProducts", getOutOfStockProducts());

        report.put("totalOrders", getTotalOrders());
        report.put("pendingOrders", getPendingOrders());
        report.put("acceptedOrders", getAcceptedOrders());
        report.put("completedOrders", getCompletedOrders());
        report.put("cancelledOrders", getCancelledOrders());
        report.put("todayOrders", getTodayOrders());
        report.put("monthlyOrders", getMonthlyOrders());

        report.put("totalRevenue", getTotalRevenue());
        report.put("todayRevenue", getTodayRevenue());
        report.put("monthlyRevenue", getMonthlyRevenue());

        return report;
    }

    public Map<String, Object> getAdminChartReport(String dateFrom, String dateTo) {

        Map<String, Object> report = new HashMap<String, Object>();

        report.put("totalRevenue", getTotalRevenue(dateFrom, dateTo));
        report.put("todayRevenue", getTodayRevenue());
        report.put("monthlyRevenue", getMonthlyRevenue());

        report.put("monthlySalesLabels", getMonthlySalesLabels(dateFrom, dateTo));
        report.put("monthlySalesData", getMonthlySalesData(dateFrom, dateTo));

        report.put("categoryLabels", getCategoryLabels());
        report.put("categoryProductData", getCategoryProductData());

        report.put("orderStatusLabels", getOrderStatusLabels());
        report.put("orderStatusData", getOrderStatusData());

        report.put("paymentStatusLabels", getPaymentStatusLabels());
        report.put("paymentStatusData", getPaymentStatusData());

        report.put("topProductLabels", getTopProductLabels(dateFrom, dateTo));
        report.put("topProductData", getTopProductData(dateFrom, dateTo));

        return report;
    }

    /* =========================
       FARMER REPORT COUNTS
       ========================= */

    public int getFarmerTotalProducts(int farmerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ?";

        return getIntValue(sql, farmerId);
    }

    public int getFarmerActiveProducts(int farmerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND status = 'ACTIVE'";

        return getIntValue(sql, farmerId);
    }

    public int getFarmerLowStockProducts(int farmerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM products "
                + "WHERE farmer_id = ? "
                + "AND quantity <= reorder_level";

        return getIntValue(sql, farmerId);
    }

    public int getFarmerTotalOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ?";

        return getIntValue(sql, farmerId);
    }

    public int getFarmerPendingOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status IN ('PENDING','ACCEPTED','PACKING','READY_FOR_DELIVERY','OUT_FOR_DELIVERY')";

        return getIntValue(sql, farmerId);
    }

    public int getFarmerCompletedOrders(int farmerId) {

        String sql = "SELECT COUNT(DISTINCT o.order_id) "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'";

        return getIntValue(sql, farmerId);
    }

    public int getFarmerCompletedOrders(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT COUNT(DISTINCT o.order_id) ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        return getIntValue(sql.toString(), params);
    }

    public int getFarmerTotalProductsSold(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(SUM(oi.quantity), 0) ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        return getIntValue(sql.toString(), params);
    }

    /* =========================
       FARMER INCOME
       ========================= */

    public double getFarmerTotalIncome(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "INNER JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'";

        return getDoubleValue(sql, farmerId);
    }

    public double getFarmerTotalIncome(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(SUM(oi.total_price), 0) ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        return getDoubleValue(sql.toString(), params);
    }

    public double getFarmerTodayIncome(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "INNER JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED' "
                + "AND DATE(o.created_at) = CURDATE()";

        return getDoubleValue(sql, farmerId);
    }

    public double getFarmerMonthlyIncome(int farmerId) {

        String sql = "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "INNER JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE p.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED' "
                + "AND MONTH(o.created_at) = MONTH(CURDATE()) "
                + "AND YEAR(o.created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql, farmerId);
    }

    public double getFarmerAverageOrderIncome(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT IFNULL(AVG(order_total), 0) ");
        sql.append("FROM ( ");
        sql.append("SELECT o.order_id, SUM(oi.total_price) AS order_total ");
        sql.append("FROM orders o ");
        sql.append("INNER JOIN order_items oi ON o.order_id = oi.order_id ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY o.order_id ");
        sql.append(") x");

        return getDoubleValue(sql.toString(), params);
    }

    public Map<String, Object> getFarmerDashboardReport(int farmerId) {

        Map<String, Object> report = new HashMap<String, Object>();

        if (farmerId <= 0) {
            return report;
        }

        report.put("myProducts", getFarmerTotalProducts(farmerId));
        report.put("activeProducts", getFarmerActiveProducts(farmerId));
        report.put("lowStockProducts", getFarmerLowStockProducts(farmerId));

        report.put("totalOrders", getFarmerTotalOrders(farmerId));
        report.put("pendingOrders", getFarmerPendingOrders(farmerId));
        report.put("completedOrders", getFarmerCompletedOrders(farmerId));

        report.put("todayIncome", getFarmerTodayIncome(farmerId));
        report.put("monthlyIncome", getFarmerMonthlyIncome(farmerId));
        report.put("totalIncome", getFarmerTotalIncome(farmerId));

        return report;
    }

    public Map<String, Object> getFarmerIncomeReport(int farmerId,
                                                     String dateFrom,
                                                     String dateTo) {

        Map<String, Object> report = new HashMap<String, Object>();

        if (farmerId <= 0) {
            return report;
        }

        report.put("totalIncome", getFarmerTotalIncome(farmerId, dateFrom, dateTo));
        report.put("monthlyIncome", getFarmerMonthlyIncome(farmerId));
        report.put("todayIncome", getFarmerTodayIncome(farmerId));
        report.put("averageOrderIncome", getFarmerAverageOrderIncome(farmerId, dateFrom, dateTo));

        report.put("totalOrders", getFarmerTotalOrders(farmerId));
        report.put("completedOrders", getFarmerCompletedOrders(farmerId, dateFrom, dateTo));
        report.put("pendingOrders", getFarmerPendingOrders(farmerId));
        report.put("totalProductsSold", getFarmerTotalProductsSold(farmerId, dateFrom, dateTo));

        report.put("monthlyIncomeLabels", getFarmerMonthlyIncomeLabels(farmerId, dateFrom, dateTo));
        report.put("monthlyIncomeData", getFarmerMonthlyIncomeData(farmerId, dateFrom, dateTo));

        report.put("topProductLabels", getFarmerTopProductLabels(farmerId, dateFrom, dateTo));
        report.put("topProductData", getFarmerTopProductData(farmerId, dateFrom, dateTo));

        report.put("orderStatusLabels", getFarmerOrderStatusLabels(farmerId));
        report.put("orderStatusData", getFarmerOrderStatusData(farmerId));

        return report;
    }

    /* =========================
       BUYER REPORT
       ========================= */

    public int getBuyerTotalOrders(int buyerId) {

        String sql = "SELECT COUNT(*) FROM orders WHERE buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    public int getBuyerPendingOrders(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status IN ('PENDING','ACCEPTED','PACKING','READY_FOR_DELIVERY','OUT_FOR_DELIVERY')";

        return getIntValue(sql, buyerId);
    }

    public int getBuyerCompletedOrders(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getIntValue(sql, buyerId);
    }

    public int getBuyerCartItems(int buyerId) {

        String sql = "SELECT COUNT(*) "
                + "FROM carts c "
                + "INNER JOIN cart_items ci ON c.cart_id = ci.cart_id "
                + "WHERE c.buyer_id = ?";

        return getIntValue(sql, buyerId);
    }

    public double getBuyerTotalSpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED'";

        return getDoubleValue(sql, buyerId);
    }

    public double getBuyerMonthlySpent(int buyerId) {

        String sql = "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "AND order_status = 'DELIVERED' "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND YEAR(created_at) = YEAR(CURDATE())";

        return getDoubleValue(sql, buyerId);
    }

    public Map<String, Object> getBuyerDashboardReport(int buyerId) {

        Map<String, Object> report = new HashMap<String, Object>();

        if (buyerId <= 0) {
            return report;
        }

        report.put("totalOrders", getBuyerTotalOrders(buyerId));
        report.put("pendingOrders", getBuyerPendingOrders(buyerId));
        report.put("completedOrders", getBuyerCompletedOrders(buyerId));
        report.put("cartItems", getBuyerCartItems(buyerId));

        report.put("totalSpent", getBuyerTotalSpent(buyerId));
        report.put("monthlySpent", getBuyerMonthlySpent(buyerId));

        return report;
    }

    /* =========================
       ADMIN CHART DATA
       ========================= */

    public String getMonthlySalesLabels() {
        return getMonthlySalesLabels(null, null);
    }

    public String getMonthlySalesData() {
        return getMonthlySalesData(null, null);
    }

    public String getMonthlySalesLabels(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(grand_total), 0) AS value ");
        sql.append("FROM orders ");
        sql.append("WHERE order_status = 'DELIVERED' ");

        appendDateFilter(sql, params, "created_at", dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonLabels(sql.toString(), params);
    }

    public String getMonthlySalesData(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(grand_total), 0) AS value ");
        sql.append("FROM orders ");
        sql.append("WHERE order_status = 'DELIVERED' ");

        appendDateFilter(sql, params, "created_at", dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonValues(sql.toString(), params);
    }

    public String getCategoryLabels() {

        String sql = "SELECT c.category_name AS label, COUNT(p.product_id) AS value "
                + "FROM categories c "
                + "LEFT JOIN products p ON c.category_id = p.category_id "
                + "GROUP BY c.category_id, c.category_name "
                + "ORDER BY c.category_name ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getCategoryProductData() {

        String sql = "SELECT c.category_name AS label, COUNT(p.product_id) AS value "
                + "FROM categories c "
                + "LEFT JOIN products p ON c.category_id = p.category_id "
                + "GROUP BY c.category_id, c.category_name "
                + "ORDER BY c.category_name ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getOrderStatusLabels() {

        String sql = "SELECT order_status AS label, COUNT(*) AS value "
                + "FROM orders "
                + "GROUP BY order_status "
                + "ORDER BY order_status ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getOrderStatusData() {

        String sql = "SELECT order_status AS label, COUNT(*) AS value "
                + "FROM orders "
                + "GROUP BY order_status "
                + "ORDER BY order_status ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getPaymentStatusLabels() {

        String sql = "SELECT payment_status AS label, COUNT(*) AS value "
                + "FROM orders "
                + "GROUP BY payment_status "
                + "ORDER BY payment_status ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getPaymentStatusData() {

        String sql = "SELECT payment_status AS label, COUNT(*) AS value "
                + "FROM orders "
                + "GROUP BY payment_status "
                + "ORDER BY payment_status ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getTopProductLabels() {
        return getTopProductLabels(null, null);
    }

    public String getTopProductData() {
        return getTopProductData(null, null);
    }

    public String getTopProductLabels(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE o.order_status = 'DELIVERED' ");

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY p.product_id, p.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 5");

        return getJsonLabels(sql.toString(), params);
    }

    public String getTopProductData(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE o.order_status = 'DELIVERED' ");

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY p.product_id, p.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 5");

        return getJsonValues(sql.toString(), params);
    }

    /* =========================
       FARMER CHART DATA
       ========================= */

    public String getFarmerMonthlyIncomeLabels(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(o.created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS value ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(o.created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonLabels(sql.toString(), params);
    }

    public String getFarmerMonthlyIncomeData(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT DATE_FORMAT(o.created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS value ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(o.created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getJsonValues(sql.toString(), params);
    }

    public String getFarmerTopProductLabels(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY p.product_id, p.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 5");

        return getJsonLabels(sql.toString(), params);
    }

    public String getFarmerTopProductData(int farmerId, String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN products p ON oi.product_id = p.product_id ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.farmer_id = ? ");
        sql.append("AND o.order_status = 'DELIVERED' ");

        params.add(farmerId);

        appendDateFilter(sql, params, "o.created_at", dateFrom, dateTo);

        sql.append("GROUP BY p.product_id, p.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 5");

        return getJsonValues(sql.toString(), params);
    }

    public String getFarmerOrderStatusLabels(int farmerId) {

        String sql = "SELECT o.order_status AS label, COUNT(DISTINCT o.order_id) AS value "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "GROUP BY o.order_status "
                + "ORDER BY o.order_status ASC";

        List<Object> params = new ArrayList<Object>();
        params.add(farmerId);

        return getJsonLabels(sql, params);
    }

    public String getFarmerOrderStatusData(int farmerId) {

        String sql = "SELECT o.order_status AS label, COUNT(DISTINCT o.order_id) AS value "
                + "FROM orders o "
                + "INNER JOIN order_items oi ON o.order_id = oi.order_id "
                + "INNER JOIN products p ON oi.product_id = p.product_id "
                + "WHERE p.farmer_id = ? "
                + "GROUP BY o.order_status "
                + "ORDER BY o.order_status ASC";

        List<Object> params = new ArrayList<Object>();
        params.add(farmerId);

        return getJsonValues(sql, params);
    }

    /* =========================
       HELPER METHODS
       ========================= */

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

    private int getIntValue(String sql, List<Object> params) {

        int value = 0;

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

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

    private double getDoubleValue(String sql, List<Object> params) {

        double value = 0;

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            setParameters(ps, params);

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

    private void appendDateFilter(StringBuilder sql,
                                  List<Object> params,
                                  String columnName,
                                  String dateFrom,
                                  String dateTo) {

        if (!isEmpty(dateFrom)) {
            sql.append("AND DATE(").append(columnName).append(") >= ? ");
            params.add(dateFrom.trim());
        }

        if (!isEmpty(dateTo)) {
            sql.append("AND DATE(").append(columnName).append(") <= ? ");
            params.add(dateTo.trim());
        }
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