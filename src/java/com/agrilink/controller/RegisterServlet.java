package com.agrilink.controller;

import com.agrilink.dao.UserDAO;
import com.agrilink.model.User;
import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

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

            if ("ADMIN".equals(role)) {
                response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
                return;

            } else if ("FARMER".equals(role)) {
                response.sendRedirect(request.getContextPath() + "/farmer?action=dashboard");
                return;

            } else if ("BUYER".equals(role)) {
                response.sendRedirect(request.getContextPath() + "/buyer?action=dashboard");
                return;

            } else if ("DELIVERY_OFFICER".equals(role)) {
                response.sendRedirect(request.getContextPath() + "/delivery?action=dashboard");
                return;

            } else if ("AGRI_OFFICER".equals(role)) {
                response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
                return;
            }
        }

        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String accountType = request.getParameter("accountType");
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        String district = request.getParameter("district");
        String city = request.getParameter("city");
        String addressLine = request.getParameter("addressLine");

        String farmName = request.getParameter("farmName");
        String nic = request.getParameter("nic");
        String farmDescription = request.getParameter("farmDescription");

        if (isEmpty(accountType) || isEmpty(fullName) || isEmpty(email)
                || isEmpty(phone) || isEmpty(password) || isEmpty(confirmPassword)
                || isEmpty(district) || isEmpty(city) || isEmpty(addressLine)) {

            request.setAttribute("errorMessage", "Please fill all required fields.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        accountType = accountType.trim().toUpperCase();

        if (!"BUYER".equals(accountType) && !"FARMER".equals(accountType)) {
            request.setAttribute("errorMessage", "Invalid account type.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (!isValidEmail(email)) {
            request.setAttribute("errorMessage", "Please enter a valid email address.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "Password and confirm password do not match.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (password.trim().length() < 5) {
            request.setAttribute("errorMessage", "Password must have at least 5 characters.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (userDAO.isEmailExists(email.trim())) {
            request.setAttribute("errorMessage", "This email is already registered.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if ("FARMER".equals(accountType)) {

            if (isEmpty(farmName) || isEmpty(nic) || isEmpty(farmDescription)) {
                request.setAttribute("errorMessage", "Please fill all farmer details.");
                keepFormData(request);
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }
        }

        User user = new User();

        user.setFullName(fullName.trim());
        user.setEmail(email.trim());
        user.setPhone(phone.trim());

        /*
            Do not hash password here.
            UserDAO should save it using MySQL SHA2(password, 256).
        */
        user.setPasswordHash(password.trim());

        boolean success = false;

        if ("BUYER".equals(accountType)) {

            success = userDAO.registerBuyer(
                    user,
                    district.trim(),
                    city.trim(),
                    addressLine.trim()
            );

        } else if ("FARMER".equals(accountType)) {

            success = userDAO.registerFarmer(
                    user,
                    farmName.trim(),
                    nic.trim(),
                    district.trim(),
                    city.trim(),
                    addressLine.trim(),
                    farmDescription.trim()
            );
        }

        if (success) {

            /*
                NEW FIX:
                After buyer/farmer registration success,
                create notification record in notifications table.
            */
            int registeredUserId = getUserIdByEmail(email.trim());

            if (registeredUserId > 0) {
                createRegistrationNotification(
                        registeredUserId,
                        accountType,
                        fullName.trim(),
                        email.trim(),
                        phone.trim(),
                        district.trim(),
                        city.trim()
                );
            }

            response.sendRedirect(request.getContextPath()
                    + "/login?success=registered");

        } else {
            request.setAttribute("errorMessage", "Registration failed. Please try again.");
            keepFormData(request);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }

    private int getUserIdByEmail(String email) {

        if (isEmpty(email)) {
            return 0;
        }

        String sql = "SELECT user_id FROM users WHERE email = ? LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, email.trim());

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("user_id");
            }

            return 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return 0;

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private void createRegistrationNotification(int userId,
                                                String accountType,
                                                String fullName,
                                                String email,
                                                String phone,
                                                String district,
                                                String city) {

        if (userId <= 0 || isEmpty(accountType)) {
            return;
        }

        String notificationType;
        String title;
        String message;

        if ("FARMER".equalsIgnoreCase(accountType)) {

            notificationType = "NEW_FARMER";
            title = "New Farmer Registered";
            message = "New farmer " + fullName
                    + " has registered. District: " + district
                    + ", City: " + city
                    + ", Email: " + email
                    + ", Phone: " + phone
                    + ". Please review the farmer account.";

        } else if ("BUYER".equalsIgnoreCase(accountType)) {

            notificationType = "NEW_BUYER";
            title = "New Buyer Registered";
            message = "New buyer " + fullName
                    + " has registered. District: " + district
                    + ", City: " + city
                    + ", Email: " + email
                    + ", Phone: " + phone
                    + ".";

        } else {
            return;
        }

        String sql = "INSERT INTO notifications "
                + "(user_id, notification_type, title, message, is_read, created_at) "
                + "VALUES (?, ?, ?, ?, 0, NOW())";

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, userId);
            ps.setString(2, notificationType);
            ps.setString(3, title);
            ps.setString(4, message);

            ps.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private void keepFormData(HttpServletRequest request) {

        request.setAttribute("accountType", request.getParameter("accountType"));
        request.setAttribute("fullName", request.getParameter("fullName"));
        request.setAttribute("email", request.getParameter("email"));
        request.setAttribute("phone", request.getParameter("phone"));
        request.setAttribute("district", request.getParameter("district"));
        request.setAttribute("city", request.getParameter("city"));
        request.setAttribute("addressLine", request.getParameter("addressLine"));
        request.setAttribute("farmName", request.getParameter("farmName"));
        request.setAttribute("nic", request.getParameter("nic"));
        request.setAttribute("farmDescription", request.getParameter("farmDescription"));
    }

    private boolean isValidEmail(String email) {

        if (isEmpty(email)) {
            return false;
        }

        String emailRegex = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$";
        return email.trim().matches(emailRegex);
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private void closeResultSet(ResultSet rs) {

        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void closeStatement(PreparedStatement ps) {

        if (ps != null) {
            try {
                ps.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void closeConnection(Connection con) {

        if (con != null) {
            try {
                con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}