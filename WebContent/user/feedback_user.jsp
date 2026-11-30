<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Mo qua /user/FeedbackServlet. Nhan: feedbackList (gop y cua chinh minh).
     Gui loi -> Servlet goi lai doGet (forward) nen ${param.title}, ${param.content} van con chu da go --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/guest.css">
</head>
<body>
    <section class="section-padding">
        <div class="container feedback-container">
            <h2 class="section-title">Gửi Phản Hồi & Góp Ý</h2>
            <p class="feedback-subtitle">
                Mọi ý kiến đóng góp về cơ sở vật chất, thái độ phục vụ hoặc thắc mắc về thủ tục xin gửi về Ban Quản Lý.
            </p>

            <jsp:include page="/layouts/message.jsp" />

            <form id="feedbackForm" action="${ctx}/user/FeedbackServlet" method="POST"
                  style="background: var(--bg-light); padding: 30px; border-radius: 8px; border: 1px solid var(--border-color);">
                <input type="hidden" name="action" value="send">
                <div style="margin-bottom: 15px;">
                    <label style="display: block; font-weight: 600; margin-bottom: 5px;">Tiêu đề / Chủ đề góp ý *</label>
                    <input type="text" name="title" id="fb_title" maxlength="200" required
                           value="${fn:escapeXml(param.title)}"
                           placeholder="VD: Góp ý về hệ thống Wifi khu B..."
                           style="width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px;">
                </div>
                <div style="margin-bottom: 20px;">
                    <label style="display: block; font-weight: 600; margin-bottom: 5px;">Nội dung góp ý *</label>
                    <textarea name="content" id="fb_content" rows="5" maxlength="1000" required
                              placeholder="Nhập nội dung phản hồi chi tiết..."
                              style="width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px;"><c:out value="${param.content}" /></textarea>
                </div>
                <button type="submit" class="btn btn-blue" style="width: 100%;">Gửi Phản Hồi</button>
            </form>

            <!-- GÓP Ý ĐÃ GỬI + TRẢ LỜI CỦA BAN QUẢN LÝ -->
            <h3 style="margin: 35px 0 15px;">Góp ý của tôi</h3>
            <div class="feedback-list">
                <c:forEach var="f" items="${feedbackList}">
                    <div class="feedback-card">
                        <div class="feedback-header">
                            <strong class="feedback-author"><c:out value="${f.title}" /></strong>
                            <span class="feedback-date">${f.createdAtText}</span>
                        </div>
                        <p class="feedback-content"><c:out value="${f.content}" /></p>
                        <c:choose>
                            <c:when test="${f.replied}">
                                <p class="feedback-content" style="color: #166534;">
                                    <em>Ban quản lý (${f.repliedAtText}): <c:out value="${f.reply}" /></em>
                                </p>
                            </c:when>
                            <c:otherwise>
                                <form method="post" action="${ctx}/user/FeedbackServlet" style="margin-top: 8px;"
                                      onsubmit="return confirm('Xóa góp ý này?')">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${f.id}">
                                    <small>Đang chờ trả lời · </small>
                                    <button type="submit" class="btn">Xóa</button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:forEach>
                <c:if test="${empty feedbackList}">
                    <p class="feedback-content">Bạn chưa gửi góp ý nào.</p>
                </c:if>
            </div>
        </div>
    </section>

    <script>
        document.getElementById('feedbackForm').addEventListener('submit', function (e) {
            const titleInput = document.getElementById('fb_title');
            const contentInput = document.getElementById('fb_content');
            const title = titleInput.value.trim();
            const content = contentInput.value.trim();

            if (title.length < 5 || title.length > 200) {
                alert('Tiêu đề góp ý phải từ 5 đến 200 ký tự (không tính khoảng trắng thừa)!');
                titleInput.focus();
                e.preventDefault();
                return;
            }
            if (content.length < 10) {
                alert('Nội dung góp ý phải có ít nhất 10 ký tự!');
                contentInput.focus();
                e.preventDefault();
                return;
            }
            titleInput.value = title;
            contentInput.value = content;
        });
    </script>
</body>
</html>
