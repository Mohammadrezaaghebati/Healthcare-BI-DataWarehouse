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

### 🏗️ Data Architecture & Engineering Challenges Solved (Phases 1 – 5B)
The complete **Staging Layer (`Healthcare_staging`)** has been ingested and validated, and all **5 Dimension tables** in the core **Data Warehouse (`Healthcare_DW`)** have been populated and verified:

- **Resolving Granularity Mismatch via Conformed Dimensions:** Designed a multi-fact Star Schema (`Fact_Patient_Survey` and `Fact_Inpatient_Quality`) bridged via Conformed Dimensions (`Dim_Geography` and `Dim_Date` with Role-Playing Date keys) to reconcile hospital-level periodic surveys with county-level annual clinical rates.
- **Staging Layer Implementation (`Healthcare_staging`):**
  - **Data Integrity & Schema Design:** Utilized `NVARCHAR` across IDs (`FacilityID`, `Zipcode`) to preserve leading zeros, and stored raw metrics as strings to safely ingest non-numeric values (e.g., `"Not Applicable"`) without SSIS runtime failures.
  - **CSV Parsing & Delimiter Handling:** Configured double-quote (`"`) Text Qualifiers in the Flat File Connection Manager to accurately parse multi-comma text descriptions.
  - **Unicode Standardization:** Implemented `Data Conversion` transformations to convert ANSI (`DT_STR`) flat file streams into Unicode (`DT_WSTR`) compatible with SQL Server `NVARCHAR` columns.
  - **Memory & Buffer Optimization:** Eliminated wide, unnecessary text columns directly at the `Flat File Source` before reaching the blocking `Sort` transformation, preventing memory buffer overflow (Disk Spooling) and reducing execution time from 20+ minutes to **under 1 second**.
  - **Idempotent Loads:** Integrated `Execute SQL Task` blocks in the Control Flow (`Sequence Containers`) to `TRUNCATE` staging tables prior to each ingestion run.
- **Data Warehouse Dimension Loading & Cleansing (`Healthcare_DW`):**
  - **Smart Calendar Generation (`Dim_Date`):** Populated **6,574 daily records** (`2009-01-01` to `2026-12-31`) with integer `YYYYMMDD` Smart Keys (`Style 112`) to support both exact survey periods and annual PQI grains.
  - **Geographic Standardization (`Dim_Geography`):** Merged and deduplicated **2,472 unique County/State pairs** across both datasets using `UPPER(TRIM(...))` and `UNION`, resolving casing mismatches (`ALBANY` vs. `Albany`) and filtering out `'Statewide'` aggregate rows to prevent double-counting.
  - **Master Dimension Population:** Loaded **4,787 hospitals** (`Dim_Facility`), **107 survey measures** (`Dim_Measure`), and **21 clinical indicators** (`Dim_PQI_Measure`) with auto-incrementing Surrogate Keys (`IDENTITY(1,1)`).

### 📂 Repository Structure
- `SQL_Scripts/01_Staging_Tables.sql` — DDL scripts for `Healthcare_staging` database and raw tables.
- `SQL_Scripts/02_DataWarehouse_Tables.sql` — Star Schema DDL scripts for `Healthcare_DW` (Dimensions, Facts, Surrogate & Foreign Keys).
- `SQL_Scripts/03_Staging_Validation_Queries.sql` — Staging data validation row-count checks and geographic profiling queries.
- `SQL_Scripts/04_Load_DW_Dimensions.sql` — T-SQL scripts populating and cleansing all 5 Data Warehouse Dimensions.
- `SQL_Scripts/05_DW_Validation_Queries.sql` — Verification queries validating populated Data Warehouse Dimensions.
- `Healthcare_ETL/` — Visual Studio SSIS solution containing ETL packages.

