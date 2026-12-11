USE canadian_cancer_analytics;
-- Canada annual all-sites incidence rate, both sexes
SELECT f.reporting_year,f.value incidence_rate
FROM fact_cancer_statistics f JOIN dim_geography g USING(geography_key)
JOIN dim_sex s USING(sex_key) JOIN dim_cancer_type t USING(cancer_type_key)
JOIN dim_characteristic c USING(characteristic_key)
WHERE g.geography_name='Canada' AND s.sex_name='Both sexes'
AND t.cancer_type_name='Total, all primary sites of cancer [C00.0-C80.9]'
AND c.characteristic_name='Cancer incidence rate' ORDER BY f.reporting_year;
-- Latest province/territory comparison; Canada aggregates excluded
WITH latest AS (SELECT MAX(reporting_year) yr FROM dim_year)
SELECT g.geography_name,f.value incidence_rate
FROM fact_cancer_statistics f JOIN dim_geography g USING(geography_key)
JOIN dim_sex s USING(sex_key) JOIN dim_cancer_type t USING(cancer_type_key)
JOIN dim_characteristic c USING(characteristic_key) CROSS JOIN latest l
WHERE f.reporting_year=l.yr AND g.is_aggregate=FALSE AND s.sex_name='Both sexes'
AND t.cancer_type_name='Total, all primary sites of cancer [C00.0-C80.9]'
AND c.characteristic_name='Cancer incidence rate' ORDER BY f.value DESC;
-- Top 10 cancer types, Canada, both sexes, latest year
WITH latest AS (SELECT MAX(reporting_year) yr FROM dim_year)
SELECT t.cancer_type_name,f.value incidence_rate
FROM fact_cancer_statistics f JOIN dim_geography g USING(geography_key)
JOIN dim_sex s USING(sex_key) JOIN dim_cancer_type t USING(cancer_type_key)
JOIN dim_characteristic c USING(characteristic_key) CROSS JOIN latest l
WHERE f.reporting_year=l.yr AND g.geography_name='Canada' AND s.sex_name='Both sexes'
AND t.cancer_type_name NOT LIKE 'Total, all primary sites%'
AND c.characteristic_name='Cancer incidence rate' AND f.value IS NOT NULL
ORDER BY f.value DESC LIMIT 10;
-- Year-over-year rate change with LAG
WITH annual AS (
 SELECT f.reporting_year,f.value incidence_rate FROM fact_cancer_statistics f
 JOIN dim_geography g USING(geography_key) JOIN dim_sex s USING(sex_key)
 JOIN dim_cancer_type t USING(cancer_type_key) JOIN dim_characteristic c USING(characteristic_key)
 WHERE g.geography_name='Canada' AND s.sex_name='Both sexes'
 AND t.cancer_type_name='Total, all primary sites of cancer [C00.0-C80.9]'
 AND c.characteristic_name='Cancer incidence rate'
)
SELECT reporting_year,incidence_rate,LAG(incidence_rate) OVER(ORDER BY reporting_year) prior_rate,
 100*(incidence_rate-LAG(incidence_rate) OVER(ORDER BY reporting_year))/NULLIF(LAG(incidence_rate) OVER(ORDER BY reporting_year),0) yoy_pct
FROM annual ORDER BY reporting_year;
CREATE OR REPLACE VIEW vw_cancer_analytics AS
SELECT f.reporting_year,g.geography_name,g.is_aggregate,s.sex_name,t.cancer_type_name,
 c.characteristic_name,f.value,f.status_code,f.vector_id
FROM fact_cancer_statistics f JOIN dim_geography g USING(geography_key)
JOIN dim_sex s USING(sex_key) JOIN dim_cancer_type t USING(cancer_type_key)
JOIN dim_characteristic c USING(characteristic_key);
