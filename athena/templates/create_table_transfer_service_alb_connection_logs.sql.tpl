CREATE EXTERNAL TABLE IF NOT EXISTS transfer_service_alb_connection_logs (
    time string,
    client_ip string,
    client_port int,
    listener_port int,
    tls_protocol string,
    tls_cipher string,
    tls_handshake_latency double,
    leaf_client_cert_subject string,
    leaf_client_cert_validity string,
    leaf_client_cert_serial_number string,
    tls_verify_status string,
    conn_trace_id string,
    tls_keyexchange string,
    elb string,
    ip_address string
)
PARTITIONED BY (timestamp STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
'serialization.format' = '1',
'input.regex' =
'([^ ]*) ([^ ]*) ([0-9]*) ([0-9]*) ([A-Za-z0-9.-]*) ([^ ]*) ([-.0-9]*) \"([^\"]*)\" ([^ ]*) ([^ ]*) ([^ ]*) ([^ ]+) ([^ ]+) ([^ ]+) ([^ ]+)(?: .*)?'
)
LOCATION
  's3://tdr-alb-logs-${environment}/tdr-transfer-service-${environment}/connection_logs/AWSLogs/${account_id}/elasticloadbalancing/eu-west-2'
TBLPROPERTIES (
'projection.enabled'='true',
'projection.timestamp.format'='yyyy/MM/dd',
'projection.timestamp.interval'='1',
'projection.timestamp.interval.unit'='DAYS',
'projection.timestamp.range'='2021/01/01,NOW',
'projection.timestamp.type'='date',
'storage.location.template'='s3://tdr-alb-logs-${environment}/tdr-transfer-service-${environment}/connection_logs/AWSLogs/${account_id}/elasticloadbalancing/eu-west-2/$${timestamp}')
