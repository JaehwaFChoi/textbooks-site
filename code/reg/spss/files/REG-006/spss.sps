* Encoding: UTF-8.
* REG-006 Regression diagnostics: the worked example in SPSS.
* Change the folder below to the one that holds
* classes.csv and reading.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='classes.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=class F2.0 homework F4.1 growth F4.1 case A1.
EXECUTE.

*** Example A, Step 1: fit [PSPP; b0_all@(Constant) b1_all@homework se1_all@homework lo1_all@homework hi1_all@homework R2_all].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=growth
  /METHOD=ENTER homework.

*** Example A, Step 2: leverage, residuals and influence [not run].
* SPSS saves centered leverage: add 1/n for the values in the book.
REGRESSION
  /STATISTICS=COEFF
  /DEPENDENT=growth
  /METHOD=ENTER homework
  /SAVE LEVER(h_c) SRESID(r_int) SDRESID(r_del) COOK(d)
    SDBETA(dfb0 dfb1) SDFIT(dff).
COMPUTE h = h_c + 1/30.
TEMPORARY.
SELECT IF (case <> '').
LIST VARIABLES=class case h r_int r_del d dfb0 dfb1 dff.

*** Example A, Step 3: refit without class C [PSPP; R2_noC C_b0_drop@(Constant) b1_noC@homework se1_noC@homework lo1_noC@homework hi1_noC@homework].
TEMPORARY.
SELECT IF (case <> 'C').
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=growth
  /METHOD=ENTER homework.

*** Example B: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='reading.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 fluency F3.0 decoding F4.1 vocab F3.0
    comp F4.1.
EXECUTE.

*** Example B, Steps 1 and 2: fit, tolerance and VIF [PSPP; r_R2 r_F@Regression r_b_fluency@fluency r_b_decoding@decoding r_lo_decoding@decoding r_t_vocab@vocab tol_fluency@fluency vif_fluency@fluency vif_decoding@decoding].
CORRELATIONS /VARIABLES=comp fluency decoding vocab.
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95) TOL
  /DEPENDENT=comp
  /METHOD=ENTER fluency decoding vocab.

*** Example B, Step 2: condition indices [not run].
REGRESSION
  /STATISTICS=COEFF TOL COLLIN
  /DEPENDENT=comp
  /METHOD=ENTER fluency decoding vocab.

*** Example B, Step 3: test the two predictors together [not run].
REGRESSION
  /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=comp
  /METHOD=ENTER vocab
  /METHOD=ENTER fluency decoding.

*** Example B, Step 4: a composite of the two [PSPP; cmp_R2 cmp_b@composite cmp_se@composite cmp_t@composite cmp_vif@composite].
DESCRIPTIVES VARIABLES=fluency decoding /SAVE.
COMPUTE composite = (Zfluency + Zdecoding)/2.
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95) TOL
  /DEPENDENT=comp
  /METHOD=ENTER composite vocab.
