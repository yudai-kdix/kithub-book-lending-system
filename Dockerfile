# syntax=docker/dockerfile:1.7
############################################
# Build Stage
############################################
FROM eclipse-temurin:21-jdk AS build
WORKDIR /workspace

# 依存関係キャッシュ用 (まずビルド定義だけ)
COPY build.gradle settings.gradle gradle.properties* ./
COPY gradlew ./gradlew
COPY gradle ./gradle

RUN chmod +x gradlew || true
RUN ./gradlew --no-daemon dependencies || true

# アプリソース
COPY src ./src

# JAR ビルド
RUN ./gradlew --no-daemon clean bootJar

############################################
# Runtime Stage
############################################
FROM eclipse-temurin:21-jre-alpine AS runtime
ENV TZ=Asia/Tokyo \
    APP_HOME=/app \
    JAVA_OPTS="-XX:MaxRAMPercentage=75.0"
WORKDIR ${APP_HOME}

COPY --from=build /workspace/build/libs/*.jar app.jar

EXPOSE 8080
# Actuator 有効時のみ活用。未使用ならコメントアウト可。
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 CMD wget -qO- http://localhost:8080/actuator/health | grep '"status":"UP"' || exit 1 || true

ENTRYPOINT ["sh", "-c", "java ${JAVA_OPTS} -jar app.jar"]

# メモ:
# - マルチステージで最終イメージを軽量化。
# - 追加で layer 最適化したい場合は Spring Boot 3.0+ の layertools 利用も検討。

