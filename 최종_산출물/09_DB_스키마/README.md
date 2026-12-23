# 09 DB 스키마

Hype Video Studio의 MySQL 8.4 구조를 빈 데이터베이스에 한 번에 만든다. 백엔드 `8dc0b92`의 Flyway V1~V30을 별도 DB에 순서대로 적용한 후 최종 테이블 정의를 추출했다. 03 ERD의 기준 커밋 `2ed01a7` 이후 이 버전까지 마이그레이션 파일 변경은 없다.

## 독립적으로 구조와 데이터를 검토하는 방법

1. MySQL 8.4에서 비어 있는 검토용 데이터베이스를 준비한다. 아래 이름이 이미 있다면 새 이름을 사용한다.
2. 아래 명령은 `mysql` 클라이언트 안에서 실행한다. 클라이언트는 이 문서가 있는 폴더에서 시작한다. MySQL Workbench에서는 같은 DB를 기본 스키마로 선택한 뒤 두 SQL 파일을 순서대로 연다.
3. `verify_schema.sql`의 집계 7개와 테이블별 결과 14개가 모두 `PASS`인지 확인한다. 필요하면 이어서 10번의 적재 절차를 따른다.

```sql
CREATE DATABASE hype_review CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE hype_review;
SOURCE Schema.sql
SOURCE verify_schema.sql
```

**백엔드 실행용 DB는 별도로 준비한다.** 애플리케이션은 새 DB에서 원본 Flyway 마이그레이션으로 스키마와 초기 데이터를 함께 만든다. 검토용 SQL에는 이력 테이블이 없으므로 같은 DB에 두 초기화 방법을 중복 적용하지 않는다. 생성 스크립트는 테이블을 삭제하거나 외래 키 검사를 끄지 않는다. 중간 실패 시 오류를 해결하고 새로운 빈 DB에서 다시 시작한다.

## 03 ERD 대조표

| 영역 | 테이블 | 수 |
| --- | --- | ---: |
| 인증 | users, SPRING_SESSION, SPRING_SESSION_ATTRIBUTES | 3 |
| 관광 근거 | tourism_places | 1 |
| 프로젝트와 제작 | flow, flow_studio, studio_video_version, studio_external_video | 4 |
| 미디어와 편집 | studio_audio_media, studio_visual_media, studio_audio_edit, studio_picture_timeline, studio_edit_request, studio_export_history | 6 |

총 14개 테이블, 124개 열, 기본 키 14개, 외래 키 11개, 기본 키 외 유일 키 5개, CHECK 2개다. 인덱스 27개에는 기본 키와 유일 키도 들어 있다. 회원과 프로젝트는 `users.id`와 `flow.user_id`로 연결한다. 이전 프로젝트를 위해 소유자가 없는 행도 허용한다. `tourism_places`는 독립적으로 검색하며 프로젝트와 직접 외래 키를 맺지 않는다.

## 재현 범위와 검증

- 원본은 `hype-be/src/main/resources/db/migration/`이다. V29에서 삭제한 `studio_script_usage`, V30의 임시 적재 테이블 `njoy_places`, Flyway 관리 이력은 제외했다.
- 초기 계정, 암호 해시 값, 로그인 세션, 작업 기록과 운영 데이터는 넣지 않았다. `AUTO_INCREMENT` 속성은 보존하고 원본의 다음 번호만 초기화했다.
- MySQL 8.4.11에서 두 DB의 `SHOW CREATE TABLE` 결과를 다음 번호를 제외하고 비교했다. 14개 정의가 모두 일치했다.
- 잘못된 계정 유형 혼합과 관리자 값은 오류 3819, 존재하지 않는 소유자 참조는 1452, 관광지 기본 키 중복은 1062로 거부됐다. 별도 트랜잭션에서 실제 MyBatis Mapper로 프로젝트 등록, 소유자별 조회, 수정 충돌, 휴지통 이동과 복원을 검사한 후 롤백했다.
