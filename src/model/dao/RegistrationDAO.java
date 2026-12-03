package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import model.bean.Registration;

public class RegistrationDAO {
    private static final String SELECT_REG = "select g.*, u.full_name, u.student_code, r.room_number, r.building, coalesce(g.monthly_price, r.price) as price from registrations g" + " join users u on u.id = g.user_id join rooms r on r.id = g.room_id ";
    
    private Registration mapRegistration(ResultSet rs) throws SQLException{
        Registration g = new Registration();
        g.setId(rs.getInt("id"));
        g.setUserId(rs.getInt("user_id"));
        g.setRoomId(rs.getInt("room_id"));
        g.setStatus(rs.getString("status"));
        g.setCheckInDate(DBConnect.getDate(rs, "check_in_date"));
        g.setCheckOutDate(DBConnect.getDate(rs, "check_out_date"));
        g.setNote(rs.getString("note"));
        g.setAdminNote(rs.getString("admin_note"));
        g.setCreatedAt(DBConnect.getDateTime(rs, "created_at"));
        g.setFullName(rs.getString("full_name"));
        g.setStudentCode(rs.getString("student_code"));
        g.setRoomNumber(rs.getString("room_number"));
        g.setBuilding(rs.getString("building"));
        g.setPrice(rs.getLong("price"));
        return g;
    }

    private ArrayList<Registration> query(String sql, Object... params){
        ArrayList<Registration> result = new ArrayList<Registration>();
        try(Connection conn = DBConnect.getConnection()){
            PreparedStatement pst = conn.prepareStatement(sql);
            DBConnect.setParams(pst, params);
            ResultSet rs = pst.executeQuery();
            while(rs.next()) result.add(mapRegistration(rs));
        }catch(Exception e){
            e.printStackTrace();
        }
        return result;
    }

    public Registration getActiveRegistration(int userId)
    {
        ArrayList<Registration> list = query(SELECT_REG + "where g.user_id=? and (g.status='pending'" + " or (g.status='approved' and g.check_out_date >= curdate())) order by g.id desc limit 1",userId);
        return list.isEmpty() ? null : list.get(0);
    }

    public ArrayList<Registration> getRegistrationsByUser(int userId)
    {
        return query(SELECT_REG + "where g.user_id=? order by g.created_at desc", userId);
    }

    public ArrayList<Registration> getRegistrationList(String status){
        return query(SELECT_REG + "where (?='' or g.status=?) order by g.created_at desc", status, status);
    }

    public Registration getRegistrationById(int id)
    {
        ArrayList<Registration> list = query(SELECT_REG + "where g.id=?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    public boolean insertRegistration(int userId, int roomId, String note)
    {
        return DBConnect.executeUpdate("insert into registrations (user_id, room_id, note) values(?, ?, ?)", userId, roomId, note) == 1;
    }

    public boolean approve(int id, LocalDate checkIn, LocalDate checkOut, String adminNote)
    {
        return DBConnect.executeUpdate("update registrations set status='approved', check_in_date=?," + " check_out_date=?, admin_note=? where id=? and status='pending'", checkIn, checkOut, adminNote, id) == 1;
    }

    public boolean reject(int id, String adminNote)
    {
        return DBConnect.executeUpdate("update registrations set status='rejected', admin_note=?" + " where id=? and status='pending'", adminNote, id) == 1;
    }

    public boolean cancel(int id)
    {
        return DBConnect.executeUpdate("update registrations set status='cancelled'" + " where id=? and status in ('pending', 'approved')", id) == 1;
    }

    public int countByUser(int userId)
    {
        return DBConnect.count("select count(*) from registrations where user_id=?", userId);
    }

    public int countByRoom(int roomId)
    {
        return DBConnect.count("select count(*) from registrations where room_id=?", roomId);
    }

    public int countByStatus(String status)
    {
        return DBConnect.count("select count(*) from registrations where status=?", status);
    }

    // ===== THEM: admin huy don (dang cho, hoac da duyet) kem ly do =====
    public boolean cancelByAdmin(int id, String adminNote) {
        return DBConnect.executeUpdate("update registrations set status='cancelled', admin_note=?"
            + " where id=? and status in ('pending', 'approved')", adminNote, id) == 1;
    }

    public String registerRoomTx(int userId, int roomId, String note) {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            String userRole;
            String userGender;
            try (PreparedStatement pstUser = conn.prepareStatement(
                    "select id, role, gender from users where id=? for update")) {
                DBConnect.setParams(pstUser, userId);
                try (ResultSet rs = pstUser.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy tài khoản sinh viên!";
                    }
                    userRole = rs.getString("role");
                    userGender = rs.getString("gender");
                }
            }
            if ("admin".equals(userRole)) {
                conn.rollback();
                return "Tài khoản admin không đăng ký phòng!";
            }
            if (userGender == null) {
                conn.rollback();
                return "Vui lòng cập nhật giới tính trong hồ sơ trước khi đăng ký phòng!";
            }

            String roomNumber;
            String roomGenderType;
            int capacity;
            String roomStatus;
            try (PreparedStatement pstRoom = conn.prepareStatement(
                    "select id, room_number, gender_type, capacity, status from rooms where id=? for update")) {
                DBConnect.setParams(pstRoom, roomId);
                try (ResultSet rs = pstRoom.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy phòng!";
                    }
                    roomNumber = rs.getString("room_number");
                    roomGenderType = rs.getString("gender_type");
                    capacity = rs.getInt("capacity");
                    roomStatus = rs.getString("status");
                }
            }
            if (!"open".equals(roomStatus)) {
                conn.rollback();
                return "Phòng " + roomNumber + " đang tạm đóng!";
            }
            if (!roomGenderType.equals(userGender)) {
                conn.rollback();
                return "Phòng " + roomNumber + " không dành cho giới tính của bạn!";
            }

            try (PreparedStatement pstActive = conn.prepareStatement(
                    "select count(*) from registrations where user_id=? and (status='pending' or (status='approved' and check_out_date >= curdate()))")) {
                DBConnect.setParams(pstActive, userId);
                try (ResultSet rs = pstActive.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Bạn đang có một đơn đăng ký còn hiệu lực, không thể đăng ký thêm!";
                    }
                }
            }

