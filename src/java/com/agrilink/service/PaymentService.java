package com.agrilink.service;

public class PaymentService {

    public static final String CASH_ON_DELIVERY = "CASH_ON_DELIVERY";
    public static final String BANK_TRANSFER = "BANK_TRANSFER";
    public static final String CARD = "CARD";

    public static final String PAYMENT_PENDING = "PENDING";
    public static final String PAYMENT_PAID = "PAID";
    public static final String PAYMENT_FAILED = "FAILED";
    public static final String PAYMENT_REFUNDED = "REFUNDED";

    public boolean isValidPaymentMethod(String paymentMethod) {

        if (isEmpty(paymentMethod)) {
            return false;
        }

        return CASH_ON_DELIVERY.equals(paymentMethod)
                || BANK_TRANSFER.equals(paymentMethod)
                || CARD.equals(paymentMethod);
    }

    public String getInitialPaymentStatus(String paymentMethod) {

        if (!isValidPaymentMethod(paymentMethod)) {
            return PAYMENT_PENDING;
        }

        return PAYMENT_PENDING;
    }

    public String getPaymentMethodDisplayName(String paymentMethod) {

        if (CASH_ON_DELIVERY.equals(paymentMethod)) {
            return "Cash on Delivery";
        }

        if (BANK_TRANSFER.equals(paymentMethod)) {
            return "Bank Transfer";
        }

        if (CARD.equals(paymentMethod)) {
            return "Card Payment";
        }

        return "Unknown";
    }

    public double calculateGrandTotal(double subtotal,
                                      double deliveryFee,
                                      double discount) {

        if (subtotal < 0) {
            subtotal = 0;
        }

        if (deliveryFee < 0) {
            deliveryFee = 0;
        }

        if (discount < 0) {
            discount = 0;
        }

        double grandTotal = subtotal + deliveryFee - discount;

        if (grandTotal < 0) {
            return 0;
        }

        return grandTotal;
    }

    public boolean isPaid(String paymentStatus) {
        return PAYMENT_PAID.equals(paymentStatus);
    }

    public boolean isPaymentPending(String paymentStatus) {
        return PAYMENT_PENDING.equals(paymentStatus);
    }

    public boolean isPaymentFailed(String paymentStatus) {
        return PAYMENT_FAILED.equals(paymentStatus);
    }

    public boolean isRefunded(String paymentStatus) {
        return PAYMENT_REFUNDED.equals(paymentStatus);
    }

    public String getPaymentStatusDisplayName(String paymentStatus) {

        if (PAYMENT_PENDING.equals(paymentStatus)) {
            return "Pending";
        }

        if (PAYMENT_PAID.equals(paymentStatus)) {
            return "Paid";
        }

        if (PAYMENT_FAILED.equals(paymentStatus)) {
            return "Failed";
        }

        if (PAYMENT_REFUNDED.equals(paymentStatus)) {
            return "Refunded";
        }

        return "Unknown";
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}