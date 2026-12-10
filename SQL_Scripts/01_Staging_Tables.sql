/* ============================================================================
   Project:     Healthcare BI & Data Warehouse (HCAHPS & PQI Analytics)
   Layer:       Staging Layer (Raw Data Ingestion)
   Database:    Healthcare_staging
   Description: DDL scripts to create raw staging tables for both datasets:
                1. HCAHPS Hospital Survey dataset (512,209 records)
                2. Prevention Quality Indicators - PQI clinical dataset
   Note:        NVARCHAR is intentionally used across IDs, dates, and metric 
                columns to preserve leading zeros and prevent SSIS runtime 
                crashes on non-numeric strings (e.g., 'Not Applicable').
============================================================================ */

-- Create and switch to the Staging database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'Healthcare_staging')
BEGIN
    CREATE DATABASE [Healthcare_staging];
END
GO

USE [Healthcare_staging];
GO

/* ============================================================================
   PART 1: HCAHPS HOSPITAL SURVEY STAGING TABLES (DATASET 1)
============================================================================ */

/* ----------------------------------------------------------------------------
   1.1 Dimension Staging: DIM_facility
   Stores deduplicated hospital master data extracted from the HCAHPS file.
---------------------------------------------------------------------------- */
CREATE TABLE [dbo].[DIM_facility] (
    [FacilityID]    NVARCHAR(50)  NOT NULL PRIMARY KEY, -- Preserves leading zeros (e.g., '010001')
    [FacilityName]  NVARCHAR(300) NULL,                 -- Sized to prevent string truncation errors
    [County]        NVARCHAR(100) NULL,                 -- Conformed geographic key for PQI dataset join
    [State]         NVARCHAR(50)  NULL,
    [City]          NVARCHAR(100) NULL,
    [Zipcode]       NVARCHAR(50)  NULL                  -- Preserves leading zeros in postal codes
);
GO

/* ----------------------------------------------------------------------------
   1.2 Dimension Staging: Dim_Measure
   Stores unique HCAHPS survey question and answer definitions (107 measures).
---------------------------------------------------------------------------- */
CREATE TABLE [dbo].[Dim_Measure] (
    [Measure_ID]         NVARCHAR(50)   NOT NULL PRIMARY KEY, -- Alphanumeric measure code (e.g., 'H_STAR_RATING')
    [Question]           NVARCHAR(1000) NULL,                 -- Full survey question text
    [Answer_Description] NVARCHAR(1000) NULL                  -- Categorized response description
);
GO

/* ----------------------------------------------------------------------------
   1.3 Fact Staging: fact_patient_survey
   Stores raw survey metrics at the hospital-measure-period grain.
   No Primary Key is enforced in Staging to allow high-speed bulk ingestion
   before cleansing and surrogate key lookups in the Data Warehouse layer.
---------------------------------------------------------------------------- */
CREATE TABLE [dbo].[fact_patient_survey] (
    [FacilityID]                   NVARCHAR(50)  NOT NULL, -- Foreign reference to DIM_facility
    [HCAHPS_Measure_ID]            NVARCHAR(50)  NULL,     -- Foreign reference to Dim_Measure
    [Start_date]                   NVARCHAR(100) NULL,     -- Bracketed to avoid T-SQL reserved keyword conflict
    [End_date]                     NVARCHAR(100) NULL,
    [Patient_Survey_Star_Rating]   NVARCHAR(50)  NULL,     -- Stored as NVARCHAR to handle 'Not Applicable' values
    [HCAHPS_Answer_Percent]        NVARCHAR(50)  NULL,     -- Stored as NVARCHAR to handle 'Not Applicable' values
    [Number_of_Completed_Surveys]  NVARCHAR(50)  NULL,
    [Survey_Response_Rate_Percent] NVARCHAR(50)  NULL
);
GO

/* ============================================================================
   PART 2: PREVENTION QUALITY INDICATORS (PQI) STAGING TABLES (DATASET 2)
============================================================================ */

/* ----------------------------------------------------------------------------
   2.1 Dimension Staging: Dim_PQI_Measure
   Stores unique clinical PQI codes and chronic condition descriptions.
---------------------------------------------------------------------------- */
CREATE TABLE [dbo].[Dim_PQI_Measure] (
    [PQI_number] NVARCHAR(100) NOT NULL PRIMARY KEY, -- Unique PQI identifier (e.g., 'PQI_01')
    [PQI_name]   NVARCHAR(100) NULL                  -- Clinical condition name (e.g., 'Diabetes Short-Term Complications')
);
GO

/* ----------------------------------------------------------------------------
   2.2 Fact Staging: fact_inpatient_quality
   Stores macro-level county and annual inpatient preventable admission rates.
   Note: Contains 'Statewide' aggregate rows in raw form, which will be 
   filtered out during ETL transformation into the Data Warehouse layer.
---------------------------------------------------------------------------- */
CREATE TABLE [dbo].[fact_inpatient_quality] (
    [year]             NVARCHAR(100) NULL, -- Bracketed to avoid T-SQL reserved keyword conflict
    [software_version] NVARCHAR(100) NULL,
    [patient_county]   NVARCHAR(100) NULL, -- Conformed geographic grain (includes 'Statewide' in raw staging)
    [PQI_number]       NVARCHAR(100) NULL, -- Foreign reference to Dim_PQI_Measure
    [observed_rate]    NVARCHAR(100) NULL, -- Observed rate per 100,000 people (stored raw as NVARCHAR)
    [expected_rate]    NVARCHAR(100) NULL  -- Risk-adjusted expected rate per 100,000 people
);
GO