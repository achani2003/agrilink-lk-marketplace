package com.agrilink.dao;

import com.agrilink.model.Category;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO {

    public List<Category> getAllCategories() {

        List<Category> list = new ArrayList<Category>();

        String sql = "SELECT category_id, category_name, description, status, created_at "
                + "FROM categories "
                + "ORDER BY category_id DESC";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Category category = new Category();

                category.setCategoryId(rs.getInt("category_id"));
                category.setCategoryName(rs.getString("category_name"));
                category.setDescription(rs.getString("description"));
                category.setStatus(rs.getString("status"));
                category.setCreatedAt(rs.getString("created_at"));

                list.add(category);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Category> getActiveCategories() {

        List<Category> list = new ArrayList<Category>();

        String sql = "SELECT category_id, category_name, description, status, created_at "
                + "FROM categories "
                + "WHERE status = 'ACTIVE' "
                + "ORDER BY category_name ASC";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Category category = new Category();

                category.setCategoryId(rs.getInt("category_id"));
                category.setCategoryName(rs.getString("category_name"));
                category.setDescription(rs.getString("description"));
                category.setStatus(rs.getString("status"));
                category.setCreatedAt(rs.getString("created_at"));

                list.add(category);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public Category getCategoryById(int categoryId) {

        Category category = null;

        String sql = "SELECT category_id, category_name, description, status, created_at "
                + "FROM categories "
                + "WHERE category_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, categoryId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                category = new Category();

                category.setCategoryId(rs.getInt("category_id"));
                category.setCategoryName(rs.getString("category_name"));
                category.setDescription(rs.getString("description"));
                category.setStatus(rs.getString("status"));
                category.setCreatedAt(rs.getString("created_at"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return category;
    }

    public boolean addCategory(Category category) {

        boolean success = false;

        String sql = "INSERT INTO categories "
                + "(category_name, description, status) "
                + "VALUES (?, ?, ?)";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, category.getCategoryName());
            ps.setString(2, category.getDescription());
            ps.setString(3, category.getStatus());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public boolean updateCategory(Category category) {

        boolean success = false;

        String sql = "UPDATE categories "
                + "SET category_name = ?, description = ?, status = ? "
                + "WHERE category_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, category.getCategoryName());
            ps.setString(2, category.getDescription());
            ps.setString(3, category.getStatus());
            ps.setInt(4, category.getCategoryId());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public boolean deleteCategory(int categoryId) {

        boolean success = false;

        /*
         * We do not permanently delete category.
         * Because products may use this category.
         * So we only change status to INACTIVE.
         */
        String sql = "UPDATE categories "
                + "SET status = 'INACTIVE' "
                + "WHERE category_id = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, categoryId);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public boolean isCategoryNameExists(String categoryName) {

        boolean exists = false;

        String sql = "SELECT category_id FROM categories WHERE category_name = ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, categoryName);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                exists = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return exists;
    }

    public boolean isCategoryNameExistsForUpdate(String categoryName, int categoryId) {

        boolean exists = false;

        String sql = "SELECT category_id FROM categories "
                + "WHERE category_name = ? AND category_id != ?";

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, categoryName);
            ps.setInt(2, categoryId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                exists = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return exists;
    }
}