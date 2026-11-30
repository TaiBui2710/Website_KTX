package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bo.RequestBO;
import util.WebUtil;

// bang "Yeu cau" nam chung trang admin/register_manager.jsp -> GET chuyen ve AdminRegistrationServlet
@WebServlet("/admin/RequestServlet")
public class AdminRequestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        WebUtil.redirect(request, response, "/admin/RegistrationServlet", null, null);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestBO requestBO = new RequestBO();
        String action = WebUtil.trim(request.getParameter("action"));
        int id = WebUtil.toInt(request.getParameter("id"));
        String adminNote = WebUtil.trim(request.getParameter("adminNote"));

        String loi;
        if (action.equals("approve")) loi = requestBO.approve(id, adminNote);
        else if (action.equals("reject")) loi = requestBO.reject(id, adminNote);
        else loi = "Thao tác không hợp lệ!";

        if (loi == null) WebUtil.redirect(request, response, "/admin/RegistrationServlet", "ok", "Đã xử lý yêu cầu #" + id);
        else WebUtil.redirect(request, response, "/admin/RegistrationServlet", "loi", loi);
    }
}
