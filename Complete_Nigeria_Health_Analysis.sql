-- ====================================
-- Phase1: 
-- ====================================

-- create `NigeriaHealthDB` database

CREATE DATABASE NigeriaHealthDB;
GO

-- create `NgHealthData` schema
CREATE SCHEMA NgHealthData;
GO



-- =====================================
-- Table 2: `disease_cases`
-- =====================================

CREATE TABLE NgHealthData.disease_cases (
	report_id VARCHAR(50) PRIMARY KEY NOT NULL,
	state VARCHAR(50),
	disease_name VARCHAR(255),
	report_month DATE,
	cases_reported INT,
	deaths_reported INT
);
GO

-- =====================================
-- Table 3: `health_facilities`
-- =====================================

CREATE TABLE NgHealthData.health_facilities (
	facility_id VARCHAR(50) PRIMARY KEY NOT NULL,
	facility_name VARCHAR(255),
	state VARCHAR(50),
	ownership VARCHAR(255),
	facility_type VARCHAR(50),
	capacity INT
);
GO

-- =====================================
-- Table 1: `admission`
-- =====================================

CREATE TABLE NgHealthData.admission (
	admission_id VARCHAR(50) PRIMARY KEY NOT NULL,
	facility_id VARCHAR(50) NOT NULL,
	patient_age_group VARCHAR(255),
	diagnosis VARCHAR(255),
	admission_date DATE,
	discharge_date DATE,
	treatment_cost_naira FLOAT,

	CONSTRAINT FK_Admission_facility
	FOREIGN KEY (facility_id) REFERENCES NgHealthData.health_facilities(facility_id)
);
GO

USE NigeriaHealthDB;
GO

-- 1. i had to Load the Facilities Data manually using `BULK INSERT...` Logic
CREATE TABLE admissions (
    admission_id VARCHAR(50) PRIMARY KEY,
    facility_id VARCHAR(50),
    patient_age_group VARCHAR(20),
    diagnosis VARCHAR(100),
    admission_date DATE,
    discharge_date DATE,
    treatment_cost_naira DECIMAL(18, 2),
    
    -- Establish referential integrity
    CONSTRAINT FK_Facility 
    FOREIGN KEY (facility_id) REFERENCES NgHealthData.health_facilities(facility_id)
);
GO

-- 3. Load the Admissions Data
BULK INSERT NgHealthData.admissions
FROM 'C:\Users\Admin\Desktop\SQL_project1\admissions.csv' -- MAKE SURE THIS PATH IS CORRECT
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);
GO

-- ====================================
-- Phase 2. Data Validation & Quality Assurance
-- ====================================

USE NigeriaHealthDB;
GO

-- Identify nulls

-- ====================================
-- Table 1: admmisions
-- ====================================

SELECT
	COUNT(*) AS admissions_total_rows,
	SUM(CASE WHEN admission_id IS NULL THEN 1 ELSE 0 END) admission_id_total_nulls,
	SUM(CASE WHEN facility_id IS NULL THEN 1 ELSE 0 END) facility_id_total_nulls,
	SUM(CASE WHEN patient_age_group IS NULL THEN 1 ELSE 0 END) patient_age_group_total_nulls,
	SUM(CASE WHEN diagnosis IS NULL THEN 1 ELSE 0 END) diagnosis_total_nulls,
	SUM(CASE WHEN admission_date IS NULL THEN 1 ELSE 0 END) admission_date_total_nulls,
	SUM(CASE WHEN discharge_date IS NULL THEN 1 ELSE 0 END) discharge_date_total_nulls,
	SUM(CASE WHEN treatment_cost_naira IS NULL THEN 1 ELSE 0 END)treatment_cost_naira_total_nulls
FROM NgHealthData.admissions;
GO

-- ====================================
-- Table 2: disease_cases
-- ====================================

