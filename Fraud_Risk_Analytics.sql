/*1 – Month-on-Month Fraud Growth 
Business question: Management wants to understand how fraud losses are changing every month compared to the previous month.*/
WITH monthly_fraud AS (
SELECT
DATE_FORMAT(t.transaction_date, '%Y-%m') AS fraud_month,
SUM(i.fraud_amount) AS total_fraud_amount
FROM transactions t
JOIN fraud_alerts f
ON t.transaction_id = f.transaction_id
JOIN investigations i
ON f.alert_id = i.alert_id
WHERE i.outcome = 'Confirmed Fraud'
GROUP BY fraud_month),
previous_month AS (
SELECT *,
LAG(total_fraud_amount) OVER (ORDER BY fraud_month) AS previous_month_fraud
FROM monthly_fraud)
SELECT *,
total_fraud_amount - previous_month_fraud AS difference,
ROUND( (total_fraud_amount - previous_month_fraud) / NULLIF(previous_month_fraud, 0) * 100, 2) AS mom_growth_percentage
FROM previous_month
ORDER BY fraud_month;

CREATE OR REPLACE VIEW vw_monthly_fraud_analysis AS
WITH monthly_fraud AS (
SELECT
DATE_FORMAT(t.transaction_date, '%Y-%m') AS fraud_month,
SUM(i.fraud_amount) AS total_fraud_amount
FROM transactions t
JOIN fraud_alerts f
ON t.transaction_id = f.transaction_id
JOIN investigations i
ON f.alert_id = i.alert_id
WHERE i.outcome = 'Confirmed Fraud'
GROUP BY fraud_month),
previous_month AS (
SELECT *,
LAG(total_fraud_amount) OVER (ORDER BY fraud_month) AS previous_month_fraud
FROM monthly_fraud)
SELECT *,
total_fraud_amount - previous_month_fraud AS difference,
ROUND( (total_fraud_amount - previous_month_fraud) / NULLIF(previous_month_fraud, 0) * 100, 2) AS mom_growth_percentage
FROM previous_month
ORDER BY fraud_month;


/*2 – Top 3 Fraud Cases by City
Business question: Management wants to identify the top three highest-value confirmed fraud cases within each city.*/
WITH ranked_fraud AS (
SELECT c.city, i.case_id, i.fraud_amount,DENSE_RANK() OVER (PARTITION BY c.city 
ORDER BY i.fraud_amount DESC) AS fraud_rank
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
JOIN fraud_alerts f ON t.transaction_id = f.transaction_id
JOIN investigations i ON f.alert_id = i.alert_id 
WHERE i.outcome = 'Confirmed Fraud'
)
SELECT *
FROM ranked_fraud
WHERE fraud_rank <= 3
ORDER BY city, fraud_rank;

CREATE OR REPLACE VIEW vw_top3_fraud_by_city AS
WITH ranked_fraud AS (
SELECT c.city, i.case_id, i.fraud_amount,DENSE_RANK() OVER (PARTITION BY c.city 
ORDER BY i.fraud_amount DESC) AS fraud_rank
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
JOIN fraud_alerts f ON t.transaction_id = f.transaction_id
JOIN investigations i ON f.alert_id = i.alert_id 
WHERE i.outcome = 'Confirmed Fraud'
)
SELECT *
FROM ranked_fraud
WHERE fraud_rank <= 3
ORDER BY city, fraud_rank;

/*3 – Investigation Turnaround Time
Business question: Management wants to understand how efficiently each investigation team is closing assigned cases.*/
SELECT assigned_team,
COUNT(case_id) AS total_closed_cases,
ROUND(AVG(TIMESTAMPDIFF(HOUR, opened_at, closed_at)), 2) AS avg_turnaround_hours,
MIN(TIMESTAMPDIFF(HOUR, opened_at, closed_at)) AS min_turnaround_hours,
MAX(TIMESTAMPDIFF(HOUR, opened_at, closed_at)) AS max_turnaround_hours
FROM investigations
WHERE investigation_status = 'Closed'
AND closed_at IS NOT NULL
GROUP BY assigned_team 
ORDER BY avg_turnaround_hours ASC;

CREATE OR REPLACE VIEW vw_team_turnaround_time AS
SELECT assigned_team,
COUNT(case_id) AS total_closed_cases,
ROUND(AVG(TIMESTAMPDIFF(HOUR, opened_at, closed_at)), 2) AS avg_turnaround_hours,
MIN(TIMESTAMPDIFF(HOUR, opened_at, closed_at)) AS min_turnaround_hours,
MAX(TIMESTAMPDIFF(HOUR, opened_at, closed_at)) AS max_turnaround_hours
FROM investigations
WHERE investigation_status = 'Closed'
AND closed_at IS NOT NULL
GROUP BY assigned_team 
ORDER BY avg_turnaround_hours ASC;

