* Encoding: UTF-8.
* REG-003 Multiple linear regression: the worked example in SPSS syntax.
* Change the folder below to the one that holds achievement.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='achievement.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F4.0 prior F4.0 study F4.1 efficacy F4.2 math F4.0.
EXECUTE.

*** Step 1: describe [PSPP; mean_prior@prior sd_prior@prior mean_math@math r_prior@prior r_study@study r_efficacy@efficacy].
DESCRIPTIVES VARIABLES=math prior study efficacy
  /STATISTICS=MEAN STDDEV.
CORRELATIONS /VARIABLES=math prior study efficacy.

*** Steps 2, 3 and 6: overall model, coefficients, intervals, collinearity [PSPP; R2 adj F@Regression s b_const@(Constant) b_prior@prior b_study@study b_efficacy@efficacy se_study@study lo_study@study hi_study@study beta_study@study t_study@study tol_efficacy@efficacy vif_efficacy@efficacy].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95) TOL
  /DEPENDENT=math
  /METHOD=ENTER prior study efficacy
  /SAVE PRED(yhat) RESID(e).

*** Step 4: the added-variable slope of study hours [PSPP; avp_b@e_study].
REGRESSION /DEPENDENT=math /METHOD=ENTER prior efficacy
  /SAVE RESID(e_math).
REGRESSION /DEPENDENT=study /METHOD=ENTER prior efficacy
  /SAVE RESID(e_study).
REGRESSION /STATISTICS=COEFF /DEPENDENT=e_math /METHOD=ENTER e_study.

*** Step 5: zero-order, partial and part correlations [not run].
* The square of each part correlation is the unique share of variance.
REGRESSION
  /STATISTICS=COEFF ZPP
  /DEPENDENT=math
  /METHOD=ENTER prior study efficacy.

*** Step 7: hierarchical entry with the F test of the change [not run].
REGRESSION
  /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=math
  /METHOD=ENTER prior
  /METHOD=ENTER study
  /METHOD=ENTER efficacy.

*** Step 7: study hours and self-efficacy entered as one block [not run].
REGRESSION
  /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=math
  /METHOD=ENTER prior
  /METHOD=ENTER study efficacy.
