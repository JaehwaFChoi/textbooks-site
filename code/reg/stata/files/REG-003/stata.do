* REG-003 Multiple linear regression: the worked example in Stata.
* Change the folder below to the one that holds achievement.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "achievement.csv", varnames(1) clear

*** Step 1: describe [not run]
summarize math prior study efficacy
correlate math prior study efficacy

*** Steps 2 and 3: overall model, coefficients and intervals [not run]
regress math prior study efficacy
predict yhat, xb
predict e, residuals

*** Step 3: predicted score of one student [not run]
margins, at(prior=60 study=8 efficacy=4)

*** Step 6: tolerance and variance inflation factors [not run]
* The column 1/VIF is the tolerance.
estat vif

*** Step 4: the added-variable slope of study hours [not run]
quietly regress math prior efficacy
predict e_math, residuals
quietly regress study prior efficacy
predict e_study, residuals
regress e_math e_study

*** Step 5: standardized coefficients, unique variance [not run]
regress math prior study efficacy, beta
pcorr math prior study efficacy

*** Step 7: hierarchical entry with the F test of the change [not run]
nestreg: regress math (prior) (study) (efficacy)
nestreg: regress math (prior) (study efficacy)
