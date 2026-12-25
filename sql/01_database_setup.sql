-- =====================================================
-- ANKARA URBAN HEAT AND GREEN SPACE ACCESSIBILITY
-- DATABASE SETUP
-- PostgreSQL / PostGIS
-- =====================================================


-- 1. POSTGIS EXTENSION

CREATE EXTENSION IF NOT EXISTS postgis;


-- 2. DATABASE TABLES

CREATE TABLE IF NOT EXISTS neighborhood (
    neighborhood_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    district VARCHAR(100),
    boundary GEOMETRY(MULTIPOLYGON, 32636),
    is_synthetic BOOLEAN NOT NULL DEFAULT FALSE
);


CREATE TABLE IF NOT EXISTS land_cover_class (
    class_id SERIAL PRIMARY KEY,
    corine_code VARCHAR(10),
    class_name VARCHAR(150) NOT NULL,
    heat_potential_score INTEGER
        CHECK (heat_potential_score BETWEEN 1 AND 5),
    is_synthetic BOOLEAN NOT NULL DEFAULT FALSE
);


CREATE TABLE IF NOT EXISTS land_cover (
    land_cover_id SERIAL PRIMARY KEY,
    neighborhood_id INTEGER REFERENCES neighborhood(neighborhood_id),
    class_id INTEGER REFERENCES land_cover_class(class_id),
    area_ha DOUBLE PRECISION,
    geom GEOMETRY(MULTIPOLYGON, 32636),
    is_synthetic BOOLEAN NOT NULL DEFAULT FALSE
);


CREATE TABLE IF NOT EXISTS green_space (
    green_space_id SERIAL PRIMARY KEY,
    neighborhood_id INTEGER REFERENCES neighborhood(neighborhood_id),
    name VARCHAR(150),
    green_space_type VARCHAR(50),
    geom GEOMETRY(MULTIPOLYGON, 32636),
    is_synthetic BOOLEAN NOT NULL DEFAULT FALSE
);


CREATE TABLE IF NOT EXISTS heat_assessment (
    assessment_id SERIAL PRIMARY KEY,
    neighborhood_id INTEGER REFERENCES neighborhood(neighborhood_id),
    heat_potential_index DOUBLE PRECISION,
    risk_category VARCHAR(50),
    assessment_date DATE,
    is_synthetic BOOLEAN NOT NULL DEFAULT FALSE
);


CREATE TABLE IF NOT EXISTS accessibility_analysis (
    accessibility_id SERIAL PRIMARY KEY,
    neighborhood_id INTEGER REFERENCES neighborhood(neighborhood_id),
    green_space_id INTEGER REFERENCES green_space(green_space_id),
    proximity_distance_m DOUBLE PRECISION,
    accessibility_category VARCHAR(50),
    is_synthetic BOOLEAN NOT NULL DEFAULT FALSE
);


-- 3. ENSURE SYNTHETIC DATA FLAGS EXIST

ALTER TABLE neighborhood
ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE land_cover_class
ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE land_cover
ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE green_space
ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE heat_assessment
ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE accessibility_analysis
ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;


-- 4. INSERT ANKARA STUDY AREA

INSERT INTO neighborhood (
    name,
    district,
    boundary,
    is_synthetic
)
SELECT
    'Ankara Çalışma Alanı',
    NULL,
    ST_Multi(geom),
    FALSE
FROM "ankara_32636 — ankara_boundary__32636"
WHERE "NAME_1" = 'Ankara'
  AND geom IS NOT NULL;


-- 5. IMPORT CORINE LAND COVER CLASSES

INSERT INTO land_cover_class (
    corine_code,
    class_name,
    heat_potential_score,
    is_synthetic
)
SELECT DISTINCT
    "Kod2018"::VARCHAR,
    "SinifAdi",
    "heat_score",
    FALSE
FROM corine_ankara
WHERE
    "Kod2018" IS NOT NULL
    AND "SinifAdi" IS NOT NULL
    AND "heat_score" IS NOT NULL;


-- 6. IMPORT CORINE POLYGONS

