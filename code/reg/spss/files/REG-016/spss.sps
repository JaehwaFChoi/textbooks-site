* Encoding: UTF-8.
* REG-016 Ordinal regression: the worked example in SPSS syntax.
* Change the folder below to the one that holds proficiency.csv.
CD 'C:\textbook'.

*** Data: read the file and put the levels in order [PSPP].
GET DATA /TYPE=TXT /FILE='proficiency.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F4.0 hours F4.1 tutor F1.0 level A12.
RECODE level ('Below Basic'=1) ('Basic'=2) ('Proficient'=3)
  ('Advanced'=4) INTO levnum.
VALUE LABELS levnum 1 'Below Basic' 2 'Basic' 3 'Proficient'
  4 'Advanced'.
EXECUTE.

*** Step 1: distribution with cumulative percentages [PSPP; count0 count1 count2 count3].
FREQUENCIES VARIABLES=levnum.

*** Steps 2, 3 and 5: the cumulative logit model and the test of parallel lines [not run].
* PLUM subtracts the linear predictor from the thresholds, as the book
* does.
PLUM levnum WITH hours tutor
  /LINK=LOGIT
  /PRINT=FIT PARAMETER SUMMARY TPARALLEL
  /SAVE=ESTPROB.

*** Step 3: odds ratios [not run].
* PLUM prints no odds ratios. Type the two estimates from its table
* here.
* COMPUTE or_hours = EXP(estimate for hours).
* COMPUTE or_tutor = EXP(estimate for tutor).

*** Step 4: predicted probabilities for four profiles [not run].
* PLUM saves probabilities for the cases in the file. To predict a new
* student, add a row with hours and tutor and an empty level before
* running PLUM. The saved columns are the probabilities of the four
* levels, lowest first.
LIST /CASES=FROM 1 TO 10.

*** Step 5: a separate binary logistic regression at each cut [PSPP; cut1_hours@hours cut2_hours@hours cut3_hours@hours cut1_tutor@tutor cut2_tutor@tutor cut3_tutor@tutor].
COMPUTE above1 = levnum > 1.
COMPUTE above2 = levnum > 2.
COMPUTE above3 = levnum > 3.
EXECUTE.
LOGISTIC REGRESSION VARIABLES above1 WITH hours tutor.
LOGISTIC REGRESSION VARIABLES above2 WITH hours tutor.
LOGISTIC REGRESSION VARIABLES above3 WITH hours tutor.

*** Step 6: the other link functions [not run].
PLUM levnum WITH hours tutor /LINK=PROBIT /PRINT=FIT PARAMETER.
PLUM levnum WITH hours tutor /LINK=CLOGLOG /PRINT=FIT PARAMETER.
PLUM levnum WITH hours tutor /LINK=NLOGLOG /PRINT=FIT PARAMETER.
PLUM levnum WITH hours tutor /LINK=CAUCHIT /PRINT=FIT PARAMETER.
