<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>SQLD 오답노트 - 로그인</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <style>
        body { background-color: #f4f6f9; }
        .login-container { max-width: 420px; margin-top: 100px; }
    </style>
</head>
<body>

<div class="container login-container">
    <div class="card shadow-sm border-0">
        <div class="card-body p-4">
            <h4 class="text-center fw-bold text-dark mb-4"><i class="bi bi-shield-lock-fill text-primary me-2"></i>SQLD 오답관리</h4>
            
            <% if (request.getParameter("msg") != null && request.getParameter("msg").equals("success")) { %>
                <div class="alert alert-success small py-2">회원가입이 완료되었습니다. 로그인하세요.</div>
            <% } %>
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger small py-2"><%= request.getAttribute("error") %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/user?action=login" method="post">
                <div class="mb-3">
                    <label class="form-label small fw-bold">아이디</label>
                    <input type="text" name="id" class="form-control" placeholder="ID를 입력하세요" required>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-bold">비밀번호</label>
                    <input type="password" name="password" class="form-control" placeholder="Password를 입력하세요" required>
                </div>
                <button type="submit" class="btn btn-primary w-100 fw-bold my-2">로그인 시스템 가동</button>
            </form>
            <div class="text-center mt-3">
                <span class="small text-muted">아직 계정이 없으신가요?</span>
                <a href="${pageContext.request.contextPath}/sqld/join.jsp" class="small fw-bold text-decoration-none ms-1">회원가입</a>
            </div>
        </div>
    </div>
</div>

</body>
</html>