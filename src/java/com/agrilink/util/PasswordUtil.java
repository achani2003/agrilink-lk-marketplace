package com.agrilink.util;

import java.security.MessageDigest;

public class PasswordUtil {

    private PasswordUtil() {
        // Prevent object creation
    }

    public static String hashPassword(String password) {

        String hashedPassword = null;

        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");

            byte[] bytes = md.digest(password.getBytes("UTF-8"));

            StringBuilder sb = new StringBuilder();

            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }

            hashedPassword = sb.toString();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return hashedPassword;
    }

    public static boolean checkPassword(String plainPassword, String hashedPassword) {

        if (plainPassword == null || hashedPassword == null) {
            return false;
        }

        String newHash = hashPassword(plainPassword);

        return hashedPassword.equals(newHash);
    }
}