SELECT
	COUNT(*) AS disease_cases_total_rows,
	SUM(CASE WHEN report_id IS NULL THEN 1 ELSE 0 END) AS report_id_total_nulls,
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS state_total_nulls,
	SUM(CASE WHEN disease_name IS NULL THEN 1 ELSE 0 END) AS disease_name_total_nulls,
	SUM(CASE WHEN report_month IS NULL THEN 1 ELSE 0 END) AS report_month_total_nulls,
	SUM(CASE WHEN cases_reported IS NULL THEN 1 ELSE 0 END) AS cases_reported_total_nulls,
	SUM(CASE WHEN deaths_reported IS NULL THEN 1 ELSE 0 END) AS deaths_reported_total_nulls
FROM NgHealthData.disease_cases;
GO

-- ====================================
-- Table 3: health_facilities
-- ====================================

SELECT
	COUNT(*) AS health_facilities_total_rows,
	SUM(CASE WHEN facility_id IS NULL THEN 1 ELSE 0 END) AS facility_id_total_nulls,
	SUM(CASE WHEN facility_name IS NULL THEN 1 ELSE 0 END) AS facility_name_total_nulls,
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS state_total_nulls,
	SUM(CASE WHEN ownership IS NULL THEN 1 ELSE 0 END) AS ownership_total_nulls,
	SUM(CASE WHEN facility_type IS NULL THEN 1 ELSE 0 END) AS facility_type_total_nulls,
	SUM(CASE WHEN capacity IS NULL THEN 1 ELSE 0 END) AS capacity_total_nulls
FROM NgHealthData.health_facilities;
GO

-- Check for duplicates

-- ====================================
-- Table 1: admissions
-- ====================================

WITH CTE_admissions_duplicates AS(
	SELECT
		*,
		ROW_NUMBER() OVER ( PARTITION BY facility_id,
										 patient_age_group,
										 diagnosis,
										 admission_date,
										 discharge_date,
										 treatment_cost_naira
							ORDER BY	admission_id
							) AS admission_duplicates
	FROM NgHealthData.admissions					 
)
	SELECT 
		COUNT(*) AS admissions_total_duplicates
	FROM CTE_admissions_duplicates
	WHERE admission_duplicates > 1;
GO

-- ====================================
-- Table 2: disease_cases
-- ====================================

WITH CTE_disease_cases_duplicates AS(
	SELECT
		*,
		ROW_NUMBER() OVER ( PARTITION BY state,
										 disease_name,
										 report_month,
										 cases_reported,
										 deaths_reported
							ORDER BY	report_id
							) AS disease_cases_duplicates
	FROM NgHealthData.disease_cases					 
)
	SELECT 
		COUNT(*) AS disease_cases_total_duplicates
	FROM CTE_disease_cases_duplicates
	WHERE disease_cases_duplicates > 1;
GO

-- ====================================
-- Table 3: health_facilities
-- ====================================

WITH CTE_health_facilities_duplicates AS(
	SELECT
		*,
		ROW_NUMBER() OVER ( PARTITION BY facility_name,
										 state,
										 ownership,
										 facility_type,
										 capacity
							ORDER BY	facility_id
							) AS health_facilities_duplicates
	FROM NgHealthData.health_facilities					 
)
	SELECT 
		COUNT(*) AS health_facilities_total_duplicates
	FROM CTE_health_facilities_duplicates
	WHERE health_facilities_duplicates > 1;
GO

-- Verify logical integrity (e.g., ensure no discharge_date occurs before an admission_date).

SELECT COUNT(*) AS time_travel_errors
FROM NgHealthData.admissions
WHERE discharge_date < admission_date;
GO

-- Data dictionary 

-- ====================================
-- Table 1: admissions
-- ====================================

/*
	{
		"admission_id" (PK): "Unique patient encounter ID",
		"facility_id" (FK): "Links to health_facilities",
		"patient_age_group": "specific age category (such as infants, children, or adults) that a patient falls into based on their age in years or months.",
		"diagnosis": "official medical name or label given by a healthcare provider to explain the specific illness, injury, or health condition affecting a patient.",
		"admission_date": "official date a patient is formally registered to stay in the hospital for treatment or observation.",
		"discharge_date": "official date a patient is formally released from a healthcare facility after receiving treatment or being declared fit to leave.",
		"treatment_cost_naira": "total amount of money in Naira (₦) charged to a patient for all the medical services, drugs, and care they received during their visit." 
	}
*/
-- ====================================
-- Table 2: disease_cases
-- ====================================

