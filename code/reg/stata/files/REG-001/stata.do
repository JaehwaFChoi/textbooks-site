* REG-001 Simple linear regression: the worked example in Stata.
* Change the folder below to the one that holds
* study_exam.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "study_exam.csv", varnames(1) clear

*** Step 1: describe [not run]
summarize study_hours exam
correlate study_hours exam
correlate study_hours exam, covariance

*** Steps 2 to 6: the line, the analysis of variance, the tests [not run]
regress exam study_hours

*** Step 4: predicted scores and residuals [not run]
predict yhat, xb
predict e, residuals
list student study_hours exam yhat e in 1/6

*** Step 7: the mean score at eight and at fourteen hours [not run]
margins, at(study_hours=(8 14))

*** Step 7: prediction intervals for one new student [not run]
* Add two rows that hold only the study hours. They have no exam
* score, so they do not enter the fitted model.
local n = _N
set obs `=`n' + 2'
replace study_hours = 8 in `=`n' + 1'
replace study_hours = 14 in `=`n' + 2'
quietly regress exam study_hours
predict fit, xb
predict sf, stdf
generate lower = fit - invttail(e(df_r), 0.025)*sf
generate upper = fit + invttail(e(df_r), 0.025)*sf
list study_hours fit lower upper if missing(exam)
