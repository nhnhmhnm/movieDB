# 영화 데이터베이스 SQL 실습

MySQL 8.0.16 이상을 사용하는 영화 도메인 실습입니다. 백엔드 프레임워크 없이 4개 테이블의 관계, 제약조건, 샘플 데이터, 조회·조인·집계·서브쿼리·수정·삭제·인덱스 쿼리 15개를 담았습니다.

## 제출 파일

| 파일 | 내용 |
| --- | --- |
| [`01_schema.sql`](01_schema.sql) | `movie_sql_lab` 생성, 테이블 4개와 PK/FK/UNIQUE/NOT NULL/CHECK 제약조건 |
| [`02_seed.sql`](02_seed.sql) | 장르 10건, 감독 10건, 영화 14건, 리뷰 16건 |
| [`03_queries.sql`](03_queries.sql) | 번호와 설명이 있는 핵심 SQL 15개 |
| [`results/mysql-results.txt`](results/mysql-results.txt) | MySQL 실행 후 생성되는 쿼리 및 결과 텍스트 |

`01_schema.sql`은 실습 DB의 네 테이블을 삭제하고 다시 만듭니다. **이 DB에 보존할 데이터가 있으면 실행하지 마세요.** `02_seed.sql`의 흥행 수치는 SQL 학습을 위한 예시 값입니다.

## 관계 구조

```mermaid
erDiagram
    GENRE ||--o{ MOVIE : "genre_id"
    DIRECTOR ||--o{ MOVIE : "director_id"
    MOVIE ||--o{ REVIEW : "movie_id"
    GENRE {
        int genre_id PK
        varchar genre_name UK
    }
    DIRECTOR {
        int director_id PK
        varchar director_name UK
        varchar country
        smallint birth_year
    }
    MOVIE {
        int movie_id PK
        varchar title
        smallint release_year
        smallint runtime_minutes
        decimal box_office_musd
        int genre_id FK
        int director_id FK
    }
    REVIEW {
        int review_id PK
        int movie_id FK
        varchar reviewer_name
        decimal rating
        date review_date
        varchar review_text
    }
```

영화는 장르 1개, 감독 1명에 속하고 여러 리뷰를 가질 수 있습니다. `genre_id`, `director_id`, `movie_id` 외래 키로 1:N 관계를 표현했습니다. `movie.genre_id` 등은 데이터가 가리키는 행이 실제 존재해야 하므로, 데이터는 **장르·감독 → 영화 → 리뷰** 순서로 입력합니다. `review.rating`은 1.0~5.0, 영화 상영 시간은 양수로 제한합니다.

## 실행

Docker Desktop이 실행 중인 Windows PowerShell에서:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\run-docker.ps1
```

스크립트는 외부 포트를 열지 않는 `mysql:8.4` 컨테이너를 만들고, 스키마 → 데이터 → 쿼리를 차례로 실행합니다. 결과는 `results/mysql-results.txt`에 저장됩니다. 같은 명령을 다시 실행하면 실습 테이블을 초기화하고 결과 파일을 갱신합니다. 컨테이너는 검토할 수 있도록 계속 실행되며, 종료할 때는 `docker stop movie-sql-lab`을 사용합니다. 컨테이너의 root 계정에 빈 비밀번호를 쓰므로 이 컨테이너는 로컬 일회성 실습에만 사용하세요.

기존 MySQL 서버를 사용하는 경우에는 MySQL 클라이언트에서 다음 순서로 파일을 실행하세요.

```sql
SOURCE C:/Projects/codyssey/movieDB/01_schema.sql;
SOURCE C:/Projects/codyssey/movieDB/02_seed.sql;
SOURCE C:/Projects/codyssey/movieDB/03_queries.sql;
```

## 쿼리 목록

| 번호 | 확인할 내용 | 유형 |
| --- | --- | --- |
| Q01 | SF 장르 영화 | WHERE |
| Q02 | 예시 흥행 수치 상위 5편 | ORDER BY, LIMIT |
| Q03 | 2000~2010년 개봉작 | WHERE, BETWEEN |
| Q04 | 150분 이상 영화 | WHERE |
| Q05 | 영화와 장르 | INNER JOIN |
| Q06 | 영화와 감독 | INNER JOIN |
| Q07 | 영화별 리뷰 | INNER JOIN |
| Q08 | 등록 영화가 없는 장르 | LEFT JOIN |
| Q09 | 장르별 영화 수 | COUNT, GROUP BY |
| Q10 | 영화별 평균 평점과 리뷰 수 | AVG, COUNT, GROUP BY |
| Q11 | 감독별 예시 흥행 수치 합 | SUM, GROUP BY |
| Q12 | 평균 상영 시간보다 긴 영화 | 서브쿼리 |
| Q13 | 상영 시간 정정 | UPDATE |
| Q14 | 리뷰 1건 삭제 | DELETE |
| Q15 | 개봉 연도 인덱스 생성·확인 | CREATE INDEX |

Q08에서는 영화가 없는 `다큐멘터리` 장르가 나옵니다. Q10에서는 리뷰가 없는 영화의 `review_count`가 0이고 `average_rating`이 `NULL`입니다. Q13은 `Lost in Translation`의 상영 시간을 101분에서 102분으로 바꾸고, Q14는 리뷰 ID 16을 삭제해 남은 리뷰 15건을 확인합니다.
