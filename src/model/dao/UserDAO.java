package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Objects;
import model.bean.User;

public class UserDAO {
    private User mapUser(ResultSet rs) throws SQLException{
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setAddress(rs.getString("address"));
        u.setGender(rs.getString("gender"));
        u.setStudentCode(rs.getString("student_code"));
        u.setRole(rs.getString("role"));
        u.setCreatedAt(DBConnect.getDateTime(rs, "created_at"));
        return u;
    }

    private ArrayList<User> query(String sql, Object... params)
    {
        ArrayList<User> result = new ArrayList<User>();
        try(Connection conn = DBConnect.getConnection()){
            PreparedStatement pst = conn.prepareStatement(sql);
            DBConnect.setParams(pst, params);
            ResultSet rs = pst.executeQuery();
            while(rs.next()) 
                result.add(mapUser(rs));
        }catch (Exception e)
        {
            e.printStackTrace();
        }
        return result;
    }

    public User getUserByUsername(String username)
    {
        ArrayList<User> list = query("select * from users where username=?", username);
        return list.isEmpty() ? null : list.get(0);
    }

    public User getUserById(int id)
    {
        ArrayList<User> list = query("select * from users where id=?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    public ArrayList<User> getUserList(String keyword)
    {
        String k = "%" + keyword + "%";
        return query("Select * from users where full_name like ? or username like ? or student_code like ?" + " order by role, id", k, k ,k);
    }

    public boolean isExist(String column, String value, int excludeId) {
        if (!column.equals("username") && !column.equals("email") && !column.equals("student_code"))
            return false;
        return DBConnect.count("select count(*) from users where " + column + "=? and id<>?",
                               value, excludeId) > 0;
    }

    public boolean insertUser(User u) {
        String sql = "insert into users (username, password, full_name, email, phone, address, gender, student_code, role)"
                   + " values (?, ?, ?, ?, ?, ?, ?, ?, 'user')";
        return DBConnect.executeUpdate(sql, u.getUsername(), u.getPassword(), u.getFullName(),
                u.getEmail(), u.getPhone(), u.getAddress(), u.getGender(), u.getStudentCode()) == 1;
    }

    public boolean updateProfile(User u) {
        String sql = "update users set full_name=?, email=?, phone=?, address=?, gender=? where id=?";
        return DBConnect.executeUpdate(sql, u.getFullName(), u.getEmail(), u.getPhone(),
                u.getAddress(), u.getGender(), u.getId()) == 1;
    }

    public boolean updatePassword(int id, String hashedPassword) {
        return DBConnect.executeUpdate("update users set password=? where id=?", hashedPassword, id) == 1;
    }

    public boolean updateRole(int id, String role) {
        return DBConnect.executeUpdate("update users set role=? where id=?", role, id) == 1;
    }

    public boolean deleteUser(int id) {
        return DBConnect.executeUpdate("delete from users where id=?", id) == 1;
    }

    // ===== THEM: admin sua thong tin 1 tai khoan (khong sua username, mat khau, quyen) =====
    public boolean updateUserByAdmin(User u) {
        String sql = "update users set full_name=?, email=?, phone=?, address=?, gender=?, student_code=? where id=?";
        return DBConnect.executeUpdate(sql, u.getFullName(), u.getEmail(), u.getPhone(),
                u.getAddress(), u.getGender(), u.getStudentCode(), u.getId()) == 1;
    }

    public String updateProfileTx(User form) {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            String dbRole;
            String dbGender;
            try (PreparedStatement pstLock = conn.prepareStatement(
                    "select id, role, gender from users where id=? for update")) {
                DBConnect.setParams(pstLock, form.getId());
                try (ResultSet rs = pstLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy tài khoản!";
                    }
                    dbRole = rs.getString("role");
                    dbGender = rs.getString("gender");
                }
            }

            if (!"admin".equals(dbRole) && form.getGender() == null) {
                conn.rollback();
                return "Vui lòng chọn giới tính!";
            }

            try (PreparedStatement pstEmail = conn.prepareStatement(
                    "select count(*) from users where email=? and id<>?")) {
                DBConnect.setParams(pstEmail, form.getEmail(), form.getId());
                try (ResultSet rs = pstEmail.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Email đã được sử dụng!";
                    }
                }
            }

            if (!Objects.equals(dbGender, form.getGender())) {
                try (PreparedStatement pstActive = conn.prepareStatement(
                        "select count(*) from registrations where user_id=? and (status='pending' or (status='approved' and check_out_date >= curdate()))")) {
                    DBConnect.setParams(pstActive, form.getId());
                    try (ResultSet rs = pstActive.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return "Không thể đổi giới tính khi đang có đơn đăng ký phòng!";
                        }
                    }
                }
            }

