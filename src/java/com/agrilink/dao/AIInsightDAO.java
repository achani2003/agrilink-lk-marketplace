package com.agrilink.dao;

import com.agrilink.model.AIInsight;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

public class AIInsightDAO {

    /* =========================
       GENERATE AI INSIGHTS
       ========================= */

    public boolean generateAIInsights() {

        Connection con = null;
        PreparedStatement deletePs = null;
        PreparedStatement selectPs = null;
        PreparedStatement insertPs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String deleteSql = "DELETE FROM ai_predictions";
            deletePs = con.prepareStatement(deleteSql);
            deletePs.executeUpdate();

            String selectSql = "SELECT "
                    + "p.product_id, p.product_name, p.quantity, p.reorder_level, p.price, "
                    + "IFNULL(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN oi.quantity ELSE 0 END), 0) AS total_sold "
                    + "FROM products p "
                    + "LEFT JOIN order_items oi ON p.product_id = oi.product_id "
                    + "LEFT JOIN orders o ON oi.order_id = o.order_id "
                    + "WHERE p.status IN ('ACTIVE', 'OUT_OF_STOCK', 'PENDING') "
                    + "GROUP BY p.product_id, p.product_name, p.quantity, p.reorder_level, p.price";

            selectPs = con.prepareStatement(selectSql);
            ResultSet rs = selectPs.executeQuery();

            String insertSql = "INSERT INTO ai_predictions "
                    + "(product_id, prediction_type, prediction_message, predicted_value, created_at) "
                    + "VALUES (?, ?, ?, ?, NOW())";

            insertPs = con.prepareStatement(insertSql);

            while (rs.next()) {

                int productId = rs.getInt("product_id");
                String productName = rs.getString("product_name");
                double quantity = rs.getDouble("quantity");
                double reorderLevel = rs.getDouble("reorder_level");
                double totalSold = rs.getDouble("total_sold");

                // Restock prediction
                if (quantity <= 0) {
                    addBatchPrediction(
                            insertPs,
                            productId,
                            "RESTOCK",
                            "Product " + productName + " is out of stock. Restock immediately.",
                            getRestockQuantity(quantity, reorderLevel, totalSold)
                    );

                } else if (quantity <= reorderLevel) {
                    addBatchPrediction(
                            insertPs,
                            productId,
                            "RESTOCK",
                            "Product " + productName + " is low in stock. Restock soon.",
                            getRestockQuantity(quantity, reorderLevel, totalSold)
                    );
                }

                // Demand prediction
                addBatchPrediction(
                        insertPs,
                        productId,
                        "DEMAND",
                        getDemandMessage(productName, totalSold),
                        totalSold
                );

                // Risk prediction
                addBatchPrediction(
                        insertPs,
                        productId,
                        "RISK",
                        getRiskMessage(productName, quantity, reorderLevel, totalSold),
                        getRiskValue(quantity, reorderLevel, totalSold)
                );
            }

            rs.close();

            insertPs.executeBatch();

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
            close(deletePs);
            close(selectPs);
            close(insertPs);

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void addBatchPrediction(PreparedStatement ps,
                                    int productId,
                                    String type,
                                    String message,
                                    double predictedValue)
            throws SQLException {

        ps.setInt(1, productId);
        ps.setString(2, type);
        ps.setString(3, message);
        ps.setDouble(4, predictedValue);
        ps.addBatch();
    }

    /* =========================
       GET AI INSIGHTS
       ========================= */

    public List<AIInsight> getAllAIInsights(String keyword, String predictionType) {

        List<AIInsight> list = new ArrayList<AIInsight>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("ap.prediction_id, ap.product_id, ");
        sql.append("p.product_name, c.category_name, u.full_name AS farmer_name, ");
        sql.append("ap.prediction_type, ap.prediction_message, ap.predicted_value, ");
        sql.append("p.quantity AS current_quantity, p.reorder_level, ");

        sql.append("(SELECT IFNULL(SUM(oi.quantity), 0) ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE oi.product_id = p.product_id ");
        sql.append("AND o.order_status = 'DELIVERED') AS total_sold, ");

        sql.append("ap.created_at ");
        sql.append("FROM ai_predictions ap ");
        sql.append("INNER JOIN products p ON ap.product_id = p.product_id ");
        sql.append("LEFT JOIN categories c ON p.category_id = c.category_id ");
        sql.append("LEFT JOIN farmers f ON p.farmer_id = f.farmer_id ");
        sql.append("LEFT JOIN users u ON f.user_id = u.user_id ");
        sql.append("WHERE 1=1 ");

        if (!isEmpty(keyword)) {
            sql.append("AND (p.product_name LIKE ? OR c.category_name LIKE ? OR u.full_name LIKE ? ");
            sql.append("OR ap.prediction_message LIKE ?) ");

            String searchText = "%" + keyword.trim() + "%";

            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
            params.add(searchText);
        }

        if (!isEmpty(predictionType)) {
            sql.append("AND ap.prediction_type = ? ");
            params.add(predictionType.trim());
        }

        sql.append("ORDER BY ap.prediction_id DESC");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapAIInsight(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<AIInsight> getFarmerAIInsights(int farmerId, String predictionType) {

        List<AIInsight> list = new ArrayList<AIInsight>();

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");
        sql.append("ap.prediction_id, ap.product_id, ");
        sql.append("p.product_name, c.category_name, u.full_name AS farmer_name, ");
        sql.append("ap.prediction_type, ap.prediction_message, ap.predicted_value, ");
        sql.append("p.quantity AS current_quantity, p.reorder_level, ");

        sql.append("(SELECT IFNULL(SUM(oi.quantity), 0) ");
        sql.append("FROM order_items oi ");
        sql.append("INNER JOIN orders o ON oi.order_id = o.order_id ");
        sql.append("WHERE oi.product_id = p.product_id ");
        sql.append("AND o.order_status = 'DELIVERED') AS total_sold, ");

        sql.append("ap.created_at ");
        sql.append("FROM ai_predictions ap ");
        sql.append("INNER JOIN products p ON ap.product_id = p.product_id ");
        sql.append("LEFT JOIN categories c ON p.category_id = c.category_id ");
        sql.append("LEFT JOIN farmers f ON p.farmer_id = f.farmer_id ");
        sql.append("LEFT JOIN users u ON f.user_id = u.user_id ");
        sql.append("WHERE p.farmer_id = ? ");

        params.add(farmerId);

        if (!isEmpty(predictionType)) {
            sql.append("AND ap.prediction_type = ? ");
            params.add(predictionType.trim());
        }

        sql.append("ORDER BY ap.prediction_id DESC");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql.toString());

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapAIInsight(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<AIInsight> getRestockPredictions() {
        return getAllAIInsights(null, "RESTOCK");
    }

    public List<AIInsight> getDemandPredictions() {
        return getAllAIInsights(null, "DEMAND");
    }

    public List<AIInsight> getRiskPredictions() {
        return getAllAIInsights(null, "RISK");
    }

    /* =========================
       FAST / SLOW MOVING PRODUCTS
       ========================= */

    public List<AIInsight> getFastMovingProducts() {

        String sql = "SELECT "
                + "0 AS prediction_id, p.product_id, p.product_name, "
                + "c.category_name, u.full_name AS farmer_name, "
                + "'FAST_MOVING' AS prediction_type, "
                + "CONCAT('Product ', p.product_name, ' is a fast moving product.') AS prediction_message, "
                + "IFNULL(SUM(oi.quantity), 0) AS predicted_value, "
                + "p.quantity AS current_quantity, p.reorder_level, "
                + "IFNULL(SUM(oi.quantity), 0) AS total_sold, "
                + "NOW() AS created_at "
                + "FROM products p "
                + "INNER JOIN order_items oi ON p.product_id = oi.product_id "
                + "INNER JOIN orders o ON oi.order_id = o.order_id "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "LEFT JOIN users u ON f.user_id = u.user_id "
                + "WHERE o.order_status = 'DELIVERED' "
                + "GROUP BY p.product_id, p.product_name, c.category_name, u.full_name, p.quantity, p.reorder_level "
                + "HAVING total_sold >= 10 "
                + "ORDER BY total_sold DESC";

        return getInsightList(sql, new ArrayList<Object>());
    }

    public List<AIInsight> getSlowMovingProducts() {

        String sql = "SELECT "
                + "0 AS prediction_id, p.product_id, p.product_name, "
                + "c.category_name, u.full_name AS farmer_name, "
                + "'SLOW_MOVING' AS prediction_type, "
                + "CONCAT('Product ', p.product_name, ' is a slow moving product.') AS prediction_message, "
                + "IFNULL(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN oi.quantity ELSE 0 END), 0) AS predicted_value, "
                + "p.quantity AS current_quantity, p.reorder_level, "
                + "IFNULL(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN oi.quantity ELSE 0 END), 0) AS total_sold, "
                + "NOW() AS created_at "
                + "FROM products p "
                + "LEFT JOIN order_items oi ON p.product_id = oi.product_id "
                + "LEFT JOIN orders o ON oi.order_id = o.order_id "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "LEFT JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.status = 'ACTIVE' "
                + "GROUP BY p.product_id, p.product_name, c.category_name, u.full_name, p.quantity, p.reorder_level "
                + "HAVING total_sold < 10 "
                + "ORDER BY total_sold ASC";

        return getInsightList(sql, new ArrayList<Object>());
    }

    public List<AIInsight> getLowStockProducts() {

        String sql = "SELECT "
                + "0 AS prediction_id, p.product_id, p.product_name, "
                + "c.category_name, u.full_name AS farmer_name, "
                + "'LOW_STOCK' AS prediction_type, "
                + "CONCAT('Product ', p.product_name, ' is low in stock.') AS prediction_message, "
                + "p.quantity AS predicted_value, "
                + "p.quantity AS current_quantity, p.reorder_level, "
                + "(SELECT IFNULL(SUM(oi.quantity), 0) "
                + " FROM order_items oi "
                + " INNER JOIN orders o ON oi.order_id = o.order_id "
                + " WHERE oi.product_id = p.product_id "
                + " AND o.order_status = 'DELIVERED') AS total_sold, "
                + "NOW() AS created_at "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "LEFT JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.quantity <= p.reorder_level "
                + "ORDER BY p.quantity ASC";

        return getInsightList(sql, new ArrayList<Object>());
    }

    /* =========================
       COUNTS
       ========================= */

    public int getTotalPredictionCount() {
        return getIntValue("SELECT COUNT(*) FROM ai_predictions");
    }

    public int getRestockPredictionCount() {
        return getIntValue("SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'RESTOCK'");
    }

    public int getDemandPredictionCount() {
        return getIntValue("SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'DEMAND'");
    }

    public int getRiskPredictionCount() {
        return getIntValue("SELECT COUNT(*) FROM ai_predictions WHERE prediction_type = 'RISK'");
    }

    public int getHighRiskProductCount() {

        String sql = "SELECT COUNT(*) "
                + "FROM products p "
                + "WHERE p.quantity <= p.reorder_level";

        return getIntValue(sql);
    }

    /* =========================
       CHART DATA
       ========================= */

    public String getPredictionTypeLabels() {

        String sql = "SELECT prediction_type AS label, COUNT(*) AS value "
                + "FROM ai_predictions "
                + "GROUP BY prediction_type "
                + "ORDER BY prediction_type ASC";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getPredictionTypeData() {

        String sql = "SELECT prediction_type AS label, COUNT(*) AS value "
                + "FROM ai_predictions "
                + "GROUP BY prediction_type "
                + "ORDER BY prediction_type ASC";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    public String getDemandProductLabels() {

        String sql = "SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value "
                + "FROM products p "
                + "LEFT JOIN order_items oi ON p.product_id = oi.product_id "
                + "LEFT JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE o.order_status = 'DELIVERED' "
                + "GROUP BY p.product_id, p.product_name "
                + "ORDER BY value DESC "
                + "LIMIT 5";

        return getJsonLabels(sql, new ArrayList<Object>());
    }

    public String getDemandProductData() {

        String sql = "SELECT p.product_name AS label, IFNULL(SUM(oi.quantity), 0) AS value "
                + "FROM products p "
                + "LEFT JOIN order_items oi ON p.product_id = oi.product_id "
                + "LEFT JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE o.order_status = 'DELIVERED' "
                + "GROUP BY p.product_id, p.product_name "
                + "ORDER BY value DESC "
                + "LIMIT 5";

        return getJsonValues(sql, new ArrayList<Object>());
    }

    /* =========================
       CRUD
       ========================= */

    public boolean addPrediction(int productId,
                                 String predictionType,
                                 String predictionMessage,
                                 double predictedValue) {

        String sql = "INSERT INTO ai_predictions "
                + "(product_id, prediction_type, prediction_message, predicted_value, created_at) "
                + "VALUES (?, ?, ?, ?, NOW())";

        return executeUpdate(sql, productId, predictionType, predictionMessage, predictedValue);
    }

    public boolean deletePrediction(int predictionId) {

        String sql = "DELETE FROM ai_predictions WHERE prediction_id = ?";

        return executeUpdate(sql, predictionId);
    }

    public boolean clearAllPredictions() {

        String sql = "DELETE FROM ai_predictions";

        executeUpdate(sql);
        return true;
    }

    /* =========================
       MAPPING
       ========================= */

    private AIInsight mapAIInsight(ResultSet rs) throws SQLException {

        AIInsight insight = new AIInsight();

        insight.setPredictionId(rs.getInt("prediction_id"));
        insight.setProductId(rs.getInt("product_id"));

        insight.setProductName(rs.getString("product_name"));
        insight.setFarmerName(rs.getString("farmer_name"));
        insight.setCategoryName(rs.getString("category_name"));

        insight.setPredictionType(rs.getString("prediction_type"));
        insight.setPredictionMessage(rs.getString("prediction_message"));
        insight.setPredictedValue(rs.getDouble("predicted_value"));

        insight.setCurrentQuantity(rs.getDouble("current_quantity"));
        insight.setReorderLevel(rs.getDouble("reorder_level"));
        insight.setTotalSold(rs.getDouble("total_sold"));

        insight.setDemandLevel(getDemandLevel(rs.getDouble("total_sold")));
        insight.setRiskLevel(getRiskLevel(
                rs.getDouble("current_quantity"),
                rs.getDouble("reorder_level"),
                rs.getDouble("total_sold")
        ));

        insight.setCreatedAt(rs.getString("created_at"));

        return insight;
    }

    /* =========================
       HELPER METHODS
       ========================= */

    private List<AIInsight> getInsightList(String sql, List<Object> params) {

        List<AIInsight> list = new ArrayList<AIInsight>();

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapAIInsight(rs));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    private boolean executeUpdate(String sql, Object... params) {

        boolean result = false;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            int rows = ps.executeUpdate();

            if (rows > 0) {
                result = true;
            }

            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return result;
    }

    private int getIntValue(String sql) {

        int value = 0;

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                value = rs.getInt(1);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return value;
    }

    private String getJsonLabels(String sql, List<Object> params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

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

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        json.append("]");

        return json.toString();
    }

    private String getJsonValues(String sql, List<Object> params) {

        StringBuilder json = new StringBuilder();
        json.append("[");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            setParameters(ps, params);

            ResultSet rs = ps.executeQuery();

            boolean first = true;

            while (rs.next()) {
                if (!first) {
                    json.append(",");
                }

                json.append(rs.getDouble("value"));

                first = false;
            }

            rs.close();
            ps.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }

        json.append("]");

        return json.toString();
    }

    private void setParameters(PreparedStatement ps, List<Object> params) throws SQLException {

        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    private double getRestockQuantity(double quantity, double reorderLevel, double totalSold) {

        double targetQuantity = reorderLevel * 2;

        if (totalSold > targetQuantity) {
            targetQuantity = totalSold;
        }

        double restockQuantity = targetQuantity - quantity;

        if (restockQuantity < 0) {
            restockQuantity = reorderLevel;
        }

        return restockQuantity;
    }

    private String getDemandMessage(String productName, double totalSold) {

        if (totalSold >= 50) {
            return "Product " + productName + " has high demand. Keep more stock available.";
        }

        if (totalSold >= 10) {
            return "Product " + productName + " has medium demand. Monitor stock regularly.";
        }

        if (totalSold > 0) {
            return "Product " + productName + " has low demand. Consider promotion.";
        }

        return "Product " + productName + " has no sales yet. Improve product visibility.";
    }

    private String getRiskMessage(String productName,
                                  double quantity,
                                  double reorderLevel,
                                  double totalSold) {

        String riskLevel = getRiskLevel(quantity, reorderLevel, totalSold);

        return "Product " + productName + " risk level is " + riskLevel + ".";
    }

    private double getRiskValue(double quantity,
                                double reorderLevel,
                                double totalSold) {

        if (quantity <= 0) {
            return 100;
        }

        if (quantity <= reorderLevel && totalSold >= 10) {
            return 80;
        }

        if (quantity <= reorderLevel) {
            return 60;
        }

        if (totalSold >= 50) {
            return 40;
        }

        return 20;
    }

    private String getDemandLevel(double totalSold) {

        if (totalSold >= 50) {
            return "HIGH";
        }

        if (totalSold >= 10) {
            return "MEDIUM";
        }

        if (totalSold > 0) {
            return "LOW";
        }

        return "NO_DEMAND";
    }

    private String getRiskLevel(double quantity,
                                double reorderLevel,
                                double totalSold) {

        if (quantity <= 0) {
            return "HIGH";
        }

        if (quantity <= reorderLevel && totalSold >= 10) {
            return "HIGH";
        }

        if (quantity <= reorderLevel) {
            return "MEDIUM";
        }

        return "LOW";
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

    private void close(PreparedStatement ps) {

        try {
            if (ps != null) {
                ps.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}