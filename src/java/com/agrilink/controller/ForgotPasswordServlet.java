package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Types;

import java.util.Random;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgot-password", "/ForgotPasswordServlet"})
public class ForgotPasswordServlet extends HttpServlet {

    private static final int RESET_CODE_EXPIRE_MINUTES = 15;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "form";
        }

        switch (action) {

            case "form":
                showForgotPasswordPage(request, response);
                break;

            case "reset":
            case "resetForm":
                showResetPasswordPage(request, response);
                break;

            default:
                showForgotPasswordPage(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "requestReset";
        }

        switch (action) {

            case "requestReset":
            case "forgot":
            case "send":
                requestPasswordReset(request, response);
                break;

            case "resetPassword":
            case "reset":
            case "updatePassword":
                resetPassword(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/forgot-password");
                break;
        }
    }

    private void showForgotPasswordPage(HttpServletRequest request,
                                        HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }

    private void showResetPasswordPage(HttpServletRequest request,
                                       HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("passwordResetUserId") == null
                || session.getAttribute("passwordResetEmail") == null) {

            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=session_expired");
            return;
        }

        if (isResetCodeExpired(session)) {
            clearResetSession(session);

            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=code_expired");
            return;
        }

        request.setAttribute("email", session.getAttribute("passwordResetEmail"));
        forwardResetPage(request, response);
    }

    private void requestPasswordReset(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");

        if (isEmpty(email)) {
            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=empty");
            return;
        }

        email = email.trim().toLowerCase();

        if (!isValidEmail(email)) {
            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=invalid_email");
            return;
        }

        UserResetInfo userInfo = getUserResetInfo(email);

        if (userInfo == null) {
            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=not_found");
            return;
        }

        if (!"ACTIVE".equalsIgnoreCase(userInfo.status)) {
            request.setAttribute("errorMessage", "Your account is not active. Please contact admin.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            return;
        }

        String resetCode = generateResetCode();
        long expireTime = System.currentTimeMillis()
                + (RESET_CODE_EXPIRE_MINUTES * 60L * 1000L);

        HttpSession session = request.getSession(true);

        session.setAttribute("passwordResetUserId", userInfo.userId);
        session.setAttribute("passwordResetEmail", userInfo.email);
        session.setAttribute("passwordResetCode", resetCode);
        session.setAttribute("passwordResetExpireTime", expireTime);

        insertNotification(
                userInfo.userId,
                "Password Reset Code",
                "Your password reset code is " + resetCode
                        + ". This code expires in "
                        + RESET_CODE_EXPIRE_MINUTES + " minutes.",
                "ACCOUNT"
        );

        request.setAttribute("successMessage",
                "Password reset code generated successfully. "
                + "Use this code to reset your password: " + resetCode);

        request.setAttribute("email", userInfo.email);
        request.setAttribute("resetCodeForTesting", resetCode);

        forwardResetPage(request, response);
    }

    private void resetPassword(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("passwordResetUserId") == null
                || session.getAttribute("passwordResetEmail") == null
                || session.getAttribute("passwordResetCode") == null) {

            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=session_expired");
            return;
        }

        if (isResetCodeExpired(session)) {
            clearResetSession(session);

            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=code_expired");
            return;
        }

        String resetCode = request.getParameter("resetCode");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (isEmpty(resetCode)
                || isEmpty(newPassword)
                || isEmpty(confirmPassword)) {

            request.setAttribute("errorMessage", "Please fill all required fields.");
            request.setAttribute("email", session.getAttribute("passwordResetEmail"));
            forwardResetPage(request, response);
            return;
        }

        String sessionCode = session.getAttribute("passwordResetCode").toString();

        if (!sessionCode.equals(resetCode.trim())) {
            request.setAttribute("errorMessage", "Invalid reset code.");
            request.setAttribute("email", session.getAttribute("passwordResetEmail"));
            forwardResetPage(request, response);
            return;
        }

        if (newPassword.length() < 5) {
            request.setAttribute("errorMessage", "Password must have at least 5 characters.");
            request.setAttribute("email", session.getAttribute("passwordResetEmail"));
            forwardResetPage(request, response);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "New password and confirm password do not match.");
            request.setAttribute("email", session.getAttribute("passwordResetEmail"));
            forwardResetPage(request, response);
            return;
        }

        int userId = getSessionInt(session, "passwordResetUserId");

        if (userId <= 0) {
            clearResetSession(session);

            response.sendRedirect(request.getContextPath()
                    + "/forgot-password?error=session_expired");
            return;
        }

        boolean success = updatePassword(userId, newPassword);

        if (success) {
            insertNotification(
                    userId,
                    "Password Changed",
                    "Your account password was changed successfully.",
                    "ACCOUNT"
            );

            clearResetSession(session);

            response.sendRedirect(request.getContextPath()
                    + "/login?success=password_reset");

        } else {
            request.setAttribute("errorMessage", "Password reset failed. Please try again.");
            request.setAttribute("email", session.getAttribute("passwordResetEmail"));
            forwardResetPage(request, response);
        }
    }

    private UserResetInfo getUserResetInfo(String email) {

        String sql = "SELECT user_id, full_name, email, status "
                + "FROM users "
                + "WHERE email = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    UserResetInfo info = new UserResetInfo();

                    info.userId = rs.getInt("user_id");
                    info.fullName = rs.getString("full_name");
                    info.email = rs.getString("email");
                    info.status = rs.getString("status");

                    return info;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }

    private boolean updatePassword(int userId, String newPassword) {

        String sql = "UPDATE users "
                + "SET password_hash = SHA2(?, 256), "
                + "updated_at = CURRENT_TIMESTAMP "
                + "WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, newPassword);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private boolean insertNotification(int userId,
                                       String title,
                                       String message,
                                       String type) {

        String sql = "INSERT INTO notifications "
                + "(user_id, title, message, notification_type) "
                + "VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);

            if (isEmpty(type)) {
                ps.setString(4, "ACCOUNT");
            } else {
                ps.setString(4, type.trim().toUpperCase());
            }

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private void forwardResetPage(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        String resetPage = "/reset-password.jsp";

        if (getServletContext().getResource(resetPage) != null) {
            request.getRequestDispatcher(resetPage).forward(request, response);
        } else {
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
        }
    }

    private boolean isResetCodeExpired(HttpSession session) {

        try {
            Object value = session.getAttribute("passwordResetExpireTime");

            if (value == null) {
                return true;
            }

            long expireTime;

            if (value instanceof Long) {
                expireTime = (Long) value;
            } else {
                expireTime = Long.parseLong(value.toString());
            }

            return System.currentTimeMillis() > expireTime;

        } catch (Exception e) {
            return true;
        }
    }

    private void clearResetSession(HttpSession session) {

        if (session == null) {
            return;
        }

        session.removeAttribute("passwordResetUserId");
        session.removeAttribute("passwordResetEmail");
        session.removeAttribute("passwordResetCode");
        session.removeAttribute("passwordResetExpireTime");
    }

    private String generateResetCode() {

        Random random = new Random();

        int code = 100000 + random.nextInt(900000);

        return String.valueOf(code);
    }

    private boolean isValidEmail(String email) {

        if (isEmpty(email)) {
            return false;
        }

        return email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$");
    }

    private int getSessionInt(HttpSession session, String name) {

        try {
            if (session == null) {
                return 0;
            }

            Object value = session.getAttribute(name);

            if (value == null) {
                return 0;
            }

            if (value instanceof Integer) {
                return (Integer) value;
            }

            return Integer.parseInt(value.toString());

        } catch (Exception e) {
            return 0;
        }
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private static class UserResetInfo {

        private int userId;
        private String fullName;
        private String email;
        private String status;
    }
}