            try (PreparedStatement pstAlloc = conn.prepareStatement(
                    "select count(*) from registrations where room_id=? and status='approved' and check_out_date >= curdate()")) {
                DBConnect.setParams(pstAlloc, roomId);
                try (ResultSet rs = pstAlloc.executeQuery()) {
                    if (rs.next() && rs.getInt(1) >= capacity) {
                        conn.rollback();
                        return "Phòng " + roomNumber + " đã hết chỗ!";
                    }
                }
            }

            try (PreparedStatement pstIns = conn.prepareStatement(
                    "insert into registrations (user_id, room_id, note) values (?, ?, ?)")) {
                DBConnect.setParams(pstIns, userId, roomId, note);
                if (pstIns.executeUpdate() != 1) {
                    conn.rollback();
                    return "Đăng ký thất bại, vui lòng thử lại!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Đăng ký thất bại, vui lòng thử lại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }

    public String approveTx(int registrationId, LocalDate checkIn, LocalDate checkOut, String adminNote) {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            int userId;
            int roomId;
            String initialStatus;
            try (PreparedStatement pstPre = conn.prepareStatement(
                    "select user_id, room_id, status from registrations where id=?")) {
                DBConnect.setParams(pstPre, registrationId);
                try (ResultSet rs = pstPre.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy đơn!";
                    }
                    userId = rs.getInt("user_id");
                    roomId = rs.getInt("room_id");
                    initialStatus = rs.getString("status");
                }
            }
            if (!"pending".equals(initialStatus)) {
                conn.rollback();
                return "Đơn này đã được xử lý!";
            }

            // Thu tu khoa co dinh: users -> rooms -> registrations
            String userRole;
            String userGender;
            try (PreparedStatement pstUser = conn.prepareStatement(
                    "select id, role, gender from users where id=? for update")) {
                DBConnect.setParams(pstUser, userId);
                try (ResultSet rs = pstUser.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy tài khoản sinh viên!";
                    }
                    userRole = rs.getString("role");
                    userGender = rs.getString("gender");
                }
            }

            String roomNumber;
            String roomGenderType;
            int capacity;
            long roomPrice;
            String roomStatus;
            try (PreparedStatement pstRoom = conn.prepareStatement(
                    "select id, room_number, gender_type, capacity, price, status from rooms where id=? for update")) {
                DBConnect.setParams(pstRoom, roomId);
                try (ResultSet rs = pstRoom.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy phòng!";
                    }
                    roomNumber = rs.getString("room_number");
                    roomGenderType = rs.getString("gender_type");
                    capacity = rs.getInt("capacity");
                    roomPrice = rs.getLong("price");
                    roomStatus = rs.getString("status");
                }
            }

