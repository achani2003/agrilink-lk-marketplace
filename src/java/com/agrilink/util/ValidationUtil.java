package com.agrilink.util;

public class ValidationUtil {

    private ValidationUtil() {
        // Prevent object creation
    }

    public static boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    public static boolean isValidEmail(String email) {
        if (isEmpty(email)) {
            return false;
        }

        String emailPattern = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$";
        return email.trim().matches(emailPattern);
    }

    public static boolean isValidPassword(String password) {
        if (isEmpty(password)) {
            return false;
        }

        return password.length() >= 5;
    }

    public static boolean isValidPhone(String phone) {
        if (isEmpty(phone)) {
            return false;
        }

        String phonePattern = "^[0-9]{10}$";
        return phone.trim().matches(phonePattern);
    }

    public static boolean isValidNIC(String nic) {
        if (isEmpty(nic)) {
            return false;
        }

        nic = nic.trim();

        String oldNicPattern = "^[0-9]{9}[vVxX]$";
        String newNicPattern = "^[0-9]{12}$";

        return nic.matches(oldNicPattern) || nic.matches(newNicPattern);
    }

    public static boolean isPositiveDouble(String value) {
        try {
            if (isEmpty(value)) {
                return false;
            }

            double number = Double.parseDouble(value.trim());
            return number > 0;

        } catch (NumberFormatException e) {
            return false;
        }
    }

    public static boolean isNonNegativeDouble(String value) {
        try {
            if (isEmpty(value)) {
                return false;
            }

            double number = Double.parseDouble(value.trim());
            return number >= 0;

        } catch (NumberFormatException e) {
            return false;
        }
    }

    public static boolean isPositiveInt(String value) {
        try {
            if (isEmpty(value)) {
                return false;
            }

            int number = Integer.parseInt(value.trim());
            return number > 0;

        } catch (NumberFormatException e) {
            return false;
        }
    }

    public static boolean isNonNegativeInt(String value) {
        try {
            if (isEmpty(value)) {
                return false;
            }

            int number = Integer.parseInt(value.trim());
            return number >= 0;

        } catch (NumberFormatException e) {
            return false;
        }
    }

    public static boolean isValidTextLength(String value, int minLength, int maxLength) {
        if (isEmpty(value)) {
            return false;
        }

        int length = value.trim().length();
        return length >= minLength && length <= maxLength;
    }

    public static boolean isValidRole(String role) {
        if (isEmpty(role)) {
            return false;
        }

        role = role.trim();

        return role.equals("ADMIN")
                || role.equals("FARMER")
                || role.equals("BUYER")
                || role.equals("DELIVERY_OFFICER")
                || role.equals("AGRI_OFFICER");
    }

    public static boolean isValidProductUnit(String unitType) {
        if (isEmpty(unitType)) {
            return false;
        }

        unitType = unitType.trim();

        return unitType.equals("KG")
                || unitType.equals("GRAM")
                || unitType.equals("BUNCH")
                || unitType.equals("PACKET")
                || unitType.equals("BOX")
                || unitType.equals("PIECE");
    }
}