-- ============================================================
-- Chennai Real Estate Sales Analysis
-- Database: chennai_real_estate | Tool: MySQL 8
-- Part A (Q1-Q7): the 7 business questions
-- Part B (Q8-Q16): deeper analysis (projects, customers, sales team, trends)
-- ============================================================
USE chennai_real_estate;

-- Q1: Which area is selling most?

SELECT p.locality,
       COUNT(*) AS total_bookings FROM bookings b
       JOIN units u ON b.unit_id = u.unit_id
       JOIN projects p ON u.project_id  = p.project_id       
       WHERE b.status <>'Cancelled'
       GROUP BY p.locality ORDER BY total_bookings DESC;
       
-- Result: Sholinganallur is most selling area.

-- Q2: Which area costs highest?

SELECT p.locality,
       ROUND(AVG(list_price) / 10000000, 2) AS avg_price_crore,
       ROUND(AVG(list_price_per_sqft), 0) AS avg_price_sqft
FROM units u
JOIN projects p ON u.project_id = p.project_id
GROUP BY p.locality
ORDER BY avg_price_crore DESC, avg_price_sqft DESC;

-- Result: Adyar is the costliest area (avg Rs 2.14 crore, Rs 15,612 per sq ft),
-- followed by Anna Nagar and Guindy. Perumbakkam is the cheapest (Rs 5,161 per sq ft).
-- The ranking is identical by total price and by price per sq ft.

-- Q3: Most Selling Flat types?

SELECT u.bhk AS Flat_type,
       COUNT(*) AS total_bookings FROM bookings b
       JOIN units u ON b.unit_id = u.unit_id
       WHERE b.status <>'Cancelled'
       GROUP BY u.bhk ORDER BY total_bookings DESC;
       
-- Result: 2BHK (347) and 3BHK (337) sell almost equally, together about 80% of bookings.
-- 1BHK (109) and 4BHK (46) are far lower.

-- Q4: Top Performing sales executive?

WITH agent_sales AS (
    SELECT a.agent_id AS agent_id,
           a.agent_name AS agent_name,
           COUNT(*)            AS bookings_made,
           SUM(b.agreed_price) AS sales_value
    FROM bookings b
    JOIN leads l   ON b.lead_id = l.lead_id
    JOIN agents a  ON l.agent_id = a.agent_id
    WHERE b.status = 'Booked'
    GROUP BY a.agent_id, a.agent_name
)
SELECT agent_name,
       bookings_made,
       ROUND(sales_value / 10000000, 2) AS sales_crore,
       ROUND(sales_value / bookings_made / 10000000, 2) AS avg_deal_crore
FROM agent_sales
ORDER BY sales_value DESC
LIMIT 5;

-- Result: Nandini C leads on both bookings (85) and sales value (Rs 82.89 crore).
-- Dhanush K is second, with the highest average deal size (about Rs 1.08 crore).
-- Ranking by bookings vs by value differs for the 3rd and 4th places (Elango P vs Kishore B).

-- Q5: How many units have been sold in each project?

SELECT p.project_name,
       p.locality,
       p.total_units,
       p.segment,
       COUNT(DISTINCT b.unit_id) AS units_sold,
       ROUND(100 * COUNT(DISTINCT b.unit_id) / p.total_units, 1) AS pct_sold
FROM projects p
LEFT JOIN units u    ON u.project_id = p.project_id
LEFT JOIN bookings b ON b.unit_id = u.unit_id
                      AND b.status <> 'Cancelled'
GROUP BY p.project_id, p.project_name, p.locality, p.total_units, p.segment
ORDER BY units_sold DESC;

-- Result: OMR Lakeview leads with 128 units sold (88.9%), followed by Tambaram Residency (102).
-- Marina Heights is the slowest at 52.7% sold. Premium projects average about 62% sold
-- vs about 77-79% for mid-range and affordable.

-- Q6: Which executives handle the most leads?

SELECT a.agent_name,
       a.team,
       COUNT(*) AS total_leads
FROM leads l
JOIN agents a ON l.agent_id = a.agent_id
GROUP BY a.agent_id, a.agent_name, a.team
ORDER BY total_leads DESC
LIMIT 5;

