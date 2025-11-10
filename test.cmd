@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Task-5 quick runner

docker compose down


docker compose up -d --build


echo [*] Wait for Kafka Connect http://localhost:8083 ...
for /l %%i in (1,1,60) do (
  curl -s http://localhost:8083 >nul 2>nul && goto :rest_ok
  timeout /t 2 /nobreak >nul
)
echo [ERROR] Kafka Connect REST not response
exit /b 1
:rest_ok


echo [*] Wait for io.debezium.connector.postgresql.PostgresConnector ...
for /l %%i in (1,1,60) do (
  curl -s http://localhost:8083/connector-plugins | findstr /i "io.debezium.connector.postgresql.PostgresConnector" >nul 2>nul && goto :plugin_ok
  timeout /t 2 /nobreak >nul
)
echo [ERROR] Plugin Debezium Postgres nof found Kafka Connect
exit /b 1
:plugin_ok


echo [*] Registering connector from connectors\debezium-postgres.json
curl -sS -X POST -H "Content-Type: application/json" --data-binary "@connectors\debezium-postgres.json" http://localhost:8083/connectors


echo [*] Wait for RUNNING status of connector ...
for /l %%i in (1,1,60) do (
  curl -s http://localhost:8083/connectors/pg-debezium/status | findstr /c:"\"tasks\":[{\"id\":0,\"state\":\"RUNNING\"" >nul 2>nul && goto :running_ok
  timeout /t 2 /nobreak >nul
)
echo [WARN] Not RUNNING. Status:
curl -s http://localhost:8083/connectors/pg-debezium/status
goto :after_status

:running_ok
echo [OK] Connector is RUNNING:
curl -s http://localhost:8083/connectors/pg-debezium/status

:after_status


echo [*] Topics in cluster:
docker exec -it kafka-0 bash -lc "kafka-topics --bootstrap-server localhost:9092 --list"


echo [*] Read from customers.public.users ...
docker exec -it kafka-0 bash -lc "kafka-console-consumer --bootstrap-server localhost:9092 --topic customers.public.users --from-beginning --timeout-ms 7000 --max-messages 10"

echo [*] Read from customers.public.orders ...
docker exec -it kafka-0 bash -lc "kafka-console-consumer --bootstrap-server localhost:9092 --topic customers.public.orders --from-beginning --timeout-ms 7000 --max-messages 10"

echo.
echo [DONE] All fine.
endlocal