/*4 — Alerts Without Investigations
Business requirement: Management wants to identify fraud alerts that
have been generated but do not have an associated investigation record.*/
SELECT risk_category, COUNT(alert_id) AS uninvestigated_alerts
FROM fraud_alerts f
WHERE NOT EXISTS (
SELECT 1
FROM investigations i
WHERE f.alert_id = i.alert_id)
GROUP BY risk_category;

CREATE OR REPLACE VIEW vw_uninvestigated_alerts AS
SELECT risk_category, COUNT(alert_id) AS uninvestigated_alerts
FROM fraud_alerts f
WHERE NOT EXISTS (
SELECT 1
FROM investigations i
WHERE f.alert_id = i.alert_id)
GROUP BY risk_category;


/*5 — Team-wise Fraud Recovery Performance
Business requirement: Management wants to compare how effectively each investigation team recovers money from confirmed fraud cases.*/
WITH team_recovery AS (
SELECT assigned_team,
COUNT(case_id) AS total_cases,
SUM(CASE WHEN outcome = 'Confirmed Fraud' THEN 1 ELSE 0 END) AS confirmed_fraud_cases,
SUM(CASE WHEN outcome = 'Confirmed Fraud' THEN fraud_amount ELSE 0 END) AS total_fraud_amount,
SUM(CASE WHEN outcome = 'Confirmed Fraud' THEN recovered_amount ELSE 0 END) AS total_recovered_amount
FROM investigations
GROUP BY assigned_team)
SELECT *,
ROUND(total_recovered_amount /NULLIF(total_fraud_amount, 0) * 100, 2) AS recovery_rate,
total_fraud_amount - total_recovered_amount AS net_fraud_loss
FROM team_recovery
ORDER BY recovery_rate DESC;

CREATE OR REPLACE VIEW vw_team_recovery_performance AS
WITH team_recovery AS (
SELECT assigned_team,
COUNT(case_id) AS total_cases,
SUM(CASE WHEN outcome = 'Confirmed Fraud' THEN 1 ELSE 0 END) AS confirmed_fraud_cases,
SUM(CASE WHEN outcome = 'Confirmed Fraud' THEN fraud_amount ELSE 0 END) AS total_fraud_amount,
SUM(CASE WHEN outcome = 'Confirmed Fraud' THEN recovered_amount ELSE 0 END) AS total_recovered_amount
FROM investigations
GROUP BY assigned_team)
SELECT *,
ROUND(total_recovered_amount /NULLIF(total_fraud_amount, 0) * 100, 2) AS recovery_rate,
total_fraud_amount - total_recovered_amount AS net_fraud_loss
FROM team_recovery
ORDER BY recovery_rate DESC;

/*Exercise 6 — Cumulative Fraud Loss
Business requirement: Management wants to track how unrecovered fraud losses accumulate throughout the year.*/
WITH monthly_loss AS (SELECT DATE_FORMAT(t.transaction_date, '%Y-%m') AS fraud_month,
SUM(i.fraud_amount) AS total_fraud_amount,
SUM(i.recovered_amount) AS total_recovered_amount,
SUM(i.fraud_amount) - SUM(i.recovered_amount) AS net_fraud_loss
FROM transactions t
JOIN fraud_alerts f ON t.transaction_id = f.transaction_id
JOIN investigations i ON f.alert_id = i.alert_id
WHERE i.outcome = 'Confirmed Fraud'
GROUP BY fraud_month
)
SELECT *,
SUM(net_fraud_loss) OVER (ORDER BY fraud_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_fraud_loss
FROM monthly_loss;
CREATE OR REPLACE VIEW vw_cumulative_fraud_loss AS 
WITH monthly_loss AS (SELECT DATE_FORMAT(t.transaction_date, '%Y-%m') AS fraud_month,
SUM(i.fraud_amount) AS total_fraud_amount,
SUM(i.recovered_amount) AS total_recovered_amount,
SUM(i.fraud_amount) - SUM(i.recovered_amount) AS net_fraud_loss
FROM transactions t
JOIN fraud_alerts f ON t.transaction_id = f.transaction_id
JOIN investigations i ON f.alert_id = i.alert_id
WHERE i.outcome = 'Confirmed Fraud'
GROUP BY fraud_month
)
SELECT *,
SUM(net_fraud_loss) OVER (ORDER BY fraud_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_fraud_loss
FROM monthly_loss;
