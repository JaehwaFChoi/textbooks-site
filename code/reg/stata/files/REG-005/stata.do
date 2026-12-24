* REG-005 Regression assumptions: the worked example in Stata.
* Change the folder below to the one that holds
* reading.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "reading.csv", varnames(1) clear

*** Step 1: fit the model [not run]
regress comp hours vocab
predict yhat, xb
predict e, residuals
predict r, rstandard

*** Steps 2 and 3: plot the residuals [not run]
rvfplot, yline(0)

*** Step 2: linearity, the squared predicted value [not run]
generate yhat2 = yhat^2
regress comp hours vocab yhat2

*** Step 3: Breusch-Pagan test [not run]
* The iid option gives the studentized form that the book uses.
quietly regress comp hours vocab
estat hettest hours vocab, iid

*** Step 4: normality of the residuals [not run]
* summarize reports kurtosis, not excess kurtosis: subtract three.
summarize e, detail
swilk e
qnorm e

*** Step 5: do classroom means of the residuals differ? [not run]
* loneway also gives the intraclass correlation.
loneway e classroom

*** Step 7: robust (HC3) and cluster-robust standard errors [not run]
regress comp hours vocab, vce(hc3)
regress comp hours vocab, vce(cluster classroom)
