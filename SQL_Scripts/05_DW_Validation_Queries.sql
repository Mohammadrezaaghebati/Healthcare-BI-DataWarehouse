/* ============================================================================
   Project:     Healthcare BI & Data Warehouse (HCAHPS & PQI Analytics)
   Layer:       Data Warehouse Layer - Data Validation
   Database:    Healthcare_DW
   Description: Verification queries confirming accurate row counts and 
                data integrity across all 5 populated Dimension tables.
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
   2. Spot-Check Conformed Dimensions
---------------------------------------------------------------------------- */
SELECT TOP 10 * FROM [dbo].[Dim_Date] ORDER BY [DateKey];
SELECT TOP 15 * FROM [dbo].[Dim_Geography] ORDER BY [County], [State];
GO