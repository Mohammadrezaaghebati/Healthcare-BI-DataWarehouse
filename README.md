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

### 🏗️ Data Architecture & Engineering Challenges Solved (Phases 1 – 5C)
The complete **Staging Layer (`Healthcare_staging`)**, all **5 Dimension tables**, and the first **Fact table (`Fact_Inpatient_Quality`)** in the core **Data Warehouse (`Healthcare_DW`)** have been populated and verified:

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
- **Data Warehouse Fact Table Loading (`03_DW_Facts.dtsx` — `Fact_Inpatient_Quality`):**
  - **Aggregate Row Filtering:** Configured `Conditional Split` to filter out **224 `'Statewide'` summary rows** from `14,112` raw Staging records, routing **13,888 valid county-level records**.
  - **Standardization & Type Casting:** Applied `Derived Column` expressions to normalize county/PQI keys, assign static `'NY'` state values, map annual years to `YYYYMMDD` integer keys (`(DT_I4)(TRIM([year]) + "0101")`), and cast `Observed_Rate` and `Expected_Rate` to `DECIMAL(10,2)` via `Data Conversion`.
  - **Surrogate Key Lookups & Validation:** Chained three `Lookup` transformations (`LKP_PQI_Measure`, `LKP_Geography`, `LKP_Date`) with **100% match rate** (`13,888` rows loaded) and verified end-to-end Star Schema `JOIN` integrity in SSMS.

### 📂 Repository Structure
- `SQL_Scripts/01_Staging_Tables.sql` — DDL scripts for `Healthcare_staging` database and raw tables.
- `SQL_Scripts/02_DataWarehouse_Tables.sql` — Star Schema DDL scripts for `Healthcare_DW` (Dimensions, Facts, Surrogate & Foreign Keys).
- `SQL_Scripts/03_Staging_Validation_Queries.sql` — Staging data validation row-count checks and geographic profiling queries.
- `SQL_Scripts/04_Load_DW_Dimensions.sql` — T-SQL scripts populating and cleansing all 5 Data Warehouse Dimensions.
- `SQL_Scripts/05_DW_Validation_Queries.sql` — Verification queries validating all 5 Dimensions and end-to-end Star Schema `JOIN`s for `Fact_Inpatient_Quality`.
- `Healthcare_ETL/` — Visual Studio SSIS solution containing ETL packages (`01_Stage_HCAHPS.dtsx`, `02_Stage_PQI.dtsx`, `03_DW_Facts.dtsx`).

### 📊 Project Roadmap & Current Status
- [x] **Phase 1:** Business problem definition, raw data profiling, and conceptual Star Schema design.
- [x] **Phase 2:** Provisioning `Healthcare_staging` database and authoring DDL scripts.
- [x] **Phase 3:** Developing SSIS ETL pipelines and completing Dataset 1 (HCAHPS) Staging ingestion (`512,209` survey records, `4,787` facilities, `107` measures).
- [x] **Phase 4:** Parsing and ingesting Dataset 2 (PQI Clinical Indicators) into Staging (`14,112` clinical records, `21` PQI conditions).
- [x] **Phase 5A:** Designing and provisioning the core `Healthcare_DW` Star Schema tables and relationships.
- [x] **Phase 5B:** Populating and validating all 5 Data Warehouse Dimension tables (`Dim_Date`, `Dim_Geography`, `Dim_Facility`, `Dim_Measure`, `Dim_PQI_Measure`).
- [x] **Phase 5C (Part 1):** Loading, cleansing, and validating `Fact_Inpatient_Quality` (`13,888` rows) via SSIS (`Conditional Split`, `Derived Column`, `Data Conversion`, and Surrogate Key `Lookup`s).
- [ ] **Phase 5C (Part 2):** Loading and cleansing `Fact_Patient_Survey` (`512,209` records) via SSIS *(Next Step)*.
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

