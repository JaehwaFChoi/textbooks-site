* REG-006 Regression diagnostics: the worked example in Stata.
* Change the folder below to the one that holds
* classes.csv and reading.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "classes.csv", varnames(1) clear

*** Example A, Step 1: fit [not run]
regress growth homework

*** Example A, Step 2: leverage, residuals and influence [not run]
predict h, leverage
predict r_int, rstandard
predict r_del, rstudent
predict d, cooksd
predict dff, dfits
dfbeta homework
list class case h r_int r_del d dff _dfbeta_1 if case != ""

*** Example A, Step 3: refit without class C [not run]
regress growth homework if case != "C"

*** Example B: read the second file [not run]
import delimited using "reading.csv", varnames(1) clear

*** Example B, Steps 1 and 2: fit and VIF [not run]
* The column 1/VIF is the tolerance. Official Stata has no command
* for the condition indices of the book.
correlate comp fluency decoding vocab
regress comp fluency decoding vocab
estat vif

*** Example B, Step 3: test the two predictors together [not run]
test fluency decoding
nestreg: regress comp (vocab) (fluency decoding)

*** Example B, Step 4: a composite of the two [not run]
egen z_flu = std(fluency)
egen z_dec = std(decoding)
generate composite = (z_flu + z_dec)/2
regress comp composite vocab
estat vif