/*
	{
		"report_id (PK)": "Unique record identifier.",
		"state": "name of one of the 36 states (or the Federal Capital Territory, Abuja) where a specific health facility is physically located",
		"disease_name": "official medical label for the specific sickness or health condition that a patient is suffering from.",
		"report_month" :"the specific calendar month for which a health facility's patient activities, services, and stock levels are being summarized and submitted to the government.", 
		"cases_reprted": "the total number of times a specific disease or health condition was diagnosed and recorded at a facility during a particular time period.",
		"deaths_reported" : "total number of patients who passed away while receiving care at a facility for a specific illness during a certain period."
	}
*/

-- ====================================
-- Table 3: health_facilities
-- ====================================
/*
	{
		"facility_id" (PK): "Unique alphanumeric identifier",
		"facility_name": "official business or operational name of a specific place where people go to receive medical care, such as a hospital",
		"state": "name of one of the 36 states (or the Federal Capital Territory, Abuja) where a specific health facility is physically located",
		"ownership": "dentifies whether a medical facility is run by the government or by a private individual or organization",
		"facility_type": "category or "level" of medical care a center is equipped to provide, such as a basic clinic, a general hospital, or a large teaching hospital.",
		"capacity": "maximum number of patients a facility is officially built and equipped to care for at any given time, usually measured by the number of available hospital beds"
	}
*/

/*
	Data Quality Observations

Completeness: The dataset is highly complete. Nulls are logically consistent (e.g., missing discharge dates logically represent ongoing hospital stays rather than data pipeline errors).

Uniqueness: A CTE analysis using ROW_NUMBER() revealed heavy attribute-level duplication in the health_facilities table (e.g., thousands of clinics sharing the exact name "Lagos State PHC"). This highlights a real-world naming convention issue, enforcing the necessity of strictly using facility_id for joins rather than string-matching on names.

Validity: Date logic was validated. No records exist where a discharge date precedes an admission date, ensuring temporal integrity for length-of-stay calculations.

*/


-- ====================================
-- Phase 3: Core Health Analysis Tasks
-- ====================================

USE NigeriaHealthDB;
GO

-- Calculate facility count by state and by ownership type (government vs private vs NGO).

SELECT
	state,
	ownership,
	COUNT(*) AS facility_count
FROM NgHealthData.health_facilities
GROUP BY state, ownership
ORDER BY facility_count DESC;
GO

-- Calculate total admissions by facility type.

SELECT
	h.facility_type AS facility_type,
	COUNT(*) AS total_admissions
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	ON h.facility_id = a.facility_id
GROUP BY h.facility_type;
GO

/*
WITH CTE_PK_check_duplicate AS (
	SELECT
		facility_id,
		ROW_NUMBER() OVER ( PARTITION BY facility_id ORDER BY facility_id) AS PK_duplicates
	FROM NgHealthData.health_facilities
)
DELETE FROM CTE_PK_check_duplicate
WHERE PK_duplicates > 1
*/

-- =====================================================
-- Phase 4. Intermediate Disease and Facility Analysis
-- =====================================================

USE NigeriaHealthDB;
GO

-- Calculate the overall Case Fatality Rate (Deaths / Cases) for each disease.

SELECT
    disease_name AS Disease,
    SUM(CAST(cases_reported AS INT) ) AS Total_Cases,
    SUM(CAST(deaths_reported AS INT) ) AS Total_Deaths,
    
    -- The Pro Formula: Multiply by 100.0 to force decimals and get the percentage
    (SUM(CAST(deaths_reported AS INT)) * 100.0) / NULLIF(SUM(CAST(cases_reported AS INT)), 0) AS Case_Fatality_Rate_Pct
    
