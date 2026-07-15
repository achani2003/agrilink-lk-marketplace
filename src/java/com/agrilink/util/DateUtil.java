package com.agrilink.util;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;

public class DateUtil {

    private static final String DATE_PATTERN = "yyyy-MM-dd";
    private static final String DATE_TIME_PATTERN = "yyyy-MM-dd HH:mm:ss";
    private static final String DISPLAY_DATE_PATTERN = "dd MMM yyyy";
    private static final String DISPLAY_DATE_TIME_PATTERN = "dd MMM yyyy hh:mm a";

    private DateUtil() {
    }

    public static String getCurrentDate() {
        SimpleDateFormat sdf = new SimpleDateFormat(DATE_PATTERN);
        return sdf.format(new Date());
    }

    public static String getCurrentDateTime() {
        SimpleDateFormat sdf = new SimpleDateFormat(DATE_TIME_PATTERN);
        return sdf.format(new Date());
    }

    public static String formatDate(String dateText) {
        if (dateText == null || dateText.trim().isEmpty()) {
            return "";
        }

        try {
            SimpleDateFormat inputFormat = new SimpleDateFormat(DATE_PATTERN);
            SimpleDateFormat outputFormat = new SimpleDateFormat(DISPLAY_DATE_PATTERN);

            Date date = inputFormat.parse(dateText);
            return outputFormat.format(date);

        } catch (ParseException e) {
            return dateText;
        }
    }

    public static String formatDateTime(String dateTimeText) {
        if (dateTimeText == null || dateTimeText.trim().isEmpty()) {
            return "";
        }

        try {
            SimpleDateFormat inputFormat = new SimpleDateFormat(DATE_TIME_PATTERN);
            SimpleDateFormat outputFormat = new SimpleDateFormat(DISPLAY_DATE_TIME_PATTERN);

            Date date = inputFormat.parse(dateTimeText);
            return outputFormat.format(date);

        } catch (ParseException e) {
            return dateTimeText;
        }
    }

    public static java.sql.Date toSqlDate(String dateText) {
        if (dateText == null || dateText.trim().isEmpty()) {
            return null;
        }

        try {
            SimpleDateFormat sdf = new SimpleDateFormat(DATE_PATTERN);
            Date date = sdf.parse(dateText);
            return new java.sql.Date(date.getTime());

        } catch (ParseException e) {
            return null;
        }
    }

    public static String addDays(String dateText, int days) {
        if (dateText == null || dateText.trim().isEmpty()) {
            return "";
        }

        try {
            SimpleDateFormat sdf = new SimpleDateFormat(DATE_PATTERN);

            Date date = sdf.parse(dateText);

            Calendar calendar = Calendar.getInstance();
            calendar.setTime(date);
            calendar.add(Calendar.DAY_OF_MONTH, days);

            return sdf.format(calendar.getTime());

        } catch (ParseException e) {
            return dateText;
        }
    }

    public static boolean isToday(String dateText) {
        if (dateText == null || dateText.trim().isEmpty()) {
            return false;
        }

        return getCurrentDate().equals(dateText);
    }

    public static boolean isPastDate(String dateText) {
        if (dateText == null || dateText.trim().isEmpty()) {
            return false;
        }

        try {
            SimpleDateFormat sdf = new SimpleDateFormat(DATE_PATTERN);

            Date inputDate = sdf.parse(dateText);
            Date today = sdf.parse(getCurrentDate());

            return inputDate.before(today);

        } catch (ParseException e) {
            return false;
        }
    }

    public static boolean isFutureDate(String dateText) {
        if (dateText == null || dateText.trim().isEmpty()) {
            return false;
        }

        try {
            SimpleDateFormat sdf = new SimpleDateFormat(DATE_PATTERN);

            Date inputDate = sdf.parse(dateText);
            Date today = sdf.parse(getCurrentDate());

            return inputDate.after(today);

        } catch (ParseException e) {
            return false;
        }
    }
}