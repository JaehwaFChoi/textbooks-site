* Encoding: UTF-8.
* REG-022 Factor models: the worked example in SPSS.
* Change the folder below to the one that holds
* survey.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='survey.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 sc1 F2.0 sc2 F2.0 sc3 F2.0 sc4 F2.0 ax1 F2.0
    ax2 F2.0 ax3 F2.0 ax4 F2.0 math F2.0.
EXECUTE.

*** Step 1: correlations [PSPP].
CORRELATIONS /VARIABLES=sc1 sc2 sc3 sc4 ax1 ax2 ax3 ax4.

*** Steps 2 and 3: two factors, varimax and promax [PSPP differs; ev1 ev2 ev3 h2_sc1@sc1 smc_sc1@sc1 vx_sc1_sc@sc1].
* PSPP reverses the promax anxiety factor; the sign of a factor is arbitrary.
FACTOR /VARIABLES=sc1 sc2 sc3 sc4 ax1 ax2 ax3 ax4
  /PRINT=INITIAL EXTRACTION ROTATION
  /PLOT=EIGEN
  /CRITERIA=FACTORS(2) ITERATE(100)
  /EXTRACTION=PAF
  /ROTATION=VARIMAX.
FACTOR /VARIABLES=sc1 sc2 sc3 sc4 ax1 ax2 ax3 ax4
  /PRINT=EXTRACTION ROTATION
  /CRITERIA=FACTORS(2) ITERATE(100)
  /EXTRACTION=PAF
  /ROTATION=PROMAX(4).

*** Step 2: parallel analysis [PSPP].
* Eigenvalues of 1,000 random data sets with 400 cases and eight
* variables: mean and 95th percentile of the first three.
* Results depend on random draws; expect values close to, not equal to, the book's.
SET SEED=2026 MXLOOPS=5000.
MATRIX.
COMPUTE n = 400.
COMPUTE p = 8.
COMPUTE k = 1000.
COMPUTE ev = MAKE(k, 3, 0).
LOOP #i = 1 TO k.
  COMPUTE z = SQRT(-2*LN(UNIFORM(n, p)))
    &* COS(6.283185*UNIFORM(n, p)).
  COMPUTE z = z - MAKE(n, 1, 1)*CSUM(z)/n.
  COMPUTE z = z*INV(MDIAG(SQRT(CSSQ(z)))).
  COMPUTE e = EVAL(SSCP(z)).
  COMPUTE ev(#i, :) = {e(1), e(2), e(3)}.
END LOOP.
PRINT (CSUM(ev)/k) /TITLE='Mean eigenvalues' /FORMAT=F8.2.
COMPUTE q = MAKE(1, 3, 0).
LOOP #j = 1 TO 3.
  COMPUTE v = ev(:, #j).
  COMPUTE g = GRADE(v).
  COMPUTE s = v.
  COMPUTE s(g) = v.
  COMPUTE q(#j) = s(950).
END LOOP.
PRINT q /TITLE='95th percentiles' /FORMAT=F8.2.
END MATRIX.

*** Step 5: reliability [PSPP; alpha_sc alpha_ax].
* SPSS syntax has no confirmatory factor analysis: the model of
* Step 4 needs the separate program Amos.
RELIABILITY /VARIABLES=sc1 sc2 sc3 sc4 /MODEL=ALPHA.
RELIABILITY /VARIABLES=ax1 ax2 ax3 ax4 /MODEL=ALPHA.

*** Step 5: factor scores by the regression method [not run].
FACTOR /VARIABLES=sc1 sc2 sc3 sc4 ax1 ax2 ax3 ax4
  /CRITERIA=FACTORS(2) ITERATE(100)
  /EXTRACTION=PAF
  /ROTATION=PROMAX(4)
  /SAVE=REG(ALL fs).

*** Step 6: regression on composites and on the items [PSPP; r_sc_m@sc r_ax_m@ax r_sc_ax@sc R2_c b_sc_c@sc b_ax_c@ax beta_sc_c@sc beta_ax_c@ax vif_comp@sc R2_items adj_items].
COMPUTE sc = MEAN(sc1, sc2, sc3, sc4).
COMPUTE ax = MEAN(ax1, ax2, ax3, ax4).
CORRELATIONS /VARIABLES=sc ax math.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95) TOL
  /DEPENDENT=math /METHOD=ENTER sc ax.
REGRESSION /STATISTICS=COEFF R ANOVA TOL
  /DEPENDENT=math
  /METHOD=ENTER sc1 sc2 sc3 sc4 ax1 ax2 ax3 ax4.
