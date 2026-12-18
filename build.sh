#!/bin/bash
# Build Boost (first run only) and the server in Debug mode, then start it.
set -euo pipefail
cd "$(dirname "$0")"

BOOST_VERSION=1.93.0
BOOST_TARBALL="boost-${BOOST_VERSION}-b2-nodocs.tar.gz"
BOOST_DIR="$PWD/boost/boost-${BOOST_VERSION}"

killall rest_api 2>/dev/null || true
rm -f rest_api
mkdir -p boost

if [ ! -d "${BOOST_DIR}/stage/lib/cmake/Boost-${BOOST_VERSION}" ]; then
    if [ ! -f "${BOOST_TARBALL}" ]; then
        curl -fL --progress-bar -o "${BOOST_TARBALL}" \
            "https://github.com/boostorg/boost/releases/download/boost-${BOOST_VERSION}/${BOOST_TARBALL}"
    fi
    tar -xzf "${BOOST_TARBALL}" -C boost
    (cd "${BOOST_DIR}" && ./bootstrap.sh && ./b2 link=static --with-json)
fi

cmake -S . -B cmake_cache -DBOOST_ROOT="${BOOST_DIR}/stage" -DCMAKE_BUILD_TYPE=Debug
cmake --build cmake_cache --parallel
# Xcode project instead: cmake -S . -B cmake_cache -DBOOST_ROOT="${BOOST_DIR}/stage" -G Xcode

./rest_api
