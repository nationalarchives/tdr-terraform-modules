CREATE OR REPLACE VIEW "frontend_alb_tls_mix_last_14_days" AS 
SELECT
  tls_protocol
, tls_keyexchange
, tls_cipher
, COUNT(*) connection_count
FROM
  "tdr_security_logs_intg"."frontend_alb_connection_logs"
WHERE ((tls_verify_status = 'Success') AND (timestamp BETWEEN date_format((current_date - INTERVAL  '13' DAY), '%Y/%m/%d') AND date_format(current_date, '%Y/%m/%d')))
GROUP BY tls_protocol, tls_keyexchange, tls_cipher
ORDER BY connection_count DESC
