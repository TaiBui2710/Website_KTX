<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%-- Thong bao dung chung cho moi trang. Cach chen:  <jsp:include page="/layouts/message.jsp" />
     - Servlet FORWARD kem loi : request.setAttribute("thongbao", "...")      -> chu do
     - Servlet REDIRECT        : ?loai=ok|loi&thongbao=... (WebUtil.redirect) -> ok = xanh, loi = do --%>
<c:set var="tb" value="${not empty requestScope.thongbao ? requestScope.thongbao : param.thongbao}" />
<c:set var="thanhCong" value="${empty requestScope.thongbao and param.loai == 'ok'}" />
<c:if test="${not empty tb}">
    <div style="padding:10px 14px; border-radius:6px; margin-bottom:15px;
                ${thanhCong ? 'background:#dcfce7; color:#166534;' : 'background:#fee2e2; color:#991b1b;'}">
        <c:out value="${tb}" />
    </div>
</c:if>
