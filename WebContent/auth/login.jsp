<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /LoginServlet (khong mo thang file nay) --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng Nhập - Ký Túc Xá Bách Khoa</title>
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/auth.css">
</head>
<body>

<div class="auth-container">
    <div class="auth-header">
        <img src="${ctx}/assets/images/logo-bk.png" alt="Logo Đại học Bách Khoa">
        <h2>Đăng Nhập Hệ Thống</h2>
        <p>Cổng thông tin Ký túc xá Sinh viên</p>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <form id="loginForm" action="${ctx}/LoginServlet" method="POST">
        <div class="auth-group">
            <label for="username">Tên đăng nhập (Username) *</label>
            <input type="text" id="username" name="username" maxlength="50"
                   value="${fn:escapeXml(param.username)}" placeholder="VD: sv001 hoặc admin" required>
        </div>

        <div class="auth-group">
            <label for="password">Mật khẩu *</label>
            <input type="password" id="password" name="password" placeholder="Nhập mật khẩu..." required>
        </div>

        <button type="submit" class="btn btn-blue btn-auth">Đăng nhập</button>
    </form>

    <div class="auth-links">
        <span>Chưa có tài khoản sinh viên? <a href="${ctx}/SignupServlet">Đăng ký ngay</a></span>
        <a href="${ctx}/guest/index_guest.html" class="back-home">← Quay lại trang chủ (Guest)</a>
    </div>
</div>

<script>
    // phien dang nhap het han -> AuthFilter day ve trang nay ngay trong iframe: mo ra toan cua so
    if (window.top !== window.self) window.top.location.href = window.location.href;

    document.getElementById('loginForm').addEventListener('submit', function (e) {
        const usernameInput = document.getElementById('username');
        const passwordInput = document.getElementById('password');

        const username = usernameInput.value.trim();
        if (username === '') {
            alert('Vui lòng nhập tên đăng nhập!');
            usernameInput.focus();
            e.preventDefault();
            return;
        }
        if (passwordInput.value === '') {
            alert('Vui lòng nhập mật khẩu!');
            passwordInput.focus();
            e.preventDefault();
            return;
        }
        usernameInput.value = username;
    });
</script>

</body>
</html>
