package com.agrilink.controller;

import com.agrilink.dao.AdminDAO;
import com.agrilink.model.Buyer;
import com.agrilink.model.Delivery;
import com.agrilink.model.Farmer;
import com.agrilink.model.Notification;
import com.agrilink.model.Order;
import com.agrilink.util.DBConnection;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Map;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet("/admin")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
public class AdminServlet extends HttpServlet {

    private AdminDAO adminDAO;

    private static final String PRODUCT_UPLOAD_FOLDER = "assets/uploads/products";

    @Override
    public void init() throws ServletException {
        adminDAO = new AdminDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isAdminLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            action = "dashboard";
        }

        switch (action) {

            case "dashboard":
                showDashboard(request, response);
                break;

            case "farmers":
                showFarmers(request, response);
                break;

            case "approveFarmer":
                approveFarmer(request, response);
                break;

            case "rejectFarmer":
                rejectFarmer(request, response);
                break;

            case "blockFarmer":
                blockFarmer(request, response);
                break;

            case "activateFarmer":
                activateFarmer(request, response);
                break;

            case "deleteFarmer":
                deleteFarmer(request, response);
                break;

            case "viewFarmer":
                response.sendRedirect(request.getContextPath() + "/admin?action=farmers");
                break;

            case "buyers":
                showBuyers(request, response);
                break;

            case "blockBuyer":
                blockBuyer(request, response);
                break;

            case "activateBuyer":
                activateBuyer(request, response);
                break;

            case "deleteBuyer":
                deleteBuyer(request, response);
                break;

            case "viewBuyer":
                response.sendRedirect(request.getContextPath() + "/admin?action=buyers");
                break;

            case "officers":
                showOfficers(request, response);
                break;

            case "addAgriOfficer":
                showAddAgriOfficer(request, response);
                break;

            case "addDeliveryOfficer":
                showAddDeliveryOfficer(request, response);
                break;

            case "viewOfficer":
                viewOfficer(request, response);
                break;

            case "blockOfficer":
                blockOfficer(request, response);
                break;

            case "activateOfficer":
                activateOfficer(request, response);
                break;

            case "deleteOfficer":
                deleteOfficer(request, response);
                break;

            case "categories":
                showCategories(request, response);
                break;

            case "addCategory":
                showAddCategory(request, response);
                break;

            case "editCategory":
                showEditCategory(request, response);
                break;

            case "activateCategory":
                activateCategory(request, response);
                break;

            case "deactivateCategory":
                deactivateCategory(request, response);
                break;

            case "deleteCategory":
                deleteCategory(request, response);
                break;

            case "products":
                showProducts(request, response);
                break;

            case "addProduct":
                showAddProduct(request, response);
                break;

            case "editProduct":
                showEditProduct(request, response);
                break;

            case "approveProduct":
                approveProduct(request, response);
                break;

            case "activateProduct":
                activateProduct(request, response);
                break;

            case "deactivateProduct":
                deactivateProduct(request, response);
                break;

            case "deleteProduct":
                deleteProduct(request, response);
                break;

            case "lowStockProducts":
                showProducts(request, response);
                break;

            case "orders":
                showOrders(request, response);
                break;

            case "acceptOrder":
            case "confirmOrder":
                confirmOrder(request, response);
                break;

            case "processOrder":
                processOrder(request, response);
                break;

            case "completeOrder":
                completeOrder(request, response);
                break;

            case "cancelOrder":
                cancelOrder(request, response);
                break;

            case "sendToDelivery":
                sendToDelivery(request, response);
                break;

            case "viewOrder":
                response.sendRedirect(request.getContextPath() + "/admin?action=orders");
                break;

            case "payments":
                showPayments(request, response);
                break;

            case "markPaymentPaid":
                markPaymentPaid(request, response);
                break;

            case "refundPayment":
                refundPayment(request, response);
                break;

            case "cancelPayment":
                cancelPayment(request, response);
                break;

            case "deliveries":
                showDeliveries(request, response);
                break;

            case "assignDelivery":
                assignDelivery(request, response);
                break;

            case "markPickedUp":
                markPickedUp(request, response);
                break;

            case "outForDelivery":
                outForDelivery(request, response);
                break;

            case "markDelivered":
                markDelivered(request, response);
                break;

            case "markDeliveryFailed":
                markDeliveryFailed(request, response);
                break;

            case "cancelDelivery":
                cancelDelivery(request, response);
                break;

            case "viewDelivery":
                response.sendRedirect(request.getContextPath() + "/admin?action=deliveries");
                break;

            case "reviews":
                showReviews(request, response);
                break;

            case "hideReview":
                hideReview(request, response);
                break;

            case "showReview":
                showReview(request, response);
                break;

            case "deleteReview":
                deleteReview(request, response);
                break;

            case "reports":
                showReports(request, response);
                break;

            case "aiDashboard":
                showAIDashboard(request, response);
                break;

            case "generateAI":
                generateAI(request, response);
                break;

            case "deleteAIPrediction":
                deleteAIPrediction(request, response);
                break;

            case "markAIAlertRead":
                markAIAlertRead(request, response);
                break;

            case "deleteAIAlert":
                deleteAIAlert(request, response);
                break;

            case "settings":
                showSettings(request, response);
                break;

            case "notifications":
                showNotifications(request, response);
                break;

            case "markNotificationRead":
                markNotificationRead(request, response);
                break;

            case "markNotificationUnread":
                markNotificationUnread(request, response);
                break;

            case "markAllNotificationsRead":
                markAllNotificationsRead(request, response);
                break;

            case "deleteNotification":
                deleteNotification(request, response);
                break;

            case "clearNotifications":
            case "clearReadNotifications":
                clearNotifications(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isAdminLoggedIn(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
            return;
        }

        switch (action) {

            case "insertAgriOfficer":
                insertAgriOfficer(request, response);
                break;

            case "insertDeliveryOfficer":
                insertDeliveryOfficer(request, response);
                break;

            case "insertCategory":
                insertCategory(request, response);
                break;

            case "updateCategory":
                updateCategory(request, response);
                break;

            case "insertProduct":
                insertProduct(request, response);
                break;

            case "updateProduct":
                updateProduct(request, response);
                break;

            case "updatePaymentStatus":
                updatePaymentStatus(request, response);
                break;

            case "updateDeliveryStatus":
                updateDeliveryStatus(request, response);
                break;

            case "updateAdminProfile":
                updateAdminProfile(request, response);
                break;

            case "changePassword":
            case "changeAdminPassword":
                changePassword(request, response);
                break;

            case "updateMarketplaceSettings":
            case "updateSystemSettings":
                updateMarketplaceSettings(request, response);
                break;

            case "updateAccountSettings":
                updateAccountSettings(request, response);
                break;

            case "updateSecuritySettings":
                updateSecuritySettings(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
                break;
        }
    }

    private boolean isAdminLoggedIn(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        Object roleObj = session.getAttribute("role");
        String role = roleObj == null ? "" : roleObj.toString();

        if (!"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        return true;
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("totalFarmers", adminDAO.getTotalFarmers());
        request.setAttribute("totalBuyers", adminDAO.getTotalBuyers());
        request.setAttribute("totalProducts", adminDAO.getTotalProducts());
        request.setAttribute("activeProducts", adminDAO.getActiveProducts());
        request.setAttribute("lowStockProducts", adminDAO.getLowStockProducts());
        request.setAttribute("totalOrders", adminDAO.getTotalOrders());
        request.setAttribute("pendingOrders", adminDAO.getPendingOrders());
        request.setAttribute("completedOrders", adminDAO.getCompletedOrders());
        request.setAttribute("monthlyRevenue", adminDAO.getMonthlyRevenue());
        request.setAttribute("todayRevenue", adminDAO.getTodayRevenue());
        request.setAttribute("unreadNotifications", adminDAO.getUnreadNotifications());

        forward(request, response, "/admin/dashboard.jsp");
    }

    private void showFarmers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String verification = request.getParameter("verification");

        List<Farmer> farmerList = adminDAO.getFarmers(keyword, status, verification);

        request.setAttribute("farmers", farmerList);
        request.setAttribute("farmerList", farmerList);

        forward(request, response, "/admin/farmers.jsp");
    }

    private void approveFarmer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int farmerId = getIdParameter(request, "id", "farmerId");

        if (farmerId > 0 && adminDAO.approveFarmer(farmerId)) {
            redirect(response, request, "farmers", "success", "approved");
        } else {
            redirect(response, request, "farmers", "error", "failed");
        }
    }

    private void rejectFarmer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int farmerId = getIdParameter(request, "id", "farmerId");

        if (farmerId > 0 && adminDAO.rejectFarmer(farmerId)) {
            redirect(response, request, "farmers", "success", "rejected");
        } else {
            redirect(response, request, "farmers", "error", "failed");
        }
    }

