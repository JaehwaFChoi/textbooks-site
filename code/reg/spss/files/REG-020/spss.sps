* Encoding: UTF-8.
* REG-020 Nonlinear regression: the worked example in SPSS.
* Change the folder below to the one that holds
* tutoring.csv and mastery.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='tutoring.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 hours F4.1 score F4.1.
EXECUTE.

*** Example A, Step 1: line, quadratic and cubic [PSPP; R2_lin R2_quad R2_cub lin_b0 lin_b1@hours quad_b0@(Constant) quad_b1@hours quad_t_b2@hours2 s_lin s_quad].
COMPUTE hours2 = hours**2.
COMPUTE hours3 = hours**3.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER hours.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER hours hours2.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER hours hours2 hours3.

*** Example A, Step 1: test of each added term [not run].
REGRESSION /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=score
  /METHOD=ENTER hours /METHOD=ENTER hours2 /METHOD=ENTER hours3.

*** Example A, Step 2: a transformation and a spline [PSPP; R2_log log_b0@(Constant) log_b1@loghours R2_spl spl_s1@seg1 spl_s2@seg2 spl_s3@seg3].
* seg1 to seg3 are the hours spent in each segment, so that each
* coefficient is the slope in that segment.
COMPUTE loghours = LN(hours + 1).
COMPUTE seg1 = MIN(hours, 10).
COMPUTE seg2 = MAX(0, MIN(hours, 20) - 10).
COMPUTE seg3 = MAX(0, hours - 20).
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER loghours.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER seg1 seg2 seg3.

*** Example A, Step 3: the asymptotic curve [not run].
MODEL PROGRAM a=83.9 s=51.7 c=0.05.
COMPUTE PRED = a - (a - s)*EXP(-c*hours).
NLR score
  /PRED=PRED
  /SAVE PRED(fit) RESID(e)
  /CRITERIA=ITER 100 SSCON 1E-8 PCON 1E-8.

*** Example B: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='mastery.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=week F2.0 mastered F3.0 prop F5.3.
EXECUTE.

*** Example B: the linearized logistic curve [PSPP; lin_k@week].
COMPUTE logit = LN(prop/(1 - prop)).
REGRESSION /STATISTICS=COEFF R
  /DEPENDENT=logit /METHOD=ENTER week.

*** Example B: the logistic curve with its ceiling estimated [not run].
MODEL PROGRAM u=0.95 k=0.4 t0=10.
COMPUTE PRED = u/(1 + EXP(-k*(week - t0))).
NLR prop
  /PRED=PRED
  /CRITERIA=ITER 100 SSCON 1E-8 PCON 1E-8.
