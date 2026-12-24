* REG-002 Statistical control: the worked example in Stata.
* Change the folder below to the one that holds
* homework.csv and suppressor.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "homework.csv", varnames(1) clear

*** Step 1: zero-order correlations [not run]
summarize math homework prior
correlate math homework prior

*** Steps 2 to 4: partial and part correlations with tests [not run]
* The table also gives the squares, that is the shares of variance.
pcorr math homework prior

*** Step 2: the partial correlation from residuals [not run]
quietly regress math prior
predict e_math, residuals
quietly regress homework prior
predict e_hw, residuals
correlate e_math e_hw

*** Steps 4 and 5: the slope before and after control [not run]
regress math homework
regress math homework prior

*** Suppression example: read the second file [not run]
import delimited using "suppressor.csv", varnames(1) clear

*** Suppression example [not run]
correlate reading vocab speed
pcorr reading vocab speed
regress reading vocab speed
