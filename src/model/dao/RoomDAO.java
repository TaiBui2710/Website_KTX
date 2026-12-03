package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import model.bean.Room;

public class RoomDAO {
    private static final String SELECT_ROOM = "select v.* from v_room_occupancy v ";

    private Room mapRoom(ResultSet rs) throws SQLException{
        Room r = new Room();
        r.setId(rs.getInt("id"));
        r.setRoomNumber(rs.getString("room_number"));
        r.setBuilding(rs.getString("building"));
        r.setGenderType(rs.getString("gender_type"));
        r.setCapacity(rs.getInt("capacity"));
        r.setPrice(rs.getLong("price"));
        r.setStatus(rs.getString("status"));
        r.setDescription(rs.getString("description"));
        r.setOccupied(rs.getInt("occupied"));
        r.setAllocated(rs.getInt("allocated"));
        r.setReserved(rs.getInt("reserved"));
        r.setAvailable(rs.getInt("available"));
        return r;
    }

    private ArrayList<Room> query(String sql, Object... params)
    {
        ArrayList<Room> result = new ArrayList<Room>();
        try(Connection conn = DBConnect.getConnection()){
            PreparedStatement pst = conn.prepareStatement(sql);
            DBConnect.setParams(pst, params);
            ResultSet rs = pst.executeQuery();
            while(rs.next()) result.add(mapRoom(rs));
        }catch(Exception e)
        {
            e.printStackTrace();
        }
        return result;
    }

    public ArrayList<Room> getRoomList(String building, String genderType, String status){
        return query(SELECT_ROOM + "where (?='' or v.building=?) and (?='' or v.gender_type=?) and (?='' or v.status=?)" + " order by v.building, v.room_number", building, building, genderType, genderType, status, status);
    }

    public ArrayList<Room> getAvailableRooms(String genderType)
    {
        return query(SELECT_ROOM + "where v.status='open' and v.gender_type=? and v.available > 0" + " order by v.building, v.room_number", genderType);
    }

    public Room getRoomById(int id){
        ArrayList<Room> list = query(SELECT_ROOM + "where v.id=?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    public boolean isExistRoomNumber(String roomNumber, int excludeId)
    {
        return DBConnect.count("select count(*) from rooms where room_number=? and id<>?", roomNumber, excludeId) > 0 ;
    }

    public boolean insertRoom(Room r)
    {
        String sql = "insert into rooms (room_number, building, gender_type, capacity, price, status, description)" + " values(?, ?, ?, ?, ?, ?, ?)" ;
        return DBConnect.executeUpdate(sql, r.getRoomNumber(), r.getBuilding(), r.getGenderType(), r.getCapacity(), r.getPrice(), r.getStatus(), r.getDescription()) == 1;
    }

    public boolean updateRoom(Room r)
    {
        String sql = "update rooms set room_number=?, building=?, gender_type=?, capacity=?, price=?," + " status=?, description=? where id=?";
        return DBConnect.executeUpdate(sql, r.getRoomNumber(), r.getBuilding(), r.getGenderType(), r.getCapacity(), r.getPrice(), r.getStatus(), r.getDescription(), r.getId()) == 1;
    }

    public String updateRoomTx(Room r)
    {
        Connection conn = null;
        try {
            conn = DBConnect.getConnection();
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);

            String oldGenderType;
            try (PreparedStatement pstLock = conn.prepareStatement(
                    "select id, gender_type, capacity, status from rooms where id=? for update")) {
                DBConnect.setParams(pstLock, r.getId());
                try (ResultSet rs = pstLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "Không tìm thấy phòng!";
                    }
                    oldGenderType = rs.getString("gender_type");
                }
            }

            try (PreparedStatement pstDup = conn.prepareStatement(
                    "select count(*) from rooms where room_number=? and id<>?")) {
                DBConnect.setParams(pstDup, r.getRoomNumber(), r.getId());
                try (ResultSet rs = pstDup.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return "Số phòng " + r.getRoomNumber() + " đã tồn tại!";
                    }
                }
            }

            int allocated = 0;
            try (PreparedStatement pstAlloc = conn.prepareStatement(
                    "select count(*) from registrations where room_id=? and status='approved' and check_out_date >= curdate()")) {
                DBConnect.setParams(pstAlloc, r.getId());
                try (ResultSet rs = pstAlloc.executeQuery()) {
                    if (rs.next()) allocated = rs.getInt(1);
                }
            }

            if (r.getCapacity() < allocated) {
                conn.rollback();
                return "Sức chứa không được nhỏ hơn số giường đã phân (" + allocated + ")!";
            }
            if (allocated > 0 && !oldGenderType.equals(r.getGenderType())) {
                conn.rollback();
                return "Phòng đang có người ở hoặc giữ chỗ, không thể đổi loại phòng nam/nữ!";
            }

            try (PreparedStatement pstUpd = conn.prepareStatement(
                    "update rooms set room_number=?, building=?, gender_type=?, capacity=?, price=?, status=?, description=? where id=?")) {
                DBConnect.setParams(pstUpd, r.getRoomNumber(), r.getBuilding(), r.getGenderType(),
                        r.getCapacity(), r.getPrice(), r.getStatus(), r.getDescription(), r.getId());
                if (pstUpd.executeUpdate() != 1) {
                    conn.rollback();
                    return "Cập nhật phòng thất bại!";
                }
            }

            conn.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) { }
            return "Cập nhật phòng thất bại!";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ex) { }
        }
    }

    public boolean deleteRoom(int id){
        return DBConnect.executeUpdate("delete from rooms where id=?", id) == 1;
    }
}
