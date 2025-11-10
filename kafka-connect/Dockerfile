FROM confluentinc/cp-kafka-connect:7.7.1

# Скопируйте JMX агент заранее в эту папку (см. README):
#   kafka-connect/jmx_prometheus_javaagent-0.16.1.jar
COPY jmx_prometheus_javaagent-0.16.1.jar /opt/
COPY kafka-connect.yml /opt/

# Включаем Prometheus JMX Exporter на порту 5556
ENV KAFKA_OPTS="-javaagent:/opt/jmx_prometheus_javaagent-0.16.1.jar=5556:/opt/kafka-connect.yml"
