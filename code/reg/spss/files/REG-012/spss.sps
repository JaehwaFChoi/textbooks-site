* Encoding: UTF-8.
* REG-012 Moderation and interaction: the worked example in SPSS.
* Change the folder below to the one that holds
* anxiety.csv and tutoring.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='anxiety.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 study F4.1 anxiety F4.2 math F2.0.
EXECUTE.

*** Example A: describe and center [PSPP; A_mean_x@study A_mean_m@anxiety A_sd_x@study A_sd_m@anxiety A_r_xm@study].
DESCRIPTIVES VARIABLES=study anxiety math
  /STATISTICS=MEAN STDDEV MIN MAX.
CORRELATIONS /VARIABLES=study anxiety.
AGGREGATE /OUTFILE=* MODE=ADDVARIABLES
  /m_study=MEAN(study) /m_anx=MEAN(anxiety) /s_anx=SD(anxiety).
COMPUTE x = study - m_study.
COMPUTE m = anxiety - m_anx.
COMPUTE xm = x*m.
COMPUTE xm_raw = study*anxiety.
EXECUTE.

*** Example A, Steps 1 to 3: additive, raw and centered models [PSPP; add_R2 add_b_x@study add_b_m@anxiety raw_b0@(Constant) raw_b1@study raw_b2@anxiety raw_b3@xm_raw raw_se_b1@study cen_b0@(Constant) cen_b1@x cen_b2@m cen_b3@xm cen_se_b3@xm cen_t_b3@xm int_R2].
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER study anxiety.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER study anxiety xm_raw.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER x m xm.

*** Example A, Step 2: test of the product term [not run].
REGRESSION /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=math /METHOD=ENTER x m /METHOD=ENTER xm.

*** Example A, Step 4: simple slopes [PSPP; ss_lo@x ss_lo_se@x ss_lo_lo@x ss_lo_hi@x ss_lo_t@x ss_hi@x ss_hi_se@x ss_hi_lo@x ss_hi_hi@x ss_hi_t@x].
* Move the zero of anxiety to one standard deviation below or above
* the mean: the coefficient of x is then the simple slope there.
COMPUTE m_lo = m + s_anx.
COMPUTE m_hi = m - s_anx.
COMPUTE xm_lo = x*m_lo.
COMPUTE xm_hi = x*m_hi.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER x m_lo xm_lo.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER x m_hi xm_hi.

*** Example B: read the second file [PSPP].
GET DATA /TYPE=TXT /FILE='tutoring.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 program A6 prior F2.0 math F2.0.
EXECUTE.

*** Example B: dummies, centered prior score and products [PSPP; B_add_R2 B_int_R2 B_b0@(Constant) B_prior@x B_peer@peer B_online@online B_prior_peer@x_peer B_prior_online@x_online B_prior_online_t@x_online].
AGGREGATE /OUTFILE=* MODE=ADDVARIABLES
  /m_prior=MEAN(prior).
COMPUTE x = prior - m_prior.
COMPUTE peer = (program = 'peer').
COMPUTE online = (program = 'online').
COMPUTE x_peer = x*peer.
COMPUTE x_online = x*online.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER x peer online.
REGRESSION /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=math /METHOD=ENTER x peer online x_peer x_online.

*** Example B: the interaction as a whole [not run].
REGRESSION /STATISTICS=COEFF R ANOVA CHANGE
  /DEPENDENT=math /METHOD=ENTER x peer online
  /METHOD=ENTER x_peer x_online.

*** Example B: simple slopes for the two tutoring groups [PSPP; B_ss_peer@x B_ss_peer_t@x B_ss_online@x B_ss_online_t@x].
* Make each group the reference in turn: the coefficient of x is
* then the slope in that group.
COMPUTE none = (program = 'none').
COMPUTE x_none = x*none.
REGRESSION /STATISTICS=COEFF CI(95)
  /DEPENDENT=math /METHOD=ENTER x none online x_none x_online.
REGRESSION /STATISTICS=COEFF CI(95)
  /DEPENDENT=math /METHOD=ENTER x none peer x_none x_peer.
