package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Types;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "ReviewServlet", urlPatterns = {"/review", "/ReviewServlet"})
public class ReviewServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "list";
        }

        switch (action) {

            case "list":
            case "my":
                listReviews(request, response);
                break;

            case "all":
                listAllReviews(request, response);
                break;

            case "buyer":
            case "buyerReviews":
                listBuyerReviews(request, response);
                break;

            case "farmer":
            case "farmerReviews":
                listFarmerReviews(request, response);
                break;

            case "view":
            case "details":
                viewReview(request, response);
                break;

            case "add":
            case "form":
            case "reviewForm":
                showReviewForm(request, response);
                break;

            case "edit":
                showEditForm(request, response);
                break;

            case "hide":
                updateReviewStatus(request, response, "HIDDEN");
                break;

            case "show":
            case "visible":
                updateReviewStatus(request, response, "VISIBLE");
                break;

            case "delete":
                deleteReview(request, response);
                break;

            default:
                listReviews(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "add";
        }

        switch (action) {

            case "add":
            case "save":
                addReview(request, response);
                break;

            case "update":
                updateReview(request, response);
                break;

            case "hide":
                updateReviewStatus(request, response, "HIDDEN");
                break;

            case "show":
            case "visible":
                updateReviewStatus(request, response, "VISIBLE");
                break;

            case "delete":
                deleteReview(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/review?action=list");
                break;
        }
    }

    private void listReviews(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            listAllReviews(request, response);
            return;
        }

        if ("BUYER".equals(role)) {
            listBuyerReviews(request, response);
            return;
        }

        if ("FARMER".equals(role)) {
            listFarmerReviews(request, response);
            return;
        }

        response.sendRedirect(request.getContextPath() + "/dashboard");
    }

    private void listAllReviews(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String status = request.getParameter("status");
        int rating = getIntParameter(request, "rating");

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT r.review_id AS reviewId, ");
        sql.append("r.order_id AS orderId, ");
        sql.append("r.buyer_id AS buyerId, ");
        sql.append("r.farmer_id AS farmerId, ");
        sql.append("r.product_id AS productId, ");
        sql.append("r.rating, ");
        sql.append("r.review_text AS reviewText, ");
        sql.append("r.status, ");
        sql.append("r.created_at AS createdAt, ");
        sql.append("o.order_no AS orderNo, ");
        sql.append("p.product_name AS productName, ");
        sql.append("buyer_user.full_name AS buyerName, ");
        sql.append("buyer_user.email AS buyerEmail, ");
        sql.append("farmer_user.full_name AS farmerName, ");
        sql.append("f.farm_name AS farmName ");
        sql.append("FROM reviews r ");
        sql.append("JOIN orders o ON r.order_id = o.order_id ");
        sql.append("JOIN buyers b ON r.buyer_id = b.buyer_id ");
        sql.append("JOIN users buyer_user ON b.user_id = buyer_user.user_id ");
        sql.append("JOIN farmers f ON r.farmer_id = f.farmer_id ");
        sql.append("JOIN users farmer_user ON f.user_id = farmer_user.user_id ");
        sql.append("LEFT JOIN products p ON r.product_id = p.product_id ");
        sql.append("WHERE 1 = 1 ");

        List<Object> params = new ArrayList<>();

        if (!isEmpty(status) && !"ALL".equalsIgnoreCase(status)) {
            status = normalizeReviewStatus(status);
            sql.append("AND r.status = ? ");
            params.add(status);
            request.setAttribute("selectedStatus", status);
        }

        if (rating >= 1 && rating <= 5) {
            sql.append("AND r.rating = ? ");
            params.add(rating);
            request.setAttribute("selectedRating", rating);
        }

        sql.append("ORDER BY r.created_at DESC");

        request.setAttribute("reviewList", getList(sql.toString(), params.toArray()));

        request.setAttribute("totalReviews", getCount(
                "SELECT COUNT(*) FROM reviews"));

        request.setAttribute("visibleReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE status = 'VISIBLE'"));

        request.setAttribute("hiddenReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE status = 'HIDDEN'"));

        request.setAttribute("averageRating", getDouble(
                "SELECT IFNULL(AVG(rating), 0) FROM reviews WHERE status = 'VISIBLE'"));

        forwardReviewPage(request, response, "list");
    }

    private void listBuyerReviews(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);
        int buyerId;

        if ("BUYER".equals(role)) {
            buyerId = getSessionInt(request.getSession(false), "buyerId");
        } else if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            buyerId = getIntParameter(request, "buyerId");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_buyer");
            return;
        }

        String sql = "SELECT r.review_id AS reviewId, "
                + "r.order_id AS orderId, "
                + "r.buyer_id AS buyerId, "
                + "r.farmer_id AS farmerId, "
                + "r.product_id AS productId, "
                + "r.rating, "
                + "r.review_text AS reviewText, "
                + "r.status, "
                + "r.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "p.product_name AS productName, "
                + "f.farm_name AS farmName, "
                + "farmer_user.full_name AS farmerName "
                + "FROM reviews r "
                + "JOIN orders o ON r.order_id = o.order_id "
                + "JOIN farmers f ON r.farmer_id = f.farmer_id "
                + "JOIN users farmer_user ON f.user_id = farmer_user.user_id "
                + "LEFT JOIN products p ON r.product_id = p.product_id "
                + "WHERE r.buyer_id = ? "
                + "ORDER BY r.created_at DESC";

        request.setAttribute("reviewList", getList(sql, buyerId));

        request.setAttribute("totalReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE buyer_id = ?",
                buyerId));

        request.setAttribute("averageRating", getDouble(
                "SELECT IFNULL(AVG(rating), 0) FROM reviews WHERE buyer_id = ?",
                buyerId));

        forwardReviewPage(request, response, "list");
    }

    private void listFarmerReviews(HttpServletRequest request,
                                   HttpServletResponse response)
            throws ServletException, IOException {

        String role = getRole(request);
        int farmerId;

        if ("FARMER".equals(role)) {
            farmerId = getSessionInt(request.getSession(false), "farmerId");
        } else if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            farmerId = getIntParameter(request, "farmerId");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        if (farmerId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_farmer");
            return;
        }

        String sql = "SELECT r.review_id AS reviewId, "
                + "r.order_id AS orderId, "
                + "r.buyer_id AS buyerId, "
                + "r.farmer_id AS farmerId, "
                + "r.product_id AS productId, "
                + "r.rating, "
                + "r.review_text AS reviewText, "
                + "r.status, "
                + "r.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "p.product_name AS productName, "
                + "buyer_user.full_name AS buyerName "
                + "FROM reviews r "
                + "JOIN orders o ON r.order_id = o.order_id "
                + "JOIN buyers b ON r.buyer_id = b.buyer_id "
                + "JOIN users buyer_user ON b.user_id = buyer_user.user_id "
                + "LEFT JOIN products p ON r.product_id = p.product_id "
                + "WHERE r.farmer_id = ? "
                + "ORDER BY r.created_at DESC";

        request.setAttribute("reviewList", getList(sql, farmerId));

        request.setAttribute("totalReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE farmer_id = ?",
                farmerId));

        request.setAttribute("visibleReviews", getCount(
                "SELECT COUNT(*) FROM reviews WHERE farmer_id = ? AND status = 'VISIBLE'",
                farmerId));

        request.setAttribute("averageRating", getDouble(
                "SELECT IFNULL(AVG(rating), 0) "
                + "FROM reviews "
                + "WHERE farmer_id = ? AND status = 'VISIBLE'",
                farmerId));

        forwardReviewPage(request, response, "list");
    }

    private void viewReview(HttpServletRequest request,
                            HttpServletResponse response)
            throws ServletException, IOException {

        int reviewId = getReviewIdFromRequest(request);

        if (reviewId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_review");
            return;
        }

        if (!canAccessReview(request, reviewId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        Map<String, Object> review = getReviewById(reviewId);

        if (review.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=review_not_found");
            return;
        }

        request.setAttribute("review", review);
        forwardReviewPage(request, response, "view");
    }

    private void showReviewForm(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        if (!isBuyer(request, response)) {
            return;
        }

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");
        int orderId = getIntParameter(request, "orderId");

        if (orderId <= 0) {
            orderId = getIntParameter(request, "id");
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=invalid_order");
            return;
        }

        if (!isOrderBelongsToBuyer(orderId, buyerId)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=order_not_found");
            return;
        }

        String orderSql = "SELECT order_id AS orderId, "
                + "order_no AS orderNo, "
                + "buyer_id AS buyerId, "
                + "grand_total AS grandTotal, "
                + "payment_status AS paymentStatus, "
                + "order_status AS orderStatus, "
                + "created_at AS createdAt "
                + "FROM orders "
                + "WHERE order_id = ? AND buyer_id = ? "
                + "LIMIT 1";

        String itemSql = "SELECT oi.order_item_id AS orderItemId, "
                + "oi.order_id AS orderId, "
                + "oi.product_id AS productId, "
                + "oi.farmer_id AS farmerId, "
                + "oi.product_name AS productName, "
                + "oi.quantity, "
                + "oi.unit_type AS unitType, "
                + "oi.item_status AS itemStatus, "
                + "f.farm_name AS farmName, "
                + "u.full_name AS farmerName "
                + "FROM order_items oi "
                + "JOIN farmers f ON oi.farmer_id = f.farmer_id "
                + "JOIN users u ON f.user_id = u.user_id "
                + "WHERE oi.order_id = ? "
                + "AND oi.item_status = 'DELIVERED' "
                + "ORDER BY oi.order_item_id ASC";

        request.setAttribute("order", getSingleRow(orderSql, orderId, buyerId));
        request.setAttribute("orderItemList", getList(itemSql, orderId));

        forwardReviewPage(request, response, "add");
    }

    private void showEditForm(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        int reviewId = getReviewIdFromRequest(request);

        if (reviewId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_review");
            return;
        }

        if (!canEditReview(request, reviewId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        Map<String, Object> review = getReviewById(reviewId);

        if (review.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=review_not_found");
            return;
        }

        request.setAttribute("review", review);
        forwardReviewPage(request, response, "edit");
    }

    private void addReview(HttpServletRequest request,
                           HttpServletResponse response)
            throws IOException {

        if (!isBuyer(request, response)) {
            return;
        }

        HttpSession session = request.getSession(false);

        int buyerId = getSessionInt(session, "buyerId");

        int orderId = getIntParameter(request, "orderId");
        int farmerId = getIntParameter(request, "farmerId");
        Integer productId = getIntegerParameter(request, "productId");
        int rating = getIntParameter(request, "rating");

        String reviewText = request.getParameter("reviewText");

        if (isEmpty(reviewText)) {
            reviewText = request.getParameter("comment");
        }

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return;
        }

        if (orderId <= 0 || farmerId <= 0 || rating < 1 || rating > 5) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=invalid_review");
            return;
        }

        if (isEmpty(reviewText)) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=add&orderId=" + orderId
                    + "&error=empty_review");
            return;
        }

        if (!isOrderBelongsToBuyer(orderId, buyerId)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=list&error=order_not_found");
            return;
        }

        if (!isValidReviewTarget(orderId, farmerId, productId)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&error=review_after_delivery_only");
            return;
        }

        if (hasReview(orderId, buyerId, farmerId, productId)) {
            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&error=already_reviewed");
            return;
        }

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "INSERT INTO reviews "
                    + "(order_id, buyer_id, farmer_id, product_id, rating, review_text, status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, 'VISIBLE')";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, buyerId);
                ps.setInt(3, farmerId);

                if (productId == null || productId <= 0) {
                    ps.setNull(4, Types.INTEGER);
                } else {
                    ps.setInt(4, productId);
                }

                ps.setInt(5, rating);
                ps.setString(6, reviewText.trim());

                ps.executeUpdate();
            }

            int farmerUserId = getFarmerUserId(con, farmerId);

            if (farmerUserId > 0) {
                insertNotification(
                        con,
                        farmerUserId,
                        "New Review Received",
                        "You received a new buyer review.",
                        "SYSTEM"
                );
            }

            con.commit();

            response.sendRedirect(request.getContextPath()
                    + "/order?action=details&orderId=" + orderId
                    + "&success=review_added");

        } catch (Exception e) {

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

            response.sendRedirect(request.getContextPath()
                    + "/review?action=add&orderId=" + orderId
                    + "&error=save_failed");

        } finally {

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void updateReview(HttpServletRequest request,
                              HttpServletResponse response)
            throws IOException {

        int reviewId = getReviewIdFromRequest(request);

        if (reviewId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_review");
            return;
        }

        if (!canEditReview(request, reviewId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        int rating = getIntParameter(request, "rating");
        String reviewText = request.getParameter("reviewText");

        if (isEmpty(reviewText)) {
            reviewText = request.getParameter("comment");
        }

        if (rating < 1 || rating > 5 || isEmpty(reviewText)) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=edit&reviewId=" + reviewId
                    + "&error=invalid");
            return;
        }

        String role = getRole(request);

        boolean success;

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {

            String status = request.getParameter("status");
            status = normalizeReviewStatus(status);

            String sql = "UPDATE reviews "
                    + "SET rating = ?, review_text = ?, status = ? "
                    + "WHERE review_id = ?";

            success = executeUpdate(sql, rating, reviewText.trim(), status, reviewId);

        } else {

            int buyerId = getSessionInt(request.getSession(false), "buyerId");

            String sql = "UPDATE reviews "
                    + "SET rating = ?, review_text = ? "
                    + "WHERE review_id = ? "
                    + "AND buyer_id = ?";

            success = executeUpdate(sql, rating, reviewText.trim(), reviewId, buyerId);
        }

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=view&reviewId=" + reviewId
                    + "&success=updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=edit&reviewId=" + reviewId
                    + "&error=update_failed");
        }
    }

    private void updateReviewStatus(HttpServletRequest request,
                                    HttpServletResponse response,
                                    String status)
            throws IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        int reviewId = getReviewIdFromRequest(request);

        if (reviewId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_review");
            return;
        }

        status = normalizeReviewStatus(status);

        boolean success = executeUpdate(
                "UPDATE reviews SET status = ? WHERE review_id = ?",
                status,
                reviewId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&success=status_updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=status_failed");
        }
    }

    private void deleteReview(HttpServletRequest request,
                              HttpServletResponse response)
            throws IOException {

        int reviewId = getReviewIdFromRequest(request);

        if (reviewId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=invalid_review");
            return;
        }

        if (!canEditReview(request, reviewId)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        boolean success = executeUpdate(
                "DELETE FROM reviews WHERE review_id = ?",
                reviewId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&success=deleted");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/review?action=list&error=delete_failed");
        }
    }

    private Map<String, Object> getReviewById(int reviewId) {

        String sql = "SELECT r.review_id AS reviewId, "
                + "r.order_id AS orderId, "
                + "r.buyer_id AS buyerId, "
                + "r.farmer_id AS farmerId, "
                + "r.product_id AS productId, "
                + "r.rating, "
                + "r.review_text AS reviewText, "
                + "r.status, "
                + "r.created_at AS createdAt, "
                + "o.order_no AS orderNo, "
                + "p.product_name AS productName, "
                + "buyer_user.full_name AS buyerName, "
                + "buyer_user.email AS buyerEmail, "
                + "farmer_user.full_name AS farmerName, "
                + "farmer_user.email AS farmerEmail, "
                + "f.farm_name AS farmName "
                + "FROM reviews r "
                + "JOIN orders o ON r.order_id = o.order_id "
                + "JOIN buyers b ON r.buyer_id = b.buyer_id "
                + "JOIN users buyer_user ON b.user_id = buyer_user.user_id "
                + "JOIN farmers f ON r.farmer_id = f.farmer_id "
                + "JOIN users farmer_user ON f.user_id = farmer_user.user_id "
                + "LEFT JOIN products p ON r.product_id = p.product_id "
                + "WHERE r.review_id = ? "
                + "LIMIT 1";

        return getSingleRow(sql, reviewId);
    }

    private boolean isOrderBelongsToBuyer(int orderId, int buyerId) {

        String sql = "SELECT order_id "
                + "FROM orders "
                + "WHERE order_id = ? "
                + "AND buyer_id = ? "
                + "LIMIT 1";

        return exists(sql, orderId, buyerId);
    }

    private boolean isValidReviewTarget(int orderId,
                                        int farmerId,
                                        Integer productId) {

        if (productId == null || productId <= 0) {

            String sql = "SELECT order_item_id "
                    + "FROM order_items "
                    + "WHERE order_id = ? "
                    + "AND farmer_id = ? "
                    + "AND item_status = 'DELIVERED' "
                    + "LIMIT 1";

            return exists(sql, orderId, farmerId);
        }

        String sql = "SELECT order_item_id "
                + "FROM order_items "
                + "WHERE order_id = ? "
                + "AND farmer_id = ? "
                + "AND product_id = ? "
                + "AND item_status = 'DELIVERED' "
                + "LIMIT 1";

        return exists(sql, orderId, farmerId, productId);
    }

    private boolean hasReview(int orderId,
                              int buyerId,
                              int farmerId,
                              Integer productId) {

        if (productId == null || productId <= 0) {

            String sql = "SELECT review_id "
                    + "FROM reviews "
                    + "WHERE order_id = ? "
                    + "AND buyer_id = ? "
                    + "AND farmer_id = ? "
                    + "AND product_id IS NULL "
                    + "LIMIT 1";

            return exists(sql, orderId, buyerId, farmerId);
        }

        String sql = "SELECT review_id "
                + "FROM reviews "
                + "WHERE order_id = ? "
                + "AND buyer_id = ? "
                + "AND farmer_id = ? "
                + "AND product_id = ? "
                + "LIMIT 1";

        return exists(sql, orderId, buyerId, farmerId, productId);
    }

    private boolean canAccessReview(HttpServletRequest request, int reviewId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        Map<String, Object> review = getSingleRow(
                "SELECT buyer_id AS buyerId, farmer_id AS farmerId "
                + "FROM reviews "
                + "WHERE review_id = ? "
                + "LIMIT 1",
                reviewId
        );

        if (review.isEmpty()) {
            return false;
        }

        HttpSession session = request.getSession(false);

        if ("BUYER".equals(role)) {
            int buyerId = getSessionInt(session, "buyerId");
            return buyerId > 0 && buyerId == getMapInt(review, "buyerId");
        }

        if ("FARMER".equals(role)) {
            int farmerId = getSessionInt(session, "farmerId");
            return farmerId > 0 && farmerId == getMapInt(review, "farmerId");
        }

        return false;
    }

    private boolean canEditReview(HttpServletRequest request, int reviewId) {

        String role = getRole(request);

        if ("ADMIN".equals(role) || "AGRI_OFFICER".equals(role)) {
            return true;
        }

        if ("BUYER".equals(role)) {

            int buyerId = getSessionInt(request.getSession(false), "buyerId");

            return exists(
                    "SELECT review_id FROM reviews "
                    + "WHERE review_id = ? "
                    + "AND buyer_id = ? "
                    + "LIMIT 1",
                    reviewId,
                    buyerId
            );
        }

        return false;
    }

    private int getFarmerUserId(Connection con, int farmerId)
            throws Exception {

        String sql = "SELECT user_id "
                + "FROM farmers "
                + "WHERE farmer_id = ? "
                + "LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, farmerId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("user_id");
                }
            }
        }

        return 0;
    }

    private void insertNotification(Connection con,
                                    int userId,
                                    String title,
                                    String message,
                                    String type)
            throws Exception {

        String sql = "INSERT INTO notifications "
                + "(user_id, title, message, notification_type) "
                + "VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, type);

            ps.executeUpdate();
        }
    }

    private boolean isLoggedIn(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        refreshRoleIds(session, getRole(request));

        return true;
    }

    private boolean isBuyer(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        if (!isLoggedIn(request, response)) {
            return false;
        }

        String role = getRole(request);

        if (!"BUYER".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return false;
        }

        int buyerId = getSessionInt(request.getSession(false), "buyerId");

        if (buyerId <= 0) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return false;
        }

        return true;
    }

    private boolean isAdminOrOfficer(HttpServletRequest request,
                                     HttpServletResponse response)
            throws IOException {

        if (!isLoggedIn(request, response)) {
            return false;
        }

        String role = getRole(request);

        if (!"ADMIN".equals(role) && !"AGRI_OFFICER".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return false;
        }

        return true;
    }

    private void refreshRoleIds(HttpSession session, String role) {

        int userId = getSessionInt(session, "userId");

        if (userId <= 0) {
            return;
        }

        if ("BUYER".equals(role) && getSessionInt(session, "buyerId") <= 0) {

            int buyerId = getIdByUserId(
                    "SELECT buyer_id FROM buyers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (buyerId > 0) {
                session.setAttribute("buyerId", buyerId);
            }
        }

        if ("FARMER".equals(role) && getSessionInt(session, "farmerId") <= 0) {

            int farmerId = getIdByUserId(
                    "SELECT farmer_id FROM farmers WHERE user_id = ? LIMIT 1",
                    userId
            );

            if (farmerId > 0) {
                session.setAttribute("farmerId", farmerId);
            }
        }
    }

    private int getIdByUserId(String sql, int userId) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private void forwardReviewPage(HttpServletRequest request,
                                   HttpServletResponse response,
                                   String pageName)
            throws ServletException, IOException {

        String path1 = "/review/" + pageName + ".jsp";
        String path2 = "/reviews/" + pageName + ".jsp";
        String fallback1 = "/review/list.jsp";
        String fallback2 = "/reviews/list.jsp";

        if (getServletContext().getResource(path1) != null) {
            request.getRequestDispatcher(path1).forward(request, response);
            return;
        }

        if (getServletContext().getResource(path2) != null) {
            request.getRequestDispatcher(path2).forward(request, response);
            return;
        }

        if (getServletContext().getResource(fallback1) != null) {
            request.getRequestDispatcher(fallback1).forward(request, response);
            return;
        }

        request.getRequestDispatcher(fallback2).forward(request, response);
    }

    private Map<String, Object> getSingleRow(String sql, Object... params) {

        List<Map<String, Object>> list = getList(sql, params);

        if (list.isEmpty()) {
            return new HashMap<>();
        }

        return list.get(0);
    }

    private List<Map<String, Object>> getList(String sql, Object... params) {

        List<Map<String, Object>> list = new ArrayList<>();

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {

                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                while (rs.next()) {

                    Map<String, Object> row = new HashMap<>();

                    for (int i = 1; i <= columnCount; i++) {
                        row.put(metaData.getColumnLabel(i), rs.getObject(i));
                    }

                    list.add(row);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    private int getCount(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    private double getDouble(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    private boolean exists(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private boolean executeUpdate(String sql, Object... params) {

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            setParameters(ps, params);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private void setParameters(PreparedStatement ps, Object... params)
            throws Exception {

        if (params == null) {
            return;
        }

        for (int i = 0; i < params.length; i++) {

            Object value = params[i];

            if (value == null) {
                ps.setNull(i + 1, Types.NULL);

            } else if (value instanceof Integer) {
                ps.setInt(i + 1, (Integer) value);

            } else if (value instanceof Double) {
                ps.setDouble(i + 1, (Double) value);

            } else {
                ps.setString(i + 1, String.valueOf(value));
            }
        }
    }

    private String normalizeReviewStatus(String status) {

        if (isEmpty(status)) {
            return "VISIBLE";
        }

        status = status.trim().toUpperCase();

        if (status.equals("VISIBLE") || status.equals("HIDDEN")) {
            return status;
        }

        return "VISIBLE";
    }

    private String getRole(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null) {
            return "";
        }

        Object roleObj = session.getAttribute("role");

        if (roleObj == null) {
            roleObj = session.getAttribute("roleName");
        }

        if (roleObj == null) {
            return "";
        }

        return roleObj.toString().trim().toUpperCase();
    }

    private int getReviewIdFromRequest(HttpServletRequest request) {

        int reviewId = getIntParameter(request, "reviewId");

        if (reviewId <= 0) {
            reviewId = getIntParameter(request, "id");
        }

        return reviewId;
    }

    private int getIntParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return 0;
            }

            return Integer.parseInt(value.trim());

        } catch (Exception e) {
            return 0;
        }
    }

    private Integer getIntegerParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return null;
            }

            int number = Integer.parseInt(value.trim());

            if (number <= 0) {
                return null;
            }

            return number;

        } catch (Exception e) {
            return null;
        }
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

    private int getMapInt(Map<String, Object> map, String key) {

        try {
            Object value = map.get(key);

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
}