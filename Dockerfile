FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
        build-essential \
        wget \
        git \
        gcc \
        make && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /home

RUN git clone https://github.com/pjreddie/darknet && \
    cd darknet && \
    make && \
    wget https://data.pjreddie.com/files/yolov3.weights

RUN echo '#!/bin/bash' > /usr/local/bin/run_yolo.sh && \
    echo 'IMAGE_URL="$1"' >> /usr/local/bin/run_yolo.sh && \
    echo 'INPUT_FILE="input.jpg"' >> /usr/local/bin/run_yolo.sh && \
    echo 'wget -O $INPUT_FILE "$IMAGE_URL" -q' >> /usr/local/bin/run_yolo.sh && \
    echo 'cd /home/darknet' >> /usr/local/bin/run_yolo.sh && \
    echo './darknet detector test cfg/coco.data cfg/yolov3.cfg yolov3.weights /home/$INPUT_FILE -dont_show < /dev/null' >> /usr/local/bin/run_yolo.sh && \
    chmod +x /usr/local/bin/run_yolo.sh

ENTRYPOINT ["/usr/local/bin/run_yolo.sh"]
