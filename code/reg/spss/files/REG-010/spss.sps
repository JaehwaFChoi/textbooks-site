* Encoding: UTF-8.
* REG-010 Prediction and cross-validation: the worked example in SPSS.
* Change the folder below to the one that holds
* students.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='students.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F2.0 prior F2.0 study F4.1 efficacy F4.2
    attendance F5.1 homework F3.0 sleep F3.1 screen F3.1 commute F2.0
    siblings F2.0 clubs F2.0 reading F2.0 music F2.0 math F3.0.
EXECUTE.

*** Steps 1 and 2: Models A, B and C in the sample [PSPP; A_R2 A_adj B_R2 B_adj bB_const@(Constant) bB_study@study bB_efficacy@efficacy C_R2 C_adj A_sse@Residual B_sse@Residual C_sse@Residual].
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER prior.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER prior study efficacy attendance.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER prior study efficacy
    attendance homework sleep screen commute siblings clubs
    reading music.

*** Step 3: training and leave-one-out error of Model B [PSPP; B_train B_loo B_press].
* Each leave-one-out error is the residual divided by one minus the
* leverage, so no model has to be fitted again. For Model A or C,
* change the list of predictors in GET x.
MATRIX.
GET x /FILE=* /VARIABLES=prior study efficacy attendance.
GET y /FILE=* /VARIABLES=math.
COMPUTE n = NROW(x).
COMPUTE x = {MAKE(n, 1, 1), x}.
COMPUTE a = INV(T(x)*x).
COMPUTE e = y - x*(a*T(x)*y).
COMPUTE h = RSUM((x*a) &* x).
COMPUTE loo = e/(1 - h).
PRINT SQRT(MSSQ(e)/n) /TITLE='Training RMSE' /FORMAT=F8.3.
PRINT MSSQ(loo) /TITLE='PRESS' /FORMAT=F10.2.
PRINT SQRT(MSSQ(loo)/n) /TITLE='Leave-one-out RMSE' /FORMAT=F8.3.
END MATRIX.

*** Step 3: ten-fold cross-validation of Model B [PSPP].
* The folds are drawn at random, so expect a value close to the one
* in the book, not equal to it.
SET SEED=2026.
COMPUTE u = RV.UNIFORM(0, 1).
RANK VARIABLES=u /RANK INTO order.
COMPUTE fold = MOD(order, 10) + 1.
MATRIX.
GET x /FILE=* /VARIABLES=prior study efficacy attendance.
GET y /FILE=* /VARIABLES=math.
GET f /FILE=* /VARIABLES=fold.
COMPUTE n = NROW(x).
COMPUTE x = {MAKE(n, 1, 1), x}.
COMPUTE k = NCOL(x).
COMPUTE sse = 0.
LOOP #j = 1 TO 10.
  COMPUTE keep = (f <> #j)*MAKE(1, k, 1).
  COMPUTE xt = x &* keep.
  COMPUTE b = INV(T(xt)*x)*T(xt)*y.
  COMPUTE sse = sse + MSSQ((y - x*b) &* (f = #j)).
END LOOP.
PRINT SQRT(sse/n) /TITLE='Ten-fold RMSE' /FORMAT=F8.3.
END MATRIX.