    private void blockFarmer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int farmerId = getIdParameter(request, "id", "farmerId");

        if (farmerId > 0 && adminDAO.blockFarmer(farmerId)) {
            redirect(response, request, "farmers", "success", "blocked");
        } else {
            redirect(response, request, "farmers", "error", "failed");
        }
    }

    private void activateFarmer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int farmerId = getIdParameter(request, "id", "farmerId");

        if (farmerId > 0 && adminDAO.activateFarmer(farmerId)) {
            redirect(response, request, "farmers", "success", "activated");
        } else {
            redirect(response, request, "farmers", "error", "failed");
        }
    }

    private void deleteFarmer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int farmerId = getIdParameter(request, "id", "farmerId");

        if (farmerId > 0 && adminDAO.deleteFarmer(farmerId)) {
            redirect(response, request, "farmers", "success", "deleted");
        } else {
            redirect(response, request, "farmers", "error", "failed");
        }
    }

    private void showBuyers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");

        List<Buyer> buyerList = adminDAO.getBuyers(keyword, status);

        request.setAttribute("buyers", buyerList);
        request.setAttribute("buyerList", buyerList);

        forward(request, response, "/admin/buyers.jsp");
    }

    private void blockBuyer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int buyerId = getIdParameter(request, "id", "buyerId");

        if (buyerId > 0 && adminDAO.blockBuyer(buyerId)) {
            redirect(response, request, "buyers", "success", "blocked");
        } else {
            redirect(response, request, "buyers", "error", "failed");
        }
    }

    private void activateBuyer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int buyerId = getIdParameter(request, "id", "buyerId");

        if (buyerId > 0 && adminDAO.activateBuyer(buyerId)) {
            redirect(response, request, "buyers", "success", "activated");
        } else {
            redirect(response, request, "buyers", "error", "failed");
        }
    }

    private void deleteBuyer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int buyerId = getIdParameter(request, "id", "buyerId");

        if (buyerId > 0 && adminDAO.deleteBuyer(buyerId)) {
            redirect(response, request, "buyers", "success", "deleted");
        } else {
            redirect(response, request, "buyers", "error", "failed");
        }
    }

    private void showOfficers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");

        if (isEmpty(keyword)) {
            keyword = request.getParameter("search");
        }

        String status = request.getParameter("status");
        String officerType = request.getParameter("officerType");

        List<Map<String, Object>> officerList = adminDAO.getOfficers(keyword, status, officerType);

        request.setAttribute("officers", officerList);
        request.setAttribute("officerList", officerList);

        forward(request, response, "/admin/officers.jsp");
    }

    private void showAddAgriOfficer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("pageTitle", "Add Agri Officer");
        request.setAttribute("pageSubtitle", "Create new agriculture officer account");

        forward(request, response, "/admin/add-agri-officer.jsp");
    }

    private void showAddDeliveryOfficer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("pageTitle", "Add Delivery Officer");
        request.setAttribute("pageSubtitle", "Create new delivery officer account");

        forward(request, response, "/admin/add-delivery-officer.jsp");
    }

    private void viewOfficer(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {

    int userId = getIdParameter(request, "id", "userId");
    int officerId = getIntParameter(request, "officerId");

    String officerType = request.getParameter("officerType");

    if (isEmpty(officerType)) {
        officerType = request.getParameter("type");
    }

    /*
       Important fix:
       If officerType is DELIVERY_OFFICER, load only delivery officers.
       If officerType is AGRI_OFFICER, load only agri officers.
       This prevents same officer_id numbers from loading the wrong officer type.
    */
    List<Map<String, Object>> officerList;

    if (!isEmpty(officerType)) {
        officerList = adminDAO.getOfficers(null, null, officerType);
    } else {
        officerList = adminDAO.getOfficers(null, null, null);
    }

    Map<String, Object> selectedOfficer = null;

    if (officerList != null) {
        for (Map<String, Object> officer : officerList) {

            int currentUserId = getMapInt(officer, "userId");
            int currentOfficerId = getMapInt(officer, "officerId");

            String currentOfficerType = "";

            Object typeObj = officer.get("officerType");

            if (typeObj == null) {
                typeObj = officer.get("officer_type");
            }

            if (typeObj != null) {
                currentOfficerType = typeObj.toString();
            }

            boolean typeMatched = true;

            if (!isEmpty(officerType)) {
                typeMatched = officerType.equalsIgnoreCase(currentOfficerType);
            }

            if (typeMatched && userId > 0 && currentUserId == userId) {
                selectedOfficer = officer;
                break;
            }

            if (typeMatched && officerId > 0 && currentOfficerId == officerId) {
                selectedOfficer = officer;
                break;
            }
        }
    }

    if (selectedOfficer == null) {
        redirect(response, request, "officers", "error", "notfound");
        return;
    }

    request.setAttribute("officer", selectedOfficer);
    request.setAttribute("selectedOfficer", selectedOfficer);

    forward(request, response, "/admin/view-officer.jsp");
}

    private void insertAgriOfficer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String assignedDistrict = request.getParameter("assignedDistrict");

        if (isEmpty(assignedDistrict)) {
            assignedDistrict = request.getParameter("district");
        }

        if (isEmpty(fullName) || isEmpty(email) || isEmpty(password) || isEmpty(assignedDistrict)) {
            redirect(response, request, "addAgriOfficer", "error", "required");
            return;
        }

        boolean result = createAgriOfficer(fullName, email, phone, password, assignedDistrict);

        if (result) {
            redirect(response, request, "officers", "success", "created");
        } else {
            redirect(response, request, "addAgriOfficer", "error", "failed");
        }
    }

    private void insertDeliveryOfficer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String vehicleNo = request.getParameter("vehicleNo");
        String assignedDistrict = request.getParameter("assignedDistrict");
        String availabilityStatus = request.getParameter("availabilityStatus");

        if (isEmpty(assignedDistrict)) {
            assignedDistrict = request.getParameter("district");
        }

        if (isEmpty(availabilityStatus)) {
            availabilityStatus = "AVAILABLE";
        }

        if (!"AVAILABLE".equalsIgnoreCase(availabilityStatus)
                && !"BUSY".equalsIgnoreCase(availabilityStatus)
                && !"INACTIVE".equalsIgnoreCase(availabilityStatus)) {
            availabilityStatus = "AVAILABLE";
        }

        if (isEmpty(fullName) || isEmpty(email) || isEmpty(password)
                || isEmpty(vehicleNo) || isEmpty(assignedDistrict)) {
            redirect(response, request, "addDeliveryOfficer", "error", "required");
            return;
        }

        boolean result = createDeliveryOfficer(
                fullName,
                email,
                phone,
                password,
                vehicleNo,
                assignedDistrict,
                availabilityStatus
        );

        if (result) {
            redirect(response, request, "officers", "success", "created");
        } else {
            redirect(response, request, "addDeliveryOfficer", "error", "failed");
        }
    }

    private void blockOfficer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int userId = getIdParameter(request, "id", "userId");

        if (userId > 0 && adminDAO.blockOfficer(userId)) {
            redirect(response, request, "officers", "success", "blocked");
        } else {
            redirect(response, request, "officers", "error", "failed");
        }
    }

    private void activateOfficer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int userId = getIdParameter(request, "id", "userId");

        if (userId > 0 && adminDAO.activateOfficer(userId)) {
            redirect(response, request, "officers", "success", "activated");
        } else {
            redirect(response, request, "officers", "error", "failed");
        }
    }

    private void deleteOfficer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int userId = getIdParameter(request, "id", "userId");
        int officerId = getIntParameter(request, "officerId");
        String officerType = request.getParameter("officerType");

        if (userId <= 0 && officerId > 0) {
            userId = findOfficerUserId(officerId, officerType);
        }

        if (userId > 0 && deleteOfficerFromDatabase(userId)) {
            redirect(response, request, "officers", "success", "deleted");
        } else {
            redirect(response, request, "officers", "error", "failed");
        }
    }

    private void showCategories(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");

        List<Map<String, Object>> categoryList = adminDAO.getCategories(keyword, status);

        request.setAttribute("categories", categoryList);
        request.setAttribute("categoryList", categoryList);

        forward(request, response, "/admin/categories.jsp");
    }

    private void showAddCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        forward(request, response, "/admin/add-category.jsp");
    }

    private void showEditCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int categoryId = getIdParameter(request, "categoryId", "id");

        Map<String, Object> category = adminDAO.getCategoryById(categoryId);

        if (category == null) {
            redirect(response, request, "categories", "error", "notfound");
            return;
        }

        request.setAttribute("category", category);
        request.setAttribute("selectedCategory", category);

        forward(request, response, "/admin/edit-category.jsp");
    }

    private void insertCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String categoryName = request.getParameter("categoryName");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        if (isEmpty(categoryName)) {
            redirect(response, request, "addCategory", "error", "required");
            return;
        }

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        if (adminDAO.insertCategory(categoryName, description, status)) {
            redirect(response, request, "categories", "success", "created");
        } else {
            redirect(response, request, "addCategory", "error", "failed");
        }
    }

    private void updateCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int categoryId = getIdParameter(request, "categoryId", "id");
        String categoryName = request.getParameter("categoryName");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        if (categoryId <= 0 || isEmpty(categoryName)) {
            redirect(response, request, "categories", "error", "failed");
            return;
        }

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        if (adminDAO.updateCategory(categoryId, categoryName, description, status)) {
            redirect(response, request, "categories", "success", "updated");
        } else {
            redirect(response, request, "editCategory&categoryId=" + categoryId, "error", "failed");
        }
    }

    private void activateCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int categoryId = getIdParameter(request, "categoryId", "id");

        if (categoryId > 0 && adminDAO.activateCategory(categoryId)) {
            redirect(response, request, "categories", "success", "activated");
        } else {
            redirect(response, request, "categories", "error", "failed");
        }
    }

    private void deactivateCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int categoryId = getIdParameter(request, "categoryId", "id");

        if (categoryId > 0 && adminDAO.deactivateCategory(categoryId)) {
            redirect(response, request, "categories", "success", "deactivated");
        } else {
            redirect(response, request, "categories", "error", "failed");
        }
    }

    private void deleteCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int categoryId = getIdParameter(request, "categoryId", "id");

        if (categoryId > 0 && adminDAO.deleteCategory(categoryId)) {
            redirect(response, request, "categories", "success", "deleted");
        } else {
            redirect(response, request, "categories", "error", "failed");
        }
    }

    private void showProducts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");

        if (isEmpty(keyword)) {
            keyword = request.getParameter("search");
        }

        String status = request.getParameter("status");
        String categoryId = request.getParameter("categoryId");

        List<Map<String, Object>> productList = adminDAO.getProducts(keyword, status, categoryId);
        List<Map<String, Object>> categoryList = adminDAO.getCategories(null, "ACTIVE");

        request.setAttribute("products", productList);
        request.setAttribute("productList", productList);
        request.setAttribute("categories", categoryList);
        request.setAttribute("categoryList", categoryList);

        forward(request, response, "/admin/products.jsp");
    }

    private void showAddProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("categories", adminDAO.getCategories(null, "ACTIVE"));
        request.setAttribute("categoryList", adminDAO.getCategories(null, "ACTIVE"));

        request.setAttribute("farmers", adminDAO.getFarmers(null, "ACTIVE", null));
        request.setAttribute("farmerList", adminDAO.getFarmers(null, "ACTIVE", null));

        forward(request, response, "/admin/add-product.jsp");
    }

    private void showEditProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int productId = getIdParameter(request, "productId", "id");

        Map<String, Object> product = adminDAO.getProductById(productId);

        if (product == null) {
            redirect(response, request, "products", "error", "notfound");
            return;
        }

        request.setAttribute("product", product);
        request.setAttribute("selectedProduct", product);

        request.setAttribute("categories", adminDAO.getCategories(null, "ACTIVE"));
        request.setAttribute("categoryList", adminDAO.getCategories(null, "ACTIVE"));

        request.setAttribute("farmers", adminDAO.getFarmers(null, "ACTIVE", null));
        request.setAttribute("farmerList", adminDAO.getFarmers(null, "ACTIVE", null));

        forward(request, response, "/admin/edit-product.jsp");
    }

    private void insertProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {

        String productName = request.getParameter("productName");
        int categoryId = getIntParameter(request, "categoryId");
        int farmerId = getIntParameter(request, "farmerId");
        double price = getDoubleParameter(request, "price");
        double quantity = getDoubleParameter(request, "quantity");
        String unit = request.getParameter("unit");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        if (isEmpty(unit)) {
            unit = "KG";
        }

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        if (isEmpty(productName) || categoryId <= 0 || farmerId <= 0 || price <= 0 || quantity < 0) {
            redirect(response, request, "addProduct", "error", "required");
            return;
        }

        List<String> imagePaths = uploadProductImages(request);

        boolean result = insertProductWithImages(
                productName,
                categoryId,
                farmerId,
                price,
                quantity,
                unit,
                description,
                status,
                imagePaths
        );

        if (result) {
            redirect(response, request, "products", "success", "created");
        } else {
            redirect(response, request, "addProduct", "error", "failed");
        }
    }

    private void updateProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {

        int productId = getIntParameter(request, "productId");
        String productName = request.getParameter("productName");
        int categoryId = getIntParameter(request, "categoryId");
        int farmerId = getIntParameter(request, "farmerId");
        double price = getDoubleParameter(request, "price");
        double quantity = getDoubleParameter(request, "quantity");
        String unit = request.getParameter("unit");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        if (isEmpty(unit)) {
            unit = "KG";
        }

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        if (productId <= 0 || isEmpty(productName) || categoryId <= 0 || farmerId <= 0 || price <= 0 || quantity < 0) {
            redirect(response, request, "products", "error", "failed");
            return;
        }

        List<String> imagePaths = uploadProductImages(request);

        boolean result = updateProductWithImages(
                productId,
                productName,
                categoryId,
                farmerId,
                price,
                quantity,
                unit,
                description,
                status,
                imagePaths
        );

        if (result) {
            redirect(response, request, "products", "success", "updated");
        } else {
            redirect(response, request, "editProduct&productId=" + productId, "error", "failed");
        }
    }

    private void approveProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int productId = getIdParameter(request, "productId", "id");

        if (productId > 0 && updateProductStatus(productId, "ACTIVE")) {
            redirect(response, request, "products", "success", "approved");
        } else {
            redirect(response, request, "products", "error", "failed");
        }
    }

    private void activateProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int productId = getIdParameter(request, "productId", "id");

        if (productId > 0 && updateProductStatus(productId, "ACTIVE")) {
            redirect(response, request, "products", "success", "activated");
        } else {
            redirect(response, request, "products", "error", "failed");
        }
    }

    private void deactivateProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int productId = getIdParameter(request, "productId", "id");

        if (productId > 0 && updateProductStatus(productId, "BLOCKED")) {
            redirect(response, request, "products", "success", "deactivated");
        } else {
            redirect(response, request, "products", "error", "failed");
        }
    }

    private void deleteProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int productId = getIdParameter(request, "productId", "id");

        if (productId > 0 && deleteProductFromDatabase(productId)) {
            redirect(response, request, "products", "success", "deleted");
        } else {
            redirect(response, request, "products", "error", "failed");
        }
    }

    private void showOrders(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String paymentStatus = request.getParameter("paymentStatus");

        List<Order> orderList = adminDAO.getOrders(keyword, status, paymentStatus);

        request.setAttribute("orders", orderList);
        request.setAttribute("orderList", orderList);

        forward(request, response, "/admin/orders.jsp");
    }

    private void confirmOrder(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");

        boolean result;

        try {
            result = adminDAO.confirmOrder(orderId);
        } catch (Exception e) {
            result = adminDAO.acceptOrder(orderId);
        }

        if (orderId > 0 && result) {
            redirect(response, request, "orders", "success", "confirmed");
        } else {
            redirect(response, request, "orders", "error", "failed");
        }
    }

    private void processOrder(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");

        if (orderId > 0 && adminDAO.processOrder(orderId)) {
            redirect(response, request, "orders", "success", "processing");
        } else {
            redirect(response, request, "orders", "error", "failed");
        }
    }

    private void completeOrder(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");

        if (orderId > 0 && adminDAO.completeOrder(orderId)) {
            redirect(response, request, "orders", "success", "completed");
        } else {
            redirect(response, request, "orders", "error", "failed");
        }
    }

    private void cancelOrder(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");

        if (orderId > 0 && adminDAO.cancelOrder(orderId)) {
            redirect(response, request, "orders", "success", "cancelled");
        } else {
            redirect(response, request, "orders", "error", "failed");
        }
    }

    private void sendToDelivery(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");

        if (orderId > 0 && adminDAO.sendToDelivery(orderId)) {
            redirect(response, request, "orders", "success", "delivery");
        } else {
            redirect(response, request, "orders", "error", "failed");
        }
    }

    private void showPayments(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String method = request.getParameter("method");

        List<Map<String, Object>> paymentList = adminDAO.getPayments(keyword, status, method);

        request.setAttribute("payments", paymentList);
        request.setAttribute("paymentList", paymentList);

        forward(request, response, "/admin/payments.jsp");
    }

    private void updatePaymentStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int paymentId = getIdParameter(request, "paymentId", "id");
        String status = request.getParameter("paymentStatus");

        if (isEmpty(status)) {
            status = request.getParameter("status");
        }

        if (paymentId > 0 && !isEmpty(status) && adminDAO.updatePaymentStatus(paymentId, status)) {
            redirect(response, request, "payments", "success", "updated");
        } else {
            redirect(response, request, "payments", "error", "failed");
        }
    }

    private void markPaymentPaid(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int paymentId = getIdParameter(request, "paymentId", "id");

        if (paymentId > 0 && adminDAO.markPaymentPaid(paymentId)) {
            redirect(response, request, "payments", "success", "paid");
        } else {
            redirect(response, request, "payments", "error", "failed");
        }
    }

    private void refundPayment(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int paymentId = getIdParameter(request, "paymentId", "id");

        if (paymentId > 0 && adminDAO.refundPayment(paymentId)) {
            redirect(response, request, "payments", "success", "refunded");
        } else {
            redirect(response, request, "payments", "error", "failed");
        }
    }

    private void cancelPayment(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int paymentId = getIdParameter(request, "paymentId", "id");

        if (paymentId > 0 && adminDAO.cancelPayment(paymentId)) {
            redirect(response, request, "payments", "success", "cancelled");
        } else {
            redirect(response, request, "payments", "error", "failed");
        }
    }

    private void showDeliveries(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");

        if (isEmpty(keyword)) {
            keyword = request.getParameter("search");
        }

        String status = request.getParameter("status");

        List deliveryList = adminDAO.getDeliveries(keyword, status);

        request.setAttribute("deliveries", deliveryList);
        request.setAttribute("deliveryList", deliveryList);

        forward(request, response, "/admin/deliveries.jsp");
    }

    private void assignDelivery(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int deliveryId = getIdParameter(request, "deliveryId", "id");

        if (deliveryId > 0 && adminDAO.assignDelivery(deliveryId)) {
            redirect(response, request, "deliveries", "success", "assigned");
        } else {
            redirect(response, request, "deliveries", "error", "failed");
        }
    }

    private void markPickedUp(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        /*
           orders.order_status does not have PICKED_UP.
           Old picked-up action is converted to OUT_FOR_DELIVERY.
        */
        outForDelivery(request, response);
    }

    private void outForDelivery(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");
        int deliveryId = getIntParameter(request, "deliveryId");

        boolean result = false;

        if (orderId > 0) {
            result = adminDAO.updateDeliveryStatus(orderId, "OUT_FOR_DELIVERY");
        } else if (deliveryId > 0) {
            result = adminDAO.updateDeliveryStatusByDeliveryId(deliveryId, "OUT_FOR_DELIVERY");
        }

        if (result) {
            redirect(response, request, "deliveries", "success", "out");
        } else {
            redirect(response, request, "deliveries", "error", "failed");
        }
    }

    private void markDelivered(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");
        int deliveryId = getIntParameter(request, "deliveryId");

        boolean result = false;

        if (orderId > 0) {
            result = adminDAO.updateDeliveryStatus(orderId, "DELIVERED");
        } else if (deliveryId > 0) {
            result = adminDAO.updateDeliveryStatusByDeliveryId(deliveryId, "DELIVERED");
        }

        if (result) {
            redirect(response, request, "deliveries", "success", "delivered");
        } else {
            redirect(response, request, "deliveries", "error", "failed");
        }
    }

    private void markDeliveryFailed(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        /*
           orders.order_status does not have FAILED.
           Old failed action is converted to CANCELLED.
        */
        cancelDelivery(request, response);
    }

    private void cancelDelivery(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");
        int deliveryId = getIntParameter(request, "deliveryId");

        boolean result = false;

        if (orderId > 0) {
            result = adminDAO.updateDeliveryStatus(orderId, "CANCELLED");
        } else if (deliveryId > 0) {
            result = adminDAO.updateDeliveryStatusByDeliveryId(deliveryId, "CANCELLED");
        }

        if (result) {
            redirect(response, request, "deliveries", "success", "cancelled");
        } else {
            redirect(response, request, "deliveries", "error", "failed");
        }
    }

    private void updateDeliveryStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = getIdParameter(request, "orderId", "id");
        int deliveryId = getIntParameter(request, "deliveryId");

        String status = request.getParameter("deliveryStatus");

        if (isEmpty(status)) {
            status = request.getParameter("status");
        }

        status = normalizeAdminDeliveryStatus(status);

        String driverName = getTextParameter(request, "driverName");
        String driverPhone = getTextParameter(request, "driverPhone");
        String trackingNo = getTextParameter(request, "trackingNo");
        String notes = getTextParameter(request, "notes");
        Double deliveryFee = getNullableDoubleParameter(request, "deliveryFee");

        if (isEmpty(status)) {
            redirect(response, request, "deliveries", "error", "failed");
            return;
        }

        boolean result = false;

        /*
            Full delivery update for admin/deliveries.jsp.
            This updates delivery status, driver details, tracking number,
            delivery fee, notes, delivered date, and related order status.
        */
        if (deliveryId > 0) {
            result = updateDeliveryDetailsByDeliveryId(
                    deliveryId,
                    status,
                    deliveryFee,
                    driverName,
                    driverPhone,
                    trackingNo,
                    notes
            );

            /*
                Fallback to your existing DAO method.
                This keeps compatibility if some optional columns are missing.
            */
            if (!result) {
                result = adminDAO.updateDeliveryStatusByDeliveryId(deliveryId, status);
            }

        } else if (orderId > 0) {
            result = updateDeliveryDetailsByOrderId(
                    orderId,
                    status,
                    deliveryFee,
                    driverName,
                    driverPhone,
                    trackingNo,
                    notes
            );

            if (!result) {
                result = adminDAO.updateDeliveryStatus(orderId, status);
            }
        }

        if (result) {
            redirect(response, request, "deliveries", "success", "updated");
        } else {
            redirect(response, request, "deliveries", "error", "failed");
        }
    }

    private boolean updateDeliveryDetailsByDeliveryId(int deliveryId,
                                                      String status,
                                                      Double deliveryFee,
                                                      String driverName,
                                                      String driverPhone,
                                                      String trackingNo,
                                                      String notes) {

        if (deliveryId <= 0) {
            return false;
        }

        return updateDeliveryDetails(
                "delivery_id",
                deliveryId,
                status,
                deliveryFee,
                driverName,
                driverPhone,
                trackingNo,
                notes
        );
    }

    private boolean updateDeliveryDetailsByOrderId(int orderId,
                                                   String status,
                                                   Double deliveryFee,
                                                   String driverName,
                                                   String driverPhone,
                                                   String trackingNo,
                                                   String notes) {

        if (orderId <= 0) {
            return false;
        }

        return updateDeliveryDetails(
                "order_id",
                orderId,
                status,
                deliveryFee,
                driverName,
                driverPhone,
                trackingNo,
                notes
        );
    }

    private boolean updateDeliveryDetails(String whereColumn,
                                          int whereValue,
                                          String status,
                                          Double deliveryFee,
                                          String driverName,
                                          String driverPhone,
                                          String trackingNo,
                                          String notes) {

        Connection con = null;
        PreparedStatement ps = null;

        try {
            if (whereValue <= 0 || isEmpty(whereColumn)) {
                return false;
            }

            if (!"delivery_id".equalsIgnoreCase(whereColumn)
                    && !"order_id".equalsIgnoreCase(whereColumn)) {
                return false;
            }

            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            StringBuilder sql = new StringBuilder();
            List<Object> params = new ArrayList<Object>();

            sql.append("UPDATE deliveries SET ");

            int setCount = 0;

            if (columnExistsInTable("deliveries", "delivery_status")) {
                setCount = addDeliverySetPart(sql, params, setCount, "delivery_status", status);
            } else if (columnExistsInTable("deliveries", "status")) {
                setCount = addDeliverySetPart(sql, params, setCount, "status", status);
            }

            if (columnExistsInTable("deliveries", "driver_name")) {
                setCount = addDeliverySetPart(sql, params, setCount, "driver_name", driverName);
            }

            if (columnExistsInTable("deliveries", "driver_phone")) {
                setCount = addDeliverySetPart(sql, params, setCount, "driver_phone", driverPhone);
            }

            if (columnExistsInTable("deliveries", "tracking_no")) {
                setCount = addDeliverySetPart(sql, params, setCount, "tracking_no", trackingNo);
            }

            if (deliveryFee != null && columnExistsInTable("deliveries", "delivery_fee")) {
                setCount = addDeliverySetPart(sql, params, setCount, "delivery_fee", deliveryFee);
            }

            if (columnExistsInTable("deliveries", "notes")) {
                setCount = addDeliverySetPart(sql, params, setCount, "notes", notes);
            }

            if ("DELIVERED".equalsIgnoreCase(status)) {
                if (columnExistsInTable("deliveries", "delivered_date")) {
                    if (setCount > 0) {
                        sql.append(", ");
                    }
                    sql.append("delivered_date = NOW()");
                    setCount++;
                }

                if (columnExistsInTable("deliveries", "actual_delivery_date")) {
                    if (setCount > 0) {
                        sql.append(", ");
                    }
                    sql.append("actual_delivery_date = NOW()");
                    setCount++;
                }
            }

            if (columnExistsInTable("deliveries", "updated_at")) {
                if (setCount > 0) {
                    sql.append(", ");
                }
                sql.append("updated_at = NOW()");
                setCount++;
            }

            if (setCount <= 0) {
                con.rollback();
                return false;
            }

            sql.append(" WHERE ").append(whereColumn).append(" = ?");

            ps = con.prepareStatement(sql.toString());

            int index = 1;

            for (Object param : params) {
                if (param instanceof Double) {
                    ps.setDouble(index, ((Double) param).doubleValue());
                } else {
                    ps.setString(index, param == null ? "" : param.toString());
                }

                index++;
            }

            ps.setInt(index, whereValue);

            int rows = ps.executeUpdate();

            if (rows <= 0) {
                con.rollback();
                return false;
            }

            int orderId = 0;

            if ("order_id".equalsIgnoreCase(whereColumn)) {
                orderId = whereValue;
            } else if ("delivery_id".equalsIgnoreCase(whereColumn)) {
                orderId = getOrderIdByDeliveryId(con, whereValue);
            }

            if (orderId > 0) {
                updateOrderStatusForDelivery(con, orderId, status);
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private int addDeliverySetPart(StringBuilder sql,
                                   List<Object> params,
                                   int setCount,
                                   String columnName,
                                   Object value) {

        if (setCount > 0) {
            sql.append(", ");
        }

        sql.append(columnName).append(" = ?");
        params.add(value);

        return setCount + 1;
    }

    private int getOrderIdByDeliveryId(Connection con, int deliveryId) {

        if (con == null || deliveryId <= 0) {
            return 0;
        }

        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            if (!columnExistsInTable("deliveries", "order_id")) {
                return 0;
            }

            String sql = "SELECT order_id FROM deliveries WHERE delivery_id = ? LIMIT 1";

            ps = con.prepareStatement(sql);
            ps.setInt(1, deliveryId);

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("order_id");
            }

            return 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return 0;

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
        }
    }

    private void updateOrderStatusForDelivery(Connection con, int orderId, String deliveryStatus)
            throws SQLException {

        if (con == null || orderId <= 0) {
            return;
        }

        if (!columnExistsInTable("orders", "order_status")) {
            return;
        }

        String orderStatus = normalizeOrderStatusForDelivery(deliveryStatus);

        String sql;

        if (columnExistsInTable("orders", "updated_at")) {
            sql = "UPDATE orders SET order_status = ?, updated_at = NOW() WHERE order_id = ?";
        } else {
            sql = "UPDATE orders SET order_status = ? WHERE order_id = ?";
        }

        PreparedStatement ps = null;

        try {
            ps = con.prepareStatement(sql);
            ps.setString(1, orderStatus);
            ps.setInt(2, orderId);
            ps.executeUpdate();

        } finally {
            closeStatement(ps);
        }
    }

    private String normalizeOrderStatusForDelivery(String deliveryStatus) {

        if (deliveryStatus == null) {
            return "READY_FOR_DELIVERY";
        }

        String value = deliveryStatus.trim().toUpperCase();

        if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
            return "DELIVERED";
        }

        if ("CANCELLED".equals(value)
                || "FAILED".equals(value)
                || "REJECTED".equals(value)) {
            return "CANCELLED";
        }

        if ("OUT_FOR_DELIVERY".equals(value)
                || "ON_THE_WAY".equals(value)
                || "PICKED_UP".equals(value)
                || "SHIPPED".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        return "READY_FOR_DELIVERY";
    }

    private String normalizeAdminDeliveryStatus(String status) {

        if (status == null || status.trim().isEmpty()) {
            return "PENDING";
        }

        String value = status.trim().toUpperCase();

        if ("PENDING".equals(value)) {
            return "PENDING";
        }

        if ("ASSIGNED".equals(value)) {
            return "ASSIGNED";
        }

        /*
            To avoid enum errors, these are stored as OUT_FOR_DELIVERY.
        */
        if ("PICKED_UP".equals(value)
                || "ON_THE_WAY".equals(value)
                || "OUT_FOR_DELIVERY".equals(value)
                || "SHIPPED".equals(value)) {
            return "OUT_FOR_DELIVERY";
        }

        if ("DELIVERED".equals(value) || "COMPLETED".equals(value)) {
            return "DELIVERED";
        }

        if ("CANCELLED".equals(value)
                || "FAILED".equals(value)
                || "REJECTED".equals(value)) {
            return "CANCELLED";
        }

        return "PENDING";
    }

    private boolean columnExistsInTable(String tableName, String columnName) {

        if (isEmpty(tableName) || isEmpty(columnName)) {
            return false;
        }

        String sql = "SELECT COUNT(*) AS total "
                + "FROM information_schema.columns "
                + "WHERE table_schema = DATABASE() "
                + "AND table_name = ? "
                + "AND column_name = ?";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, tableName);
            ps.setString(2, columnName);

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("total") > 0;
            }

            return false;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private String getTextParameter(HttpServletRequest request, String name) {

        if (request == null || name == null) {
            return "";
        }

        String value = request.getParameter(name);

        if (value == null) {
            return "";
        }

        return value.trim();
    }

    private Double getNullableDoubleParameter(HttpServletRequest request, String name) {

        try {
            if (request == null || name == null) {
                return null;
            }

            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return null;
            }

            return Double.valueOf(value.trim());

        } catch (Exception e) {
            return null;
        }
    }

    private void showReviews(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String rating = request.getParameter("rating");

        List<Map<String, Object>> reviewList = adminDAO.getReviews(keyword, status, rating);

        request.setAttribute("reviews", reviewList);
        request.setAttribute("reviewList", reviewList);

        forward(request, response, "/admin/reviews.jsp");
    }

    private void hideReview(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int reviewId = getIdParameter(request, "reviewId", "id");

        if (reviewId > 0 && adminDAO.hideReview(reviewId)) {
            redirect(response, request, "reviews", "success", "hidden");
        } else {
            redirect(response, request, "reviews", "error", "failed");
        }
    }

    private void showReview(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int reviewId = getIdParameter(request, "reviewId", "id");

        if (reviewId > 0 && adminDAO.showReview(reviewId)) {
            redirect(response, request, "reviews", "success", "visible");
        } else {
            redirect(response, request, "reviews", "error", "failed");
        }
    }

    private void deleteReview(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int reviewId = getIdParameter(request, "reviewId", "id");

        if (reviewId > 0 && adminDAO.deleteReview(reviewId)) {
            redirect(response, request, "reviews", "success", "deleted");
        } else {
            redirect(response, request, "reviews", "error", "failed");
        }
    }

            private void showReports(HttpServletRequest request, HttpServletResponse response)
                throws ServletException, IOException {

            String dateFrom = request.getParameter("dateFrom");
            String dateTo = request.getParameter("dateTo");

            request.setAttribute("totalFarmers", adminDAO.getTotalFarmers());
            request.setAttribute("totalBuyers", adminDAO.getTotalBuyers());

            request.setAttribute("totalProducts", adminDAO.getTotalProducts());
            request.setAttribute("activeProducts", adminDAO.getActiveProducts());
            request.setAttribute("lowStockProducts", adminDAO.getLowStockProducts());

            request.setAttribute("totalOrders", adminDAO.getTotalOrders());
            request.setAttribute("pendingOrders", adminDAO.getPendingOrders());
            request.setAttribute("completedOrders", adminDAO.getCompletedOrders());
            request.setAttribute("cancelledOrders", adminDAO.getCancelledOrders());

            /*
                FIX:
                These values are used in reports.jsp.
                If these are not set, JSP shows 0.
            */
            request.setAttribute("totalPayments", adminDAO.getTotalPayments());
            request.setAttribute("totalDeliveries", adminDAO.getTotalDeliveries());
            request.setAttribute("totalReviews", adminDAO.getTotalReviews());

            request.setAttribute("totalRevenue", adminDAO.getTotalRevenue(dateFrom, dateTo));
            request.setAttribute("monthlyRevenue", adminDAO.getMonthlyRevenue());
            request.setAttribute("todayRevenue", adminDAO.getTodayRevenue());

            request.setAttribute("monthlySalesLabels", adminDAO.getMonthlySalesLabels(dateFrom, dateTo));
            request.setAttribute("monthlySalesData", adminDAO.getMonthlySalesData(dateFrom, dateTo));

            request.setAttribute("categoryLabels", adminDAO.getCategoryLabels());
            request.setAttribute("categoryProductData", adminDAO.getCategoryProductData());
            request.setAttribute("categoryStockData", adminDAO.getCategoryStockData());

            request.setAttribute("orderStatusLabels", adminDAO.getOrderStatusLabels());
            request.setAttribute("orderStatusData", adminDAO.getOrderStatusData());

            request.setAttribute("topProductLabels", adminDAO.getTopProductLabels());
            request.setAttribute("topProductData", adminDAO.getTopProductData());

            request.setAttribute("recentOrders", adminDAO.getRecentOrders(10));

            forward(request, response, "/admin/reports.jsp");
        }

    private void showAIDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("totalProducts", adminDAO.getTotalProducts());
        request.setAttribute("lowStockCount", adminDAO.getLowStockProducts());
        request.setAttribute("totalAIPredictions", adminDAO.getTotalAIPredictions());
        request.setAttribute("unreadNotifications", adminDAO.getUnreadNotifications());

        request.setAttribute("aiPredictions", adminDAO.getAIPredictions());
        request.setAttribute("predictions", adminDAO.getAIPredictions());
        request.setAttribute("predictionList", adminDAO.getAIPredictions());
        request.setAttribute("latestPredictions", adminDAO.getLatestAIPredictions(10));

        request.setAttribute("aiAlerts", adminDAO.getAIAlerts());
        request.setAttribute("alerts", adminDAO.getAIAlerts());

        request.setAttribute("lowStockProducts", adminDAO.getLowStockProductList());
        request.setAttribute("fastMovingProducts", adminDAO.getFastMovingProducts());
        request.setAttribute("slowMovingProducts", adminDAO.getSlowMovingProducts());
        request.setAttribute("deadStockProducts", adminDAO.getDeadStockProducts());

        request.setAttribute("trendMessage", adminDAO.getTrendMessage());
        request.setAttribute("recommendationMessage", adminDAO.getRecommendationMessage());

        request.setAttribute("predictionLabels", adminDAO.getTopProductLabels());
        request.setAttribute("predictionData", adminDAO.getTopProductData());

        request.setAttribute("demandLabels", adminDAO.getMonthlySalesLabels(null, null));
        request.setAttribute("demandData", adminDAO.getMonthlySalesData(null, null));

        request.setAttribute("stockRiskLabels", adminDAO.getCategoryLabels());
        request.setAttribute("stockRiskData", adminDAO.getCategoryStockData());

        forward(request, response, "/admin/ai-dashboard.jsp");
    }

    private void generateAI(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        if (adminDAO.generateLowStockNotifications()) {
            redirect(response, request, "aiDashboard", "success", "generated");
        } else {
            redirect(response, request, "aiDashboard", "error", "failed");
        }
    }

    private void deleteAIPrediction(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int predictionId = getIdParameter(request, "predictionId", "id");

        if (predictionId > 0 && adminDAO.deleteAIPrediction(predictionId)) {
            redirect(response, request, "aiDashboard", "success", "deleted");
        } else {
            redirect(response, request, "aiDashboard", "error", "failed");
        }
    }

    private void markAIAlertRead(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int alertId = getIdParameter(request, "alertId", "id");

        if (alertId > 0 && adminDAO.markAIAlertRead(alertId)) {
            redirect(response, request, "aiDashboard", "success", "read");
        } else {
            redirect(response, request, "aiDashboard", "error", "failed");
        }
    }

    private void deleteAIAlert(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int alertId = getIdParameter(request, "alertId", "id");

        if (alertId > 0 && adminDAO.deleteAIAlert(alertId)) {
            redirect(response, request, "aiDashboard", "success", "deleted");
        } else {
            redirect(response, request, "aiDashboard", "error", "failed");
        }
    }

    private void showSettings(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        forward(request, response, "/admin/settings.jsp");
    }

    private void updateAdminProfile(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int userId = 0;

        if (session != null && session.getAttribute("userId") != null) {
            try {
                userId = Integer.parseInt(session.getAttribute("userId").toString());
            } catch (Exception e) {
                userId = 0;
            }
        }

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        if (userId <= 0 || isEmpty(fullName) || isEmpty(email)) {
            redirect(response, request, "settings", "error", "failed");
            return;
        }

        boolean result = adminDAO.updateAdminProfile(userId, fullName, email, phone);

        if (result) {
            session.setAttribute("fullName", fullName);
            session.setAttribute("email", email);
            session.setAttribute("phone", phone);

            redirect(response, request, "settings", "success", "profile");
        } else {
            redirect(response, request, "settings", "error", "failed");
        }
    }

    private void changePassword(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        int userId = 0;

        if (session != null && session.getAttribute("userId") != null) {
            try {
                userId = Integer.parseInt(session.getAttribute("userId").toString());
            } catch (Exception e) {
                userId = 0;
            }
        }

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (userId <= 0 || isEmpty(currentPassword) || isEmpty(newPassword) || isEmpty(confirmPassword)) {
            redirect(response, request, "settings", "error", "failed");
            return;
        }

        if (newPassword.length() < 5) {
            redirect(response, request, "settings", "error", "shortpassword");
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            redirect(response, request, "settings", "error", "passwordmismatch");
            return;
        }

        boolean result = adminDAO.changePassword(userId, currentPassword, newPassword);

        if (result) {
            redirect(response, request, "settings", "success", "password");
        } else {
            redirect(response, request, "settings", "error", "failed");
        }
    }

    private void updateMarketplaceSettings(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        if (adminDAO.updateMarketplaceSettings()) {
            redirect(response, request, "settings", "success", "updated");
        } else {
            redirect(response, request, "settings", "error", "failed");
        }
    }

    private void updateAccountSettings(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        if (adminDAO.updateAccountSettings()) {
            redirect(response, request, "settings", "success", "updated");
        } else {
            redirect(response, request, "settings", "error", "failed");
        }
    }

    private void updateSecuritySettings(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        if (adminDAO.updateSecuritySettings()) {
            redirect(response, request, "settings", "success", "updated");
        } else {
            redirect(response, request, "settings", "error", "failed");
        }
    }

    private void showNotifications(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String type = request.getParameter("type");
        String read = request.getParameter("read");

        List<Notification> notificationList = adminDAO.getNotifications(keyword, type, read);

        request.setAttribute("notifications", notificationList);
        request.setAttribute("notificationList", notificationList);

        forward(request, response, "/admin/notifications.jsp");
    }

    private void markNotificationRead(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int notificationId = getIdParameter(request, "notificationId", "id");

        if (notificationId > 0 && adminDAO.markNotificationRead(notificationId)) {
            redirect(response, request, "notifications", "success", "read");
        } else {
            redirect(response, request, "notifications", "error", "failed");
        }
    }

    private void markNotificationUnread(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int notificationId = getIdParameter(request, "notificationId", "id");

        if (notificationId > 0 && adminDAO.markNotificationUnread(notificationId)) {
            redirect(response, request, "notifications", "success", "unread");
        } else {
            redirect(response, request, "notifications", "error", "failed");
        }
    }

    private void markAllNotificationsRead(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        if (adminDAO.markAllNotificationsRead()) {
            redirect(response, request, "notifications", "success", "allread");
        } else {
            redirect(response, request, "notifications", "error", "failed");
        }
    }

    private void deleteNotification(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int notificationId = getIdParameter(request, "notificationId", "id");

        if (notificationId > 0 && adminDAO.deleteNotification(notificationId)) {
            redirect(response, request, "notifications", "success", "deleted");
        } else {
            redirect(response, request, "notifications", "error", "failed");
        }
    }

    private void clearNotifications(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        if (adminDAO.clearOldNotifications()) {
            redirect(response, request, "notifications", "success", "cleared");
        } else {
            redirect(response, request, "notifications", "error", "failed");
        }
    }

    private boolean insertProductWithImages(String productName,
                                            int categoryId,
                                            int farmerId,
                                            double price,
                                            double quantity,
                                            String unit,
                                            String description,
                                            String status,
                                            List<String> imagePaths) {

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "INSERT INTO products "
                    + "(farmer_id, category_id, product_name, description, unit_type, price, quantity, "
                    + "reorder_level, available_from, status, is_featured, created_at) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 5.00, CURDATE(), ?, 0, NOW())";

            ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            ps.setInt(1, farmerId);
            ps.setInt(2, categoryId);
            ps.setString(3, productName);
            ps.setString(4, description);
            ps.setString(5, normalizeUnitType(unit));
            ps.setDouble(6, price);
            ps.setDouble(7, quantity);
            ps.setString(8, normalizeProductStatus(status));

            int rows = ps.executeUpdate();

            if (rows <= 0) {
                con.rollback();
                return false;
            }

            rs = ps.getGeneratedKeys();

            int productId = 0;

            if (rs.next()) {
                productId = rs.getInt(1);
            }

            if (productId <= 0) {
                con.rollback();
                return false;
            }

            insertProductImages(con, productId, imagePaths);

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            return false;

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private boolean updateProductWithImages(int productId,
                                            String productName,
                                            int categoryId,
                                            int farmerId,
                                            double price,
                                            double quantity,
                                            String unit,
                                            String description,
                                            String status,
                                            List<String> imagePaths) {

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql = "UPDATE products "
                    + "SET farmer_id = ?, category_id = ?, product_name = ?, description = ?, "
                    + "unit_type = ?, price = ?, quantity = ?, status = ?, updated_at = NOW() "
                    + "WHERE product_id = ?";

            ps = con.prepareStatement(sql);

            ps.setInt(1, farmerId);
            ps.setInt(2, categoryId);
            ps.setString(3, productName);
            ps.setString(4, description);
            ps.setString(5, normalizeUnitType(unit));
            ps.setDouble(6, price);
            ps.setDouble(7, quantity);
            ps.setString(8, normalizeProductStatus(status));
            ps.setInt(9, productId);

            int rows = ps.executeUpdate();

            if (rows <= 0) {
                con.rollback();
                return false;
            }

            if (imagePaths != null && !imagePaths.isEmpty()) {
                deleteProductImages(con, productId);
                insertProductImages(con, productId, imagePaths);
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private void insertProductImages(Connection con, int productId, List<String> imagePaths)
            throws SQLException {

        if (con == null || productId <= 0 || imagePaths == null || imagePaths.isEmpty()) {
            return;
        }

        String sql = "INSERT INTO product_images "
                + "(product_id, image_path, is_main, uploaded_at) "
                + "VALUES (?, ?, ?, NOW())";

        PreparedStatement ps = null;

        try {
            ps = con.prepareStatement(sql);

            for (int i = 0; i < imagePaths.size(); i++) {
                String imagePath = imagePaths.get(i);

                if (isEmpty(imagePath)) {
                    continue;
                }

                ps.setInt(1, productId);
                ps.setString(2, imagePath);
                ps.setInt(3, i == 0 ? 1 : 0);
                ps.addBatch();
            }

            ps.executeBatch();

        } finally {
            closeStatement(ps);
        }
    }

    private void deleteProductImages(Connection con, int productId)
            throws SQLException {

        if (con == null || productId <= 0) {
            return;
        }

        String sql = "DELETE FROM product_images WHERE product_id = ?";

        PreparedStatement ps = null;

        try {
            ps = con.prepareStatement(sql);
            ps.setInt(1, productId);
            ps.executeUpdate();

        } finally {
            closeStatement(ps);
        }
    }

    private boolean updateProductStatus(int productId, String status) {

        String sql = "UPDATE products SET status = ?, updated_at = NOW() WHERE product_id = ?";

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setString(1, normalizeProductStatus(status));
            ps.setInt(2, productId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private boolean deleteProductFromDatabase(int productId) {

        String sql = "DELETE FROM products WHERE product_id = ?";

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, productId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private String normalizeUnitType(String unit) {

        if (unit == null || unit.trim().isEmpty()) {
            return "KG";
        }

        String value = unit.trim().toUpperCase();

        if ("KG".equals(value) || "KILO".equals(value) || "KILOGRAM".equals(value)) {
            return "KG";
        }

        if ("G".equals(value) || "GRAM".equals(value) || "GRAMS".equals(value)) {
            return "GRAM";
        }

        if ("BUNCH".equals(value) || "BUNDLE".equals(value)) {
            return "BUNCH";
        }

        if ("PACKET".equals(value) || "PKT".equals(value)) {
            return "PACKET";
        }

        if ("BOX".equals(value)) {
            return "BOX";
        }

        if ("PIECE".equals(value) || "PCS".equals(value) || "PC".equals(value)) {
            return "PIECE";
        }

        return "KG";
    }

    private String normalizeProductStatus(String status) {

        if (status == null || status.trim().isEmpty()) {
            return "ACTIVE";
        }

        String value = status.trim().toUpperCase();

        if ("PENDING".equals(value)) {
            return "PENDING";
        }

        if ("ACTIVE".equals(value) || "APPROVED".equals(value)) {
            return "ACTIVE";
        }

        if ("OUT_OF_STOCK".equals(value)) {
            return "OUT_OF_STOCK";
        }

        if ("BLOCKED".equals(value) || "INACTIVE".equals(value) || "DEACTIVATED".equals(value)) {
            return "BLOCKED";
        }

        return "ACTIVE";
    }

    private boolean createAgriOfficer(String fullName,
                                      String email,
                                      String phone,
                                      String password,
                                      String assignedDistrict) {

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            int userId = insertOfficerUser(con, "AGRI_OFFICER", fullName, email, phone, password);

            if (userId <= 0) {
                con.rollback();
                return false;
            }

            String sql = "INSERT INTO agri_officers "
                    + "(user_id, assigned_district, created_at) "
                    + "VALUES (?, ?, NOW())";

            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setString(2, assignedDistrict);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                con.commit();
                return true;
            }

            con.rollback();
            return false;

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private boolean createDeliveryOfficer(String fullName,
                                          String email,
                                          String phone,
                                          String password,
                                          String vehicleNo,
                                          String assignedDistrict,
                                          String availabilityStatus) {

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            int userId = insertOfficerUser(con, "DELIVERY_OFFICER", fullName, email, phone, password);

            if (userId <= 0) {
                con.rollback();
                return false;
            }

            String sql = "INSERT INTO delivery_officers "
                    + "(user_id, vehicle_no, assigned_district, availability_status, created_at) "
                    + "VALUES (?, ?, ?, ?, NOW())";

            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setString(2, vehicleNo);
            ps.setString(3, assignedDistrict);
            ps.setString(4, availabilityStatus.toUpperCase());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                con.commit();
                return true;
            }

            con.rollback();
            return false;

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private int insertOfficerUser(Connection con,
                                  String roleName,
                                  String fullName,
                                  String email,
                                  String phone,
                                  String password) throws SQLException {

        int roleId = getRoleId(con, roleName);

        if (roleId <= 0) {
            return 0;
        }

        String sql = "INSERT INTO users "
                + "(role_id, full_name, email, phone, password_hash, status, email_verified, created_at, updated_at) "
                + "VALUES (?, ?, ?, ?, SHA2(?, 256), 'ACTIVE', 1, NOW(), NOW())";

        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            ps.setInt(1, roleId);
            ps.setString(2, fullName);
            ps.setString(3, email);
            ps.setString(4, phone);
            ps.setString(5, password);

            int rows = ps.executeUpdate();

            if (rows <= 0) {
                return 0;
            }

            rs = ps.getGeneratedKeys();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
        }
    }

    private int getRoleId(Connection con, String roleName) throws SQLException {

        String sql = "SELECT role_id FROM roles WHERE role_name = ? LIMIT 1";

        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            ps = con.prepareStatement(sql);
            ps.setString(1, roleName);

            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("role_id");
            }

            return 0;

        } finally {
            closeResultSet(rs);
            closeStatement(ps);
        }
    }

    private int findOfficerUserId(int officerId, String officerType) {

        if (officerId <= 0) {
            return 0;
        }

        String sql;

        if ("AGRI_OFFICER".equalsIgnoreCase(officerType)) {
            sql = "SELECT user_id FROM agri_officers WHERE officer_id = ?";
        } else if ("DELIVERY_OFFICER".equalsIgnoreCase(officerType)) {
            sql = "SELECT user_id FROM delivery_officers WHERE delivery_officer_id = ?";
        } else {
            sql = "SELECT user_id FROM agri_officers WHERE officer_id = ? "
                    + "UNION "
                    + "SELECT user_id FROM delivery_officers WHERE delivery_officer_id = ? "
                    + "LIMIT 1";
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, officerId);

            if (sql.contains("UNION")) {
                ps.setInt(2, officerId);
            }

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

    private boolean deleteOfficerFromDatabase(int userId) {

        String sql = "DELETE u FROM users u "
                + "INNER JOIN roles r ON u.role_id = r.role_id "
                + "WHERE u.user_id = ? "
                + "AND r.role_name IN ('AGRI_OFFICER', 'DELIVERY_OFFICER')";

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(sql);

            ps.setInt(1, userId);

            int rows = ps.executeUpdate();

            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        } finally {
            closeStatement(ps);
            closeConnection(con);
        }
    }

    private int getMapInt(Map<String, Object> map, String key) {

        if (map == null || key == null) {
            return 0;
        }

        Object value = map.get(key);

        if (value == null) {
            return 0;
        }

        try {
            return Integer.parseInt(value.toString());
        } catch (Exception e) {
            return 0;
        }
    }

    private void forward(HttpServletRequest request, HttpServletResponse response, String path)
            throws ServletException, IOException {

        RequestDispatcher rd = request.getRequestDispatcher(path);
        rd.forward(request, response);
    }

    private void redirect(HttpServletResponse response,
                          HttpServletRequest request,
                          String action,
                          String key,
                          String value) throws IOException {

        response.sendRedirect(request.getContextPath()
                + "/admin?action=" + action
                + "&" + key + "=" + value);
    }

    private int getIdParameter(HttpServletRequest request, String name1, String name2) {

        int value = getIntParameter(request, name1);

        if (value <= 0) {
            value = getIntParameter(request, name2);
        }

        return value;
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

    private double getDoubleParameter(HttpServletRequest request, String name) {

        try {
            String value = request.getParameter(name);

            if (value == null || value.trim().isEmpty()) {
                return 0;
            }

            return Double.parseDouble(value.trim());

        } catch (Exception e) {
            return 0;
        }
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String generateProductCode() {
        return "PRD" + System.currentTimeMillis();
    }

    private List<String> uploadProductImages(HttpServletRequest request)
            throws IOException, ServletException {

        List<String> imagePaths = new ArrayList<String>();

        Collection<Part> parts = request.getParts();

        if (parts == null || parts.isEmpty()) {
            return imagePaths;
        }

        for (Part part : parts) {

            if (part == null) {
                continue;
            }

            String partName = part.getName();

            if (!"productImages".equals(partName) && !"productImage".equals(partName)) {
                continue;
            }

            if (part.getSize() <= 0) {
                continue;
            }

            String savedPath = saveProductImagePart(part);

            if (!isEmpty(savedPath)) {
                imagePaths.add(savedPath);
            }
        }

        return imagePaths;
    }

    private String saveProductImagePart(Part filePart)
            throws IOException {

        if (filePart == null || filePart.getSize() <= 0) {
            return "";
        }

        String fileName = getFileName(filePart);

        if (isEmpty(fileName)) {
            return "";
        }

        fileName = new File(fileName).getName();

        String lowerFileName = fileName.toLowerCase();

        if (!lowerFileName.endsWith(".jpg")
                && !lowerFileName.endsWith(".jpeg")
                && !lowerFileName.endsWith(".png")
                && !lowerFileName.endsWith(".webp")) {
            return "";
        }

        String extension = "";

        int dotIndex = fileName.lastIndexOf(".");

        if (dotIndex >= 0) {
            extension = fileName.substring(dotIndex).toLowerCase();
        }

        String newFileName = "product_" + System.currentTimeMillis()
                + "_" + Math.round(Math.random() * 100000)
                + extension;

        String realPath = getServletContext().getRealPath("/");

        if (realPath == null || realPath.trim().isEmpty()) {
            return "";
        }

        String uploadFolder = PRODUCT_UPLOAD_FOLDER.replace("/", File.separator);

        File uploadDir = new File(realPath, uploadFolder);

        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        File savedFile = new File(uploadDir, newFileName);

        InputStream input = null;
        OutputStream output = null;

        try {
            input = filePart.getInputStream();
            output = new FileOutputStream(savedFile);

            byte[] buffer = new byte[8192];
            int bytesRead;

            while ((bytesRead = input.read(buffer)) != -1) {
                output.write(buffer, 0, bytesRead);
            }

        } finally {
            if (output != null) {
                try {
                    output.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }

            if (input != null) {
                try {
                    input.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }

        return PRODUCT_UPLOAD_FOLDER + "/" + newFileName;
    }

    private String getFileName(Part part) {

        String contentDisposition = part.getHeader("content-disposition");

        if (contentDisposition == null) {
            return "";
        }

        String[] tokens = contentDisposition.split(";");

        for (int i = 0; i < tokens.length; i++) {
            String token = tokens[i].trim();

            if (token.startsWith("filename")) {
                String fileName = token.substring(token.indexOf("=") + 1).trim();
                fileName = fileName.replace("\"", "");

                int slashIndex = fileName.lastIndexOf("/");
                int backSlashIndex = fileName.lastIndexOf("\\");

                int index = Math.max(slashIndex, backSlashIndex);

                if (index >= 0) {
                    fileName = fileName.substring(index + 1);
                }

                return fileName;
            }
        }

        return "";
    }

    private void closeResultSet(ResultSet rs) {

        try {
            if (rs != null) {
                rs.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private void closeStatement(PreparedStatement ps) {

        try {
            if (ps != null) {
                ps.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private void closeConnection(Connection con) {

        try {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}