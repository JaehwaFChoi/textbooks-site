* Encoding: UTF-8.
* REG-011 Regularized regression: the worked example in SPSS.
* Change the folder below to the one that holds
* survey.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='survey.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 prior F4.1 study F4.1 homework F4.1
    attendance F4.1 efficacy F4.1 interest F4.1 anxiety F4.1
    mindset F4.1 grit F4.1 peer F4.1 teacher F4.1 parent F4.1
    belonging F4.1 sleep F4.1 screen F4.1 commute F4.1 clubs F4.1
    reading F4.1 music F4.1 siblings F4.1 math F2.0.
EXECUTE.

*** Least squares with all twenty predictors [PSPP; r_eff_int r_eff_anx vif_max@mindset].
REGRESSION
  /STATISTICS=COEFF R ANOVA TOL
  /DEPENDENT=math
  /METHOD=ENTER prior study homework attendance efficacy interest
    anxiety mindset grit peer teacher parent belonging sleep screen
    commute clubs reading music siblings.
CORRELATIONS /VARIABLES=efficacy interest anxiety.

*** Least squares, points per standard deviation [PSPP differs].
* SPSS divides by the standard deviation with n - 1, the book by the
* one with n: these coefficients are larger by half a percent.
* PSPP therefore differs from the book in the second decimal.
DESCRIPTIVES VARIABLES=prior study homework attendance efficacy interest
    anxiety mindset grit peer teacher parent belonging sleep screen
    commute clubs reading music siblings /SAVE.
REGRESSION
  /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math
  /METHOD=ENTER Zprior TO Zsiblings.

*** Steps 1 to 5: ridge, lasso and elastic net by CATREG [not run].
* CATREG standardizes the outcome as well and writes the penalty on
* its own scale, so its penalties are not those of the book. The
* folds are random, and SPSS 29 and later also has separate commands
* for these methods. PRINT=REGU lists the coefficients for each
* penalty with the cross-validated error. For ridge regression or
* the elastic net, replace LASSO(0, 1, .02) by RIDGE(0, 1, .02) or
* ENET(0, 1, .1)(0, 1, .02).
SET SEED=2026.
CATREG VARIABLES=math prior study homework attendance efficacy interest
    anxiety mindset grit peer teacher parent belonging sleep screen
    commute clubs reading music siblings
  /ANALYSIS=math(LEVEL=NUME) WITH
    prior study homework attendance efficacy interest
    anxiety mindset grit peer teacher parent belonging sleep screen
    commute clubs reading music siblings(LEVEL=NUME)
  /DISCRETIZATION=math(MULTIPLYING)
    prior study homework attendance efficacy interest
    anxiety mindset grit peer teacher parent belonging sleep screen
    commute clubs reading music siblings(MULTIPLYING)
  /MISSING=ALL(LISTWISE)
  /REGULARIZATION=LASSO(0, 1, .02)
  /RESAMPLE=CROSSVAL(10)
  /PRINT=R COEFF REGU
  /PLOT=REGU(ALL).
