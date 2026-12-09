-- MySQL 8.0.16+ / 전용 실습 DB를 초기화합니다.
-- 이 파일을 다시 실행하면 movie_sql_lab의 네 테이블 데이터가 삭제됩니다.
CREATE DATABASE IF NOT EXISTS movie_sql_lab
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE movie_sql_lab;

DROP TABLE IF EXISTS review;
DROP TABLE IF EXISTS movie;
DROP TABLE IF EXISTS director;
DROP TABLE IF EXISTS genre;

CREATE TABLE genre (
    genre_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    genre_name VARCHAR(40) NOT NULL,
    PRIMARY KEY (genre_id),
    CONSTRAINT uq_genre_name UNIQUE (genre_name)
) ENGINE=InnoDB;

CREATE TABLE director (
    director_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    director_name VARCHAR(100) NOT NULL,
    country VARCHAR(60) NOT NULL,
    birth_year SMALLINT UNSIGNED NULL,
    PRIMARY KEY (director_id),
    CONSTRAINT uq_director_name UNIQUE (director_name),
    CONSTRAINT chk_director_birth_year CHECK (birth_year IS NULL OR birth_year BETWEEN 1850 AND 2100)
) ENGINE=InnoDB;

CREATE TABLE movie (
    movie_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    release_year SMALLINT UNSIGNED NOT NULL,
    runtime_minutes SMALLINT UNSIGNED NOT NULL,
    box_office_musd DECIMAL(10,1) NOT NULL DEFAULT 0.0,
    genre_id INT UNSIGNED NOT NULL,
    director_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (movie_id),
    CONSTRAINT uq_movie_title_year UNIQUE (title, release_year),
    CONSTRAINT chk_movie_release_year CHECK (release_year BETWEEN 1888 AND 2100),
    CONSTRAINT chk_movie_runtime CHECK (runtime_minutes > 0),
    CONSTRAINT chk_movie_box_office CHECK (box_office_musd >= 0),
    CONSTRAINT fk_movie_genre FOREIGN KEY (genre_id) REFERENCES genre (genre_id),
    CONSTRAINT fk_movie_director FOREIGN KEY (director_id) REFERENCES director (director_id)
) ENGINE=InnoDB;

CREATE TABLE review (
    review_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    movie_id INT UNSIGNED NOT NULL,
    reviewer_name VARCHAR(80) NOT NULL,
    rating DECIMAL(2,1) NOT NULL,
    review_date DATE NOT NULL,
    review_text VARCHAR(255) NULL,
    PRIMARY KEY (review_id),
    CONSTRAINT uq_review_movie_reviewer UNIQUE (movie_id, reviewer_name),
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1.0 AND 5.0),
    CONSTRAINT fk_review_movie FOREIGN KEY (movie_id) REFERENCES movie (movie_id)
) ENGINE=InnoDB;
