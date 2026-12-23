-- MySQL 8.4 / 읽기 전용. 09와 tourism_places.sql을 적용한 DB에서 실행한다.
SET NAMES utf8mb4;
WITH stat AS (
 SELECT COUNT(*) AS n, COUNT(DISTINCT content_id) AS ids, COUNT(DISTINCT content_type_id) AS types,
        SUM(snapshot_date='2026-11-30') AS first_snapshot, SUM(snapshot_date='2026-12-22') AS second_snapshot,
        SUM(JSON_UNQUOTE(JSON_EXTRACT(source_listing, '$.contentid')) = CAST(content_id AS CHAR)) AS matched,
        COUNT(overview) AS descriptions, COUNT(visit_info) AS visit_rows, COUNT(image_url) AS image_rows,
        SUM(image_license='Type1') AS type1, SUM(image_license='Type3') AS type3,
        SUM(image_license IS NULL) AS unknown_license,
        SUM(longitude BETWEEN -180 AND 180 AND latitude BETWEEN -90 AND 90) AS located
 FROM tourism_places
)
SELECT IF(n=49788 AND ids=49788 AND types=7 AND first_snapshot=15380 AND second_snapshot=34408
  AND matched=49788 AND descriptions=48803 AND visit_rows=48473 AND image_rows=41989
  AND type1=7429 AND type3=7075 AND unknown_license=35284 AND located=49778,'PASS','CHECK') AS verdict, stat.*
FROM stat;

WITH wanted AS (
 SELECT 12 AS code, 12681 AS n UNION ALL SELECT 14,2830 UNION ALL SELECT 15,888
 UNION ALL SELECT 28,3695 UNION ALL SELECT 32,3126 UNION ALL SELECT 38,12277 UNION ALL SELECT 39,14291
)
SELECT w.code, w.n AS expected, COUNT(p.content_id) AS observed,
       IF(COUNT(p.content_id)=w.n,'PASS','CHECK') AS verdict
FROM wanted w LEFT JOIN tourism_places p ON w.code=p.content_type_id
GROUP BY w.code,w.n ORDER BY w.code;

-- TourismPlaceMapper.evidence의 지역 필터와 단일 키워드 점수를 재현한다.
-- 결과 첫 행은 해운대해수욕장, content_id=126081, score=8이다.
SELECT content_id,title,address,
  6*(LOCATE('해운대해수욕장',title)>0) +
  2*(LOCATE('해운대해수욕장',COALESCE(overview,''))>0) +
    (LOCATE('해운대해수욕장',COALESCE(CAST(visit_info AS CHAR),''))>0) AS score
FROM tourism_places
WHERE region_code='26' AND SUBSTRING_INDEX(SUBSTRING_INDEX(TRIM(address),' ',2),' ',-1)='해운대구'
ORDER BY score DESC, source_modified_at DESC, content_id LIMIT 10;