### 🏗️ معماری داده و چالش‌های مهندسی حل‌شده (فاز ۱ تا ۵-پ)
لایه **Staging (`Healthcare_staging`)**، تمام **۵ جدول بُعد** و نخستین جدول حقایق (**`Fact_Inpatient_Quality`**) در انبار داده اصلی (**`Healthcare_DW`**) به طور کامل پاکسازی، بارگذاری و اعتبارسنجی شده‌اند:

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
- **بارگذاری جدول حقایق بالینی (`03_DW_Facts.dtsx` — `Fact_Inpatient_Quality`):**
  - **فیلتر سطرهای تجمیعی:** استفاده از `Conditional Split` برای حذف دقیق **۲۲۴ سطر `'Statewide'`** از میان ۱۴,۱۱۲ رکورد خام و عبور **۱۳,۸۸۸ رکورد معتبر** در سطح شهرستان.
  - **استانداردسازی و تبدیل نوع داده:** ساخت ستون‌های استاندارد در `Derived Column` (یکدست‌سازی شهرستان، افزودن ایالت `'NY'`، تبدیل سال به کلید عددی `YYYYMMDD` با `(DT_I4)(TRIM([year]) + "0101")`) و تبدیل نرخ‌های `Observed_Rate` و `Expected_Rate` به `DECIMAL(10,2)` در `Data Conversion`.
  - **جایگذاری کلیدهای جایگزین (`Lookup`) و اعتبارسنجی:** اتصال زنجیره‌ای ۳ بلوک `Lookup` (`LKP_PQI_Measure`، `LKP_Geography` و `LKP_Date`) با **تطبیق ۱۰۰ درصدی** (`۱۳,۸۸۸` ردیف) و تایید یکپارچگی مدل ستاره‌ای از طریق `JOIN` چهار جدوله در SSMS.

### 📂 ساختار فایل‌های مخزن (Repository Structure)
- `SQL_Scripts/01_Staging_Tables.sql` — اسکریپت ساخت پایگاه داده و جداول لایه Staging.
- `SQL_Scripts/02_DataWarehouse_Tables.sql` — اسکریپت ساخت مدل ستاره‌ای انبار داده (`Healthcare_DW`).
- `SQL_Scripts/03_Staging_Validation_Queries.sql` — کوئری‌های کنترل کیفیت، شمارش رکوردها و پروفایلینگ جغرافیایی در Staging.
- `SQL_Scripts/04_Load_DW_Dimensions.sql` — اسکریپت‌های پاکسازی و بارگذاری تمام ۵ جدول بُعد انبار داده.
- `SQL_Scripts/05_DW_Validation_Queries.sql` — کوئری‌های تایید و اعتبارسنجی جداول بُعد و تست `JOIN` مدل ستاره‌ای `Fact_Inpatient_Quality`.
- `Healthcare_ETL/` — پروژه Visual Studio شامل پکیج‌های SSIS (`01_Stage_HCAHPS.dtsx`، `02_Stage_PQI.dtsx`، `03_DW_Facts.dtsx`).

### 📊 وضعیت فعلی پیشرفت پروژه (Roadmap & Status)
- [x] **گام ۱:** تعریف سناریوی تجاری، تحلیل داده‌های خام و طراحی مدل مفهومی Star Schema
- [x] **گام ۲:** ساخت پایگاه داده `Healthcare_staging` و اسکریپت‌های DDL جداول پایه
- [x] **گام ۳:** توسعه پکیج ETL در SSIS و بارگذاری موفق دیتاسِت اول (HCAHPS) در لایه Staging (`۵۱۲,۲۰۹` رکورد نظرسنجی، `۴,۷۸۷` بیمارستان، `۱۰۷` شاخص)
- [x] **گام ۴:** استخراج و بارگذاری دیتاسِت دوم (شاخص‌های بالینی PQI) در لایه Staging (`۱۴,۱۱۲` رکورد بالینی، `۲۱` شاخص بیماری)
- [x] **گام ۵-الف:** طراحی و ساخت جداول ابعاد و حقایق در انبار داده اصلی (`Healthcare_DW`)
- [x] **گام ۵-ب:** پر کردن و اعتبارسنجی تمام ۵ جدول بُعد انبار داده (`Dim_Date`، `Dim_Geography`، `Dim_Facility`، `Dim_Measure`، `Dim_PQI_Measure`)
- [x] **گام ۵-پ (بخش ۱):** بارگذاری، پاکسازی و اعتبارسنجی جدول حقایق `Fact_Inpatient_Quality` (`۱۳,۸۸۸` رکورد) در SSIS با `Conditional Split` و `Lookup`
- [ ] **گام ۵-پ (بخش ۲):** بارگذاری و پاکسازی جدول حقایق `Fact_Patient_Survey` (`۵۱۲,۲۰۹` رکورد) در SSIS *(ایستگاه بعدی)*
- [ ] **گام ۶:** ساخت مکعب تحلیلی (Cube) در SSAS و تعریف KPIها
- [ ] **گام ۷:** طراحی داشبورد مدیریتی در Power BI و زمان‌بندی خودکار با SQL Server Agent

---

### 👤 Author / توسعه‌دهنده
**Mohammadreza Aghebati**  
[GitHub](https://github.com/Mohammadrezaaghebati) | [LinkedIn](https://www.linkedin.com/in/mohammadreza-aghebati/)