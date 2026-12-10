/* ============================================================================
   Project:     Healthcare BI & Data Warehouse (HCAHPS & PQI Analytics)
   Layer:       Data Warehouse Layer (Star Schema)
   Database:    Healthcare_DW
   Description: DDL scripts creating Conformed Dimensions, Domain Dimensions, 
                and Fact Tables with Surrogate Keys and cleaned numeric metrics.
============================================================================ */

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'Healthcare_DW')
BEGIN
    CREATE DATABASE [Healthcare_DW];
END
GO

USE [Healthcare_DW];
GO

/* ============================================================================
   1. CONFORMED DIMENSIONS (Bridging Both Datasets)
============================================================================ */

-- 1.1 Conformed Geography Dimension
-- Bridges hospital-level HCAHPS data and county-level PQI clinical data
CREATE TABLE [dbo].[Dim_Geography] (
    [GeographyKey] INT IDENTITY(1,1) NOT NULL PRIMARY KEY, -- Surrogate Key
    [County]       NVARCHAR(100)     NULL,                 -- Standardized uppercase county name
    [State]        NVARCHAR(100)     NULL
);
GO

-- 1.2 Conformed Date Dimension
-- Supports exact survey periods (YYYYMMDD) and annual PQI clinical grain (Year)
CREATE TABLE [dbo].[Dim_Date] (
    [DateKey]   INT          NOT NULL PRIMARY KEY, -- Smart Key format: YYYYMMDD (e.g., 20250101)
    [FullDate]  DATE         NOT NULL,
    [Year]      INT          NOT NULL,             -- Conformed join grain for PQI dataset
    [Quarter]   INT          NOT NULL,
    [Month]     INT          NOT NULL,
    [MonthName] NVARCHAR(20) NOT NULL
);
GO

/* ============================================================================
   2. DOMAIN-SPECIFIC DIMENSIONS
============================================================================ */

-- 2.1 Hospital Facility Dimension (from HCAHPS)
CREATE TABLE [dbo].[Dim_Facility] (
    [FacilityKey]  INT IDENTITY(1,1) NOT NULL PRIMARY KEY, -- Surrogate Key
    [FacilityID]   NVARCHAR(50)      NOT NULL,             -- Business Key (preserves leading zeros)
    [FacilityName] NVARCHAR(300)     NULL,
    [City]         NVARCHAR(100)     NULL,
    [Zipcode]      NVARCHAR(50)      NULL                  -- Preserves leading zeros
);
GO

-- 2.2 HCAHPS Survey Measure Dimension
CREATE TABLE [dbo].[Dim_Measure] (
    [MeasureKey]         INT IDENTITY(1,1) NOT NULL PRIMARY KEY, -- Surrogate Key
    [MeasureID]          NVARCHAR(100)     NOT NULL,             -- Business Key
    [Question]           NVARCHAR(1000)    NULL,
    [Answer_description] NVARCHAR(1000)    NULL
);
GO

-- 2.3 PQI Clinical Measure Dimension
CREATE TABLE [dbo].[Dim_PQI_Measure] (
    [PQIMeasureKey] INT IDENTITY(1,1) NOT NULL PRIMARY KEY, -- Surrogate Key
    [PQI_number]    NVARCHAR(100)     NULL,                 -- Business Key (e.g., PQI_01)
    [PQI_Name]      NVARCHAR(500)     NULL                  -- Sized to accommodate long condition titles
);
GO

/* ============================================================================
   3. FACT TABLES (Cleaned Numeric Metrics & Foreign Keys)
============================================================================ */

-- 3.1 Fact Patient Survey (Hospital-level satisfaction metrics)
CREATE TABLE [dbo].[Fact_Patient_Survey] (
    [surveyfactkey]                BIGINT IDENTITY(1,1) PRIMARY KEY,
    [FacilityKey]                  INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Facility]([FacilityKey]),
    [Measurekey]                   INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Measure]([MeasureKey]),
    [GeographyKey]                 INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Geography]([GeographyKey]),
    [startdatekey]                 INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Date]([DateKey]), -- Role-Playing Date
    [enddatekey]                   INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Date]([DateKey]), -- Role-Playing Date
    [Patient_Survey_Star_Rating]   INT                  NULL,
    [HCAHPS_Answer_Percent]        DECIMAL(5,2)         NULL,
    [Number_of_Completed_Surveys]  INT                  NULL,
    [Survey_Response_Rate_Percent] DECIMAL(5,2)         NULL
);
GO

-- 3.2 Fact Inpatient Quality (County & Annual clinical rates)
CREATE TABLE [dbo].[Fact_Inpatient_Quality] (
    [PQIFactKey]       BIGINT IDENTITY(1,1) PRIMARY KEY,
    [PQIMeasureKey]    INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_PQI_Measure]([PQIMeasureKey]),
    [GeographyKey]     INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Geography]([GeographyKey]),
    [DateKey]          INT                  NOT NULL FOREIGN KEY REFERENCES [dbo].[Dim_Date]([DateKey]),
    [Software_Version] NVARCHAR(50)         NULL,
    [Observed_Rate]    DECIMAL(10,2)        NULL,
    [Expected_Rate]    DECIMAL(10,2)        NULL
);
GO