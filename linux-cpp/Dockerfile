FROM ubuntu:22.04

# Linux x86_64/arm64 native C/C++ build environment for the Hopper `hvy` build
# system (Connect3 plugins, desktop unit tests, host-side protobuf build).
#
# protobuf is intentionally NOT installed from apt: every `protoc` invocation in
# the Hopper workspace runs the statically-built protobuf produced from source by
# the `build-protobuf` task, so the system package would only add weight.
#
# --no-install-recommends keeps the image lean; ca-certificates is required for
# CMake FetchContent / git clones over HTTPS (gtest, rapidcheck, allure-cpp, ...).
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        git \
        python3 \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
