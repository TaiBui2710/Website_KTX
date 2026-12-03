<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /user/RegistrationServlet. Nhan: currentReg, payment, requestList, pendingRequest, canCancel, history --%>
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
        <h3>Tổng Quan Nội Trú & Lệ Phí Định Kỳ</h3>
        <%-- chi gui yeu cau khi don da duyet va chua co yeu cau nao dang cho --%>
        <c:if test="${not empty currentReg and currentReg.status == 'approved' and empty pendingRequest}">
            <button type="button" class="btn btn-blue" onclick="openModal('reqModal')">+ Gửi yêu cầu Gia hạn / Trả phòng / Hủy</button>
        </c:if>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <c:choose>
        <%-- CHUA CO DON --%>
        <c:when test="${empty currentReg}">
            <div class="dash-card" style="margin-bottom: 25px;">
                <p>Bạn chưa có đơn đăng ký phòng nào còn hiệu lực.
                   <a href="${ctx}/user/RoomServlet"><strong>Đăng ký phòng ngay →</strong></a></p>
            </div>
        </c:when>

        <c:otherwise>
            <div class="user-dashboard-grid" style="margin-bottom: 25px;">
                <!-- BẢNG 1: ĐẾM NGƯỢC HẠN ĐÓNG TIỀN (CHU KỲ 4 THÁNG / LẦN) -->
                <div class="dash-card countdown-panel">
                    <div class="dash-card-header">
                        <h4>⏳ Đếm Ngược Hạn Đóng Tiền Phòng</h4>
                    </div>
                    <c:choose>
                        <c:when test="${empty payment}">
                            <p class="deadline-text">Đơn #${currentReg.id} đang ở trạng thái <strong>${currentReg.statusLabel}</strong>.
                               Lịch đóng tiền sẽ có sau khi Ban quản lý duyệt đơn.</p>
                        </c:when>
                        <c:when test="${payment.last}">
                            <p class="deadline-text">Đây là <strong>đợt đóng tiền cuối</strong> của hợp đồng
                               (kết thúc ngày ${currentReg.checkOutText}).</p>
                        </c:when>
                        <c:otherwise>
                            <p class="deadline-text">
                                Hạn đóng tiền đợt tiếp theo (Chu kỳ 4 tháng/lần):
                                <strong>${payment.deadlineText}</strong>
                            </p>
                            <div class="countdown-grid">
                                <div class="cd-box">
                                    <span class="cd-val" id="cd-days">00</span>
                                    <span class="cd-lbl">Ngày</span>
                                </div>
                                <div class="cd-box">
                                    <span class="cd-val" id="cd-hours">00</span>
                                    <span class="cd-lbl">Giờ</span>
                                </div>
                                <div class="cd-box">
                                    <span class="cd-val" id="cd-minutes">00</span>
                                    <span class="cd-lbl">Phút</span>
                                </div>
                                <div class="cd-box">
                                    <span class="cd-val" id="cd-seconds">00</span>
                                    <span class="cd-lbl">Giây</span>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- BẢNG 2: THÔNG TIN PHÒNG & SỐ TIỀN ĐÓNG ĐỢT NÀY -->
                <div class="dash-card fee-panel">
                    <div class="dash-card-header">
                        <h4>💳 Chi Phí Phòng Đợt Này</h4>
                        <span class="badge ${currentReg.status == 'approved' ? 'badge-available' : 'badge-maintenance'}">${currentReg.statusLabel}</span>
                    </div>
                    <div class="fee-line">
                        <span>Phòng đang ở / đăng ký:</span>
                        <strong><c:out value="${currentReg.roomText}" /></strong>
                    </div>
                    <div class="fee-line">
                        <span>Thời hạn hợp đồng ở:</span>
                        <strong>${currentReg.stayText}</strong>
                    </div>
                    <div class="fee-line">
                        <span>Đơn giá phòng / tháng:</span>
                        <strong>${currentReg.priceText}</strong>
                    </div>
                    <c:if test="${not empty payment}">
                        <div class="fee-line">
                            <span>Kỳ thanh toán hiện tại:</span>
                            <strong>${payment.label}</strong>
                        </div>
                        <div class="fee-summary">
                            <span>Số tiền phải đóng đợt này:</span>
                            <span class="fee-amount">${payment.feeText}</span>
                        </div>
                    </c:if>

                    <%-- don con du thoi gian thi tu huy duoc; con lai phai gui yeu cau 'cancel' --%>
                    <c:if test="${canCancel}">
                        <form method="post" action="${ctx}/user/RegistrationServlet" style="margin-top: 12px;"
                              onsubmit="return confirm('Hủy đơn đăng ký #${currentReg.id}?')">
                            <input type="hidden" name="action" value="cancel">
                            <input type="hidden" name="registrationId" value="${currentReg.id}">
                            <button type="submit" class="btn">Hủy đơn đăng ký</button>
                        </form>
                    </c:if>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

    <!-- BẢNG 3: LỊCH SỬ YÊU CẦU THAY ĐỔI (REGISTRATION_REQUESTS) -->
    <div class="page-header">
        <h3>Lịch Sử Yêu Cầu Gia Hạn / Trả Phòng Sớm</h3>
    </div>

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>Mã YC</th>
                    <th>Đơn / Phòng</th>
                    <th>Loại yêu cầu</th>
                    <th>Ngày đề xuất</th>
                    <th>Lý do của bạn</th>
                    <th>Phản hồi của Admin</th>
                    <th>Trạng thái</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="req" items="${requestList}">
                    <tr>
                        <td>#${req.id}</td>
                        <td>Đơn #${req.registrationId} - <c:out value="${req.roomNumber}" /></td>
                        <td><strong>${req.typeLabel}</strong></td>
                        <td>${not empty req.requestedDate ? req.requestedDateText : '—'}</td>
                        <td><c:out value="${req.reason}" /></td>
                        <td><em><c:out value="${not empty req.adminNote ? req.adminNote : 'Đang chờ xét duyệt'}" /></em></td>
                        <td>
                            <c:choose>
                                <c:when test="${req.status == 'approved'}"><span class="badge badge-available">Đã duyệt</span></c:when>
                                <c:when test="${req.status == 'rejected'}"><span class="badge badge-full">Từ chối</span></c:when>
                                <c:otherwise><span class="badge badge-maintenance">Chờ duyệt</span></c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>

                <c:if test="${empty requestList}">
                    <tr><td colspan="7" style="text-align: center;">Chưa có yêu cầu nào.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<!-- MODAL GỬI YÊU CẦU (REGISTRATION_REQUESTS) -->
