-- 1. Isı potansiyeli puanlarına göre alan dağılımı

SELECT
    lc_class.heat_potential_score,
    COUNT(*) AS polygon_count,
    ROUND(SUM(lc.area_ha)::numeric, 2) AS total_area_ha,
    ROUND(
        (
            SUM(lc.area_ha) /
            (SELECT SUM(area_ha)
             FROM land_cover
             WHERE is_synthetic = FALSE) * 100
        )::numeric,
        2
    ) AS area_percentage
FROM land_cover AS lc
JOIN land_cover_class AS lc_class
    ON lc.class_id = lc_class.class_id
WHERE
    lc.is_synthetic = FALSE
    AND lc_class.is_synthetic = FALSE
GROUP BY lc_class.heat_potential_score
ORDER BY lc_class.heat_potential_score;

-- 2. Parkların 300 metre yakınlık alanı

SELECT
    COUNT(*) AS buffer_count,
    ROUND(
        (ST_Area(ST_Union(geom)) / 10000)::numeric,
        2
    ) AS buffer_area_ha
FROM parks_buffer_300m_ankara;

-- 3. Park yakınlık alanlarıyla kesişen CORINE poligonları

SELECT
    COUNT(DISTINCT lc.land_cover_id) AS intersecting_polygons,
    ROUND(
        (
            SUM(ST_Area(ST_Intersection(lc.geom, b.geom))) / 10000
        )::numeric,
        2
    ) AS intersecting_area_ha
FROM land_cover AS lc
JOIN parks_buffer_300m_ankara AS b
    ON ST_Intersects(lc.geom, b.geom)
WHERE lc.is_synthetic = FALSE;

	-- 4. Park yakınlık alanındaki ısı potansiyeli dağılımı

SELECT
    lcc.heat_potential_score,
    COUNT(DISTINCT lc.land_cover_id) AS polygon_count,
    ROUND(
        (
            SUM(ST_Area(ST_Intersection(lc.geom, b.geom))) / 10000
        )::numeric,
        2
    ) AS area_ha
FROM land_cover AS lc
JOIN land_cover_class AS lcc
    ON lc.class_id = lcc.class_id
JOIN parks_buffer_300m_ankara AS b
    ON ST_Intersects(lc.geom, b.geom)
WHERE
    lc.is_synthetic = FALSE
    AND lcc.is_synthetic = FALSE
GROUP BY lcc.heat_potential_score
ORDER BY lcc.heat_potential_score;

-- 5. Park alanlarıyla CORINE sınıflarının kesişimi

SELECT
    lcc.heat_potential_score,
    COUNT(DISTINCT gs.green_space_id) AS park_count,
    COUNT(DISTINCT lc.land_cover_id) AS corine_polygon_count,
    ROUND(
        (
            SUM(ST_Area(ST_Intersection(gs.geom, lc.geom))) / 10000
        )::numeric,
        2
    ) AS intersection_area_ha
FROM green_space AS gs
JOIN land_cover AS lc
    ON ST_Intersects(gs.geom, lc.geom)
JOIN land_cover_class AS lcc
    ON lc.class_id = lcc.class_id
WHERE
    gs.is_synthetic = FALSE
    AND lc.is_synthetic = FALSE
    AND lcc.is_synthetic = FALSE
GROUP BY lcc.heat_potential_score
ORDER BY lcc.heat_potential_score;