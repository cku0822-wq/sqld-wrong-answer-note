<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="sqld.model.WrongAnswerDTO" %>
<%@ page import="sqld.model.UserDTO" %>
<%
    UserDTO loginUser = (UserDTO) session.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect(request.getContextPath() + "/sqld/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>SQLD 오답 관리 시스템 v2.5</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <style>
        body { background-color: #f4f6f9; font-family: 'Malgun Gothic', sans-serif; }
        .search-box { background: #ffffff; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); }
        .card { border: none; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.05); }
        .star-rating { color: #ffc107; }
        .sortable-header { cursor: pointer; user-select: none; }
        .sortable-header:hover { background-color: #e9ecef !important; }
        .cbt-banner { background: linear-gradient(135deg, #198754, #146c43); color: white; border-radius: 10px; box-shadow: 0 4px 15px rgba(25, 135, 84, 0.2); }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark sticky-top">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/wrong">
            <i class="bi bi-database-check me-2"></i>SQLD 오답 노트 <span class="badge bg-success">v2.5 Premium</span>
        </a>
        <div class="navbar-nav me-auto">
            <a class="nav-link active" href="${pageContext.request.contextPath}/wrong"><i class="bi bi-list-ul me-1"></i>오답 목록</a>
            <a class="nav-link" href="${pageContext.request.contextPath}/wrong?action=cbt"><i class="bi bi-play-circle me-1"></i>CBT 퀴즈 풀이</a>
            <a class="nav-link fw-bold text-info" href="${pageContext.request.contextPath}/wrong?action=mockExam"><i class="bi bi-file-earmark-check me-1"></i>실전 모의고사 (90분)</a>
            <a class="nav-link" href="${pageContext.request.contextPath}/wrong?action=stats"><i class="bi bi-bar-chart-line me-1"></i>학습 통계</a>
        </div>
        <div class="navbar-nav ms-auto align-items-center">
            <span class="navbar-text text-white fw-bold me-3">
                <i class="bi bi-person-circle text-info me-1"></i><%= loginUser.getName() %>님 수험생 모드
            </span>
            <a class="btn btn-outline-danger btn-sm fw-bold text-white" href="${pageContext.request.contextPath}/user?action=logout">
                <i class="bi bi-box-arrow-right me-1"></i>로그아웃
            </a>
        </div>
    </div>
</nav>

<div class="container my-4">

    <div class="p-4 mb-4 cbt-banner d-flex justify-content-between align-items-center">
        <div>
            <h5 class="fw-bold mb-1"><i class="bi bi-shield-check me-1 text-warning"></i> SQLD 국가공인 실전 모의고사 매니저</h5>
            <p class="mb-0 opacity-75 small">실제 자격증 검정 기준과 완벽히 동일하게 **1과목 10문항 / 2과목 40문항**이 무작위 출제됩니다.<br>
            90분 타이머 기능과 OMR 최종 일괄 채점 엔진 시스템을 통해 합격을 예측하세요.</p>
        </div>
        <a href="${pageContext.request.contextPath}/wrong?action=mockExam" class="btn btn-light fw-bold text-success shadow-sm">
            모의고사 시스템 가동 <i class="bi bi-arrow-right-short"></i>
        </a>
    </div>

    <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger p-2 small fw-bold mb-3"><i class="bi bi-exclamation-triangle-fill me-2"></i><%= request.getAttribute("error") %></div>
    <% } %>

    <div class="search-box p-3 mb-4 border">
        <form action="${pageContext.request.contextPath}/wrong" method="get" class="row g-2 align-items-end">
            <div class="col-md-3">
                <label class="form-label small fw-bold text-muted">날짜 범위</label>
                <div class="input-group input-group-sm">
                    <input type="date" name="startDate" class="form-control">
                    <span class="input-group-text">~</span>
                    <input type="date" name="endDate" class="form-control">
                </div>
            </div>
            <div class="col-md-3">
                <label class="form-label small fw-bold text-muted">최소 중요도</label>
                <select name="searchImportance" class="form-select form-select-sm">
                    <option value="">전체 중요도</option>
                    <option value="5">★★★★★</option>
                    <option value="4">★★★★☆ 이상</option>
                    <option value="3">★★★☆☆ 이상</option>
                </select>
            </div>
            <div class="col-md-4">
                <label class="form-label small fw-bold text-muted">키워드 및 태그 검색</label>
                <input type="text" name="searchKeyword" class="form-control form-select-sm" placeholder="문제 요약 키워드 입력">
            </div>
            <div class="col-md-2 d-grid">
                <button type="submit" class="btn btn-sm btn-dark"><i class="bi bi-search me-1"></i>검색 필터 적용</button>
            </div>
        </form>
    </div>

    <div class="row">
        <div class="col-xl-4 mb-4">
            <div class="card border-top border-primary border-4">
                <div class="card-header bg-white py-3">
                    <h6 class="card-title mb-0 fw-bold text-primary"><i class="bi bi-plus-circle me-2"></i>새 오답 문항 등록</h6>
                </div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/wrong?action=add" method="post" enctype="multipart/form-data">
                        <div class="row g-2 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-bold">과목 ID (1 또는 2) (*)</label>
                                <input type="number" name="unitId" class="form-control form-control-sm" required min="1" max="2" placeholder="1 또는 2 입력">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold">중요도</label>
                                <select name="importance" class="form-select form-select-sm">
                                    <option value="5">5 (최상)</option>
                                    <option value="4">4 (상)</option>
                                    <option value="3" selected>3 (중)</option>
                                    <option value="2">2 (하)</option>
                                    <option value="1">1 (최하)</option>
                                </select>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-bold">문제 요약 (*)</label>
                            <input type="text" name="problemSummary" class="form-control form-control-sm" required>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-bold">본인 답</label>
                                <input type="text" name="myAnswer" class="form-control form-control-sm">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold">정답 (*)</label>
                                <input type="text" name="correctAnswer" class="form-control form-control-sm" required>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-bold">해설 분석 내용</label>
                            <textarea name="explanation" class="form-control form-control-sm" rows="3"></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-bold"><i class="bi bi-tags-fill me-1"></i>태그 (쉼표 구분)</label>
                            <input type="text" name="tags" class="form-control form-control-sm" placeholder="예: 정규화, 성능">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-bold"><i class="bi bi-images me-1"></i>문제 이미지 첨부</label>
                            <input type="file" name="images" class="form-control form-control-sm" accept="image/*" multiple>
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm w-100 fw-bold">오답 저장하기</button>
                    </form>
                </div>
            </div>
        </div>

        <div class="col-xl-8">
            <div class="card">
                <div class="card-header bg-white py-3">
                    <h6 class="mb-0 fw-bold text-dark"><i class="bi bi-journal-x me-2 text-danger"></i>오답 내역 리스트</h6>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0" id="wrongTable">
                            <thead class="table-light">
                                <tr>
                                    <th>ID</th>
                                    <th>과목 ID</th>
                                    <th>문제 요약</th>
                                    <th class="sortable-header" onclick="sortTableByImportance()">중요도 <i class="bi bi-arrows-expand small text-muted"></i></th>
                                    <th class="text-center">작업</th>
                                </tr>
                            </thead>
                            <tbody>
                            <%
                                List<WrongAnswerDTO> list = (List<WrongAnswerDTO>) request.getAttribute("list");
                                if (list == null || list.isEmpty()) {
                            %>
                                <tr><td colspan="5" class="text-center text-muted py-5">데이터가 없습니다.</td></tr>
                            <%
                                } else {
                                    for (WrongAnswerDTO wa : list) {
                            %>
                                <tr>
                                    <td><%= wa.getId() %></td>
                                    <td><span class="badge bg-light text-dark border">과목 <%= wa.getUnitId() %></span></td>
                                    <td><div class="text-truncate fw-semibold" style="max-width: 260px;" title="<%= wa.getProblemSummary() %>"><%= wa.getProblemSummary() %></div></td>
                                    <td data-importance="<%= wa.getImportance() %>">
                                        <span class="star-rating">
                                            <% for(int i=0; i<5; i++) { %><%= i < wa.getImportance() ? "★" : "☆" %><% } %>
                                        </span>
                                    </td>
                                    <td class="text-center">
                                        <%
                                            // 🌟 [버그 원천 차단] 자바스크립트의 문자열을 터뜨리는 큰따옴표(")와 작은따옴표('), 엔터값을 백엔드 레이어에서 완벽히 안전하게 에스케이프(Escape) 제어 가공
                                            String safeSummary = wa.getProblemSummary()
                                                    .replace("\\", "\\\\")
                                                    .replace("'", "\\'")
                                                    .replace("\"", "\\\"")
                                                    .replace("\r\n", " ")
                                                    .replace("\n", " ");
                                                    
                                            String safeMyAnswer = wa.getMyAnswer() != null ? wa.getMyAnswer().replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"") : "";
                                            String safeCorrectAnswer = wa.getCorrectAnswer() != null ? wa.getCorrectAnswer().replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"") : "";
                                            
                                            String safeExplanation = wa.getExplanation() != null ? wa.getExplanation()
                                                    .replace("\\", "\\\\")
                                                    .replace("'", "\\'")
                                                    .replace("\"", "\\\"")
                                                    .replace("\r\n", " ")
                                                    .replace("\n", " ") : "";
                                        %>
                                        <button type="button" class="btn btn-outline-dark btn-sm me-1" 
                                                onclick="openDetailModal('<%= wa.getId() %>', '<%= wa.getUnitId() %>', '<%= safeSummary %>', '<%= safeMyAnswer %>', '<%= safeCorrectAnswer %>', '<%= safeExplanation %>', '<%= wa.getImportance() %>')">
                                            상세보기
                                        </button>
                                        <form action="${pageContext.request.contextPath}/wrong?action=delete" method="post" class="d-inline" onsubmit="return confirm('삭제하시겠습니까?');">
                                            <input type="hidden" name="id" value="<%= wa.getId() %>">
                                            <button type="submit" class="btn btn-outline-danger btn-sm"><i class="bi bi-trash"></i></button>
                                        </form>
                                    </td>
                                </tr>
                            <% }} %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="v2DetailModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content">
            <div class="modal-header bg-dark text-white">
                <h5 class="modal-title fw-bold">오답 상세 내역</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <table class="table table-bordered align-middle">
                    <tr><th class="table-light" style="width: 20%;">ID / 과목</th><td id="mIdUnit"></td><th class="table-light" style="width: 20%;">중요도</th><td id="mImportance" class="star-rating"></td></tr>
                    <tr><th class="table-light">문제 요약</th><td colspan="3" id="mSummary" class="fw-bold text-primary"></td></tr>
                    <tr><th class="table-light text-danger">내 오답</th><td id="mMyAnswer" class="text-danger font-monospace"></td><th class="table-light text-success">최종 정답</th><td id="mCorrectAnswer" class="text-success font-monospace fw-bold"></td></tr>
                    <tr><th class="table-light">상세 해설</th><td colspan="3"><div id="mExplanation" style="white-space: pre-wrap;" class="p-2 bg-light rounded"></div></td></tr>
                </table>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">닫기</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const bModal = new bootstrap.Modal(document.getElementById('v2DetailModal'));
    function openDetailModal(id, unitId, summary, myAnswer, correctAnswer, explanation, importance) {
        document.getElementById('mIdUnit').innerText = "No. " + id + " / [과목: " + unitId + "]";
        let formattedSummary = summary
            .replace(/①/g, '<br>①')
            .replace(/②/g, '<br>②')
            .replace(/③/g, '<br>③')
            .replace(/④/g, '<br>④');
        document.getElementById('mSummary').innerHTML = formattedSummary;
        document.getElementById('mMyAnswer').innerText = myAnswer ? myAnswer : "(공란)";
        document.getElementById('mCorrectAnswer').innerText = correctAnswer;
        document.getElementById('mExplanation').innerText = explanation ? explanation : "해설 없음";
        let stars = ""; 
        for(let i=0; i<5; i++) stars += i < parseInt(importance) ? "★" : "☆";
        document.getElementById('mImportance').innerText = stars;
        bModal.show();
    }

    let sortAscending = false;
    function sortTableByImportance() {
        const table = document.getElementById("wrongTable");
        const tbody = table.querySelector("tbody");
        const rows = Array.from(tbody.querySelectorAll("tr"));

        if(rows.length <= 1 && rows[0].cells.length === 1) return; 

        sortAscending = !sortAscending;
        rows.sort((rowA, rowB) => {
            const cellA = rowA.cells[3].getAttribute("data-importance");
            const cellB = rowB.cells[3].getAttribute("data-importance");
            const intA = parseInt(cellA) || 0;
            const intB = parseInt(cellB) || 0;
            return sortAscending ? intA - intB : intB - intA;
        });
        rows.forEach(row => tbody.appendChild(row));
    }
</script>
</body>
</html>