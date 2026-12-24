* REG-007 Model building: the worked example in Stata.
* Change the folder below to the one that holds
* reading.csv and reading_new.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "reading.csv", varnames(1) clear

*** Steps 1 to 4: the blocks in theory order [not run]
local rest screen sleep siblings commute sport music breakfast pets
nestreg: regress reading (ses prior) (hours) (motivation) (`rest')

*** Step 3: Model C [not run]
regress reading ses prior hours motivation

*** Step 5: information criteria [not run]
* Stata computes AIC and BIC from the log likelihood. They differ
* from the values in the book by the same constant for every model,
* so the differences between models agree.
local rest screen sleep siblings commute sport music breakfast pets
quietly regress reading ses prior
estimates store A
quietly regress reading ses prior hours
estimates store B
quietly regress reading ses prior hours motivation
estimates store C
quietly regress reading ses prior hours motivation `rest'
estimates store D
estimates stats A B C D

*** Step 6: what forward selection would have done [not run]
local rest screen sleep siblings commute sport music breakfast pets
stepwise, pe(.05): regress reading ses prior hours motivation `rest'

*** Step 7: predict the new students with Model C [not run]
quietly regress reading ses prior hours motivation
import delimited using "reading_new.csv", varnames(1) clear
predict yhat, xb
quietly summarize reading
generate dev2 = (reading - r(mean))^2
generate err2 = (reading - yhat)^2
quietly summarize err2
local sse = r(sum)
quietly summarize dev2
display "Predictive R-squared = " 1 - `sse'/r(sum)
