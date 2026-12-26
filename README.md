# Financial Complaint Intelligence & Root Cause Analysis

**Dashboard:** https://public.tableau.com/app/profile/prachi.patel4027/viz/FinancialComplaintIntelligence/1_Overview
**Notebook:** https://www.kaggle.com/code/prachii2616/financial-complaint-intelligence-and-root-cause-an

## Dashboard Preview
![Executive overview](visuals/1_overview.png)
![Company performance](visuals/2_companies.png)
![Root cause](visuals/3_root_cause.png)
![Geography](visuals/4_geography.png)
![Recommendations](visuals/5_recommendations.png)

## Business Problem
The Financial Services Company would like to know what issues are arising, how quickly do they deal with them and which issues should be investigated more.

## Data
The data from Oct 2021 to Sept 2026 was analysed. This was done via a 5% stratified sample taking every 20th complaint giving 793,074 out of 15,872,796 complaints.

## Tools
Used were Python(pandas,scipy,statsmodels,Matplotlib,Seaborn ) , SQLite and Tableau Public. All work was done on the Kaggle platform.

## Methodology
1. Load the data and analyse checking for duplicates, missing values and dates.
2. Create a new SQL View by renaming the products and answer 15 Business Questions using CTE’s and Window Functions.
3. Look at the key areas which were Firms, Regions and Response Times.
4. Run a Chi-Square Test and update the Firm results and Confidence Intervals.
5. Do some Pareto Analysis to come up with a priority score based on volume, increase in volume and Late Response %.
6. Build 5 Dashboards in Tableau.

## Key Findings
Monthly complaints increased from less than 2,000 at the end of 2021 to approximately 33,000 by 2026.
87.37% of the complaints relate to credit. Trans Union, Equifax and Experian make up about 84% of the complaints.
Three items make up 85% of the total complaints.
The overall late response rate is 0.43%. However the rates for MOHELA (39.24%) and CCS Financial Services (15.24%) are much higher (1445 and 1227 respectively).
Approximately 45% of the complaints relating to debt collection involve trying to collect a debt that does not exist.
Approximately 58% of the complaints relating to checking and savings accounts are around account management.

## Statistical Results
There is a statistically significant relationship between the type of product and the timeliness of the response (χ²= 38,096.5, df=10, p<.001, Cramer’s V= 0.219). This is a weak to moderate relationship. There was one of the 22 expected counts that was less than 5 (2.85).

## Priority Ranking
The score was 0.4 x Volume + 0.3 x Growth + 0.3 x Untimely Rate (each scaled appropriately). This compared Oct 2025 to Sept 2026 against the prior year. The top 3 issues were incorrect information on a credit report, debt collector’s taking or threatening some form of negative or legal action (+169% increase) (untimely rate 5.85%) and a company’s investigation. All of the top 10 stayed in the top 10 when equal weight was used.

## Recommendations
- Look at how people challenge, check and correct info on their credit report.
- Get the time taken to reply to customer complaints re-loans.
- Look at letters sent out to customers regarding debts and what procedure is used before taking any other action.
- Have a look at how CCS Financial Services deal with customer complaints.
- Analyse “managing an account” to see which bit does not work.

## Limitations
The data is based on a 5% sample hence there will be limited info on small companies.
The complaint is not a verified problem but one that has been raised by the consumer.
This analysis did not take into account the size of the company, no. of customers or state population.
The data did not have dates when the complaint was resolved therefore could not be analysed.
Some of the headings were changed during the year.
Complaints were not analysed.

## Suggestions for the future
Use the populations and numbers of customers as denominators and analyse the complaints.
