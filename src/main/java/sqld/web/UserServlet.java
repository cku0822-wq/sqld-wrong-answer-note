package sqld.web;

import sqld.model.UserDAO;
import sqld.model.UserDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/user")
public class UserServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO dao = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("logout".equals(action)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate(); // 세션 무효화 (로그아웃)
            }
            resp.sendRedirect(req.getContextPath() + "/sqld/login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String action = req.getParameter("action");

        if ("join".equals(action)) {
            UserDTO dto = new UserDTO();
            dto.setId(req.getParameter("id"));
            dto.setPassword(req.getParameter("password"));
            dto.setName(req.getParameter("name"));

            if (dao.insertUser(dto)) {
                resp.sendRedirect(req.getContextPath() + "/sqld/login.jsp?msg=success");
            } else {
                req.setAttribute("error", "이미 존재하는 ID이거나 가입에 실패했습니다.");
                req.getRequestDispatcher("/sqld/join.jsp").forward(req, resp);
            }
            
        } else if ("login".equals(action)) {
            String id = req.getParameter("id");
            String password = req.getParameter("password");

            UserDTO loginUser = dao.loginCheck(id, password);

            if (loginUser != null) {
                HttpSession session = req.getSession();
                session.setAttribute("loginUser", loginUser); // 세션에 바인딩
                resp.sendRedirect(req.getContextPath() + "/wrong"); // 오답목록 메인으로 이동
            } else {
                req.setAttribute("error", "아이디 또는 비밀번호가 일치하지 않습니다.");
                req.getRequestDispatcher("/sqld/login.jsp").forward(req, resp);
            }
        }
    }
}