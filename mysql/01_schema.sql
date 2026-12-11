-- MySQL
CREATE DATABASE IF NOT EXISTS canadian_cancer_analytics CHARACTER SET utf8mb4;
USE canadian_cancer_analytics;
CREATE TABLE IF NOT EXISTS stg_cancer_statistics (
 reporting_year SMALLINT, geography VARCHAR(120), geography_id VARCHAR(30), sex VARCHAR(30),
 cancer_type VARCHAR(255), population_structure VARCHAR(100), characteristic VARCHAR(120),
 unit_of_measure VARCHAR(100), unit_id INT, scalar_factor VARCHAR(30), scalar_id INT,
 vector_id VARCHAR(30), coordinate_code VARCHAR(40), value DECIMAL(18,4), status_code VARCHAR(10),
 symbol_value VARCHAR(10), terminated_value VARCHAR(10), decimals TINYINT
);
CREATE TABLE IF NOT EXISTS dim_year (reporting_year SMALLINT PRIMARY KEY);
CREATE TABLE IF NOT EXISTS dim_geography (
 geography_key INT AUTO_INCREMENT PRIMARY KEY, geography_name VARCHAR(120) NOT NULL UNIQUE,
 geography_id VARCHAR(30), is_aggregate BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE TABLE IF NOT EXISTS dim_sex (sex_key TINYINT AUTO_INCREMENT PRIMARY KEY, sex_name VARCHAR(30) UNIQUE);
CREATE TABLE IF NOT EXISTS dim_cancer_type (cancer_type_key INT AUTO_INCREMENT PRIMARY KEY, cancer_type_name VARCHAR(255) UNIQUE);
CREATE TABLE IF NOT EXISTS dim_characteristic (
 characteristic_key TINYINT AUTO_INCREMENT PRIMARY KEY, characteristic_name VARCHAR(120) UNIQUE,
 metric_group VARCHAR(30), unit_name VARCHAR(100)
);
CREATE TABLE IF NOT EXISTS fact_cancer_statistics (
 fact_id BIGINT AUTO_INCREMENT PRIMARY KEY, reporting_year SMALLINT NOT NULL,
 geography_key INT NOT NULL, sex_key TINYINT NOT NULL, cancer_type_key INT NOT NULL,
 characteristic_key TINYINT NOT NULL, value DECIMAL(18,4), status_code VARCHAR(10),
 vector_id VARCHAR(30), coordinate_code VARCHAR(40), decimals TINYINT,
 UNIQUE KEY uq_source_grain(reporting_year,geography_key,sex_key,cancer_type_key,characteristic_key),
 INDEX ix_year_metric(reporting_year,characteristic_key),
 INDEX ix_geo_year(geography_key,reporting_year),
 FOREIGN KEY(reporting_year) REFERENCES dim_year(reporting_year),
 FOREIGN KEY(geography_key) REFERENCES dim_geography(geography_key),
 FOREIGN KEY(sex_key) REFERENCES dim_sex(sex_key),
 FOREIGN KEY(cancer_type_key) REFERENCES dim_cancer_type(cancer_type_key),
 FOREIGN KEY(characteristic_key) REFERENCES dim_characteristic(characteristic_key)
);
