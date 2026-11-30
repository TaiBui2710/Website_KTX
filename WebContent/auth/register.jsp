<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /SignupServlet. Dang ky sai -> Servlet forward lai trang nay, ${param.xxx} giu chu da go --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng Ký Tài Khoản - Ký Túc Xá Bách Khoa</title>
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/auth.css">
</head>
<body>

<div class="auth-container register-box">
    <div class="auth-header">
        <img src="${ctx}/assets/images/logo-bk.png" alt="Logo Đại học Bách Khoa">
        <h2>Đăng Ký Tài Khoản Hệ Thống</h2>
        <p>Tạo tài khoản Sinh viên nội trú</p>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <form id="registerForm" action="${ctx}/SignupServlet" method="POST">
        <div class="auth-grid">

            <div class="auth-group">
                <label for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username" maxlength="50"
                       value="${fn:escapeXml(param.username)}" placeholder="VD: sv006" required>
            </div>

            <div class="auth-group" id="studentCodeGroup">
                <label for="student_code">Mã số sinh viên</label>
                <input type="text" id="student_code" name="studentCode" maxlength="20"
                       value="${fn:escapeXml(param.studentCode)}" placeholder="VD: 2251010006" required>
            </div>

            <div class="auth-group">
                <label for="full_name">Họ và tên</label>
                <input type="text" id="full_name" name="fullName" maxlength="100"
                       value="${fn:escapeXml(param.fullName)}" placeholder="Nguyễn Văn A" required>
            </div>

            <div class="auth-group">
                <label for="gender" id="genderLabel">Giới tính</label>
                <select id="gender" name="gender" required>
                    <option value="">-- Chọn giới tính --</option>
                    <option value="male" ${param.gender == 'male' ? 'selected' : ''}>Nam</option>
                    <option value="female" ${param.gender == 'female' ? 'selected' : ''}>Nữ</option>
                </select>
            </div>

            <div class="auth-group">
                <label for="email">Email liên hệ</label>
                <input type="email" id="email" name="email" maxlength="100"
                       value="${fn:escapeXml(param.email)}" placeholder="example@ktx.edu.vn" required>
            </div>

            <div class="auth-group">
                <label for="phone">Số điện thoại</label>
                <input type="text" id="phone" name="phone" maxlength="15"
                       value="${fn:escapeXml(param.phone)}" placeholder="0901xxxxxx">
            </div>

            <div class="auth-group full-col">
                <label for="address">Địa chỉ thường trú</label>
                <input type="text" id="address" name="address" maxlength="255"
                       value="${fn:escapeXml(param.address)}" placeholder="VD: Thanh Khê, Đà Nẵng">
            </div>

            <div class="auth-group">
                <label for="password">Mật khẩu</label>
                <input type="password" id="password" name="password" placeholder="Tối thiểu 6 ký tự" minlength="6" required>
            </div>

            <div class="auth-group">
                <label for="confirm_password">Nhập lại mật khẩu</label>
                <input type="password" id="confirm_password" name="confirmPassword" placeholder="Xác nhận mật khẩu" minlength="6" required>
            </div>
        </div>

        <button type="submit" class="btn btn-blue btn-auth">Đăng ký tài khoản</button>
    </form>

    <div class="auth-links">
        <span>Đã có tài khoản? <a href="${ctx}/LoginServlet">Đăng nhập tại đây</a></span>
        <a href="${ctx}/guest/index_guest.html" class="back-home">← Quay lại trang chủ</a>
    </div>
</div>

<script>
    // Kiem tra nhanh phia trinh duyet (cung quy tac voi UserBO.signup; Servlet van kiem tra lai)
    document.getElementById('registerForm').addEventListener('submit', function (e) {
        const usernameInput = document.getElementById('username');
        const studentInput = document.getElementById('student_code');
        const fullNameInput = document.getElementById('full_name');
        const emailInput = document.getElementById('email');
        const phoneInput = document.getElementById('phone');
        const pw = document.getElementById('password').value;
        const cpw = document.getElementById('confirm_password').value;

        const username = usernameInput.value.trim();
        const studentCode = studentInput.value.trim();
        const fullName = fullNameInput.value.trim();
        const email = emailInput.value.trim();
        const phone = phoneInput.value.trim();

        // 1. Username: chữ cái, số, gạch dưới (4 - 50 ký tự)
        if (!/^[a-zA-Z0-9_]{4,50}$/.test(username)) {
            alert('Tên đăng nhập chỉ gồm chữ cái, số hoặc dấu gạch dưới (4 - 50 ký tự)!');
            usernameInput.focus();
            e.preventDefault();
            return;
        }

        // 2. MSSV: chỉ gồm chữ số (6 - 20 số)
        if (!/^\d{6,20}$/.test(studentCode)) {
            alert('Mã số sinh viên chỉ gồm chữ số (6 - 20 số)!');
            studentInput.focus();
            e.preventDefault();
            return;
        }

        // 3. Họ và tên
        if (fullName.length < 2 || fullName.length > 100) {
            alert('Họ và tên phải từ 2 đến 100 ký tự!');
            fullNameInput.focus();
            e.preventDefault();
            return;
        }

        // 4. Email
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
            alert('Email không đúng định dạng!');
            emailInput.focus();
            e.preventDefault();
            return;
        }

        // 5. Số điện thoại (nếu có nhập): số 0 + 9 - 10 chữ số
        if (phone !== '' && !/^0\d{9,10}$/.test(phone)) {
            alert('Số điện thoại không hợp lệ (bắt đầu bằng số 0, gồm 10 - 11 chữ số)!');
            phoneInput.focus();
            e.preventDefault();
            return;
        }

        // 6. Mật khẩu & xác nhận mật khẩu
        if (pw.length < 6) {
            alert('Mật khẩu phải có ít nhất 6 ký tự!');
            document.getElementById('password').focus();
            e.preventDefault();
            return;
        }
        if (pw !== cpw) {
            alert('Mật khẩu nhập lại không khớp!');
            document.getElementById('confirm_password').focus();
            e.preventDefault();
            return;
        }

        usernameInput.value = username;
        studentInput.value = studentCode;
        fullNameInput.value = fullName;
        emailInput.value = email;
        phoneInput.value = phone;
    });
</script>

</body>
</html>
