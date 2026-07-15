package com.agrilink.controller;

import com.agrilink.util.DBConnection;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "CategoryServlet", urlPatterns = {"/category", "/CategoryServlet"})
public class CategoryServlet extends HttpServlet {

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
                listCategories(request, response);
                break;

            case "active":
                listActiveCategories(request, response);
                break;

            case "inactive":
                listInactiveCategories(request, response);
                break;

            case "add":
                showAddForm(request, response);
                break;

            case "edit":
                showEditForm(request, response);
                break;

            case "view":
                viewCategory(request, response);
                break;

            case "delete":
                deactivateCategory(request, response);
                break;

            case "activate":
                activateCategory(request, response);
                break;

            case "deactivate":
                deactivateCategory(request, response);
                break;

            default:
                listCategories(request, response);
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
            action = "insert";
        }

        switch (action) {

            case "insert":
            case "add":
                insertCategory(request, response);
                break;

            case "update":
                updateCategory(request, response);
                break;

            case "delete":
                deactivateCategory(request, response);
                break;

            case "activate":
                activateCategory(request, response);
                break;

            case "deactivate":
                deactivateCategory(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath()
                        + "/category?action=list");
                break;
        }
    }

    private void listCategories(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");

        List<Map<String, Object>> categoryList;

        if (keyword != null && !keyword.trim().isEmpty()) {

            String sql = "SELECT category_id AS categoryId, "
                    + "category_name AS categoryName, "
                    + "description, status, created_at AS createdAt "
                    + "FROM categories "
                    + "WHERE category_name LIKE ? "
                    + "OR description LIKE ? "
                    + "ORDER BY category_id DESC";

            String searchValue = "%" + keyword.trim() + "%";
            categoryList = getList(sql, searchValue, searchValue);

            request.setAttribute("keyword", keyword.trim());

        } else {

            String sql = "SELECT category_id AS categoryId, "
                    + "category_name AS categoryName, "
                    + "description, status, created_at AS createdAt "
                    + "FROM categories "
                    + "ORDER BY category_id DESC";

            categoryList = getList(sql);
        }

        request.setAttribute("categoryList", categoryList);
        request.getRequestDispatcher("/category/list.jsp").forward(request, response);
    }

    private void listActiveCategories(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        String sql = "SELECT category_id AS categoryId, "
                + "category_name AS categoryName, "
                + "description, status, created_at AS createdAt "
                + "FROM categories "
                + "WHERE status = 'ACTIVE' "
                + "ORDER BY category_name ASC";

        request.setAttribute("categoryList", getList(sql));
        request.setAttribute("filterStatus", "ACTIVE");

        request.getRequestDispatcher("/category/list.jsp").forward(request, response);
    }

    private void listInactiveCategories(HttpServletRequest request,
                                        HttpServletResponse response)
            throws ServletException, IOException {

        String sql = "SELECT category_id AS categoryId, "
                + "category_name AS categoryName, "
                + "description, status, created_at AS createdAt "
                + "FROM categories "
                + "WHERE status = 'INACTIVE' "
                + "ORDER BY category_name ASC";

        request.setAttribute("categoryList", getList(sql));
        request.setAttribute("filterStatus", "INACTIVE");

        request.getRequestDispatcher("/category/list.jsp").forward(request, response);
    }

    private void showAddForm(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        request.getRequestDispatcher("/category/add.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        int categoryId = getIntParameter(request, "categoryId");

        if (categoryId <= 0) {
            categoryId = getIntParameter(request, "id");
        }

        if (categoryId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=invalid_category");
            return;
        }

        Map<String, Object> category = getCategoryById(categoryId);

        if (category.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=category_not_found");
            return;
        }

        request.setAttribute("category", category);
        request.getRequestDispatcher("/category/edit.jsp").forward(request, response);
    }

    private void viewCategory(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        int categoryId = getIntParameter(request, "categoryId");

        if (categoryId <= 0) {
            categoryId = getIntParameter(request, "id");
        }

        if (categoryId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=invalid_category");
            return;
        }

        Map<String, Object> category = getCategoryById(categoryId);

        if (category.isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=category_not_found");
            return;
        }

        String productSql = "SELECT product_id AS productId, "
                + "product_name AS productName, "
                + "unit_type AS unitType, price, quantity, status "
                + "FROM products "
                + "WHERE category_id = ? "
                + "ORDER BY product_name ASC";

        request.setAttribute("category", category);
        request.setAttribute("productList", getList(productSql, categoryId));

        request.getRequestDispatcher("/category/view.jsp").forward(request, response);
    }

    private void insertCategory(HttpServletRequest request,
                                HttpServletResponse response)
            throws IOException, ServletException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        String categoryName = request.getParameter("categoryName");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        if (isEmpty(categoryName)) {
            request.setAttribute("errorMessage", "Category name is required.");
            keepFormData(request);
            request.getRequestDispatcher("/category/add.jsp").forward(request, response);
            return;
        }

        categoryName = categoryName.trim();

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        status = status.trim().toUpperCase();

        if (!status.equals("ACTIVE") && !status.equals("INACTIVE")) {
            status = "ACTIVE";
        }

        if (isCategoryNameExists(categoryName, 0)) {
            request.setAttribute("errorMessage", "This category name already exists.");
            keepFormData(request);
            request.getRequestDispatcher("/category/add.jsp").forward(request, response);
            return;
        }

        String sql = "INSERT INTO categories "
                + "(category_name, description, status) "
                + "VALUES (?, ?, ?)";

        boolean success = executeUpdate(
                sql,
                categoryName,
                trimOrNull(description),
                status
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&success=added");
        } else {
            request.setAttribute("errorMessage", "Category save failed.");
            keepFormData(request);
            request.getRequestDispatcher("/category/add.jsp").forward(request, response);
        }
    }

    private void updateCategory(HttpServletRequest request,
                                HttpServletResponse response)
            throws IOException, ServletException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        int categoryId = getIntParameter(request, "categoryId");

        if (categoryId <= 0) {
            categoryId = getIntParameter(request, "id");
        }

        String categoryName = request.getParameter("categoryName");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        if (categoryId <= 0 || isEmpty(categoryName)) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=invalid_category");
            return;
        }

        categoryName = categoryName.trim();

        if (isEmpty(status)) {
            status = "ACTIVE";
        }

        status = status.trim().toUpperCase();

        if (!status.equals("ACTIVE") && !status.equals("INACTIVE")) {
            status = "ACTIVE";
        }

        if (isCategoryNameExists(categoryName, categoryId)) {
            Map<String, Object> category = getCategoryById(categoryId);

            request.setAttribute("category", category);
            request.setAttribute("errorMessage", "This category name already exists.");

            request.getRequestDispatcher("/category/edit.jsp").forward(request, response);
            return;
        }

        String sql = "UPDATE categories "
                + "SET category_name = ?, description = ?, status = ? "
                + "WHERE category_id = ?";

        boolean success = executeUpdate(
                sql,
                categoryName,
                trimOrNull(description),
                status,
                categoryId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&success=updated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=edit&categoryId=" + categoryId
                    + "&error=update_failed");
        }
    }

    private void activateCategory(HttpServletRequest request,
                                  HttpServletResponse response)
            throws IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        int categoryId = getIntParameter(request, "categoryId");

        if (categoryId <= 0) {
            categoryId = getIntParameter(request, "id");
        }

        if (categoryId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=invalid_category");
            return;
        }

        boolean success = executeUpdate(
                "UPDATE categories SET status = 'ACTIVE' WHERE category_id = ?",
                categoryId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&success=activated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=activate_failed");
        }
    }

    private void deactivateCategory(HttpServletRequest request,
                                    HttpServletResponse response)
            throws IOException {

        if (!isAdminOrOfficer(request, response)) {
            return;
        }

        int categoryId = getIntParameter(request, "categoryId");

        if (categoryId <= 0) {
            categoryId = getIntParameter(request, "id");
        }

        if (categoryId <= 0) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=invalid_category");
            return;
        }

        boolean success = executeUpdate(
                "UPDATE categories SET status = 'INACTIVE' WHERE category_id = ?",
                categoryId
        );

        if (success) {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&success=deactivated");
        } else {
            response.sendRedirect(request.getContextPath()
                    + "/category?action=list&error=deactivate_failed");
        }
    }

    private Map<String, Object> getCategoryById(int categoryId) {

        String sql = "SELECT category_id AS categoryId, "
                + "category_name AS categoryName, "
                + "description, status, created_at AS createdAt "
                + "FROM categories "
                + "WHERE category_id = ? "
                + "LIMIT 1";

        List<Map<String, Object>> list = getList(sql, categoryId);

        if (list.isEmpty()) {
            return new HashMap<>();
        }

        return list.get(0);
    }

    private boolean isCategoryNameExists(String categoryName, int excludeCategoryId) {

        String sql;

        if (excludeCategoryId > 0) {
            sql = "SELECT category_id FROM categories "
                    + "WHERE category_name = ? "
                    + "AND category_id <> ? "
                    + "LIMIT 1";

            return exists(sql, categoryName, excludeCategoryId);

        } else {
            sql = "SELECT category_id FROM categories "
                    + "WHERE category_name = ? "
                    + "LIMIT 1";

            return exists(sql, categoryName);
        }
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
                        String columnName = metaData.getColumnLabel(i);
                        row.put(columnName, rs.getObject(i));
                    }

                    list.add(row);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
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
                ps.setNull(i + 1, java.sql.Types.NULL);

            } else if (value instanceof Integer) {
                ps.setInt(i + 1, (Integer) value);

            } else if (value instanceof Double) {
                ps.setDouble(i + 1, (Double) value);

            } else {
                ps.setString(i + 1, String.valueOf(value));
            }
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

        return true;
    }

    private boolean isAdminOrOfficer(HttpServletRequest request,
                                     HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        String role = (String) session.getAttribute("role");

        if (role == null) {
            response.sendRedirect(request.getContextPath() + "/logout");
            return false;
        }

        role = role.trim().toUpperCase();

        if (!role.equals("ADMIN") && !role.equals("AGRI_OFFICER")) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return false;
        }

        return true;
    }

    private void keepFormData(HttpServletRequest request) {

        request.setAttribute("categoryName", request.getParameter("categoryName"));
        request.setAttribute("description", request.getParameter("description"));
        request.setAttribute("status", request.getParameter("status"));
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