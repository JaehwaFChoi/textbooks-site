* Encoding: UTF-8.
* REG-018 The generalized linear model: the worked example in SPSS.
* Change the folder below to the one that holds
* students.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='students.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 engage F4.2 mentor F2.0 score F4.1
    passed F2.0 absences F2.0.
EXECUTE.

*** Describe [PSPP; mean_eng@engage sd_eng@engage mean_score@score sd_score@score mean_abs@absences var_abs@absences pct_passed].
DESCRIPTIVES VARIABLES=engage score absences
  /STATISTICS=MEAN STDDEV VARIANCE MAX.
FREQUENCIES VARIABLES=mentor passed.

*** Example A as an ordinary regression [PSPP; a_R2 a_F@Regression a_b_const@(Constant) a_b_eng@engage a_b_mentor@mentor a_se_eng@engage a_dev@Residual a_nulldev@Total].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=score /METHOD=ENTER engage mentor.

*** Example A as a GLM: normal distribution, identity link [not run].
GENLIN score WITH engage mentor
  /MODEL engage mentor DISTRIBUTION=NORMAL LINK=IDENTITY
  /PRINT FIT SUMMARY SOLUTION.

*** Example B as a logistic regression [PSPP; b_b_eng@engage b_b_mentor@mentor b_se_eng@engage b_exp_eng@engage b_exp_mentor@mentor b_explo_eng@engage b_exphi_eng@engage b_dev].
LOGISTIC REGRESSION VARIABLES passed WITH engage mentor
  /PRINT=CI(95).

*** Example B as a GLM: binomial distribution, logit link [not run].
GENLIN passed (REFERENCE=FIRST) WITH engage mentor
  /MODEL engage mentor DISTRIBUTION=BINOMIAL LINK=LOGIT
  /PRINT FIT SUMMARY SOLUTION (EXPONENTIATED).

*** Example C: Poisson distribution, log link [not run].
GENLIN absences WITH engage mentor
  /MODEL engage mentor DISTRIBUTION=POISSON LINK=LOG
  /PRINT FIT SUMMARY SOLUTION (EXPONENTIATED).

*** Choosing the family: days absent with a normal distribution [PSPP; cn_b_eng@engage cn_b_mentor@mentor].
REGRESSION /STATISTICS=COEFF R
  /DEPENDENT=absences /METHOD=ENTER engage mentor.
