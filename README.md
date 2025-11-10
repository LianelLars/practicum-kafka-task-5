# Практическая работа 5
PostgreSQL - база данных, включена логическая репликация, созданы таблицы users, orders
Debezium - читает изменения таблицы через публикацию dbz_publication и слот репликации debezium_slot
ApacheKafka хранит пользовательские топики customers.public.users, customers.public.orders и служебные топики connect-config-storage, connect-offset-storage, connect-status-storage
KafkaConnect выполняет коннекторы и пишет данные в Kafka, в нашем решении Debezium PostgreSQL source-коннектор
Debezium PostgreSQL подписывается на изменения в PostgreSQL и конвертирует их в сообщения Kafka
Prometheus снимает метрики с KafkaConnect, а Grafana их красиво отображает

## Состав практической работы
- `docker-compose.yaml` — Kafka , Postgres, Kafka Connect, Prometheus, Grafana
- `postgres/init.sql` — создаёт таблицы **users**, **orders**
- `connectors/debezium-postgres.json` — конфиг Debezium Postgres Connector
- `kafka-connect/Dockerfile`, `kafka-connect/kafka-connect.yml` — включает Prometheus JMX Exporter (порт 5556)
- `prometheus/prometheus.yml` — метрики Kafka Connect
- `grafana/provisioning/*` — datasource Prometheus и Grafana
- `client/consumer.py` — Python‑скрипт для чтения двух топиков
- `test.cmd` - скрипт проверки работоспособности задания. Grafana: http://localhost:3000 (admin:admin) Prometheus: http://localhost:9090/targets

1) **Поднятие стека:**
```bash
docker compose up -d --build
```

2) **Проверка сервисов:**
```bash
curl -s http://localhost:8083
curl -s http://localhost:8083/connector-plugins | jq .
```

3) **Создание коннектора** (после инициализации Postgres — `init.sql` создаст таблицы и публикацию):
```bash
curl -sS -X POST -H "Content-Type: application/json" --data-binary "@connectors/debezium-postgres.json" http://localhost:8083/connectors
curl -s http://localhost:8083/connectors/pg-debezium/status
```

4) **Чтение событий в топиках**:
```bash
docker exec -it kafka-0 bash -lc "kafka-topics --bootstrap-server localhost:9092 --list"
docker exec -it kafka-0 bash -lc "kafka-console-consumer --bootstrap-server localhost:9092 --topic customers.public.users --from-beginning --timeout-ms 7000 --max-messages 10"
docker exec -it kafka-0 bash -lc "kafka-console-consumer --bootstrap-server localhost:9092 --topic customers.public.orders --from-beginning --timeout-ms 7000 --max-messages 10"
```

5) **Метрики**:
- Prometheus: <http://localhost:9090/targets> 
- Grafana: <http://localhost:3000> (`admin`/`admin`), название панели *Kafka Connect (Practice 5)*

## Примечания
- Коннектор использует ручную публикацию `dbz_publication` (создаётся в `init.sql`)
- Топики создаются автоматически (`topic.creation.enable=true`).
- Для проверки работоспособности написан автоматизированный скрипт test.cmd. Рекомендуется воспользоваться им