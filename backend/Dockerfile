FROM dart:stable

WORKDIR /app

COPY pubspec.* ./
RUN dart pub get

COPY bin ./bin
COPY lib ./lib

EXPOSE 8080

CMD ["dart", "run", "bin/server.dart"]
