* REG-015 Logistic regression: the worked example in Stata.
* Change the folder below to the one that holds
* persistence.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "persistence.csv", varnames(1) clear

*** Step 1: describe, and why not a straight line [not run]
tabulate mentor persist, row
regress persist gpa mentor

*** Steps 2 and 3: the model, log-odds and odds ratios [not run]
logit persist gpa
estimates store A
logit persist gpa mentor
estimates store B
logit, or

*** Step 4: predicted probabilities for six profiles [not run]
margins, at(gpa = (2 3 3.5) mentor = (0 1))

*** Steps 5 and 6: tests, information criteria, fit [not run]
lrtest A B
estimates stats A B
estat gof, group(10) table

*** Step 7: classification and ROC curve [not run]
estat classification, cutoff(.5)
lroc
