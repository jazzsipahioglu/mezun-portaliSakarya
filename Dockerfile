
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

COPY pom.xml .
COPY src src
COPY sql sql

RUN mvn -B -DskipTests package

FROM tomcat:11-jdk21-temurin

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=build /app/target/ROOT.war /usr/local/tomcat/webapps/ROOT.war

RUN sed -i 's/<Server port="8005"/<Server port="-1"/; s/<Connector port="8080"/<Connector port="10000"/' /usr/local/tomcat/conf/server.xml

ENV CATALINA_OPTS="-Xms64m -Xmx300m -Duser.timezone=UTC -Dfile.encoding=UTF-8"

EXPOSE 10000

CMD ["catalina.sh", "run"]