### 📊 Project Roadmap & Current Status
- [x] **Phase 1:** Business problem definition, raw data profiling, and conceptual Star Schema design.
- [x] **Phase 2:** Provisioning `Healthcare_staging` database and authoring DDL scripts.
- [x] **Phase 3:** Developing SSIS ETL pipelines and completing Dataset 1 (HCAHPS) Staging ingestion (`512,209` survey records, `4,787` facilities, `107` measures).
- [x] **Phase 4:** Parsing and ingesting Dataset 2 (PQI Clinical Indicators) into Staging (`14,112` clinical records, `21` PQI conditions).
- [x] **Phase 5A:** Designing and provisioning the core `Healthcare_DW` Star Schema tables and relationships.
- [x] **Phase 5B:** Populating and validating all 5 Data Warehouse Dimension tables (`Dim_Date`, `Dim_Geography`, `Dim_Facility`, `Dim_Measure`, `Dim_PQI_Measure`).
- [ ] **Phase 5C:** Loading and cleansing Fact tables (`Fact_Inpatient_Quality` & `Fact_Patient_Survey`) via SSIS (`Conditional Split`, type casting, and Surrogate Key `Lookup`s) *(Next Step)*.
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

### 🏗️ معماری داده و چالش‌های مهندسی حل‌شده (فاز ۱ تا ۵-ب)
لایه **Staging (`Healthcare_staging`)** برای هر دو مجموعه داده به طور کامل بارگذاری و اعتبارسنجی شده و تمام **۵ جدول بُعد** در انبار داده اصلی (**`Healthcare_DW`**) نیز پاکسازی و پر شده‌اند:

- **حل چالش اختلاف دانه‌بندی (Granularity Mismatch):** طراحی معماری ستاره‌ای دو فکتی (`Fact_Patient_Survey` و `Fact_Inpatient_Quality`) که از طریق ابعاد مشترک جغرافیا (`Dim_Geography`) و زمان (`Dim_Date` با کلیدهای نقش‌محور برای تاریخ شروع و پایان) به یکدیگر متصل می‌شوند.
- **طراحی و پیاده‌سازی لایه Staging (`Healthcare_staging`):**
  - **حفظ یکپارچگی داده‌ها (Data Integrity):** استفاده از نوع داده `NVARCHAR` برای شناسه‌ها (`FacilityID`, `Zipcode`) جهت جلوگیری از حذف صفرهای سمت چپ (Leading Zeros) و مدیریت مقادیر متنی مانند `"Not Applicable"` در ستون‌های امتیازی بدون کرش کردن SSIS.
  - **مدیریت Text Qualifier در فایل‌های CSV:** پیکربندی دابل‌کوتیشن (`"`) در Flat File Connection Manager برای جلوگیری از به‌هم‌ریختگی ستون‌ها در متون حاوی ویرگول.
  - **تبدیل استاندارد یونیکد:** استفاده از بلوک `Data Conversion` برای تبدیل جریان داده غیر یونیکد (`DT_STR`) به یونیکد (`DT_WSTR`).
  - **بهینه‌سازی حافظه و رفع گلوگاه Sort:** حذف ستون‌های متنی سنگین و غیرضروری از نقطه ورود (`Flat File Source`) پیش از ورود به بلوک مسدودکننده `Sort` که منجر به جلوگیری از سرریز حافظه (Disk Spooling) و کاهش زمان اجرای پکیج از بیش از ۲۰ دقیقه به **زیر ۱ ثانیه** شد.
  - **بارگذاری ایزوله و تکرارپذیر (Idempotency):** افزودن `Execute SQL Task` در سطح Control Flow (درون `Sequence Container`ها) برای اجرای دستور `TRUNCATE TABLE` پیش از هر بار اجرای پکیج.
