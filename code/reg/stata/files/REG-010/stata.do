* REG-010 Prediction and cross-validation: the worked example in Stata.
* Change the folder below to the one that holds
* students.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "students.csv", varnames(1) clear

*** Steps 1 and 2: Models A, B and C in the sample [not run]
regress math prior
regress math prior study efficacy attendance
regress math prior study efficacy attendance homework sleep ///
    screen commute siblings clubs reading music

*** Step 3: training and leave-one-out error of Model B [not run]
* Each leave-one-out error is the residual divided by one minus the
* leverage, so no model has to be fitted again.
quietly regress math prior study efficacy attendance
display "Training RMSE = " sqrt(e(rss)/e(N))
predict e, residuals
predict h, leverage
generate loo2 = (e/(1 - h))^2
quietly summarize loo2
display "PRESS = " r(sum) ", leave-one-out RMSE = " sqrt(r(mean))

*** Step 3: ten-fold cross-validation of Model B [not run]
* The folds are drawn at random, so expect a value close to the one
* in the book, not equal to it.
set seed 2026
generate u = runiform()
sort u
generate fold = mod(_n, 10) + 1
generate double cv2 = .
forvalues j = 1/10 {
    quietly regress math prior study efficacy attendance if fold != `j'
    quietly predict double yj, xb
    quietly replace cv2 = (math - yj)^2 if fold == `j'
    drop yj
}
quietly summarize cv2
display "Ten-fold RMSE = " sqrt(r(mean))

*** Step 3: Model B for the new cohort [not run]
quietly regress math prior study efficacy attendance
import delimited using "new_cohort.csv", varnames(1) clear
predict yhat, xb
generate err2 = (math - yhat)^2
quietly summarize err2
display "RMSE for new students = " sqrt(r(mean))
