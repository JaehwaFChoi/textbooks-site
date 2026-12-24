* Encoding: UTF-8.
* REG-019 Count regression: the worked example in SPSS.
* Change the folder below to the one that holds
* absences.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='absences.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 days F3.0 program F2.0 belonging F4.2
    absences F2.0.
EXECUTE.

*** Step 1: describe the outcome [PSPP; mean_abs var_abs median_abs max_abs zero_pct].
FORMATS absences (F8.0).
FREQUENCIES VARIABLES=absences
  /STATISTICS=MEAN MEDIAN VARIANCE MAXIMUM.

*** Step 7: days enrolled in the two groups [PSPP; days_prog0@days days_prog1@days].
FORMATS days (F8.2).
SORT CASES BY program.
SPLIT FILE BY program.
DESCRIPTIVES VARIABLES=days /STATISTICS=MEAN.
SPLIT FILE OFF.

*** Step 2: Poisson model with an offset [not run].
COMPUTE logdays = LN(days).
GENLIN absences WITH belonging program
  /MODEL belonging program OFFSET=logdays
    DISTRIBUTION=POISSON LINK=LOG
  /PRINT FIT SUMMARY SOLUTION (EXPONENTIATED).

*** Step 3: standard errors adjusted for overdispersion [not run].
GENLIN absences WITH belonging program
  /MODEL belonging program OFFSET=logdays
    DISTRIBUTION=POISSON LINK=LOG
  /CRITERIA SCALE=PEARSON
  /PRINT FIT SUMMARY SOLUTION (EXPONENTIATED).

*** Steps 4 and 5: negative binomial model [not run].
* NEGBIN(MLE) estimates the dispersion parameter with the others.
GENLIN absences WITH belonging program
  /MODEL belonging program OFFSET=logdays
    DISTRIBUTION=NEGBIN(MLE) LINK=LOG
  /SAVE MEANPRED(mu)
  /PRINT FIT SUMMARY SOLUTION (EXPONENTIATED).

*** Step 7: the same model without the offset [not run].
GENLIN absences WITH belonging program
  /MODEL belonging program DISTRIBUTION=NEGBIN(MLE) LINK=LOG
  /PRINT FIT SUMMARY SOLUTION (EXPONENTIATED).
