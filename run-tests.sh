#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
LIBS="$ROOT/libs"
OUT="$ROOT/out"
JUNIT_JAR="$LIBS/junit-platform-console-standalone-1.9.4.jar"
JACOCO_AGENT="$LIBS/org.jacoco.agent-0.8.10-runtime.jar"
JACOCO_CLI="$LIBS/org.jacoco.cli-0.8.10-nodeps.jar"

mkdir -p "$LIBS" "$OUT"

echo "Downloading test jars if missing..."
if [ ! -f "$JUNIT_JAR" ]; then
  curl -sSL -o "$JUNIT_JAR" \
    https://repo1.maven.org/maven2/org/junit/platform/junit-platform-console-standalone/1.9.4/junit-platform-console-standalone-1.9.4.jar
fi
if [ ! -f "$JACOCO_AGENT" ]; then
  curl -sSL -o "$JACOCO_AGENT" \
    https://repo1.maven.org/maven2/org/jacoco/org.jacoco.agent/0.8.10/org.jacoco.agent-0.8.10-runtime.jar
fi
if [ ! -f "$JACOCO_CLI" ]; then
  curl -sSL -o "$JACOCO_CLI" \
    https://repo1.maven.org/maven2/org/jacoco/org.jacoco.cli/0.8.10/org.jacoco.cli-0.8.10-nodeps.jar
fi

echo "Compiling sources..."
rm -rf "$OUT/classes"
mkdir -p "$OUT/classes"
javac -cp "$JUNIT_JAR" -d "$OUT/classes" $(find src/main/java src/test/java -name "*.java")

echo "Running tests with JaCoCo agent..."
rm -f jacoco.exec
java -javaagent:"$JACOCO_AGENT"=destfile=jacoco.exec -jar "$JUNIT_JAR" --class-path "$OUT/classes" --scan-class-path

echo "Generating coverage report (XML)..."
java -jar "$JACOCO_CLI" report jacoco.exec --classfiles "$OUT/classes" --sourcefiles src/main/java --xml jacoco.xml

LINE_COUNTER="$(grep -o 'type="LINE" missed="[0-9]*" covered="[0-9]*"' jacoco.xml || true)"
if [ -z "$LINE_COUNTER" ]; then
  echo "Could not determine LINE counter from jacoco.xml"
  exit 1
fi

MISSED=$(echo "$LINE_COUNTER" | sed -n 's/.*missed="\([0-9]*\)".*/\1/p')
COVERED=$(echo "$LINE_COUNTER" | sed -n 's/.*covered="\([0-9]*\)".*/\1/p')
TOTAL=$((MISSED + COVERED))
PCT=0
if [ "$TOTAL" -gt 0 ]; then
  PCT=$(( COVERED * 100 / TOTAL ))
fi

echo "Line coverage: $PCT% ($COVERED/$TOTAL)"
if [ "$PCT" -lt 90 ]; then
  echo "Coverage below 90%"
  exit 2
fi

echo "Coverage is >= 90%"
