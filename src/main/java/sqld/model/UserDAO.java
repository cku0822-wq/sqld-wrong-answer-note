package sqld.model;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UserDAO {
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

    // F-11: 회원가입 (INSERT)
    public boolean insertUser(UserDTO dto) {
        String sql = "INSERT INTO user (id, password, name) VALUES (?, ?, ?)";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, dto.getId());
            ps.setString(2, dto.getPassword());
            ps.setString(3, dto.getName());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // F-12: 로그인 인증 및 사용자 정보 조회 (SELECT)
    public UserDTO loginCheck(String id, String password) {
        String sql = "SELECT id, name, reg_date FROM user WHERE id = ? AND password = ?";
        try (Connection conn = open();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, id);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    UserDTO user = new UserDTO();
                    user.setId(rs.getString("id"));
                    user.setName(rs.getString("name"));
                    user.setRegDate(rs.getTimestamp("reg_date"));
                    return user; // 인증 성공 시 객체 반환
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null; // 인증 실패 시 null 반환
    }
}