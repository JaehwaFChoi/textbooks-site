* Encoding: UTF-8.
* REG-014 Causal inference: the worked example in SPSS.
* Change the folder below to the one that holds
* roles.csv and lottery.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='roles.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F4.0 prior F5.2 tutor F3.1 hwdone F2.0 score F4.1
    commend F4.1.
EXECUTE.

*** Part 2: which variables to control [PSPP; r_corr_xc@prior r_b_none@tutor r_lo_none@tutor r_hi_none@tutor r_b_c@tutor r_lo_c@tutor r_hi_c@tutor r_b_c_prior@prior r_b_cm@tutor r_b_ck@tutor r_lo_ck@tutor r_hi_ck@tutor r_R2_c r_R2_ck].
CORRELATIONS /VARIABLES=tutor prior hwdone score commend.
* Model A, no controls.
REGRESSION /STATISTICS=COEFF R CI(95)
  /DEPENDENT=score /METHOD=ENTER tutor.
* Model B, the confounder.
REGRESSION /STATISTICS=COEFF R CI(95)
  /DEPENDENT=score /METHOD=ENTER tutor prior.
* Model C, adding the mediator.
REGRESSION /STATISTICS=COEFF R CI(95)
  /DEPENDENT=score /METHOD=ENTER tutor prior hwdone.
* Model D, the confounder and the collider.
REGRESSION /STATISTICS=COEFF R CI(95)
  /DEPENDENT=score /METHOD=ENTER tutor prior commend.

*** Part 3: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='lottery.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 invited F2.0 prior F2.0 sessions F2.0
    score F4.1.
EXECUTE.

*** Part 3: least squares and the two stages by hand [PSPP; l_ols2@sessions l_ols2_lo@sessions l_ols2_hi@sessions l_fs_b@invited l_fs_se@invited l_iv@fitted l_iv_naive_se@fitted].
* The last standard error is not valid: it treats the fitted
* sessions as if they were observed. The next block corrects it.
REGRESSION /STATISTICS=COEFF R CI(95)
  /DEPENDENT=score /METHOD=ENTER sessions prior.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=sessions /METHOD=ENTER invited prior
  /SAVE PRED(fitted).
REGRESSION /STATISTICS=COEFF R CI(95)
  /DEPENDENT=score /METHOD=ENTER fitted prior.

*** Part 3: two-stage least squares [not run].
2SLS score WITH sessions prior
  /INSTRUMENTS=invited prior
  /CONSTANT.

*** Part 3: means for the Wald estimator [PSPP; l_my1@score l_my0@score l_ms1@sessions l_ms0@sessions].
FORMATS score sessions prior (F8.2).
SORT CASES BY invited.
SPLIT FILE BY invited.
DESCRIPTIVES VARIABLES=score sessions prior /STATISTICS=MEAN.
SPLIT FILE OFF.
