package controller;

import java.io.IOException;
import java.net.URLEncoder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bean.User;
import model.bo.UserBO;
import util.WebUtil;

// trang admin/user_manager.jsp
@WebServlet("/admin/UserServlet")
public class AdminUserServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = WebUtil.trim(request.getParameter("keyword"));
        request.setAttribute("keyword", keyword);
        request.setAttribute("userList", new UserBO().getUserList(keyword));
        request.getRequestDispatcher("/admin/user_manager.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        UserBO userBO = new UserBO();
        User admin = (User) request.getAttribute("currentUser");
        String action = WebUtil.trim(request.getParameter("action"));
        int id = WebUtil.toInt(request.getParameter("id"));
        String back = "/admin/UserServlet?keyword="
                    + URLEncoder.encode(WebUtil.trim(request.getParameter("keyword")), "UTF-8");

        String loi;
        if (action.equals("update")) {
            User form = new User();
            form.setId(id);
            form.setStudentCode(WebUtil.trim(request.getParameter("studentCode")));
            form.setFullName(WebUtil.trim(request.getParameter("fullName")));
            form.setEmail(WebUtil.trim(request.getParameter("email")));
            form.setPhone(WebUtil.trim(request.getParameter("phone")));
            String address = request.getParameter("address");            // form khong co o nay -> null -> giu nguyen
            form.setAddress(address == null ? null : address.trim());
            String gender = WebUtil.trim(request.getParameter("gender"));
            form.setGender(gender.isEmpty() ? null : gender);
            loi = userBO.updateUserByAdmin(form);
        } else if (action.equals("delete")) {
            loi = userBO.deleteUser(admin, id);
        } else if (action.equals("role")) {
            loi = userBO.changeRole(admin, id, WebUtil.trim(request.getParameter("role")));
        } else {
            loi = "Thao tác không hợp lệ!";
        }

        if (loi == null) WebUtil.redirect(request, response, back, "ok", "Đã cập nhật tài khoản #" + id);
        else WebUtil.redirect(request, response, back, "loi", loi);
    }
}
