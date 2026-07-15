package com.agrilink.service;

import com.agrilink.dao.AdminDAO;

public class AIService {

    private final AdminDAO adminDAO;

    public AIService() {
        adminDAO = new AdminDAO();
    }

    public boolean generateLowStockNotifications() {
        return adminDAO.generateLowStockNotifications();
    }

    public String getStockAdvice(double quantity, double reorderLevel) {

        if (quantity <= 0) {
            return "Product is out of stock. Please restock immediately.";
        }

        if (quantity <= reorderLevel) {
            return "Product stock is low. Please update stock soon.";
        }

        if (quantity <= reorderLevel + 5) {
            return "Product stock is getting low. Monitor this product carefully.";
        }

        return "Product stock level is good.";
    }

    public String getSalesMovementAdvice(double totalSold) {

        if (totalSold >= 50) {
            return "Fast moving product. Keep more stock available.";
        }

        if (totalSold >= 10) {
            return "Normal moving product. Continue monitoring sales.";
        }

        if (totalSold > 0) {
            return "Slow moving product. Consider promotion or price review.";
        }

        return "No sales yet. Try improving product visibility.";
    }

    public String getPriceSuggestion(double currentPrice, double averageMarketPrice) {

        if (currentPrice <= 0) {
            return "Invalid product price.";
        }

        if (averageMarketPrice <= 0) {
            return "Not enough market data for price suggestion.";
        }

        if (currentPrice > averageMarketPrice) {
            return "Your price is higher than average. Consider reducing price.";
        }

        if (currentPrice < averageMarketPrice) {
            return "Your price is lower than average. You may increase price slightly.";
        }

        return "Your price is similar to market average.";
    }

    public String getDemandLevel(double totalSold) {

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

    public String getProductRiskLevel(double quantity,
                                      double reorderLevel,
                                      double totalSold) {

        if (quantity <= 0) {
            return "HIGH RISK";
        }

        if (quantity <= reorderLevel && totalSold >= 10) {
            return "HIGH RISK";
        }

        if (quantity <= reorderLevel) {
            return "MEDIUM RISK";
        }

        return "LOW RISK";
    }
}