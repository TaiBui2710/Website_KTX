package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bo.FeedbackBO;
import model.bo.PostBO;
import util.WebUtil;

// trang guest/home.jsp (mo trong iframe cua index_guest.html va index_user.jsp)
@WebServlet("/HomeServlet")
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String category = WebUtil.trim(request.getParameter("category"));   // "" = tat ca (tru bieu mau)
        request.setAttribute("category", category);
        request.setAttribute("postList", new PostBO().getPublishedPosts(category));
        request.setAttribute("feedbackList", new FeedbackBO().getPublishedFeedbacks());
        request.getRequestDispatcher("/guest/home.jsp").forward(request, response);
    }
}
