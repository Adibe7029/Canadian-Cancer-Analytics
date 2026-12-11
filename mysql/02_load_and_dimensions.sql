USE canadian_cancer_analytics;
LOAD DATA LOCAL INFILE 'C:/CHANGE/TO/cancer_statistics_mysql.csv'
INTO TABLE stg_cancer_statistics CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(reporting_year,geography,geography_id,sex,cancer_type,population_structure,
 characteristic,unit_of_measure,unit_id,scalar_factor,scalar_id,vector_id,
 coordinate_code,value,status_code,symbol_value,terminated_value,decimals);
INSERT IGNORE INTO dim_year SELECT DISTINCT reporting_year FROM stg_cancer_statistics;
INSERT IGNORE INTO dim_geography(geography_name,geography_id,is_aggregate)
 SELECT DISTINCT geography,NULLIF(geography_id,''),geography LIKE 'Canada%' FROM stg_cancer_statistics;
INSERT IGNORE INTO dim_sex(sex_name) SELECT DISTINCT sex FROM stg_cancer_statistics;
INSERT IGNORE INTO dim_cancer_type(cancer_type_name) SELECT DISTINCT cancer_type FROM stg_cancer_statistics;
INSERT IGNORE INTO dim_characteristic(characteristic_name,metric_group,unit_name)
 SELECT DISTINCT characteristic,
 CASE WHEN characteristic LIKE '%cancer incidence rate%' THEN 'incidence_rate'
      WHEN characteristic LIKE '%average age%' THEN 'age'
      WHEN characteristic='Number of new cancer cases' THEN 'cases' ELSE 'other' END,
 unit_of_measure FROM stg_cancer_statistics;
INSERT INTO fact_cancer_statistics
 (reporting_year,geography_key,sex_key,cancer_type_key,characteristic_key,value,status_code,vector_id,coordinate_code,decimals)
SELECT s.reporting_year,g.geography_key,x.sex_key,t.cancer_type_key,c.characteristic_key,
 s.value,s.status_code,s.vector_id,s.coordinate_code,s.decimals
FROM stg_cancer_statistics s
JOIN dim_geography g ON g.geography_name=s.geography
JOIN dim_sex x ON x.sex_name=s.sex
JOIN dim_cancer_type t ON t.cancer_type_name=s.cancer_type
JOIN dim_characteristic c ON c.characteristic_name=s.characteristic
ON DUPLICATE KEY UPDATE value=VALUES(value),status_code=VALUES(status_code);
