* Encoding: UTF-8.
* REG-008 Bootstrap and robust regression: the worked example in SPSS.
* Change the folder below to the one that holds
* tutoring.csv and attendance.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='tutoring.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F2.0 hours F4.1 gain F4.1.
EXECUTE.

*** Example A, Step 1: the usual analysis [PSPP; a_b0@(Constant) a_b1@hours a_se@hours a_t@hours a_lo@hours a_hi@hours].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=gain
  /METHOD=ENTER hours
  /SAVE PRED(yhat) RESID(e).

*** Example A, Step 2: residual spread below and above the median [PSPP; a_sd_low a_sd_high].
RANK VARIABLES=hours /NTILES(2) INTO half.
MEANS TABLES=e BY half /CELLS=COUNT STDDEV.
GRAPH /SCATTERPLOT(BIVAR)=yhat WITH e.

*** Example A, Step 3: robust (HC3) standard error [not run].
UNIANOVA gain WITH hours
  /PRINT=PARAMETER
  /ROBUST=HC3
  /DESIGN=hours.

*** Example A, Step 4: the bootstrap [not run].
* The resamples are random: expect values close to the book, not
* equal to it.
SET SEED=2026.
BOOTSTRAP
  /SAMPLING METHOD=SIMPLE
  /VARIABLES TARGET=gain INPUT=hours
  /CRITERIA CILEVEL=95 CITYPE=PERCENTILE NSAMPLES=2000
  /MISSING USERMISSING=EXCLUDE.
REGRESSION /STATISTICS=COEFF
  /DEPENDENT=gain /METHOD=ENTER hours.

*** Example B: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='attendance.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F2.0 absences F2.0 score F2.0 flag F2.0.
EXECUTE.

*** Example B, Step 1: least squares with all students [PSPP; b_ols_b0@(Constant) b_ols_b1@absences b_ols_se@absences b_ols_tlo@absences b_ols_thi@absences].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=score
  /METHOD=ENTER absences.

*** Example B, Step 1: the typical students only [PSPP; b_clean_b0@(Constant) b_clean_b1@absences].
TEMPORARY.
SELECT IF (flag = 0).
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=score
  /METHOD=ENTER absences.

*** Example B, Step 2: the Huber M-estimate [PSPP; b_hub_b0 b_hub_b1 b_hub_scale].
* SPSS has no command for it, so this program repeats weighted least
* squares. The scale is the median absolute deviation over 0.6745.
MATRIX.
GET d /FILE=* /VARIABLES=absences score.
COMPUTE n = NROW(d).
COMPUTE x = {MAKE(n, 1, 1), d(:, 1)}.
COMPUTE y = d(:, 2).
COMPUTE b = INV(T(x)*x)*T(x)*y.
LOOP #i = 1 TO 100.
  COMPUTE e = y - x*b.
  COMPUTE g = GRADE(e).
  COMPUTE s = e.
  COMPUTE s(g) = e.
  COMPUTE med = (s(n/2) + s(n/2 + 1))/2.
  COMPUTE a = ABS(e - med).
  COMPUTE g = GRADE(a).
  COMPUTE s = a.
  COMPUTE s(g) = a.
  COMPUTE scale = (s(n/2) + s(n/2 + 1))/2/0.6745.
  COMPUTE u = ABS(e)/scale.
  COMPUTE w = (u <= 1.345) + (u > 1.345)*1.345/(u + (u = 0)).
  COMPUTE xw = x &* (w*{1, 1}).
  COMPUTE b = INV(T(xw)*x)*T(xw)*y.
END LOOP.
PRINT b /TITLE='Huber: constant, then slope' /FORMAT=F8.3.
PRINT scale /TITLE='Robust residual scale' /FORMAT=F8.3.
END MATRIX.
