# syntax=docker/dockerfile:1

FROM eclipse-temurin:25-jdk-noble AS dependencies

WORKDIR /workspace

COPY --chmod=0755 gradlew gradlew
COPY gradle/ gradle/

RUN --mount=type=bind,source=build.gradle.kts,target=build.gradle.kts \
    --mount=type=bind,source=settings.gradle.kts,target=settings.gradle.kts \
    --mount=type=cache,target=/root/.gradle \
    ./gradlew dependencies --no-daemon

FROM dependencies AS builder

WORKDIR /workspace

COPY src/ src/

RUN --mount=type=bind,source=build.gradle.kts,target=build.gradle.kts \
    --mount=type=bind,source=settings.gradle.kts,target=settings.gradle.kts \
    --mount=type=cache,target=/root/.gradle \
    ./gradlew bootJar --no-daemon && \
    mv build/libs/*.jar build/libs/app.jar

FROM builder AS extract

WORKDIR /workspace

RUN java -Djarmode=tools -jar build/libs/app.jar extract --layers --launcher --destination build/extracted

FROM gcr.io/distroless/java25-debian13:nonroot AS final

COPY --from=extract --chown=nonroot:nonroot /workspace/build/extracted/dependencies/ ./
COPY --from=extract --chown=nonroot:nonroot /workspace/build/extracted/spring-boot-loader/ ./
COPY --from=extract --chown=nonroot:nonroot /workspace/build/extracted/snapshot-dependencies/ ./
COPY --from=extract --chown=nonroot:nonroot /workspace/build/extracted/application/ ./

EXPOSE 8080

ENTRYPOINT ["java", "org.springframework.boot.loader.launch.JarLauncher"]
