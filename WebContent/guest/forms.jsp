<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/guest.css">
</head>
<body>
    <section class="section-padding">
        <div class="container">
            <h2 class="section-title">Hệ Thống Biểu Mẫu Dành Cho Sinh Viên</h2>
            <p style="text-align: center; color: var(--text-gray); margin-bottom: 30px;">
                Nhấn vào từng biểu mẫu bên dưới để tải về (PDF / Word), điền thông tin và nộp tại văn phòng KTX.
            </p>

            <div class="form-list">
                <%-- Hiển thị danh sách động từ Servlet nếu có formList --%>
                <c:forEach var="f" items="${formList}" varStatus="loop">
                    <div class="form-list-item">
                        <div>
                            <h4 style="color: var(--primary-blue); margin-bottom: 5px;">${loop.index + 1}. <c:out value="${f.title}" /></h4>
                            <p style="font-size: 13px; color: var(--text-gray);"><c:out value="${f.content}" /></p>
                        </div>
                        <a href="${pageContext.request.contextPath}/${f.fileUrl}" target="_blank" class="btn btn-blue">Tải về ↗</a>
                    </div>
                </c:forEach>

                <c:if test="${empty formList}">
                    <p style="text-align: center;">Chưa có biểu mẫu nào.</p>
                </c:if>
            </div>
        </div>
    </section>
</body>
</html>