* REG-023 Multilevel regression: the worked example in Stata.
* Change the folder below to the one that holds
* students.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "students.csv", varnames(1) clear

*** Step 1: describe; one regression that ignores schools [not run]
summarize math ses
regress math ses

*** Center SES on the school mean [not run]
bysort school: egen m_ses = mean(ses)
generate ses_c = ses - m_ses

*** Steps 2 and 6: Model A, the null model and its predictions [not run]
mixed math || school:, mle
estat icc
estimates store A
predict u0, reffects
generate eb = _b[_cons] + u0

*** Step 3: Model B, a level-1 predictor [not run]
mixed math ses_c || school:, mle
estimates store B
lrtest A B

*** Step 4: Model C, predictors at both levels [not run]
mixed math ses_c m_ses private || school:, mle
estimates store C
lrtest B C
lincom m_ses - ses_c
regress math ses_c m_ses private

*** Step 5: Model D, random slope and cross-level interaction [not run]
* lrtest C D0 uses the chi-square with two degrees of freedom, which
* is conservative for a variance on the boundary.
mixed math ses_c m_ses private || school: ses_c, ///
    mle covariance(unstructured)
estimates store D0
lrtest C D0
mixed math c.ses_c##i.private m_ses || school: ses_c, ///
    mle covariance(unstructured)
estimates store D
lrtest D0 D