-- Result: Elango P handles the most leads (467), followed by Bhavani S (453) and Hema L (451),
-- all in Team Beta. Lead volume is similar across agents (top 5 within 435-467).
-- Top sellers Nandini C and Dhanush K are not in the top 5 for leads, so they convert more
-- of their leads into bookings.

-- Q7: Which type of customers buys most, by occupation?
SELECT c.occupation,
       COUNT(*)                                  AS bookings_made,
       ROUND(SUM(b.agreed_price) / 10000000, 2)  AS sales_crore
FROM bookings b
JOIN leads l      ON b.lead_id = l.lead_id
JOIN customers c ON l.customer_id = c.customer_id
WHERE b.status = 'Booked'
GROUP BY c.occupation
ORDER BY bookings_made DESC;

-- Result: IT Professionals buy the most (102 bookings, Rs 101.35 crore), followed by
-- Business Owners (92) and Government Employees (91). Ten occupations in total.
-- Self-employed buyers rank 8th by bookings (78) but 2nd by value (Rs 86.24 crore) because
-- they have the largest average deal (about Rs 1.11 crore). Engineers and Teachers also
-- spend more per deal than average.
-- Recommendation: IT Professionals are the volume segment; Self-employed buyers are a high-value segment.

-- Q8: Which project/area is selling fastest? (units sold per month since launch)
WITH last_date AS (
    SELECT MAX(booking_date) AS d FROM bookings
),
project_pace AS (
    SELECT p.project_name,
           p.locality,
           p.launch_date,
           COUNT(*) AS units_sold,
           TIMESTAMPDIFF(MONTH, p.launch_date, ld.d) AS months_live
    FROM bookings b
    JOIN units u     ON b.unit_id = u.unit_id
    JOIN projects p  ON u.project_id = p.project_id
    CROSS JOIN last_date ld
    WHERE b.status = 'Booked'
    GROUP BY p.project_id, p.project_name, p.locality, p.launch_date, ld.d
)
SELECT project_name,
       locality,
       units_sold,
       months_live,
       ROUND(units_sold / NULLIF(months_live, 0), 1) AS units_per_month
FROM project_pace
ORDER BY units_per_month DESC;

-- Result: Siruseri Tech Park Homes sells fastest (6.2 units/month, 80 units in 13 months),
-- followed by Guindy Skyline (4.2). OMR Lakeview has sold the most units (128) but at a
-- slower pace (3.8/month) because it has been on sale for 34 months.
-- Caveat: average pace since launch; early months may be faster than later ones.

-- Q9: Sales performance by project segment

WITH project_sales AS (
   SELECT 
       p.total_units,
       p.segment,
       COUNT(DISTINCT b.unit_id) AS units_sold
FROM projects p
LEFT JOIN units u    ON u.project_id = p.project_id
LEFT JOIN bookings b ON b.unit_id = u.unit_id
                      AND b.status <> 'Cancelled'
GROUP BY p.project_id, p.project_name, p.locality, p.total_units, p.segment
)
SELECT segment,
       SUM(total_units) AS total_units,
       SUM(units_sold)  AS units_sold,
       ROUND(100 * SUM(units_sold) / SUM(total_units), 1) AS pct_sold
FROM project_sales
GROUP BY segment;
       

-- Result: Premium projects have sold 62.5% of units, versus 78.3% for Mid-range
-- and 79.5% for Affordable. Premium is the slowest-selling segment.

-- Q10: Which type of customers buys most, by age group?
SELECT c.age_group,
       COUNT(*)                                  AS bookings_made,
       ROUND(SUM(b.agreed_price) / 10000000, 2)  AS sales_crore
FROM bookings b
JOIN leads l      ON b.lead_id = l.lead_id
JOIN customers c ON l.customer_id = c.customer_id
WHERE b.status = 'Booked'
GROUP BY c.age_group
ORDER BY bookings_made DESC;

-- Result: The 31-40 age group buys the most (365 bookings, 43.5% of the total, Rs 351.84 crore),
-- more than twice any other group. The 25-30, 41-50 and 51+ groups are similar (18-19.5% each).
-- Average deal size is about Rs 0.95-0.97 crore in every age group.

-- Q11: Which team performs best?

