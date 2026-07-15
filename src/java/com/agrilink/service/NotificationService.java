package com.agrilink.service;

import com.agrilink.dao.AdminDAO;
import com.agrilink.model.Notification;

import java.util.List;

public class NotificationService {

    private final AdminDAO adminDAO;

    public NotificationService() {
        adminDAO = new AdminDAO();
    }

    public List<Notification> getNotifications(String keyword,
                                               String type,
                                               String readStatus) {

        return adminDAO.getNotifications(keyword, type, readStatus);
    }

    public boolean addNotification(int userId,
                                   String notificationType,
                                   String title,
                                   String message) {

        if (userId <= 0) {
            return false;
        }

        if (isEmpty(notificationType) || isEmpty(title) || isEmpty(message)) {
            return false;
        }

        return adminDAO.addNotification(
                userId,
                notificationType.trim(),
                title.trim(),
                message.trim()
        );
    }

    public boolean markNotificationRead(int notificationId) {

        if (notificationId <= 0) {
            return false;
        }

        return adminDAO.markNotificationRead(notificationId);
    }

    public boolean markAllNotificationsRead() {
        return adminDAO.markAllNotificationsRead();
    }

    public boolean deleteNotification(int notificationId) {

        if (notificationId <= 0) {
            return false;
        }

        return adminDAO.deleteNotification(notificationId);
    }

    public boolean clearOldNotifications() {
        return adminDAO.clearOldNotifications();
    }

    public boolean createLowStockNotification(int userId,
                                              String productName,
                                              double quantity) {

        if (userId <= 0 || isEmpty(productName)) {
            return false;
        }

        String title = "Low Stock Alert";
        String message = productName + " stock is low. Current quantity: " + quantity;

        return addNotification(userId, "LOW_STOCK", title, message);
    }

    public boolean createOrderNotification(int userId,
                                           String orderNo,
                                           String status) {

        if (userId <= 0 || isEmpty(orderNo) || isEmpty(status)) {
            return false;
        }

        String title = "Order Update";
        String message = "Order " + orderNo + " status changed to " + status;

        return addNotification(userId, "ORDER", title, message);
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}