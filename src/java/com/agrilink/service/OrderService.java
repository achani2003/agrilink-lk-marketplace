package com.agrilink.service;

import com.agrilink.dao.AdminDAO;
import com.agrilink.dao.BuyerDAO;
import com.agrilink.dao.FarmerDAO;
import com.agrilink.model.Order;

import java.util.List;

public class OrderService {

    private final AdminDAO adminDAO;
    private final BuyerDAO buyerDAO;
    private final FarmerDAO farmerDAO;

    public OrderService() {
        adminDAO = new AdminDAO();
        buyerDAO = new BuyerDAO();
        farmerDAO = new FarmerDAO();
    }

    /* =========================
       ADMIN ORDERS
       ========================= */

    public List<Order> getAdminOrders(String keyword,
                                      String status,
                                      String paymentStatus) {

        return adminDAO.getOrders(keyword, status, paymentStatus);
    }

    public boolean adminAcceptOrder(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        return adminDAO.acceptOrder(orderId);
    }

    public boolean adminCancelOrder(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        return adminDAO.cancelOrder(orderId);
    }

    public boolean sendToDelivery(int orderId) {

        if (orderId <= 0) {
            return false;
        }

        return adminDAO.sendToDelivery(orderId);
    }

    /* =========================
       FARMER ORDERS
       ========================= */

    public List<Order> getFarmerOrders(int farmerId,
                                       String keyword,
                                       String status,
                                       String paymentStatus) {

        if (farmerId <= 0) {
            return null;
        }

        return farmerDAO.getFarmerOrders(farmerId, keyword, status, paymentStatus);
    }

    public boolean farmerAcceptOrder(int farmerId, int orderId) {

        if (farmerId <= 0 || orderId <= 0) {
            return false;
        }

        return farmerDAO.acceptOrder(farmerId, orderId);
    }

    public boolean farmerRejectOrder(int farmerId, int orderId) {

        if (farmerId <= 0 || orderId <= 0) {
            return false;
        }

        return farmerDAO.rejectOrder(farmerId, orderId);
    }

    public boolean markPacking(int farmerId, int orderId) {

        if (farmerId <= 0 || orderId <= 0) {
            return false;
        }

        return farmerDAO.markPacking(farmerId, orderId);
    }

    public boolean markReady(int farmerId, int orderId) {

        if (farmerId <= 0 || orderId <= 0) {
            return false;
        }

        return farmerDAO.markReady(farmerId, orderId);
    }

    /* =========================
       BUYER ORDERS
       ========================= */

    public List<Order> getBuyerOrders(int buyerId,
                                      String keyword,
                                      String status,
                                      String paymentStatus) {

        if (buyerId <= 0) {
            return null;
        }

        return buyerDAO.getBuyerOrders(buyerId, keyword, status, paymentStatus);
    }

    public boolean placeOrder(int buyerId,
                              String paymentMethod,
                              String district,
                              String city,
                              String deliveryAddress,
                              String notes) {

        if (buyerId <= 0) {
            return false;
        }

        if (isEmpty(paymentMethod)
                || isEmpty(district)
                || isEmpty(city)
                || isEmpty(deliveryAddress)) {

            return false;
        }

        return buyerDAO.placeOrder(
                buyerId,
                paymentMethod.trim(),
                district.trim(),
                city.trim(),
                deliveryAddress.trim(),
                clean(notes)
        );
    }

    public boolean buyerCancelOrder(int buyerId, int orderId) {

        if (buyerId <= 0 || orderId <= 0) {
            return false;
        }

        return buyerDAO.cancelOrder(buyerId, orderId);
    }

    /* =========================
       STATUS HELPERS
       ========================= */

    public boolean canBuyerCancel(String orderStatus) {
        return "PENDING".equals(orderStatus);
    }

    public boolean canFarmerAccept(String orderStatus) {
        return "PENDING".equals(orderStatus);
    }

    public boolean canFarmerReject(String orderStatus) {
        return "PENDING".equals(orderStatus);
    }

    public boolean canMarkPacking(String orderStatus) {
        return "ACCEPTED".equals(orderStatus);
    }

    public boolean canMarkReady(String orderStatus) {
        return "PACKING".equals(orderStatus);
    }

    public String getOrderStatusDisplayName(String status) {

        if ("PENDING".equals(status)) {
            return "Pending";
        }

        if ("ACCEPTED".equals(status)) {
            return "Accepted";
        }

        if ("PACKING".equals(status)) {
            return "Packing";
        }

        if ("READY_FOR_DELIVERY".equals(status)) {
            return "Ready for Delivery";
        }

        if ("OUT_FOR_DELIVERY".equals(status)) {
            return "Out for Delivery";
        }

        if ("DELIVERED".equals(status)) {
            return "Delivered";
        }

        if ("REJECTED".equals(status)) {
            return "Rejected";
        }

        if ("CANCELLED".equals(status)) {
            return "Cancelled";
        }

        return "Unknown";
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String clean(String value) {

        if (value == null) {
            return "";
        }

        return value.trim();
    }
}