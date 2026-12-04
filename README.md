# SQLD 오답 노트 — 자격증 학습 관리 웹 시스템

SQLD(SQL 개발자) 자격증을 준비하면서 틀린 문제를 기록하고, CBT 복습과 실전 모의고사로 다시 풀어볼 수 있게 만든 개인 프로젝트입니다.
Java Servlet/JSP와 MySQL로 구현했습니다.

![실행 화면](docs/screenshot.png)

## 주요 기능

| 화면 | 기능 |
| --- | --- |
| 로그인 | 수험생 계정 로그인 |
| 메인 대시보드 | 오답 목록 조회, 날짜 범위·중요도·키워드 검색 필터 |
| 오답 등록·편집 | 과목, 문제 요약, 내 답, 정답, 해설, 중요도 입력 |
| 오답 상세 | 팝업으로 문제와 해설 확인 |
| 취약점 CBT 복습 | 등록한 오답을 퀴즈 형태로 다시 풀기 |
| 실전 모의고사 | 1과목 10문항 + 2과목 40문항, 90분 타이머, OMR 방식 채점 |
| 학습 통계 | 과목별 오답 현황 등 학습 성과 대시보드 |

## 기술 스택

- **Backend:** Java Servlet, JDBC
- **Frontend:** JSP
- **Database:** MySQL (utf8mb4)
- **설계 도구:** ERwin Data Modeler

## 데이터베이스 설계

`sql/sqld_project.sql` 에 테이블 생성 스크립트가 있습니다.

| 테이블 | 설명 |
| --- | --- |
| `user` | 수험생 계정 (id, password, name, reg_date) |
| `wrong_answer` | 오답 노트 (과목 unit_id, 문제 요약, 내 답, 정답, 해설, 중요도, 작성자 user_id) |
| `subject`, `chapter` | 과목·세부 단원 분류 |

핵심 관계는 **사용자 1 : N 오답 노트**이며, `wrong_answer.user_id` 가 `user.id` 를 참조합니다.

### ERD 설계 과정

- **초기 설계** (`docs/er개인프로젝트 수정 전.erwin`): 정규화를 목표로 과목, 세부 단원, 태그 매핑, 이미지 관리 테이블까지 세분화한 다중 테이블 구조
- **최종 설계** (`docs/er개인프로젝트.erwin`): 실제 구현 기능에 맞춰 사용자–오답 노트 1:N 구조로 단순화하고, 과목은 `unit_id` 값(1: 데이터 모델링의 이해, 2: SQL 기본 및 활용)으로 구분

불필요한 조인을 줄이고, ERD의 컬럼명이 실제 Java 코드와 그대로 일치하도록 맞추는 과정에서 요구사항에 맞는 설계의 중요성을 배웠습니다.

## 실행 방법

1. MySQL에서 `sql/sqld_project.sql` 을 실행해 데이터베이스와 테이블을 만듭니다.
2. `UserDAO.java`, `WrongAnswerDAO.java`, `WrongAnswerServlet.java`의 `YOUR_DB_PASSWORD`를 본인 MySQL 비밀번호로 바꿉니다.
3. `src/main` 을 Tomcat 웹 프로젝트로 실행하고 `http://localhost:8080` 으로 접속합니다.

## 프로젝트 구조

```
src/main/java/sqld/model   DAO·DTO (UserDAO, WrongAnswerDAO 등, JDBC로 DB 접근)
src/main/java/sqld/web     서블릿 (UserServlet, WrongAnswerServlet, 인코딩 필터)
src/main/webapp            JSP 화면 (로그인, 오답 목록, CBT, 모의고사, 통계)
sql/                       테이블 생성 스크립트
docs/                      ERD, 보고서, 실행 화면
```

## 자료

- `docs/개인프로젝트_보고서(최강의).hwp` — 화면별 설명과 ERD 설계 과정을 정리한 보고서
