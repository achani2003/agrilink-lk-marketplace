package com.agrilink.service;

import com.agrilink.dao.AdminDAO;

import java.util.List;
import java.util.Map;

public class DeliveryService {

    private final AdminDAO adminDAO;

    public DeliveryService() {
        this.adminDAO = new AdminDAO();
    }

    /*
        Fixed:
        AdminDAO.getDeliveries() returns List<Map<String, Object>>,
        not List<Delivery>.
    */
    public List<Map<String, Object>> getDeliveries(String keyword, String status) {
        return adminDAO.getDeliveries(keyword, status);
    }

    /*
        Fixed:
        assignDelivery() uses deliveryId, not orderId.
    */
    public boolean assignDelivery(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        return adminDAO.assignDelivery(deliveryId);
    }

    public boolean markPickedUp(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        /*
            Your system converts PICKED_UP to OUT_FOR_DELIVERY.
        */
        return adminDAO.markOutForDelivery(deliveryId);
    }

    public boolean markOutForDelivery(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        return adminDAO.markOutForDelivery(deliveryId);
    }

    public boolean markDelivered(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        return adminDAO.markDelivered(deliveryId);
    }

    public boolean markDeliveryFailed(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        return adminDAO.markDeliveryFailed(deliveryId);
    }

    public boolean cancelDelivery(int deliveryId) {

        if (deliveryId <= 0) {
            return false;
        }

        return adminDAO.cancelDelivery(deliveryId);
    }

    public boolean updateDeliveryStatus(int deliveryId, String status) {

        if (deliveryId <= 0 || isEmpty(status)) {
            return false;
        }

        return adminDAO.updateDeliveryStatusByDeliveryId(
                deliveryId,
                normalizeDeliveryStatus(status)
        );
    }

    public String getDeliveryStatusDisplayName(String status) {

        String value = normalizeDeliveryStatus(status);

        if ("PENDING".equals(value)) {
            return "Pending";
        }

        if ("ASSIGNED".equals(value)) {
            return "Assigned";
        }

        if ("OUT_FOR_DELIVERY".equals(value)) {
            return "Out for Delivery";
        }

        if ("DELIVERED".equals(value)) {
            return "Delivered";
        }

        if ("CANCELLED".equals(value)) {
            return "Cancelled";
        }

        return "Pending";
    }

    public String getDeliveryStatusBadgeClass(String status) {

        String value = normalizeDeliveryStatus(status);

        if ("DELIVERED".equals(value)) {
            return "badge-green";
        }

        if ("OUT_FOR_DELIVERY".equals(value)) {
            return "badge-blue";
        }

        if ("ASSIGNED".equals(value) || "PENDING".equals(value)) {
            return "badge-orange";
        }

        if ("CANCELLED".equals(value)) {
            return "badge-red";
        }

        return "badge-gray";
    }

    private String normalizeDeliveryStatus(String status) {

        if (status == null || status.trim().isEmpty()) {
            return "PENDING";
        }

        String value = status.trim().toUpperCase();

        if ("PENDING".equals(value) || "NOT_ASSIGNED".equals(value)) {
            return "PENDING";
        }

        if ("ASSIGNED".equals(value)) {
            return "ASSIGNED";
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
            return "CANCELLED";
        }

        return "PENDING";
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}