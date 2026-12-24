* Encoding: UTF-8.
* REG-015 Logistic regression: the worked example in SPSS.
* Change the folder below to the one that holds
* persistence.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='persistence.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 gpa F4.2 mentor F2.0 persist F2.0.
EXECUTE.

*** Step 1: describe, and why not a straight line [PSPP; pct_persist lpm_gpa@gpa lpm_mentor@mentor].
FREQUENCIES VARIABLES=persist mentor.
CROSSTABS TABLES=mentor BY persist /CELLS=COUNT ROW.
REGRESSION /STATISTICS=COEFF R
  /DEPENDENT=persist /METHOD=ENTER gpa mentor.

*** Step 5: Model A, GPA only [PSPP; dev_a].
LOGISTIC REGRESSION VARIABLES persist WITH gpa.

*** Steps 2, 3, 5 and 7: Model B [PSPP; b_gpa@gpa b_mentor@mentor se_gpa@gpa se_mentor@mentor wald_gpa@gpa wald_mentor@mentor or_gpa@gpa or_mentor@mentor or_lo_mentor@mentor or_hi_mentor@mentor or_lo_gpa@gpa or_hi_gpa@gpa dev_b r2_cs r2_nk cl_acc cl_sens cl_spec].
LOGISTIC REGRESSION VARIABLES persist WITH gpa mentor
  /PRINT=CI(95).

*** Steps 2, 5 and 6: history, block tests, Hosmer-Lemeshow [not run].
LOGISTIC REGRESSION VARIABLES persist
  /METHOD=ENTER gpa
  /METHOD=ENTER mentor
  /PRINT=GOODFIT ITER(1) CI(95)
  /CLASSPLOT
  /SAVE=PRED(p_hat)
  /CRITERIA=CUT(.5).

*** Step 4: predicted probabilities for six profiles [not run].
* Add rows with a GPA and mentoring status but no value of persist
* before the model is fitted: SAVE then fills in p_hat for them.
LIST VARIABLES=student gpa mentor persist p_hat
  /CASES=FROM 1 TO 10.

*** Step 7: ROC curve and its area [not run].
ROC p_hat BY persist (1)
  /PLOT=CURVE(REFERENCE) /PRINT=SE COORDINATES.
