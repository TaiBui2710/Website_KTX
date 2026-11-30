package util;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

// dinh dang ngay / tien de JSP in ra cho dep (EL in LocalDate ra kieu 2026-11-15T08:00)
public class FormatUtil {
    private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    // 2026-11-15 -> "15/11/2026", null -> ""
    public static String date(LocalDate d) {
        return d == null ? "" : d.format(DATE);
    }

    public static String dateTime(LocalDateTime d) {
        return d == null ? "" : d.format(DATE_TIME);
    }

    // 500000 -> "500.000đ"
    public static String money(long value) {
        return String.format("%,d", value).replace(',', '.') + "đ";
    }
}
