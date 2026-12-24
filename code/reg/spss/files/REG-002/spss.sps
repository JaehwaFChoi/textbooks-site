* Encoding: UTF-8.
* REG-002 Statistical control: the worked example in SPSS.
* Change the folder below to the one that holds
* homework.csv and suppressor.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='homework.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 prior F2.0 homework F4.1 math F3.0.
EXECUTE.

*** Step 1: zero-order correlations [PSPP; w_ry1@homework w_ry2@prior w_r12@homework mean_math@math sd_math@math].
DESCRIPTIVES VARIABLES=math homework prior /STATISTICS=MEAN STDDEV.
CORRELATIONS /VARIABLES=math homework prior.

*** Steps 2 and 4: partial and part correlations from residuals [PSPP; w_pr1@e_math w_sr1@math].
REGRESSION /DEPENDENT=math /METHOD=ENTER prior
  /SAVE RESID(e_math).
REGRESSION /DEPENDENT=homework /METHOD=ENTER prior
  /SAVE RESID(e_hw).
* Both residuals: partial. Whole score with one residual: part.
CORRELATIONS /VARIABLES=e_math e_hw.
CORRELATIONS /VARIABLES=math e_hw.

*** Steps 2 and 3: the partial correlation and its test [not run].
PARTIAL CORR /VARIABLES=math homework BY prior
  /SIGNIFICANCE=TWOTAIL /STATISTICS=CORR.

*** Steps 4 and 5: the slope before and after control [PSPP; w_b_simple@homework w_R2 w_b_ctrl@homework w_t@homework].
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER homework.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=math /METHOD=ENTER homework prior.

*** Suppression example: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='suppressor.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 vocab F2.0 speed F3.0 reading F2.0.
EXECUTE.

*** Suppression example: correlations and the joint model [PSPP; s_ry1@vocab s_ry2@speed s_r12@vocab s_R2].
CORRELATIONS /VARIABLES=reading vocab speed.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=reading /METHOD=ENTER vocab speed.

*** Suppression example: partial and part correlations [not run].
REGRESSION /STATISTICS=COEFF ZPP
  /DEPENDENT=reading /METHOD=ENTER vocab speed.
