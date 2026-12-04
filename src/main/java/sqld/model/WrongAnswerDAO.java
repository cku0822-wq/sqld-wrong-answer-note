package sqld.model;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class WrongAnswerDAO {

    private static final String JDBC_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/sqld_project?serverTimezone=Asia/Seoul";
    private static final String USER = "root";
    private static final String PASS = "YOUR_DB_PASSWORD";

    private Connection open() throws SQLException {
        try {
            Class.forName(JDBC_DRIVER);
        } catch (ClassNotFoundException e) {
            throw new SQLException("JDBC 드라이버 없음", e);
        }
        return DriverManager.getConnection(JDBC_URL, USER, PASS);
    }

    // 🌟 [추가완료] 특정 오답 번호(id)로 해당 문제만 정확하게 단건 조회하는 메서드
    public WrongAnswerDTO findById(int id) {
        String sql = "SELECT id, unit_id, problem_summary, my_answer, correct_answer, explanation, importance, reg_date "
                   + "FROM wrong_answer WHERE id = ?";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    WrongAnswerDTO w = new WrongAnswerDTO();
                    w.setId(rs.getInt("id"));
                    w.setUnitId(rs.getInt("unit_id"));
                    w.setProblemSummary(rs.getString("problem_summary"));
                    w.setMyAnswer(rs.getString("my_answer"));
                    w.setCorrectAnswer(rs.getString("correct_answer"));
                    w.setExplanation(rs.getString("explanation"));
                    w.setImportance(rs.getInt("importance"));
                    w.setRegDate(rs.getTimestamp("reg_date"));
                    return w;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<WrongAnswerDTO> findAll(String userId) {
        List<WrongAnswerDTO> list = new ArrayList<>();
        String sql = "SELECT id, unit_id, problem_summary, my_answer, correct_answer, explanation, importance, reg_date "
                + "FROM wrong_answer WHERE user_id = ? ORDER BY reg_date DESC";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    WrongAnswerDTO w = new WrongAnswerDTO();
                    w.setId(rs.getInt("id"));
                    w.setUnitId(rs.getInt("unit_id"));
                    w.setProblemSummary(rs.getString("problem_summary"));
                    w.setMyAnswer(rs.getString("my_answer"));
                    w.setCorrectAnswer(rs.getString("correct_answer"));
                    w.setExplanation(rs.getString("explanation"));
                    w.setImportance(rs.getInt("importance"));
                    w.setRegDate(rs.getTimestamp("reg_date"));
                    list.add(w);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 유저 계정의 전체 풀에서 무작위로 50문항을 고속 추출하는 셔플 알고리즘
    public List<WrongAnswerDTO> findMockExamPaper(String userId) {
        List<WrongAnswerDTO> examPaper = new ArrayList<>();
        String sql = "SELECT * FROM wrong_answer WHERE user_id = ? ORDER BY RAND() LIMIT 50";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    WrongAnswerDTO w = new WrongAnswerDTO();
                    w.setId(rs.getInt("id"));
                    w.setUnitId(rs.getInt("unit_id"));
                    w.setProblemSummary(rs.getString("problem_summary"));
                    w.setMyAnswer(rs.getString("my_answer"));
                    w.setCorrectAnswer(rs.getString("correct_answer"));
                    w.setExplanation(rs.getString("explanation"));
                    w.setImportance(rs.getInt("importance"));
                    w.setRegDate(rs.getTimestamp("reg_date"));
                    examPaper.add(w);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return examPaper;
    }

    public boolean insert(WrongAnswerDTO w, String userId) {
        String sql = "INSERT INTO wrong_answer (unit_id, problem_summary, my_answer, correct_answer, explanation, importance, user_id, reg_date) "
                + "VALUES (?,?,?,?,?,?,?, NOW())";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, w.getUnitId());
            ps.setString(2, w.getProblemSummary());
            ps.setString(3, w.getMyAnswer());
            ps.setString(4, w.getCorrectAnswer());
            ps.setString(5, w.getExplanation());
            ps.setInt(6, w.getImportance());
            ps.setString(7, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteById(int id) {
        String sql = "DELETE FROM wrong_answer WHERE id = ?";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}