# Stage 1: Build the application with Maven
FROM maven:3.9-eclipse-temurin-21 AS build

# Set the working directory inside the container
WORKDIR /app

# Copy the Maven project files (pom.xml and src directory)
COPY pom.xml .
COPY src ./src

# Build the application, including unit tests. Remove -DskipTests to run tests.
RUN mvn -B clean install

# Stage 2: Create a lightweight runtime image
FROM eclipse-temurin:21-jre-jammy

# Set the working directory for the runtime image
WORKDIR /app

# Copy the built JAR file from the build stage to the runtime image
COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
