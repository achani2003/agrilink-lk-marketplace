package com.agrilink.service;

import com.agrilink.dao.AdminDAO;
import com.agrilink.dao.BuyerDAO;
import com.agrilink.dao.FarmerDAO;

import java.util.HashMap;
import java.util.Map;

public class ReportService {

    private final AdminDAO adminDAO;
    private final FarmerDAO farmerDAO;
    private final BuyerDAO buyerDAO;

    public ReportService() {
        adminDAO = new AdminDAO();
        farmerDAO = new FarmerDAO();
        buyerDAO = new BuyerDAO();
    }

    /* =========================
       ADMIN DASHBOARD REPORT
       ========================= */

    public Map<String, Object> getAdminDashboardReport() {

        Map<String, Object> report = new HashMap<String, Object>();

        report.put("totalFarmers", adminDAO.getTotalFarmers());
        report.put("totalBuyers", adminDAO.getTotalBuyers());
        report.put("totalProducts", adminDAO.getTotalProducts());
        report.put("activeProducts", adminDAO.getActiveProducts());
        report.put("lowStockProducts", adminDAO.getLowStockProducts());

        report.put("totalOrders", adminDAO.getTotalOrders());
        report.put("pendingOrders", adminDAO.getPendingOrders());
        report.put("completedOrders", adminDAO.getCompletedOrders());

        report.put("monthlyRevenue", adminDAO.getMonthlyRevenue());
        report.put("todayRevenue", adminDAO.getTodayRevenue());

        return report;
    }

    /* =========================
       ADMIN CHART / REPORT PAGE
       ========================= */

    public Map<String, Object> getAdminChartReport(String dateFrom, String dateTo) {

        Map<String, Object> report = new HashMap<String, Object>();

        report.put("totalRevenue", adminDAO.getTotalRevenue(dateFrom, dateTo));
        report.put("monthlyRevenue", adminDAO.getMonthlyRevenue());
        report.put("todayRevenue", adminDAO.getTodayRevenue());

        report.put("monthlySalesLabels", adminDAO.getMonthlySalesLabels(dateFrom, dateTo));
        report.put("monthlySalesData", adminDAO.getMonthlySalesData(dateFrom, dateTo));

        report.put("categoryLabels", adminDAO.getCategoryLabels());
        report.put("categoryProductData", adminDAO.getCategoryProductData());

        report.put("orderStatusLabels", adminDAO.getOrderStatusLabels());
        report.put("orderStatusData", adminDAO.getOrderStatusData());

        /*
         * Your AdminDAO has:
         * getTopProductLabels()
         * getTopProductData()
         *
         * Not:
         * getTopProductLabels(dateFrom, dateTo)
         * getTopProductData(dateFrom, dateTo)
         */
        report.put("topProductLabels", adminDAO.getTopProductLabels());
        report.put("topProductData", adminDAO.getTopProductData());

        return report;
    }

    /* =========================
       FARMER DASHBOARD REPORT
       ========================= */

    public Map<String, Object> getFarmerDashboardReport(int farmerId) {

        Map<String, Object> report = new HashMap<String, Object>();

        if (farmerId <= 0) {
            return report;
        }

        report.put("myProducts", farmerDAO.getMyProducts(farmerId));
        report.put("activeProducts", farmerDAO.getActiveProducts(farmerId));
        report.put("lowStockProducts", farmerDAO.getLowStockProducts(farmerId));

        report.put("totalOrders", farmerDAO.getTotalOrders(farmerId));
        report.put("pendingOrders", farmerDAO.getPendingOrders(farmerId));
        report.put("completedOrders", farmerDAO.getCompletedOrders(farmerId));

        report.put("todayIncome", farmerDAO.getTodayIncome(farmerId));
        report.put("monthlyIncome", farmerDAO.getMonthlyIncome(farmerId));
        report.put("totalIncome", farmerDAO.getTotalIncome(farmerId));

        return report;
    }

    /* =========================
       FARMER INCOME REPORT
       ========================= */

    public Map<String, Object> getFarmerIncomeReport(int farmerId,
                                                     String dateFrom,
                                                     String dateTo) {

        Map<String, Object> report = new HashMap<String, Object>();

        if (farmerId <= 0) {
            return report;
        }

        report.put("totalIncome", farmerDAO.getTotalIncome(farmerId, dateFrom, dateTo));
        report.put("monthlyIncome", farmerDAO.getMonthlyIncome(farmerId));
        report.put("todayIncome", farmerDAO.getTodayIncome(farmerId));
        report.put("averageOrderIncome", farmerDAO.getAverageOrderIncome(farmerId, dateFrom, dateTo));

        report.put("totalOrders", farmerDAO.getTotalOrders(farmerId));
        report.put("completedOrders", farmerDAO.getCompletedOrders(farmerId, dateFrom, dateTo));
        report.put("pendingOrders", farmerDAO.getPendingOrders(farmerId));
        report.put("totalProductsSold", farmerDAO.getTotalProductsSold(farmerId, dateFrom, dateTo));

        report.put("monthlyIncomeLabels", farmerDAO.getMonthlyIncomeLabels(farmerId, dateFrom, dateTo));
        report.put("monthlyIncomeData", farmerDAO.getMonthlyIncomeData(farmerId, dateFrom, dateTo));

        report.put("topProductLabels", farmerDAO.getTopProductLabels(farmerId, dateFrom, dateTo));
        report.put("topProductData", farmerDAO.getTopProductData(farmerId, dateFrom, dateTo));

        report.put("orderStatusLabels", farmerDAO.getOrderStatusLabels(farmerId));
        report.put("orderStatusData", farmerDAO.getOrderStatusData(farmerId));

        return report;
    }

    /* =========================
       BUYER DASHBOARD REPORT
       ========================= */

    public Map<String, Object> getBuyerDashboardReport(int buyerId) {

        Map<String, Object> report = new HashMap<String, Object>();

        if (buyerId <= 0) {
            return report;
        }

        report.put("totalOrders", buyerDAO.getTotalOrders(buyerId));
        report.put("pendingOrders", buyerDAO.getPendingOrders(buyerId));
        report.put("completedOrders", buyerDAO.getCompletedOrders(buyerId));
        report.put("cartItems", buyerDAO.getCartItemCount(buyerId));

        report.put("totalSpent", buyerDAO.getTotalSpent(buyerId));
        report.put("monthlySpent", buyerDAO.getMonthlySpent(buyerId));

        return report;
    }
}