            String lockedStatus;
            try (PreparedStatement pstReg = conn.prepareStatement(
                    "select id, status from registrations where id=? for update")) {
                DBConnect.setParams(pstReg, registrationId);
                try (ResultSet rs = pstReg.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy đơn!";
                    }
                    lockedStatus = rs.getString("status");
                }
            }

            if (!"pending".equals(lockedStatus)) {
                conn.rollback();
                return "Đơn này đã được xử lý!";
            }
            if ("admin".equals(userRole) || userGender == null) {
                conn.rollback();
                return "Sinh viên chưa cập nhật giới tính hợp lệ!";
            }
            if (!"open".equals(roomStatus)) {
                conn.rollback();
                return "Phòng " + roomNumber + " đang đóng, hãy từ chối đơn này!";
            }
            if (!roomGenderType.equals(userGender)) {
                conn.rollback();
                return "Giới tính sinh viên không phù hợp với phòng " + roomNumber + "!";
            }

            try (PreparedStatement pstOther = conn.prepareStatement(
                    "select count(*) from registrations where user_id=? and id<>? and (status='pending' or (status='approved' and check_out_date >= curdate()))")) {
                DBConnect.setParams(pstOther, userId, registrationId);
                try (ResultSet rs = pstOther.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Sinh viên đã có đơn đăng ký còn hiệu lực khác!";
                    }
                }
            }

            try (PreparedStatement pstAlloc = conn.prepareStatement(
                    "select count(*) from registrations where room_id=? and status='approved' and check_out_date >= curdate()")) {
                DBConnect.setParams(pstAlloc, roomId);
                try (ResultSet rs = pstAlloc.executeQuery()) {
                    if (rs.next() && rs.getInt(1) >= capacity) {
                        conn.rollback();
                        return "Phòng " + roomNumber + " đã đủ người!";
                    }
                }
            }

            try (PreparedStatement pstUpd = conn.prepareStatement(
                    "update registrations set status='approved', check_in_date=?, check_out_date=?, monthly_price=?, admin_note=? where id=? and status='pending'")) {
                DBConnect.setParams(pstUpd, checkIn, checkOut, roomPrice, adminNote, registrationId);
                if (pstUpd.executeUpdate() != 1) {
                    conn.rollback();
                    return "Duyệt thất bại (có thể đơn vừa được người khác xử lý)!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Duyệt thất bại, vui lòng thử lại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }

    public String cancelByUserTx(int userId, int registrationId, int cancelDeadlineDays) {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            int regUserId;
            String status;
            LocalDate checkInDate;
            LocalDate checkOutDate;
            try (PreparedStatement pstLock = conn.prepareStatement(
                    "select id, user_id, status, check_in_date, check_out_date from registrations where id=? for update")) {
                DBConnect.setParams(pstLock, registrationId);
                try (ResultSet rs = pstLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy đơn đăng ký!";
                    }
                    regUserId = rs.getInt("user_id");
                    status = rs.getString("status");
                    checkInDate = DBConnect.getDate(rs, "check_in_date");
                    checkOutDate = DBConnect.getDate(rs, "check_out_date");
                }
            }

            if (regUserId != userId) {
                conn.rollback();
                return "Không tìm thấy đơn đăng ký!";
            }

            LocalDate today = LocalDate.now();
            boolean active = "pending".equals(status)
                    || ("approved".equals(status) && checkOutDate != null && !checkOutDate.isBefore(today));
            if (!active) {
                conn.rollback();
                return "Đơn này đã kết thúc, không thể hủy!";
            }
            if ("approved".equals(status)) {
                if (checkInDate == null || !checkInDate.isAfter(today)) {
                    conn.rollback();
                    return "Bạn đã nhận phòng, hãy gửi yêu cầu trả phòng sớm thay vì hủy đơn!";
                }
                long days = ChronoUnit.DAYS.between(today, checkInDate);
                if (days < cancelDeadlineDays) {
                    conn.rollback();
                    return "Còn dưới " + cancelDeadlineDays + " ngày đến ngày nhận phòng, vui lòng gửi yêu cầu hủy để admin xét duyệt!";
                }
            }

            try (PreparedStatement pstReq = conn.prepareStatement(
                    "select count(*) from registration_requests where registration_id=? and status='pending'")) {
                DBConnect.setParams(pstReq, registrationId);
                try (ResultSet rs = pstReq.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Đơn đang có yêu cầu chờ xử lý, không thể hủy lúc này!";
                    }
                }
            }

            try (PreparedStatement pstUpd = conn.prepareStatement(
                    "update registrations set status='cancelled' where id=? and status in ('pending', 'approved')")) {
                DBConnect.setParams(pstUpd, registrationId);
                if (pstUpd.executeUpdate() != 1) {
                    conn.rollback();
                    return "Hủy đơn thất bại, vui lòng thử lại!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Hủy đơn thất bại, vui lòng thử lại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }

    public String cancelByAdminTx(int registrationId, String adminNote) {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            String status;
            LocalDate checkOutDate;
            try (PreparedStatement pstLock = conn.prepareStatement(
                    "select id, status, check_out_date from registrations where id=? for update")) {
                DBConnect.setParams(pstLock, registrationId);
                try (ResultSet rs = pstLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy đơn!";
                    }
                    status = rs.getString("status");
                    checkOutDate = DBConnect.getDate(rs, "check_out_date");
                }
            }

            LocalDate today = LocalDate.now();
            boolean active = "pending".equals(status)
                    || ("approved".equals(status) && checkOutDate != null && !checkOutDate.isBefore(today));
            if (!active) {
                conn.rollback();
                return "Đơn này đã kết thúc, không thể hủy!";
            }

            try (PreparedStatement pstReq = conn.prepareStatement(
                    "select count(*) from registration_requests where registration_id=? and status='pending'")) {
                DBConnect.setParams(pstReq, registrationId);
                try (ResultSet rs = pstReq.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Đơn đang có yêu cầu chờ xử lý, hãy xử lý yêu cầu đó trước!";
                    }
                }
            }

            try (PreparedStatement pstUpd = conn.prepareStatement(
                    "update registrations set status='cancelled', admin_note=? where id=? and status in ('pending', 'approved')")) {
                DBConnect.setParams(pstUpd, adminNote, registrationId);
                if (pstUpd.executeUpdate() != 1) {
                    conn.rollback();
                    return "Hủy đơn thất bại!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Hủy đơn thất bại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }
}
