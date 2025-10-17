# Stage 1: Build Boost
FROM alpine:3.20 as boost-builder

ARG APP_DIR=/app
RUN apk add --no-cache g++ make cmake wget linux-headers

WORKDIR ${APP_DIR}
RUN wget -c --progress=bar:force https://archives.boost.io/release/1.86.0/source/boost_1_86_0.tar.gz \
    && mkdir -p boost \
    && tar -xzf boost_1_86_0.tar.gz -C boost \
    && rm boost_1_86_0.tar.gz
WORKDIR ${APP_DIR}/boost/boost_1_86_0
RUN ./bootstrap.sh && \
    ./b2 link=static --with-system --with-json install --prefix=/usr/local && \
    rm -rvf bin.v2 boost libs tools
# RUN ./b2 link=static --with-system --with-json
# RUN ./b2 link=shared --with-system --with-json install --prefix=/usr/local

# Stage 2: Build Application
FROM alpine:3.20 as app-builder

ARG APP_DIR=/app
RUN apk add --no-cache g++ make cmake linux-headers
COPY --from=boost-builder /usr/local /usr/local
WORKDIR ${APP_DIR}
COPY CMakeLists.txt .
COPY include/ include/
COPY src/ src/
COPY ui/ ui/

WORKDIR ${APP_DIR}/cmake_cache
# RUN cmake -DBOOST_ROOT=../boost/boost_1_86_0/stage -DCMAKE_BUILD_TYPE=Release ..
RUN cmake -DCMAKE_BUILD_TYPE=Release ..
RUN cmake --build . --verbose
RUN strip ${APP_DIR}/rest_api

# Stage 3: Runtime
FROM alpine:3.20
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
