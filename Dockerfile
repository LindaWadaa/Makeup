FROM eclipse-temurin:17-jdk-alpine AS build
WORKDIR /app
RUN apk add --no-cache maven
COPY pom.xml ./
RUN mvn -B -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests clean package

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S makeup && adduser -S makeup -G makeup
COPY --from=build /app/target/makeup-0.0.1-SNAPSHOT.jar /app/app.jar
RUN chown -R makeup:makeup /app
USER makeup
EXPOSE 8081
HEALTHCHECK --interval=30s --timeout=3s --start-period=240s --retries=3 CMD wget -q -O /dev/null http://localhost:${SERVER_PORT:-8081}/health || exit 1
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
