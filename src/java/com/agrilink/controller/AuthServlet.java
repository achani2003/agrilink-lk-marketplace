package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Types;

import java.util.HashMap;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "AuthServlet", urlPatterns = {"/auth", "/AuthServlet"})
public class AuthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "loginPage";
        }

        switch (action) {

            case "login":
            case "loginPage":
                showLoginPage(request, response);
                break;

            case "register":
            case "registerPage":
                showRegisterPage(request, response);
                break;

            case "logout":
                logout(request, response);
                break;

            case "dashboard":
                redirectToDashboard(request, response);
                break;

            default:
                showLoginPage(request, response);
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
            action = "login";
        }

        switch (action) {

            case "login":
                login(request, response);
                break;

            case "register":
                register(request, response);
                break;

            case "logout":
                logout(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/auth?action=loginPage");
                break;
        }
    }

    private void showLoginPage(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session != null && session.getAttribute("loggedUser") != null) {
            redirectToDashboard(request, response);
            return;
        }

        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    private void showRegisterPage(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session != null && session.getAttribute("loggedUser") != null) {
            redirectToDashboard(request, response);
            return;
        }

        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    private void login(HttpServletRequest request,
                       HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (isEmpty(email) || isEmpty(password)) {
            request.setAttribute("errorMessage", "Email and password are required.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        email = email.trim().toLowerCase();

        String sql = "SELECT u.user_id, "
                + "u.role_id, "
                + "u.full_name, "
                + "u.email, "
                + "u.phone, "
                + "u.status, "
                + "u.email_verified, "
                + "r.role_name "
                + "FROM users u "
                + "JOIN roles r ON u.role_id = r.role_id "
                + "WHERE u.email = ? "
                + "AND u.password_hash = SHA2(?, 256) "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {
                    request.setAttribute("errorMessage", "Invalid email or password.");
                    request.setAttribute("email", email);
                    request.getRequestDispatcher("/login.jsp").forward(request, response);
                    return;
                }

                String status = rs.getString("status");

                if (!"ACTIVE".equalsIgnoreCase(status)) {
                    request.setAttribute("errorMessage", "Your account is not active.");
                    request.setAttribute("email", email);
                    request.getRequestDispatcher("/login.jsp").forward(request, response);
                    return;
                }

                int userId = rs.getInt("user_id");
                int roleId = rs.getInt("role_id");
                String fullName = rs.getString("full_name");
                String roleName = rs.getString("role_name");

                HttpSession oldSession = request.getSession(false);

                if (oldSession != null) {
                    oldSession.invalidate();
                }

                HttpSession session = request.getSession(true);
                session.setMaxInactiveInterval(60 * 60);

                Map<String, Object> loggedUser = new HashMap<>();

                loggedUser.put("userId", userId);
                loggedUser.put("roleId", roleId);
                loggedUser.put("fullName", fullName);
                loggedUser.put("email", rs.getString("email"));
                loggedUser.put("phone", rs.getString("phone"));
                loggedUser.put("status", status);
                loggedUser.put("emailVerified", rs.getInt("email_verified"));
                loggedUser.put("roleName", roleName);

                session.setAttribute("loggedUser", loggedUser);
                session.setAttribute("userId", userId);
                session.setAttribute("roleId", roleId);
                session.setAttribute("fullName", fullName);
                session.setAttribute("email", rs.getString("email"));
                session.setAttribute("role", roleName);
                session.setAttribute("roleName", roleName);

                loadRoleSpecificIds(con, session, userId, roleName);
                updateLastLogin(con, userId);

                redirectByRole(request, response, roleName);
            }

        } catch (Exception e) {
            e.printStackTrace();

            request.setAttribute("errorMessage", "Server error. Please try again.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    private void register(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String accountType = request.getParameter("accountType");

        if (isEmpty(accountType)) {
            accountType = request.getParameter("role");
        }

        if (isEmpty(accountType)) {
            accountType = request.getParameter("userType");
        }

        accountType = normalizeAccountType(accountType);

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

        Double latitude = getDoubleParameterObject(request, "latitude");
        Double longitude = getDoubleParameterObject(request, "longitude");

        keepRegisterFormData(request);

        if (!"BUYER".equals(accountType) && !"FARMER".equals(accountType)) {
            request.setAttribute("errorMessage", "Please select Buyer or Farmer account type.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (isEmpty(fullName)
                || isEmpty(email)
                || isEmpty(phone)
                || isEmpty(password)
                || isEmpty(confirmPassword)
                || isEmpty(district)
                || isEmpty(city)
                || isEmpty(addressLine)) {

            request.setAttribute("errorMessage", "Please fill all required fields.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        email = email.trim().toLowerCase();

        if (!isValidEmail(email)) {
            request.setAttribute("errorMessage", "Please enter a valid email address.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (password.length() < 5) {
            request.setAttribute("errorMessage", "Password must have at least 5 characters.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "Password and confirm password do not match.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if ("FARMER".equals(accountType)) {

            if (isEmpty(farmName) || isEmpty(nic)) {
                request.setAttribute("errorMessage", "Farm name and NIC are required for farmer registration.");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }
        }

        Connection con = null;
        PreparedStatement userPs = null;
        ResultSet generatedKeys = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            if (isEmailExists(con, email)) {
                con.rollback();

                request.setAttribute("errorMessage", "This email already exists.");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            int roleId = getRoleId(con, accountType);

            if (roleId <= 0) {
                con.rollback();

                request.setAttribute("errorMessage", "Invalid account role.");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            String userSql = "INSERT INTO users "
                    + "(role_id, full_name, email, phone, password_hash, status, email_verified) "
                    + "VALUES (?, ?, ?, ?, SHA2(?, 256), 'ACTIVE', 0)";

            userPs = con.prepareStatement(userSql, PreparedStatement.RETURN_GENERATED_KEYS);

            userPs.setInt(1, roleId);
            userPs.setString(2, fullName.trim());
            userPs.setString(3, email);
            userPs.setString(4, phone.trim());
            userPs.setString(5, password);

            int rows = userPs.executeUpdate();

            if (rows <= 0) {
                con.rollback();

                request.setAttribute("errorMessage", "User registration failed.");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            generatedKeys = userPs.getGeneratedKeys();

            if (!generatedKeys.next()) {
                con.rollback();

                request.setAttribute("errorMessage", "User ID creation failed.");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            int userId = generatedKeys.getInt(1);

            if ("BUYER".equals(accountType)) {
                insertBuyer(con, userId, district, city, addressLine);
                createBuyerCart(con, userId);

            } else if ("FARMER".equals(accountType)) {
                insertFarmer(
                        con,
                        userId,
                        farmName,
                        nic,
                        district,
                        city,
                        addressLine,
                        farmDescription,
                        latitude,
                        longitude
                );
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/login?success=registered");

        } catch (Exception e) {

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

            request.setAttribute("errorMessage", "Server error. Registration failed.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);

        } finally {

            try {
                if (generatedKeys != null) {
                    generatedKeys.close();
                }

                if (userPs != null) {
                    userPs.close();
                }

                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void logout(HttpServletRequest request,
                        HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.removeAttribute("loggedUser");
            session.removeAttribute("userId");
            session.removeAttribute("roleId");
            session.removeAttribute("fullName");
            session.removeAttribute("email");
            session.removeAttribute("role");
            session.removeAttribute("roleName");
            session.removeAttribute("farmerId");
            session.removeAttribute("buyerId");
            session.removeAttribute("deliveryOfficerId");
            session.removeAttribute("officerId");

            session.invalidate();
        }

        response.sendRedirect(request.getContextPath()
                + "/login?success=logout");
    }

    private void redirectToDashboard(HttpServletRequest request,
                                     HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath()
                    + "/login");
            return;
        }

        String role = getSessionString(session, "role");

        if (isEmpty(role)) {
            role = getSessionString(session, "roleName");
        }

        redirectByRole(request, response, role);
    }

    private void redirectByRole(HttpServletRequest request,
                                HttpServletResponse response,
                                String role)
            throws IOException {

        String contextPath = request.getContextPath();

        if (role == null) {
            response.sendRedirect(contextPath + "/login");
            return;
        }

        role = role.trim().toUpperCase();

        switch (role) {

            case "ADMIN":
                response.sendRedirect(contextPath + "/admin?action=dashboard");
                break;

            case "FARMER":
                response.sendRedirect(contextPath + "/farmer?action=dashboard");
                break;

            case "BUYER":
                response.sendRedirect(contextPath + "/buyer?action=dashboard");
                break;

            case "DELIVERY_OFFICER":
                response.sendRedirect(contextPath + "/delivery?action=dashboard");
                break;

            case "AGRI_OFFICER":
                response.sendRedirect(contextPath + "/admin?action=dashboard");
                break;

            default:
                response.sendRedirect(contextPath + "/dashboard");
                break;
        }
    }

    private void loadRoleSpecificIds(Connection con,
                                     HttpSession session,
                                     int userId,
                                     String roleName)
            throws Exception {

        if (roleName == null) {
            return;
        }

        roleName = roleName.trim().toUpperCase();

        if ("FARMER".equals(roleName)) {

            int farmerId = getSingleId(
                    con,
                    "SELECT farmer_id FROM farmers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (farmerId > 0) {
                session.setAttribute("farmerId", farmerId);
            }

        } else if ("BUYER".equals(roleName)) {

            int buyerId = getSingleId(
                    con,
                    "SELECT buyer_id FROM buyers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (buyerId > 0) {
                session.setAttribute("buyerId", buyerId);
            }

        } else if ("DELIVERY_OFFICER".equals(roleName)) {

            int deliveryOfficerId = getSingleId(
                    con,
                    "SELECT delivery_officer_id FROM delivery_officers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (deliveryOfficerId > 0) {
                session.setAttribute("deliveryOfficerId", deliveryOfficerId);
            }

        } else if ("AGRI_OFFICER".equals(roleName)) {

            int officerId = getSingleId(
                    con,
                    "SELECT officer_id FROM agri_officers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (officerId > 0) {
                session.setAttribute("officerId", officerId);
            }
        }
    }

    private int getSingleId(Connection con,
                            String sql,
                            int userId)
            throws Exception {

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }

        return 0;
    }

    private void updateLastLogin(Connection con,
                                 int userId)
            throws Exception {

        String sql = "UPDATE users SET last_login = NOW() WHERE user_id = ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    private int getRoleId(Connection con,
                          String roleName)
            throws Exception {

        String sql = "SELECT role_id FROM roles WHERE role_name = ? LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, roleName);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getInt("role_id");
                }
            }
        }

        return 0;
    }

    private boolean isEmailExists(Connection con,
                                  String email)
            throws Exception {

        String sql = "SELECT user_id FROM users WHERE email = ? LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private void insertBuyer(Connection con,
                             int userId,
                             String district,
                             String city,
                             String addressLine)
            throws Exception {

        String sql = "INSERT INTO buyers "
                + "(user_id, district, city, address_line) "
                + "VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, district.trim());
            ps.setString(3, city.trim());
            ps.setString(4, addressLine.trim());

            ps.executeUpdate();
        }
    }

    private void createBuyerCart(Connection con,
                                 int userId)
            throws Exception {

        int buyerId = getSingleId(
                con,
                "SELECT buyer_id FROM buyers WHERE user_id = ? LIMIT 1",
                userId
        );

        if (buyerId <= 0) {
            return;
        }

        String sql = "INSERT INTO carts (buyer_id) VALUES (?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, buyerId);
            ps.executeUpdate();
        }
    }

    private void insertFarmer(Connection con,
                              int userId,
                              String farmName,
                              String nic,
                              String district,
                              String city,
                              String addressLine,
                              String farmDescription,
                              Double latitude,
                              Double longitude)
            throws Exception {

        String sql = "INSERT INTO farmers "
                + "(user_id, farm_name, nic, district, city, address_line, "
                + "farm_description, latitude, longitude, verification_status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, farmName.trim());
            ps.setString(3, nic.trim());
            ps.setString(4, district.trim());
            ps.setString(5, city.trim());
            ps.setString(6, addressLine.trim());
            ps.setString(7, trimOrNull(farmDescription));

            if (latitude == null) {
                ps.setNull(8, Types.DECIMAL);
            } else {
                ps.setDouble(8, latitude);
            }

            if (longitude == null) {
                ps.setNull(9, Types.DECIMAL);
            } else {
                ps.setDouble(9, longitude);
            }

            ps.executeUpdate();
        }
    }

    private void keepRegisterFormData(HttpServletRequest request) {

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

        request.setAttribute("latitude", request.getParameter("latitude"));
        request.setAttribute("longitude", request.getParameter("longitude"));
    }

    private String normalizeAccountType(String accountType) {

        if (accountType == null) {
            return "";
        }

        accountType = accountType.trim().toUpperCase();

        if (accountType.equals("BUYER")) {
            return "BUYER";
        }

        if (accountType.equals("FARMER")) {
            return "FARMER";
        }

        return "";
    }

    private Double getDoubleParameterObject(HttpServletRequest request,
                                            String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return null;
            }

            return Double.parseDouble(value.trim());

        } catch (Exception e) {
            return null;
        }
    }

    private String getSessionString(HttpSession session,
                                    String name) {

        if (session == null) {
            return "";
        }

        Object value = session.getAttribute(name);

        if (value == null) {
            return "";
        }

        return value.toString();
    }

    private boolean isValidEmail(String email) {

        if (isEmpty(email)) {
            return false;
        }

        return email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$");
    }

    private String trimOrNull(String value) {

        if (value == null || value.trim().isEmpty()) {
            return null;
        }

        return value.trim();
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}