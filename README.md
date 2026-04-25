# 🏥 Nigerian Healthcare Database Analytics

## 📌 Project Overview
This project is an end-to-end relational database architecture and analytics pipeline built entirely in SQL Server. Designed to mirror the data infrastructure of government health agencies and NGOs, this project analyzes synthetic healthcare data across 36 states and the FCT. It evaluates facility infrastructure, epidemiological disease burdens, and hospital admission trends to generate actionable health policy insights.

## 🛠️ Tech Stack & Skills
* **Database Engine:** Microsoft SQL Server (T-SQL)
* **Core Skills:** Relational Database Design (DDL), ETL Pipeline Debugging (`BULK INSERT`), Data Quality Assurance
* **Advanced SQL:** Common Table Expressions (CTEs), Window Functions (`OVER`, `PARTITION BY`, `RANK`, `NTILE`), Conditional Logic (`CASE WHEN`), Multi-table `JOIN` aggregations.

## 🗄️ Database Architecture
The database (`NigeriaHealthDB`) consists of a strictly typed `NgHealthData` schema with enforced Primary and Foreign Key constraints to maintain referential integrity.
* **`health_facilities` (Dimension Table):** Tracks capacity, ownership (Government, Private, NGO), and classification of medical centers.
* **`disease_cases` (Fact Table):** Logs monthly epidemiological surveillance data (cases and deaths) for outbreaks like Malaria and Cholera.
* **`admissions` (Fact Table):** Contains transactional patient encounter records, including diagnoses, lengths of stay, and financial treatment costs.

## 🧹 Data Quality & Governance
A robust QA protocol was executed before analysis:
* **Duplicate Resolution:** Identified and purged 50,000 ETL pipeline primary key duplicates using `ROW_NUMBER()` window functions.
* **Integrity Validation:** Validated chronological logic, ensuring zero instances of negative patient lengths of stay (discharge dates preceding admission dates).
* **Null Handling:** Confirmed missing discharge dates logically represented ongoing hospitalizations rather than pipeline failures.

## 📊 Key Business & Policy Insights
Advanced analytical queries were deployed to answer critical healthcare logistics questions:
1. **Facility Utilization:** Identified a real-world volume inversion where Primary Health Centres (PHCs) dominate the physical infrastructure footprint, but Secondary and Tertiary hospitals handle the vast majority of admitted patient volume.
2. **Disease Burden & Severity:** Calculated exact Case Fatality Rates (CFR) using float conversion to bypass integer division limitations, actively ranking the 5 states with the deadliest Malaria outbreaks. 
3. **Financial Reporting:** Created dynamic treatment cost bands (Affordable, Moderate, Expensive) across demographic age groups to compare public vs. private healthcare affordability.
4. **Outbreak Categorization:** Utilized `NTILE()` percentiles to automatically classify regional disease outbreaks into High, Moderate, and Low severity tiers for immediate dashboard reporting.

## 🚀 How to Run the Scripts
1. Execute `Phase1_Schema_Setup.sql` to generate the database and table structures.
2. Update the local file paths in the `BULK INSERT` commands and run the data load.
3. Execute the analytical queries in Phases 2-8 to reproduce the quality assurance checks and policy reports.
