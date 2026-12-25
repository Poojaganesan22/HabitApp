# Stage 1: Build the application with Maven
FROM maven:3.9-eclipse-temurin-21 AS build

# Set the working directory inside the container
WORKDIR /app

# Copy the Maven project files (pom.xml and src directory)
COPY pom.xml .
COPY src ./src

# Build the application, including unit tests. Remove -DskipTests to run tests.
RUN mvn -B clean package

# Stage 2: Minimal production runtime image (JRE 21 + non-root user)
FROM eclipse-temurin:21-jre-jammy

# Set the working directory for the runtime image
WORKDIR /app

# Create non-root user and group
RUN groupadd --system appgroup && useradd --system --gid appgroup appuser

# Copy the built JAR file with non-root ownership (no credentials baked in)
COPY --from=build --chown=appuser:appgroup /app/target/*.jar app.jar

# Run as non-root user
USER appuser

EXPOSE 8080
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
