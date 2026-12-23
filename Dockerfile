FROM eclipse-temurin:17-jdk

WORKDIR /app

ADD https://repo.maven.apache.org/maven2/org/scala-sbt/sbt-launch/1.9.7/sbt-launch-1.9.7.jar /opt/sbt-launch.jar

COPY . .

RUN java -Dfile.encoding=UTF-8 -jar /opt/sbt-launch.jar compile

ENTRYPOINT ["java", "-Dfile.encoding=UTF-8", "-Dsbt.log.noformat=true", "-jar", "/opt/sbt-launch.jar"]

CMD ["run"]