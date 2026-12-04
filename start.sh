
docker build . -t b611

docker run -v $(pwd):/home/rstudio/work -p 8787:8787 -it b611