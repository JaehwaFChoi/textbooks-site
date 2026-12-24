* REG-009 Reporting a regression: the worked example in Stata.
* Change the folder below to the one that holds
* stats_course.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "stats_course.csv", varnames(1) clear

*** Step 1: plan the sample size [not run]
* An effect of f2 for the whole model is R-squared = f2/(1 + f2).
power rsquared 0.1304, ntested(3) power(0.8)
power rsquared 0.0196, ntested(3) power(0.8)

*** Step 2: screen, students without an anxiety score [not run]
generate no_anx = missing(anxiety)
ttest exam, by(no_anx)
ttest math, by(no_anx)

*** Step 3: describe the complete cases [not run]
drop if no_anx
tabstat exam math study anxiety, statistics(n mean sd min max skewness)
correlate exam math study anxiety

*** Steps 4 and 5: fit the model [not run]
regress exam math study anxiety
regress exam math study anxiety, beta

*** Step 4: check the model [not run]
rvfplot, yline(0)
estat hettest math study anxiety, iid
estat vif
predict e, residuals
swilk e
predict d, cooksd
predict h, leverage
summarize d h

*** Step 6: unique shares of variance [not run]
pcorr exam math study anxiety
