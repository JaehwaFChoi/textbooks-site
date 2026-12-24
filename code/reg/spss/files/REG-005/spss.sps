* Encoding: UTF-8.
* REG-005 Regression assumptions: the worked example in SPSS.
* Change the folder below to the one that holds
* reading.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='reading.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 classroom F2.0 hours F4.1 vocab F3.0
    comp F5.1.
EXECUTE.

*** Step 1: fit the model [PSPP; R2 F@Regression b_const@(Constant) b_hours@hours se_hours@hours lo_hours@hours b_vocab@vocab se_vocab@vocab].
REGRESSION
  /STATISTICS=COEFF R ANOVA CI(95)
  /DEPENDENT=comp
  /METHOD=ENTER hours vocab
  /SAVE PRED(yhat) RESID(e).

*** Steps 2 and 3: plot the residuals [PSPP].
GRAPH /SCATTERPLOT(BIVAR)=yhat WITH e.

*** Step 2: linearity, the squared predicted value [PSPP; lin_t@yhat2].
COMPUTE yhat2 = yhat**2.
REGRESSION /STATISTICS=COEFF
  /DEPENDENT=comp /METHOD=ENTER hours vocab yhat2.

*** Step 3: Breusch-Pagan test from an auxiliary regression [PSPP].
* The test statistic is the number of cases times R Square of this
* regression, a chi-square with two degrees of freedom.
COMPUTE e2 = e**2.
REGRESSION /STATISTICS=R ANOVA
  /DEPENDENT=e2 /METHOD=ENTER hours vocab.

*** Step 3: the same test in one command [not run].
* MBP is the studentized (modified) form that the book uses.
UNIANOVA comp WITH hours vocab
  /PRINT=PARAMETER MBP
  /DESIGN=hours vocab.

*** Step 4: normality of the residuals [PSPP differs; sw_W@e].
* PSPP corrects skewness and kurtosis for sample size; the book does not.
EXAMINE VARIABLES=e /PLOT=NPPLOT /STATISTICS=DESCRIPTIVES.

*** Step 5: do classroom means of the residuals differ? [PSPP; cl_F].
ONEWAY e BY classroom.

*** Step 7: robust (HC3) standard errors [not run].
UNIANOVA comp WITH hours vocab
  /PRINT=PARAMETER
  /ROBUST=HC3
  /DESIGN=hours vocab.

*** Step 7: cluster-robust standard errors [not run].
* GENLIN applies no correction for a small number of classrooms and
* uses a normal distribution, so its standard errors and intervals
* are somewhat smaller than those in the book.
GENLIN comp WITH hours vocab
  /MODEL hours vocab DISTRIBUTION=NORMAL LINK=IDENTITY
  /REPEATED SUBJECT=classroom WITHINSUBJECT=student
    CORRTYPE=INDEPENDENT COVB=ROBUST
  /PRINT SOLUTION.
