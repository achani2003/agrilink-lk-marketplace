package com.agrilink.controller;

import com.agrilink.dao.UserDAO;
import com.agrilink.model.User;
import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session != null && session.getAttribute("loggedUser") != null) {

            String role = (String) session.getAttribute("role");

            redirectByRole(request, response, role);
            return;
        }

        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (isEmpty(email) || isEmpty(password)) {
            request.setAttribute("errorMessage", "Email and password are required.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.login(email.trim(), password.trim());

        if (user == null) {
            request.setAttribute("errorMessage", "Invalid email or password.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        String role = user.getRoleName();

        if (isEmpty(role)) {
            request.setAttribute("errorMessage", "Invalid user role.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        role = role.trim().toUpperCase();

        HttpSession session = request.getSession();

        session.setAttribute("loggedUser", user);
        session.setAttribute("userId", user.getUserId());
        session.setAttribute("fullName", user.getFullName());
        session.setAttribute("email", user.getEmail());
        session.setAttribute("role", role);
        session.setAttribute("roleName", role);

        setRoleSpecificSessionData(session, user.getUserId(), role);
        updateLastLogin(user.getUserId());

        redirectByRole(request, response, role);
    }

    private void redirectByRole(HttpServletRequest request,
                                HttpServletResponse response,
                                String role)
            throws IOException {

        if (role == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        role = role.trim().toUpperCase();

        switch (role) {

            case "ADMIN":
                response.sendRedirect(request.getContextPath()
                        + "/admin?action=dashboard");
                break;

            case "FARMER":
                response.sendRedirect(request.getContextPath()
                        + "/farmer?action=dashboard");
                break;

            case "BUYER":
                response.sendRedirect(request.getContextPath()
                        + "/buyer?action=dashboard");
                break;

            case "DELIVERY_OFFICER":
                response.sendRedirect(request.getContextPath()
                        + "/delivery?action=dashboard");
                break;

            case "AGRI_OFFICER":
                response.sendRedirect(request.getContextPath()
                        + "/officer?action=dashboard");
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/login?error=invalid_role");
                break;
        }
    }

    private void setRoleSpecificSessionData(HttpSession session,
                                            int userId,
                                            String role) {

        if ("FARMER".equals(role)) {

            int farmerId = getFarmerIdByUserId(userId);

            if (farmerId > 0) {
                session.setAttribute("farmerId", farmerId);
            }

        } else if ("BUYER".equals(role)) {

            int buyerId = getBuyerIdByUserId(userId);

            if (buyerId > 0) {
                session.setAttribute("buyerId", buyerId);
            }

        } else if ("DELIVERY_OFFICER".equals(role)) {

            int deliveryOfficerId = getDeliveryOfficerIdByUserId(userId);

            if (deliveryOfficerId > 0) {
                session.setAttribute("deliveryOfficerId", deliveryOfficerId);
            }

        } else if ("AGRI_OFFICER".equals(role)) {

            int officerId = getAgriOfficerIdByUserId(userId);

            if (officerId > 0) {
                session.setAttribute("officerId", officerId);
            }
        }
    }

    private int getFarmerIdByUserId(int userId) {

        String sql = "SELECT farmer_id FROM farmers WHERE user_id = ? LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("farmer_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private int getBuyerIdByUserId(int userId) {

        String sql = "SELECT buyer_id FROM buyers WHERE user_id = ? LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("buyer_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private int getDeliveryOfficerIdByUserId(int userId) {

        String sql = "SELECT delivery_officer_id "
                + "FROM delivery_officers "
                + "WHERE user_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("delivery_officer_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private int getAgriOfficerIdByUserId(int userId) {

        String sql = "SELECT officer_id "
                + "FROM agri_officers "
                + "WHERE user_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("officer_id");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private void updateLastLogin(int userId) {

        String sql = "UPDATE users SET last_login = NOW() WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}