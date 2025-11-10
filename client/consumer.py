from kafka import KafkaConsumer
import json, os

BROKER = os.environ.get(
    'BROKER',
    'kafka-0:9092'
)
TOPICS = ['customers.public.users', 'customers.public.orders']


def main():
    cons = KafkaConsumer(
        *TOPICS, bootstrap_servers=[BROKER],
        auto_offset_reset='earliest',
        enable_auto_commit=False,
        consumer_timeout_ms=7000
    )
    for m in cons:
        try:
            print(
                m.topic,
                json.loads(m.value.decode('utf-8'))
            )
        except Exception:
            print(
                m.topic,
                m.value
            )


if __name__ == '__main__':
    main()
