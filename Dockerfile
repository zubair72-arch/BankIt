# Stage 1: Build the application
FROM maven:3.9.16-eclipse-temurin-26 AS build
WORKDIR /app

# Copy only the pom.xml first to cache the dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy the source code and build the JAR, skipping tests for faster builds
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Create the lightweight runtime container
FROM eclipse-temurin:26-jre-alpine
WORKDIR /app

# Copy the JAR from the build stage
COPY --from=build /app/target/*.jar bankit-app.jar

# Expose the port your Spring Boot app runs on
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "bankit-app.jar"]