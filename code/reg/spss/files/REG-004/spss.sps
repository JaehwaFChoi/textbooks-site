* Encoding: UTF-8.
* REG-004 Categorical predictors: the worked example in SPSS.
* Change the folder below to the one that holds
* courses.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='courses.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 format A11 pretest F2.0 tutor F2.0
    score F2.0.
EXECUTE.

*** Step 1: describe [PSPP differs; pre_traditional@Mean mean_online@Mean].
* PSPP rounds the tutored share .425 to .43; the book shows 42%.
FORMATS score pretest tutor (F8.2).
MEANS TABLES=score pretest tutor BY format
  /CELLS=COUNT MEAN STDDEV.

*** Step 2: dummy codes, Traditional as the reference [PSPP; d_R2 d_F@Regression d_b_const@(Constant) d_b_blended@blended d_b_online@online d_se_online@online d_lo_online@online d_hi_online@online d_t_blended@blended].
COMPUTE blended = (format = 'Blended').
COMPUTE online = (format = 'Online').
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=score
  /METHOD=ENTER blended online.

*** Step 3: the same model as an analysis of variance [PSPP; mean_blended@Blended sd_blended@Blended mean_online@Online F_anova ssb ssw].
RECODE format ('Traditional'=1) ('Blended'=2) ('Online'=3)
  INTO fmt.
VALUE LABELS fmt 1 'Traditional' 2 'Blended' 3 'Online'.
ONEWAY score BY fmt /STATISTICS=DESCRIPTIVES.

*** Step 4: effect codes and contrast codes [PSPP; e_b_const@(Constant) e_b_trad@e1 e_b_blended@e2 c_b1@c1 c_b2@c2 c_t2@c2].
COMPUTE e1 = (fmt = 1) - (fmt = 3).
COMPUTE e2 = (fmt = 2) - (fmt = 3).
COMPUTE c1 = 1/3 - (fmt = 1).
COMPUTE c2 = ((fmt = 2) - (fmt = 3))/2.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER e1 e2.
REGRESSION /STATISTICS=COEFF R ANOVA
  /DEPENDENT=score /METHOD=ENTER c1 c2.

*** Step 5: add the covariates [PSPP; b_R2 b_F@Regression m_b_pre@pretest m_b_tutor@tutor m_b_blended@blended m_se_blended@blended m_b_online@online m_hi_online@online].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=score
  /METHOD=ENTER pretest tutor blended online.

*** Step 6: test format as a whole [not run].
REGRESSION
  /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=score
  /METHOD=ENTER pretest tutor
  /METHOD=ENTER blended online.

*** Steps 5 and 6: adjusted means and all comparisons [not run].
UNIANOVA score BY fmt WITH pretest tutor
  /PRINT=PARAMETER
  /EMMEANS=TABLES(fmt) WITH(pretest=MEAN tutor=MEAN)
    COMPARE ADJ(LSD)
  /DESIGN=pretest tutor fmt.