- **پاکسازی و بارگذاری جداول بُعد در انبار داده (`Healthcare_DW`):**
  - **تولید تقویم هوشمند (`Dim_Date`):** ایجاد **۶,۵۷۴ رکورد روزانه** (`۲۰۰۹-۰۱-۰۱` تا `۲۰۲۶-۱۲-۳۱`) با کلیدهای عددی `YYYYMMDD` (کد فرمت `112`) جهت پشتیبانی هم‌زمان از بازه‌های نظرسنجی و گزارش‌های سالانه PQI.
  - **یکسان‌سازی بُعد مشترک جغرافیا (`Dim_Geography`):** ادغام و یکتاسازی **۲,۴۷۲ شهرستان و ایالت** از هر دو دیتاسِت با استفاده از `UPPER(TRIM(...))` و `UNION`؛ حل مشکل تفاوت حروف بزرگ و کوچک (`ALBANY` در برابر `Albany`) و حذف سطرهای تجمیعی `'Statewide'` جهت جلوگیری از خطای دوبرشماری.
  - **تکمیل ابعاد پایه:** بارگذاری **۴,۷۸۷ بیمارستان** (`Dim_Facility`)، **۱۰۷ شاخص نظرسنجی** (`Dim_Measure`) و **۲۱ شاخص بیماری** (`Dim_PQI_Measure`) همراه با کلیدهای جایگزین خودکار (`IDENTITY(1,1)`).

### 📂 ساختار فایل‌های مخزن (Repository Structure)
- `SQL_Scripts/01_Staging_Tables.sql` — اسکریپت ساخت پایگاه داده و جداول لایه Staging.
- `SQL_Scripts/02_DataWarehouse_Tables.sql` — اسکریپت ساخت مدل ستاره‌ای انبار داده (`Healthcare_DW`).
- `SQL_Scripts/03_Staging_Validation_Queries.sql` — کوئری‌های کنترل کیفیت، شمارش رکوردها و پروفایلینگ جغرافیایی در Staging.
- `SQL_Scripts/04_Load_DW_Dimensions.sql` — اسکریپت‌های پاکسازی و بارگذاری تمام ۵ جدول بُعد انبار داده.
- `SQL_Scripts/05_DW_Validation_Queries.sql` — کوئری‌های تایید و اعتبارسنجی جداول بُعد انبار داده.
- `Healthcare_ETL/` — پروژه Visual Studio شامل پکیج‌های SSIS.

### 📊 وضعیت فعلی پیشرفت پروژه (Roadmap & Status)
- [x] **گام ۱:** تعریف سناریوی تجاری، تحلیل داده‌های خام و طراحی مدل مفهومی Star Schema
- [x] **گام ۲:** ساخت پایگاه داده `Healthcare_staging` و اسکریپت‌های DDL جداول پایه
- [x] **گام ۳:** توسعه پکیج ETL در SSIS و بارگذاری موفق دیتاسِت اول (HCAHPS) در لایه Staging (`۵۱۲,۲۰۹` رکورد نظرسنجی، `۴,۷۸۷` بیمارستان، `۱۰۷` شاخص)
- [x] **گام ۴:** استخراج و بارگذاری دیتاسِت دوم (شاخص‌های بالینی PQI) در لایه Staging (`۱۴,۱۱۲` رکورد بالینی، `۲۱` شاخص بیماری)
- [x] **گام ۵-الف:** طراحی و ساخت جداول ابعاد و حقایق در انبار داده اصلی (`Healthcare_DW`)
- [x] **گام ۵-ب:** پر کردن و اعتبارسنجی تمام ۵ جدول بُعد انبار داده (`Dim_Date`، `Dim_Geography`، `Dim_Facility`، `Dim_Measure`، `Dim_PQI_Measure`)
- [ ] **گام ۵-پ:** بارگذاری و پاکسازی جدول‌های حقایق (`Fact_Inpatient_Quality` و `Fact_Patient_Survey`) در SSIS با حذف `Statewide` و جایگذاری Surrogate Keyها *(ایستگاه بعدی)*
- [ ] **گام ۶:** ساخت مکعب تحلیلی (Cube) در SSAS و تعریف KPIها
- [ ] **گام ۷:** طراحی داشبورد مدیریتی در Power BI و زمان‌بندی خودکار با SQL Server Agent

---

### 👤 Author / توسعه‌دهنده
**Mohammadreza Aghebati**  
[GitHub](https://github.com/Mohammadrezaaghebati) | [LinkedIn](https://www.linkedin.com/in/mohammadreza-aghebati/)