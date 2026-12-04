<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%
    // 서블릿에서 넘어온 실제 데이터 추출
    List<String> stats = (List<String>) request.getAttribute("stats");
    
    int subject1Count = 0;
    int subject2Count = 0;
    
    // 데이터 파싱 연동 (예: "제1과목... : 3개")
    if (stats != null) {
        for (String row : stats) {
            if (row.contains("제1과목")) {
                String[] parts = row.split(" : ");
                if(parts.length > 1) {
                    subject1Count += Integer.parseInt(parts[1].replace("개", "").trim());
                }
            } else if (row.contains("제2과목")) {
                String[] parts = row.split(" : ");
                if(parts.length > 1) {
                    subject2Count += Integer.parseInt(parts[1].replace("개", "").trim());
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>학습 통계 분석 대시보드</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg navbar-dark bg-dark mb-4">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/wrong">SQLD 통계 대시보드</a>
        <div class="navbar-nav ms-auto">
            <a class="nav-link text-white small" href="${pageContext.request.contextPath}/wrong"><i class="bi bi-arrow-left-circle me-1"></i> 메인 화면으로 돌아가기</a>
        </div>
    </div>
</nav>

<div class="container mb-5" style="max-width: 850px;">
    <h4 class="fw-bold text-dark mb-3">📊 Real-Time 학습 성과 지표</h4>
    
    <div class="row g-4 mb-4">
        <div class="col-md-6">
            <div class="card p-3 shadow-sm border-0 h-100">
                <h6 class="fw-bold text-secondary mb-3"><i class="bi bi-pie-chart-fill me-2"></i>내 과목별 취약 분포 구조</h6>
                <div style="height: 250px;"><canvas id="weakUnitChart"></canvas></div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card p-3 shadow-sm border-0 h-100">
                <h6 class="fw-bold text-secondary mb-3"><i class="bi bi-hdd-network-fill me-2"></i>실시간 DB 집계 현황 요약</h6>
                <div class="d-grid gap-2 mt-2">
                    <div class="p-3 bg-light rounded border-start border-danger border-4">
                        <div class="small text-muted fw-bold">제1과목 데이터 모델링의 이해</div>
                        <h4 class="fw-bold text-danger mb-0 mt-1"><%= subject1Count %> <span class="small fs-6 text-dark">개 누적오답</span></h4>
                    </div>
                    <div class="p-3 bg-light rounded border-start border-primary border-4">
                        <div class="small text-muted fw-bold">제2과목 SQL 기본 및 활용</div>
                        <h4 class="fw-bold text-primary mb-0 mt-1"><%= subject2Count %> <span class="small fs-6 text-dark">개 누적오답</span></h4>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    // 🌟 RDBMS에서 직접 가공된 데이터 리얼타임 바인딩
    new Chart(document.getElementById('weakUnitChart').getContext('2d'), {
        type: 'doughnut',
        data: {
            labels: ['제1과목 데이터 모델링의 이해', '제2과목 SQL 기본 및 활용'],
            datasets: [{ 
                data: [<%= subject1Count %>, <%= subject2Count %>], 
                backgroundColor: ['#dc3545', '#0d6efd'] 
            }]
        },
        options: { responsive: true, maintainAspectRatio: false }
    });
</script>
</body>
</html>