FROM NgHealthData.disease_cases
GROUP BY disease_name
ORDER BY Case_Fatality_Rate_Pct DESC;
GO

-- Identify which state has the highest overall disease burden.

SELECT TOP 1
	state,
	SUM( CAST(cases_reported AS INt) ) AS highest_overall_disease_burden
FROM NgHealthData.disease_cases
GROUP BY state
ORDER BY highest_overall_disease_burden DESC
GO

-- Compare average treatment costs between government and private facilities.

SELECT
	h.ownership AS ownership,
	ROUND(AVG( CAST(a.treatment_cost_naira AS FLOAT) ), 2) AS avg_treatment_costs
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	on h.facility_id = a.facility_id
WHERE h.ownership = 'Private' OR h.ownership = 'Government'
GROUP BY h.ownership
ORDER BY avg_treatment_costs DESC;
GO

-- =====================================================
-- Phase 5. Multi-Table Analytical Queries
-- =====================================================

-- Join admissions with health_facilities to analyze admission patterns by facility type.

SELECT
	h.facility_type,
	COUNT(admission_id) AS admission_patterns
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	ON h.facility_id = a.facility_id
GROUP BY h.facility_type
ORDER BY admission_patterns DESC;
GO

-- Analyze the average length of stay (in days) by diagnosis and facility ownership.

SELECT
	h.ownership AS facility_ownership,
	a.diagnosis AS diagnosis,	
	AVG( DATEDIFF(day, CAST(a.admission_date AS DATE), CAST( a.discharge_date AS DATE) ) ) AS  avg_length_of_stay
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	ON h.facility_id = a.facility_id
GROUP BY a.diagnosis, h.ownership
ORDER BY avg_length_of_stay;
GO

-- a query that joins health_facilities and admissions to find the Total Treatment Revenue (SUM(treatment_cost_naira)), 
-- grouped by State and Facility Type. Order it to show the most profitable combinations at the top.

SELECT
	h.state AS State,
	h.facility_type AS Facility_type,
	SUM(CAST(a.treatment_cost_naira AS FLOAT) ) AS Total_Treatment_Revenue
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	ON h.facility_id = a.facility_id
GROUP BY h.state, h.facility_type
ORDER BY Total_Treatment_Revenue DESC;
GO


/*
	-- To achieve these insights, an INNER JOIN was utilized to bridge the transactional admission table with the dimensional health_facilities table. 
	-- The join was executed on the facility_id Primary/Foreign Key relationship. 
	-- This allowed us to append static facility attributes (like ownership and state) to 
	--  individual patient records, enabling aggregate analysis across categorical dimensions.
*/

-- =====================================================
-- Phase 6. Window Function Application
-- =====================================================

-- Rank states by total disease cases per year using RANK().
USE NigeriaHealthDB;
GO

SELECT
	state,
    YEAR(CAST(report_month AS DATE) ) AS report_year, 
	SUM( CAST(cases_reported AS INT) ) AS total_disease_cases,
	RANK() OVER ( 
        PARTITION BY YEAR( CAST(report_month AS DATE) ) 
        ORDER BY SUM( CAST(cases_reported AS INT) ) DESC
    ) AS rank_state_total_disease_case
FROM NgHealthData.disease_cases
GROUP BY state, YEAR( CAST(report_month AS DATE) );
GO

-- Compare individual facility admission counts to their specific state's average using AVG() OVER()

SELECT
	h.state,
	h.facility_name,
	COUNT(a.admission_id) AS facility_admission_count,
    -- Your exact logic, just applied to the joined admissions count!
	ROUND(AVG( CAST(COUNT(a.admission_id) AS FLOAT) ) OVER ( PARTITION BY h.state ), 2) AS state_average
FROM NgHealthData.health_facilities AS h
JOIN NgHealthData.admissions AS a  -- We must join the patient records!
    ON h.facility_id = a.facility_id
