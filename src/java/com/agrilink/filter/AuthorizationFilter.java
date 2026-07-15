package com.agrilink.filter;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;

import javax.servlet.annotation.WebFilter;

import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebFilter("/*")
public class AuthorizationFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest servletRequest,
                         ServletResponse servletResponse,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) servletRequest;
        HttpServletResponse response = (HttpServletResponse) servletResponse;

        String contextPath = request.getContextPath();
        String uri = request.getRequestURI();
        String path = uri.substring(contextPath.length());

        if (isStaticResource(path) || isPublicPage(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(contextPath + "/login");
            return;
        }

        String role = "";

        Object roleObject = session.getAttribute("role");

        if (roleObject != null) {
            role = roleObject.toString();
        }

        if (isAdminPath(path)) {

            if (!"ADMIN".equals(role)) {
                redirectToDashboard(response, contextPath, role);
                return;
            }

            chain.doFilter(request, response);
            return;
        }

        if (isFarmerPath(path)) {

            if (!"FARMER".equals(role) && !"ADMIN".equals(role)) {
                redirectToDashboard(response, contextPath, role);
                return;
            }

            chain.doFilter(request, response);
            return;
        }

        if (isBuyerPath(path)) {

            if (!"BUYER".equals(role)) {
                redirectToDashboard(response, contextPath, role);
                return;
            }

            chain.doFilter(request, response);
            return;
        }

        if (isDeliveryPath(path)) {

            if (!"DELIVERY_OFFICER".equals(role) && !"ADMIN".equals(role)) {
                redirectToDashboard(response, contextPath, role);
                return;
            }

            chain.doFilter(request, response);
            return;
        }

        if (isOfficerPath(path)) {

            if (!"AGRI_OFFICER".equals(role) && !"ADMIN".equals(role)) {
                redirectToDashboard(response, contextPath, role);
                return;
            }

            chain.doFilter(request, response);
            return;
        }

        chain.doFilter(request, response);
    }

    private boolean isAdminPath(String path) {

        return path.startsWith("/admin")
                || path.startsWith("/category");
    }

    private boolean isFarmerPath(String path) {

        return path.startsWith("/farmer")
                || path.startsWith("/product");
    }

    private boolean isBuyerPath(String path) {

        return path.startsWith("/buyer")
                || path.startsWith("/marketplace")
                || path.startsWith("/cart");
    }

    private boolean isDeliveryPath(String path) {

        return path.startsWith("/delivery");
    }

    private boolean isOfficerPath(String path) {

        return path.startsWith("/officer");
    }

    private boolean isPublicPage(String path) {

        if (path == null) {
            return false;
        }

        return path.equals("/")
                || path.equals("/index.jsp")
                || path.equals("/login")
                || path.equals("/login.jsp")
                || path.equals("/register")
                || path.equals("/register.jsp")
                || path.equals("/logout");
    }

    private boolean isStaticResource(String path) {

        if (path == null) {
            return false;
        }

        return path.startsWith("/assets/")
                || path.startsWith("/css/")
                || path.startsWith("/js/")
                || path.startsWith("/images/")
                || path.startsWith("/uploads/")
                || path.equals("/favicon.ico");
    }

    private void redirectToDashboard(HttpServletResponse response,
                                     String contextPath,
                                     String role)
            throws IOException {

        if ("ADMIN".equals(role)) {
            response.sendRedirect(contextPath + "/admin?action=dashboard");

        } else if ("FARMER".equals(role)) {
            response.sendRedirect(contextPath + "/farmer?action=dashboard");

        } else if ("BUYER".equals(role)) {
            response.sendRedirect(contextPath + "/buyer?action=dashboard");

        } else if ("DELIVERY_OFFICER".equals(role)) {
            response.sendRedirect(contextPath + "/delivery/dashboard.jsp");

        } else if ("AGRI_OFFICER".equals(role)) {
            response.sendRedirect(contextPath + "/officer/dashboard.jsp");

        } else {
            response.sendRedirect(contextPath + "/login");
        }
    }

    @Override
    public void destroy() {
    }
}