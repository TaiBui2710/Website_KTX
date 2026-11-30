<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /user/RoomServlet. Nhan: roomList (phong dung gioi tinh, con cho), activeRegistration --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/admin.css">
    <link rel="stylesheet" href="${ctx}/assets/css/user.css">
</head>
<body>

<div class="page-wrapper">
    <div class="page-header">
        <h3>Danh Sách Phòng Đang Mở Đăng Ký</h3>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <%-- da co don con hieu luc -> khong dang ky them (RegistrationBO cung chan) --%>
    <c:if test="${not empty activeRegistration}">
        <div style="background:#fef9c3; color:#854d0e; padding:10px 14px; border-radius:6px; margin-bottom:15px;">
            Bạn đang có đơn #${activeRegistration.id} (<c:out value="${activeRegistration.roomText}" />, ${activeRegistration.statusLabel}).
            Mỗi sinh viên chỉ có 1 đơn còn hiệu lực — xem chi tiết ở mục Trang chủ.
        </div>
    </c:if>

    <div class="filter-bar">
        <input type="text" class="search-input" id="searchRoomInput" placeholder="Tìm số phòng (VD: A101)...">
        <select id="filterBuildingSelect">
            <option value="">-- Lọc theo Tòa nhà --</option>
            <option value="Tòa A">Tòa A</option>
            <option value="Tòa B">Tòa B</option>
        </select>
        <button type="button" class="btn find-btn" onclick="filterRooms()">Tìm kiếm</button>
    </div>

    <div class="room-select-grid" id="roomGrid">
        <%-- Đổ dữ liệu động từ view v_room_occupancy qua Servlet --%>
        <c:forEach var="r" items="${roomList}">
            <div class="room-card" data-room="${fn:escapeXml(r.roomNumber)}" data-building="${fn:escapeXml(r.building)}">
                <div>
                    <div class="room-card-top">
                        <span class="room-name"><c:out value="${r.building}" /> - Phòng <c:out value="${r.roomNumber}" /></span>
                        <span class="badge badge-available">Còn trống: ${r.available} / ${r.capacity}</span>
                    </div>
                    <ul class="room-info-list">
                        <li><strong>Dành cho:</strong> ${r.genderType == 'male' ? 'Sinh viên Nam (male)' : 'Sinh viên Nữ (female)'}</li>
                        <li><strong>Mô tả:</strong> <c:out value="${not empty r.description ? r.description : 'Phòng tiêu chuẩn KTX'}" /></li>
                    </ul>
                </div>
                <div>
                    <div class="room-cost">${r.priceText} / tháng</div>
                    <c:if test="${empty activeRegistration}">
                        <button type="button" class="btn btn-blue btn-full"
                                data-id="${r.id}" data-room="${fn:escapeXml(r.roomNumber)}"
                                onclick="openRegModal(this.dataset.id, this.dataset.room)">Đăng ký phòng này</button>
                    </c:if>
                </div>
            </div>
        </c:forEach>

        <c:if test="${empty roomList}">
            <p>Hiện không còn phòng trống phù hợp với giới tính của bạn
               (hoặc bạn chưa khai giới tính trong Hồ sơ cá nhân).</p>
        </c:if>
    </div>
</div>

<!-- MODAL XÁC NHẬN ĐĂNG KÝ & NHẬP GHI CHÚ (NOTE) -->
<div class="modal-backdrop" id="regRoomModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="regModalTitle">Đăng Ký Phòng</h4>
            <button type="button" class="btn-close" onclick="closeModal('regRoomModal')">✕</button>
        </div>
        <form id="regRoomForm" action="${ctx}/user/RoomServlet" method="POST">
            <input type="hidden" name="roomId" id="reg_room_id">

            <div class="form-group">
                <label>Ghi chú gửi Ban Quản Lý (note - Tùy chọn)</label>
                <textarea name="note" id="reg_note" rows="3" maxlength="255" placeholder="VD: Muốn ở cùng phòng bạn An..."></textarea>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('regRoomModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Gửi đơn đăng ký</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openRegModal(roomId, roomNumber) {
        document.getElementById('regModalTitle').innerText = 'Đăng Ký Phòng ' + roomNumber;
        document.getElementById('reg_room_id').value = roomId || '';
        document.getElementById('reg_note').value = '';
        document.getElementById('regRoomModal').classList.add('show');
    }

    function closeModal(id) {
        document.getElementById(id).classList.remove('show');
    }

    // Lọc nhanh danh sách phòng trên giao diện
    function filterRooms() {
        const keyword = document.getElementById('searchRoomInput').value.toLowerCase().trim();
        const building = document.getElementById('filterBuildingSelect').value;
        const cards = document.querySelectorAll('#roomGrid .room-card');

        cards.forEach(card => {
            const roomNum = (card.dataset.room || '').toLowerCase();
            const cardBuilding = card.dataset.building || '';

            const matchRoom = roomNum.includes(keyword);
            const matchBuilding = !building || cardBuilding === building;

            card.style.display = (matchRoom && matchBuilding) ? '' : 'none';
        });
    }

    document.getElementById('searchRoomInput').addEventListener('input', filterRooms);
    document.getElementById('filterBuildingSelect').addEventListener('change', filterRooms);

    // Kiểm tra định dạng ghi chú trước khi gửi đơn
    document.getElementById('regRoomForm').addEventListener('submit', function (e) {
        const roomId = document.getElementById('reg_room_id').value;
        const noteInput = document.getElementById('reg_note');
        const note = noteInput.value.trim();

        if (!roomId) {
            alert('Không xác định được phòng cần đăng ký!');
            e.preventDefault();
            return;
        }
        if (note.length > 255) {
            alert('Ghi chú không được vượt quá 255 ký tự!');
            noteInput.focus();
            e.preventDefault();
            return;
        }
        noteInput.value = note;
    });

    document.getElementById('regRoomModal').addEventListener('click', function (e) {
        if (e.target === this) closeModal('regRoomModal');
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeModal('regRoomModal');
    });
</script>

</body>
</html>