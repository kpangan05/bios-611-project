
.PHONY: purge

purge: | clean
	rm -rf pbp_raw.csv \
	pbp_analysis.csv
	
.PHONY: clean
clean: 
	rm -f \
	EPA_distribution.png \
	mean_EPA_by_down_play.png \
	mean_EPA_by_down_play_violin.png \
	EPA_by_field_position.png \
	EPA_by_first_down_distance.png \
	train_data.csv \
	test_data.csv \
	regression.RDS \
	interaction.RDS \
	gam.RDS \
	gam_model.png \
	randomforest.RDS \
	rf_variable_importance.png \
	x_train.csv \
	x_test.csv \
	y_train.csv \
	y_test.csv \
	xgboost.RDS \
	logistic.RDS \
	lasso.RDS \
	ridge.RDS \
	lm_predictions.csv \
	logistic_predictions.csv \
	interaction_predictions.csv \
	gam_predictions.csv \
	predictions.csv \
	xgb_predictions.csv \
	lasso_predictions.csv \
	ridge_predictions.csv \
	model_performance_comparison.png \
	model_predictive_performance.png \
	report.pdf

pbp_raw.csv: data_download.R
	Rscript data_download.R
	
pbp_analysis.csv: data_cleaning.R pbp_raw.csv
	Rscript data_cleaning.R
	
EPA_distribution.png mean_EPA_by_down_play.png mean_EPA_by_down_play_violin.png EPA_by_field_position.png EPA_by_first_down_distance.png: data_exploration.R pbp_analysis.csv
	Rscript data_exploration.R
	
test_data.csv train_data.csv: data_train_test.R pbp_analysis.csv
	Rscript data_train_test.R

regression.RDS lm_predictions.csv: train_data.csv test_data.csv
	Rscript regression.R
	
interaction.RDS interaction_predictions.csv: train_data.csv test_data.csv
	Rscript interaction.R
	
gam.RDS gam_model.png gam_predictions.csv: train_data.csv test_data.csv
	Rscript gam.R
	
randomforest.RDS rf_variable_importance.png predictions.csv: train_data.csv test_data.csv
	Rscript randomforest.R
	
x_train.csv x_test.csv y_train.csv y_test.csv: train_data.csv test_data.csv
	Rscript xgboost.R
	
xgboost.RDS xgb_predictions.csv: train_data.csv test_data.csv
	Rscript xgboost.R
	
logistic.RDS logistic_predictions.csv: train_data.csv test_data.csv
	Rscript logistic.R
	
lasso.RDS lasso_predictions.csv: x_train.csv x_test.csv y_train.csv y_test.csv
	Rscript lasso.R
	
ridge.RDS ridge_predictions.csv: x_train.csv x_test.csv y_train.csv y_test.csv
	Rscript ridge.R
	
model_performance_comparison.png model_predictive_performance.png: test_data.csv lm_predictions.csv interaction_predictions.csv logistic_predictions.csv gam_predictions.csv predictions.csv xgb_predictions.csv lasso_predictions.csv ridge_predictions.csv 
	Rscript comparison.R
	
report.pdf: report.qmd EPA_distribution.png mean_EPA_by_down_play.png EPA_by_field_position.png EPA_by_first_down_distance.png model_performance_comparison.png model_predictive_performance.png mean_EPA_by_down_play_violin.png
	quarto install tinytex
	quarto render report.qmd --to pdf
	
	