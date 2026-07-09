FROM maven:3.9.9-eclipse-temurin-17 AS builder

WORKDIR /workspace

COPY pom.xml .
COPY model/pom.xml model/pom.xml
COPY blog/pom.xml blog/pom.xml

RUN mvn -pl blog -am -DskipTests dependency:go-offline

COPY model model
COPY blog blog

RUN mvn -pl blog -am -DskipTests package

FROM eclipse-temurin:17-jre

WORKDIR /app

ENV SPRING_PROFILES_ACTIVE=pro
ENV PORT=9003
ENV DB_INFO=localhost:3306/thrivex
ENV DB_USERNAME=root
ENV DB_PASSWORD=123456
ENV FILE_DIR=/app/upload/
ENV TZ=Asia/Shanghai

RUN mkdir -p /app/upload

COPY --from=builder /workspace/blog/target/blog-4.0.jar /app/app.jar

EXPOSE 9003

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
