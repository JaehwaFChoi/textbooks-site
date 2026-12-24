* Encoding: UTF-8.
* REG-013 Mediation: the worked example in SPSS.
* Change the folder below to the one that holds
* support.csv and homework.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='support.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 support F2.0 efficacy F4.1 math F2.0.
EXECUTE.

*** Describe [PSPP; r_xm@support r_xy@support r_my@efficacy mean_x@support sd_x@support mean_m@efficacy sd_m@efficacy mean_y@math sd_y@math].
DESCRIPTIVES VARIABLES=support efficacy math
  /STATISTICS=MEAN STDDEV.
CORRELATIONS /VARIABLES=support efficacy math.

*** Step 1: the three regressions [PSPP; c@support se_c@support t_c@support a@support se_a@support t_a@support cp@support se_cp@support t_cp@support b@efficacy se_b@efficacy t_b@efficacy R2_tot R2_m R2_full int_a@(Constant)].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER support.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=efficacy /METHOD=ENTER support.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER support efficacy.

*** Steps 2 to 4: indirect effect, Sobel test and bootstrap [PSPP; ab se_sobel z_sobel sobel_lo sobel_hi].
* SPSS has no command for an indirect effect (many users install the
* PROCESS macro). This program computes it. The resamples are
* random, so the bootstrap values are close to the book, not equal.
SET SEED=2026 MXLOOPS=5000.
MATRIX.
GET d /FILE=* /VARIABLES=support efficacy math.
COMPUTE n = NROW(d).
COMPUTE one = MAKE(n, 1, 1).
COMPUTE x = {one, d(:, 1)}.
COMPUTE z = {one, d(:, 1), d(:, 2)}.
COMPUTE m = d(:, 2).
COMPUTE y = d(:, 3).
COMPUTE ba = INV(T(x)*x)*T(x)*m.
COMPUTE bb = INV(T(z)*z)*T(z)*y.
COMPUTE va = MSSQ(m - x*ba)/(n - 2)*INV(T(x)*x).
COMPUTE vb = MSSQ(y - z*bb)/(n - 3)*INV(T(z)*z).
COMPUTE ab = ba(2)*bb(3).
COMPUTE se = SQRT(bb(3)**2*va(2, 2) + ba(2)**2*vb(3, 3)).
PRINT ab /TITLE='Indirect effect' /FORMAT=F8.4.
PRINT se /TITLE='Sobel standard error' /FORMAT=F8.4.
PRINT (ab/se) /TITLE='z' /FORMAT=F8.3.
PRINT (ab - 1.959964*se) /TITLE='Lower limit' /FORMAT=F8.4.
PRINT (ab + 1.959964*se) /TITLE='Upper limit' /FORMAT=F8.4.
COMPUTE k = 5000.
COMPUTE boot = MAKE(k, 1, 0).
LOOP #i = 1 TO k.
  COMPUTE i = TRUNC(UNIFORM(n, 1)*n) + 1.
  COMPUTE xb = x(i, :).
  COMPUTE zb = z(i, :).
  COMPUTE ba = INV(T(xb)*xb)*T(xb)*m(i).
  COMPUTE bb = INV(T(zb)*zb)*T(zb)*y(i).
  COMPUTE boot(#i) = ba(2)*bb(3).
END LOOP.
COMPUTE g = GRADE(boot).
COMPUTE sorted = boot.
COMPUTE sorted(g) = boot.
PRINT sorted(125) /TITLE='Bootstrap 2.5%' /FORMAT=F8.3.
PRINT sorted(4876) /TITLE='Bootstrap 97.5%' /FORMAT=F8.3.
END MATRIX.

*** Example B: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='homework.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 load F4.1 study F4.1 grade F2.0.
EXECUTE.

*** Example B: no total effect, two indirect paths [PSPP; h_c@load h_t_c@load h_a@load h_b@study h_cp@load].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=grade /METHOD=ENTER load.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=study /METHOD=ENTER load.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=grade /METHOD=ENTER load study.
