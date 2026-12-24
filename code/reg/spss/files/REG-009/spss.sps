* Encoding: UTF-8.
* REG-009 Reporting a regression: the worked example in SPSS.
* Change the folder below to the one that holds
* stats_course.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='stats_course.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 math F2.0 study F4.1 anxiety F4.2 exam F2.0.
EXECUTE.

*** Step 1: plan the sample size [not run].
* An effect of f2 for the whole model is a multiple partial
* correlation of SQRT(f2/(1 + f2)). SPSS may define the
* noncentrality differently from the book, so the sample size can
* differ by a few students.
POWER UNIVARIATE LINEAR
  /PARAMETERS SIGNIFICANCE=0.05 POWER=0.80
    TOTAL_PREDICTORS=3 TEST_PREDICTORS=3 PARTIAL_CORR=0.3612.
POWER UNIVARIATE LINEAR
  /PARAMETERS SIGNIFICANCE=0.05 POWER=0.80
    TOTAL_PREDICTORS=3 TEST_PREDICTORS=1 PARTIAL_CORR=0.2182.

*** Step 2: screen, students without an anxiety score [PSPP; miss_exam_m obs_exam_m miss_math_m obs_math_m].
COMPUTE no_anx = MISSING(anxiety).
MEANS TABLES=exam math BY no_anx /CELLS=COUNT MEAN STDDEV.
T-TEST GROUPS=no_anx(0 1) /VARIABLES=exam math.

*** Step 3: describe the complete cases [PSPP; mean_exam@exam sd_exam@exam mean_math@math sd_study@study mean_anxiety@anxiety r_math_exam@math r_study_exam@study r_anx_exam@anxiety].
SELECT IF (no_anx = 0).
DESCRIPTIVES VARIABLES=exam math study anxiety
  /STATISTICS=MEAN STDDEV MIN MAX SKEWNESS.
CORRELATIONS /VARIABLES=exam math study anxiety.

*** Steps 4 and 5: fit the model [PSPP; R2 adj F@Regression s b_const@(Constant) b_math@math b_study@study b_anxiety@anxiety lo_anxiety@anxiety hi_anxiety@anxiety beta_math@math beta_study@study beta_anxiety@anxiety t_math@math].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95) TOL
  /DEPENDENT=exam
  /METHOD=ENTER math study anxiety
  /SAVE PRED(yhat) RESID(e).

*** Step 4: check the residuals [PSPP; sw_W@e].
GRAPH /SCATTERPLOT(BIVAR)=yhat WITH e.
EXAMINE VARIABLES=e /PLOT=NPPLOT /STATISTICS=DESCRIPTIVES.

*** Steps 4 and 6: influence and unique shares of variance [not run].
* The square of each part correlation is the unique share. SPSS
* saves centered leverage: add 1/n for the values in the book.
REGRESSION
  /STATISTICS=COEFF ZPP
  /DEPENDENT=exam
  /METHOD=ENTER math study anxiety
  /SAVE COOK(d) LEVER(h_c).
DESCRIPTIVES VARIABLES=d h_c /STATISTICS=MAX.