WITH agent_sales AS (
    SELECT a.agent_id,
           a.agent_name,
           a.team,
           COUNT(*)            AS bookings_made,
           SUM(b.agreed_price) AS sales_value
    FROM bookings b
    JOIN leads l  ON b.lead_id = l.lead_id
    JOIN agents a ON l.agent_id = a.agent_id
    WHERE b.status = 'Booked'
    GROUP BY a.agent_id, a.agent_name, a.team
),
team_sales AS (
    SELECT team,
           SUM(bookings_made) AS bookings_made,
           SUM(sales_value)   AS sales_value
    FROM agent_sales
    GROUP BY team
),
team_size AS (
    SELECT team, COUNT(*) AS agents
    FROM agents
    GROUP BY team
)
SELECT s.team,
       z.agents,
       s.bookings_made,
       ROUND(s.sales_value / 10000000, 2)              AS sales_crore,
       ROUND(s.sales_value / z.agents / 10000000, 2)   AS crore_per_agent,
       ROUND(s.sales_value / s.bookings_made / 10000000, 2) AS avg_deal_crore
FROM team_sales s
JOIN team_size z ON s.team = z.team
ORDER BY s.sales_value DESC;

-- Result: Team Beta leads on total sales (Rs 297.01 crore) and per agent (Rs 59.40 crore).
-- All teams have 5 agents, so team size does not explain the gap.
-- Beta wins on volume (313 bookings); Alpha has the largest average deal but the fewest bookings.

-- Q12: Rank agents by bookings and by sales value
WITH agent_sales AS (
    SELECT a.agent_id,
           a.agent_name,
           a.team,
           COUNT(*)            AS bookings_made,
           SUM(b.agreed_price) AS sales_value
    FROM bookings b
    JOIN leads l  ON b.lead_id = l.lead_id
    JOIN agents a ON l.agent_id = a.agent_id
    WHERE b.status = 'Booked'
    GROUP BY a.agent_id, a.agent_name, a.team
)
SELECT agent_name,
       team,
       bookings_made,
       ROUND(sales_value / 10000000, 2)                 AS sales_crore,
       RANK() OVER (ORDER BY bookings_made DESC)        AS rank_by_bookings,
       RANK() OVER (ORDER BY sales_value DESC)          AS rank_by_value
FROM agent_sales
ORDER BY rank_by_value;

-- Result: Nandini C ranks 1st on both measures (85 bookings, Rs 82.89 crore),
-- and Dhanush K is 2nd on both (70 bookings, Rs 75.88 crore).
-- The two rankings differ at 3rd and 4th place: Elango P is 3rd by bookings (65) but
-- 4th by value (Rs 59.37 crore), while Kishore B is 4th by bookings (63) but 3rd by value
-- (Rs 61.31 crore), because Kishore closes larger deals.
-- Takeaway: ranking by bookings alone can hide differences in deal size.

-- Q13: Top agent in each team (by sales value)

WITH agent_sales AS (
    SELECT a.agent_id,
           a.agent_name,
           a.team,
           COUNT(*)            AS bookings_made,
           SUM(b.agreed_price) AS sales_value
    FROM bookings b
    JOIN leads l  ON b.lead_id = l.lead_id
    JOIN agents a ON l.agent_id = a.agent_id
    WHERE b.status = 'Booked'
    GROUP BY a.agent_id, a.agent_name, a.team
),
ranked AS (
    SELECT agent_name,
           team,
           bookings_made,
           sales_value,
           RANK() OVER (PARTITION BY team ORDER BY sales_value DESC) AS team_rank
    FROM agent_sales
)
SELECT team,
       agent_name,
       bookings_made,
       ROUND(sales_value / 10000000, 2) AS sales_crore
FROM ranked
WHERE team_rank = 1
ORDER BY sales_value DESC;

-- Result: Beta: Nandini C (Rs 82.89 crore); Alpha: Dhanush K (Rs 75.88 crore); Gamma: Chitra M (Rs 56.55 crore).
-- Alpha relies most on its top agent (about 30% of team sales); Gamma's sales are the most evenly spread.

-- Q14: Lead-to-booking conversion rate per agent
WITH leads_per_agent AS (
    SELECT agent_id, COUNT(*) AS total_leads
    FROM leads
    GROUP BY agent_id
),
bookings_per_agent AS (
    SELECT l.agent_id, COUNT(*) AS bookings_made
    FROM bookings b
    JOIN leads l ON b.lead_id = l.lead_id
    WHERE b.status = 'Booked'
    GROUP BY l.agent_id
)
SELECT a.agent_name,
       a.team,
       lp.total_leads,
       bp.bookings_made,
       ROUND(100 * bp.bookings_made / lp.total_leads, 1) AS conversion_pct
