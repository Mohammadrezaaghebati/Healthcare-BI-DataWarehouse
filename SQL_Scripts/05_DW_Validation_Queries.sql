/* ============================================================================
   Project:     Healthcare BI & Data Warehouse (HCAHPS & PQI Analytics)
   Layer:       Data Warehouse Layer - Data Validation
   Database:    Healthcare_DW
   Description: Verification queries confirming accurate row counts, 
                surrogate key integrity, and Star Schema joins across 
                populated Dimension and Fact tables.
============================================================================ */

USE [Healthcare_DW];
GO

/* ----------------------------------------------------------------------------
   1. Dimension Row Count Summary
   Expected Results:
   - Dim_Date:        6,574 rows (2009-01-01 to 2026-12-31)
   - Dim_Geography:   2,472 unique County/State pairs (excluding 'Statewide')
   - Dim_PQI_Measure:    21 clinical indicators
   - Dim_Measure:       107 survey measures
   - Dim_Facility:    4,787 unique hospitals
---------------------------------------------------------------------------- */
SELECT 'Dim_Date'        AS TableName, COUNT(*) AS [RowCount] FROM [dbo].[Dim_Date]
UNION ALL
SELECT 'Dim_Geography',                COUNT(*)               FROM [dbo].[Dim_Geography]
UNION ALL
SELECT 'Dim_PQI_Measure',              COUNT(*)               FROM [dbo].[Dim_PQI_Measure]
UNION ALL
SELECT 'Dim_Measure',                  COUNT(*)               FROM [dbo].[Dim_Measure]
UNION ALL
SELECT 'Dim_Facility',                 COUNT(*)               FROM [dbo].[Dim_Facility];
GO

/* ----------------------------------------------------------------------------
   2. Fact Table Row Count Validation
   Expected Result:
   - Fact_Inpatient_Quality: 13,888 rows 
     (14,112 Staging rows minus 224 filtered 'Statewide' aggregate rows)
---------------------------------------------------------------------------- */
SELECT 'Fact_Inpatient_Quality' AS TableName, COUNT(*) AS [RowCount] 
FROM [dbo].[Fact_Inpatient_Quality];
GO

/* ----------------------------------------------------------------------------
   3. Spot-Check Raw Fact Table (Numeric Surrogate Keys & Decimal Rates)
---------------------------------------------------------------------------- */
SELECT TOP 15 * 
FROM [dbo].[Fact_Inpatient_Quality];
GO

/* ----------------------------------------------------------------------------
   4. End-to-End Star Schema Join Validation (Fact_Inpatient_Quality)
   Verifies referential integrity across Fact_Inpatient_Quality and its 
   3 connected Dimensions: Dim_Date, Dim_Geography, and Dim_PQI_Measure.
---------------------------------------------------------------------------- */
SELECT TOP 15
    DD.[Year],
    DG.[County],
    DG.[State],
    DM.[PQI_number],
    DM.[PQI_Name],
    IQ.[Observed_Rate],
    IQ.[Expected_Rate]
FROM [dbo].[Fact_Inpatient_Quality] AS IQ
INNER JOIN [dbo].[Dim_PQI_Measure] AS DM
    ON IQ.[PQIMeasureKey] = DM.[PQIMeasureKey]
INNER JOIN [dbo].[Dim_Geography] AS DG
    ON IQ.[GeographyKey] = DG.[GeographyKey]
INNER JOIN [dbo].[Dim_Date] AS DD
    ON IQ.[DateKey] = DD.[DateKey]
ORDER BY DD.[Year] DESC, DG.[County];
GO