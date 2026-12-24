* REG-011 Regularized regression: the worked example in Stata.
* Change the folder below to the one that holds
* survey.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "survey.csv", varnames(1) clear

*** Least squares with all twenty predictors [not run]
regress math prior-siblings
estat vif

*** Step 1 and 2: lasso with ten-fold cross-validation [not run]
* The folds are random, so the chosen penalty is close to the one in
* the book, not equal to it.
lasso linear math prior-siblings, selection(cv, folds(10)) rseed(2026)
estimates store cv
cvplot

*** Step 2: the one-standard-error rule [not run]
lasso linear math prior-siblings, ///
    selection(cv, folds(10) serule) rseed(2026)
estimates store se1

*** Step 2: ridge regression and the elastic net [not run]
* The penalty is written as in the book, with one half of the
* squared coefficients.
elasticnet linear math prior-siblings, alpha(0) ///
    selection(cv, folds(10)) rseed(2026)
estimates store ridge
elasticnet linear math prior-siblings, alpha(0.5) ///
    selection(cv, folds(10)) rseed(2026)
estimates store enet

*** Steps 4 and 5: the coefficients and the selection [not run]
lassocoef cv se1 ridge enet, display(coef, standardized)

*** Step 3: prediction error in the new cohort [not run]
import delimited using "new_cohort.csv", varnames(1) clear
lassogof cv se1 ridge enet
display "The RMSE is the square root of the MSE."