FROM agents a
JOIN leads_per_agent lp    ON a.agent_id = lp.agent_id
JOIN bookings_per_agent bp ON a.agent_id = bp.agent_id
ORDER BY conversion_pct DESC;

-- Result: Nandini C converts best (20.6%: 85 bookings from 412 leads), followed by Dhanush K (16.7%).
-- Elango P handles the most leads (467) but converts only 13.9%.
-- Lead volume does not explain sales performance; conversion does.
-- Caveat: recent open leads may understate conversion for all agents.

-- Q15: Monthly sales with running total

WITH monthly AS (
    SELECT DATE_FORMAT(booking_date, '%Y-%m') AS month,
           COUNT(*)          AS bookings,
           SUM(agreed_price) AS sales_value
    FROM bookings
    WHERE status = 'Booked'
    GROUP BY DATE_FORMAT(booking_date, '%Y-%m')
)
SELECT month,
       bookings,
       ROUND(sales_value / 10000000, 2)                           AS sales_crore,
       SUM(bookings) OVER (ORDER BY month)                        AS running_bookings,
       ROUND(SUM(sales_value) OVER (ORDER BY month) / 10000000, 2) AS running_sales_crore
FROM monthly
ORDER BY month;

-- Q15: Monthly sales with running total (Nov 2023 - Sep 2026)
-- Result: 839 bookings and Rs 806.08 crore in total. Annual sales grew from Rs 186.62 crore (2024)
-- to Rs 337.92 crore (2025); Jan-Sep 2026 is about 13% ahead of Jan-Sep 2025.
-- Peak month: Oct 2025 (41 bookings, Rs 41.72 crore). August 2026 (Rs 20.20 crore) is the weakest
-- month since Feb 2025 and is not seasonal (Aug 2024 and Aug 2025 were strong).

-- Q15b: Monthly sales with running total (2026 only)
WITH monthly AS (
    SELECT DATE_FORMAT(booking_date, '%Y-%m') AS month,
           COUNT(*)          AS bookings,
           SUM(agreed_price) AS sales_value
    FROM bookings
    WHERE status = 'Booked'
      AND booking_date >= '2026-01-01'
      AND booking_date <  '2027-01-01'
    GROUP BY DATE_FORMAT(booking_date, '%Y-%m')
)
SELECT month,
       bookings,
       ROUND(sales_value / 10000000, 2)                            AS sales_crore,
       SUM(bookings) OVER (ORDER BY month)                         AS running_bookings,
       ROUND(SUM(sales_value) OVER (ORDER BY month) / 10000000, 2) AS running_sales_crore
FROM monthly
ORDER BY month;

-- Result: Jan-Sep 2026 brought 281 bookings and Rs 267.35 crore (about 31 bookings and
-- Rs 29.7 crore per month). April is the strongest month by value (Rs 38.14 crore) and
-- August the weakest (Rs 20.20 crore). September recovers to Rs 32.14 crore.

-- Q16: Month-over-month growth in bookings and sales
WITH monthly AS (
    SELECT DATE_FORMAT(booking_date, '%Y-%m') AS month,
           COUNT(*)          AS bookings,
           SUM(agreed_price) AS sales_value
    FROM bookings
    WHERE status = 'Booked'
    GROUP BY DATE_FORMAT(booking_date, '%Y-%m')
),
with_prev AS (
    SELECT month,
           bookings,
           sales_value,
           LAG(bookings)    OVER (ORDER BY month) AS prev_bookings,
           LAG(sales_value) OVER (ORDER BY month) AS prev_sales
    FROM monthly
)
SELECT month,
       bookings,
       ROUND(sales_value / 10000000, 2)                           AS sales_crore,
       ROUND(100 * (bookings - prev_bookings) / prev_bookings, 1) AS bookings_mom_pct,
       ROUND(100 * (sales_value - prev_sales) / prev_sales, 1)    AS sales_mom_pct
FROM with_prev
ORDER BY month;

-- Note: early months (2023-24) have very low volumes (2-10 bookings), so percentage changes
-- are large and noisy. Growth rates are more reliable from 2025, when volumes are ~30 a month.