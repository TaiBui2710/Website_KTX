<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /admin/UserServlet. Nhan: userList, keyword. POST action = update | delete --%>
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
        <h3>Danh Sách Tài Khoản Hệ Thống (Users)</h3>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <%-- keyword: Servlet tim theo ho ten / username / MSSV; gioi tinh: loc ngay trong vong lap ben duoi --%>
    <form class="filter-bar" method="get" action="${ctx}/admin/UserServlet">
        <input type="text" class="search-input" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="Tìm theo username, MSSV, họ tên...">
        <select name="gender">
            <option value="">-- Lọc theo giới tính --</option>
            <option value="male" ${param.gender == 'male' ? 'selected' : ''}>Nam (male)</option>
            <option value="female" ${param.gender == 'female' ? 'selected' : ''}>Nữ (female)</option>
        </select>
        <input type="submit" value="Tìm kiếm" class="btn find-btn">
    </form>

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Username</th>
                    <th>MSSV</th>
                    <th>Họ và tên</th>
                    <th>Giới tính</th>
                    <th>Email</th>
                    <th>Số điện thoại</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="u" items="${userList}">
                <c:if test="${empty param.gender or u.gender == param.gender}">
                <tr>
                    <td>${u.id}</td>
                    <td><strong><c:out value="${u.username}" /></strong>
                        <c:if test="${u.admin}"><br><span class="badge badge-available">admin</span></c:if></td>
                    <td><c:out value="${empty u.studentCode ? '—' : u.studentCode}" /></td>
                    <td><c:out value="${u.fullName}" /></td>
                    <td>${u.genderText}</td>
                    <td><c:out value="${u.email}" /></td>
                    <td><c:out value="${u.phone}" /></td>
                    <td class="action-btns">
                        <button type="button" class="btn-sm btn-edit"
                                data-id="${u.id}"
                                data-username="${fn:escapeXml(u.username)}"
                                data-studentcode="${fn:escapeXml(u.studentCode)}"
                                data-fullname="${fn:escapeXml(u.fullName)}"
                                data-gender="${u.gender}"
                                data-email="${fn:escapeXml(u.email)}"
                                data-phone="${fn:escapeXml(u.phone)}"
                                data-address="${fn:escapeXml(u.address)}"
                                onclick="openEditUser(this)">Sửa</button>
                        <%-- admin khong tu xoa minh (UserBO cung chan) --%>
                        <c:if test="${u.id != currentUser.id}">
                            <form method="post" action="${ctx}/admin/UserServlet" style="display:inline"
                                  data-name="${fn:escapeXml(u.username)}"
                                  onsubmit="return confirm('Xóa tài khoản ' + this.dataset.name + '?')">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${u.id}">
                                <input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}">
                                <button type="submit" class="btn-sm btn-delete">Xóa</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
                </c:if>
            </c:forEach>
            <c:if test="${empty userList}">
                <tr><td colspan="8" style="text-align: center;">Không tìm thấy tài khoản nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal-backdrop" id="editUserModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="editUserTitle">Cập Nhật Thông Tin User</h4>
            <button type="button" class="btn-close" onclick="closeModal('editUserModal')">✕</button>
        </div>
        <form id="editUserForm" action="${ctx}/admin/UserServlet" method="POST">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="id" id="user_id">
            <input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}">

            <div class="form-group">
                <label>Tên đăng nhập (Username)</label>
                <input type="text" class="input-readonly" id="user_username" readonly>
            </div>
            <div class="form-group">
                <label>Mã số sinh viên (để trống với tài khoản admin)</label>
                <input type="text" name="studentCode" id="user_student_code" maxlength="20">
            </div>
            <div class="form-group">
                <label>Họ và tên *</label>
                <input type="text" name="fullName" id="user_full_name" maxlength="100" required>
            </div>
            <div class="form-group">
                <label>Giới tính (gender)</label>
                <select name="gender" id="user_gender">
                    <option value="">-- Không xác định --</option>
                    <option value="male">Nam (male)</option>
                    <option value="female">Nữ (female)</option>
                </select>
            </div>
            <div class="form-group">
                <label>Email *</label>
                <input type="email" name="email" id="user_email" maxlength="100" required>
            </div>
            <div class="form-group">
                <label>Số điện thoại (phone)</label>
                <input type="text" name="phone" id="user_phone" maxlength="15">
            </div>
            <div class="form-group">
                <label>Địa chỉ thường trú</label>
                <input type="text" name="address" id="user_address" maxlength="255">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('editUserModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Lưu thay đổi</button>
            </div>
        </form>
    </div>
</div>

<script>
    function closeModal(id) {
        document.getElementById(id).classList.remove('show');
    }

    function openEditUser(btn) {
        const username = btn.dataset.username || '';
        document.getElementById('editUserTitle').innerText = 'Cập Nhật Thông Tin User: ' + username;

        document.getElementById('user_id').value = btn.dataset.id || '';
        document.getElementById('user_username').value = username;
        document.getElementById('user_student_code').value = btn.dataset.studentcode || '';
        document.getElementById('user_full_name').value = btn.dataset.fullname || '';
        document.getElementById('user_gender').value = btn.dataset.gender || '';
        document.getElementById('user_email').value = btn.dataset.email || '';
        document.getElementById('user_phone').value = btn.dataset.phone || '';
        document.getElementById('user_address').value = btn.dataset.address || '';

        document.getElementById('editUserModal').classList.add('show');
    }

    // Kiểm tra định dạng dữ liệu phía client trước khi submit
    document.getElementById('editUserForm').addEventListener('submit', function (e) {
        const studentCodeInput = document.getElementById('user_student_code');
        const fullNameInput = document.getElementById('user_full_name');
        const emailInput = document.getElementById('user_email');
        const phoneInput = document.getElementById('user_phone');

        const studentCode = studentCodeInput.value.trim();
        const fullName = fullNameInput.value.trim();
        const email = emailInput.value.trim();
        const phone = phoneInput.value.trim();

        // 1. Kiểm tra MSSV (nếu có nhập: chỉ chữ/số, tối đa 20 ký tự)
        if (studentCode !== '' && !/^\d{6,20}$/.test(studentCode)) {
            alert('Mã số sinh viên chỉ gồm chữ số (6 - 20 số)!');
            studentCodeInput.focus();
            e.preventDefault();
            return;
        }

        // 2. Kiểm tra Họ và tên
        if (fullName.length < 2 || fullName.length > 100) {
            alert('Họ và tên phải từ 2 đến 100 ký tự!');
            fullNameInput.focus();
            e.preventDefault();
            return;
        }

        // 3. Kiểm tra định dạng Email
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(email)) {
            alert('Email không đúng định dạng!');
            emailInput.focus();
            e.preventDefault();
            return;
        }

        // 4. Kiểm tra định dạng Số điện thoại (nếu có nhập)
        if (phone !== '' && !/^0\d{9,10}$/.test(phone)) {
            alert('Số điện thoại không hợp lệ (bắt đầu bằng số 0, gồm 10 - 11 chữ số)!');
            phoneInput.focus();
            e.preventDefault();
            return;
        }

        studentCodeInput.value = studentCode;
        fullNameInput.value = fullName;
        emailInput.value = email;
        phoneInput.value = phone;
    });

    document.getElementById('editUserModal').addEventListener('click', function (e) {
        if (e.target === this) closeModal('editUserModal');
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeModal('editUserModal');
    });
</script>

</body>
</html>