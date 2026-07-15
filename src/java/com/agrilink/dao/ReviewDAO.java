package com.agrilink.dao;

import com.agrilink.model.Review;
import com.agrilink.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;

import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {

    public boolean addReview(Review review) {

        String sql = "INSERT INTO reviews "
                + "(order_id, buyer_id, farmer_id, product_id, rating, review_text, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, review.getOrderId());
            ps.setInt(2, review.getBuyerId());
            ps.setInt(3, review.getFarmerId());

            Integer productId = review.getProductId();

            if (productId == null || productId <= 0) {
                ps.setNull(4, Types.INTEGER);
            } else {
                ps.setInt(4, productId);
            }

            ps.setInt(5, review.getRating());
            ps.setString(6, review.getReviewText());

            if (review.getStatus() == null || review.getStatus().trim().isEmpty()) {
                ps.setString(7, "VISIBLE");
            } else {
                ps.setString(7, review.getStatus());
            }

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean updateReview(Review review) {

        String sql = "UPDATE reviews "
                + "SET rating = ?, review_text = ? "
                + "WHERE review_id = ? AND buyer_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, review.getRating());
            ps.setString(2, review.getReviewText());
            ps.setInt(3, review.getReviewId());
            ps.setInt(4, review.getBuyerId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean updateReviewStatus(int reviewId, String status) {

        String sql = "UPDATE reviews SET status = ? WHERE review_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, reviewId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean hideReview(int reviewId) {

        String sql = "UPDATE reviews SET status = 'HIDDEN' WHERE review_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean showReview(int reviewId) {

        String sql = "UPDATE reviews SET status = 'VISIBLE' WHERE review_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteReview(int reviewId) {

        String sql = "DELETE FROM reviews WHERE review_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public Review getReviewById(int reviewId) {

        String sql = "SELECT * FROM reviews WHERE review_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapReview(rs);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }

    public List<Review> getAllReviews() {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapReview(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Review> getVisibleReviews() {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE status = 'VISIBLE' "
                + "ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapReview(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Review> getHiddenReviews() {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE status = 'HIDDEN' "
                + "ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapReview(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Review> getReviewsByBuyerId(int buyerId) {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE buyer_id = ? "
                + "ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, buyerId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Review> getReviewsByFarmerId(int farmerId) {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE farmer_id = ? "
                + "ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, farmerId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Review> getReviewsByProductId(int productId) {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE product_id = ? "
                + "AND status = 'VISIBLE' "
                + "ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Review> getReviewsByOrderId(int orderId) {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE order_id = ? "
                + "ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean hasBuyerReviewedOrder(int buyerId, int orderId) {

        String sql = "SELECT review_id FROM reviews "
                + "WHERE buyer_id = ? AND order_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, buyerId);
            ps.setInt(2, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean hasBuyerReviewedProductInOrder(int buyerId, int orderId, int productId) {

        String sql = "SELECT review_id FROM reviews "
                + "WHERE buyer_id = ? "
                + "AND order_id = ? "
                + "AND product_id = ? "
                + "LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, buyerId);
            ps.setInt(2, orderId);
            ps.setInt(3, productId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public double getAverageRatingByFarmerId(int farmerId) {

        String sql = "SELECT IFNULL(AVG(rating), 0) AS avg_rating "
                + "FROM reviews "
                + "WHERE farmer_id = ? "
                + "AND status = 'VISIBLE'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, farmerId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("avg_rating");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    public double getAverageRatingByProductId(int productId) {

        String sql = "SELECT IFNULL(AVG(rating), 0) AS avg_rating "
                + "FROM reviews "
                + "WHERE product_id = ? "
                + "AND status = 'VISIBLE'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("avg_rating");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    public int getReviewCountByFarmerId(int farmerId) {

        String sql = "SELECT COUNT(*) AS review_count "
                + "FROM reviews "
                + "WHERE farmer_id = ? "
                + "AND status = 'VISIBLE'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, farmerId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("review_count");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    public int getReviewCountByProductId(int productId) {

        String sql = "SELECT COUNT(*) AS review_count "
                + "FROM reviews "
                + "WHERE product_id = ? "
                + "AND status = 'VISIBLE'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("review_count");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    public int getTotalReviewCount() {

        String sql = "SELECT COUNT(*) AS total_reviews FROM reviews";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                return rs.getInt("total_reviews");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    public int getVisibleReviewCount() {

        String sql = "SELECT COUNT(*) AS visible_reviews "
                + "FROM reviews "
                + "WHERE status = 'VISIBLE'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                return rs.getInt("visible_reviews");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    public int getHiddenReviewCount() {

        String sql = "SELECT COUNT(*) AS hidden_reviews "
                + "FROM reviews "
                + "WHERE status = 'HIDDEN'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                return rs.getInt("hidden_reviews");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    public List<Review> getLatestReviews(int limit) {

        List<Review> list = new ArrayList<>();

        String sql = "SELECT * FROM reviews "
                + "WHERE status = 'VISIBLE' "
                + "ORDER BY created_at DESC "
                + "LIMIT ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, limit);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    private Review mapReview(ResultSet rs) throws SQLException {

        Review review = new Review();

        review.setReviewId(rs.getInt("review_id"));
        review.setOrderId(rs.getInt("order_id"));
        review.setBuyerId(rs.getInt("buyer_id"));
        review.setFarmerId(rs.getInt("farmer_id"));

        int productId = rs.getInt("product_id");
        if (rs.wasNull()) {
            review.setProductId(null);
        } else {
            review.setProductId(productId);
        }

        review.setRating(rs.getInt("rating"));
        review.setReviewText(rs.getString("review_text"));
        review.setStatus(rs.getString("status"));
        review.setCreatedAt(rs.getString("created_at"));

        return review;
    }
}