package com.agrilink.dao;

import com.agrilink.model.User;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class UserDAO {

    public User login(String email, String password) {

        User user = null;

        String sql = "SELECT u.user_id, u.role_id, r.role_name, u.full_name, "
                + "u.email, u.phone, u.status, u.email_verified, "
                + "u.last_login, u.created_at, u.updated_at "
                + "FROM users u "
                + "INNER JOIN roles r ON u.role_id = r.role_id "
                + "WHERE u.email = ? "
                + "AND u.password_hash = SHA2(?, 256) "
                + "AND u.status = 'ACTIVE'";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, email);
            ps.setString(2, password);

            rs = ps.executeQuery();

            if (rs.next()) {
                user = new User();

                user.setUserId(rs.getInt("user_id"));
                user.setRoleId(rs.getInt("role_id"));
                user.setRoleName(rs.getString("role_name"));
                user.setFullName(rs.getString("full_name"));
                user.setEmail(rs.getString("email"));
                user.setPhone(rs.getString("phone"));
                user.setStatus(rs.getString("status"));
                user.setEmailVerified(rs.getInt("email_verified"));
                user.setLastLogin(rs.getString("last_login"));
                user.setCreatedAt(rs.getString("created_at"));
                user.setUpdatedAt(rs.getString("updated_at"));

                updateLastLogin(user.getUserId());
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }

        return user;
    }

    public boolean isEmailExists(String email) {

        boolean exists = false;

        String sql = "SELECT user_id FROM users WHERE email = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, email);

            rs = ps.executeQuery();

            if (rs.next()) {
                exists = true;
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }

        return exists;
    }

    public boolean registerBuyer(User user, String district, String city, String addressLine) {

        boolean success = false;

        Connection con = null;
        PreparedStatement userPs = null;
        PreparedStatement buyerPs = null;
        ResultSet generatedKeys = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            int roleId = getRoleIdByName(con, "BUYER");

            if (roleId <= 0) {
                con.rollback();
                return false;
            }

            String userSql = "INSERT INTO users "
                    + "(role_id, full_name, email, phone, password_hash, status, email_verified, created_at, updated_at) "
                    + "VALUES (?, ?, ?, ?, SHA2(?, 256), 'ACTIVE', 1, NOW(), NOW())";

            userPs = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);

            userPs.setInt(1, roleId);
            userPs.setString(2, user.getFullName());
            userPs.setString(3, user.getEmail());
            userPs.setString(4, user.getPhone());
            userPs.setString(5, user.getPasswordHash());

            int userInserted = userPs.executeUpdate();

            if (userInserted <= 0) {
                con.rollback();
                return false;
            }

            generatedKeys = userPs.getGeneratedKeys();

            if (!generatedKeys.next()) {
                con.rollback();
                return false;
            }

            int userId = generatedKeys.getInt(1);

            String buyerSql = "INSERT INTO buyers "
                    + "(user_id, district, city, address_line) "
                    + "VALUES (?, ?, ?, ?)";

            buyerPs = con.prepareStatement(buyerSql);

            buyerPs.setInt(1, userId);
            buyerPs.setString(2, district);
            buyerPs.setString(3, city);
            buyerPs.setString(4, addressLine);

            int buyerInserted = buyerPs.executeUpdate();

            if (buyerInserted <= 0) {
                con.rollback();
                return false;
            }

            createRegistrationNotification(
                    con,
                    userId,
                    "BUYER",
                    user.getFullName(),
                    user.getEmail(),
                    user.getPhone(),
                    district,
                    city
            );

            con.commit();
            success = true;

        } catch (Exception e) {
            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

        } finally {
            closeResultSet(generatedKeys);
            closeStatement(buyerPs);
            closeStatement(userPs);

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            closeConnection(con);
        }

        return success;
    }

    public boolean registerFarmer(User user, String farmName, String nic,
                                  String district, String city,
                                  String addressLine, String farmDescription) {

        boolean success = false;

        Connection con = null;
        PreparedStatement userPs = null;
        PreparedStatement farmerPs = null;
        ResultSet generatedKeys = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            int roleId = getRoleIdByName(con, "FARMER");

            if (roleId <= 0) {
                con.rollback();
                return false;
            }

            String userSql = "INSERT INTO users "
                    + "(role_id, full_name, email, phone, password_hash, status, email_verified, created_at, updated_at) "
                    + "VALUES (?, ?, ?, ?, SHA2(?, 256), 'ACTIVE', 1, NOW(), NOW())";

            userPs = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);

            userPs.setInt(1, roleId);
            userPs.setString(2, user.getFullName());
            userPs.setString(3, user.getEmail());
            userPs.setString(4, user.getPhone());
            userPs.setString(5, user.getPasswordHash());

            int userInserted = userPs.executeUpdate();

            if (userInserted <= 0) {
                con.rollback();
                return false;
            }

            generatedKeys = userPs.getGeneratedKeys();

            if (!generatedKeys.next()) {
                con.rollback();
                return false;
            }

            int userId = generatedKeys.getInt(1);

            String farmerSql = "INSERT INTO farmers "
                    + "(user_id, farm_name, nic, district, city, address_line, farm_description, verification_status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING')";

            farmerPs = con.prepareStatement(farmerSql);

            farmerPs.setInt(1, userId);
            farmerPs.setString(2, farmName);
            farmerPs.setString(3, nic);
            farmerPs.setString(4, district);
            farmerPs.setString(5, city);
            farmerPs.setString(6, addressLine);
            farmerPs.setString(7, farmDescription);

            int farmerInserted = farmerPs.executeUpdate();

            if (farmerInserted <= 0) {
                con.rollback();
                return false;
            }

            createRegistrationNotification(
                    con,
                    userId,
                    "FARMER",
                    user.getFullName(),
                    user.getEmail(),
                    user.getPhone(),
                    district,
                    city
            );

            con.commit();
            success = true;

        } catch (Exception e) {
            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

        } finally {
            closeResultSet(generatedKeys);
            closeStatement(farmerPs);
            closeStatement(userPs);

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            closeConnection(con);
        }

        return success;
    }

    private void createRegistrationNotification(Connection con,
                                                int userId,
                                                String accountType,
                                                String fullName,
                                                String email,
                                                String phone,
                                                String district,
                                                String city) throws Exception {

        if (con == null || userId <= 0 || accountType == null) {
            return;
        }

        /*
            IMPORTANT:
            notifications.notification_type enum does not support NEW_BUYER / NEW_FARMER.
            Use ACCOUNT because buyer/farmer registration is an account-related notification.
        */
        String notificationType = "ACCOUNT";
        String title;
        String message;

        if ("FARMER".equalsIgnoreCase(accountType)) {

            title = "New Farmer Registered";
            message = "New farmer " + fullName
                    + " has registered. District: " + district
                    + ", City: " + city
                    + ", Email: " + email
                    + ", Phone: " + phone
                    + ". Please review the farmer account.";

        } else if ("BUYER".equalsIgnoreCase(accountType)) {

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

        PreparedStatement ps = null;

        try {
            ps = con.prepareStatement(sql);

            ps.setInt(1, userId);
            ps.setString(2, notificationType);
            ps.setString(3, title);
            ps.setString(4, message);

            ps.executeUpdate();

        } finally {
            closeStatement(ps);
        }
    }

    public User getUserById(int userId) {

        User user = null;

        String sql = "SELECT u.user_id, u.role_id, r.role_name, u.full_name, "
                + "u.email, u.phone, u.status, u.email_verified, "
                + "u.last_login, u.created_at, u.updated_at "
                + "FROM users u "
                + "INNER JOIN roles r ON u.role_id = r.role_id "
                + "WHERE u.user_id = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            rs = ps.executeQuery();

            if (rs.next()) {
                user = new User();

                user.setUserId(rs.getInt("user_id"));
                user.setRoleId(rs.getInt("role_id"));
                user.setRoleName(rs.getString("role_name"));
                user.setFullName(rs.getString("full_name"));
                user.setEmail(rs.getString("email"));
                user.setPhone(rs.getString("phone"));
                user.setStatus(rs.getString("status"));
                user.setEmailVerified(rs.getInt("email_verified"));
                user.setLastLogin(rs.getString("last_login"));
                user.setCreatedAt(rs.getString("created_at"));
                user.setUpdatedAt(rs.getString("updated_at"));
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }

        return user;
    }

    public int getRoleIdByName(String roleName) {

        int roleId = 0;

        String sql = "SELECT role_id FROM roles WHERE role_name = ? LIMIT 1";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, roleName);

            rs = ps.executeQuery();

            if (rs.next()) {
                roleId = rs.getInt("role_id");
            }

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }

        return roleId;
    }

    private int getRoleIdByName(Connection con, String roleName) throws Exception {

        int roleId = 0;

        String sql = "SELECT role_id FROM roles WHERE role_name = ? LIMIT 1";

        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            ps = con.prepareStatement(sql);

            ps.setString(1, roleName);

            rs = ps.executeQuery();

            if (rs.next()) {
                roleId = rs.getInt("role_id");
            }

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
        }

        return roleId;
    }

    private void updateLastLogin(int userId) {

        String sql = "UPDATE users SET last_login = NOW() WHERE user_id = ?";

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, userId);
            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private void closeResultSet(ResultSet rs) {

        if (rs != null) {
            try {
                rs.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void closeStatement(PreparedStatement ps) {

        if (ps != null) {
            try {
                ps.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void closeConnection(Connection con) {

        if (con != null) {
            try {
                con.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}