<div class="modal-backdrop" id="reqModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4>Gửi Yêu Cầu Thay Đổi Lưu Trú</h4>
            <button type="button" class="btn-close" onclick="closeModal('reqModal')">✕</button>
        </div>
        <form id="requestForm" action="${ctx}/user/RegistrationServlet" method="POST">
            <input type="hidden" name="action" value="request">
            <input type="hidden" name="registrationId" value="${currentReg.id}">

            <div class="form-group">
                <label>Loại yêu cầu *</label>
                <select name="type" id="reqType" onchange="toggleDateField()" required>
                    <option value="extend">Gia hạn thời gian ở</option>
                    <option value="checkout">Trả phòng sớm</option>
                    <option value="cancel">Hủy đơn đăng ký (chưa nhận phòng)</option>
                </select>
            </div>
            <div class="form-group" id="dateFieldGroup">
                <label>Ngày đề xuất mới *</label>
                <input type="date" name="requestedDate" id="reqDateInput" required>
            </div>
            <div class="form-group">
                <label>Lý do gửi yêu cầu *</label>
                <textarea name="reason" id="reqReasonInput" rows="3" maxlength="255" placeholder="VD: Muốn ở tiếp học kỳ 2..." required></textarea>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('reqModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Gửi yêu cầu</button>
            </div>
        </form>
    </div>
</div>

<script>
    // Hạn đóng tiền đợt sau (Servlet truyền chuỗi ISO yyyy-MM-ddTHH:mm:ss). Rỗng = không đếm ngược
    const deadlineStr = "${payment.deadlineIso}";

    function updateCountdown() {
        const distance = new Date(deadlineStr).getTime() - new Date().getTime();
        if (distance > 0 && document.getElementById("cd-days")) {
            document.getElementById("cd-days").innerText = String(Math.floor(distance / (1000 * 60 * 60 * 24))).padStart(2, '0');
            document.getElementById("cd-hours").innerText = String(Math.floor((distance % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))).padStart(2, '0');
            document.getElementById("cd-minutes").innerText = String(Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60))).padStart(2, '0');
            document.getElementById("cd-seconds").innerText = String(Math.floor((distance % (1000 * 60)) / 1000)).padStart(2, '0');
        }
    }
    if (deadlineStr) {
        updateCountdown();
        setInterval(updateCountdown, 1000);
    }

    function openModal(id) { document.getElementById(id).classList.add('show'); }
    function closeModal(id) { document.getElementById(id).classList.remove('show'); }

    // Ẩn ô chọn ngày khi chọn Hủy đơn (khớp ràng buộc chk_req_date trong DB)
    function toggleDateField() {
        const type = document.getElementById('reqType').value;
        const dateGroup = document.getElementById('dateFieldGroup');
        const dateInput = document.getElementById('reqDateInput');
        if (type === 'cancel') {
            dateGroup.style.display = 'none';
            dateInput.required = false;
            dateInput.value = '';
        } else {
            dateGroup.style.display = 'block';
            dateInput.required = true;
        }
    }

    // Kiểm tra nhanh phía trình duyệt (RequestBO kiểm tra lại đầy đủ)
    document.getElementById('requestForm').addEventListener('submit', function (e) {
        const type = document.getElementById('reqType').value;
        const dateInput = document.getElementById('reqDateInput');
        const reasonInput = document.getElementById('reqReasonInput');

        const reason = reasonInput.value.trim();
        const today = new Date().toISOString().split('T')[0];

        if (type === 'extend' || type === 'checkout') {
            if (!dateInput.value) {
                alert('Vui lòng chọn Ngày đề xuất mới!');
                dateInput.focus();
                e.preventDefault();
                return;
            }
            if (dateInput.value < today) {
                alert('Ngày đề xuất không được trước ngày hôm nay!');
                dateInput.focus();
                e.preventDefault();
                return;
            }
        }

        if (reason.length < 5 || reason.length > 255) {
            alert('Lý do gửi yêu cầu phải từ 5 đến 255 ký tự!');
            reasonInput.focus();
            e.preventDefault();
            return;
        }

        reasonInput.value = reason;
    });

    document.getElementById('reqModal').addEventListener('click', function (e) {
        if (e.target === this) closeModal('reqModal');
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeModal('reqModal');
    });
</script>

</body>
</html>
