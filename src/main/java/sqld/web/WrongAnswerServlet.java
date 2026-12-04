package sqld.web;

import sqld.model.UserDTO;
import sqld.model.WrongAnswerDAO;
import sqld.model.WrongAnswerDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@WebServlet("/wrong")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, 
    maxFileSize = 1024 * 1024 * 10,      
    maxRequestSize = 1024 * 1024 * 50    
)
public class WrongAnswerServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final WrongAnswerDAO dao = new WrongAnswerDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        UserDTO loginUser = (UserDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            resp.sendRedirect(req.getContextPath() + "/sqld/login.jsp");
            return;
        }
        String userId = loginUser.getId();

        String action = req.getParameter("action");
        
        // 1. 학습 통계 화면 요청 처리
        if ("stats".equals(action)) {
            List<String> statsList = new ArrayList<>();
            String sql = "SELECT unit_id, COUNT(id) AS cnt FROM wrong_answer WHERE user_id = ? GROUP BY unit_id";
            try (java.sql.Connection conn = java.sql.DriverManager.getConnection("jdbc:mysql://localhost:3306/sqld_project?serverTimezone=Asia/Seoul", "root", "YOUR_DB_PASSWORD");
                 java.sql.PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, userId);
                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int unitId = rs.getInt("unit_id");
                        int count = rs.getInt("cnt");
                        String subjectName = (unitId == 1) ? "제1과목 데이터 모델링의 이해" : "제2과목 SQL 기본 및 활용";
                        statsList.add(subjectName + " : " + count + "개");
                    }
                }
            } catch (java.sql.SQLException e) {
                e.printStackTrace();
            }
            req.setAttribute("stats", statsList); 
            req.getRequestDispatcher("/sqld/wrongStats.jsp").forward(req, resp);
            return;
        } 
        // 2. 일반 CBT 퀴즈 풀이 화면 요청 처리 (전체 랜덤 셔플)
        else if ("cbt".equals(action)) {
            List<WrongAnswerDTO> cbtList = dao.findAll(userId);
            Collections.shuffle(cbtList); 
            req.setAttribute("list", cbtList); 
            req.getRequestDispatcher("/sqld/wrongCbt.jsp").forward(req, resp);
            return;
        }
        // 3. 실전 모의고사 화면 요청 처리 (1과목 10개, 2과목 40개 고정 추출 아키텍처)
        else if ("mockExam".equals(action)) {
            List<WrongAnswerDTO> examPaper = new ArrayList<>();
            String sql = "(SELECT * FROM wrong_answer WHERE user_id = ? AND unit_id = 1 ORDER BY RAND() LIMIT 10) "
                       + "UNION ALL "
                       + "(SELECT * FROM wrong_answer WHERE user_id = ? AND unit_id = 2 ORDER BY RAND() LIMIT 40)";
            
            try (java.sql.Connection conn = java.sql.DriverManager.getConnection("jdbc:mysql://localhost:3306/sqld_project?serverTimezone=Asia/Seoul", "root", "YOUR_DB_PASSWORD");
                 java.sql.PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, userId);
                ps.setString(2, userId);
                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        WrongAnswerDTO w = new WrongAnswerDTO();
                        w.setId(rs.getInt("id"));
                        w.setUnitId(rs.getInt("unit_id"));
                        w.setProblemSummary(rs.getString("problem_summary"));
                        w.setMyAnswer(rs.getString("my_answer"));
                        w.setCorrectAnswer(rs.getString("correct_answer"));
                        w.setExplanation(rs.getString("explanation"));
                        w.setImportance(rs.getInt("importance"));
                        examPaper.add(w);
                    }
                }
            } catch (java.sql.SQLException e) {
                e.printStackTrace();
            }
            req.setAttribute("examList", examPaper); 
            req.getRequestDispatcher("/sqld/wrongMockExam.jsp").forward(req, resp);
            return;
        }
        // 🌟 [추가완료] 4. 특정 문제 상세보기 요청 처리分枝 (URL 터짐 방지 핵심)
        else if ("detail".equals(action)) {
            int id = parseInt(req.getParameter("id"), -1);
            if (id > 0) {
                WrongAnswerDTO w = dao.findById(id);
                if (w != null) {
                    req.setAttribute("wrong", w); // 데이터를 request 영역에 바인딩
                    req.getRequestDispatcher("/sqld/wrongDetail.jsp").forward(req, resp);
                    return;
                }
            }
            // ID가 올바르지 않거나 데이터가 없으면 다시 리스트 메인으로 복귀 방어
            resp.sendRedirect(req.getContextPath() + "/wrong");
            return;
        }
        
        // 기본 분기: 오답 목록 메인 화면 출력
        forwardList(req, resp, null, userId);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        UserDTO loginUser = (UserDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            resp.sendRedirect(req.getContextPath() + "/sqld/login.jsp");
            return;
        }
        String userId = loginUser.getId();
        String action = req.getParameter("action");

        if ("add".equals(action)) {
            WrongAnswerDTO w = new WrongAnswerDTO();
            w.setUnitId(parseInt(req.getParameter("unitId"), 0));
            w.setProblemSummary(trim(req.getParameter("problemSummary")));
            w.setMyAnswer(emptyToNull(trim(req.getParameter("myAnswer"))));
            w.setCorrectAnswer(trim(req.getParameter("correctAnswer")));
            w.setExplanation(emptyToNull(trim(req.getParameter("explanation"))));
            w.setImportance(parseInt(req.getParameter("importance"), 3));

            String err = validate(w);
            if (err != null) {
                forwardList(req, resp, err, userId);
                return;
            }
            if (!dao.insert(w, userId)) { 
                forwardList(req, resp, "등록 실패: 입력값을 확인하세요.", userId);
                return;
            }
        } 
        else if ("delete".equals(action)) {
            int id = parseInt(req.getParameter("id"), -1);
            if (id > 0) {
                dao.deleteById(id);
            }
        }
        resp.sendRedirect(req.getContextPath() + "/wrong");
    }

    private void forwardList(HttpServletRequest req, HttpServletResponse resp, String error, String userId)
            throws ServletException, IOException {
        if (error != null && !error.isEmpty()) {
            req.setAttribute("error", error);
        }
        req.setAttribute("list", dao.findAll(userId)); 
        req.getRequestDispatcher("/sqld/wrongList.jsp").forward(req, resp);
    }

    private String validate(WrongAnswerDTO w) {
        if (w.getUnitId() != 1 && w.getUnitId() != 2) return "과목 ID는 1 또는 2여야 합니다.";
        if (w.getProblemSummary().isEmpty()) return "문제 요약은 필수입니다.";
        if (w.getCorrectAnswer().isEmpty()) return "정답은 필수입니다.";
        return null;
    }

    private static String trim(String s) { return s == null ? "" : s.trim(); }
    private static String emptyToNull(String s) { return s == null || s.isEmpty() ? null : s; }
    private static int parseInt(String s, int def) {
        try { return Integer.parseInt(trim(s)); } catch (NumberFormatException e) { return def; }
    }
}