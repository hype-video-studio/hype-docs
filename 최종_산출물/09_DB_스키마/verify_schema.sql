-- MySQL 8.4. 조회 전용. 먼저 Schema.sql을 실행한 검토 DB를 선택한다.
SET NAMES utf8mb4;
SELECT DATABASE() AS selected_database, VERSION() AS mysql_version;

-- 14 tables / 124 columns / 14 PK / 11 FK / 5 UNIQUE / 2 CHECK / 27 indexes (PK 포함)
WITH counts AS (
 SELECT 'tables' AS item, 14 AS expected, COUNT(*) AS observed
 FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE' AND table_name<>'flyway_schema_history'
 UNION ALL SELECT 'columns', 124, COUNT(*) FROM information_schema.columns
 WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history'
 UNION ALL SELECT 'primary_keys',14, COUNT(*) FROM information_schema.table_constraints
 WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history' AND constraint_type='PRIMARY KEY'
 UNION ALL SELECT 'foreign_keys',11, COUNT(*) FROM information_schema.table_constraints
 WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history' AND constraint_type='FOREIGN KEY'
 UNION ALL SELECT 'unique_keys',5, COUNT(*) FROM information_schema.table_constraints
 WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history' AND constraint_type='UNIQUE'
 UNION ALL SELECT 'checks',2, COUNT(*) FROM information_schema.table_constraints
 WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history' AND constraint_type='CHECK'
 UNION ALL SELECT 'indexes',27, COUNT(DISTINCT table_name,index_name) FROM information_schema.statistics
 WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history'
)
SELECT item, expected, observed, IF(expected=observed,'PASS','CHECK') AS verdict FROM counts;

-- ERD의 테이블과 대조한다. 누락된 테이블도 출력한다.
WITH expected AS (
 SELECT 'users' AS tbl,10 AS cols UNION ALL SELECT 'SPRING_SESSION',7
 UNION ALL SELECT 'SPRING_SESSION_ATTRIBUTES',3 UNION ALL SELECT 'tourism_places',26
 UNION ALL SELECT 'flow',11 UNION ALL SELECT 'flow_studio',19
 UNION ALL SELECT 'studio_video_version',9 UNION ALL SELECT 'studio_external_video',11
 UNION ALL SELECT 'studio_audio_media',5 UNION ALL SELECT 'studio_visual_media',6
 UNION ALL SELECT 'studio_audio_edit',4 UNION ALL SELECT 'studio_picture_timeline',7
 UNION ALL SELECT 'studio_edit_request',2 UNION ALL SELECT 'studio_export_history',4
)
SELECT e.tbl, e.cols AS expected, COUNT(c.column_name) AS observed,
       IF(COUNT(c.column_name)=e.cols,'PASS','CHECK') AS verdict
FROM expected e LEFT JOIN information_schema.columns c
ON c.table_schema=DATABASE() AND c.table_name=e.tbl
GROUP BY e.tbl,e.cols ORDER BY e.tbl;

-- FK의 대상 및 삭제 동작
SELECT k.table_name, k.column_name, k.referenced_table_name, k.referenced_column_name, r.delete_rule
FROM information_schema.key_column_usage k JOIN information_schema.referential_constraints r
ON r.constraint_schema=k.constraint_schema AND r.table_name=k.table_name AND r.constraint_name=k.constraint_name
WHERE k.table_schema=DATABASE() AND k.referenced_table_name IS NOT NULL
ORDER BY k.table_name,k.ordinal_position;

-- 인덱스별 열 순서
SELECT table_name, index_name, GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ', ') AS key_columns
FROM information_schema.statistics
WHERE table_schema=DATABASE() AND table_name<>'flyway_schema_history'
GROUP BY table_name,index_name ORDER BY table_name,index_name;
