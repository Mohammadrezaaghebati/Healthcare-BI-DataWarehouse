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
2. **Prevention Quality Indicators (PQI):** Macro-level, annual county-level clinical reports measuring preventable hospital admissions for chronic conditions.

### 🛠️ Tech Stack
* **Database & SQL:** SQL Server, SSMS, DataGrip
* **ETL & Data Integration:** SQL Server Integration Services (SSIS - Visual Studio)
* **OLAP & Analytical Modeling:** SQL Server Analysis Services (SSAS - *Planned*)
* **Data Visualization:** Power BI Desktop (*Planned*)
* **Version Control:** Git & GitHub Desktop

### 🏗️ Data Architecture & Engineering Challenges Solved (Phases 1 & 2)
So far, the conceptual Star Schema architecture has been finalized, and the **Staging Layer** for the primary dataset has been fully developed, optimized, and loaded:

* **Resolving Granularity Mismatch:** Designed a multi-fact architecture (`fact_patient_survey` and `fact_inpatient_quality`) bridged via Conformed Dimensions (`County` and `Date`) to reconcile hospital-level daily/periodic surveys with county-level annual clinical rates.
* **Staging Layer Implementation (`Healthcare_staging`):**
  * **Data Integrity & Schema Design:** Utilized `NVARCHAR` across IDs (`FacilityID`, `Zipcode`) to preserve leading zeros, and stored raw metrics as strings to safely ingest non-numeric values (e.g., `"Not Applicable"`) without SSIS runtime failures.
  * **CSV Parsing & Delimiter Handling:** Configured double-quote (`"`) Text Qualifiers in the Flat File Connection Manager to accurately parse multi-comma text descriptions.
  * **Unicode Standardization:** Implemented `Data Conversion` transformations to convert ANSI (`DT_STR`) flat file streams into Unicode (`DT_WSTR`) compatible with SQL Server `NVARCHAR` columns.
  * **Memory & Buffer Optimization:** Eliminated 16 wide, unnecessary text columns directly at the `Flat File Source` before reaching the blocking `Sort` transformation. This prevented memory buffer overflow (Disk Spooling) and reduced execution time from 20+ minutes to **under 1 second**.
  * **Idempotent Loads:** Integrated `Execute SQL Task` blocks in the Control Flow to `TRUNCATE` staging tables prior to each ingestion run.

### 📊 Project Roadmap & Current Status
- [x] **Phase 1:** Business problem definition, raw data profiling, and conceptual Star Schema design.
- [x] **Phase 2:** Provisioning `Healthcare_staging` database and authoring DDL scripts.
- [x] **Phase 3:** Developing SSIS ETL pipelines and completing Stage 1 data ingestion:
  - `fact_patient_survey`: **512,209** records loaded.
  - `DIM_facility`: **4,787** unique healthcare facilities deduplicated and loaded.
  - `Dim_Measure`: **107** unique survey measures deduplicated and loaded.
- [ ] **Phase 4:** Parsing and ingesting Dataset 2 (PQI Clinical Indicators) into Staging *(Next Step)*.
- [ ] **Phase 5:** Building the core `Data Warehouse`, cleansing metrics, and generating Surrogate Keys.
- [ ] **Phase 6:** Developing the SSAS OLAP Cube and authoring MDX/DAX KPIs.
- [ ] **Phase 7:** Building an interactive Power BI dashboard and automating workflows via SQL Server Agent.

---

## نسخه فارسی

### 📌 معرفی پروژه و مسئله کسب‌وکار (Business Problem)
این پروژه یک راهکار جامع مهندسی داده و هوش تجاری (End-to-End BI & Data Warehousing) در حوزه سلامت و درمان است. هدف اصلی، پاسخ به یک چالش مدیریتی کلیدی با ترکیب داده‌های تجربه‌محور بیماران و شاخص‌های کلان بالینی است:
> **سوال تجاری:** «آیا در شهرستان‌هایی که فشار بیماری‌های مزمن (مانند دیابت و نارسایی قلبی) بالاست، کیفیت خدمات بیمارستانی و نمره رضایت بیماران افت می‌کند؟»

### 🗂️ منابع داده (Data Sources)
1. **نظرسنجی تجربه بیماران (HCAHPS Hospital Survey):** داده‌های خام در سطح بیمارستان (Facility-level) شامل بیش از **۵۱۲,۲۰۹ رکورد** از پورتال رسمی CMS.gov (دارای ساختار غیرنرمال، مقادیر متنی در ستون‌های عددی و شناسه‌های دارای صفر ابتدایی).
2. **شاخص‌های کیفیت پیشگیری بالینی (PQI - Prevention Quality Indicators):** داده‌های کلان در سطح شهرستان (County-level) و سالانه، شامل نرخ‌های بستری قابل پیشگیری بیماری‌های مزمن.

