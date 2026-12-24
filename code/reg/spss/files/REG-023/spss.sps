* Encoding: UTF-8.
* REG-023 Multilevel regression: the worked example in SPSS.
* Change the folder below to the one that holds
* students.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='students.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F4.0 school F2.0 private F2.0 ses F5.2 math F4.1.
EXECUTE.

*** Step 1: describe; one regression that ignores schools [PSPP; mean_math@math sd_math@math sd_ses@ses ols_b_ses@ses ols_se_ses@ses ols_R2].
DESCRIPTIVES VARIABLES=math ses /STATISTICS=MEAN STDDEV.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER ses.

*** Center SES on the school mean [PSPP; sd_ses_c@ses_c].
SORT CASES BY school.
AGGREGATE /OUTFILE=* MODE=ADDVARIABLES
  /BREAK=school /m_ses=MEAN(ses).
COMPUTE ses_c = ses - m_ses.
DESCRIPTIVES VARIABLES=ses_c m_ses /STATISTICS=MEAN STDDEV.

*** Step 2: Model A, the null model [not run].
* The intraclass correlation is the intercept variance divided by
* the sum of the two variances in the output.
MIXED math
  /FIXED=INTERCEPT | SSTYPE(3)
  /METHOD=ML
  /PRINT=SOLUTION TESTCOV
  /RANDOM=INTERCEPT | SUBJECT(school) COVTYPE(VC)
  /SAVE=FIXPRED(fixed_a) PRED(eb_a).

*** Step 3: Model B, a level-1 predictor [not run].
MIXED math WITH ses_c
  /FIXED=ses_c | SSTYPE(3)
  /METHOD=ML
  /PRINT=SOLUTION TESTCOV
  /RANDOM=INTERCEPT | SUBJECT(school) COVTYPE(VC).

*** Step 4: Model C, predictors at both levels [not run].
MIXED math WITH ses_c m_ses private
  /FIXED=ses_c m_ses private | SSTYPE(3)
  /METHOD=ML
  /PRINT=SOLUTION TESTCOV
  /RANDOM=INTERCEPT | SUBJECT(school) COVTYPE(VC)
  /TEST='Contextual effect' m_ses 1 ses_c -1.

*** Step 4: the same predictors in a single-level regression [PSPP; olsC_g02@private olsC_se_g01@m_ses olsC_se_g02@private].
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER ses_c m_ses private.

*** Step 5: Model D, random slope and cross-level interaction [not run].
* The first model has the random slope only. Compare its -2 Log
* Likelihood with that of Model C, then with that of Model D.
MIXED math WITH ses_c m_ses private
  /FIXED=ses_c m_ses private | SSTYPE(3)
  /METHOD=ML
  /PRINT=SOLUTION TESTCOV
  /RANDOM=INTERCEPT ses_c | SUBJECT(school) COVTYPE(UN).
MIXED math WITH ses_c m_ses private
  /FIXED=ses_c m_ses private ses_c*private | SSTYPE(3)
  /METHOD=ML
  /PRINT=SOLUTION TESTCOV
  /RANDOM=INTERCEPT ses_c | SUBJECT(school) COVTYPE(UN).
