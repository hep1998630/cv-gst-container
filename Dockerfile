# Use an official Python runtime as a parent image
FROM python:3.9-slim-bullseye

# Set environment variables to avoid interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# 1. Install System Dependencies (GStreamer + Build Tools)
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    unzip \
    pkg-config \
    # **REQUIRED FOR CV2.IMSHOW (HighGUI)**
    libgtk2.0-dev \
    libcanberra-gtk3-module \
    # GStreamer core and plugins
    libgstreamer1.0-0 \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-ugly \
    gstreamer1.0-libav \
    gstreamer1.0-tools \
    libgstreamer1.0-dev \
    libgstreamer-plugins-base1.0-dev \
    # Media codecs
    libavcodec-dev \
    libavformat-dev \
    libswscale-dev \
    # NumPy is required for building OpenCV bindings
    && pip install numpy \
    && rm -rf /var/lib/apt/lists/*

# 2. Define OpenCV Version
ENV OPENCV_VERSION=4.8.0

# 3. Download and Build OpenCV from Source
WORKDIR /tmp
RUN wget -O opencv.zip https://github.com/opencv/opencv/archive/${OPENCV_VERSION}.zip && \
    unzip opencv.zip && \
    mkdir -p build && cd build && \
    cmake -D CMAKE_BUILD_TYPE=RELEASE \
          -D CMAKE_INSTALL_PREFIX=/usr/local \
          -D INSTALL_PYTHON_EXAMPLES=OFF \
          -D INSTALL_C_EXAMPLES=OFF \
          -D OPENCV_ENABLE_NONFREE=ON \
          # ENABLE GSTREAMER
          -D WITH_GSTREAMER=ON \
          -D WITH_GTK=ON \
          -D BUILD_opencv_python3=ON \
          # Force python paths to ensure it binds to the correct python version
          -D PYTHON3_EXECUTABLE=$(which python3) \
          -D PYTHON3_INCLUDE_DIR=$(python3 -c "from distutils.sysconfig import get_python_inc; print(get_python_inc())") \
          -D PYTHON3_PACKAGES_PATH=$(python3 -c "from distutils.sysconfig import get_python_lib; print(get_python_lib())") \
          ../opencv-${OPENCV_VERSION} && \
    make -j$(nproc) && \
    make install && \
    ldconfig && \
    # Cleanup to keep image small
    cd /tmp && rm -rf opencv.zip opencv-${OPENCV_VERSION} build 

    
COPY . . 

    
RUN pip install -r requirements.txt 

WORKDIR /app
# ENTRYPOINT ["/bin/bash"]