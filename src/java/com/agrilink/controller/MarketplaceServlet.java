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
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "MarketplaceServlet", urlPatterns = {
    "/marketplace",
    "/MarketplaceServlet"
})
public class MarketplaceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isBuyer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (isEmpty(action)) {
            action = "list";
        }

        switch (action) {

            case "list":
            case "search":
                listProducts(request, response);
                break;

            case "details":
            case "view":
                viewProduct(request, response);
                break;

            case "category":
                listProductsByCategory(request, response);
                break;

            case "featured":
                listFeaturedProducts(request, response);
                break;

            case "farmer":
                listProductsByFarmer(request, response);
                break;

            case "addToCart":
                addToCart(request, response);
                break;

            default:
                listProducts(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!isBuyer(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        if (isEmpty(action)) {
            action = "search";
        }

        switch (action) {

            case "search":
                listProducts(request, response);
                break;

            case "addToCart":
                addToCart(request, response);
                break;

            default:
                listProducts(request, response);
                break;
        }
    }

    private void listProducts(HttpServletRequest request,
                              HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String district = request.getParameter("district");
        String city = request.getParameter("city");
        String unitType = request.getParameter("unitType");

        int categoryId = getIntParameter(request, "categoryId");

        double minPrice = getDoubleParameter(request, "minPrice");
        double maxPrice = getDoubleParameter(request, "maxPrice");

        StringBuilder sql = new StringBuilder();
        List<Object> params = new ArrayList<Object>();

        sql.append("SELECT ");

        sql.append("p.product_id, ");
        sql.append("p.farmer_id, ");
        sql.append("p.category_id, ");
        sql.append("p.product_name, ");
        sql.append("p.description, ");
        sql.append("p.unit_type, ");
        sql.append("p.price, ");
        sql.append("p.quantity, ");
        sql.append("p.reorder_level, ");
        sql.append("p.available_from, ");
        sql.append("p.status, ");
        sql.append("p.is_featured, ");
        sql.append("p.created_at, ");

        sql.append("IFNULL(c.category_name, 'Uncategorized') AS category_name, ");

        sql.append("IFNULL(f.farm_name, '-') AS farm_name, ");
        sql.append("IFNULL(f.district, '-') AS district, ");
        sql.append("IFNULL(f.city, '-') AS city, ");
        sql.append("IFNULL(f.address_line, '-') AS farm_address, ");

        sql.append("IFNULL(u.full_name, 'Farmer') AS farmer_name, ");
        sql.append("IFNULL(u.phone, '-') AS farmer_phone, ");

        sql.append("(");
        sql.append("SELECT pi.image_path ");
        sql.append("FROM product_images pi ");
        sql.append("WHERE pi.product_id = p.product_id ");
        sql.append("ORDER BY ");
        sql.append("pi.is_main DESC, ");
        sql.append("pi.is_primary DESC, ");
        sql.append("pi.image_id ASC ");
        sql.append("LIMIT 1");
        sql.append(") AS mainImage ");

        sql.append("FROM products p ");

        sql.append("LEFT JOIN categories c ");
        sql.append("ON p.category_id = c.category_id ");

        sql.append("LEFT JOIN farmers f ");
        sql.append("ON p.farmer_id = f.farmer_id ");

        sql.append("LEFT JOIN users u ");
        sql.append("ON f.user_id = u.user_id ");

        sql.append("WHERE p.status = 'ACTIVE' ");
        sql.append("AND p.quantity > 0 ");

        if (!isEmpty(keyword)) {

            sql.append("AND (");
            sql.append("p.product_name LIKE ? ");
            sql.append("OR p.description LIKE ? ");
            sql.append("OR c.category_name LIKE ? ");
            sql.append("OR f.farm_name LIKE ? ");
            sql.append("OR u.full_name LIKE ?");
            sql.append(") ");

            String searchValue = "%" + keyword.trim() + "%";

            params.add(searchValue);
            params.add(searchValue);
            params.add(searchValue);
            params.add(searchValue);
            params.add(searchValue);

            request.setAttribute("keyword", keyword.trim());
        }

        if (categoryId > 0) {

            sql.append("AND p.category_id = ? ");

            params.add(categoryId);

            request.setAttribute(
                    "selectedCategoryId",
                    categoryId
            );
        }

        if (!isEmpty(district)) {

            sql.append("AND f.district LIKE ? ");

            params.add("%" + district.trim() + "%");

            request.setAttribute(
                    "selectedDistrict",
                    district.trim()
            );
        }

        if (!isEmpty(city)) {

            sql.append("AND f.city LIKE ? ");

            params.add("%" + city.trim() + "%");

            request.setAttribute(
                    "selectedCity",
                    city.trim()
            );
        }

        if (!isEmpty(unitType)
                && !"ALL".equalsIgnoreCase(unitType)) {

            sql.append("AND p.unit_type = ? ");

            params.add(unitType.trim());

            request.setAttribute(
                    "selectedUnitType",
                    unitType.trim()
            );
        }

        if (minPrice > 0) {

            sql.append("AND p.price >= ? ");

            params.add(minPrice);

            request.setAttribute(
                    "minPrice",
                    minPrice
            );
        }

        if (maxPrice > 0) {

            sql.append("AND p.price <= ? ");

            params.add(maxPrice);

            request.setAttribute(
                    "maxPrice",
                    maxPrice
            );
        }

        sql.append("ORDER BY ");
        sql.append("p.is_featured DESC, ");
        sql.append("p.created_at DESC");

        List<Map<String, Object>> productList =
                getList(
                        sql.toString(),
                        params.toArray()
                );

        System.out.println(
                "Marketplace products loaded: "
                + productList.size()
        );

        request.setAttribute(
                "productList",
                productList
        );

        request.setAttribute(
                "products",
                productList
        );

        request.setAttribute(
                "marketplaceProducts",
                productList
        );

        setCommonMarketplaceAttributes(request);

        request.getRequestDispatcher(
                "/buyer/marketplace.jsp"
        ).forward(request, response);
    }

    private void listProductsByCategory(HttpServletRequest request,
                                        HttpServletResponse response)
            throws ServletException, IOException {

        int categoryId = getIntParameter(
                request,
                "categoryId"
        );

        if (categoryId <= 0) {
            categoryId = getIntParameter(
                    request,
                    "id"
            );
        }

        if (categoryId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/marketplace?action=list"
                    + "&error=invalid_category"
            );

            return;
        }

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.farmer_id, "
                + "p.category_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.available_from, "
                + "p.status, "
                + "p.is_featured, "
                + "p.created_at, "

                + "IFNULL(c.category_name, 'Uncategorized') AS category_name, "

                + "IFNULL(f.farm_name, '-') AS farm_name, "
                + "IFNULL(f.district, '-') AS district, "
                + "IFNULL(f.city, '-') AS city, "

                + "IFNULL(u.full_name, 'Farmer') AS farmer_name, "
                + "IFNULL(u.phone, '-') AS farmer_phone, "

                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS mainImage "

                + "FROM products p "

                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "

                + "LEFT JOIN farmers f "
                + "ON p.farmer_id = f.farmer_id "

                + "LEFT JOIN users u "
                + "ON f.user_id = u.user_id "

                + "WHERE p.category_id = ? "

                + "AND p.status = 'ACTIVE' "
                + "AND p.quantity > 0 "

                + "ORDER BY "
                + "p.is_featured DESC, "
                + "p.created_at DESC";

        List<Map<String, Object>> productList =
                getList(sql, categoryId);

        request.setAttribute(
                "selectedCategoryId",
                categoryId
        );

        request.setAttribute(
                "productList",
                productList
        );

        request.setAttribute(
                "products",
                productList
        );

        request.setAttribute(
                "marketplaceProducts",
                productList
        );

        setCommonMarketplaceAttributes(request);

        request.getRequestDispatcher(
                "/buyer/marketplace.jsp"
        ).forward(request, response);
    }

    private void listFeaturedProducts(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.farmer_id, "
                + "p.category_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.available_from, "
                + "p.status, "
                + "p.is_featured, "
                + "p.created_at, "

                + "IFNULL(c.category_name, 'Uncategorized') AS category_name, "

                + "IFNULL(f.farm_name, '-') AS farm_name, "
                + "IFNULL(f.district, '-') AS district, "
                + "IFNULL(f.city, '-') AS city, "

                + "IFNULL(u.full_name, 'Farmer') AS farmer_name, "
                + "IFNULL(u.phone, '-') AS farmer_phone, "

                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS mainImage "

                + "FROM products p "

                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "

                + "LEFT JOIN farmers f "
                + "ON p.farmer_id = f.farmer_id "

                + "LEFT JOIN users u "
                + "ON f.user_id = u.user_id "

                + "WHERE p.status = 'ACTIVE' "
                + "AND p.quantity > 0 "
                + "AND p.is_featured = 1 "

                + "ORDER BY p.created_at DESC";

        List<Map<String, Object>> productList =
                getList(sql);

        request.setAttribute(
                "productList",
                productList
        );

        request.setAttribute(
                "products",
                productList
        );

        request.setAttribute(
                "marketplaceProducts",
                productList
        );

        request.setAttribute(
                "featuredOnly",
                true
        );

        setCommonMarketplaceAttributes(request);

        request.getRequestDispatcher(
                "/buyer/marketplace.jsp"
        ).forward(request, response);
    }

    private void listProductsByFarmer(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        int farmerId = getIntParameter(
                request,
                "farmerId"
        );

        if (farmerId <= 0) {

            farmerId = getIntParameter(
                    request,
                    "id"
            );
        }

        if (farmerId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/marketplace?action=list"
                    + "&error=invalid_farmer"
            );

            return;
        }

        String farmerSql =
                "SELECT "
                + "f.farmer_id, "
                + "f.farm_name, "
                + "f.district, "
                + "f.city, "
                + "f.address_line, "
                + "f.farm_description, "
                + "f.verification_status, "
                + "u.full_name AS farmer_name, "
                + "u.email, "
                + "u.phone "

                + "FROM farmers f "

                + "LEFT JOIN users u "
                + "ON f.user_id = u.user_id "

                + "WHERE f.farmer_id = ? "

                + "LIMIT 1";

        Map<String, Object> farmer =
                getSingleRow(
                        farmerSql,
                        farmerId
                );

        if (farmer.isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/marketplace?action=list"
                    + "&error=farmer_not_found"
            );

            return;
        }

        String productSql =
                "SELECT "
                + "p.product_id, "
                + "p.farmer_id, "
                + "p.category_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.available_from, "
                + "p.status, "
                + "p.is_featured, "
                + "p.created_at, "

                + "IFNULL(c.category_name, 'Uncategorized') AS category_name, "

                + "IFNULL(f.farm_name, '-') AS farm_name, "
                + "IFNULL(f.district, '-') AS district, "
                + "IFNULL(f.city, '-') AS city, "

                + "IFNULL(u.full_name, 'Farmer') AS farmer_name, "
                + "IFNULL(u.phone, '-') AS farmer_phone, "

                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS mainImage "

                + "FROM products p "

                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "

                + "LEFT JOIN farmers f "
                + "ON p.farmer_id = f.farmer_id "

                + "LEFT JOIN users u "
                + "ON f.user_id = u.user_id "

                + "WHERE p.farmer_id = ? "

                + "AND p.status = 'ACTIVE' "
                + "AND p.quantity > 0 "

                + "ORDER BY "
                + "p.is_featured DESC, "
                + "p.created_at DESC";

        List<Map<String, Object>> productList =
                getList(
                        productSql,
                        farmerId
                );

        request.setAttribute(
                "farmer",
                farmer
        );

        request.setAttribute(
                "selectedFarmerId",
                farmerId
        );

        request.setAttribute(
                "productList",
                productList
        );

        request.setAttribute(
                "products",
                productList
        );

        request.setAttribute(
                "marketplaceProducts",
                productList
        );

        setCommonMarketplaceAttributes(request);

        request.getRequestDispatcher(
                "/buyer/marketplace.jsp"
        ).forward(request, response);
    }

    private void viewProduct(HttpServletRequest request,
                             HttpServletResponse response)
            throws ServletException, IOException {

        int productId = getIntParameter(
                request,
                "productId"
        );

        if (productId <= 0) {

            productId = getIntParameter(
                    request,
                    "id"
            );
        }

        if (productId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/marketplace?action=list"
                    + "&error=invalid_product"
            );

            return;
        }

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.farmer_id, "
                + "p.category_id, "
                + "p.product_name, "
                + "p.description, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "
                + "p.reorder_level, "
                + "p.available_from, "
                + "p.status, "
                + "p.is_featured, "
                + "p.created_at, "
                + "p.updated_at, "

                + "IFNULL(c.category_name, 'Uncategorized') AS category_name, "

                + "IFNULL(f.farm_name, '-') AS farm_name, "
                + "IFNULL(f.farm_description, '-') AS farm_description, "
                + "IFNULL(f.district, '-') AS district, "
                + "IFNULL(f.city, '-') AS city, "
                + "IFNULL(f.address_line, '-') AS farm_address, "

                + "IFNULL(u.full_name, 'Farmer') AS farmer_name, "
                + "IFNULL(u.phone, '-') AS farmer_phone, "

                + "(SELECT IFNULL(AVG(r.rating), 0) "
                + " FROM reviews r "
                + " WHERE r.product_id = p.product_id "
                + " AND r.status = 'VISIBLE') AS averageRating, "

                + "(SELECT COUNT(*) "
                + " FROM reviews r "
                + " WHERE r.product_id = p.product_id "
                + " AND r.status = 'VISIBLE') AS reviewCount "

                + "FROM products p "

                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "

                + "LEFT JOIN farmers f "
                + "ON p.farmer_id = f.farmer_id "

                + "LEFT JOIN users u "
                + "ON f.user_id = u.user_id "

                + "WHERE p.product_id = ? "

                + "AND p.status = 'ACTIVE' "

                + "LIMIT 1";

        Map<String, Object> product =
                getSingleRow(
                        sql,
                        productId
                );

        if (product.isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/marketplace?action=list"
                    + "&error=product_not_found"
            );

            return;
        }

        String imageSql =
                "SELECT "
                + "image_id, "
                + "product_id, "
                + "image_path, "
                + "is_main, "
                + "is_primary, "
                + "uploaded_at "

                + "FROM product_images "

                + "WHERE product_id = ? "

                + "ORDER BY "
                + "is_main DESC, "
                + "is_primary DESC, "
                + "image_id ASC";

        String reviewSql =
                "SELECT "
                + "r.review_id, "
                + "r.order_id, "
                + "r.buyer_id, "
                + "r.farmer_id, "
                + "r.product_id, "
                + "r.rating, "
                + "r.review_text, "
                + "r.created_at, "
                + "u.full_name AS buyer_name "

                + "FROM reviews r "

                + "LEFT JOIN buyers b "
                + "ON r.buyer_id = b.buyer_id "

                + "LEFT JOIN users u "
                + "ON b.user_id = u.user_id "

                + "WHERE r.product_id = ? "

                + "AND r.status = 'VISIBLE' "

                + "ORDER BY r.created_at DESC";

        int categoryId =
                getMapInt(
                        product,
                        "category_id"
                );

        String relatedSql =
                "SELECT "
                + "p.product_id, "
                + "p.product_name, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "

                + "IFNULL(c.category_name, 'Uncategorized') AS category_name, "

                + "IFNULL(f.farm_name, '-') AS farm_name, "

                + "IFNULL(u.full_name, 'Farmer') AS farmer_name, "

                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS mainImage "

                + "FROM products p "

                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "

                + "LEFT JOIN farmers f "
                + "ON p.farmer_id = f.farmer_id "

                + "LEFT JOIN users u "
                + "ON f.user_id = u.user_id "

                + "WHERE p.category_id = ? "

                + "AND p.product_id <> ? "

                + "AND p.status = 'ACTIVE' "
                + "AND p.quantity > 0 "

                + "ORDER BY p.created_at DESC "

                + "LIMIT 4";

        List<Map<String, Object>> imageList =
                getList(
                        imageSql,
                        productId
                );

        List<Map<String, Object>> reviewList =
                getList(
                        reviewSql,
                        productId
                );

        List<Map<String, Object>> relatedProducts =
                getList(
                        relatedSql,
                        categoryId,
                        productId
                );

        request.setAttribute(
                "product",
                product
        );

        request.setAttribute(
                "imageList",
                imageList
        );

        request.setAttribute(
                "reviewList",
                reviewList
        );

        request.setAttribute(
                "relatedProducts",
                relatedProducts
        );

        setCommonMarketplaceAttributes(request);

        request.getRequestDispatcher(
                "/buyer/product-details.jsp"
        ).forward(request, response);
    }

    private void addToCart(HttpServletRequest request,
                           HttpServletResponse response)
            throws IOException {

        int productId = getIntParameter(
                request,
                "productId"
        );

        if (productId <= 0) {

            productId = getIntParameter(
                    request,
                    "id"
            );
        }

        double quantity =
                getDoubleParameter(
                        request,
                        "quantity"
                );

        if (productId <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/marketplace?action=list"
                    + "&error=invalid_product"
            );

            return;
        }

        if (quantity <= 0) {
            quantity = 1.00;
        }

        response.sendRedirect(
                request.getContextPath()
                + "/cart?action=add"
                + "&productId="
                + productId
                + "&quantity="
                + quantity
        );
    }

    private void setCommonMarketplaceAttributes(
            HttpServletRequest request) {

        request.setAttribute(
                "categoryList",
                getActiveCategories()
        );

        request.setAttribute(
                "categories",
                getActiveCategories()
        );

        request.setAttribute(
                "districtList",
                getDistrictList()
        );

        request.setAttribute(
                "unitTypeList",
                getUnitTypeList()
        );

        request.setAttribute(
                "featuredProductList",
                getFeaturedProductList()
        );
    }

    private List<Map<String, Object>> getActiveCategories() {

        String sql =
                "SELECT "
                + "category_id, "
                + "category_name, "
                + "description, "
                + "status "

                + "FROM categories "

                + "WHERE status = 'ACTIVE' "

                + "ORDER BY category_name ASC";

        return getList(sql);
    }

    private List<Map<String, Object>> getDistrictList() {

        String sql =
                "SELECT DISTINCT district "

                + "FROM farmers "

                + "WHERE district IS NOT NULL "

                + "AND district <> '' "

                + "ORDER BY district ASC";

        return getList(sql);
    }

    private List<String> getUnitTypeList() {

        List<String> list =
                new ArrayList<String>();

        list.add("KG");
        list.add("GRAM");
        list.add("BUNCH");
        list.add("PACKET");
        list.add("BOX");
        list.add("PIECE");

        return list;
    }

    private List<Map<String, Object>> getFeaturedProductList() {

        String sql =
                "SELECT "
                + "p.product_id, "
                + "p.product_name, "
                + "p.unit_type, "
                + "p.price, "
                + "p.quantity, "

                + "IFNULL(c.category_name, 'Uncategorized') AS category_name, "

                + "IFNULL(f.farm_name, '-') AS farm_name, "

                + "(SELECT pi.image_path "
                + " FROM product_images pi "
                + " WHERE pi.product_id = p.product_id "
                + " ORDER BY "
                + " pi.is_main DESC, "
                + " pi.is_primary DESC, "
                + " pi.image_id ASC "
                + " LIMIT 1) AS mainImage "

                + "FROM products p "

                + "LEFT JOIN categories c "
                + "ON p.category_id = c.category_id "

                + "LEFT JOIN farmers f "
                + "ON p.farmer_id = f.farmer_id "

                + "WHERE p.status = 'ACTIVE' "

                + "AND p.quantity > 0 "

                + "AND p.is_featured = 1 "

                + "ORDER BY p.created_at DESC "

                + "LIMIT 5";

        return getList(sql);
    }

    private boolean isBuyer(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        HttpSession session =
                request.getSession(false);

        if (session == null
                || session.getAttribute("loggedUser") == null) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/login"
            );

            return false;
        }

        String role = getRole(request);

        if (!"BUYER".equals(role)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/login"
            );

            return false;
        }

        return true;
    }

    private Map<String, Object> getSingleRow(
            String sql,
            Object... params) {

        List<Map<String, Object>> list =
                getList(sql, params);

        if (list.isEmpty()) {

            return new HashMap<String, Object>();
        }

        return list.get(0);
    }

    private List<Map<String, Object>> getList(
            String sql,
            Object... params) {

        List<Map<String, Object>> list =
                new ArrayList<Map<String, Object>>();

        try (
            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql)
        ) {

            setParameters(ps, params);

            try (
                ResultSet rs =
                        ps.executeQuery()
            ) {

                ResultSetMetaData metaData =
                        rs.getMetaData();

                int columnCount =
                        metaData.getColumnCount();

                while (rs.next()) {

                    Map<String, Object> row =
                            new HashMap<String, Object>();

                    for (int i = 1;
                         i <= columnCount;
                         i++) {

                        String columnName =
                                metaData.getColumnLabel(i);

                        Object value =
                                rs.getObject(i);

                        row.put(
                                columnName,
                                value
                        );

                        row.put(
                                toCamelCase(columnName),
                                value
                        );
                    }

                    applyProductImageAliases(row);

                    list.add(row);
                }
            }

        } catch (Exception e) {

            System.err.println(
                    "Marketplace database error: "
                    + e.getMessage()
            );

            System.err.println(
                    "SQL query:"
            );

            System.err.println(sql);

            e.printStackTrace();
        }

        return list;
    }

    private void applyProductImageAliases(
            Map<String, Object> row) {

        if (row == null) {
            return;
        }

        Object imageValue = null;

        if (row.get("mainImage") != null) {

            imageValue =
                    row.get("mainImage");

        } else if (row.get("main_image") != null) {

            imageValue =
                    row.get("main_image");

        } else if (row.get("primary_image_path") != null) {

            imageValue =
                    row.get("primary_image_path");

        } else if (row.get("primaryImagePath") != null) {

            imageValue =
                    row.get("primaryImagePath");

        } else if (row.get("image_path") != null) {

            imageValue =
                    row.get("image_path");

        } else if (row.get("imagePath") != null) {

            imageValue =
                    row.get("imagePath");
        }

        if (imageValue == null) {
            return;
        }

        row.put(
                "mainImage",
                imageValue
        );

        row.put(
                "main_image",
                imageValue
        );

        row.put(
                "primaryImagePath",
                imageValue
        );

        row.put(
                "primary_image_path",
                imageValue
        );

        row.put(
                "imagePath",
                imageValue
        );

        row.put(
                "image_path",
                imageValue
        );

        row.put(
                "product_image",
                imageValue
        );
    }

    private String toCamelCase(String text) {

        if (isEmpty(text)) {
            return "";
        }

        StringBuilder result =
                new StringBuilder();

        boolean upperNext = false;

        for (int i = 0;
             i < text.length();
             i++) {

            char ch =
                    text.charAt(i);

            if (ch == '_') {

                upperNext = true;

            } else if (upperNext) {

                result.append(
                        Character.toUpperCase(ch)
                );

                upperNext = false;

            } else {

                result.append(ch);
            }
        }

        return result.toString();
    }

    private void setParameters(
            PreparedStatement ps,
            Object... params)
            throws Exception {

        if (params == null) {
            return;
        }

        for (int i = 0;
             i < params.length;
             i++) {

            Object value = params[i];

            if (value == null) {

                ps.setNull(
                        i + 1,
                        Types.NULL
                );

            } else if (value instanceof Integer) {

                ps.setInt(
                        i + 1,
                        ((Integer) value).intValue()
                );

            } else if (value instanceof Long) {

                ps.setLong(
                        i + 1,
                        ((Long) value).longValue()
                );

            } else if (value instanceof Double) {

                ps.setDouble(
                        i + 1,
                        ((Double) value).doubleValue()
                );

            } else if (value instanceof Float) {

                ps.setFloat(
                        i + 1,
                        ((Float) value).floatValue()
                );

            } else {

                ps.setString(
                        i + 1,
                        String.valueOf(value)
                );
            }
        }
    }

    private String getRole(
            HttpServletRequest request) {

        HttpSession session =
                request.getSession(false);

        if (session == null) {
            return "";
        }

        Object roleObj =
                session.getAttribute("role");

        if (roleObj == null) {

            roleObj =
                    session.getAttribute("roleName");
        }

        if (roleObj == null) {
            return "";
        }

        return roleObj.toString()
                .trim()
                .toUpperCase();
    }

    private int getIntParameter(
            HttpServletRequest request,
            String name) {

        try {

            String value =
                    request.getParameter(name);

            if (isEmpty(value)) {
                return 0;
            }

            return Integer.parseInt(
                    value.trim()
            );

        } catch (Exception e) {

            return 0;
        }
    }

    private double getDoubleParameter(
            HttpServletRequest request,
            String name) {

        try {

            String value =
                    request.getParameter(name);

            if (isEmpty(value)) {
                return 0.0;
            }

            return Double.parseDouble(
                    value.trim()
            );

        } catch (Exception e) {

            return 0.0;
        }
    }

    private int getMapInt(
            Map<String, Object> map,
            String key) {

        try {

            if (map == null
                    || map.get(key) == null) {

                return 0;
            }

            Object value =
                    map.get(key);

            if (value instanceof Number) {

                return ((Number) value)
                        .intValue();
            }

            return Integer.parseInt(
                    value.toString()
            );

        } catch (Exception e) {

            return 0;
        }
    }

    private boolean isEmpty(String value) {

        return value == null
                || value.trim().isEmpty();
    }
}