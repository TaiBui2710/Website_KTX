<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /admin/RegistrationServlet. Nhan: registrationList, requestList, status, requestStatus
     Don   -> POST /admin/RegistrationServlet  action = approve | reject | cancel
     Yeu cau -> POST /admin/RequestServlet     action = approve | reject --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/admin.css">
</head>
<body>

<div class="page-wrapper">
    <jsp:include page="/layouts/message.jsp" />

    <!-- BẢNG 1: DUYỆT ĐƠN ĐĂNG KÝ PHÒNG MỚI -->
    <div class="page-header">
        <h3>1. Danh Sách Đơn Đăng Ký Phòng (Registrations)</h3>
    </div>

    <form class="filter-bar" method="get" action="${ctx}/admin/RegistrationServlet">
        <select name="status">
            <option value="">-- Tất cả trạng thái đơn --</option>
            <option value="pending" ${status == 'pending' ? 'selected' : ''}>Chờ duyệt</option>
            <option value="approved" ${status == 'approved' ? 'selected' : ''}>Đã duyệt</option>
            <option value="rejected" ${status == 'rejected' ? 'selected' : ''}>Từ chối</option>
            <option value="cancelled" ${status == 'cancelled' ? 'selected' : ''}>Đã hủy</option>
        </select>
        <select name="requestStatus">
            <option value="">-- Tất cả trạng thái yêu cầu --</option>
            <option value="pending" ${requestStatus == 'pending' ? 'selected' : ''}>Yêu cầu chờ xử lý</option>
            <option value="approved" ${requestStatus == 'approved' ? 'selected' : ''}>Yêu cầu đã đồng ý</option>
            <option value="rejected" ${requestStatus == 'rejected' ? 'selected' : ''}>Yêu cầu bị từ chối</option>
        </select>
        <input type="submit" value="Lọc" class="btn find-btn">
    </form>

    <div class="table-card" style="margin-bottom: 30px;">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>Mã đơn</th>
                    <th>Sinh viên (MSSV)</th>
                    <th>Phòng đăng ký</th>
                    <th>Ngày nhận - Trả phòng</th>
                    <th>Ghi chú SV</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="g" items="${registrationList}">
                <tr>
                    <td>#${g.id}</td>
                    <td><strong><c:out value="${g.fullName}" /></strong> (<c:out value="${g.studentCode}" />)</td>
                    <td><c:out value="${g.roomText}" /></td>
                    <td>${g.checkInDate == null ? '<em>Chưa xếp lịch</em>' : g.stayText}</td>
                    <td><c:out value="${empty g.note ? '—' : g.note}" /></td>
                    <td>
                        <span class="badge ${g.status == 'pending' ? 'badge-maintenance' : (g.status == 'approved' ? 'badge-available' : 'badge-full')}">${g.statusLabel}</span>
                        <c:if test="${not empty g.adminNote}"><br><small><c:out value="${g.adminNote}" /></small></c:if>
                    </td>
                    <td class="action-btns">
                        <c:if test="${g.activeToday}">
                            <button type="button" class="btn-sm btn-edit"
                                    data-id="${g.id}"
                                    data-status="${g.status}"
                                    data-checkin="${g.checkInDate}"
                                    data-checkout="${g.checkOutDate}"
                                    onclick="openRegModal(this)">${g.status == 'pending' ? 'Duyệt / Từ chối' : 'Hủy đơn'}</button>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty registrationList}">
                <tr><td colspan="7" style="text-align: center;">Không có đơn nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>

    <!-- BẢNG 2: DUYỆT YÊU CẦU GIA HẠN / TRẢ PHÒNG SỚM / HỦY ĐƠN -->
    <div class="page-header">
        <h3>2. Yêu Cầu Gia Hạn / Trả Phòng Sớm / Hủy Đơn (Requests)</h3>
    </div>

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Mã đơn / Sinh viên</th>
                    <th>Loại yêu cầu</th>
                    <th>Ngày đề xuất</th>
                    <th>Lý do của sinh viên</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="q" items="${requestList}">
                <tr>
                    <td>#${q.id}</td>
                    <td>Đơn #${q.registrationId} - <strong><c:out value="${q.fullName}" /></strong> (<c:out value="${q.roomNumber}" />)</td>
                    <td><strong>${q.typeLabel}</strong></td>
                    <td>${empty q.requestedDate ? '—' : q.requestedDateText}
                        <c:if test="${not empty q.checkOutDate}"><br><small>Hiện tại: ${q.checkOutText}</small></c:if></td>
                    <td><c:out value="${q.reason}" /></td>
                    <td>
                        <c:choose>
                            <c:when test="${q.status == 'approved'}"><span class="badge badge-available">Đã đồng ý</span></c:when>
                            <c:when test="${q.status == 'rejected'}"><span class="badge badge-full">Từ chối</span></c:when>
                            <c:otherwise><span class="badge badge-maintenance">Chờ xử lý</span></c:otherwise>
                        </c:choose>
                        <c:if test="${not empty q.adminNote}"><br><small><c:out value="${q.adminNote}" /></small></c:if>
                    </td>
                    <td class="action-btns">
                        <c:if test="${q.status == 'pending'}">
                            <button type="button" class="btn-sm btn-edit"
                                    data-id="${q.id}"
                                    data-type="${q.typeLabel}"
                                    onclick="openReqModal(this)">Xử lý yêu cầu</button>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty requestList}">
                <tr><td colspan="7" style="text-align: center;">Không có yêu cầu nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<!-- MODAL DUYỆT ĐƠN ĐĂNG KÝ PHÒNG -->
