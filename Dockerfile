FROM ubuntu:latest AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    && rm -rf /var/lib/apt/lists/*


# Update and install Python 3 and pip
RUN apt-get update && apt-get install -y \
    python3 \
    python3-full \
    python3-pip \
    python3-venv \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Optional: Set python3 as default 'python'
RUN ln -s /usr/bin/python3 /usr/bin/python    

# Stage 2: Runtime (keeps the image small)
FROM builder
RUN mkdir -p /app
RUN cd /app
WORKDIR /app
COPY CMakeLists.txt ./
COPY ./build/* ./
COPY ./src/*.cpp ./src/
COPY ./include/*.hpp ./include/
COPY ./plot_dists.py .
COPY ./requirements.txt .

RUN cmake build .
RUN make
EXPOSE 8090

ENTRYPOINT [ "/bin/bash" ]