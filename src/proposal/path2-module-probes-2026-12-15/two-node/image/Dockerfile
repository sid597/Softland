# The image of the night's two-node Rama cluster (N3, 16 December 2026):
# Java 21 and Python 3, nothing of Rama. The release is mounted, not copied.
FROM eclipse-temurin:21-jdk-noble
RUN apt-get update && apt-get install -y --no-install-recommends python3 procps iproute2 && rm -rf /var/lib/apt/lists/*
