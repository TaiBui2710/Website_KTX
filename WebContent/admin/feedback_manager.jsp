<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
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
        <h3>Góp Ý Của Sinh Viên (Feedbacks)</h3>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <%-- bo loc: status = new | replied | "" (tat ca) --%>
    <div class="filter-bar">
        <a href="${ctx}/admin/FeedbackServlet?status=new" class="btn ${status == 'new' ? 'btn-blue' : ''}">Chưa trả lời</a>
        <a href="${ctx}/admin/FeedbackServlet?status=replied" class="btn ${status == 'replied' ? 'btn-blue' : ''}">Đã trả lời</a>
        <a href="${ctx}/admin/FeedbackServlet?status=" class="btn ${empty status ? 'btn-blue' : ''}">Tất cả</a>
    </div>

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Sinh viên (MSSV)</th>
                    <th>Tiêu đề / Nội dung</th>
                    <th>Gửi lúc</th>
                    <th>Trả lời của Admin</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="f" items="${feedbackList}">
                <tr>
                    <td>${f.id}</td>
                    <td><strong><c:out value="${f.fullName}" /></strong> (<c:out value="${f.studentCode}" />)</td>
                    <td><strong><c:out value="${f.title}" /></strong><br><c:out value="${f.content}" /></td>
                    <td>${f.createdAtText}</td>
                    <td><em><c:out value="${not empty f.reply ? f.reply : '—'}" /></em></td>
                    <td>
                        <c:choose>
                            <c:when test="${f.replied}"><span class="badge badge-available">Đã trả lời</span></c:when>
                            <c:otherwise><span class="badge badge-maintenance">Chưa trả lời</span></c:otherwise>
                        </c:choose>
                        <c:if test="${f.published}"><br><span class="badge badge-available">Công khai</span></c:if>
                    </td>
                    <td class="action-btns">
                        <button type="button" class="btn-sm btn-edit"
                                data-id="${f.id}" data-reply="${fn:escapeXml(f.reply)}"
                                onclick="openReply(this)">Trả lời</button>

                        <%-- cong khai / an: chi gop y da tra loi moi cong khai duoc (FeedbackBO kiem tra) --%>
                        <form method="post" action="${ctx}/admin/FeedbackServlet" style="display:inline">
                            <input type="hidden" name="id" value="${f.id}">
                            <input type="hidden" name="status" value="${fn:escapeXml(status)}">
                            <input type="hidden" name="action" value="${f.published ? 'hide' : 'publish'}">
                            <button type="submit" class="btn-sm btn-edit">${f.published ? 'Ẩn' : 'Công khai'}</button>
                        </form>

                        <form method="post" action="${ctx}/admin/FeedbackServlet" style="display:inline"
                              onsubmit="return confirm('Xóa góp ý #${f.id}?')">
                            <input type="hidden" name="id" value="${f.id}">
                            <input type="hidden" name="status" value="${fn:escapeXml(status)}">
                            <input type="hidden" name="action" value="delete">
                            <button type="submit" class="btn-sm btn-delete">Xóa</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty feedbackList}">
                <tr><td colspan="7" style="text-align:center;">Không có góp ý nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal-backdrop" id="replyModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="replyTitle">Trả Lời Góp Ý</h4>
            <button type="button" class="btn-close" onclick="closeModal('replyModal')">✕</button>
        </div>
        <form method="post" action="${ctx}/admin/FeedbackServlet">
            <input type="hidden" name="action" value="reply">
            <input type="hidden" name="id" id="reply_id">
            <input type="hidden" name="status" value="${fn:escapeXml(status)}">
            <div class="form-group">
                <label>Nội dung trả lời *</label>
                <textarea name="reply" id="reply_text" rows="4" maxlength="1000" required></textarea>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('replyModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Gửi trả lời</button>
            </div>
        </form>
    </div>
</div>

<script>
    function closeModal(id) { document.getElementById(id).classList.remove('show'); }

    function openReply(btn) {
        document.getElementById('replyTitle').innerText = 'Trả Lời Góp Ý #' + btn.dataset.id;
        document.getElementById('reply_id').value = btn.dataset.id;
        document.getElementById('reply_text').value = btn.dataset.reply || '';
        document.getElementById('replyModal').classList.add('show');
    }
</script>

</body>
</html>
