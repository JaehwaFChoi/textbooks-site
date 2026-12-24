* Encoding: UTF-8.
* REG-021 Bayesian regression: the worked example in SPSS.
* Change the folder below to the one that holds
* statscourse.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='statscourse.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 quant F4.1 verbal F4.1 exam F4.1.
EXECUTE.

*** Step 1: least squares, the reference posterior [PSPP; f_ols_b0@(Constant) f_ols_bq@quant f_ols_bv@verbal f_se_bq@quant f_lo_bq@quant f_hi_bq@quant f_lo_bv@verbal f_hi_bv@verbal].
* Under the reference prior the credible intervals equal these
* confidence intervals.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=exam /METHOD=ENTER quant verbal.

*** Step 1: the pilot sample, first twenty students [PSPP; p_ols_b0@(Constant) p_ols_bq@quant p_ols_bv@verbal p_lo_bq@quant p_hi_bq@quant].
TEMPORARY.
SELECT IF (student <= 20).
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=exam /METHOD=ENTER quant verbal.

*** Steps 1 and 5: the Bayesian procedure, reference prior [not run].
* The Bayes factor here is of the JZS type and compares the model
* with the null model: it is not the BIC approximation of the book.
BAYES REGRESSION exam WITH quant verbal
  /CRITERIA CILEVEL=95
  /DESIGN COVARIATES=quant verbal
  /INFERENCE ANALYSIS=BOTH
  /PRIOR TYPE=REFERENCE
  /ESTBF COMPUTATION=JZS COMPARE=NULL
  /PLOT COVARIATES=quant verbal ERRORVAR=TRUE.

*** Step 2: the agreeing prior in the Bayesian procedure [not run].
* Prior mean 0.5 for the slope of quant. The variances are on the
* scale of the error variance (prior guess 64): 0.05**2/64 for quant
* and 1000**2/64, nearly flat, for the constant and verbal.
BAYES REGRESSION exam WITH quant verbal
  /CRITERIA CILEVEL=95
  /DESIGN COVARIATES=quant verbal
  /INFERENCE ANALYSIS=POSTERIOR
  /PRIOR TYPE=CONJUGATE SHAPEPARAM=3 SCALEPARAM=128
    MEANVECTOR=0 0.5 0
    VMATRIX=15625; 0 0.0000390625; 0 0 15625.

*** Step 2: posterior means and SDs under two priors [PSPP; f_agree_m f_agree_sd f_skep_m f_skep_sd].
* The conjugate posterior by matrix algebra, for all students. The
* prior means of the slope are 0.5 and 0.2.
MATRIX.
GET x /FILE=* /VARIABLES=quant verbal.
GET y /FILE=* /VARIABLES=exam.
COMPUTE n = NROW(x).
COMPUTE x = {MAKE(n, 1, 1), x}.
COMPUTE pinv = MDIAG({64/1000000; 64/0.0025; 64/1000000}).
COMPUTE center = {0.5, 0.2}.
LOOP #j = 1 TO 2.
  COMPUTE m0 = {0; center(#j); 0}.
  COMPUTE v = INV(pinv + T(x)*x).
  COMPUTE m = v*(pinv*m0 + T(x)*y).
  COMPUTE a = 3 + n/2.
  COMPUTE b = 128 + (T(y)*y + T(m0)*pinv*m0
    - T(m)*(pinv + T(x)*x)*m)/2.
  PRINT m(2) /TITLE='Posterior mean, slope of quant' /FORMAT=F8.3.
  PRINT SQRT(b/(a - 1)*v(2, 2)) /TITLE='Posterior SD' /FORMAT=F8.3.
END LOOP.
END MATRIX.

*** Step 5: Bayes factor from the BIC [PSPP; f_bf10 f_bf01].
MATRIX.
GET x /FILE=* /VARIABLES=quant verbal.
GET y /FILE=* /VARIABLES=exam.
COMPUTE n = NROW(x).
COMPUTE x2 = {MAKE(n, 1, 1), x}.
COMPUTE x1 = x2(:, {1, 2}).
COMPUTE s1 = MSSQ(y - x1*INV(T(x1)*x1)*T(x1)*y).
COMPUTE s2 = MSSQ(y - x2*INV(T(x2)*x2)*T(x2)*y).
COMPUTE dbic = n*LN(s2/s1) + LN(n).
PRINT EXP(-dbic/2) /TITLE='BF10' /FORMAT=F8.2.
PRINT EXP(dbic/2) /TITLE='BF01' /FORMAT=F8.1.
END MATRIX.
