package com.agrilink.model;

public class Delivery {

    private int deliveryId;
    private int orderId;
    private String orderNo;
    private String orderStatus;
    private double grandTotal;

    private int deliveryOfficerId;
    private String deliveryOfficerName;
    private String deliveryOfficerPhone;
    private String vehicleNo;

    private String buyerName;
    private String buyerEmail;
    private String buyerPhone;

    private String deliveryStatus;
    private String pickupAddress;
    private String deliveryAddress;
    private String deliveryNote;

    private String assignedAt;
    private String deliveredAt;
    private String createdAt;

    public Delivery() {
    }

    public int getDeliveryId() {
        return deliveryId;
    }

    public void setDeliveryId(int deliveryId) {
        this.deliveryId = deliveryId;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }
    
    public String getOrderNo() {
        return orderNo;
    }

    public void setOrderNo(String orderNo) {
        this.orderNo = orderNo;
    }

    public String getOrderStatus() {
        return orderStatus;
    }

    public void setOrderStatus(String orderStatus) {
        this.orderStatus = orderStatus;
    }

    public double getGrandTotal() {
        return grandTotal;
    }

    public void setGrandTotal(double grandTotal) {
        this.grandTotal = grandTotal;
    }

    public int getDeliveryOfficerId() {
        return deliveryOfficerId;
    }

    public void setDeliveryOfficerId(int deliveryOfficerId) {
        this.deliveryOfficerId = deliveryOfficerId;
    }

    public String getDeliveryOfficerName() {
        return deliveryOfficerName;
    }

    public void setDeliveryOfficerName(String deliveryOfficerName) {
        this.deliveryOfficerName = deliveryOfficerName;
    }

    public String getDeliveryOfficerPhone() {
        return deliveryOfficerPhone;
    }

    public void setDeliveryOfficerPhone(String deliveryOfficerPhone) {
        this.deliveryOfficerPhone = deliveryOfficerPhone;
    }

    public String getVehicleNo() {
        return vehicleNo;
    }

    public void setVehicleNo(String vehicleNo) {
        this.vehicleNo = vehicleNo;
    }

    public String getBuyerName() {
        return buyerName;
    }

    public void setBuyerName(String buyerName) {
        this.buyerName = buyerName;
    }

    public String getBuyerEmail() {
        return buyerEmail;
    }

    public void setBuyerEmail(String buyerEmail) {
        this.buyerEmail = buyerEmail;
    }

    public String getBuyerPhone() {
        return buyerPhone;
    }

    public void setBuyerPhone(String buyerPhone) {
        this.buyerPhone = buyerPhone;
    }

    public String getDeliveryStatus() {
        return deliveryStatus;
    }

    public void setDeliveryStatus(String deliveryStatus) {
        this.deliveryStatus = deliveryStatus;
    }

    public String getPickupAddress() {
        return pickupAddress;
    }

    public void setPickupAddress(String pickupAddress) {
        this.pickupAddress = pickupAddress;
    }

    public String getDeliveryAddress() {
        return deliveryAddress;
    }

    public void setDeliveryAddress(String deliveryAddress) {
        this.deliveryAddress = deliveryAddress;
    }

    public String getDeliveryNote() {
        return deliveryNote;
    }

    public void setDeliveryNote(String deliveryNote) {
        this.deliveryNote = deliveryNote;
    }

    public String getAssignedAt() {
        return assignedAt;
    }

    public void setAssignedAt(String assignedAt) {
        this.assignedAt = assignedAt;
    }

    public String getDeliveredAt() {
        return deliveredAt;
    }

    public void setDeliveredAt(String deliveredAt) {
        this.deliveredAt = deliveredAt;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }
}