FROM debian:bookworm-slim AS cppcheck-build

ARG CPPCHECK_VERSION=2.22.0
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
        make \
        g++ \
        python3 \
    && git clone --depth 1 --branch ${CPPCHECK_VERSION} \
        https://github.com/cppcheck-opensource/cppcheck.git /tmp/cppcheck \
    && cd /tmp/cppcheck \
    && make -j"$(nproc)" install \
        MATCHCOMPILER=yes \
        FILESDIR=/etc/cppcheck \
        CXXFLAGS="-O2 -DNDEBUG -Wall -Wno-sign-compare -Wno-unused-function" \
    && rm -rf /var/lib/apt/lists/*

FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    \
    gcc-arm-none-eabi \
    binutils-arm-none-eabi \
    libnewlib-arm-none-eabi \
    \
    make \
    \
    python3 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=cppcheck-build /usr/bin/cppcheck /usr/bin/cppcheck
COPY --from=cppcheck-build /etc/cppcheck /etc/cppcheck

WORKDIR /build
CMD ["/bin/bash"]