package model.bean;

import java.time.LocalDate;
import util.FormatUtil;

// 1 dot dong tien phong (khong luu CSDL, RegistrationBO tinh ra tu ngay nhan phong + gia phong)
public class PaymentPeriod {
    private int number;          // dot thu may: 1, 2, 3...
    private LocalDate start;     // ngay bat dau dot
    private LocalDate end;       // ngay ket thuc dot = han dong tien dot sau
    private int months;          // so thang cua dot (dot cuoi co the ngan hon)
    private long fee;            // so tien = gia phong x so thang
    private boolean last;        // true = dot cuoi, khong con dot sau

    public PaymentPeriod(int number, LocalDate start, LocalDate end, int months, long fee, boolean last) {
        this.number = number;
        this.start = start;
        this.end = end;
        this.months = months;
        this.fee = fee;
        this.last = last;
    }

    public int getNumber() { return number; }
    public LocalDate getStart() { return start; }
    public LocalDate getEnd() { return end; }
    public int getMonths() { return months; }
    public long getFee() { return fee; }
    public boolean isLast() { return last; }

    // "Đợt 2 (4 tháng: 01/01/2027 - 01/05/2027)"
    public String getLabel() {
        return "Đợt " + number + " (" + months + " tháng: " + FormatUtil.date(start) + " - " + FormatUtil.date(end) + ")";
    }

    public String getFeeText() { return FormatUtil.money(fee); }

    // han dong tien dot sau = 23:59 ngay cuoi cua dot nay
    // 2 dang: de hien thi, va dang ISO cho JavaScript dem nguoc (new Date("2027-04-30T23:59:59"))
    public LocalDate getDeadline() { return end.minusDays(1); }
    public String getDeadlineText() { return FormatUtil.date(getDeadline()) + " - 23:59"; }
    public String getDeadlineIso() { return getDeadline() + "T23:59:59"; }
}
