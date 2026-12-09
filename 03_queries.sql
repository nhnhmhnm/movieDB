USE movie_sql_lab;

-- Q01 기본 조회 / WHERE: SF 장르 영화 확인
SELECT 'Q01 | SF 장르의 영화' AS query_label;
SELECT movie_id, title, release_year
FROM movie
WHERE genre_id = 3
ORDER BY release_year, movie_id;

-- Q02 기본 조회 / ORDER BY, LIMIT: 예시 흥행 수치 상위 5편
SELECT 'Q02 | 흥행 수치 상위 5편' AS query_label;
SELECT title, box_office_musd
FROM movie
ORDER BY box_office_musd DESC, movie_id
LIMIT 5;

-- Q03 기본 조회 / WHERE: 2000~2010년 개봉작
SELECT 'Q03 | 2000~2010년 개봉작' AS query_label;
SELECT title, release_year
FROM movie
WHERE release_year BETWEEN 2000 AND 2010
ORDER BY release_year, movie_id;

-- Q04 기본 조회 / WHERE: 상영 시간 150분 이상
SELECT 'Q04 | 150분 이상 영화' AS query_label;
SELECT title, runtime_minutes
FROM movie
WHERE runtime_minutes >= 150
ORDER BY runtime_minutes DESC, movie_id;

-- Q05 INNER JOIN: 영화에 연결된 장르 이름 확인
SELECT 'Q05 | 영화와 장르' AS query_label;
SELECT m.title, g.genre_name
FROM movie AS m
INNER JOIN genre AS g ON g.genre_id = m.genre_id
ORDER BY m.movie_id;

-- Q06 INNER JOIN: 영화에 연결된 감독 이름 확인
SELECT 'Q06 | 영화와 감독' AS query_label;
SELECT m.title, d.director_name
FROM movie AS m
INNER JOIN director AS d ON d.director_id = m.director_id
ORDER BY m.movie_id;

-- Q07 INNER JOIN: 리뷰가 있는 영화와 해당 평점 확인
SELECT 'Q07 | 영화별 리뷰' AS query_label;
SELECT m.title, r.reviewer_name, r.rating
FROM review AS r
INNER JOIN movie AS m ON m.movie_id = r.movie_id
ORDER BY r.review_id;

-- Q08 LEFT JOIN: 연결된 영화가 없는 장르 찾기
SELECT 'Q08 | 등록 영화가 없는 장르' AS query_label;
SELECT g.genre_id, g.genre_name
FROM genre AS g
LEFT JOIN movie AS m ON m.genre_id = g.genre_id
WHERE m.movie_id IS NULL
ORDER BY g.genre_id;

-- Q09 집계 / COUNT, GROUP BY: 장르별 등록 영화 수
SELECT 'Q09 | 장르별 영화 수' AS query_label;
SELECT g.genre_name, COUNT(m.movie_id) AS movie_count
FROM genre AS g
LEFT JOIN movie AS m ON m.genre_id = g.genre_id
GROUP BY g.genre_id, g.genre_name
ORDER BY movie_count DESC, g.genre_id;

-- Q10 집계 / AVG, GROUP BY: 리뷰가 없는 영화도 포함한 평균 평점
SELECT 'Q10 | 영화별 평균 평점' AS query_label;
SELECT m.title, COUNT(r.review_id) AS review_count,
       ROUND(AVG(r.rating), 2) AS average_rating
FROM movie AS m
LEFT JOIN review AS r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY m.movie_id;

-- Q11 집계 / SUM, GROUP BY: 감독별 작품의 예시 흥행 수치 합
SELECT 'Q11 | 감독별 흥행 수치 합' AS query_label;
SELECT d.director_name, SUM(m.box_office_musd) AS total_box_office_musd
FROM director AS d
INNER JOIN movie AS m ON m.director_id = d.director_id
GROUP BY d.director_id, d.director_name
ORDER BY total_box_office_musd DESC, d.director_id;

-- Q12 서브쿼리: 전체 영화의 평균 상영 시간보다 긴 영화
SELECT 'Q12 | 평균보다 긴 영화' AS query_label;
SELECT title, runtime_minutes
FROM movie
WHERE runtime_minutes > (SELECT AVG(runtime_minutes) FROM movie)
ORDER BY runtime_minutes DESC, movie_id;

-- Q13 UPDATE: 잘못 입력한 상영 시간 101분을 102분으로 정정
SELECT 'Q13 | 상영 시간 수정' AS query_label;
UPDATE movie
SET runtime_minutes = 102
WHERE movie_id = 13 AND runtime_minutes = 101;
SELECT ROW_COUNT() AS changed_rows;
SELECT movie_id, title, runtime_minutes FROM movie WHERE movie_id = 13;

-- Q14 DELETE: 지정한 예시 리뷰 1건 삭제
SELECT 'Q14 | 리뷰 삭제' AS query_label;
DELETE FROM review WHERE review_id = 16;
SELECT ROW_COUNT() AS deleted_rows;
SELECT COUNT(*) AS remaining_review_count FROM review;

-- Q15 인덱스: 개봉 연도 검색을 위한 인덱스 생성 및 확인
SELECT 'Q15 | 개봉 연도 인덱스' AS query_label;
CREATE INDEX idx_movie_release_year ON movie (release_year);
SELECT INDEX_NAME, COLUMN_NAME, NON_UNIQUE
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'movie_sql_lab'
  AND TABLE_NAME = 'movie'
  AND INDEX_NAME = 'idx_movie_release_year';
