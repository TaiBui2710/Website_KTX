<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /admin/PostServlet?type=form. Nhan: postList (chi bieu mau). Luu = POST multipart action=save, category=form --%>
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
        <h3>Quản Lý Kho Form Mẫu Đơn (PDF / Word)</h3>
        <button type="button" class="btn btn-blue" onclick="openAddForm()">+ Thêm mẫu đơn</button>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Tên biểu mẫu</th>
                    <th>Mô tả đối tượng áp dụng</th>
                    <th>File đính kèm</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="p" items="${postList}">
                <tr>
                    <td>${p.id}</td>
                    <td><strong><c:out value="${p.title}" /></strong>
                        <c:if test="${not p.published}"><br><span class="badge badge-maintenance">Đang ẩn</span></c:if></td>
                    <td><c:out value="${p.content}" /></td>
                    <td>
                        <c:if test="${not empty p.fileUrl}">
                            <a href="${ctx}/${p.fileUrl}" target="_blank" class="pdf-link">Xem file ↗</a>
                        </c:if>
                    </td>
                    <td class="action-btns">
                        <button type="button" class="btn-sm btn-edit"
                                data-id="${p.id}"
                                data-title="${fn:escapeXml(p.title)}"
                                data-desc="${fn:escapeXml(p.content)}"
                                onclick="openEditForm(this)">Sửa</button>
                        <form method="post" action="${ctx}/admin/PostServlet" style="display:inline"
                              onsubmit="return confirm('Xóa mẫu đơn này?')">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="type" value="form">
                            <input type="hidden" name="id" value="${p.id}">
                            <button type="submit" class="btn-sm btn-delete">Xóa</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty postList}">
                <tr><td colspan="5" style="text-align: center;">Chưa có biểu mẫu nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal-backdrop" id="formModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="formModalTitle">Thêm Mẫu Đơn Mới</h4>
            <button type="button" class="btn-close" onclick="closeModal('formModal')">✕</button>
        </div>
        <form id="pdfForm" method="POST" enctype="multipart/form-data" action="${ctx}/admin/PostServlet">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="category" value="form">
            <input type="hidden" name="published" value="on">
            <input type="hidden" name="id" id="form_id">   <%-- rong = them moi --%>

            <div class="form-group">
                <label>Tên mẫu đơn *</label>
                <input type="text" name="title" id="form_title" maxlength="200" placeholder="VD: Đơn xin gia hạn lưu trú" required>
            </div>
            <div class="form-group">
                <label>Mô tả ngắn gọn *</label>
                <textarea name="content" id="form_desc" rows="3" required></textarea>
            </div>
            <div class="form-group">
                <label>File mẫu đơn (.pdf, .doc, .docx - tối đa 5MB) <small id="fileHint"></small></label>
                <input type="file" name="file" id="form_file" accept=".pdf,.doc,.docx">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('formModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Lưu mẫu đơn</button>
            </div>
        </form>
    </div>
</div>

<script>
    function closeModal(id) {
        document.getElementById(id).classList.remove('show');
    }

    function openAddForm() {
        document.getElementById('formModalTitle').innerText = 'Thêm Mẫu Đơn Mới';
        const form = document.getElementById('pdfForm');
        form.reset();
        document.getElementById('form_id').value = '';
        document.getElementById('form_file').required = true;
        document.getElementById('fileHint').innerText = '*';
        document.getElementById('formModal').classList.add('show');
    }

    function openEditForm(btn) {
        document.getElementById('formModalTitle').innerText = 'Cập Nhật Mẫu Đơn';
        const form = document.getElementById('pdfForm');

        document.getElementById('form_id').value = btn.dataset.id || '';
        document.getElementById('form_title').value = btn.dataset.title || '';
        document.getElementById('form_desc').value = btn.dataset.desc || '';

        document.getElementById('form_file').value = '';
        document.getElementById('form_file').required = false;
        document.getElementById('fileHint').innerText = '(bỏ trống = giữ file cũ)';

        document.getElementById('formModal').classList.add('show');
    }

    // Kiểm tra định dạng và dung lượng file (khớp PostBO + @MultipartConfig 5MB)
    document.getElementById('form_file').addEventListener('change', function () {
        const file = this.files[0];
        if (!file) return;

        if (!/\.(pdf|docx?)$/i.test(file.name)) {
            alert('Chỉ nhận file .pdf, .doc, .docx!');
            this.value = '';
            return;
        }

        if (file.size > 5 * 1024 * 1024) {
            alert('Dung lượng file không được vượt quá 5MB!');
            this.value = '';
        }
    });

    // Kiểm tra định dạng chữ trước khi submit
    document.getElementById('pdfForm').addEventListener('submit', function (e) {
        const titleInput = document.getElementById('form_title');
        const descInput = document.getElementById('form_desc');

        const title = titleInput.value.trim();
        const desc = descInput.value.trim();

        if (title.length < 5 || title.length > 200) {
            alert('Tên mẫu đơn phải từ 5 đến 200 ký tự (không tính khoảng trắng thừa)!');
            titleInput.focus();
            e.preventDefault();
            return;
        }

        if (desc.length < 5) {
            alert('Mô tả ngắn gọn phải có ít nhất 5 ký tự!');
            descInput.focus();
            e.preventDefault();
            return;
        }

        titleInput.value = title;
        descInput.value = desc;
    });

    document.getElementById('formModal').addEventListener('click', function (e) {
        if (e.target === this) closeModal('formModal');
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeModal('formModal');
    });
</script>

</body>
</html>