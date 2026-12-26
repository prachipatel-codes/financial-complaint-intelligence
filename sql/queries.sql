-- Financial Complaint Intelligence: SQLite queries
-- Table "complaints" is created from the 5% sample in the Kaggle notebook.

-- DATA VALIDATION
SELECT COUNT(*) - COUNT(DISTINCT complaint_id) AS extra_rows FROM complaints;

SELECT SUM(product IS NULL) AS product, SUM(sub_product IS NULL) AS sub_product,
       SUM(sub_issue IS NULL) AS sub_issue, SUM(company IS NULL) AS company,
       SUM(state IS NULL) AS state
FROM complaints;

SELECT SUM(date(date_received) IS NULL) AS bad_received,
       SUM(date(date_sent_to_company) IS NULL) AS bad_sent,
       SUM(date(date_sent_to_company) < date(date_received)) AS sent_before_received
FROM complaints;

SELECT timely_response, COUNT(*) FROM complaints GROUP BY timely_response;

-- CLEAN VIEW
DROP VIEW IF EXISTS complaints_clean;
CREATE VIEW complaints_clean AS
SELECT complaint_id,
       date(date_received) AS date_received,
       date(date_sent_to_company) AS date_sent_to_company,
       CAST(julianday(date_sent_to_company) - julianday(date_received) AS INTEGER) AS days_to_send,
       CASE
         WHEN sub_product LIKE '%credit repair%' THEN 'Debt or credit management'
         WHEN product LIKE 'Credit reporting%' THEN 'Credit reporting'
         WHEN product = 'Credit card or prepaid card' AND sub_product LIKE '%credit card%' THEN 'Credit card'
         WHEN product = 'Credit card or prepaid card' THEN 'Prepaid card'
         WHEN product LIKE 'Payday loan%' THEN 'Payday, title or personal loan'
         ELSE product
       END AS product,
       product AS original_product,
       COALESCE(sub_product, 'Not specified') AS sub_product,
       issue,
       COALESCE(sub_issue, 'Not specified') AS sub_issue,
       company,
       COALESCE(state, 'Not specified') AS state,
       submitted_via, company_response, timely_response
FROM complaints;

-- Q1 Complaints by product
SELECT product, COUNT(*) AS complaints FROM complaints_clean GROUP BY product ORDER BY complaints DESC;

-- Q2 Top 10 issues
SELECT issue, COUNT(*) AS complaints FROM complaints_clean GROUP BY issue ORDER BY complaints DESC LIMIT 10;

-- Q3 Top 10 companies
SELECT company, COUNT(*) AS complaints FROM complaints_clean GROUP BY company ORDER BY complaints DESC LIMIT 10;

-- Q4 and Q9 Monthly trend and month-over-month growth
WITH m AS (
  SELECT strftime('%Y-%m', date_received) AS month, COUNT(*) AS complaints
  FROM complaints_clean GROUP BY month
)
SELECT month, complaints,
       ROUND(100.0 * (complaints - LAG(complaints) OVER (ORDER BY month))
             / LAG(complaints) OVER (ORDER BY month), 2) AS mom_growth_pct
FROM m ORDER BY month;

-- Q5 Timely rate by company
SELECT company, COUNT(*) AS complaints,
       ROUND(100.0 * AVG(timely_response = 'Yes'), 2) AS timely_pct
FROM complaints_clean GROUP BY company HAVING COUNT(*) >= 100 ORDER BY complaints DESC;

-- Q6 Untimely rate by product
SELECT product, COUNT(*) AS complaints, SUM(timely_response = 'No') AS untimely,
       ROUND(100.0 * AVG(timely_response = 'No'), 2) AS untimely_pct
FROM complaints_clean GROUP BY product ORDER BY untimely_pct DESC;

-- Q7 Top 3 sub-issues by product
WITH s AS (
  SELECT product, sub_issue, COUNT(*) AS complaints,
         ROW_NUMBER() OVER (PARTITION BY product ORDER BY COUNT(*) DESC) AS rn
  FROM complaints_clean WHERE sub_issue <> 'Not specified' GROUP BY product, sub_issue
)
SELECT * FROM s WHERE rn <= 3;

