package com.agrilink.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.removeAttribute("loggedUser");
            session.removeAttribute("userId");
            session.removeAttribute("fullName");
            session.removeAttribute("email");
            session.removeAttribute("role");
            session.removeAttribute("roleName");

            session.removeAttribute("farmerId");
            session.removeAttribute("buyerId");
            session.removeAttribute("deliveryOfficerId");
            session.removeAttribute("officerId");

            session.invalidate();
        }

        response.sendRedirect(request.getContextPath() + "/login?success=logout");
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        doGet(request, response);
    }
}