<div class="modal-backdrop" id="approveRegModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="regModalTitle">Xử Lý Đơn Đăng Ký Phòng</h4>
            <button type="button" class="btn-close" onclick="closeModal('approveRegModal')">✕</button>
        </div>
        <form id="approveRegForm" action="${ctx}/admin/RegistrationServlet" method="POST">
            <input type="hidden" name="id" id="reg_id">

            <div class="form-group">
                <label>Quyết định *</label>
                <select name="action" id="regStatus" onchange="toggleRegDates()" required>
                    <option value="approve">Duyệt đơn</option>
                    <option value="reject">Từ chối đơn</option>
                    <option value="cancel">Hủy đơn</option>
                </select>
            </div>
            <div id="regDatesGroup">
                <div class="form-group">
                    <label>Ngày nhận phòng *</label>
                    <input type="date" name="checkInDate" id="checkInInput" required>
                </div>
                <div class="form-group">
                    <label>Ngày trả phòng * <small>(Phải sau ngày nhận phòng)</small></label>
                    <input type="date" name="checkOutDate" id="checkOutInput" required>
                </div>
            </div>
            <div class="form-group">
                <label>Phản hồi / Lý do từ chối, hủy của Admin</label>
                <input type="text" name="adminNote" id="reg_admin_note" maxlength="255" placeholder="Nhập ghi chú gửi sinh viên (bắt buộc khi từ chối / hủy)...">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('approveRegModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Lưu kết quả</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL XỬ LÝ YÊU CẦU GIA HẠN / TRẢ SỚM / HỦY -->
<div class="modal-backdrop" id="processReqModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="reqModalTitle">Xử Lý Yêu Cầu</h4>
            <button type="button" class="btn-close" onclick="closeModal('processReqModal')">✕</button>
        </div>
        <form id="processReqForm" action="${ctx}/admin/RequestServlet" method="POST">
            <input type="hidden" name="id" id="req_id">

            <div class="form-group">
                <label>Trạng thái xử lý *</label>
                <select name="action" id="req_status" required>
                    <option value="approve">Đồng ý</option>
                    <option value="reject">Từ chối</option>
                </select>
            </div>
            <div class="form-group">
                <label>Phản hồi của Admin</label>
                <input type="text" name="adminNote" id="req_admin_note" maxlength="255" placeholder="VD: Đồng ý gia hạn đến 30/06/2027">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('processReqModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Xác nhận</button>
            </div>
        </form>
    </div>
</div>

<script>
    function closeModal(id) {
        document.getElementById(id).classList.remove('show');
    }

    // Mở Modal xử lý đơn: đơn chờ duyệt -> duyệt / từ chối / hủy; đơn đã duyệt -> chỉ hủy
    function openRegModal(btn) {
        const id = btn.dataset.id || '';
        const pending = btn.dataset.status === 'pending';
        const select = document.getElementById('regStatus');
        document.getElementById('regModalTitle').innerText = 'Xử Lý Đơn Đăng Ký Phòng #' + id;
        document.getElementById('reg_id').value = id;
        select.querySelector('option[value="approve"]').disabled = !pending;
        select.querySelector('option[value="reject"]').disabled = !pending;
        select.value = pending ? 'approve' : 'cancel';
        document.getElementById('checkInInput').value = btn.dataset.checkin || '';
        document.getElementById('checkOutInput').value = btn.dataset.checkout || '';
        document.getElementById('reg_admin_note').value = '';

        toggleRegDates();
        document.getElementById('approveRegModal').classList.add('show');
    }

    // Mở Modal xử lý yêu cầu gia hạn / trả sớm / hủy
    function openReqModal(btn) {
        const id = btn.dataset.id || '';
        const type = btn.dataset.type || 'Yêu cầu';
        document.getElementById('reqModalTitle').innerText = 'Xử Lý Yêu Cầu ' + type + ' #' + id;
        document.getElementById('req_id').value = id;
        document.getElementById('req_status').value = 'approve';
        document.getElementById('req_admin_note').value = '';

        document.getElementById('processReqModal').classList.add('show');
    }

    // Bắt buộc nhập ngày nhận/trả khi chọn Duyệt đơn (khớp ràng buộc chk_reg_approved_dates)
    function toggleRegDates() {
        const action = document.getElementById('regStatus').value;
        const group = document.getElementById('regDatesGroup');
        const checkIn = document.getElementById('checkInInput');
        const checkOut = document.getElementById('checkOutInput');
        if (action === 'approve') {
            group.style.display = 'block';
            checkIn.required = true;
            checkOut.required = true;
        } else {
            group.style.display = 'none';
            checkIn.required = false;
            checkOut.required = false;
        }
    }

    // Kiểm tra nhanh trước khi gửi (RegistrationBO kiểm tra lại đầy đủ)
    document.getElementById('approveRegForm').addEventListener('submit', function (e) {
        const action = document.getElementById('regStatus').value;
        const checkIn = document.getElementById('checkInInput').value;
        const checkOut = document.getElementById('checkOutInput').value;
        const noteInput = document.getElementById('reg_admin_note');

        if (action === 'approve') {
            if (!checkIn || !checkOut) {
                alert('Vui lòng chọn đầy đủ Ngày nhận phòng và Ngày trả phòng!');
                e.preventDefault();
                return;
            }
            if (checkOut <= checkIn) {
                alert('Ngày trả phòng phải sau Ngày nhận phòng!');
                document.getElementById('checkOutInput').focus();
                e.preventDefault();
                return;
            }
        }

        if ((action === 'reject' || action === 'cancel') && noteInput.value.trim() === '') {
            alert('Vui lòng nhập lý do từ chối / hủy đơn vào ô Phản hồi của Admin!');
            noteInput.focus();
            e.preventDefault();
            return;
        }

        noteInput.value = noteInput.value.trim();
    });

    // Đóng modal khi bấm nền tối hoặc phím ESC
    ['approveRegModal', 'processReqModal'].forEach(modalId => {
        document.getElementById(modalId).addEventListener('click', function (e) {
            if (e.target === this) closeModal(modalId);
        });
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeModal('approveRegModal');
            closeModal('processReqModal');
        }
    });
</script>

</body>
</html>
