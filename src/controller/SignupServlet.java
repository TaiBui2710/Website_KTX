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

// trang auth/register.jsp: sinh vien tu tao tai khoan
@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // gom form vao User (giong RegisterServlet cua thay)
        User u = new User();
        u.setUsername(WebUtil.trim(request.getParameter("username")));
        u.setStudentCode(WebUtil.trim(request.getParameter("studentCode")));
        u.setFullName(WebUtil.trim(request.getParameter("fullName")));
        u.setEmail(WebUtil.trim(request.getParameter("email")));
        u.setPhone(WebUtil.trim(request.getParameter("phone")));
        u.setAddress(WebUtil.trim(request.getParameter("address")));
        String gender = WebUtil.trim(request.getParameter("gender"));
        u.setGender(gender.isEmpty() ? null : gender);

        String loi = new UserBO().signup(u, request.getParameter("password"), request.getParameter("confirmPassword"));
        if (loi != null) {
            // sai: quay lai form; JSP dung ${param.xxx} nen cac o da go van con
            request.setAttribute("thongbao", loi);
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }
        WebUtil.redirect(request, response, "/LoginServlet", "ok", "Đăng ký thành công, mời bạn đăng nhập!");
    }
}
