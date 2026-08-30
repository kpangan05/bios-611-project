FROM rocker/rstudio

RUN apt update && apt install -y unminimize \ && rm -rf /var/lib/apt/lists/*

RUN yes | unminimize
