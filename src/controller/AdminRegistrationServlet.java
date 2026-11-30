package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bo.RegistrationBO;
import model.bo.RequestBO;
import util.WebUtil;

// trang admin/register_manager.jsp: 1 trang co 2 bang (don dang ky + yeu cau)
//   GET  -> lay ca 2 danh sach
//   POST -> xu ly DON (action = approve | reject | cancel); yeu cau thi form gui sang /admin/RequestServlet
@WebServlet("/admin/RegistrationServlet")
public class AdminRegistrationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // bo loc rieng cho tung bang; "" = tat ca
        String status = WebUtil.trim(request.getParameter("status"));
        String requestStatus = WebUtil.trim(request.getParameter("requestStatus"));
        request.setAttribute("status", status);
        request.setAttribute("requestStatus", requestStatus);
        request.setAttribute("registrationList", new RegistrationBO().getRegistrationList(status));
        request.setAttribute("requestList", new RequestBO().getRequestList(requestStatus));
        request.getRequestDispatcher("/admin/register_manager.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RegistrationBO registrationBO = new RegistrationBO();
        String action = WebUtil.trim(request.getParameter("action"));
        int id = WebUtil.toInt(request.getParameter("id"));
        String adminNote = WebUtil.trim(request.getParameter("adminNote"));

        String loi;
        String thanhcong;
        if (action.equals("approve")) {
            loi = registrationBO.approve(id,
                    WebUtil.toDate(request.getParameter("checkInDate")),
                    WebUtil.toDate(request.getParameter("checkOutDate")),
                    adminNote);
            thanhcong = "Đã duyệt đơn #" + id;
        } else if (action.equals("reject")) {
            loi = registrationBO.reject(id, adminNote);
            thanhcong = "Đã từ chối đơn #" + id;
        } else if (action.equals("cancel")) {
            loi = registrationBO.cancelByAdmin(id, adminNote);
            thanhcong = "Đã hủy đơn #" + id;
        } else {
            loi = "Thao tác không hợp lệ!";
            thanhcong = null;
        }

        if (loi == null) WebUtil.redirect(request, response, "/admin/RegistrationServlet", "ok", thanhcong);
        else WebUtil.redirect(request, response, "/admin/RegistrationServlet", "loi", loi);
    }
}
