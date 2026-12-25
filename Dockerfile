FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src src
COPY sql sql
RUN mvn -B -DskipTests package

FROM tomcat:11-jdk21-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/ROOT.war /usr/local/tomcat/webapps/ROOT.war
ENV CATALINA_OPTS="-Xms64m -Xmx300m -Duser.timezone=UTC -Dfile.encoding=UTF-8"
EXPOSE 8080
CMD ["catalina.sh","run"]
