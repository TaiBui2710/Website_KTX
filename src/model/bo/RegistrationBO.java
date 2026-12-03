package model.bo;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import model.bean.PaymentPeriod;
import model.bean.Registration;
import model.bean.User;
import model.dao.RegistrationDAO;
import model.dao.RequestDAO;
import model.dao.RoomDAO;

public class RegistrationBO {
    // con it hon so ngay nay truoc ngay nhan phong thi khong tu huy duoc, phai gui yeu cau 'cancel'
    public static final int CANCEL_DEADLINE_DAYS = 3;

    RegistrationDAO registrationDAO = new RegistrationDAO();
    RoomDAO roomDAO = new RoomDAO();
    RequestDAO requestDAO = new RequestDAO();

    public Registration getActiveRegistration(int userId) { return registrationDAO.getActiveRegistration(userId); }
    public ArrayList<Registration> getRegistrationsByUser(int userId) { return registrationDAO.getRegistrationsByUser(userId); }
    public ArrayList<Registration> getRegistrationList(String status) { return registrationDAO.getRegistrationList(status); }
    public Registration getRegistrationById(int id) { return registrationDAO.getRegistrationById(id); }
    public int countByStatus(String status) { return registrationDAO.countByStatus(status); }

    // JSP goi ham nay de biet hien nut "Huy don" (true) hay "Gui yeu cau huy" (false)
    public boolean canCancelDirectly(Registration reg) {
        if (reg == null) return false;
        if ("pending".equals(reg.getStatus())) return true;
        if ("approved".equals(reg.getStatus()) && reg.getCheckInDate() != null) {
            long days = ChronoUnit.DAYS.between(LocalDate.now(), reg.getCheckInDate());
            return days >= CANCEL_DEADLINE_DAYS;
        }
        return false;
    }

    // ===================== SINH VIEN =====================

    // R1: dang ky phong. null = thanh cong
    public String registerRoom(User user, int roomId, String note) {
        if (note == null) note = "";
        note = note.trim();
        if (user.isAdmin()) return "Tài khoản admin không đăng ký phòng!";
        if (user.getGender() == null) return "Vui lòng cập nhật giới tính trong hồ sơ trước khi đăng ký phòng!";
        if (note.length() > 255) return "Ghi chú tối đa 255 ký tự!";
        return registrationDAO.registerRoomTx(user.getId(), roomId, note.isEmpty() ? null : note);
    }

    // R2: sinh vien tu huy don
    public String cancelByUser(User user, int registrationId) {
        return registrationDAO.cancelByUserTx(user.getId(), registrationId, CANCEL_DEADLINE_DAYS);
    }

    // ===================== ADMIN =====================

    // R3: duyet don
    public String approve(int registrationId, LocalDate checkIn, LocalDate checkOut, String adminNote) {
        if (adminNote == null) adminNote = "";
        adminNote = adminNote.trim();
        if (checkIn == null || checkOut == null) return "Vui lòng nhập ngày nhận và ngày trả phòng!";
        if (!checkOut.isAfter(checkIn)) return "Ngày trả phòng phải sau ngày nhận phòng!";
        if (checkOut.isBefore(LocalDate.now())) return "Ngày trả phòng đã qua!";
        if (adminNote.length() > 255) return "Ghi chú tối đa 255 ký tự!";
        return registrationDAO.approveTx(registrationId, checkIn, checkOut, adminNote.isEmpty() ? null : adminNote);
    }

    // R4: tu choi don, bat buoc co ly do
    public String reject(int registrationId, String adminNote) {
        if (adminNote == null || adminNote.trim().isEmpty()) return "Vui lòng nhập lý do từ chối!";
        if (adminNote.length() > 255) return "Lý do tối đa 255 ký tự!";
        Registration reg = registrationDAO.getRegistrationById(registrationId);
        if (reg == null) return "Không tìm thấy đơn!";
        if (!"pending".equals(reg.getStatus())) return "Đơn này đã được xử lý!";
        if (!registrationDAO.reject(registrationId, adminNote.trim())) return "Từ chối thất bại!";
        return null;
    }

    // ===== THEM: admin huy don (vd sinh vien bo o giua chung), bat buoc co ly do =====
    public String cancelByAdmin(int registrationId, String adminNote) {
        if (adminNote == null || adminNote.trim().isEmpty()) return "Vui lòng nhập lý do hủy đơn!";
        adminNote = adminNote.trim();
        if (adminNote.length() > 255) return "Lý do tối đa 255 ký tự!";
        return registrationDAO.cancelByAdminTx(registrationId, adminNote);
    }

    // ===== THEM: dot dong tien phong (giao dien co o "Dem nguoc han dong tien") =====
    // moi dot PAYMENT_PERIOD_MONTHS thang, neo theo ngay nhan phong ban dau; so tien = gia phong chot x so thang
    public static final int PAYMENT_PERIOD_MONTHS = 4;

    // dot chua ngay "today" (chua den ngay nhan phong thi la dot 1); don chua duyet -> null
    public PaymentPeriod getPaymentPeriod(Registration reg, LocalDate today) {
        if (reg == null || !"approved".equals(reg.getStatus())
                || reg.getCheckInDate() == null || reg.getCheckOutDate() == null) {
            return null;
        }
        LocalDate checkIn = reg.getCheckInDate();
        LocalDate checkOut = reg.getCheckOutDate();
        int number = 1;
        long baseMonths = 0;
        LocalDate start = checkIn;
        LocalDate scheduledEnd = checkIn.plusMonths(PAYMENT_PERIOD_MONTHS);
        while (scheduledEnd.isBefore(checkOut) && !scheduledEnd.isAfter(today)) {
            number++;
            baseMonths = (long) (number - 1) * PAYMENT_PERIOD_MONTHS;
            start = checkIn.plusMonths(baseMonths);
            scheduledEnd = checkIn.plusMonths(baseMonths + PAYMENT_PERIOD_MONTHS);
        }
        boolean last = !scheduledEnd.isBefore(checkOut);
        LocalDate end = last ? checkOut : scheduledEnd;
        int months;
        if (!last || checkOut.equals(scheduledEnd)) {
            months = PAYMENT_PERIOD_MONTHS;
        } else {
            months = PAYMENT_PERIOD_MONTHS;
            for (int m = 1; m <= PAYMENT_PERIOD_MONTHS; m++) {
                if (!checkIn.plusMonths(baseMonths + m).isBefore(end)) {
                    months = m;
                    break;
                }
            }
        }
        return new PaymentPeriod(number, start, end, months, reg.getPrice() * months, last);
    }
}