            try (PreparedStatement pstUpd = conn.prepareStatement(
                    "update users set full_name=?, email=?, phone=?, address=?, gender=? where id=?")) {
                DBConnect.setParams(pstUpd, form.getFullName(), form.getEmail(), form.getPhone(),
                        form.getAddress(), form.getGender(), form.getId());
                if (pstUpd.executeUpdate() != 1) {
                    conn.rollback();
                    return "Cập nhật thất bại, vui lòng thử lại!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Cập nhật thất bại, vui lòng thử lại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }

    public String updateUserByAdminTx(User form) {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            String dbRole;
            String dbGender;
            String dbAddress;
            try (PreparedStatement pstLock = conn.prepareStatement(
                    "select id, role, gender, address from users where id=? for update")) {
                DBConnect.setParams(pstLock, form.getId());
                try (ResultSet rs = pstLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy tài khoản!";
                    }
                    dbRole = rs.getString("role");
                    dbGender = rs.getString("gender");
                    dbAddress = rs.getString("address");
                }
            }

            if (form.getStudentCode() != null && form.getStudentCode().isEmpty()) {
                form.setStudentCode(null);
            }
            if (form.getAddress() == null) {
                form.setAddress(dbAddress);
            }

            if (!"admin".equals(dbRole)) {
                if (form.getStudentCode() == null || !form.getStudentCode().matches("\\d{6,20}")) {
                    conn.rollback();
                    return "MSSV không hợp lệ!";
                }
                if (form.getGender() == null) {
                    conn.rollback();
                    return "Vui lòng chọn giới tính!";
                }
            }

            try (PreparedStatement pstEmail = conn.prepareStatement(
                    "select count(*) from users where email=? and id<>?")) {
                DBConnect.setParams(pstEmail, form.getEmail(), form.getId());
                try (ResultSet rs = pstEmail.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Email đã được sử dụng!";
                    }
                }
            }

            if (form.getStudentCode() != null) {
                try (PreparedStatement pstCode = conn.prepareStatement(
                        "select count(*) from users where student_code=? and id<>?")) {
                    DBConnect.setParams(pstCode, form.getStudentCode(), form.getId());
                    try (ResultSet rs = pstCode.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return "MSSV đã được dùng cho tài khoản khác!";
                        }
                    }
                }
            }

            if (!Objects.equals(dbGender, form.getGender())) {
                try (PreparedStatement pstActive = conn.prepareStatement(
                        "select count(*) from registrations where user_id=? and (status='pending' or (status='approved' and check_out_date >= curdate()))")) {
                    DBConnect.setParams(pstActive, form.getId());
                    try (ResultSet rs = pstActive.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return "Sinh viên đang có đơn đăng ký phòng, không thể đổi giới tính!";
                        }
                    }
                }
            }

            try (PreparedStatement pstUpd = conn.prepareStatement(
                    "update users set full_name=?, email=?, phone=?, address=?, gender=?, student_code=? where id=?")) {
                DBConnect.setParams(pstUpd, form.getFullName(), form.getEmail(), form.getPhone(),
                        form.getAddress(), form.getGender(), form.getStudentCode(), form.getId());
                if (pstUpd.executeUpdate() != 1) {
                    conn.rollback();
                    return "Cập nhật thất bại, vui lòng thử lại!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Cập nhật thất bại, vui lòng thử lại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }
}
