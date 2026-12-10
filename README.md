# 🏥 Healthcare BI & Data Warehouse Project (HCAHPS & PQI Analytics)

🌐 **Select Language / انتخاب زبان:**  
[English Version](#english-version) | [نسخه فارسی](#نسخه-فارسی)

---

## English Version

### 📌 Project Overview & Business Problem
This project is an end-to-end Business Intelligence and Data Warehousing solution in the Healthcare domain. The primary objective is to integrate granular patient experience surveys with macro-level clinical indicators to answer a critical executive question:
> **Business Question:** *"In counties experiencing a high burden of chronic diseases (such as diabetes and heart failure), do hospital service quality and patient satisfaction scores decline?"*

### 🗂️ Data Sources
1. **HCAHPS Hospital Survey Dataset:** Raw hospital-level survey data comprising **512,209 records** sourced from CMS.gov (characterized by denormalized structures, non-numeric strings in metric columns, and leading zeros in identifiers).
2. **Prevention Quality Indicators (PQI):** Macro-level, annual county-level clinical reports comprising **14,112 records** across **21 unique clinical measures**, measuring preventable hospital admissions for chronic conditions.

### 🛠️ Tech Stack
- **Database & SQL:** SQL Server, SSMS, DataGrip
- **ETL & Data Integration:** SQL Server Integration Services (SSIS - Visual Studio)
- **Data Extraction & Transformation:** RStudio / CSV Parsing
- **OLAP & Analytical Modeling:** SQL Server Analysis Services (SSAS - *Planned*)
- **Data Visualization:** Power BI Desktop (*Planned*)
- **Version Control:** Git & GitHub Desktop

### 🏗️ Data Architecture & Engineering Challenges Solved (Phases 1 – 5A)
The complete **Staging Layer (`Healthcare_staging`)** has been ingested and validated for both datasets, and the **Data Warehouse Star Schema (`Healthcare_DW`)** DDL architecture has been provisioned:

- **Resolving Granularity Mismatch via Conformed Dimensions:** Designed a multi-fact Star Schema (`Fact_Patient_Survey` and `Fact_Inpatient_Quality`) bridged via Conformed Dimensions (`Dim_Geography` and `Dim_Date` with Role-Playing Date keys) to reconcile hospital-level periodic surveys with county-level annual clinical rates.
- **Staging Layer Implementation (`Healthcare_staging`):**
  - **Data Integrity & Schema Design:** Utilized `NVARCHAR` across IDs (`FacilityID`, `Zipcode`) to preserve leading zeros, and stored raw metrics as strings to safely ingest non-numeric values (e.g., `"Not Applicable"`) without SSIS runtime failures.
  - **CSV Parsing & Delimiter Handling:** Configured double-quote (`"`) Text Qualifiers in the Flat File Connection Manager to accurately parse multi-comma text descriptions.
  - **Unicode Standardization:** Implemented `Data Conversion` transformations to convert ANSI (`DT_STR`) flat file streams into Unicode (`DT_WSTR`) compatible with SQL Server `NVARCHAR` columns.
  - **Memory & Buffer Optimization:** Eliminated wide, unnecessary text columns directly at the `Flat File Source` before reaching the blocking `Sort` transformation. This prevented memory buffer overflow (Disk Spooling) and reduced execution time from 20+ minutes to **under 1 second**.
  - **Idempotent Loads:** Integrated `Execute SQL Task` blocks in the Control Flow (`Sequence Containers`) to `TRUNCATE` staging tables prior to each ingestion run.
- **Data Warehouse Schema Provisioning (`Healthcare_DW`):**
  - Engineered 5 Dimension tables (`Dim_Geography`, `Dim_Date`, `Dim_Facility`, `Dim_Measure`, `Dim_PQI_Measure`) with auto-incrementing **Surrogate Keys** (`IDENTITY(1,1)`) and 2 Fact tables (`Fact_Patient_Survey`, `Fact_Inpatient_Quality`) with strongly typed numeric metrics (`INT`, `DECIMAL`) and Foreign Key constraints.
  - Profiled cross-dataset geographic anomalies (casing mismatches such as `ALBANY` vs. `Albany`, and state-level roll-up rows `'Statewide'`) to prepare for cleansing pipelines.

### 📂 Repository Structure
- `SQL_Scripts/01_Staging_Tables.sql` — DDL scripts for `Healthcare_staging` database and raw tables.
- `SQL_Scripts/02_DataWarehouse_Tables.sql` — Star Schema DDL scripts for `Healthcare_DW` (Dimensions, Facts, Surrogate & Foreign Keys).
- `SQL_Scripts/03_Staging_Validation_Queries.sql` — Data validation row-count checks and geographic profiling queries.
- `Healthcare_ETL/` — Visual Studio SSIS solution containing Staging ETL packages.

### 📊 Project Roadmap & Current Status
- [x] **Phase 1:** Business problem definition, raw data profiling, and conceptual Star Schema design.
- [x] **Phase 2:** Provisioning `Healthcare_staging` database and authoring DDL scripts.
- [x] **Phase 3:** Developing SSIS ETL pipelines and completing Dataset 1 (HCAHPS) Staging ingestion:
  - `fact_patient_survey`: **512,209** records loaded.
  - `DIM_facility`: **4,787** unique healthcare facilities deduplicated and loaded.
  - `Dim_Measure`: **107** unique survey measures deduplicated and loaded.
- [x] **Phase 4:** Parsing and ingesting Dataset 2 (PQI Clinical Indicators) into Staging:
  - `fact_inpatient_quality`: **14,112** clinical rate records loaded.
  - `Dim_PQI_Measure`: **21** unique PQI clinical conditions deduplicated and loaded.
- [x] **Phase 5A:** Designing and provisioning the core `Healthcare_DW` Star Schema tables and relationships.
- [ ] **Phase 5B:** Populating `Healthcare_DW` Dimensions & Facts via SSIS (cleansing strings, filtering `'Statewide'`, standardizing casing, and performing Surrogate Key lookups) *(Next Step)*.
- [ ] **Phase 6:** Developing the SSAS OLAP Cube and authoring MDX/DAX KPIs.
- [ ] **Phase 7:** Building an interactive Power BI dashboard and automating workflows via SQL Server Agent.

---

## نسخه فارسی

### 📌 معرفی پروژه و مسئله کسب‌وکار (Business Problem)
این پروژه یک راهکار جامع مهندسی داده و هوش تجاری (End-to-End BI & Data Warehousing) در حوزه سلامت و درمان است. هدف اصلی، پاسخ به یک چالش مدیریتی کلیدی با ترکیب داده‌های تجربه‌محور بیماران و شاخص‌های کلان بالینی است:
> **سوال تجاری:** «آیا در شهرستان‌هایی که فشار بیماری‌های مزمن (مانند دیابت و نارسایی قلبی) بالاست، کیفیت خدمات بیمارستانی و نمره رضایت بیماران افت می‌کند؟»

### 🗂️ منابع داده (Data Sources)
1. **نظرسنجی تجربه بیماران (HCAHPS Hospital Survey):** داده‌های خام در سطح بیمارستان (Facility-level) شامل بیش از **۵۱۲,۲۰۹ رکورد** از پورتال رسمی CMS.gov (دارای ساختار غیرنرمال، مقادیر متنی در ستون‌های عددی و شناسه‌های دارای صفر ابتدایی).
2. **شاخص‌های کیفیت پیشگیری بالینی (PQI - Prevention Quality Indicators):** داده‌های کلان در سطح شهرستان (County-level) و سالانه شامل **۱۴,۱۱۲ رکورد** در قالب **۲۱ شاخص بیماری مزمن**، شامل نرخ‌های بستری قابل پیشگیری.

### 🛠️ ابزارها و تکنولوژی‌ها (Tech Stack)
- **Database & SQL:** SQL Server, SSMS, DataGrip
- **ETL & Data Integration:** SQL Server Integration Services (SSIS - Visual Studio)
- **Data Extraction:** RStudio / CSV Parsing
- **OLAP & Analytical Modeling:** SQL Server Analysis Services (SSAS - *در دست توسعه*)
- **Data Visualization:** Power BI Desktop (*در دست توسعه*)
- **Version Control:** Git & GitHub Desktop

### 🏗️ معماری داده و چالش‌های مهندسی حل‌شده (فاز ۱ تا ۵-الف)
لایه **Staging (`Healthcare_staging`)** برای هر دو مجموعه داده به طور کامل پیاده‌سازی و اعتبارسنجی شده و ساختار جداول مدل ستاره‌ای انبار داده اصلی (**`Healthcare_DW`**) نیز ساخته شده است:

- **حل چالش اختلاف دانه‌بندی (Granularity Mismatch):** طراحی معماری ستاره‌ای دو فکتی (`Fact_Patient_Survey` و `Fact_Inpatient_Quality`) که از طریق ابعاد مشترک جغرافیا (`Dim_Geography`) و زمان (`Dim_Date` با کلیدهای نقش‌محور برای تاریخ شروع و پایان) به یکدیگر متصل می‌شوند.
- **طراحی و پیاده‌سازی لایه Staging (`Healthcare_staging`):**
  - **حفظ یکپارچگی داده‌ها (Data Integrity):** استفاده از نوع داده `NVARCHAR` برای شناسه‌ها (`FacilityID`, `Zipcode`) جهت جلوگیری از حذف صفرهای سمت چپ (Leading Zeros) و مدیریت مقادیر متنی مانند `"Not Applicable"` در ستون‌های امتیازی بدون کرش کردن SSIS.
  - **مدیریت Text Qualifier در فایل‌های CSV:** پیکربندی دابل‌کوتیشن (`"`) در Flat File Connection Manager برای جلوگیری از به‌هم‌ریختگی ستون‌ها در متون حاوی ویرگول.
  - **تبدیل استاندارد یونیکد:** استفاده از بلوک `Data Conversion` برای تبدیل جریان داده غیر یونیکد (`DT_STR`) به یونیکد (`DT_WSTR`).
  - **بهینه‌سازی حافظه و رفع گلوگاه Sort:** حذف ستون‌های متنی سنگین و غیرضروری از نقطه ورود (`Flat File Source`) پیش از ورود به بلوک مسدودکننده `Sort` که منجر به جلوگیری از سرریز حافظه (Disk Spooling) و کاهش زمان اجرای پکیج از بیش از ۲۰ دقیقه به **زیر ۱ ثانیه** شد.
  - **بارگذاری ایزوله و تکرارپذیر (Idempotency):** افزودن `Execute SQL Task` در سطح Control Flow (درون `Sequence Container`ها) برای اجرای دستور `TRUNCATE TABLE` پیش از هر بار اجرای پکیج.
- **ساخت معماری انبار داده اصلی (`Healthcare_DW`):**
  - ایجاد ۵ جدول بُعد (`Dim_Geography`، `Dim_Date`، `Dim_Facility`، `Dim_Measure`، `Dim_PQI_Measure`) با کلیدهای جایگزین خودکار (**Surrogate Keys**) و ۲ جدول حقایق (`Fact_Patient_Survey` و `Fact_Inpatient_Quality`) با انواع داده عددی پاکسازی‌شده و روابط کلید خارجی (`Foreign Keys`).
  - پروفایلینگ داده‌های جغرافیایی بین دو فایل و شناسایی چالش‌های یکسان‌سازی حروف بزرگ/کوچک (`ALBANY` در برابر `Albany`) و سطرهای تجمیعی (`Statewide`).

### 📂 ساختار فایل‌های مخزن (Repository Structure)
- `SQL_Scripts/01_Staging_Tables.sql` — اسکریپت ساخت پایگاه داده و جداول لایه Staging.
- `SQL_Scripts/02_DataWarehouse_Tables.sql` — اسکریپت ساخت مدل ستاره‌ای انبار داده (`Healthcare_DW`).
- `SQL_Scripts/03_Staging_Validation_Queries.sql` — کوئری‌های کنترل کیفیت، شمارش رکوردها و پروفایلینگ جغرافیایی.
- `Healthcare_ETL/` — پروژه Visual Studio شامل پکیج‌های SSIS.

### 📊 وضعیت فعلی پیشرفت پروژه (Roadmap & Status)
- [x] **گام ۱:** تعریف سناریوی تجاری، تحلیل داده‌های خام و طراحی مدل مفهومی Star Schema
- [x] **گام ۲:** ساخت پایگاه داده `Healthcare_staging` و اسکریپت‌های DDL جداول پایه
- [x] **گام ۳:** توسعه پکیج ETL در SSIS و بارگذاری موفق دیتاسِت اول (HCAHPS) در لایه Staging:
  - `fact_patient_survey`: **۵۱۲,۲۰۹** رکورد بارگذاری شد.
  - `DIM_facility`: **۴,۷۸۷** بیمارستان یکتا استخراج و ثبت شد.
  - `Dim_Measure`: **۱۰۷** شاخص نظرسنجی یکتا استخراج و ثبت شد.
- [x] **گام ۴:** استخراج و بارگذاری دیتاسِت دوم (شاخص‌های بالینی PQI) در لایه Staging:
  - `fact_inpatient_quality`: **۱۴,۱۱۲** رکورد نرخ بیماری بارگذاری شد.
  - `Dim_PQI_Measure`: **۲۱** شاخص بیماری یکتا استخراج و ثبت شد.
- [x] **گام ۵-الف:** طراحی و ساخت جداول ابعاد و حقایق در انبار داده اصلی (`Healthcare_DW`).
- [ ] **گام ۵-ب:** انتقال و پاکسازی داده‌ها از Staging به `Healthcare_DW` با SSIS (حذف `Statewide`، تبدیل متن به عدد و جایگذاری Surrogate Keyها) *(ایستگاه بعدی)*.
- [ ] **گام ۶:** ساخت مکعب تحلیلی (Cube) در SSAS و تعریف KPIها
- [ ] **گام ۷:** طراحی داشبورد مدیریتی در Power BI و زمان‌بندی خودکار با SQL Server Agent

---

### 👤 Author / توسعه‌دهنده
**Mohammadreza Aghebati**  
[GitHub](https://github.com/Mohammadrezaaghebati) | [LinkedIn](https://www.linkedin.com/in/mohammadreza-aghebati/)