INSERT INTO land_cover (
    neighborhood_id,
    class_id,
    area_ha,
    geom,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    lc.class_id,
    c.area_calc_ha,
    ST_Multi(c.geom),
    FALSE
FROM corine_ankara AS c
JOIN land_cover_class AS lc
    ON lc.corine_code = c."Kod2018"::VARCHAR
   AND lc.class_name = c."SinifAdi"
JOIN neighborhood AS n
    ON n.name = 'Ankara Çalışma Alanı'
WHERE c.area_calc_ha IS NOT NULL;


-- 7. IMPORT OPENSTREETMAP PARK DATA

INSERT INTO green_space (
    neighborhood_id,
    name,
    green_space_type,
    geom,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    NULLIF(p.name, ''),
    p.leisure,
    ST_Multi(p.geom),
    FALSE
FROM ankara_parks AS p
CROSS JOIN neighborhood AS n
WHERE
    p.geom IS NOT NULL
    AND n.name = 'Ankara Çalışma Alanı';


-- 8. INSERT HEAT ASSESSMENT

INSERT INTO heat_assessment (
    neighborhood_id,
    heat_potential_index,
    risk_category,
    assessment_date,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    2.120,
    'Düşük-Orta',
    CURRENT_DATE,
    FALSE
FROM neighborhood AS n
WHERE n.name = 'Ankara Çalışma Alanı';


-- 9. INSERT ACCESSIBILITY ANALYSIS

INSERT INTO accessibility_analysis (
    neighborhood_id,
    green_space_id,
    proximity_distance_m,
    accessibility_category,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    NULL,
    300,
    '300 metre yakınlık analizi',
    FALSE
FROM neighborhood AS n
WHERE n.name = 'Ankara Çalışma Alanı';


-- =====================================================
-- 10. SYNTHETIC SAMPLE DATA
-- 200 RECORDS FOR EACH TABLE
-- =====================================================


-- 10.1 SYNTHETIC NEIGHBORHOODS

INSERT INTO neighborhood (
    name,
    district,
    boundary,
    is_synthetic
)
SELECT
    'Synthetic Neighborhood ' || LPAD(i::TEXT, 3, '0'),
    'Synthetic Sample',
    NULL,
    TRUE
FROM generate_series(1, 200) AS i;


-- 10.2 SYNTHETIC LAND COVER CLASSES

INSERT INTO land_cover_class (
    corine_code,
    class_name,
    heat_potential_score,
    is_synthetic
)
SELECT
    'SYN' || LPAD(i::TEXT, 3, '0'),
    'Synthetic Land Cover Class ' || i,
    ((i - 1) % 5) + 1,
    TRUE
FROM generate_series(1, 200) AS i;


-- 10.3 SYNTHETIC LAND COVER RECORDS

INSERT INTO land_cover (
    neighborhood_id,
    class_id,
    area_ha,
    geom,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    c.class_id,
    i * 1.25,
    NULL,
    TRUE
FROM generate_series(1, 200) AS i
JOIN neighborhood AS n
    ON n.name = 'Synthetic Neighborhood '
       || LPAD(i::TEXT, 3, '0')
JOIN land_cover_class AS c
    ON c.corine_code = 'SYN' || LPAD(i::TEXT, 3, '0');


-- 10.4 SYNTHETIC GREEN SPACE RECORDS

INSERT INTO green_space (
    neighborhood_id,
    name,
    green_space_type,
    geom,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    'Synthetic Green Space ' || LPAD(i::TEXT, 3, '0'),
    'Synthetic Sample',
    NULL,
    TRUE
FROM generate_series(1, 200) AS i
JOIN neighborhood AS n
    ON n.name = 'Synthetic Neighborhood '
       || LPAD(i::TEXT, 3, '0');


-- 10.5 SYNTHETIC HEAT ASSESSMENTS

INSERT INTO heat_assessment (
    neighborhood_id,
    heat_potential_index,
    risk_category,
    assessment_date,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    1.0 + ((i - 1) % 41) * 0.1,
    CASE
        WHEN ((i - 1) % 41) < 10 THEN 'Low'
        WHEN ((i - 1) % 41) < 25 THEN 'Moderate'
        ELSE 'High'
    END,
    CURRENT_DATE,
    TRUE
FROM generate_series(1, 200) AS i
JOIN neighborhood AS n
    ON n.name = 'Synthetic Neighborhood '
       || LPAD(i::TEXT, 3, '0');


-- 10.6 SYNTHETIC ACCESSIBILITY RECORDS

INSERT INTO accessibility_analysis (
    neighborhood_id,
    green_space_id,
    proximity_distance_m,
    accessibility_category,
    is_synthetic
)
SELECT
    n.neighborhood_id,
    g.green_space_id,
    300,
    'Synthetic 300m Proximity Test',
    TRUE
FROM generate_series(1, 200) AS i
JOIN neighborhood AS n
    ON n.name = 'Synthetic Neighborhood '
       || LPAD(i::TEXT, 3, '0')
JOIN green_space AS g
    ON g.name = 'Synthetic Green Space '
       || LPAD(i::TEXT, 3, '0');


-- =====================================================
-- END OF DATABASE SETUP
-- =====================================================