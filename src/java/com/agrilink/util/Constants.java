package com.agrilink.util;

public class Constants {

    private Constants() {
    }

    public static final String APP_NAME = "Agrilink LK";
    public static final String APP_VERSION = "1.0.0";

    // User roles
    public static final String ROLE_ADMIN = "ADMIN";
    public static final String ROLE_FARMER = "FARMER";
    public static final String ROLE_BUYER = "BUYER";
    public static final String ROLE_DELIVERY_OFFICER = "DELIVERY_OFFICER";
    public static final String ROLE_AGRI_OFFICER = "AGRI_OFFICER";

    // User status
    public static final String STATUS_ACTIVE = "ACTIVE";
    public static final String STATUS_PENDING = "PENDING";
    public static final String STATUS_BLOCKED = "BLOCKED";
    public static final String STATUS_INACTIVE = "INACTIVE";

    // Product status
    public static final String PRODUCT_ACTIVE = "ACTIVE";
    public static final String PRODUCT_PENDING = "PENDING";
    public static final String PRODUCT_OUT_OF_STOCK = "OUT_OF_STOCK";
    public static final String PRODUCT_BLOCKED = "BLOCKED";

    // Order status
    public static final String ORDER_PENDING = "PENDING";
    public static final String ORDER_ACCEPTED = "ACCEPTED";
    public static final String ORDER_PACKING = "PACKING";
    public static final String ORDER_READY_FOR_DELIVERY = "READY_FOR_DELIVERY";
    public static final String ORDER_OUT_FOR_DELIVERY = "OUT_FOR_DELIVERY";
    public static final String ORDER_DELIVERED = "DELIVERED";
    public static final String ORDER_REJECTED = "REJECTED";
    public static final String ORDER_CANCELLED = "CANCELLED";

    // Payment status
    public static final String PAYMENT_PENDING = "PENDING";
    public static final String PAYMENT_PAID = "PAID";
    public static final String PAYMENT_FAILED = "FAILED";
    public static final String PAYMENT_REFUNDED = "REFUNDED";

    // Payment methods
    public static final String PAYMENT_CASH_ON_DELIVERY = "CASH_ON_DELIVERY";
    public static final String PAYMENT_BANK_TRANSFER = "BANK_TRANSFER";
    public static final String PAYMENT_CARD = "CARD";

    // Farmer verification
    public static final String VERIFICATION_PENDING = "PENDING";
    public static final String VERIFICATION_VERIFIED = "VERIFIED";
    public static final String VERIFICATION_REJECTED = "REJECTED";

    // Unit types
    public static final String UNIT_KG = "KG";
    public static final String UNIT_GRAM = "GRAM";
    public static final String UNIT_BUNCH = "BUNCH";
    public static final String UNIT_PACKET = "PACKET";
    public static final String UNIT_BOX = "BOX";
    public static final String UNIT_PIECE = "PIECE";

    // Upload folders
    public static final String PRODUCT_UPLOAD_FOLDER = "uploads/products";
    public static final String FARMER_DOCUMENT_FOLDER = "uploads/farmer-documents";

    // Default values
    public static final double DEFAULT_DELIVERY_FEE = 300.00;
    public static final double DEFAULT_DISCOUNT = 0.00;

    // Session names
    public static final String SESSION_USER = "loggedUser";
    public static final String SESSION_USER_ID = "userId";
    public static final String SESSION_ROLE = "role";
    public static final String SESSION_FULL_NAME = "fullName";
    public static final String SESSION_EMAIL = "email";
}