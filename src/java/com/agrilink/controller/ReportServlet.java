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

@WebServlet(name = "ReportServlet", urlPatterns = {"/report", "/ReportServlet"})
public class ReportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isReportAccessUser(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "dashboard";
        }

        switch (action) {

            case "dashboard":
            case "summary":
                showDashboardReport(request, response);
                break;

            case "sales":
                showSalesReport(request, response);
                break;

            case "orders":
                showOrdersReport(request, response);
                break;

            case "products":
                showProductsReport(request, response);
                break;

            case "farmers":
                showFarmersReport(request, response);
                break;

            case "buyers":
                showBuyersReport(request, response);
                break;

            case "payments":
                showPaymentsReport(request, response);
                break;

            case "deliveries":
                showDeliveriesReport(request, response);
                break;

            case "reviews":
                showReviewsReport(request, response);
                break;

            case "ai":
            case "aiInsights":
                showAIReport(request, response);
                break;

            case "farmer":
            case "farmerReport":
                showFarmerReport(request, response);
                break;

            case "buyer":
            case "buyerReport":
                showBuyerReport(request, response);
                break;

            case "delivery":
            case "deliveryReport":
                showDeliveryOfficerReport(request, response);
                break;

            default:
                showDashboardReport(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        doGet(request, response);
    }

    private void showDashboardReport(HttpServletRequest request,
                                     HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);

        if ("FARMER".equals(role)) {
            showFarmerReport(request, response);
            return;
        }

        if ("BUYER".equals(role)) {
            showBuyerReport(request, response);
            return;
        }

        if ("DELIVERY_OFFICER".equals(role)) {
            showDeliveryOfficerReport(request, response);
            return;
        }

        if (!isAdminOrOfficerRole(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String dateFrom = getDateParameter(request, "dateFrom");
        String dateTo = getDateParameter(request, "dateTo");

        setDateAttributes(request, dateFrom, dateTo);

        request.setAttribute("totalUsers", getCount(
                "SELECT COUNT(*) FROM users"));

        request.setAttribute("totalFarmers", getCount(
                "SELECT COUNT(*) FROM farmers"));

        request.setAttribute("totalBuyers", getCount(
                "SELECT COUNT(*) FROM buyers"));

        request.setAttribute("totalProducts", getCount(
                "SELECT COUNT(*) FROM products"));

        request.setAttribute("activeProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE status = 'ACTIVE'"));

        request.setAttribute("lowStockProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE quantity <= reorder_level"));

        request.setAttribute("pendingFarmers", getCount(
                "SELECT COUNT(*) FROM farmers WHERE verification_status = 'PENDING'"));

        request.setAttribute("pendingProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE status = 'PENDING'"));

        request.setAttribute("totalOrders", getReportCount(
                "orders",
                "created_at",
                dateFrom,
                dateTo));

        request.setAttribute("pendingOrders", getReportCountWhere(
                "orders",
                "created_at",
                "order_status = 'PENDING'",
                dateFrom,
                dateTo));

        request.setAttribute("deliveredOrders", getReportCountWhere(
                "orders",
                "created_at",
                "order_status = 'DELIVERED'",
                dateFrom,
                dateTo));

        request.setAttribute("cancelledOrders", getReportCountWhere(
                "orders",
                "created_at",
                "order_status = 'CANCELLED'",
                dateFrom,
                dateTo));

        request.setAttribute("totalRevenue", getReportSum(
                "orders",
                "grand_total",
                "created_at",
                "order_status <> 'CANCELLED'",
                dateFrom,
                dateTo));

        request.setAttribute("paidAmount", getReportSum(
                "payments",
                "amount",
                "created_at",
                "payment_status = 'PAID'",
                dateFrom,
                dateTo));

        List<Map<String, Object>> monthlySalesList = getMonthlySalesList(dateFrom, dateTo);
        List<Map<String, Object>> topProductList = getTopProductList(dateFrom, dateTo);
        List<Map<String, Object>> orderStatusList = getOrderStatusList(dateFrom, dateTo);
        List<Map<String, Object>> paymentStatusList = getPaymentStatusList(dateFrom, dateTo);

        request.setAttribute("monthlySalesList", monthlySalesList);
        request.setAttribute("topProductList", topProductList);
        request.setAttribute("orderStatusList", orderStatusList);
        request.setAttribute("paymentStatusList", paymentStatusList);

        request.setAttribute("monthlySalesLabels", toJsonLabels(monthlySalesList, "label"));
        request.setAttribute("monthlySalesData", toJsonNumbers(monthlySalesList, "value"));

        request.setAttribute("topProductLabels", toJsonLabels(topProductList, "label"));
        request.setAttribute("topProductData", toJsonNumbers(topProductList, "value"));

        request.setAttribute("orderStatusLabels", toJsonLabels(orderStatusList, "label"));
        request.setAttribute("orderStatusData", toJsonNumbers(orderStatusList, "value"));

        request.setAttribute("paymentStatusLabels", toJsonLabels(paymentStatusList, "label"));
        request.setAttribute("paymentStatusData", toJsonNumbers(paymentStatusList, "value"));

        String recentOrderSql = "SELECT o.order_id AS orderId, "
                + "o.order_no AS orderNo, "
                + "o.grand_total AS grandTotal, "
                + "o.payment_status AS paymentStatus, "
                + "o.order_status AS orderStatus, "
                + "o.created_at AS createdAt, "
                + "u.full_name AS buyerName "
                + "FROM orders o "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "JOIN users u ON b.user_id = u.user_id "
                + "ORDER BY o.created_at DESC "
                + "LIMIT 10";

        request.setAttribute("recentOrders", getList(recentOrderSql));

        forwardReportPage(request, response, "dashboard");
    }

    private void showSalesReport(HttpServletRequest request,
                                 HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String dateFrom = getDateParameter(request, "dateFrom");
        String dateTo = getDateParameter(request, "dateTo");

        setDateAttributes(request, dateFrom, dateTo);

        StringBuilder summarySql = new StringBuilder();

        summarySql.append("SELECT ");
        summarySql.append("COUNT(*) AS totalOrders, ");
        summarySql.append("IFNULL(SUM(total_amount), 0) AS totalAmount, ");
        summarySql.append("IFNULL(SUM(delivery_fee), 0) AS totalDeliveryFee, ");
        summarySql.append("IFNULL(SUM(discount), 0) AS totalDiscount, ");
        summarySql.append("IFNULL(SUM(grand_total), 0) AS totalRevenue, ");
        summarySql.append("IFNULL(AVG(grand_total), 0) AS averageOrderValue ");
        summarySql.append("FROM orders ");
        summarySql.append("WHERE order_status <> 'CANCELLED' ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(summarySql, "created_at", params, dateFrom, dateTo);

        request.setAttribute("salesSummary", getSingleRow(summarySql.toString(), params.toArray()));

        List<Map<String, Object>> dailySalesList = getDailySalesList(dateFrom, dateTo);
        List<Map<String, Object>> monthlySalesList = getMonthlySalesList(dateFrom, dateTo);
        List<Map<String, Object>> topProductList = getTopProductList(dateFrom, dateTo);
        List<Map<String, Object>> categorySalesList = getCategorySalesList(dateFrom, dateTo);
        List<Map<String, Object>> farmerSalesList = getFarmerSalesList(dateFrom, dateTo);

        request.setAttribute("dailySalesList", dailySalesList);
        request.setAttribute("monthlySalesList", monthlySalesList);
        request.setAttribute("topProductList", topProductList);
        request.setAttribute("categorySalesList", categorySalesList);
        request.setAttribute("farmerSalesList", farmerSalesList);

        request.setAttribute("dailySalesLabels", toJsonLabels(dailySalesList, "label"));
        request.setAttribute("dailySalesData", toJsonNumbers(dailySalesList, "value"));

        request.setAttribute("monthlySalesLabels", toJsonLabels(monthlySalesList, "label"));
        request.setAttribute("monthlySalesData", toJsonNumbers(monthlySalesList, "value"));

        request.setAttribute("topProductLabels", toJsonLabels(topProductList, "label"));
        request.setAttribute("topProductData", toJsonNumbers(topProductList, "value"));

        request.setAttribute("categorySalesLabels", toJsonLabels(categorySalesList, "label"));
        request.setAttribute("categorySalesData", toJsonNumbers(categorySalesList, "value"));

        forwardReportPage(request, response, "sales");
    }

    private void showOrdersReport(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String dateFrom = getDateParameter(request, "dateFrom");
        String dateTo = getDateParameter(request, "dateTo");
        String status = request.getParameter("status");

        setDateAttributes(request, dateFrom, dateTo);

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT o.order_id AS orderId, ");
        sql.append("o.order_no AS orderNo, ");
        sql.append("o.buyer_id AS buyerId, ");
        sql.append("o.total_amount AS totalAmount, ");
        sql.append("o.delivery_fee AS deliveryFee, ");
        sql.append("o.discount, ");
        sql.append("o.grand_total AS grandTotal, ");
        sql.append("o.payment_method AS paymentMethod, ");
        sql.append("o.payment_status AS paymentStatus, ");
        sql.append("o.order_status AS orderStatus, ");
        sql.append("o.district, ");
        sql.append("o.city, ");
        sql.append("o.created_at AS createdAt, ");
        sql.append("u.full_name AS buyerName, ");
        sql.append("u.email AS buyerEmail, ");
        sql.append("u.phone AS buyerPhone ");
        sql.append("FROM orders o ");
        sql.append("JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("JOIN users u ON b.user_id = u.user_id ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        appendDateFilter(sql, "o.created_at", params, dateFrom, dateTo);

        if (!isEmpty(status) && !"ALL".equalsIgnoreCase(status)) {
            status = normalizeOrderStatus(status);
            sql.append("AND o.order_status = ? ");
            params.add(status);
            request.setAttribute("selectedStatus", status);
        }

        sql.append("ORDER BY o.created_at DESC");

        request.setAttribute("orderList", getList(sql.toString(), params.toArray()));
        request.setAttribute("orderStatusList", getOrderStatusList(dateFrom, dateTo));

        forwardReportPage(request, response, "orders");
    }

    private void showProductsReport(HttpServletRequest request,
                                    HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        request.setAttribute("totalProducts", getCount(
                "SELECT COUNT(*) FROM products"));

        request.setAttribute("activeProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE status = 'ACTIVE'"));

        request.setAttribute("pendingProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE status = 'PENDING'"));

        request.setAttribute("blockedProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE status = 'BLOCKED'"));

        request.setAttribute("outOfStockProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE status = 'OUT_OF_STOCK'"));

        request.setAttribute("lowStockProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE quantity <= reorder_level"));

        String productStatusSql = "SELECT status AS label, "
                + "COUNT(*) AS value "
                + "FROM products "
                + "GROUP BY status "
                + "ORDER BY value DESC";

        String categoryStockSql = "SELECT c.category_name AS label, "
                + "COUNT(p.product_id) AS productCount, "
                + "IFNULL(SUM(p.quantity), 0) AS value "
                + "FROM categories c "
                + "LEFT JOIN products p ON c.category_id = p.category_id "
                + "GROUP BY c.category_id, c.category_name "
                + "ORDER BY value DESC";

        String lowStockSql = "SELECT p.product_id AS productId, "
                + "p.product_name AS productName, "
                + "p.quantity, "
                + "p.reorder_level AS reorderLevel, "
                + "p.unit_type AS unitType, "
                + "p.status, "
                + "c.category_name AS categoryName, "
                + "f.farm_name AS farmName, "
                + "u.full_name AS farmerName "
                + "FROM products p "
                + "JOIN categories c ON p.category_id = c.category_id "
                + "JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.quantity <= p.reorder_level "
                + "ORDER BY p.quantity ASC";

        String topSellingSql = "SELECT oi.product_id AS productId, "
                + "oi.product_name AS productName, "
                + "SUM(oi.quantity) AS totalQuantity, "
                + "SUM(oi.total_price) AS totalSales "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE o.order_status <> 'CANCELLED' "
                + "GROUP BY oi.product_id, oi.product_name "
                + "ORDER BY totalSales DESC "
                + "LIMIT 10";

        List<Map<String, Object>> productStatusList = getList(productStatusSql);
        List<Map<String, Object>> categoryStockList = getList(categoryStockSql);

        request.setAttribute("productStatusList", productStatusList);
        request.setAttribute("categoryStockList", categoryStockList);
        request.setAttribute("lowStockList", getList(lowStockSql));
        request.setAttribute("topSellingList", getList(topSellingSql));

        request.setAttribute("productStatusLabels", toJsonLabels(productStatusList, "label"));
        request.setAttribute("productStatusData", toJsonNumbers(productStatusList, "value"));

        request.setAttribute("categoryStockLabels", toJsonLabels(categoryStockList, "label"));
        request.setAttribute("categoryStockData", toJsonNumbers(categoryStockList, "value"));

        forwardReportPage(request, response, "products");
    }

    private void showFarmersReport(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        request.setAttribute("totalFarmers", getCount(
                "SELECT COUNT(*) FROM farmers"));

        request.setAttribute("verifiedFarmers", getCount(
                "SELECT COUNT(*) FROM farmers WHERE verification_status = 'VERIFIED'"));

        request.setAttribute("pendingFarmers", getCount(
                "SELECT COUNT(*) FROM farmers WHERE verification_status = 'PENDING'"));

        request.setAttribute("rejectedFarmers", getCount(
                "SELECT COUNT(*) FROM farmers WHERE verification_status = 'REJECTED'"));

        String farmerSql = "SELECT f.farmer_id AS farmerId, "
                + "f.farm_name AS farmName, "
                + "f.district, "
                + "f.city, "
                + "f.verification_status AS verificationStatus, "
                + "f.created_at AS createdAt, "
                + "u.full_name AS farmerName, "
                + "u.email, "
                + "u.phone, "
                + "(SELECT COUNT(*) FROM products p WHERE p.farmer_id = f.farmer_id) AS totalProducts, "
                + "(SELECT COUNT(*) FROM products p WHERE p.farmer_id = f.farmer_id AND p.status = 'ACTIVE') AS activeProducts, "
                + "(SELECT IFNULL(SUM(oi.total_price), 0) "
                + " FROM order_items oi "
                + " JOIN orders o ON oi.order_id = o.order_id "
                + " WHERE oi.farmer_id = f.farmer_id "
                + " AND o.order_status = 'DELIVERED') AS totalSales, "
                + "(SELECT IFNULL(AVG(r.rating), 0) "
                + " FROM reviews r "
                + " WHERE r.farmer_id = f.farmer_id "
                + " AND r.status = 'VISIBLE') AS averageRating "
                + "FROM farmers f "
                + "JOIN users u ON f.user_id = u.user_id "
                + "ORDER BY f.created_at DESC";

        String verificationSql = "SELECT verification_status AS label, "
                + "COUNT(*) AS value "
                + "FROM farmers "
                + "GROUP BY verification_status "
                + "ORDER BY value DESC";

        List<Map<String, Object>> verificationList = getList(verificationSql);

        request.setAttribute("farmerList", getList(farmerSql));
        request.setAttribute("verificationList", verificationList);
        request.setAttribute("verificationLabels", toJsonLabels(verificationList, "label"));
        request.setAttribute("verificationData", toJsonNumbers(verificationList, "value"));

        forwardReportPage(request, response, "farmers");
    }

    private void showBuyersReport(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        request.setAttribute("totalBuyers", getCount(
                "SELECT COUNT(*) FROM buyers"));

        request.setAttribute("activeBuyers", getCount(
                "SELECT COUNT(*) "
                + "FROM buyers b "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE u.status = 'ACTIVE'"));

        String buyerSql = "SELECT b.buyer_id AS buyerId, "
                + "b.district, "
                + "b.city, "
                + "b.address_line AS addressLine, "
                + "b.created_at AS createdAt, "
                + "u.full_name AS buyerName, "
                + "u.email, "
                + "u.phone, "
                + "u.status AS userStatus, "
                + "(SELECT COUNT(*) FROM orders o WHERE o.buyer_id = b.buyer_id) AS totalOrders, "
                + "(SELECT COUNT(*) FROM orders o WHERE o.buyer_id = b.buyer_id AND o.order_status = 'DELIVERED') AS deliveredOrders, "
                + "(SELECT IFNULL(SUM(o.grand_total), 0) "
                + " FROM orders o "
                + " WHERE o.buyer_id = b.buyer_id "
                + " AND o.order_status = 'DELIVERED') AS totalSpent "
                + "FROM buyers b "
                + "JOIN users u ON b.user_id = u.user_id "
                + "ORDER BY b.created_at DESC";

        String districtSql = "SELECT district AS label, "
                + "COUNT(*) AS value "
                + "FROM buyers "
                + "WHERE district IS NOT NULL AND district <> '' "
                + "GROUP BY district "
                + "ORDER BY value DESC";

        List<Map<String, Object>> districtList = getList(districtSql);

        request.setAttribute("buyerList", getList(buyerSql));
        request.setAttribute("districtList", districtList);
        request.setAttribute("districtLabels", toJsonLabels(districtList, "label"));
        request.setAttribute("districtData", toJsonNumbers(districtList, "value"));

        forwardReportPage(request, response, "buyers");
    }

    private void showPaymentsReport(HttpServletRequest request,
                                    HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String dateFrom = getDateParameter(request, "dateFrom");
        String dateTo = getDateParameter(request, "dateTo");
        String status = request.getParameter("status");

        setDateAttributes(request, dateFrom, dateTo);

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT p.payment_id AS paymentId, ");
        sql.append("p.order_id AS orderId, ");
        sql.append("p.payment_method AS paymentMethod, ");
        sql.append("p.amount, ");
        sql.append("p.transaction_reference AS transactionReference, ");
        sql.append("p.payment_status AS paymentStatus, ");
        sql.append("p.paid_at AS paidAt, ");
        sql.append("p.created_at AS createdAt, ");
        sql.append("o.order_no AS orderNo, ");
        sql.append("o.order_status AS orderStatus, ");
        sql.append("u.full_name AS buyerName ");
        sql.append("FROM payments p ");
        sql.append("JOIN orders o ON p.order_id = o.order_id ");
        sql.append("JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("JOIN users u ON b.user_id = u.user_id ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        appendDateFilter(sql, "p.created_at", params, dateFrom, dateTo);

        if (!isEmpty(status) && !"ALL".equalsIgnoreCase(status)) {
            status = normalizePaymentStatus(status);
            sql.append("AND p.payment_status = ? ");
            params.add(status);
            request.setAttribute("selectedStatus", status);
        }

        sql.append("ORDER BY p.created_at DESC");

        List<Map<String, Object>> paymentStatusList = getPaymentStatusList(dateFrom, dateTo);
        List<Map<String, Object>> paymentMethodList = getPaymentMethodList(dateFrom, dateTo);

        request.setAttribute("paymentList", getList(sql.toString(), params.toArray()));
        request.setAttribute("paymentStatusList", paymentStatusList);
        request.setAttribute("paymentMethodList", paymentMethodList);

        request.setAttribute("paymentStatusLabels", toJsonLabels(paymentStatusList, "label"));
        request.setAttribute("paymentStatusData", toJsonNumbers(paymentStatusList, "value"));

        request.setAttribute("paymentMethodLabels", toJsonLabels(paymentMethodList, "label"));
        request.setAttribute("paymentMethodData", toJsonNumbers(paymentMethodList, "value"));

        request.setAttribute("paidAmount", getReportSum(
                "payments",
                "amount",
                "created_at",
                "payment_status = 'PAID'",
                dateFrom,
                dateTo));

        forwardReportPage(request, response, "payments");
    }

    private void showDeliveriesReport(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String status = request.getParameter("status");

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT d.delivery_id AS deliveryId, ");
        sql.append("d.order_id AS orderId, ");
        sql.append("d.delivery_officer_id AS deliveryOfficerId, ");
        sql.append("d.delivery_status AS deliveryStatus, ");
        sql.append("d.pickup_address AS pickupAddress, ");
        sql.append("d.delivery_address AS deliveryAddress, ");
        sql.append("d.assigned_at AS assignedAt, ");
        sql.append("d.delivered_at AS deliveredAt, ");
        sql.append("d.created_at AS createdAt, ");
        sql.append("o.order_no AS orderNo, ");
        sql.append("o.grand_total AS grandTotal, ");
        sql.append("buyer_user.full_name AS buyerName, ");
        sql.append("officer_user.full_name AS officerName ");
        sql.append("FROM deliveries d ");
        sql.append("JOIN orders o ON d.order_id = o.order_id ");
        sql.append("JOIN buyers b ON o.buyer_id = b.buyer_id ");
        sql.append("JOIN users buyer_user ON b.user_id = buyer_user.user_id ");
        sql.append("LEFT JOIN delivery_officers dof ON d.delivery_officer_id = dof.delivery_officer_id ");
        sql.append("LEFT JOIN users officer_user ON dof.user_id = officer_user.user_id ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        if (!isEmpty(status) && !"ALL".equalsIgnoreCase(status)) {
            status = normalizeDeliveryStatus(status);
            sql.append("AND d.delivery_status = ? ");
            params.add(status);
            request.setAttribute("selectedStatus", status);
        }

        sql.append("ORDER BY d.created_at DESC");

        String statusSql = "SELECT delivery_status AS label, "
                + "COUNT(*) AS value "
                + "FROM deliveries "
                + "GROUP BY delivery_status "
                + "ORDER BY value DESC";

        List<Map<String, Object>> deliveryStatusList = getList(statusSql);

        request.setAttribute("deliveryList", getList(sql.toString(), params.toArray()));
        request.setAttribute("deliveryStatusList", deliveryStatusList);
        request.setAttribute("deliveryStatusLabels", toJsonLabels(deliveryStatusList, "label"));
        request.setAttribute("deliveryStatusData", toJsonNumbers(deliveryStatusList, "value"));

        forwardReportPage(request, response, "deliveries");
    }

    private void showReviewsReport(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        request.setAttribute("totalReviews", getCount(
                "SELECT COUNT(*) FROM reviews"));

        request.setAttribute("visibleReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE status = 'VISIBLE'"));

        request.setAttribute("hiddenReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE status = 'HIDDEN'"));

        request.setAttribute("averageRating", getDouble(
                "SELECT IFNULL(AVG(rating), 0) FROM reviews WHERE status = 'VISIBLE'"));

        String reviewSql = "SELECT r.review_id AS reviewId, "
                + "r.order_id AS orderId, "
                + "r.buyer_id AS buyerId, "
                + "r.farmer_id AS farmerId, "
                + "r.product_id AS productId, "
                + "r.rating, "
                + "r.review_text AS reviewText, "
                + "r.status, "
                + "r.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "p.product_name AS productName, "
                + "buyer_user.full_name AS buyerName, "
                + "farmer_user.full_name AS farmerName, "
                + "f.farm_name AS farmName "
                + "FROM reviews r "
                + "JOIN orders o ON r.order_id = o.order_id "
                + "JOIN buyers b ON r.buyer_id = b.buyer_id "
                + "JOIN users buyer_user ON b.user_id = buyer_user.user_id "
                + "JOIN farmers f ON r.farmer_id = f.farmer_id "
                + "JOIN users farmer_user ON f.user_id = farmer_user.user_id "
                + "LEFT JOIN products p ON r.product_id = p.product_id "
                + "ORDER BY r.created_at DESC";

        String ratingSql = "SELECT rating AS label, "
                + "COUNT(*) AS value "
                + "FROM reviews "
                + "WHERE status = 'VISIBLE' "
                + "GROUP BY rating "
                + "ORDER BY rating ASC";

        List<Map<String, Object>> ratingList = getList(ratingSql);

        request.setAttribute("reviewList", getList(reviewSql));
        request.setAttribute("ratingList", ratingList);
        request.setAttribute("ratingLabels", toJsonLabels(ratingList, "label"));
        request.setAttribute("ratingData", toJsonNumbers(ratingList, "value"));

        forwardReportPage(request, response, "reviews");
    }

    private void showAIReport(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        request.setAttribute("totalPredictions", getCount(
                "SELECT COUNT(*) FROM ai_predictions"));

        request.setAttribute("priceSuggestions", getCount(
                "SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'PRICE_SUGGESTION'"));

        request.setAttribute("demandPredictions", getCount(
                "SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'DEMAND_PREDICTION'"));

        request.setAttribute("lowStockAlerts", getCount(
                "SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'LOW_STOCK_ALERT'"));

        request.setAttribute("recommendations", getCount(
                "SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'PRODUCT_RECOMMENDATION'"));

        String aiSql = "SELECT prediction_id AS predictionId, "
                + "prediction_type AS predictionType, "
                + "entity_type AS entityType, "
                + "entity_id AS entityId, "
                + "prediction_message AS predictionMessage, "
                + "predicted_value AS predictedValue, "
                + "confidence_score AS confidenceScore, "
                + "created_at AS createdAt "
                + "FROM ai_predictions "
                + "ORDER BY created_at DESC";

        String typeSql = "SELECT prediction_type AS label, "
                + "COUNT(*) AS value "
                + "FROM ai_predictions "
                + "GROUP BY prediction_type "
                + "ORDER BY value DESC";

        String entitySql = "SELECT entity_type AS label, "
                + "COUNT(*) AS value "
                + "FROM ai_predictions "
                + "GROUP BY entity_type "
                + "ORDER BY value DESC";

        List<Map<String, Object>> typeList = getList(typeSql);
        List<Map<String, Object>> entityList = getList(entitySql);

        request.setAttribute("aiInsightList", getList(aiSql));
        request.setAttribute("predictionTypeList", typeList);
        request.setAttribute("entityTypeList", entityList);

        request.setAttribute("predictionTypeLabels", toJsonLabels(typeList, "label"));
        request.setAttribute("predictionTypeData", toJsonNumbers(typeList, "value"));

        request.setAttribute("entityTypeLabels", toJsonLabels(entityList, "label"));
        request.setAttribute("entityTypeData", toJsonNumbers(entityList, "value"));

        forwardReportPage(request, response, "ai");
    }

    private void showFarmerReport(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);
        int farmerId;

        if ("FARMER".equals(role)) {
            farmerId = getSessionInt(request.getSession(false), "farmerId");
        } else if (isAdminOrOfficerRole(role)) {
            farmerId = getIntParameter(request, "farmerId");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        if (farmerId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard?error=invalid_farmer");
            return;
        }

        String dateFrom = getDateParameter(request, "dateFrom");
        String dateTo = getDateParameter(request, "dateTo");

        setDateAttributes(request, dateFrom, dateTo);

        request.setAttribute("farmer", getFarmerInfo(farmerId));

        request.setAttribute("totalProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE farmer_id = ?",
                farmerId));

        request.setAttribute("activeProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE farmer_id = ? AND status = 'ACTIVE'",
                farmerId));

        request.setAttribute("lowStockProducts", getCount(
                "SELECT COUNT(*) FROM products WHERE farmer_id = ? AND quantity <= reorder_level",
                farmerId));

        request.setAttribute("totalOrders", getCount(
                "SELECT COUNT(DISTINCT order_id) FROM order_items WHERE farmer_id = ?",
                farmerId));

        request.setAttribute("deliveredItems", getCount(
                "SELECT COUNT(*) FROM order_items WHERE farmer_id = ? AND item_status = 'DELIVERED'",
                farmerId));

        request.setAttribute("totalSales", getDouble(
                "SELECT IFNULL(SUM(oi.total_price), 0) "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND o.order_status = 'DELIVERED'",
                farmerId));

        request.setAttribute("averageRating", getDouble(
                "SELECT IFNULL(AVG(rating), 0) "
                + "FROM reviews "
                + "WHERE farmer_id = ? AND status = 'VISIBLE'",
                farmerId));

        String salesByProductSql = "SELECT oi.product_name AS label, "
                + "SUM(oi.total_price) AS value, "
                + "SUM(oi.quantity) AS quantity "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "AND o.order_status <> 'CANCELLED' "
                + "GROUP BY oi.product_id, oi.product_name "
                + "ORDER BY value DESC "
                + "LIMIT 10";

        String itemStatusSql = "SELECT item_status AS label, "
                + "COUNT(*) AS value "
                + "FROM order_items "
                + "WHERE farmer_id = ? "
                + "GROUP BY item_status "
                + "ORDER BY value DESC";

        String recentItemSql = "SELECT oi.order_item_id AS orderItemId, "
                + "oi.order_id AS orderId, "
                + "oi.product_name AS productName, "
                + "oi.quantity, "
                + "oi.unit_type AS unitType, "
                + "oi.unit_price AS unitPrice, "
                + "oi.total_price AS totalPrice, "
                + "oi.item_status AS itemStatus, "
                + "o.order_no AS orderNo, "
                + "o.order_status AS orderStatus, "
                + "o.created_at AS createdAt "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ? "
                + "ORDER BY o.created_at DESC "
                + "LIMIT 15";

        List<Map<String, Object>> salesByProductList = getList(salesByProductSql, farmerId);
        List<Map<String, Object>> itemStatusList = getList(itemStatusSql, farmerId);

        request.setAttribute("salesByProductList", salesByProductList);
        request.setAttribute("itemStatusList", itemStatusList);
        request.setAttribute("recentOrderItems", getList(recentItemSql, farmerId));

        request.setAttribute("salesByProductLabels", toJsonLabels(salesByProductList, "label"));
        request.setAttribute("salesByProductData", toJsonNumbers(salesByProductList, "value"));

        request.setAttribute("itemStatusLabels", toJsonLabels(itemStatusList, "label"));
        request.setAttribute("itemStatusData", toJsonNumbers(itemStatusList, "value"));

        forwardReportPage(request, response, "farmer");
    }

    private void showBuyerReport(HttpServletRequest request,
                                 HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);
        int buyerId;

        if ("BUYER".equals(role)) {
            buyerId = getSessionInt(request.getSession(false), "buyerId");
        } else if (isAdminOrOfficerRole(role)) {
            buyerId = getIntParameter(request, "buyerId");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard?error=invalid_buyer");
            return;
        }

        request.setAttribute("buyer", getBuyerInfo(buyerId));

        request.setAttribute("totalOrders", getCount(
                "SELECT COUNT(*) FROM orders WHERE buyer_id = ?",
                buyerId));

        request.setAttribute("pendingOrders", getCount(
                "SELECT COUNT(*) FROM orders WHERE buyer_id = ? AND order_status = 'PENDING'",
                buyerId));

        request.setAttribute("deliveredOrders", getCount(
                "SELECT COUNT(*) FROM orders WHERE buyer_id = ? AND order_status = 'DELIVERED'",
                buyerId));

        request.setAttribute("cancelledOrders", getCount(
                "SELECT COUNT(*) FROM orders WHERE buyer_id = ? AND order_status = 'CANCELLED'",
                buyerId));

        request.setAttribute("totalSpent", getDouble(
                "SELECT IFNULL(SUM(grand_total), 0) "
                + "FROM orders "
                + "WHERE buyer_id = ? AND order_status = 'DELIVERED'",
                buyerId));

        String orderStatusSql = "SELECT order_status AS label, "
                + "COUNT(*) AS value "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "GROUP BY order_status "
                + "ORDER BY value DESC";

        String orderSql = "SELECT order_id AS orderId, "
                + "order_no AS orderNo, "
                + "grand_total AS grandTotal, "
                + "payment_status AS paymentStatus, "
                + "order_status AS orderStatus, "
                + "created_at AS createdAt "
                + "FROM orders "
                + "WHERE buyer_id = ? "
                + "ORDER BY created_at DESC "
                + "LIMIT 15";

        List<Map<String, Object>> orderStatusList = getList(orderStatusSql, buyerId);

        request.setAttribute("orderStatusList", orderStatusList);
        request.setAttribute("recentOrders", getList(orderSql, buyerId));

        request.setAttribute("orderStatusLabels", toJsonLabels(orderStatusList, "label"));
        request.setAttribute("orderStatusData", toJsonNumbers(orderStatusList, "value"));

        forwardReportPage(request, response, "buyer");
    }

    private void showDeliveryOfficerReport(HttpServletRequest request,
                                           HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);
        int deliveryOfficerId;

        if ("DELIVERY_OFFICER".equals(role)) {
            deliveryOfficerId = getSessionInt(request.getSession(false), "deliveryOfficerId");
        } else if (isAdminOrOfficerRole(role)) {
            deliveryOfficerId = getIntParameter(request, "deliveryOfficerId");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        if (deliveryOfficerId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard?error=invalid_delivery_officer");
            return;
        }

        request.setAttribute("assignedDeliveries", getCount(
                "SELECT COUNT(*) FROM deliveries WHERE delivery_officer_id = ? AND delivery_status = 'ASSIGNED'",
                deliveryOfficerId));

        request.setAttribute("outForDelivery", getCount(
                "SELECT COUNT(*) FROM deliveries WHERE delivery_officer_id = ? AND delivery_status = 'OUT_FOR_DELIVERY'",
                deliveryOfficerId));

        request.setAttribute("deliveredDeliveries", getCount(
                "SELECT COUNT(*) FROM deliveries WHERE delivery_officer_id = ? AND delivery_status = 'DELIVERED'",
                deliveryOfficerId));

        request.setAttribute("failedDeliveries", getCount(
                "SELECT COUNT(*) FROM deliveries WHERE delivery_officer_id = ? AND delivery_status = 'FAILED'",
                deliveryOfficerId));

        String statusSql = "SELECT delivery_status AS label, "
                + "COUNT(*) AS value "
                + "FROM deliveries "
                + "WHERE delivery_officer_id = ? "
                + "GROUP BY delivery_status "
                + "ORDER BY value DESC";

        String deliverySql = "SELECT d.delivery_id AS deliveryId, "
                + "d.order_id AS orderId, "
                + "d.delivery_status AS deliveryStatus, "
                + "d.delivery_address AS deliveryAddress, "
                + "d.assigned_at AS assignedAt, "
                + "d.delivered_at AS deliveredAt, "
                + "o.order_no AS orderNo, "
                + "o.grand_total AS grandTotal, "
                + "u.full_name AS buyerName, "
                + "u.phone AS buyerPhone "
                + "FROM deliveries d "
                + "JOIN orders o ON d.order_id = o.order_id "
                + "JOIN buyers b ON o.buyer_id = b.buyer_id "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE d.delivery_officer_id = ? "
                + "ORDER BY d.created_at DESC "
                + "LIMIT 15";

        List<Map<String, Object>> statusList = getList(statusSql, deliveryOfficerId);

        request.setAttribute("deliveryStatusList", statusList);
        request.setAttribute("deliveryList", getList(deliverySql, deliveryOfficerId));

        request.setAttribute("deliveryStatusLabels", toJsonLabels(statusList, "label"));
        request.setAttribute("deliveryStatusData", toJsonNumbers(statusList, "value"));

        forwardReportPage(request, response, "delivery");
    }

    private List<Map<String, Object>> getDailySalesList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT DATE(created_at) AS label, ");
        sql.append("IFNULL(SUM(grand_total), 0) AS value, ");
        sql.append("COUNT(*) AS countValue ");
        sql.append("FROM orders ");
        sql.append("WHERE order_status <> 'CANCELLED' ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY DATE(created_at) ");
        sql.append("ORDER BY label ASC");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getMonthlySalesList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT DATE_FORMAT(created_at, '%Y-%m') AS label, ");
        sql.append("IFNULL(SUM(grand_total), 0) AS value, ");
        sql.append("COUNT(*) AS countValue ");
        sql.append("FROM orders ");
        sql.append("WHERE order_status <> 'CANCELLED' ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY DATE_FORMAT(created_at, '%Y-%m') ");
        sql.append("ORDER BY label ASC");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getTopProductList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT oi.product_name AS label, ");
        sql.append("SUM(oi.total_price) AS value, ");
        sql.append("SUM(oi.quantity) AS quantity ");
        sql.append("FROM order_items oi ");
        sql.append("JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE o.order_status <> 'CANCELLED' ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "o.created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY oi.product_id, oi.product_name ");
        sql.append("ORDER BY value DESC ");
        sql.append("LIMIT 10");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getCategorySalesList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT c.category_name AS label, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS value, ");
        sql.append("IFNULL(SUM(oi.quantity), 0) AS quantity ");
        sql.append("FROM order_items oi ");
        sql.append("JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("JOIN products p ON oi.product_id = p.product_id ");
        sql.append("JOIN categories c ON p.category_id = c.category_id ");
        sql.append("WHERE o.order_status <> 'CANCELLED' ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "o.created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY c.category_id, c.category_name ");
        sql.append("ORDER BY value DESC");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getFarmerSalesList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT f.farmer_id AS farmerId, ");
        sql.append("f.farm_name AS farmName, ");
        sql.append("u.full_name AS farmerName, ");
        sql.append("IFNULL(SUM(oi.total_price), 0) AS totalSales, ");
        sql.append("IFNULL(SUM(oi.quantity), 0) AS totalQuantity ");
        sql.append("FROM order_items oi ");
        sql.append("JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("JOIN farmers f ON oi.farmer_id = f.farmer_id ");
        sql.append("JOIN users u ON f.user_id = u.user_id ");
        sql.append("WHERE o.order_status <> 'CANCELLED' ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "o.created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY f.farmer_id, f.farm_name, u.full_name ");
        sql.append("ORDER BY totalSales DESC ");
        sql.append("LIMIT 10");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getOrderStatusList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT order_status AS label, ");
        sql.append("COUNT(*) AS value ");
        sql.append("FROM orders ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY order_status ");
        sql.append("ORDER BY value DESC");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getPaymentStatusList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT payment_status AS label, ");
        sql.append("COUNT(*) AS value ");
        sql.append("FROM payments ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY payment_status ");
        sql.append("ORDER BY value DESC");

        return getList(sql.toString(), params.toArray());
    }

    private List<Map<String, Object>> getPaymentMethodList(String dateFrom, String dateTo) {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT payment_method AS label, ");
        sql.append("COUNT(*) AS value, ");
        sql.append("IFNULL(SUM(amount), 0) AS amount ");
        sql.append("FROM payments ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();
        appendDateFilter(sql, "created_at", params, dateFrom, dateTo);

        sql.append("GROUP BY payment_method ");
        sql.append("ORDER BY amount DESC");

        return getList(sql.toString(), params.toArray());
    }

    private Map<String, Object> getFarmerInfo(int farmerId) {

        String sql = "SELECT f.farmer_id AS farmerId, "
                + "f.farm_name AS farmName, "
                + "f.nic, "
                + "f.district, "
                + "f.city, "
                + "f.address_line AS addressLine, "
                + "f.farm_description AS farmDescription, "
                + "f.verification_status AS verificationStatus, "
                + "u.full_name AS farmerName, "
                + "u.email, "
                + "u.phone "
                + "FROM farmers f "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE f.farmer_id = ? "
                + "LIMIT 1";

        return getSingleRow(sql, farmerId);
    }

    private Map<String, Object> getBuyerInfo(int buyerId) {

        String sql = "SELECT b.buyer_id AS buyerId, "
                + "b.district, "
                + "b.city, "
                + "b.address_line AS addressLine, "
                + "u.full_name AS buyerName, "
                + "u.email, "
                + "u.phone "
                + "FROM buyers b "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE b.buyer_id = ? "
                + "LIMIT 1";

        return getSingleRow(sql, buyerId);
    }

    private int getReportCount(String tableName,
                               String dateColumn,
                               String dateFrom,
                               String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<>();

        sql.append("SELECT COUNT(*) FROM ");
        sql.append(tableName);
        sql.append(" WHERE 1 = 1 ");

        appendDateFilter(sql, dateColumn, params, dateFrom, dateTo);

        return getCount(sql.toString(), params.toArray());
    }

    private int getReportCountWhere(String tableName,
                                    String dateColumn,
                                    String whereCondition,
                                    String dateFrom,
                                    String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<>();

        sql.append("SELECT COUNT(*) FROM ");
        sql.append(tableName);
        sql.append(" WHERE ");
        sql.append(whereCondition);
        sql.append(" ");

        appendDateFilter(sql, dateColumn, params, dateFrom, dateTo);

        return getCount(sql.toString(), params.toArray());
    }

    private double getReportSum(String tableName,
                                String sumColumn,
                                String dateColumn,
                                String whereCondition,
                                String dateFrom,
                                String dateTo) {

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<>();

        sql.append("SELECT IFNULL(SUM(");
        sql.append(sumColumn);
        sql.append("), 0) FROM ");
        sql.append(tableName);
        sql.append(" WHERE 1 = 1 ");

        if (!isEmpty(whereCondition)) {
            sql.append("AND ");
            sql.append(whereCondition);
            sql.append(" ");
        }

        appendDateFilter(sql, dateColumn, params, dateFrom, dateTo);

        return getDouble(sql.toString(), params.toArray());
    }

    private void appendDateFilter(StringBuilder sql,
                                  String columnName,
                                  List<Object> params,
                                  String dateFrom,
                                  String dateTo) {

        if (!isEmpty(dateFrom)) {
            sql.append("AND DATE(").append(columnName).append(") >= ? ");
            params.add(dateFrom);
        }

        if (!isEmpty(dateTo)) {
            sql.append("AND DATE(").append(columnName).append(") <= ? ");
            params.add(dateTo);
        }
    }

    private void setDateAttributes(HttpServletRequest request,
                                   String dateFrom,
                                   String dateTo) {

        request.setAttribute("dateFrom", dateFrom);
        request.setAttribute("dateTo", dateTo);
    }

    private boolean isReportAccessUser(HttpServletRequest request,
                                       HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"FARMER".equals(role)
                && !"BUYER".equals(role)
                && !"DELIVERY_OFFICER".equals(role)) {

            response.sendRedirect(request.getContextPath() + "/dashboard");
            return false;
        }

        refreshRoleIds(session, role);

        return true;
    }

    private boolean isAdminOrOfficer(HttpServletRequest request,
                                     HttpServletResponse response)
            throws IOException {

        String role = getRole(request);

        if (!"ADMIN".equals(role) && !"AGRI_OFFICER".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return false;
        }

        return true;
    }

    private boolean isAdminOrOfficerRole(String role) {
        return "ADMIN".equals(role) || "AGRI_OFFICER".equals(role);
    }

    private void refreshRoleIds(HttpSession session, String role) {

        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            return;
        }

        if ("FARMER".equals(role) && getSessionInt(session, "farmerId") <= 0) {
            int id = getIdByUserId(
                    "SELECT farmer_id FROM farmers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (id > 0) {
                session.setAttribute("farmerId", id);
            }
        }

        if ("BUYER".equals(role) && getSessionInt(session, "buyerId") <= 0) {
            int id = getIdByUserId(
                    "SELECT buyer_id FROM buyers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (id > 0) {
                session.setAttribute("buyerId", id);
            }
        }

        if ("DELIVERY_OFFICER".equals(role)
                && getSessionInt(session, "deliveryOfficerId") <= 0) {

            int id = getIdByUserId(
                    "SELECT delivery_officer_id FROM delivery_officers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (id > 0) {
                session.setAttribute("deliveryOfficerId", id);
            }
        }
    }

    private int getIdByUserId(String sql, int userId) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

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

    private void forwardReportPage(HttpServletRequest request,
                                   HttpServletResponse response,
                                   String pageName)
            throws ServletException, IOException {

        String path = "/report/" + pageName + ".jsp";
        String secondPath = "/reports/" + pageName + ".jsp";
        String fallbackPath = "/reports/reports.jsp";

        try {
            if (getServletContext().getResource(path) != null) {
                request.getRequestDispatcher(path).forward(request, response);
                return;
            }

            if (getServletContext().getResource(secondPath) != null) {
                request.getRequestDispatcher(secondPath).forward(request, response);
                return;
            }

            request.getRequestDispatcher(fallbackPath).forward(request, response);

        } catch (Exception e) {
            request.getRequestDispatcher(path).forward(request, response);
        }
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

    private String toJsonLabels(List<Map<String, Object>> list, String key) {

        StringBuilder json = new StringBuilder();

        json.append("[");

        for (int i = 0; i < list.size(); i++) {

            if (i > 0) {
                json.append(",");
            }

            Object value = list.get(i).get(key);

            if (value == null) {
                json.append("\"\"");
            } else {
                json.append("\"").append(escapeJson(value.toString())).append("\"");
            }
        }

        json.append("]");

        return json.toString();
    }

    private String toJsonNumbers(List<Map<String, Object>> list, String key) {

        StringBuilder json = new StringBuilder();

        json.append("[");

        for (int i = 0; i < list.size(); i++) {

            if (i > 0) {
                json.append(",");
            }

            Object value = list.get(i).get(key);

            if (value == null) {
                json.append("0");
            } else {
                String number = value.toString();

                if (number.trim().isEmpty()) {
                    json.append("0");
                } else {
                    json.append(number);
                }
            }
        }

        json.append("]");

        return json.toString();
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

    private String normalizeOrderStatus(String status) {

        if (isEmpty(status)) {
            return "PENDING";
        }

        status = status.trim().toUpperCase();

        if (status.equals("PENDING")
                || status.equals("ACCEPTED")
                || status.equals("REJECTED")
                || status.equals("PACKING")
                || status.equals("READY_FOR_DELIVERY")
                || status.equals("OUT_FOR_DELIVERY")
                || status.equals("DELIVERED")
                || status.equals("CANCELLED")) {

            return status;
        }

        return "PENDING";
    }

    private String normalizePaymentStatus(String status) {

        if (isEmpty(status)) {
            return "PENDING";
        }

        status = status.trim().toUpperCase();

        if (status.equals("PENDING")
                || status.equals("PAID")
                || status.equals("FAILED")
                || status.equals("REFUNDED")) {

            return status;
        }

        return "PENDING";
    }

    private String normalizeDeliveryStatus(String status) {

        if (isEmpty(status)) {
            return "NOT_ASSIGNED";
        }

        status = status.trim().toUpperCase();

        if (status.equals("NOT_ASSIGNED")
                || status.equals("ASSIGNED")
                || status.equals("PICKED_UP")
                || status.equals("OUT_FOR_DELIVERY")
                || status.equals("DELIVERED")
                || status.equals("FAILED")) {

            return status;
        }

        return "NOT_ASSIGNED";
    }

    private String getDateParameter(HttpServletRequest request, String name) {

        String value = request.getParameter(name);

        if (value == null || value.trim().isEmpty()) {
            return null;
        }

        value = value.trim();

        if (value.matches("\\d{4}-\\d{2}-\\d{2}")) {
            return value;
        }

        return null;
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

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}