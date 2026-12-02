Chennai Real Estate Sales Analysis (MySQL)
An end-to-end SQL analysis of a Chennai real estate sales database. I answered 7 business questions that a sales head would ask, then extended the analysis to project pace, the sales team, customer profile and monthly trends.
Tools: MySQL 8, MySQL Workbench
Data: Sample database `chennai\_real\_estate` of projects, units, leads, bookings, agents and customers, covering Nov 2023 to Sep 2026 (839 confirmed bookings, ₹806.08 crore in sales).
SQL file: `chennai\_real\_estate\_analysis.sql` (16 commented queries, each with its result)
---
Business questions
#	Question	Key finding
1	Which area is selling most?	Sholinganallur leads with 128 bookings, then Tambaram (102) and Perumbakkam (92). Adyar and Velachery are lowest (59 each).
2	Which area costs highest?	Adyar is costliest: avg ₹2.14 crore (₹15,612 per sq ft), versus ₹0.46 crore (₹5,161 per sq ft) in Perumbakkam. The ranking is identical by total price and per sq ft.
3	Most selling flat types?	2BHK (347) and 3BHK (337) sell almost equally and make up about 82% of bookings. 1BHK has 109 and 4BHK 46.
4	Top performing sales person?	Nandini C leads on bookings (85) and sales value (₹82.89 crore). Dhanush K is second (70 bookings, ₹75.88 crore) with the largest average deal.
5	How many units sold in each project?	OMR Lakeview is best sold (128 units, 88.9%); Marina Heights is slowest (52.7%).
6	Which executives handle the most leads?	Elango P handles the most (467), but lead volume is similar across agents (top 5 within 435-467).
7	Which customers buy most, by occupation?	IT Professionals (102 bookings, ₹101.35 crore). Self-employed buyers rank 8th by bookings but 2nd by value (largest average deal, about ₹1.11 crore).
Deeper analysis
#	Analysis	Key finding
8	Which project sells fastest? (units per month since launch)	Siruseri Tech Park Homes at 6.2 units/month, well ahead of Guindy Skyline (4.2). OMR Lakeview has sold the most units but at 3.8/month over 34 months.
9	Sales by project segment	Premium projects have sold 62.5% of units, versus 78.3% (Mid-range) and 79.5% (Affordable).
10	Buyers by age group	31-40 is the core segment: 365 bookings (43.5%), more than twice any other group. Average deal size is about the same (₹0.95-0.97 crore) in every age group.
11	Which team performs best?	Team Beta: ₹297.01 crore and ₹59.40 crore per agent (all teams have 5 agents), ahead of Gamma (₹51.60 crore) and Alpha (₹50.22 crore). Beta wins on volume (313 bookings).
12	Agent ranking by bookings and by value	Nandini C and Dhanush K rank 1st and 2nd on both. Elango P and Kishore B swap 3rd and 4th place depending on the measure.
13	Top agent in each team	Beta: Nandini C. Alpha: Dhanush K (about 30% of his team's sales). Gamma: Chitra M.
14	Lead-to-booking conversion per agent	Nandini C converts best (20.6%: 85 bookings from 412 leads). Elango P handles the most leads but converts only 13.9%.
15	Monthly sales with running total	Sales grew from ₹186.62 crore (2024) to ₹337.92 crore (2025). Jan-Sep 2026 is about 13% ahead of Jan-Sep 2025. Peak month: Oct 2025 (41 bookings, ₹41.72 crore).
16	Month-over-month growth (`LAG`)	Early months have very low volumes, so percentage changes are large and noisy; growth rates are more reliable from 2025.
Recommendations
Review Premium project pricing and marketing. Premium projects sell clearly slower than the other segments (62.5% vs about 78-80% sold), especially Marina Heights.
Look at lead allocation. Lead volume does not explain performance: top seller Nandini C converts 20.6% of her leads, while the agent with the most leads converts 13.9%. Coaching and routing more leads to high converters are worth testing.
Target the core buyers. The 31-40 age group and IT Professionals buy the most. Self-employed buyers are a smaller, high-value segment.
Investigate August 2026. Sales fell to ₹20.20 crore, the lowest since February 2025. It is not seasonal (August 2024 and 2025 were strong).
Database structure
Main tables used: `projects`, `units`, `bookings`, `leads`, `agents`, `customers`.
```
projects ──< units ──< bookings >── leads >── agents
                                      └────── customers
```
A booking belongs to one unit and one lead.
A lead belongs to one customer and one agent (and a project).
A unit belongs to one project.
SQL skills demonstrated
Multi-table `JOIN`s and `LEFT JOIN` (including filtering in the `ON` clause)
`GROUP BY`, aggregate functions and `HAVING`
Subqueries and CTEs (single and chained)
Window functions: `RANK()`, `ROW\_NUMBER()`, `SUM() OVER` (running totals), `LAG()`
Date functions (`DATE\_FORMAT`, `TIMESTAMPDIFF`)
Checking results (for example, totals reconcile to 839 bookings and ₹806.08 crore across queries)
Limitations
Counts are bookings and agreed prices from the database; they are not adjusted for payments received.
Recent open leads may understate conversion rates.
Sales pace is an average since launch; early months may be faster.
Only 10 projects, so segment comparisons show a signal, not proof.

## Screenshots

### Q1: Which area is selling most?
![Q1 result](Q1_Result.png)

### Q2: Which area costs highest?
![Q2 result](Q2_Result.png)

### Q5: Units sold in each project
![Q5 result](Q5_Result.png)

### Q8: Which project is selling fastest?
![Q8 result](Q8_Result.png)

Author
Lavanya | Chennai
GitHub | LinkedIn
