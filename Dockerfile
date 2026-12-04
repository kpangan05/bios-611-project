FROM rocker/rstudio

RUN R -e "install.packages(c('caret', 'cfbfastR', 'glmnet', 'mgcv', 'pROC', 'randomForest', 'ranger', 'tidyverse', 'xgboost'))"

RUN apt update -y && apt install -y xz-utils
RUN quarto install tinytex