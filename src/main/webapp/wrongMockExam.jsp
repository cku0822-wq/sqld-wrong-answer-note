<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="sqld.model.WrongAnswerDTO" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>SQLD 국가공인 실전 모의고사 평가장</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; font-family: Malgun Gothic, sans-serif; }
        .exam-paper { background: #fff; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
        .sticky-sidebar { position: sticky; top: 90px; }
        .problem-text { font-size: 1.05rem; line-height: 1.6; background-color: #fafbfc; border-left: 4px solid #198754; }
        .star-rating { color: #ffc107; }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark sticky-top shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/wrong">
            <i class="bi bi-shield-check text-success me-2"></i>SQLD 실전 평가고사 <span class="badge bg-danger ms-1">Mock Exam 90m</span>
        </a>
        <div class="navbar-nav ms-auto">
            <a class="nav-link text-white fw-bold" href="${pageContext.request.contextPath}/wrong" onclick="return confirm('시험을 중단하고 나가시겠습니까? 작성 중인 답안은 저장되지 않습니다.');">
                <i class="bi bi-box-arrow-left me-1"></i>시험 포기 및 퇴실
            </a>
        </div>
    </div>
</nav>

<div class="container my-4">
    <%
        // 서블릿에서 보낸 examList 데이터를 안전하게 수신
        List<WrongAnswerDTO> examList = (List<WrongAnswerDTO>) request.getAttribute("examList");
        if (examList == null || examList.isEmpty()) {
    %>
        <div class="card p-5 text-center exam-paper">
            <h4 class="fw-bold text-danger"><i class="bi bi-exclamation-octagon-fill me-2"></i>모의고사 가동 불가</h4>
            <p class="text-muted mt-2">서버로부터 시험지 데이터를 전달받지 못했거나 수신된 문항이 없습니다.</p>
            <p class="small text-secondary">WrongAnswerServlet에서 request.setAttribute("examList", ...) 호출 여부를 확인해 주세요.</p>
            <a href="${pageContext.request.contextPath}/wrong" class="btn btn-dark btn-sm mt-3">오답 목록으로 가기</a>
        </div>
    <%
        } else {
    %>
    <div class="row">
        <div class="col-lg-8 mb-4">
            <div class="p-4 exam-paper" id="examPaperArea" style="opacity: 0.4; pointer-events: none;">
                <div class="text-center pb-3 mb-4 border-bottom">
                    <h3 class="fw-bold text-dark">국가공인 SQL 개발자(SQLD) 실전 평가고사</h3>
                    <span class="badge bg-secondary">제 1과목: 1~10번</span>
                    <span class="badge bg-primary">제 2과목: 11~50번</span>
                </div>

                <%
                    int num = 1;
                    for (WrongAnswerDTO wa : examList) {
                        if (num == 11) {
                %>
                    <div class="alert alert-primary fw-bold my-4 text-center shadow-sm"><i class="bi bi-database me-2"></i>여기서부터 제 2과목 [SQL 기본 및 활용]</div>
                <%      } %>
                
                <div class="mb-4 pb-4 border-bottom" id="q_block_<%= num %>">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="badge bg-dark fw-bold">문항 <%= num %></span>
                        <small class="text-muted">과목타입: <%= wa.getUnitId() %>과목 / 중요도: <span class="star-rating"><% for(int i=0; i<wa.getImportance(); i++) { %>★<% } %></span></small>
                    </div>
                    
                    <div class="p-3 problem-text fw-bold text-dark rounded-end mb-3 shadow-sm">
                        <%
                            String summary = wa.getProblemSummary();
                            if (summary != null) {
                                // 지문 맨 앞의 임시 가상 번호 제거 정규식
                                summary = summary.replaceAll("^\\d+\\.\\s*", "");
                                // 보기 기호 줄바꿈 치환
                                summary = summary.replace("①", "<br>①")
                                                 .replace("②", "<br>②")
                                                 .replace("③", "<br>③")
                                                 .replace("④", "<br>④");
                            }
                        %>
                        <%= summary %>
                    </div>

                    <div class="row align-items-center bg-light p-2 mx-0 rounded border">
                        <div class="col-md-8">
                            <input type="text" class="form-control form-control-sm font-monospace" id="exam_ans_<%= num %>" placeholder="답안 기입 (객관식 번호 1~4 중 입력)">
                        </div>
                        <div class="col-md-4 text-end text-success fw-bold small d-none" id="exam_correct_view_<%= num %>">
                            정답: <%= wa.getCorrectAnswer() %>
                        </div>
                    </div>
                    
                    <input type="hidden" id="hidden_correct_<%= num %>" value="<%= wa.getCorrectAnswer().replace("'", "\\'") %>">
                </div>
                <%
                        num++;
                    }
                %>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="card p-3 shadow-sm border-0 sticky-sidebar bg-dark text-white">
                <div class="text-center border-bottom border-secondary pb-3 mb-3">
                    <h6 class="fw-bold text-info mb-2"><i class="bi bi-stopwatch me-1"></i>개인 맞춤형 검정 제한시간</h6>
                    <h2 class="fw-bold text-danger mb-0 font-monospace" id="mockTimer">90:00</h2>
                </div>

                <div class="d-grid gap-2 mb-4" id="controlPanel">
                    <button type="button" class="btn btn-info fw-bold text-white btn-lg" onclick="startMockExam()">
                        <i class="bi bi-play-fill me-1"></i>모의고사 시험 시작 (90분)
                    </button>
                </div>

                <div class="p-3 rounded mb-3 text-center d-none" id="scoreBoard" style="background: rgba(255,255,255,0.1);">
                    <h5 class="fw-bold mb-1" id="examPassBadge">합격 유무 평가중</h5>
                    <h1 class="fw-bold text-warning font-monospace mb-0" id="totalScoreText">0점</h1>
                    <small class="text-light opacity-75 d-block mt-1" id="correctRatioText">(0 / 50 문항 적중)</small>
                </div>

                <div class="small opacity-75">
                    <i class="bi bi-info-circle me-1 text-warning"></i> <strong>유의사항:</strong><br>
                    [시험 시작]을 눌러야 시험지가 활성화되고 90분 타이머가 작동합니다. 지문 내용은 매번 무작위로 섞여 출제됩니다.
                </div>
            </div>
        </div>
    </div>
    <% } %>
</div>

<script>
    let timeLeft = 90 * 60; 
    let timerInterval = null;
    let isExamStarted = false;

    function startMockExam() {
        if (isExamStarted) return;
        isExamStarted = true;
        
        document.getElementById('examPaperArea').style.opacity = "1";
        document.getElementById('examPaperArea').style.pointerEvents = "auto";
        
        document.getElementById('controlPanel').innerHTML = `
            <button type="button" class="btn btn-danger fw-bold btn-lg shadow" onclick="submitMockExam()">
                <i class="bi bi-check2-circle me-1"></i>OMR 최종 답안 제출 및 종료
            </button>
        `;

        const display = document.getElementById('mockTimer');
        timerInterval = setInterval(function() {
            let mins = Math.floor(timeLeft / 60);
            let secs = timeLeft % 60;
            
            if (mins < 10) mins = "0" + mins;
            if (secs < 10) secs = "0" + secs;
            
            display.innerText = mins + ":" + secs;
            
            if (timeLeft <= 0) {
                clearInterval(timerInterval);
                display.innerText = "TIME OUT";
                alert("⏰ 제한 시간이 만료되었습니다! 답안이 자동으로 제출됩니다.");
                submitMockExam();
            }
            timeLeft--;
        }, 1000);
    }

    function submitMockExam() {
        if (!confirm("정말로 OMR 답안을 최종 제출하시겠습니까?")) return;
        
        clearInterval(timerInterval); 
        document.getElementById('mockTimer').innerText = "제출 완료";
        
        let totalQuestions = 50;
        let correctCount = 0;

        for (let i = 1; i <= totalQuestions; i++) {
            const userAnsInput = document.getElementById('exam_ans_' + i);
            const hiddenCorrect = document.getElementById('hidden_correct_' + i);
            const correctView = document.getElementById('exam_correct_view_' + i);
            
            if (!userAnsInput || !hiddenCorrect) {
                totalQuestions = i - 1;
                break;
            }

            let cleanUser = userAnsInput.value.trim().toLowerCase().replace(/ /g, '');
            let cleanCorrect = hiddenCorrect.value.trim().toLowerCase().replace(/ /g, '');

            if (cleanUser === cleanCorrect && cleanUser !== "") {
                correctCount++;
                userAnsInput.classList.add('is-valid', 'bg-success-subtle');
            } else {
                userAnsInput.classList.add('is-invalid', 'bg-danger-subtle');
            }
            
            if (correctView) correctView.classList.remove('d-none');
        }

        let score = Math.round((correctCount / totalQuestions) * 100);
        
        document.getElementById('scoreBoard').classList.remove('d-none');
        document.getElementById('totalScoreText').innerText = score + "점";
        document.getElementById('correctRatioText').innerText = "(" + correctCount + " / " + totalQuestions + " 문항 적중)";
        
        const badge = document.getElementById('examPassBadge');
        if (score >= 60) {
            badge.innerText = "🎉 합격 (PASS)";
            badge.className = "badge bg-success mb-2 fs-6";
        } else {
            badge.innerText = "😭 불합격 (FAIL)";
            badge.className = "badge bg-danger mb-2 fs-6";
        }

        for (let i = 1; i <= totalQuestions; i++) {
            if(document.getElementById('exam_ans_' + i)) {
                document.getElementById('exam_ans_' + i).disabled = true;
            }
        }
        
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }
</script>
</body>
</html>