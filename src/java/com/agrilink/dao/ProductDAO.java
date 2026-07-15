package com.agrilink.dao;

import com.agrilink.model.Product;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {

    public List<Product> getAllProducts() {

        List<Product> list = new ArrayList<Product>();

        String sql = "SELECT p.product_id, p.farmer_id, p.category_id, "
                + "p.product_name, p.description, p.unit_type, p.price, "
                + "p.quantity, p.reorder_level, p.available_from, p.status, "
                + "p.is_featured, p.created_at, p.updated_at, "
                + "c.category_name, f.farm_name, u.full_name AS farmer_name "
                + "FROM products p "
                + "INNER JOIN categories c ON p.category_id = c.category_id "
                + "INNER JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "ORDER BY p.product_id DESC";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Product product = mapProduct(rs);
                list.add(product);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Product> getProductsByFarmerId(int farmerId) {

        List<Product> list = new ArrayList<Product>();

        String sql = "SELECT p.product_id, p.farmer_id, p.category_id, "
                + "p.product_name, p.description, p.unit_type, p.price, "
                + "p.quantity, p.reorder_level, p.available_from, p.status, "
                + "p.is_featured, p.created_at, p.updated_at, "
                + "c.category_name, f.farm_name, u.full_name AS farmer_name "
                + "FROM products p "
                + "INNER JOIN categories c ON p.category_id = c.category_id "
                + "INNER JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.farmer_id = ? "
                + "ORDER BY p.product_id DESC";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, farmerId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Product product = mapProduct(rs);
                list.add(product);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Product> getMarketplaceProducts() {

        List<Product> list = new ArrayList<Product>();

        String sql = "SELECT p.product_id, p.farmer_id, p.category_id, "
                + "p.product_name, p.description, p.unit_type, p.price, "
                + "p.quantity, p.reorder_level, p.available_from, p.status, "
                + "p.is_featured, p.created_at, p.updated_at, "
                + "c.category_name, f.farm_name, u.full_name AS farmer_name "
                + "FROM products p "
                + "INNER JOIN categories c ON p.category_id = c.category_id "
                + "INNER JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.status = 'ACTIVE' AND p.quantity > 0 "
                + "ORDER BY p.product_id DESC";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Product product = mapProduct(rs);
                list.add(product);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public Product getProductById(int productId) {

        Product product = null;

        String sql = "SELECT p.product_id, p.farmer_id, p.category_id, "
                + "p.product_name, p.description, p.unit_type, p.price, "
                + "p.quantity, p.reorder_level, p.available_from, p.status, "
                + "p.is_featured, p.created_at, p.updated_at, "
                + "c.category_name, f.farm_name, u.full_name AS farmer_name "
                + "FROM products p "
                + "INNER JOIN categories c ON p.category_id = c.category_id "
                + "INNER JOIN farmers f ON p.farmer_id = f.farmer_id "
                + "INNER JOIN users u ON f.user_id = u.user_id "
                + "WHERE p.product_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, productId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                product = mapProduct(rs);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return product;
    }

    public boolean addProduct(Product product) {

        boolean success = false;

        String sql = "INSERT INTO products "
                + "(farmer_id, category_id, product_name, description, unit_type, "
                + "price, quantity, reorder_level, available_from, status, is_featured) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, product.getFarmerId());
            ps.setInt(2, product.getCategoryId());
            ps.setString(3, product.getProductName());
            ps.setString(4, product.getDescription());
            ps.setString(5, product.getUnitType());
            ps.setDouble(6, product.getPrice());
            ps.setDouble(7, product.getQuantity());
            ps.setDouble(8, product.getReorderLevel());
            ps.setString(9, product.getAvailableFrom());
            ps.setString(10, product.getStatus());
            ps.setInt(11, product.getIsFeatured());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public boolean updateProduct(Product product) {

        boolean success = false;

        String sql = "UPDATE products SET "
                + "category_id = ?, product_name = ?, description = ?, "
                + "unit_type = ?, price = ?, quantity = ?, reorder_level = ?, "
                + "available_from = ?, status = ?, is_featured = ? "
                + "WHERE product_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, product.getCategoryId());
            ps.setString(2, product.getProductName());
            ps.setString(3, product.getDescription());
            ps.setString(4, product.getUnitType());
            ps.setDouble(5, product.getPrice());
            ps.setDouble(6, product.getQuantity());
            ps.setDouble(7, product.getReorderLevel());
            ps.setString(8, product.getAvailableFrom());
            ps.setString(9, product.getStatus());
            ps.setInt(10, product.getIsFeatured());
            ps.setInt(11, product.getProductId());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public boolean deleteProduct(int productId) {

        boolean success = false;

        String sql = "UPDATE products SET status = 'BLOCKED' WHERE product_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, productId);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public int getFarmerIdByUserId(int userId) {

        int farmerId = 0;

        String sql = "SELECT farmer_id FROM farmers WHERE user_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                farmerId = rs.getInt("farmer_id");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return farmerId;
    }

    public boolean isProductOwner(int productId, int farmerId) {

        boolean owner = false;

        String sql = "SELECT product_id FROM products WHERE product_id = ? AND farmer_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, productId);
            ps.setInt(2, farmerId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                owner = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return owner;
    }

    private Product mapProduct(ResultSet rs) throws Exception {

        Product product = new Product();

        product.setProductId(rs.getInt("product_id"));
        product.setFarmerId(rs.getInt("farmer_id"));
        product.setCategoryId(rs.getInt("category_id"));

        product.setProductName(rs.getString("product_name"));
        product.setDescription(rs.getString("description"));
        product.setUnitType(rs.getString("unit_type"));

        product.setPrice(rs.getDouble("price"));
        product.setQuantity(rs.getDouble("quantity"));
        product.setReorderLevel(rs.getDouble("reorder_level"));

        product.setAvailableFrom(rs.getString("available_from"));
        product.setStatus(rs.getString("status"));
        product.setIsFeatured(rs.getInt("is_featured"));

        product.setCreatedAt(rs.getString("created_at"));
        product.setUpdatedAt(rs.getString("updated_at"));

        product.setCategoryName(rs.getString("category_name"));
        product.setFarmName(rs.getString("farm_name"));
        product.setFarmerName(rs.getString("farmer_name"));

        return product;
    }
}