### 🛠️ ابزارها و تکنولوژی‌ها (Tech Stack)
* **Database & SQL:** SQL Server, SSMS, DataGrip
* **ETL & Data Integration:** SQL Server Integration Services (SSIS - Visual Studio)
* **OLAP & Analytical Modeling:** SQL Server Analysis Services (SSAS - *در دست توسعه*)
* **Data Visualization:** Power BI Desktop (*در دست توسعه*)
* **Version Control:** Git & GitHub Desktop

### 🏗️ معماری داده و چالش‌های مهندسی حل‌شده (فاز ۱ و ۲)
تا به اینجای مسیر، طراحی معماری ستاره‌ای (Star Schema) تکمیل شده و لایه **Staging** برای دیتاسِت اول به صورت کامل پیاده‌سازی و بارگذاری شده است:

* **حل چالش اختلاف دانه‌بندی (Granularity Mismatch):** طراحی معماری دو فکتی (`fact_patient_survey` و `fact_inpatient_quality`) که از طریق ابعاد مشترک جغرافیا (`County`) و زمان (`Date`) به یکدیگر متصل می‌شوند.
* **طراحی و پیاده‌سازی لایه Staging (`Healthcare_staging`):**
  * **حفظ یکپارچگی داده‌ها (Data Integrity):** استفاده از نوع داده `NVARCHAR` برای شناسه‌ها (`FacilityID`, `Zipcode`) جهت جلوگیری از حذف صفرهای سمت چپ (Leading Zeros) و مدیریت مقادیر متنی مانند `"Not Applicable"` در ستون‌های امتیازی بدون کرش کردن SSIS.
  * **مدیریت Text Qualifier در فایل‌های CSV:** پیکربندی دابل‌کوتیشن (`"`) در Flat File Connection Manager برای جلوگیری از به‌هم‌ریختگی ستون‌ها در متون حاوی ویرگول.
  * **تبدیل استاندارد یونیکد:** استفاده از بلوک `Data Conversion` برای تبدیل جریان داده غیر یونیکد (`DT_STR`) به یونیکد (`DT_WSTR`).
  * **بهینه‌سازی حافظه و رفع گلوگاه Sort:** حذف ۱۶ ستون متنی سنگین و غیرضروری از نقطه ورود (`Flat File Source`) پیش از ورود به بلوک مسدودکننده `Sort` که منجر به جلوگیری از سرریز حافظه (Disk Spooling) و کاهش زمان اجرای پکیج از بیش از ۲۰ دقیقه به **زیر ۱ ثانیه** شد.
  * **بارگذاری ایزوله و تکرارپذیر (Idempotency):** افزودن `Execute SQL Task` در سطح Control Flow برای اجرای دستور `TRUNCATE TABLE` پیش از هر بار اجرای پکیج.

### 📊 وضعیت فعلی پیشرفت پروژه (Roadmap & Status)
- [x] **گام ۱:** تعریف سناریوی تجاری، تحلیل داده‌های خام و طراحی مدل مفهومی Star Schema
- [x] **گام ۲:** ساخت پایگاه داده `Healthcare_staging` و اسکریپت‌های DDL جداول پایه
- [x] **گام ۳:** توسعه پکیج ETL در SSIS و بارگذاری موفق دیتاسِت اول در لایه Staging:
  - `fact_patient_survey`: **۵۱۲,۲۰۹** رکورد بارگذاری شد.
  - `DIM_facility`: **۴,۷۸۷** بیمارستان یکتا استخراج و ثبت شد.
  - `Dim_Measure`: **۱۰۷** شاخص نظرسنجی یکتا استخراج و ثبت شد.
- [ ] **گام ۴:** استخراج و بارگذاری دیتاسِت دوم (شاخص‌های بالینی PQI) در لایه Staging *(ایستگاه بعدی)*
- [ ] **گام ۵:** طراحی و بارگذاری انبار داده اصلی (`Data Warehouse`)، اعمال پاکسازی نهایی و ساخت کلیدهای جایگزین (Surrogate Keys)
- [ ] **گام ۶:** ساخت مکعب تحلیلی (Cube) در SSAS و تعریف KPIها
- [ ] **گام ۷:** طراحی داشبورد مدیریتی در Power BI و زمان‌بندی خودکار با SQL Server Agent

---

### 👤 Author / توسعه‌دهنده
**Mohammadreza Aghebati**  
[GitHub](https://github.com/Mohammadrezaaghebati) | [LinkedIn](https://www.linkedin.com/in/mohammadreza-aghebati/)
```[cite: 1, 2, 3, 4, 5]

---
