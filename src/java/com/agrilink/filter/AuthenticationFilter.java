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
public class AuthenticationFilter implements Filter {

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

        HttpSession session = request.getSession(false);

        boolean loggedIn = session != null
                && session.getAttribute("loggedUser") != null
                && session.getAttribute("role") != null;

        if (isStaticResource(path) || isPublicPage(path)) {
            chain.doFilter(request, response);
            return;
        }

        if (isProtectedPage(path)) {

            if (!loggedIn) {
                response.sendRedirect(contextPath + "/login");
                return;
            }

            chain.doFilter(request, response);
            return;
        }

        chain.doFilter(request, response);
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

    private boolean isProtectedPage(String path) {

        if (path == null) {
            return false;
        }

        return path.startsWith("/admin")
                || path.startsWith("/farmer")
                || path.startsWith("/buyer")
                || path.startsWith("/delivery")
                || path.startsWith("/officer")
                || path.startsWith("/product")
                || path.startsWith("/category")
                || path.startsWith("/marketplace")
                || path.startsWith("/cart");
    }

    @Override
    public void destroy() {
    }
}