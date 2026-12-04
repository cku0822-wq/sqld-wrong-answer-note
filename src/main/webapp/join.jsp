<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>SQLD 오답노트 - 회원가입</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <style>
        body { background-color: #f4f6f9; }
        .join-container { max-width: 420px; margin-top: 80px; }
    </style>
</head>
<body>

<div class="container join-container">
    <div class="card shadow-sm border-0">
        <div class="card-body p-4">
            <h4 class="text-center fw-bold text-dark mb-4"><i class="bi bi-person-plus-fill text-success me-2"></i>수험생 유저 가입</h4>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger small py-2"><%= request.getAttribute("error") %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/user?action=join" method="post">
                <div class="mb-3">
                    <label class="form-label small fw-bold">아이디 (*)</label>
                    <input type="text" name="id" class="form-control" placeholder="사용할 아이디" required>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-bold">비밀번호 (*)</label>
                    <input type="password" name="password" class="form-control" placeholder="비밀번호 설정" required>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-bold">수험생 이름 (*)</label>
                    <input type="text" name="name" class="form-control" placeholder="본인 실명 입력" required>
                </div>
                <button type="submit" class="btn btn-success w-100 fw-bold my-2">회원 등록 프로세스 완료</button>
            </form>
            <div class="text-center mt-3">
                <a href="${pageContext.request.contextPath}/sqld/login.jsp" class="small fw-bold text-decoration-none"><i class="bi bi-arrow-left me-1"></i>로그인 화면으로 돌아가기</a>
            </div>
        </div>
    </div>
</div>

</body>
</html>