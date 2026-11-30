<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /account/ProfileServlet. Nhan: currentUser (AuthFilter dat, doc moi tu CSDL) --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/admin.css">
</head>
<body>

<div class="page-wrapper">
    <div class="page-header">
        <h3>Hồ Sơ Thông Tin Cá Nhân Quản Trị Viên</h3>
    </div>

    <div class="table-card" style="max-width: 750px; padding: 25px;">
        <jsp:include page="/layouts/message.jsp" />

        <form id="adminProfileForm" action="${ctx}/account/ProfileServlet" method="POST">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label>Tên đăng nhập</label>
                    <input type="text" class="input-readonly" value="${fn:escapeXml(currentUser.username)}" readonly>
                </div>
                <div class="form-group">
                    <label>Vai trò hệ thống</label>
                    <input type="text" class="input-readonly" value="Quản trị viên (admin)" readonly>
                </div>
                <div class="form-group">
                    <label>Họ và tên *</label>
                    <input type="text" name="fullName" id="admin_fullname" maxlength="100"
                           value="${fn:escapeXml(currentUser.fullName)}" required>
                </div>
                <div class="form-group">
                    <label>Giới tính</label>
                    <select name="gender" id="admin_gender">
                        <option value="" ${empty currentUser.gender ? 'selected' : ''}>-- Không bắt buộc --</option>
                        <option value="male" ${currentUser.gender == 'male' ? 'selected' : ''}>Nam</option>
                        <option value="female" ${currentUser.gender == 'female' ? 'selected' : ''}>Nữ</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Email liên hệ *</label>
                    <input type="email" name="email" id="admin_email" maxlength="100"
                           value="${fn:escapeXml(currentUser.email)}" required>
                </div>
                <div class="form-group">
                    <label>Số điện thoại</label>
                    <input type="text" name="phone" id="admin_phone" maxlength="15"
                           value="${fn:escapeXml(currentUser.phone)}">
                </div>
                <div class="form-group" style="grid-column: span 2;">
                    <label>Địa chỉ thường trú</label>
                    <input type="text" name="address" id="admin_address" maxlength="255"
                           value="${fn:escapeXml(currentUser.address)}">
                </div>

                <div class="form-group" style="grid-column: span 2;">
                    <label><strong>Đổi mật khẩu</strong> (bỏ trống 3 ô dưới nếu không đổi)</label>
                </div>
                <div class="form-group">
                    <label>Mật khẩu hiện tại</label>
                    <input type="password" name="oldPassword" id="admin_old_password">
                </div>
                <div class="form-group">
                    <label>Mật khẩu mới</label>
                    <input type="password" name="newPassword" id="admin_password" placeholder="Tối thiểu 6 ký tự">
                </div>
                <div class="form-group">
                    <label>Nhập lại mật khẩu mới</label>
                    <input type="password" name="confirmPassword" id="admin_confirm_password">
                </div>
            </div>

            <div class="modal-footer">
                <button type="submit" class="btn btn-blue">Lưu thông tin cá nhân</button>
            </div>
        </form>
    </div>
</div>

<script>
    document.getElementById('adminProfileForm').addEventListener('submit', function (e) {
        const fullnameInput = document.getElementById('admin_fullname');
        const emailInput = document.getElementById('admin_email');
        const phoneInput = document.getElementById('admin_phone');
        const oldPasswordInput = document.getElementById('admin_old_password');
        const passwordInput = document.getElementById('admin_password');
        const confirmInput = document.getElementById('admin_confirm_password');

        const fullname = fullnameInput.value.trim();
        const email = emailInput.value.trim();
        const phone = phoneInput.value.trim();
        const password = passwordInput.value;

        // 1. Kiểm tra họ và tên
        if (fullname.length < 2 || fullname.length > 100) {
            alert('Họ và tên phải từ 2 đến 100 ký tự!');
            fullnameInput.focus();
            e.preventDefault();
            return;
        }

        // 2. Kiểm tra định dạng email
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
            alert('Email không đúng định dạng!');
            emailInput.focus();
            e.preventDefault();
            return;
        }

        // 3. Kiểm tra số điện thoại (nếu có nhập): số 0 + 9 - 10 chữ số
        if (phone !== '' && !/^0\d{9,10}$/.test(phone)) {
            alert('Số điện thoại không hợp lệ (bắt đầu bằng số 0, gồm 10 - 11 chữ số)!');
            phoneInput.focus();
            e.preventDefault();
            return;
        }

        // 4. Đổi mật khẩu (chỉ khi có nhập mật khẩu mới)
        if (password !== '') {
            if (oldPasswordInput.value === '') {
                alert('Vui lòng nhập mật khẩu hiện tại!');
                oldPasswordInput.focus();
                e.preventDefault();
                return;
            }
            if (password.length < 6) {
                alert('Mật khẩu mới phải có ít nhất 6 ký tự!');
                passwordInput.focus();
                e.preventDefault();
                return;
            }
            if (password !== confirmInput.value) {
                alert('Mật khẩu nhập lại không khớp!');
                confirmInput.focus();
                e.preventDefault();
                return;
            }
        }

        fullnameInput.value = fullname;
        emailInput.value = email;
        phoneInput.value = phone;
    });
</script>

</body>
</html>
