package com.agrilink.util;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

import javax.servlet.http.Part;

public class FileUploadUtil {

    private static final long MAX_FILE_SIZE = 5 * 1024 * 1024; // 5 MB

    private FileUploadUtil() {
    }

    public static String uploadFile(Part filePart,
                                    String uploadPath,
                                    String filePrefix) throws IOException {

        if (filePart == null || filePart.getSize() == 0) {
            return "";
        }

        if (filePart.getSize() > MAX_FILE_SIZE) {
            throw new IOException("File size is too large. Maximum size is 5 MB.");
        }

        String originalFileName = getFileName(filePart);

        if (originalFileName == null || originalFileName.trim().isEmpty()) {
            return "";
        }

        if (!isAllowedFile(originalFileName)) {
            throw new IOException("Invalid file type.");
        }

        File uploadDirectory = new File(uploadPath);

        if (!uploadDirectory.exists()) {
            uploadDirectory.mkdirs();
        }

        String extension = getFileExtension(originalFileName);
        String newFileName = generateFileName(filePrefix, extension);

        String fullPath = uploadPath + File.separator + newFileName;

        filePart.write(fullPath);

        return newFileName;
    }

    public static boolean deleteFile(String uploadPath, String fileName) {

        if (uploadPath == null || fileName == null || fileName.trim().isEmpty()) {
            return false;
        }

        File file = new File(uploadPath + File.separator + fileName);

        if (file.exists()) {
            return file.delete();
        }

        return false;
    }

    public static String getFileName(Part part) {

        if (part == null) {
            return "";
        }

        String contentDisposition = part.getHeader("content-disposition");

        if (contentDisposition == null) {
            return "";
        }

        String[] items = contentDisposition.split(";");

        for (String item : items) {
            if (item.trim().startsWith("filename")) {
                return item.substring(item.indexOf("=") + 2, item.length() - 1);
            }
        }

        return "";
    }

    public static String getFileExtension(String fileName) {

        if (fileName == null || fileName.trim().isEmpty()) {
            return "";
        }

        int dotIndex = fileName.lastIndexOf(".");

        if (dotIndex == -1) {
            return "";
        }

        return fileName.substring(dotIndex + 1).toLowerCase();
    }

    public static boolean isAllowedFile(String fileName) {

        String extension = getFileExtension(fileName);

        return "jpg".equals(extension)
                || "jpeg".equals(extension)
                || "png".equals(extension)
                || "pdf".equals(extension);
    }

    public static boolean isImageFile(String fileName) {

        String extension = getFileExtension(fileName);

        return "jpg".equals(extension)
                || "jpeg".equals(extension)
                || "png".equals(extension);
    }

    public static boolean isPdfFile(String fileName) {

        String extension = getFileExtension(fileName);

        return "pdf".equals(extension);
    }

    public static String generateFileName(String filePrefix, String extension) {

        if (filePrefix == null || filePrefix.trim().isEmpty()) {
            filePrefix = "file";
        }

        if (extension == null || extension.trim().isEmpty()) {
            extension = "dat";
        }

        return filePrefix + "_" + System.currentTimeMillis()
                + "_" + UUID.randomUUID().toString().replace("-", "")
                + "." + extension;
    }
}