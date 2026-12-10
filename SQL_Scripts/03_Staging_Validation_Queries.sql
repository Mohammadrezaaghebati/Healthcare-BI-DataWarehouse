/* ============================================================================
   Project:     Healthcare BI & Data Warehouse (HCAHPS & PQI Analytics)
   Layer:       Staging Layer - Data Validation & Profiling
   Database:    Healthcare_staging
   Description: Verification queries to validate record counts after SSIS 
                ingestion and profile geographic granularity/casing across 
                both datasets prior to Data Warehouse loading.
============================================================================ */

USE [Healthcare_staging];
GO

/* ----------------------------------------------------------------------------
   1. Row Count Verification (Dataset 1: HCAHPS Survey)
   Expected: ~512,209 survey records, 4,787 unique facilities, 107 measures
---------------------------------------------------------------------------- */
SELECT COUNT(*) AS Fact_Survey_Count   FROM [dbo].[fact_patient_survey];
SELECT COUNT(*) AS Dim_Facility_Count  FROM [dbo].[DIM_facility];
SELECT COUNT(*) AS Dim_Measure_Count   FROM [dbo].[Dim_Measure];
GO

/* ----------------------------------------------------------------------------
   2. Row Count Verification (Dataset 2: PQI Clinical Indicators)
   Expected: 14,112 clinical rate records, 21 unique PQI conditions
---------------------------------------------------------------------------- */
SELECT COUNT(*) AS Fact_PQI_Count      FROM [dbo].[fact_inpatient_quality];
SELECT COUNT(*) AS Dim_PQI_Count       FROM [dbo].[Dim_PQI_Measure];
GO

/* ----------------------------------------------------------------------------
   3. Geographic Profiling for Conformed Dimension (Dim_Geography)
   Reveals two key ETL challenges for Healthcare_DW:
   - Casing mismatch: UPPERCASE in DIM_facility vs. Title Case in PQI
   - Scope & roll-up rows: National counties vs. NY counties + 'Statewide'
---------------------------------------------------------------------------- */
SELECT DISTINCT [County] 
FROM [Healthcare_staging].[dbo].[DIM_facility]
ORDER BY [County];

SELECT DISTINCT [patient_county] 
FROM [Healthcare_staging].[dbo].[fact_inpatient_quality]
ORDER BY [patient_county];
GO