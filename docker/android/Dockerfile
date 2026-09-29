# Android build image. Google's Android build tools (aapt2…) only ship for
# x86_64 Linux, so this image is always linux/amd64 (OrbStack runs it through
# Rosetta on Apple Silicon). It is only used by `make build-android`.
FROM lia-tools:local-amd64

ARG ANDROID_CMDLINE_TOOLS=15859902
ENV ANDROID_HOME=/opt/android-sdk \
    JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
ENV PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

RUN apt-get update \
 && apt-get install -y --no-install-recommends openjdk-21-jdk-headless \
 && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p "$ANDROID_HOME/cmdline-tools"; \
    curl -fsSL -o /tmp/tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS}_latest.zip"; \
    unzip -q /tmp/tools.zip -d "$ANDROID_HOME/cmdline-tools"; \
    mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"; \
    rm /tmp/tools.zip; \
    yes | sdkmanager --licenses >/dev/null; \
    sdkmanager "platform-tools"; \
    flutter config --enable-android; \
    yes | flutter doctor --android-licenses >/dev/null || true
