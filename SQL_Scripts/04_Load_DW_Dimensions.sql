/* ============================================================================
   Project:     Healthcare BI & Data Warehouse (HCAHPS & PQI Analytics)
   Layer:       Data Warehouse Layer - Dimension Loading (ETL)
   Database:    Healthcare_DW
   Description: Populates all 5 Dimension tables in the Star Schema:
                1. Dim_Date (Calendar generator 2009-2026: 6,574 days)
                2. Dim_Geography (Conformed county/state bridge: 2,472 rows)
                3. Dim_PQI_Measure (21 clinical conditions)
                4. Dim_Measure (107 HCAHPS survey measures)
                5. Dim_Facility (4,787 unique hospitals)
============================================================================ */

USE [Healthcare_DW];
GO

/* ----------------------------------------------------------------------------
   1. Load Conformed Date Dimension (Dim_Date)
   Generates daily calendar records from 2009-01-01 to 2026-12-31 using
   ISO YYYYMMDD smart keys (Style 112) to support both exact survey periods
   and annual PQI reporting grains.
---------------------------------------------------------------------------- */
DECLARE @StartDate DATE = '2009-01-01';
DECLARE @EndDate   DATE = '2026-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO [dbo].[Dim_Date] ([DateKey], [FullDate], [Year], [Quarter], [Month], [MonthName])
    VALUES (
        CAST(CONVERT(VARCHAR(8), @StartDate, 112) AS INT), -- Format: YYYYMMDD (e.g., 20250101)
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate)
    );
    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END;
GO

/* ----------------------------------------------------------------------------
   2. Load Conformed Geography Dimension (Dim_Geography)
   Unifies distinct County and State pairs across both Staging datasets.
   - Standardizes casing via UPPER(TRIM(...)) to resolve 'ALBANY' vs 'Albany'.
   - Filters out 'Statewide' roll-up rows from PQI data to prevent double-counting.
   - Assigns 'NY' as the State for all New York PQI county records.
---------------------------------------------------------------------------- */
INSERT INTO [dbo].[Dim_Geography] ([County], [State])
SELECT 
    UPPER(TRIM([County])) AS County,
    UPPER(TRIM([State]))  AS State
FROM [Healthcare_staging].[dbo].[DIM_facility]
WHERE [County] IS NOT NULL

UNION

SELECT 
    UPPER(TRIM([patient_county])) AS County,
    'NY'                          AS State
FROM [Healthcare_staging].[dbo].[fact_inpatient_quality]
WHERE [patient_county] IS NOT NULL 
  AND [patient_county] <> 'Statewide';
GO

/* ----------------------------------------------------------------------------
   3. Load Domain-Specific Dimensions
   Transfers deduplicated master records from Staging into Data Warehouse
   with trimmed business keys to ensure accurate SSIS Lookup matching.
---------------------------------------------------------------------------- */

-- 3.1 Load Dim_PQI_Measure (21 clinical conditions)
INSERT INTO [dbo].[Dim_PQI_Measure] ([PQI_number], [PQI_Name])
SELECT 
    TRIM([PQI_number]), 
    TRIM([PQI_name])
FROM [Healthcare_staging].[dbo].[Dim_PQI_Measure];
GO

-- 3.2 Load Dim_Measure (107 HCAHPS survey measures)
INSERT INTO [dbo].[Dim_Measure] ([MeasureID], [Question], [Answer_description])
SELECT 
    TRIM([Measure_ID]), 
    [Question], 
    [Answer_description]
FROM [Healthcare_staging].[dbo].[Dim_Measure];
GO

-- 3.3 Load Dim_Facility (4,787 unique hospitals)
INSERT INTO [dbo].[Dim_Facility] ([FacilityID], [FacilityName], [City], [Zipcode])
SELECT 
    TRIM([FacilityID]), 
    [FacilityName], 
    [City], 
    [Zipcode]
FROM [Healthcare_staging].[dbo].[DIM_facility];
GO