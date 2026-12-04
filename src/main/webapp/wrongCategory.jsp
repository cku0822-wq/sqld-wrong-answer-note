<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>과목 및 단원 카테고리 구성 체계</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg navbar-dark bg-dark mb-4">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/wrong">SQLD 오답 관리 체계</a>
        <div class="navbar-nav ms-auto">
            <a class="nav-link text-white small" href="${pageContext.request.contextPath}/wrong"><i class="bi bi-arrow-left-circle me-1"></i> 메인 화면으로 돌아가기</a>
        </div>
    </div>
</nav>

<div class="container">
    <div class="row">
        <div class="col-md-5 mb-4">
            <div class="card border-start border-success border-4 mb-3">
                <div class="card-header bg-white py-3 fw-bold text-success"><i class="bi bi-bookmark-star me-2"></i>과목(Subject) 등록</div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/wrong?action=addSubject" method="post">
                        <div class="mb-3"><label class="form-label small fw-bold">과목 이름 (중복 불가) (*)</label><input type="text" name="subjectName" class="form-control form-control-sm" required></div>
                        <button type="submit" class="btn btn-success btn-sm w-100 fw-bold">대과목 확정 생성</button>
                    </form>
                </div>
            </div>
        </div>

        <div class="col-md-7">
            <div class="card border-start border-info border-4 mb-3">
                <div class="card-header bg-white py-3 fw-bold text-info"><i class="bi bi-tags me-2"></i>세부 단원(Unit) 구성</div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/wrong?action=addUnit" method="post">
                        <div class="row g-2 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-bold">상위 과목 매핑 (*)</label>
                                <select name="parentSubjectId" class="form-select form-select-sm" required>
                                    <option value="1">제1과목 데이터 모델링의 이해</option>
                                    <option value="2">제2과목 SQL 기본 및 활용</option>
                                </select>
                            </div>
                            <div class="col-md-6"><label class="form-label small fw-bold">단원명 (중복 불가) (*)</label><input type="text" name="unitName" class="form-control form-control-sm" required></div>
                        </div>
                        <button type="submit" class="btn btn-info btn-sm text-white w-100 fw-bold">하위 분류 단원 확정</button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="row mt-2">
        <div class="col-12">
            <div class="card border-top border-dark border-4 shadow-sm">
                <div class="card-header bg-white py-3 fw-bold text-dark">
                    <i class="bi bi-list-columns-reverse me-2"></i>현재 구성된 대과목 및 세부 단원 목록 현황
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th style="width: 15%;">단원 ID (오답등록용)</th>
                                    <th style="width: 40%;">상위 대과목명</th>
                                    <th style="width: 45%;">세부 분류 단원명</th>
                                </tr>
                            </thead>
                            <tbody>
                            <%
                                List<String[]> categoryList = (List<String[]>) request.getAttribute("categoryList");
                                if (categoryList == null || categoryList.isEmpty()) {
                            %>
                                <tr><td colspan="3" class="text-center text-muted py-4">등록된 세부 단원이 없습니다. 위 폼에서 단원을 생성하세요.</td></tr>
                            <%
                                } else {
                                    for (String[] cat : categoryList) {
                            %>
                                <tr>
                                    <td><span class="badge bg-dark fw-bold px-2.5 py-1.5"><%= cat[0] %></span></td>
                                    <td class="text-secondary fw-semibold"><%= cat[1] %></td>
                                    <td class="text-primary fw-bold"><%= cat[2] %></td>
                                </tr>
                            <% 
                                    }
                                } 
                            %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>