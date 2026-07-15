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

@WebServlet(name = "AIInsightServlet", urlPatterns = {"/ai", "/ai-insight", "/AIInsightServlet"})
public class AIInsightServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAIAccessUser(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "dashboard";
        }

        switch (action) {

            case "dashboard":
                showDashboard(request, response);
                break;

            case "list":
            case "all":
                listInsights(request, response);
                break;

            case "price":
            case "priceSuggestions":
                listInsightsByType(request, response, "PRICE_SUGGESTION", "price");
                break;

            case "demand":
            case "demandPredictions":
                listInsightsByType(request, response, "DEMAND_PREDICTION", "demand");
                break;

            case "lowStock":
            case "lowStockAlerts":
                listInsightsByType(request, response, "LOW_STOCK_ALERT", "low-stock");
                break;

            case "recommendations":
            case "productRecommendations":
                listInsightsByType(request, response, "PRODUCT_RECOMMENDATION", "recommendations");
                break;

            case "trend":
            case "salesTrend":
                listInsightsByType(request, response, "SALES_TREND", "trend");
                break;

            case "generate":
                generateAllInsights(request, response);
                break;

            case "generateLowStock":
                generateLowStockOnly(request, response);
                break;

            case "generatePrice":
                generatePriceOnly(request, response);
                break;

            case "generateDemand":
                generateDemandOnly(request, response);
                break;

            case "generateRecommendations":
                generateRecommendationOnly(request, response);
                break;

            case "generateTrend":
                generateTrendOnly(request, response);
                break;

            case "delete":
                deleteInsight(request, response);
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

        if (!isAIAccessUser(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "generate";
        }

        switch (action) {

            case "generate":
                generateAllInsights(request, response);
                break;

            case "generateLowStock":
                generateLowStockOnly(request, response);
                break;

            case "generatePrice":
                generatePriceOnly(request, response);
                break;

            case "generateDemand":
                generateDemandOnly(request, response);
                break;

            case "generateRecommendations":
                generateRecommendationOnly(request, response);
                break;

            case "generateTrend":
                generateTrendOnly(request, response);
                break;

            case "delete":
                deleteInsight(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/ai?action=dashboard");
                break;
        }
    }

    private void showDashboard(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        List<Object> params = new ArrayList<>();
        String roleWhere = buildRoleWhere(role, session, params, "");

        request.setAttribute("totalPredictions", getCount(
                "SELECT COUNT(*) FROM ai_predictions WHERE 1 = 1 " + roleWhere,
                params.toArray()));

        request.setAttribute("priceSuggestionCount", getCount(
                "SELECT COUNT(*) FROM ai_predictions "
                + "WHERE prediction_type = 'PRICE_SUGGESTION' " + roleWhere,
                params.toArray()));

        request.setAttribute("demandPredictionCount", getCount(
                "SELECT COUNT(*) FROM ai_predictions "
                + "WHERE prediction_type = 'DEMAND_PREDICTION' " + roleWhere,
                params.toArray()));

        request.setAttribute("lowStockAlertCount", getCount(
                "SELECT COUNT(*) FROM ai_predictions "
                + "WHERE prediction_type = 'LOW_STOCK_ALERT' " + roleWhere,
                params.toArray()));

        request.setAttribute("recommendationCount", getCount(
                "SELECT COUNT(*) FROM ai_predictions "
                + "WHERE prediction_type = 'PRODUCT_RECOMMENDATION' " + roleWhere,
                params.toArray()));

        request.setAttribute("salesTrendCount", getCount(
                "SELECT COUNT(*) FROM ai_predictions "
                + "WHERE prediction_type = 'SALES_TREND' " + roleWhere,
                params.toArray()));

        String recentSql = "SELECT prediction_id AS predictionId, "
                + "prediction_type AS predictionType, "
                + "entity_type AS entityType, "
                + "entity_id AS entityId, "
                + "prediction_message AS predictionMessage, "
                + "predicted_value AS predictedValue, "
                + "confidence_score AS confidenceScore, "
                + "created_at AS createdAt "
                + "FROM ai_predictions "
                + "WHERE 1 = 1 "
                + roleWhere
                + "ORDER BY created_at DESC "
                + "LIMIT 10";

        request.setAttribute("recentInsightList", getList(recentSql, params.toArray()));

        String typeSql = "SELECT prediction_type AS label, "
                + "COUNT(*) AS value "
                + "FROM ai_predictions "
                + "WHERE 1 = 1 "
                + roleWhere
                + "GROUP BY prediction_type "
                + "ORDER BY value DESC";

        String entitySql = "SELECT entity_type AS label, "
                + "COUNT(*) AS value "
                + "FROM ai_predictions "
                + "WHERE 1 = 1 "
                + roleWhere
                + "GROUP BY entity_type "
                + "ORDER BY value DESC";

        List<Map<String, Object>> typeList = getList(typeSql, params.toArray());
        List<Map<String, Object>> entityList = getList(entitySql, params.toArray());

        request.setAttribute("predictionTypeList", typeList);
        request.setAttribute("entityTypeList", entityList);

        request.setAttribute("predictionTypeLabels", toJsonLabels(typeList, "label"));
        request.setAttribute("predictionTypeData", toJsonNumbers(typeList, "value"));

        request.setAttribute("entityTypeLabels", toJsonLabels(entityList, "label"));
        request.setAttribute("entityTypeData", toJsonNumbers(entityList, "value"));

        forwardAIPage(request, response, "dashboard");
    }

    private void listInsights(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        String type = request.getParameter("type");

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT prediction_id AS predictionId, ");
        sql.append("prediction_type AS predictionType, ");
        sql.append("entity_type AS entityType, ");
        sql.append("entity_id AS entityId, ");
        sql.append("prediction_message AS predictionMessage, ");
        sql.append("predicted_value AS predictedValue, ");
        sql.append("confidence_score AS confidenceScore, ");
        sql.append("created_at AS createdAt ");
        sql.append("FROM ai_predictions ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        sql.append(buildRoleWhere(role, session, params, ""));

        if (!isEmpty(type) && !"ALL".equalsIgnoreCase(type)) {
            type = normalizePredictionType(type);
            sql.append("AND prediction_type = ? ");
            params.add(type);
            request.setAttribute("selectedType", type);
        }

        sql.append("ORDER BY created_at DESC");

        request.setAttribute("aiInsightList", getList(sql.toString(), params.toArray()));
        forwardAIPage(request, response, "list");
    }

    private void listInsightsByType(HttpServletRequest request,
                                    HttpServletResponse response,
                                    String predictionType,
                                    String pageName)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT prediction_id AS predictionId, ");
        sql.append("prediction_type AS predictionType, ");
        sql.append("entity_type AS entityType, ");
        sql.append("entity_id AS entityId, ");
        sql.append("prediction_message AS predictionMessage, ");
        sql.append("predicted_value AS predictedValue, ");
        sql.append("confidence_score AS confidenceScore, ");
        sql.append("created_at AS createdAt ");
        sql.append("FROM ai_predictions ");
        sql.append("WHERE prediction_type = ? ");

        List<Object> params = new ArrayList<>();
        params.add(predictionType);

        sql.append(buildRoleWhere(role, session, params, ""));

        sql.append("ORDER BY created_at DESC");

        request.setAttribute("aiInsightList", getList(sql.toString(), params.toArray()));
        request.setAttribute("selectedType", predictionType);

        forwardAIPage(request, response, pageName);
    }

    private void generateAllInsights(HttpServletRequest request,
                                     HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        int generatedCount = 0;

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
                generatedCount += generateLowStockPredictions(con, role, session);
                generatedCount += generatePriceSuggestions(con, role, session);
                generatedCount += generateDemandPredictions(con, role, session);
                generatedCount += generateBuyerRecommendations(con, role, session);
                generatedCount += generateSalesTrend(con, role, session);

            } else if ("FARMER".equals(role)) {
                generatedCount += generateLowStockPredictions(con, role, session);
                generatedCount += generatePriceSuggestions(con, role, session);
                generatedCount += generateDemandPredictions(con, role, session);
                generatedCount += generateSalesTrend(con, role, session);

            } else if ("BUYER".equals(role)) {
                generatedCount += generateBuyerRecommendations(con, role, session);
                generatedCount += generateSalesTrend(con, role, session);
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/ai?action=dashboard&success=generated&count=" + generatedCount);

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
                    + "/ai?action=dashboard&error=generate_failed");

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

    private void generateLowStockOnly(HttpServletRequest request,
                                      HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"FARMER".equals(role)) {

            response.sendRedirect(request.getContextPath()
                    + "/ai?action=dashboard&error=not_allowed");
            return;
        }

        generateSingleType(request, response, "lowStock", role, session);
    }

    private void generatePriceOnly(HttpServletRequest request,
                                   HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"FARMER".equals(role)) {

            response.sendRedirect(request.getContextPath()
                    + "/ai?action=dashboard&error=not_allowed");
            return;
        }

        generateSingleType(request, response, "price", role, session);
    }

    private void generateDemandOnly(HttpServletRequest request,
                                    HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"FARMER".equals(role)) {

            response.sendRedirect(request.getContextPath()
                    + "/ai?action=dashboard&error=not_allowed");
            return;
        }

        generateSingleType(request, response, "demand", role, session);
    }

    private void generateRecommendationOnly(HttpServletRequest request,
                                            HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        if (!"ADMIN".equals(role)
                && !"AGRI_OFFICER".equals(role)
                && !"BUYER".equals(role)) {

            response.sendRedirect(request.getContextPath()
                    + "/ai?action=dashboard&error=not_allowed");
            return;
        }

        generateSingleType(request, response, "recommendations", role, session);
    }

    private void generateTrendOnly(HttpServletRequest request,
                                   HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        String role = getRole(request);

        generateSingleType(request, response, "trend", role, session);
    }

    private void generateSingleType(HttpServletRequest request,
                                    HttpServletResponse response,
                                    String type,
                                    String role,
                                    HttpSession session)
            throws IOException {

        int count = 0;

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            if ("lowStock".equals(type)) {
                count = generateLowStockPredictions(con, role, session);

            } else if ("price".equals(type)) {
                count = generatePriceSuggestions(con, role, session);

            } else if ("demand".equals(type)) {
                count = generateDemandPredictions(con, role, session);

            } else if ("recommendations".equals(type)) {
                count = generateBuyerRecommendations(con, role, session);

            } else if ("trend".equals(type)) {
                count = generateSalesTrend(con, role, session);
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/ai?action=dashboard&success=generated&count=" + count);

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
                    + "/ai?action=dashboard&error=generate_failed");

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

    private int generateLowStockPredictions(Connection con,
                                            String role,
                                            HttpSession session)
            throws Exception {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT p.product_id AS productId, ");
        sql.append("p.product_name AS productName, ");
        sql.append("p.quantity, ");
        sql.append("p.reorder_level AS reorderLevel, ");
        sql.append("p.unit_type AS unitType, ");
        sql.append("p.farmer_id AS farmerId, ");
        sql.append("c.category_name AS categoryName ");
        sql.append("FROM products p ");
        sql.append("JOIN categories c ON p.category_id = c.category_id ");
        sql.append("WHERE p.status = 'ACTIVE' ");
        sql.append("AND p.quantity <= p.reorder_level ");

        List<Object> params = new ArrayList<>();

        if ("FARMER".equals(role)) {
            int farmerId = getSessionInt(session, "farmerId");
            sql.append("AND p.farmer_id = ? ");
            params.add(farmerId);
        }

        sql.append("ORDER BY p.quantity ASC");

        List<Map<String, Object>> products = getList(con, sql.toString(), params.toArray());

        int count = 0;

        for (Map<String, Object> product : products) {

            int productId = getMapInt(product, "productId");
            String productName = getMapString(product, "productName");
            String unitType = getMapString(product, "unitType");

            double quantity = getMapDouble(product, "quantity");
            double reorderLevel = getMapDouble(product, "reorderLevel");

            double neededQuantity = (reorderLevel * 2) - quantity;

            if (neededQuantity < 1) {
                neededQuantity = reorderLevel;
            }

            String message = "Low stock alert: " + productName
                    + " has only " + formatNumber(quantity) + " " + unitType
                    + " available. Suggested restock quantity is "
                    + formatNumber(neededQuantity) + " " + unitType + ".";

            savePrediction(
                    con,
                    "LOW_STOCK_ALERT",
                    "PRODUCT",
                    productId,
                    message,
                    neededQuantity,
                    0.95
            );

            count++;
        }

        return count;
    }

    private int generatePriceSuggestions(Connection con,
                                         String role,
                                         HttpSession session)
            throws Exception {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT p.product_id AS productId, ");
        sql.append("p.product_name AS productName, ");
        sql.append("p.price, ");
        sql.append("p.unit_type AS unitType, ");
        sql.append("p.farmer_id AS farmerId, ");
        sql.append("c.category_name AS categoryName, ");
        sql.append("(SELECT IFNULL(AVG(p2.price), 0) ");
        sql.append(" FROM products p2 ");
        sql.append(" WHERE p2.category_id = p.category_id ");
        sql.append(" AND p2.status = 'ACTIVE') AS categoryAvgPrice ");
        sql.append("FROM products p ");
        sql.append("JOIN categories c ON p.category_id = c.category_id ");
        sql.append("WHERE p.status = 'ACTIVE' ");

        List<Object> params = new ArrayList<>();

        if ("FARMER".equals(role)) {
            int farmerId = getSessionInt(session, "farmerId");
            sql.append("AND p.farmer_id = ? ");
            params.add(farmerId);
        }

        sql.append("ORDER BY p.product_id DESC");

        List<Map<String, Object>> products = getList(con, sql.toString(), params.toArray());

        int count = 0;

        for (Map<String, Object> product : products) {

            int productId = getMapInt(product, "productId");

            String productName = getMapString(product, "productName");
            String unitType = getMapString(product, "unitType");
            String categoryName = getMapString(product, "categoryName");

            double price = getMapDouble(product, "price");
            double averagePrice = getMapDouble(product, "categoryAvgPrice");

            if (averagePrice <= 0) {
                continue;
            }

            double suggestedPrice;
            double confidence;
            String message;

            if (price < averagePrice * 0.85) {

                suggestedPrice = averagePrice * 0.95;
                confidence = 0.84;

                message = "Price suggestion: " + productName
                        + " price is lower than the average "
                        + categoryName + " market price. Suggested price is Rs. "
                        + formatMoney(suggestedPrice) + " per " + unitType + ".";

            } else if (price > averagePrice * 1.15) {

                suggestedPrice = averagePrice * 1.05;
                confidence = 0.82;

                message = "Price suggestion: " + productName
                        + " price is higher than similar "
                        + categoryName + " products. Suggested price is Rs. "
                        + formatMoney(suggestedPrice) + " per " + unitType + ".";

            } else {

                suggestedPrice = price;
                confidence = 0.75;

                message = "Price suggestion: " + productName
                        + " price is suitable compared with similar "
                        + categoryName + " products.";
            }

            savePrediction(
                    con,
                    "PRICE_SUGGESTION",
                    "PRODUCT",
                    productId,
                    message,
                    suggestedPrice,
                    confidence
            );

            count++;
        }

        return count;
    }

    private int generateDemandPredictions(Connection con,
                                          String role,
                                          HttpSession session)
            throws Exception {

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT p.product_id AS productId, ");
        sql.append("p.product_name AS productName, ");
        sql.append("p.unit_type AS unitType, ");
        sql.append("p.quantity, ");
        sql.append("p.reorder_level AS reorderLevel, ");
        sql.append("p.farmer_id AS farmerId, ");
        sql.append("IFNULL(SUM(CASE ");
        sql.append("WHEN o.created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY) ");
        sql.append("AND o.order_status <> 'CANCELLED' ");
        sql.append("THEN oi.quantity ELSE 0 END), 0) AS soldLast30Days, ");
        sql.append("IFNULL(SUM(CASE ");
        sql.append("WHEN o.order_status <> 'CANCELLED' ");
        sql.append("THEN oi.quantity ELSE 0 END), 0) AS totalSold ");
        sql.append("FROM products p ");
        sql.append("LEFT JOIN order_items oi ON p.product_id = oi.product_id ");
        sql.append("LEFT JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE p.status IN ('ACTIVE','OUT_OF_STOCK') ");

        List<Object> params = new ArrayList<>();

        if ("FARMER".equals(role)) {
            int farmerId = getSessionInt(session, "farmerId");
            sql.append("AND p.farmer_id = ? ");
            params.add(farmerId);
        }

        sql.append("GROUP BY p.product_id, p.product_name, p.unit_type, ");
        sql.append("p.quantity, p.reorder_level, p.farmer_id ");
        sql.append("ORDER BY soldLast30Days DESC");

        List<Map<String, Object>> products = getList(con, sql.toString(), params.toArray());

        int count = 0;

        for (Map<String, Object> product : products) {

            int productId = getMapInt(product, "productId");
            String productName = getMapString(product, "productName");
            String unitType = getMapString(product, "unitType");

            double soldLast30Days = getMapDouble(product, "soldLast30Days");
            double totalSold = getMapDouble(product, "totalSold");
            double quantity = getMapDouble(product, "quantity");

            double predictedDemand;

            if (soldLast30Days > 0) {
                predictedDemand = soldLast30Days * 1.10;
            } else if (totalSold > 0) {
                predictedDemand = totalSold / 3.0;
            } else {
                predictedDemand = 1.0;
            }

            String demandLevel;

            if (soldLast30Days >= 20) {
                demandLevel = "high demand";
            } else if (soldLast30Days >= 5) {
                demandLevel = "medium demand";
            } else {
                demandLevel = "low demand";
            }

            String message = "Demand prediction: " + productName
                    + " shows " + demandLevel
                    + ". Estimated next 30 days demand is "
                    + formatNumber(predictedDemand) + " " + unitType
                    + ". Current stock is " + formatNumber(quantity)
                    + " " + unitType + ".";

            savePrediction(
                    con,
                    "DEMAND_PREDICTION",
                    "PRODUCT",
                    productId,
                    message,
                    predictedDemand,
                    0.80
            );

            count++;
        }

        return count;
    }

    private int generateBuyerRecommendations(Connection con,
                                             String role,
                                             HttpSession session)
            throws Exception {

        String buyerSql = "SELECT b.buyer_id AS buyerId, "
                + "b.district, "
                + "b.city, "
                + "u.full_name AS buyerName "
                + "FROM buyers b "
                + "JOIN users u ON b.user_id = u.user_id "
                + "WHERE u.status = 'ACTIVE' ";

        List<Object> buyerParams = new ArrayList<>();

        if ("BUYER".equals(role)) {
            int buyerId = getSessionInt(session, "buyerId");
            buyerSql += "AND b.buyer_id = ? ";
            buyerParams.add(buyerId);
        }

        buyerSql += "ORDER BY b.buyer_id DESC";

        List<Map<String, Object>> buyers = getList(con, buyerSql, buyerParams.toArray());

        int count = 0;

        for (Map<String, Object> buyer : buyers) {

            int buyerId = getMapInt(buyer, "buyerId");
            String district = getMapString(buyer, "district");

            List<Map<String, Object>> products = getRecommendedProductsForBuyer(
                    con,
                    district
            );

            if (products.isEmpty()) {
                continue;
            }

            StringBuilder message = new StringBuilder();
            message.append("Product recommendation: Recommended products for you are ");

            for (int i = 0; i < products.size(); i++) {

                if (i > 0) {
                    message.append(", ");
                }

                message.append(getMapString(products.get(i), "productName"));
            }

            message.append(". These products are active, available, and suitable for your area.");

            savePrediction(
                    con,
                    "PRODUCT_RECOMMENDATION",
                    "BUYER",
                    buyerId,
                    message.toString(),
                    products.size(),
                    0.78
            );

            count++;
        }

        return count;
    }

    private List<Map<String, Object>> getRecommendedProductsForBuyer(Connection con,
                                                                     String district)
            throws Exception {

        String sql = "SELECT p.product_id AS productId, "
                + "p.product_name AS productName, "
                + "p.price, "
                + "p.unit_type AS unitType, "
                + "c.category_name AS categoryName, "
                + "f.farm_name AS farmName, "
                + "f.district "
                + "FROM products p "
                + "JOIN categories c ON p.category_id = c.category_id "
                + "JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "WHERE p.status = 'ACTIVE' "
                + "AND p.quantity > 0 "
                + "AND c.status = 'ACTIVE' "
                + "AND f.verification_status = 'VERIFIED' "
                + "AND (f.district = ? OR ? = '') "
                + "ORDER BY p.is_featured DESC, p.created_at DESC "
                + "LIMIT 3";

        if (district == null) {
            district = "";
        }

        return getList(con, sql, district.trim(), district.trim());
    }

    private int generateSalesTrend(Connection con,
                                   String role,
                                   HttpSession session)
            throws Exception {

        int count = 0;

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {

            Map<String, Object> trend = getSystemSalesTrend(con);

            double currentSales = getMapDouble(trend, "currentSales");
            double previousSales = getMapDouble(trend, "previousSales");

            String message = buildTrendMessage("System sales trend", currentSales, previousSales);

            savePrediction(
                    con,
                    "SALES_TREND",
                    "SYSTEM",
                    0,
                    message,
                    currentSales,
                    0.86
            );

            count++;

        } else if ("FARMER".equals(role)) {

            int farmerId = getSessionInt(session, "farmerId");

            Map<String, Object> trend = getFarmerSalesTrend(con, farmerId);

            double currentSales = getMapDouble(trend, "currentSales");
            double previousSales = getMapDouble(trend, "previousSales");

            String message = buildTrendMessage("Farmer sales trend", currentSales, previousSales);

            savePrediction(
                    con,
                    "SALES_TREND",
                    "FARMER",
                    farmerId,
                    message,
                    currentSales,
                    0.84
            );

            count++;

        } else if ("BUYER".equals(role)) {

            int buyerId = getSessionInt(session, "buyerId");

            Map<String, Object> trend = getBuyerSalesTrend(con, buyerId);

            double currentSales = getMapDouble(trend, "currentSales");
            double previousSales = getMapDouble(trend, "previousSales");

            String message = buildTrendMessage("Buyer purchase trend", currentSales, previousSales);

            savePrediction(
                    con,
                    "SALES_TREND",
                    "BUYER",
                    buyerId,
                    message,
                    currentSales,
                    0.80
            );

            count++;
        }

        return count;
    }

    private Map<String, Object> getSystemSalesTrend(Connection con)
            throws Exception {

        String sql = "SELECT "
                + "IFNULL(SUM(CASE "
                + "WHEN YEAR(created_at) = YEAR(CURDATE()) "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND order_status <> 'CANCELLED' "
                + "THEN grand_total ELSE 0 END), 0) AS currentSales, "
                + "IFNULL(SUM(CASE "
                + "WHEN YEAR(created_at) = YEAR(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
                + "AND MONTH(created_at) = MONTH(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
                + "AND order_status <> 'CANCELLED' "
                + "THEN grand_total ELSE 0 END), 0) AS previousSales "
                + "FROM orders";

        return getSingleRow(con, sql);
    }

    private Map<String, Object> getFarmerSalesTrend(Connection con,
                                                    int farmerId)
            throws Exception {

        String sql = "SELECT "
                + "IFNULL(SUM(CASE "
                + "WHEN YEAR(o.created_at) = YEAR(CURDATE()) "
                + "AND MONTH(o.created_at) = MONTH(CURDATE()) "
                + "AND o.order_status <> 'CANCELLED' "
                + "THEN oi.total_price ELSE 0 END), 0) AS currentSales, "
                + "IFNULL(SUM(CASE "
                + "WHEN YEAR(o.created_at) = YEAR(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
                + "AND MONTH(o.created_at) = MONTH(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
                + "AND o.order_status <> 'CANCELLED' "
                + "THEN oi.total_price ELSE 0 END), 0) AS previousSales "
                + "FROM order_items oi "
                + "JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE oi.farmer_id = ?";

        return getSingleRow(con, sql, farmerId);
    }

    private Map<String, Object> getBuyerSalesTrend(Connection con,
                                                   int buyerId)
            throws Exception {

        String sql = "SELECT "
                + "IFNULL(SUM(CASE "
                + "WHEN YEAR(created_at) = YEAR(CURDATE()) "
                + "AND MONTH(created_at) = MONTH(CURDATE()) "
                + "AND order_status <> 'CANCELLED' "
                + "THEN grand_total ELSE 0 END), 0) AS currentSales, "
                + "IFNULL(SUM(CASE "
                + "WHEN YEAR(created_at) = YEAR(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
                + "AND MONTH(created_at) = MONTH(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) "
                + "AND order_status <> 'CANCELLED' "
                + "THEN grand_total ELSE 0 END), 0) AS previousSales "
                + "FROM orders "
                + "WHERE buyer_id = ?";

        return getSingleRow(con, sql, buyerId);
    }

    private String buildTrendMessage(String title,
                                     double currentSales,
                                     double previousSales) {

        if (previousSales <= 0 && currentSales > 0) {
            return title + ": Current month sales are Rs. "
                    + formatMoney(currentSales)
                    + ". There were no sales in previous month.";
        }

        if (currentSales > previousSales) {

            double percentage = ((currentSales - previousSales) / previousSales) * 100.0;

            return title + ": Sales increased by "
                    + formatNumber(percentage)
                    + "% compared with previous month. Current sales Rs. "
                    + formatMoney(currentSales) + ".";

        } else if (currentSales < previousSales) {

            double percentage = ((previousSales - currentSales) / previousSales) * 100.0;

            return title + ": Sales decreased by "
                    + formatNumber(percentage)
                    + "% compared with previous month. Current sales Rs. "
                    + formatMoney(currentSales) + ".";

        } else {
            return title + ": Sales are stable compared with previous month. Current sales Rs. "
                    + formatMoney(currentSales) + ".";
        }
    }

    private void savePrediction(Connection con,
                                String predictionType,
                                String entityType,
                                int entityId,
                                String message,
                                double predictedValue,
                                double confidenceScore)
            throws Exception {

        String deleteSql = "DELETE FROM ai_predictions "
                + "WHERE prediction_type = ? "
                + "AND entity_type = ? "
                + "AND entity_id = ?";

        try (PreparedStatement ps = con.prepareStatement(deleteSql)) {
            ps.setString(1, predictionType);
            ps.setString(2, entityType);
            ps.setInt(3, entityId);
            ps.executeUpdate();
        }

        String insertSql = "INSERT INTO ai_predictions "
                + "(prediction_type, entity_type, entity_id, prediction_message, "
                + "predicted_value, confidence_score) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (PreparedStatement ps = con.prepareStatement(insertSql)) {
            ps.setString(1, predictionType);
            ps.setString(2, entityType);
            ps.setInt(3, entityId);
            ps.setString(4, message);
            ps.setDouble(5, predictedValue);
            ps.setDouble(6, confidenceScore);
            ps.executeUpdate();
        }
    }

    private void deleteInsight(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        int predictionId = getIntParameter(request, "predictionId");

        if (predictionId <= 0) {
            predictionId = getIntParameter(request, "id");
        }

        if (predictionId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/ai?action=list&error=invalid_prediction");
            return;
        }

        if (!canAccessInsight(request, predictionId)) {
            response.sendRedirect(request.getContextPath()
                    + "/dashboard");
            return;
        }

        boolean success = executeUpdate(
                "DELETE FROM ai_predictions WHERE prediction_id = ?",
                predictionId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/ai?action=list&success=deleted");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/ai?action=list&error=delete_failed");
        }
    }

    private boolean canAccessInsight(HttpServletRequest request,
                                     int predictionId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        Map<String, Object> insight = getSingleRow(
                "SELECT prediction_id AS predictionId, "
                + "entity_type AS entityType, "
                + "entity_id AS entityId "
                + "FROM ai_predictions "
                + "WHERE prediction_id = ? "
                + "LIMIT 1",
                predictionId
        );

        if (insight.isEmpty()) {
            return false;
        }

        String entityType = getMapString(insight, "entityType");
        int entityId = getMapInt(insight, "entityId");

        HttpSession session = request.getSession(false);

        if ("FARMER".equals(role)) {

            int farmerId = getSessionInt(session, "farmerId");

            if ("FARMER".equalsIgnoreCase(entityType) && entityId == farmerId) {
                return true;
            }

            if ("PRODUCT".equalsIgnoreCase(entityType)) {
                return exists(
                        "SELECT product_id FROM products "
                        + "WHERE product_id = ? AND farmer_id = ? LIMIT 1",
                        entityId,
                        farmerId
                );
            }
        }

        if ("BUYER".equals(role)) {

            int buyerId = getSessionInt(session, "buyerId");

            return "BUYER".equalsIgnoreCase(entityType) && entityId == buyerId;
        }

        return false;
    }

    private String buildRoleWhere(String role,
                                  HttpSession session,
                                  List<Object> params,
                                  String alias) {

        String prefix = "";

        if (!isEmpty(alias)) {
            prefix = alias + ".";
        }

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return "";
        }

        if ("FARMER".equals(role)) {

            int farmerId = getSessionInt(session, "farmerId");

            params.add(farmerId);
            params.add(farmerId);

            return "AND ("
                    + "(" + prefix + "entity_type = 'FARMER' AND " + prefix + "entity_id = ?) "
                    + "OR "
                    + "(" + prefix + "entity_type = 'PRODUCT' AND " + prefix + "entity_id IN "
                    + "(SELECT product_id FROM products WHERE farmer_id = ?)) "
                    + "OR "
                    + "(" + prefix + "entity_type = 'SYSTEM')"
                    + ") ";
        }

        if ("BUYER".equals(role)) {

            int buyerId = getSessionInt(session, "buyerId");

            params.add(buyerId);

            return "AND ("
                    + "(" + prefix + "entity_type = 'BUYER' AND " + prefix + "entity_id = ?) "
                    + "OR "
                    + "(" + prefix + "entity_type = 'SYSTEM')"
                    + ") ";
        }

        return "AND 1 = 0 ";
    }

    private boolean isAIAccessUser(HttpServletRequest request,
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
                && !"BUYER".equals(role)) {

            response.sendRedirect(request.getContextPath() + "/dashboard");
            return false;
        }

        refreshRoleIds(session, role);

        return true;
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

    private void forwardAIPage(HttpServletRequest request,
                               HttpServletResponse response,
                               String pageName)
            throws ServletException, IOException {

        String path1 = "/ai/" + pageName + ".jsp";
        String path2 = "/ai-insights/" + pageName + ".jsp";
        String fallback = "/ai/dashboard.jsp";

        if (getServletContext().getResource(path1) != null) {
            request.getRequestDispatcher(path1).forward(request, response);
            return;
        }

        if (getServletContext().getResource(path2) != null) {
            request.getRequestDispatcher(path2).forward(request, response);
            return;
        }

        request.getRequestDispatcher(fallback).forward(request, response);
    }

    private Map<String, Object> getSingleRow(String sql, Object... params) {

        List<Map<String, Object>> list = getList(sql, params);

        if (list.isEmpty()) {
            return new HashMap<>();
        }

        return list.get(0);
    }

    private Map<String, Object> getSingleRow(Connection con,
                                             String sql,
                                             Object... params)
            throws Exception {

        List<Map<String, Object>> list = getList(con, sql, params);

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

    private List<Map<String, Object>> getList(Connection con,
                                             String sql,
                                             Object... params)
            throws Exception {

        List<Map<String, Object>> list = new ArrayList<>();

        try (PreparedStatement ps = con.prepareStatement(sql)) {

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

            if (value == null || value.toString().trim().isEmpty()) {
                json.append("0");
            } else {
                json.append(value.toString());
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

    private String normalizePredictionType(String type) {

        if (isEmpty(type)) {
            return "SALES_TREND";
        }

        type = type.trim().toUpperCase();

        if (type.equals("PRICE_SUGGESTION")
                || type.equals("DEMAND_PREDICTION")
                || type.equals("LOW_STOCK_ALERT")
                || type.equals("PRODUCT_RECOMMENDATION")
                || type.equals("SALES_TREND")) {

            return type;
        }

        return "SALES_TREND";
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

    private double getMapDouble(Map<String, Object> map, String key) {

        try {
            Object value = map.get(key);

            if (value == null) {
                return 0.0;
            }

            if (value instanceof Double) {
                return (Double) value;
            }

            return Double.parseDouble(value.toString());

        } catch (Exception e) {
            return 0.0;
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

    private String formatNumber(double number) {
        return String.format("%.2f", number);
    }

    private String formatMoney(double number) {
        return String.format("%.2f", number);
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}