-- Q8 State distribution
SELECT state, COUNT(*) AS complaints FROM complaints_clean GROUP BY state ORDER BY complaints DESC;

-- Q10 Rank companies by untimely rate
WITH c AS (
  SELECT company, COUNT(*) AS complaints, 100.0 * AVG(timely_response = 'No') AS untimely_pct
  FROM complaints_clean GROUP BY company HAVING COUNT(*) >= 100
)
SELECT RANK() OVER (ORDER BY untimely_pct DESC) AS rnk, company, complaints,
       ROUND(untimely_pct, 2) AS untimely_pct
FROM c ORDER BY rnk;

-- Q11 Product share of total
SELECT product, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM complaints_clean GROUP BY product ORDER BY pct_of_total DESC;

-- Q12 High volume and worse than average timeliness
SELECT company, COUNT(*) AS complaints,
       ROUND(100.0 * AVG(timely_response = 'No'), 2) AS untimely_pct
FROM complaints_clean GROUP BY company
HAVING COUNT(*) >= 500
   AND AVG(timely_response = 'No') > (SELECT AVG(timely_response = 'No') FROM complaints_clean)
ORDER BY complaints DESC;

-- Q13 Quarterly trend
SELECT strftime('%Y', date_received) || '-Q' ||
       ((CAST(strftime('%m', date_received) AS INTEGER) + 2) / 3) AS quarter,
       COUNT(*) AS complaints,
       SUM(product <> 'Credit reporting') AS excluding_credit_reporting
FROM complaints_clean GROUP BY quarter ORDER BY quarter;

-- Q14 Company against overall average
WITH overall AS (SELECT 100.0 * AVG(timely_response = 'No') AS avg_pct FROM complaints_clean),
c AS (
  SELECT company, COUNT(*) AS complaints, 100.0 * AVG(timely_response = 'No') AS untimely_pct
  FROM complaints_clean GROUP BY company HAVING COUNT(*) >= 100
)
SELECT company, complaints, ROUND(untimely_pct, 2) AS untimely_pct,
       ROUND(untimely_pct - avg_pct, 2) AS gap_vs_average
FROM c CROSS JOIN overall ORDER BY gap_vs_average DESC;

-- Q15 Emerging issues (years run October to September)
WITH y AS (
  SELECT issue, CAST(strftime('%Y', date_received, '+3 months') AS INTEGER) AS yr, COUNT(*) AS complaints
  FROM complaints_clean GROUP BY issue, yr
),
g AS (
  SELECT *, LAG(complaints) OVER (PARTITION BY issue ORDER BY yr) AS previous,
            LAG(yr) OVER (PARTITION BY issue ORDER BY yr) AS previous_yr
  FROM y
)
SELECT issue, previous, complaints AS latest,
       ROUND(100.0 * (complaints - previous) / previous, 1) AS growth_pct
FROM g WHERE yr = 2026 AND previous_yr = 2025 AND previous >= 100
ORDER BY growth_pct DESC LIMIT 10;

-- ANALYTICAL VIEWS
DROP VIEW IF EXISTS monthly_complaint_summary;
CREATE VIEW monthly_complaint_summary AS
SELECT strftime('%Y-%m', date_received) AS month, product, COUNT(*) AS complaints,
       SUM(timely_response = 'No') AS untimely
FROM complaints_clean GROUP BY month, product;

DROP VIEW IF EXISTS company_performance_summary;
CREATE VIEW company_performance_summary AS
SELECT company, COUNT(*) AS complaints, SUM(timely_response = 'No') AS untimely
FROM complaints_clean GROUP BY company;

DROP VIEW IF EXISTS product_issue_summary;
CREATE VIEW product_issue_summary AS
SELECT product, issue, COUNT(*) AS complaints, SUM(timely_response = 'No') AS untimely
FROM complaints_clean GROUP BY product, issue;

DROP VIEW IF EXISTS state_complaint_summary;
CREATE VIEW state_complaint_summary AS
SELECT state, product, COUNT(*) AS complaints, SUM(timely_response = 'No') AS untimely
FROM complaints_clean GROUP BY state, product;
