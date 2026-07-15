package com.agrilink.service;

import com.agrilink.dao.UserDAO;
import com.agrilink.model.User;

import javax.servlet.http.HttpSession;

public class AuthService {

    private final UserDAO userDAO;

    public AuthService() {
        userDAO = new UserDAO();
    }

    public User login(String email, String password) {

        if (isEmpty(email) || isEmpty(password)) {
            return null;
        }

        return userDAO.login(email.trim(), password.trim());
    }

    public boolean isLoggedIn(HttpSession session) {

        if (session == null) {
            return false;
        }

        return session.getAttribute("loggedUser") != null;
    }

    public boolean hasRole(HttpSession session, String roleName) {

        if (!isLoggedIn(session) || isEmpty(roleName)) {
            return false;
        }

        Object role = session.getAttribute("role");

        if (role == null) {
            return false;
        }

        return roleName.equals(role.toString());
    }

    public int getUserId(HttpSession session) {

        if (session == null) {
            return 0;
        }

        Object value = session.getAttribute("userId");

        if (value == null) {
            return 0;
        }

        if (value instanceof Integer) {
            return ((Integer) value).intValue();
        }

        try {
            return Integer.parseInt(value.toString());
        } catch (Exception e) {
            return 0;
        }
    }

    public String getRole(HttpSession session) {

        if (session == null) {
            return "";
        }

        Object value = session.getAttribute("role");

        if (value == null) {
            return "";
        }

        return value.toString();
    }

    public String getFullName(HttpSession session) {

        if (session == null) {
            return "";
        }

        Object value = session.getAttribute("fullName");

        if (value == null) {
            return "";
        }

        return value.toString();
    }

    public String getEmail(HttpSession session) {

        if (session == null) {
            return "";
        }

        Object value = session.getAttribute("email");

        if (value == null) {
            return "";
        }

        return value.toString();
    }

    public String getRedirectUrlByRole(String role) {

        if ("ADMIN".equals(role)) {
            return "/admin?action=dashboard";

        } else if ("FARMER".equals(role)) {
            return "/farmer?action=dashboard";

        } else if ("BUYER".equals(role)) {
            return "/buyer?action=dashboard";

        } else if ("DELIVERY_OFFICER".equals(role)) {
            return "/delivery/dashboard.jsp";

        } else if ("AGRI_OFFICER".equals(role)) {
            return "/officer/dashboard.jsp";
        }

        return "/login";
    }

    public boolean isAdmin(HttpSession session) {
        return hasRole(session, "ADMIN");
    }

    public boolean isFarmer(HttpSession session) {
        return hasRole(session, "FARMER");
    }

    public boolean isBuyer(HttpSession session) {
        return hasRole(session, "BUYER");
    }

    public boolean isDeliveryOfficer(HttpSession session) {
        return hasRole(session, "DELIVERY_OFFICER");
    }

    public boolean isAgriOfficer(HttpSession session) {
        return hasRole(session, "AGRI_OFFICER");
    }

    public void logout(HttpSession session) {

        if (session != null) {
            session.invalidate();
        }
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}