-- 1. 데이터베이스 생성 및 선택
CREATE DATABASE IF NOT EXISTS sqld_project DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sqld_project;

-- 2. 대과목 테이블 생성 (subject)
CREATE TABLE IF NOT EXISTS subject (
    subject_id INT NOT NULL AUTO_INCREMENT,
    subject_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (subject_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. 세부 단원 테이블 생성 (chapter)
CREATE TABLE IF NOT EXISTS chapter (
    chapter_id INT NOT NULL AUTO_INCREMENT,
    subject_id INT NOT NULL,
    chapter_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (chapter_id),
    CONSTRAINT fk_chapter_subject FOREIGN KEY (subject_id) REFERENCES subject (subject_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. 수험생 유저 테이블 생성 (user)
CREATE TABLE IF NOT EXISTS user (
    id VARCHAR(50) NOT NULL,
    password VARCHAR(100) NOT NULL,
    name VARCHAR(50) NOT NULL,
    reg_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. 맞춤형 오답 노트 테이블 생성 (wrong_answer)
CREATE TABLE IF NOT EXISTS wrong_answer (
    id INT NOT NULL AUTO_INCREMENT,
    unit_id INT NOT NULL COMMENT '1: 1과목 데이터 모델링의 이해, 2: 2과목 SQL 기본 및 활용',
    problem_summary TEXT NOT NULL,
    my_answer TEXT,
    correct_answer TEXT NOT NULL,
    explanation TEXT,
    importance INT DEFAULT 3,
    user_id VARCHAR(50) NOT NULL,
    reg_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_wrong_user FOREIGN KEY (user_id) REFERENCES user (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;