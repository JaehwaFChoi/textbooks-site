* Encoding: UTF-8.
* REG-007 Model building: the worked example in SPSS.
* Change the folder below to the one that holds
* reading.csv and reading_new.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='reading.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 ses F5.2 prior F3.0 hours F3.1
    motivation F4.2 screen F3.1 sleep F4.1 siblings F2.0 commute F2.0
    sport F3.1 music F3.1 breakfast F2.0 pets F2.0 reading F3.0.
EXECUTE.

*** Step 1: Model A, background [PSPP; a_R2 a_adj a_F@Regression].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=reading /METHOD=ENTER ses prior.

*** Step 2: Model B, add leisure reading [PSPP; b_R2 b_adj b_F@Regression].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=reading /METHOD=ENTER ses prior hours.

*** Step 3: Model C, add motivation [PSPP; c_R2 c_adj c_F@Regression c_b_ses@ses c_b_prior@prior c_b_hours@hours c_b_motivation@motivation c_lo_motivation@motivation c_hi_motivation@motivation c_t_motivation@motivation].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=reading /METHOD=ENTER ses prior hours motivation.

*** Step 4: Model D, the kitchen-sink block [PSPP; d_R2 d_adj d_F@Regression].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=reading
  /METHOD=ENTER ses prior hours motivation
    screen sleep siblings commute sport music breakfast
    pets.

*** Steps 2 to 5: tests of each block, AIC and BIC [not run].
* SELECTION prints the Akaike and the Schwarz (BIC) criterion.
REGRESSION
  /STATISTICS=COEFF R ANOVA CHANGE SELECTION
  /DEPENDENT=reading
  /METHOD=ENTER ses prior
  /METHOD=ENTER hours
  /METHOD=ENTER motivation
  /METHOD=ENTER screen sleep siblings commute sport music breakfast
    pets.

*** Step 6: what forward selection would have done [not run].
REGRESSION
  /STATISTICS=COEFF R ANOVA CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /DEPENDENT=reading
  /METHOD=FORWARD ses prior hours motivation
    screen sleep siblings commute sport music breakfast
    pets.

*** Step 7: read the new students [PSPP].
GET DATA /TYPE=TXT /FILE='reading_new.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 ses F5.2 prior F3.0 hours F4.1
    motivation F4.2 screen F3.1 sleep F4.1 siblings F2.0 commute F2.0
    sport F3.1 music F3.1 breakfast F2.0 pets F2.0 reading F3.0.
EXECUTE.

*** Step 7: predict the new students with Model C [not run].
* Type the coefficients of Model C from its table in place of the
* zeros. Predictive R Square is 1 - (sum of err2)/(sum of dev2).
COMPUTE yhat = 0 + 0*ses + 0*prior + 0*hours + 0*motivation.
COMPUTE err2 = (reading - yhat)**2.
AGGREGATE /OUTFILE=* MODE=ADDVARIABLES
  /BREAK= /m_reading=MEAN(reading).
COMPUTE dev2 = (reading - m_reading)**2.
DESCRIPTIVES VARIABLES=err2 dev2 /STATISTICS=SUM.