GROUP BY h.facility_name, h.state
ORDER BY h.state, facility_admission_count DESC;
GO

-- =====================================================
-- Phase 7. Time and Conditional Logic
-- =====================================================

-- Categorize disease outbreaks by severity (Low, Moderate, High) using standard deviations or percentile thresholds.

WITH CTE_disease_outbreak_severity AS (
	SELECT
		disease_name,
		AVG( CAST(deaths_reported AS FLOAT) ) AS avg_deaths_reported,
		NTILE(3) OVER (ORDER BY AVG( CAST(deaths_reported AS INT) ) DESC) AS diseases_outbreak_severity
	FROM NgHealthData.disease_cases
	GROUP BY disease_name
)
	SELECT
		disease_name,
		ROUND(avg_deaths_reported, 2) AS avg_death_reported,
		CASE WHEN diseases_outbreak_severity = 1 THEN 'High'
			 WHEN diseases_outbreak_severity =2 THEN 'Medium'
			ELSE 'Low'
		END AS diseases_outbreak_severity
	FROM CTE_disease_outbreak_severity;
GO

-- Create treatment cost bands (Affordable, Moderate, Expensive) using CASE statements.

WITH CTE_treatment_cost_bands AS (
	SELECT
		facility_id,
		CAST(treatment_cost_naira AS fLOAT) AS treatment_cost,
		NTILE(3) OVER ( ORDER BY treatment_cost_naira ) AS cost_bands
	FROM NgHealthData.admissions
)
	SELECT
	Nhf.facility_name AS facility,
	CAST(tcb.treatment_cost AS INT) AS Treatment_Cost,
	CASE WHEN cost_bands = 1 THEN 'Affordable'
		 WHEN cost_bands = 2 Then 'Moderate'
		 WHEN cost_bands = 3 THEN 'Expensive'
	END AS treatment_cost_bands
	FROM CTE_treatment_cost_bands AS tcb
	JOIN NgHealthData.health_facilities AS Nhf
		ON Nhf.facility_id = tcb.facility_id
	ORDER BY tcb.treatment_cost DESC;
GO

-- =====================================================
-- Phase 8. Policy-Focused Reporting
-- =====================================================

USE NigeriaHealthDB;
GO

-- Which 5 states have the highest Malaria case fatality rates?
WITH CTE_state_highMalaria_cfr AS (
	SELECT
		state,
		ROUND(SUM( CAST(cases_reported AS FLOAT) ), 2) AS sum_case_reported,
		ROUND(SUM( CAST(deaths_reported AS FLOAT) ), 2) AS sum_death_reported,
		ROUND((SUM( CAST(deaths_reported AS INT) ) * 100.0 / SUM( CAST(cases_reported AS INT) ) ), 2) AS case_fatality_rate
	FROM NgHealthData.disease_cases
	WHERE disease_name = 'Malaria'
	GROUP BY state
) 
	SELECT TOP 5
		state AS top_5_state_with_high_malaria_cfr,
		case_fatality_rate
	FROM CTE_state_highMalaria_cfr
	ORDER BY case_fatality_rate DESC;
GO

-- Which facility types are handling the highest volume of trauma cases?

SELECT 
	h.facility_type,
	COUNT(*) AS highest_volume_of_trauma_cases
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	ON h.facility_id = a.facility_id
WHERE a.diagnosis = 'Trauma'
GROUP BY h.facility_type
ORDER BY highest_volume_of_trauma_cases DESC

-- What is the trend of admission costs across different age groups in private versus public hospitals?

SELECT
	COALESCE(a.patient_age_group, 'Unknown') AS age_groups,
	h.ownership AS ownership,
	ROUND(AVG (CAST(a.treatment_cost_naira AS FLOAT) ), 2) AS admission_cost
FROM NgHealthData.admissions AS a
JOIN NgHealthData.health_facilities AS h
	ON h.facility_id = a.facility_id
WHERE ownership IN ('Private', 'Government')
GROUP BY a.patient_age_group, h.ownership
ORDER BY admission_cost



