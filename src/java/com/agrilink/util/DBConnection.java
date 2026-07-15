package com.agrilink.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL = "jdbc:mysql://localhost:3306/agrilink_lk_db?useSSL=false";
    private static final String USERNAME = "root";
    private static final String PASSWORD = "";

    private DBConnection() {
        // Prevent object creation
    }

    public static Connection getConnection() throws SQLException {

        Connection connection = null;

        try {
            Class.forName("com.mysql.jdbc.Driver");
            connection = DriverManager.getConnection(URL, USERNAME, PASSWORD);
            System.out.println("Database connected successfully.");

        } catch (ClassNotFoundException e) {
            System.out.println("MySQL JDBC Driver not found.");
            e.printStackTrace();

        } catch (SQLException e) {
            System.out.println("Database connection failed.");
            e.printStackTrace();
            throw e;
        }

        return connection;
    }
}