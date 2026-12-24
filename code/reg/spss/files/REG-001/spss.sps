* Encoding: UTF-8.
* REG-001 Simple linear regression: the worked example in SPSS.
* Change the folder below to the one that holds
* study_exam.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='study_exam.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F2.0 study_hours F4.1 exam F2.0.
EXECUTE.

*** Step 1: describe [PSPP; mean_x@study_hours sd_x@study_hours mean_y@exam sd_y@exam r@study_hours].
DESCRIPTIVES VARIABLES=study_hours exam /STATISTICS=MEAN STDDEV.
CORRELATIONS /VARIABLES=study_hours exam.

*** Steps 2 to 6: the line, the analysis of variance, the tests [PSPP; b0@(Constant) b1@study_hours se_b0@(Constant) se_b1@study_hours t_b1@study_hours ci_b1_lo@study_hours ci_b1_hi@study_hours ssr@Regression sse@Residual sst@Total F@Regression].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=exam
  /METHOD=ENTER study_hours
  /SAVE PRED(yhat) RESID(e).

*** Step 4: predicted scores and residuals of the first students [PSPP; case_yhat case_e].
LIST VARIABLES=student study_hours exam yhat e
  /CASES=FROM 1 TO 6.

*** Step 7: the mean score at eight hours, with its interval [PSPP; yhat_mid@(Constant) se_mean_mid@(Constant) ci_mean_mid_lo@(Constant) ci_mean_mid_hi@(Constant)].
* Subtract eight from the hours: the constant is then the predicted
* mean at eight hours, with its standard error and interval.
COMPUTE hours8 = study_hours - 8.
REGRESSION
  /STATISTICS=COEFF CI(95)
  /DEPENDENT=exam
  /METHOD=ENTER hours8.

*** Step 7: both intervals for every student in the file [not run].
* LMCI and UMCI bound the mean; LICI and UICI bound one new score.
REGRESSION
  /STATISTICS=COEFF
  /DEPENDENT=exam
  /METHOD=ENTER study_hours
  /SAVE MCIN ICIN.
