<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="sqld.model.WrongAnswerDTO" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>SQLD 맞춤형 CBT 복습 모드</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <style>
        body { background-color: #f0f2f5; font-family: 'Malgun Gothic', sans-serif; }
        .cbt-card { border: none; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.08); background: #fff; }
        .problem-box { background-color: #fdfdfd; border-left: 5px solid #0d6efd; min-height: 80px; font-size: 1.1rem; line-height: 1.6; }
        .answer-zone { background-color: #f8f9fa; border-radius: 8px; }
        .star-rating { color: #ffc107; }
        .explanation-box { display: none; border-top: 2px dashed #dee2e6; }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark sticky-top">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/wrong">
            <i class="bi bi-cpu-fill text-info me-2"></i>SQLD 훈련소 <span class="badge bg-info text-dark ms-1">CBT Mode v2.5</span>
        </a>
        <div class="navbar-nav ms-auto">
            <a class="nav-link text-white fw-bold" href="${pageContext.request.contextPath}/wrong"><i class="bi bi-list-ul me-1"></i>오답 목록으로 가기</a>
        </div>
    </div>
</nav>

<div class="container my-5" style="max-width: 800px;">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold text-dark mb-0"><i class="bi bi-pencil-square me-2 text-primary"></i>취약점 극복 CBT 복습</h4>
            <p class="text-muted small">등록한 오답 데이터를 기반으로 무작위 훈련을 진행합니다.</p>
        </div>
        <a href="${pageContext.request.contextPath}/wrong?action=cbt" class="btn btn-sm btn-outline-primary bg-white fw-bold"><i class="bi bi-shuffle me-1"></i>문제 무작위 셔플</a>
    </div>

    <%
        List<WrongAnswerDTO> cbtList = (List<WrongAnswerDTO>) request.getAttribute("list");
        if (cbtList == null || cbtList.isEmpty()) {
    %>
        <div class="card p-5 text-center cbt-card">
            <h5 class="fw-bold">CBT 풀이용 오답 데이터가 부족합니다.</h5>
        </div>
    <%
        } else {
            int idx = 1;
            for (WrongAnswerDTO wa : cbtList) {
    %>
        <div class="card cbt-card p-4 mb-4" id="problem_box_<%= wa.getId() %>">
            <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                <div>
                    <span class="badge bg-dark me-1">문항 <%= idx++ %></span>
                    <span class="badge bg-secondary">과목 ID: <%= wa.getUnitId() %></span>
                    <span class="badge bg-danger ms-2"><i class="bi bi-exclamation-octagon me-1"></i>누적 오답: <span id="count_view_<%= wa.getId() %>">0</span>회</span>
                </div>
                <div class="star-rating small">
                    중요도: <% for(int i=0; i<5; i++) { %><%= i < wa.getImportance() ? "★" : "•" %><% } %>
                </div>
            </div>

            <div class="problem-box p-3 mb-3 fw-bold text-dark rounded-end shadow-sm">
                <%
                    String formattedSummary = wa.getProblemSummary();
                    if (formattedSummary != null) {
                        formattedSummary = formattedSummary.replaceAll("^\\d+\\.\\s*", "");
                        formattedSummary = formattedSummary.replace("①", "<br>①")
                                                           .replace("②", "<br>②")
                                                           .replace("③", "<br>③")
                                                           .replace("④", "<br>④");
                    }
                %>
                <%= formattedSummary %>
            </div>

            <div class="answer-zone p-3 mb-3 border">
                <label class="form-label small fw-bold text-secondary"><i class="bi bi-keyboard me-1"></i>객관식 정답 입력 (1 ~ 4)</label>
                <div class="input-group">
                    <span class="input-group-text bg-white fw-bold text-muted">MY</span>
                    <input type="text" class="form-control" id="user_ans_<%= wa.getId() %>" placeholder="답안을 입력하세요."
                           onkeypress="if(event.keyCode==13) { checkCbtAnswer('<%= wa.getId() %>', '<%= wa.getCorrectAnswer().replace("'", "\\'") %>'); }">
                    <button class="btn btn-primary fw-bold" type="button" onclick="checkCbtAnswer('<%= wa.getId() %>', '<%= wa.getCorrectAnswer().replace("'", "\\'") %>')">정답 제출</button>
                </div>
                <div class="mt-2 fw-bold small d-none score-result-text" id="result_text_<%= wa.getId() %>"></div>
            </div>

            <div class="explanation-box pt-3 mt-2" id="exp_box_<%= wa.getId() %>">
                <div class="alert alert-success border-success mb-2">
                    <i class="bi bi-check-circle-fill me-2"></i><strong>실제 정답:</strong> 
                    <span class="font-monospace fw-bold text-success"><%= wa.getCorrectAnswer() %></span>
                </div>
                <div class="card card-body bg-light text-dark small border-0 py-3">
                    <h6 class="fw-bold mb-1"><i class="bi bi-file-earmark-medical me-1 text-primary"></i>개념 마스터 해설</h6>
                    <p class="mb-0 text-secondary" style="white-space: pre-wrap;"><%= wa.getExplanation() != null ? wa.getExplanation() : "해설이 기술되지 않은 문항입니다." %></p>
                </div>
            </div>

            <div class="d-flex justify-content-end mt-2">
                <button type="button" class="btn btn-outline-secondary btn-sm" id="btn_toggle_<%= wa.getId() %>" onclick="toggleExplanation('<%= wa.getId() %>')"><i class="bi bi-chevron-down me-1"></i>정답 및 해설 보기</button>
            </div>
        </div>
    <% }} %>
</div>

<script>
    document.addEventListener("DOMContentLoaded", function() {
        <% if (cbtList != null) { for (WrongAnswerDTO wa : cbtList) { %>
            let count_<%= wa.getId() %> = localStorage.getItem("wrong_cnt_" + <%= wa.getId() %>) || 0;
            document.getElementById("count_view_" + <%= wa.getId() %>).innerText = count_<%= wa.getId() %>;
        <% } } %>
    });

    function checkCbtAnswer(id, correctAnswer) {
        const userInput = document.getElementById('user_ans_' + id).value.trim();
        const resultText = document.getElementById('result_text_' + id);
        const expBox = document.getElementById('exp_box_' + id);
        const toggleBtn = document.getElementById('btn_toggle_' + id);
        if (!userInput) { alert('답안을 입력해 주세요!'); return; }
        resultText.classList.remove('d-none', 'text-success', 'text-danger');
        let cleanUser = userInput.toLowerCase().replace(/ /g, '');
        let cleanCorrect = correctAnswer.toLowerCase().replace(/ /g, '');
        if (cleanUser === cleanCorrect) {
            resultText.innerHTML = "<i class='bi bi-emoji-laughing-fill'></i> 정답입니다! 완벽히 이해하셨습니다.";
            resultText.classList.add('text-success');
        } else {
            resultText.innerHTML = "<i class='bi bi-emoji-frown-fill'></i> 오답입니다. 하단 해설을 통해 재복습하세요.";
            resultText.classList.add('text-danger');
            
            let currentCount = parseInt(localStorage.getItem("wrong_cnt_" + id)) || 0;
            currentCount += 1;
            localStorage.setItem("wrong_cnt_" + id, currentCount);
            document.getElementById("count_view_" + id).innerText = currentCount;
        }
        expBox.style.display = 'block';
        toggleBtn.innerHTML = "<i class='bi bi-chevron-up me-1'></i> 해설 접기";
    }

    function toggleExplanation(id) {
        const expBox = document.getElementById('exp_box_' + id);
        const toggleBtn = document.getElementById('btn_toggle_' + id);
        if (expBox.style.display === 'none' || expBox.style.display === '') {
            expBox.style.display = 'block';
            toggleBtn.innerHTML = "<i class='bi bi-chevron-up me-1'></i> 해설 접기";
        } else {
            expBox.style.display = 'none';
            toggleBtn.innerHTML = "<i class='bi bi-chevron-down me-1'></i> 정답 및 해설 보기";
        }
    }
</script>
</body>
</html>