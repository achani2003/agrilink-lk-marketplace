package com.agrilink.controller;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.net.URLDecoder;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ProductImageServlet", urlPatterns = {"/product-image"})
public class ProductImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getParameter("path");
        String debug = request.getParameter("debug");
        boolean debugMode = "1".equals(debug);

        if (path == null || path.trim().isEmpty()) {
            if (debugMode) {
                response.setContentType("text/plain;charset=UTF-8");
                response.getWriter().println("ProductImageServlet is working.");
                response.getWriter().println("But image path is empty.");
                return;
            }

            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try {
            path = URLDecoder.decode(path, "UTF-8");
        } catch (Exception e) {
        }

        path = path.trim().replace("\\", "/");

        while (path.startsWith("/")) {
            path = path.substring(1);
        }

        if (path.contains("..")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        List<String> checkedPaths = new ArrayList<String>();
        File imageFile = findImageFile(path, checkedPaths);

        if (imageFile == null || !imageFile.exists() || !imageFile.isFile()) {
            if (debugMode) {
                response.setContentType("text/plain;charset=UTF-8");
                response.getWriter().println("Image not found.");
                response.getWriter().println("Requested DB path: " + path);
                response.getWriter().println();
                response.getWriter().println("Checked locations:");

                for (String checkedPath : checkedPaths) {
                    response.getWriter().println(checkedPath);
                }

                return;
            }

            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        if (debugMode) {
            response.setContentType("text/plain;charset=UTF-8");
            response.getWriter().println("Image found.");
            response.getWriter().println("Requested DB path: " + path);
            response.getWriter().println("Actual file path: " + imageFile.getAbsolutePath());
            return;
        }

        response.setContentType(getContentType(imageFile.getName()));
        response.setHeader("Cache-Control", "public, max-age=86400");

        FileInputStream input = null;
        OutputStream output = null;

        try {
            input = new FileInputStream(imageFile);
            output = response.getOutputStream();

            byte[] buffer = new byte[8192];
            int bytesRead;

            while ((bytesRead = input.read(buffer)) != -1) {
                output.write(buffer, 0, bytesRead);
            }

        } finally {
            if (input != null) {
                input.close();
            }
        }
    }

    private File findImageFile(String path, List<String> checkedPaths) {

        String realPath = getServletContext().getRealPath("/" + path);

        if (realPath != null) {
            checkedPaths.add(realPath);

            File file = new File(realPath);

            if (file.exists() && file.isFile()) {
                return file;
            }
        }

        String fileName = new File(path).getName();

        String folder1 = getServletContext().getRealPath("/assets/uploads/products");
        String folder2 = getServletContext().getRealPath("/uploads/products");
        String folder3 = System.getProperty("user.home")
                + File.separator + "AgriLinkLKUploads"
                + File.separator + "products";
        String folder4 = "C:" + File.separator
                + "AgriLinkLKUploads"
                + File.separator + "products";

        String[] possibleFolders = new String[] {
                folder1,
                folder2,
                folder3,
                folder4
        };

        for (String folder : possibleFolders) {
            if (folder == null || folder.trim().isEmpty()) {
                continue;
            }

            File file = new File(folder, fileName);
            checkedPaths.add(file.getAbsolutePath());

            if (file.exists() && file.isFile()) {
                return file;
            }
        }

        return null;
    }

    private String getContentType(String fileName) {

        if (fileName == null) {
            return "image/jpeg";
        }

        String lowerName = fileName.toLowerCase();

        if (lowerName.endsWith(".png")) {
            return "image/png";
        }

        if (lowerName.endsWith(".webp")) {
            return "image/webp";
        }

        if (lowerName.endsWith(".gif")) {
            return "image/gif";
        }

        return "image/jpeg";
    }
}