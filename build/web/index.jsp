<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("loggedUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    String role = (String) session.getAttribute("role");

    if ("ADMIN".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp");

    } else if ("FARMER".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/farmer/dashboard.jsp");

    } else if ("BUYER".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/buyer/dashboard.jsp");

    } else if ("DELIVERY_OFFICER".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/delivery/dashboard.jsp");

    } else if ("AGRI_OFFICER".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/officer/dashboard.jsp");

    } else {
        session.invalidate();
        response.sendRedirect(request.getContextPath() + "/login");
    }
%>