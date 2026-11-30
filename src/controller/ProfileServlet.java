package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bean.User;
import model.bo.UserBO;
import util.WebUtil;

// ho so ca nhan dung chung cho sinh vien va admin (nam trong /account/* -> qua AuthFilter)
@WebServlet("/account/ProfileServlet")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getAttribute("currentUser");
        String jsp = user.isAdmin() ? "/admin/profile_admin.jsp" : "/user/profile_user.jsp";
        request.getRequestDispatcher(jsp).forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        UserBO userBO = new UserBO();
        User current = (User) request.getAttribute("currentUser");

        // 1. sua thong tin
        User form = new User();
        form.setFullName(WebUtil.trim(request.getParameter("fullName")));
        form.setEmail(WebUtil.trim(request.getParameter("email")));
        form.setPhone(WebUtil.trim(request.getParameter("phone")));
        form.setAddress(WebUtil.trim(request.getParameter("address")));
        String gender = WebUtil.trim(request.getParameter("gender"));
        form.setGender(gender.isEmpty() ? null : gender);
        String loi = userBO.updateProfile(current, form);

        // 2. doi mat khau: chi khi o "mat khau moi" co nhap
        String newPassword = WebUtil.trim(request.getParameter("newPassword"));
        if (loi == null && !newPassword.isEmpty()) {
            loi = userBO.changePassword(current, WebUtil.trim(request.getParameter("oldPassword")),
                    newPassword, WebUtil.trim(request.getParameter("confirmPassword")));
        }

        if (loi == null) WebUtil.redirect(request, response, "/account/ProfileServlet", "ok", "Đã lưu thông tin cá nhân!");
        else WebUtil.redirect(request, response, "/account/ProfileServlet", "loi", loi);
    }
}
