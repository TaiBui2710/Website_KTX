package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import model.bean.Post;
import model.bean.User;
import model.bo.PostBO;
import util.UploadUtil;
import util.WebUtil;

// 2 trang dung chung 1 Servlet:
//   /admin/PostServlet            -> admin/notice_manager.jsp (tin tuc, thong bao, noi quy)
//   /admin/PostServlet?type=form  -> admin/form_manager.jsp   (bieu mau, co upload file)
// them / sua lam trong hop thoai (modal) cua chinh trang danh sach
@WebServlet("/admin/PostServlet")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)   // file toi da 5MB
public class AdminPostServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        boolean form = "form".equals(request.getParameter("type"));
        request.setAttribute("postList", new PostBO().getPostsForAdmin(form));
        request.getRequestDispatcher(form ? "/admin/form_manager.jsp" : "/admin/notice_manager.jsp")
               .forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        PostBO postBO = new PostBO();

        // 1. doc o chon file - CHI khi form la multipart (form Thong bao khong co o file)
        Part part = null;
        String contentType = request.getContentType();
        if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
            try {
                part = request.getPart("file");
            } catch (Exception e) {                                     // file qua 5MB
                WebUtil.redirect(request, response, "/admin/PostServlet?type=form", "loi", "File tải lên tối đa 5MB!");
                return;
            }
        }

        String action = WebUtil.trim(request.getParameter("action"));
        String back = "form".equals(request.getParameter("category")) || "form".equals(request.getParameter("type"))
                    ? "/admin/PostServlet?type=form" : "/admin/PostServlet";

        if (action.equals("delete")) {
            String loi = postBO.deletePost(WebUtil.toInt(request.getParameter("id")));
            if (loi == null) WebUtil.redirect(request, response, back, "ok", "Đã xóa!");
            else WebUtil.redirect(request, response, back, "loi", loi);
            return;
        }

        // 2. gom du lieu form vao Post
        User user = (User) request.getAttribute("currentUser");
        Post post = new Post();
        post.setId(WebUtil.toInt(request.getParameter("id")));          // input hidden, 0 / rong = them moi
        post.setTitle(WebUtil.trim(request.getParameter("title")));
        post.setContent(WebUtil.trim(request.getParameter("content")));
        post.setCategory(WebUtil.trim(request.getParameter("category")));
        post.setPublished(request.getParameter("published") != null);  // checkbox: co tick moi gui len
        post.setAuthorId(user.getId());
        String fileName = UploadUtil.getFileName(part);                  // "" = khong chon file moi

        // 3. kiem tra truoc -> dung moi luu file -> roi moi ghi CSDL
        String loi = postBO.checkPost(post, fileName);
        if (loi == null && !fileName.isEmpty()) {
            String newName = UploadUtil.save(part, getServletContext().getRealPath("/uploads/forms"));
            if (newName == null) loi = "Lưu file thất bại, vui lòng thử lại!";
            else post.setFileUrl("uploads/forms/" + newName);
        }
        if (loi == null) loi = postBO.savePost(post);

        if (loi == null) WebUtil.redirect(request, response, back, "ok",
                (post.getId() == 0 ? "Đã thêm: " : "Đã cập nhật: ") + post.getTitle());
        else WebUtil.redirect(request, response, back, "loi", loi);
    }
}
