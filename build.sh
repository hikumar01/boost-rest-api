#!/bin/bash
set -o verbose # echo on

killall rest_api
rm rest_api
mkdir boost cmake_cache

if [ ! -d boost/boost-1.93.0 ]; then
    if [ ! -f boost-1.93.0-b2-nodocs.tar.gz ]; then
        wget -c --progress=bar:force https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-b2-nodocs.tar.gz
    fi

    tar -xzf boost-1.93.0-b2-nodocs.tar.gz -C boost
    cd boost/boost-1.93.0
    ./bootstrap.sh
    ./b2 link=static --with-json
    cd ../..
fi

cd cmake_cache
cmake -DBOOST_ROOT=../boost/boost-1.93.0/stage -DCMAKE_BUILD_TYPE=Debug ..
cmake --build . --verbose
# rm -rf cmake_cache/*; cd cmake_cache && cmake -DBOOST_ROOT=../boost/boost_1_86_0/stage -G Xcode .. && cd ..

cd ..
./rest_api

set +o verbose # echo off
