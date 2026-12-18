ARG ALPINE_VERSION=3.25

# Stage 1: Build Boost (Boost.System is header-only; only Boost.JSON needs compiling)
FROM alpine:${ALPINE_VERSION} AS boost-builder

ARG APP_DIR=/app
ARG BOOST_VERSION=1.93.0
ARG BOOST_SHA256=cf649f7bb8113fcafbe5741727e70b39101c231247d20155a180de6c8f4ddb1d
RUN apk add --no-cache g++ make linux-headers

WORKDIR ${APP_DIR}
ADD --checksum=sha256:${BOOST_SHA256} \
    https://github.com/boostorg/boost/releases/download/boost-${BOOST_VERSION}/boost-${BOOST_VERSION}-b2-nodocs.tar.gz boost.tar.gz
RUN tar -xzf boost.tar.gz && rm boost.tar.gz
WORKDIR ${APP_DIR}/boost-${BOOST_VERSION}
RUN ./bootstrap.sh && \
    ./b2 link=static --with-json install --prefix=/usr/local

# Stage 2: Build Application
FROM alpine:${ALPINE_VERSION} AS app-builder

ARG APP_DIR=/app
RUN apk add --no-cache g++ make cmake linux-headers
COPY --from=boost-builder /usr/local /usr/local
WORKDIR ${APP_DIR}
COPY CMakeLists.txt .
COPY include/ include/
COPY src/ src/
COPY ui/ ui/

WORKDIR ${APP_DIR}/cmake_cache
RUN cmake -DCMAKE_BUILD_TYPE=Release ..
RUN cmake --build . --verbose
RUN strip ${APP_DIR}/rest_api

# Stage 3: Runtime
FROM alpine:${ALPINE_VERSION}
ARG APP_DIR=/app
RUN apk add --no-cache libstdc++ && \
    apk cache clean
COPY --from=app-builder /usr/local/lib /usr/local/lib
COPY --from=app-builder ${APP_DIR}/rest_api ${APP_DIR}/rest_api
COPY --from=app-builder ${APP_DIR}/ui ${APP_DIR}/ui
WORKDIR ${APP_DIR}

# Running the server
# The port should be the same as the one in the code
EXPOSE 8080
CMD ["./rest_api"]
