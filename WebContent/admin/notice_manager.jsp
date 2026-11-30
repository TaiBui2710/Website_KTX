<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /admin/PostServlet. Nhan: postList (tin tuc, thong bao, noi quy - khong co bieu mau). POST action = save | delete --%>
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
        <h3>Quản Lý Thông Báo, Tin Tức & Nội Quy (Posts)</h3>
        <button type="button" class="btn btn-blue" onclick="openAddPost()">+ Thêm mới</button>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <%-- loc chuyen muc ngay trong vong lap ben duoi --%>
    <form class="filter-bar" method="get" action="${ctx}/admin/PostServlet">
        <select name="category">
            <option value="">-- Tất cả chuyên mục --</option>
            <option value="notice" ${param.category == 'notice' ? 'selected' : ''}>Thông báo (notice)</option>
            <option value="news" ${param.category == 'news' ? 'selected' : ''}>Tin tức (news)</option>
            <option value="rule" ${param.category == 'rule' ? 'selected' : ''}>Nội quy (rule)</option>
        </select>
        <input type="submit" value="Lọc" class="btn find-btn">
    </form>

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Chuyên mục</th>
                    <th>Tiêu đề</th>
                    <th>Trạng thái hiển thị</th>
                    <th>Ngày tạo</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="p" items="${postList}">
                <c:if test="${empty param.category or p.category == param.category}">
                <tr>
                    <td>${p.id}</td>
                    <td><strong>${p.categoryLabel}</strong></td>
                    <td><c:out value="${p.title}" /></td>
                    <td>
                        <c:choose>
                            <c:when test="${p.published}"><span class="badge badge-available">Công khai</span></c:when>
                            <c:otherwise><span class="badge badge-maintenance">Bản nháp</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>${p.createdAtText}</td>
                    <td class="action-btns">
                        <button type="button" class="btn-sm btn-edit"
                                data-id="${p.id}"
                                data-title="${fn:escapeXml(p.title)}"
                                data-category="${p.category}"
                                data-content="${fn:escapeXml(p.content)}"
                                data-published="${p.published}"
                                onclick="openEditPost(this)">Sửa</button>
                        <form method="post" action="${ctx}/admin/PostServlet" style="display:inline"
                              onsubmit="return confirm('Xóa mục này?')">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="${p.id}">
                            <button type="submit" class="btn-sm btn-delete">Xóa</button>
                        </form>
                    </td>
                </tr>
                </c:if>
            </c:forEach>
            <c:if test="${empty postList}">
                <tr><td colspan="6" style="text-align: center;">Chưa có bài viết nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal-backdrop" id="postModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="postModalTitle">Thêm Bài Viết Mới</h4>
            <button type="button" class="btn-close" onclick="closeModal('postModal')">✕</button>
        </div>
        <form id="postForm" method="POST" action="${ctx}/admin/PostServlet">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" id="post_id">   <%-- rong = them moi --%>

            <div class="form-group">
                <label>Tiêu đề (title) *</label>
                <input type="text" name="title" id="post_title" maxlength="200" required>
            </div>
            <div class="form-group">
                <label>Chuyên mục (category) *</label>
                <select name="category" id="post_category" required>
                    <option value="notice">Thông báo (notice)</option>
                    <option value="news">Tin tức (news)</option>
                    <option value="rule">Nội quy (rule)</option>
                </select>
            </div>
            <div class="form-group">
                <label>Nội dung chi tiết (content) *</label>
                <textarea name="content" id="post_content" rows="5" required></textarea>
            </div>
            <div class="form-group">
                <label>
                    <input type="checkbox" name="published" id="post_published" value="on" checked style="width: auto; margin-right: 6px;">
                    Xuất bản công khai cho Guest xem
                </label>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('postModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Lưu lại</button>
            </div>
        </form>
    </div>
</div>

<script>
    function closeModal(id) {
        document.getElementById(id).classList.remove('show');
    }

    function openAddPost() {
        document.getElementById('postModalTitle').innerText = 'Thêm Bài Viết Mới';
        document.getElementById('postForm').reset();
        document.getElementById('post_id').value = '';
        document.getElementById('post_published').checked = true;
        document.getElementById('postModal').classList.add('show');
    }

    function openEditPost(btn) {
        document.getElementById('postModalTitle').innerText = 'Sửa Bài Viết';
        document.getElementById('post_id').value = btn.dataset.id || '';
        document.getElementById('post_title').value = btn.dataset.title || '';
        document.getElementById('post_category').value = btn.dataset.category || 'notice';
        document.getElementById('post_content').value = btn.dataset.content || '';
        document.getElementById('post_published').checked = (btn.dataset.published === 'true');
        document.getElementById('postModal').classList.add('show');
    }

    // Kiểm tra định dạng dữ liệu phía client trước khi gửi form
    document.getElementById('postForm').addEventListener('submit', function (e) {
        const titleInput = document.getElementById('post_title');
        const contentInput = document.getElementById('post_content');
        const categorySelect = document.getElementById('post_category');

        const title = titleInput.value.trim();
        const content = contentInput.value.trim();

        if (title.length < 5 || title.length > 200) {
            alert('Tiêu đề phải từ 5 đến 200 ký tự (không tính khoảng trắng thừa)!');
            titleInput.focus();
            e.preventDefault();
            return;
        }

        if (!['notice', 'news', 'rule'].includes(categorySelect.value)) {
            alert('Chuyên mục không hợp lệ!');
            categorySelect.focus();
            e.preventDefault();
            return;
        }

        if (content.length < 10) {
            alert('Nội dung chi tiết phải có ít nhất 10 ký tự!');
            contentInput.focus();
            e.preventDefault();
            return;
        }

        titleInput.value = title;
        contentInput.value = content;
    });

    document.getElementById('postModal').addEventListener('click', function (e) {
        if (e.target === this) closeModal('postModal');
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeModal('postModal');
    });
</script>

</body>
</html>