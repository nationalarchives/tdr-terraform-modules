CREATE OR REPLACE VIEW "frontend_alb_pqc_key_exchange_last_14_days_by_day" AS 
SELECT
  timestamp
, COUNT(*) total_connections
, SUM((CASE WHEN (tls_keyexchange LIKE '%MLKEM%') THEN 1 ELSE 0 END)) pqc_connections
, ROUND(((CAST(SUM((CASE WHEN (tls_keyexchange LIKE '%MLKEM%') THEN 1 ELSE 0 END)) AS DOUBLE) / COUNT(*)) * 100), 1) pqc_percentage
FROM
  "tdr_security_logs_intg"."frontend_alb_connection_logs"
WHERE ((tls_verify_status = 'Success') AND ("timestamp" BETWEEN date_format((current_date - INTERVAL  '13' DAY), '%Y/%m/%d') AND date_format(current_date, '%Y/%m/%d')))
GROUP BY timestamp
ORDER BY timestamp DESC
