# Boost REST API
A small C++20 REST server built on Boost.Beast and Boost.Asio. It serves a browser page for comparing two texts and a word-level diff API (`POST /compare`, longest common subsequence), and demonstrates handling HTTP requests and responses in modern C++.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Building the Project](#building-the-project)
    - [Using CMake](#using-cmake)
    - [Using Docker](#using-docker)
3. [API Endpoints](#api-endpoints)
4. [Testing the API's](#testing-the-apis)
    - [Quick - Testing the API's](#quick---testing-the-apis)
5. [Docker Commands](#docker-commands)
6. [Boost Library](#boost-library)
    - [Linking Directory](#linking-directory)
7. [Using the Docker Image](#using-the-docker-image)
    - [Create a Custom Local Docker Image](#create-a-custom-local-docker-image)
    - [Export the Image](#export-the-image)
    - [Transfer or Copy the Exported Image](#transfer-or-copy-the-exported-image)
    - [Consume a Custom Local Docker Image](#consume-a-custom-local-docker-image)
8. [Benchmarking](#benchmarking)

## Prerequisites
- C++20 compatible compiler (GCC 10+, Clang 10+, Apple Clang 12+)
- CMake `3.28` or higher
- curl (to download Boost)
- Docker (optional, for containerized deployment)

## Building the Project
### Using CMake
Run the [build.sh](./build.sh) script. On the first run it downloads and builds Boost into `boost/`; it then builds a Debug binary and starts the server on port 8080. [clean.sh](./clean.sh) removes the build output.

### Using Docker
1. Build the Docker image:
    - With Cache:
        ```sh
        docker build -t rest_api .
        ```
    - Without Cache:
        ```sh
        docker build --no-cache -t rest_api .
        ```
2. Run the Docker container:
    - Attached:
        ```sh
        docker run -p 8080:8080 rest_api
        ```
    - Detached:
        ```sh
        docker run -p 8080:8080 -d rest_api
        ```
3. [Dockerfile.Debug](./Dockerfile.Debug) builds the same server as a single-stage image that keeps the compiler toolchain installed, which is handy for poking around inside the container:
    ```sh
    docker build -f Dockerfile.Debug -t rest_api:debug .
    ```

## API Endpoints
| Method | Path | Response |
|---|---|---|
| GET | `/` | Text compare page (`ui/compare/index.html`) |
| GET | `/<file>` | Static file from `ui/` (html, css, js, json, images, ...); paths containing `..` are rejected with 400 |
| GET | `/api/hello` | `{"message": "Welcome to the REST API", "status": "success"}` |
| GET | `/status` | `API is running smoothly` (text/plain) |
| POST | `/compare` | Word-level diff of `{"str1": "...", "str2": "..."}` as `{"result": [{"operation": "EQUAL" \| "DELETE" \| "INSERT", "str": "word"}, ...]}`. Missing fields give 400; inputs needing more than 10 million LCS cells (about 3,000 x 3,000 words) give 413. |

## Testing the API's
Once the server is running, open http://localhost:8080 for the compare page, or send a request:
```bash
curl http://localhost:8080/api/hello
```

Expected response:
```json
{
    "message": "Welcome to the REST API",
    "status": "success"
}
```

### Quick - Testing the API's
```bash
docker build -t rest_api . && docker run --rm -d --name rest_api -p 8080:8080 rest_api
curl http://localhost:8080/api/hello
curl http://localhost:8080/status
curl -X POST -H 'Content-Type: application/json' -d '{"str1": "the quick fox", "str2": "the slow fox"}' http://localhost:8080/compare
docker stop rest_api
```

## Docker commands
* Running a container from an image in attached mode:
    ```sh
    docker run -p 8080:8080 <image_name>
    ```
* Running a container from an image in detached mode:
    ```sh
    docker run -p 8080:8080 -d <image_name>
    ```
* Attaching a terminal to a detached container:
    ```sh
    docker attach <container_id_or_name>
    ```
    To exit the attached session, press `Ctrl + P`, followed by `Ctrl + Q`.
    Avoid pressing `Ctrl + C`, as it will inadvertently stop the container itself.
* Executing a command in a container without attaching:
    ```sh
    docker exec -it <container_id_or_name> /bin/sh
    ```
* Listing all containers:
    ```sh
    docker ps -a
    ```
* Starting a container:
    ```sh
    docker start <container_id_or_name>
    ```
* Stopping a container:
    ```sh
    docker stop <container_id_or_name>
    ```
* Deleting a container:
    ```sh
    docker rm <container_id_or_name>
    ```
* Stopping and deleting all containers:
    ```sh
    docker stop $(docker ps -q)
    docker rm $(docker ps -aq)
    ```

## Boost Library
Boost [1.93.0](https://github.com/boostorg/boost/releases/tag/boost-1.93.0) is downloaded from the official [Boost GitHub releases](https://github.com/boostorg/boost/releases) (`boost-1.93.0-b2-nodocs.tar.gz`); the Docker build verifies its SHA-256. Only Boost.JSON is compiled; Asio, Beast and System are header-only.

### Linking Directory
- Compiler include paths: `<boost path>/boost-1.93.0`.
- Linker library paths: `<boost path>/boost-1.93.0/stage/lib`.

## Using the docker image
### Create a custom local docker image
To build or identify the Docker image, use the following command:
```bash
docker build -t rest_api:latest .
```
### Export the Image
To export the image, use the following command:
```bash
docker save -o rest_api.tar rest_api:latest
```

### Transfer or Copy the Exported image
After creating the tar file (rest_api.tar), you can transfer it to another machine via USB drive or network transfer (like scp, rsync)

### Consume a custom local docker image
To import the Docker image on another machine, use the following command:
```bash
docker load -i rest_api.tar
```
To verify that the image is loaded, use the following command:
```bash
docker images
```

## Benchmarking
To benchmark the application, you can use ApacheBench with the following command:
```bash
ab -n 300 -c 30 http://127.0.0.1:8080/
```
