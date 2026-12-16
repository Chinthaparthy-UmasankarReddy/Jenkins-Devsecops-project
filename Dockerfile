FROM eclipse-temurin:21-jre-alpine AS runtime

# Create a non-root user and group
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy the built JAR and set ownership to the non-root user
COPY --chown=appuser:appgroup target/uma-devsecops-demo-1.0.0-SNAPSHOT.jar app.jar

EXPOSE 8080

USER appuser

ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]





# FROM eclipse-temurin:21  
# WORKDIR /app  
# COPY target/uma-devsecops-demo-1.0.0-SNAPSHOT.jar app.jar  
# EXPOSE 8080  
# ENTRYPOINT ["java", "-jar", "app.jar"]  