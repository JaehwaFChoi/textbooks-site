* REG-004 Categorical predictors: the worked example in Stata.
* Change the folder below to the one that holds
* courses.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "courses.csv", varnames(1) clear

*** Step 1: describe [not run]
label define fmtl 1 "Traditional" 2 "Blended" 3 "Online"
encode format, generate(fmt) label(fmtl)
tabstat score pretest tutor, by(fmt) statistics(n mean sd)

*** Step 2: dummy codes, Traditional as the reference [not run]
regress score i.fmt

*** Step 2: the same model with Online as the reference [not run]
regress score ib3.fmt

*** Step 3: the same model as an analysis of variance [not run]
oneway score fmt, tabulate

*** Step 4: effect codes and contrast codes [not run]
generate e1 = (fmt == 1) - (fmt == 3)
generate e2 = (fmt == 2) - (fmt == 3)
generate c1 = 1/3 - (fmt == 1)
generate c2 = ((fmt == 2) - (fmt == 3))/2
regress score e1 e2
regress score c1 c2

*** Step 5: add the covariates [not run]
regress score pretest tutor i.fmt

*** Step 5: Blended against Online, and adjusted means [not run]
lincom 2.fmt - 3.fmt
margins fmt, atmeans

*** Step 6: test format as a whole [not run]
testparm i.fmt
generate blended = (fmt == 2)
generate online = (fmt == 3)
nestreg: regress score (pretest tutor) (blended online)
