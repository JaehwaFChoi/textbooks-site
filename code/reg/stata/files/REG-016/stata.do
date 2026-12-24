* REG-016 Ordinal regression: the worked example in Stata.
* Change the folder below to the one that holds proficiency.csv.
version 19
cd "C:\textbook"

*** Data: read the file and put the levels in order [not run]
import delimited using "proficiency.csv", varnames(1) clear
generate byte levnum = 1 if level == "Below Basic"
replace levnum = 2 if level == "Basic"
replace levnum = 3 if level == "Proficient"
replace levnum = 4 if level == "Advanced"
label define levels 1 "Below Basic" 2 "Basic" ///
    3 "Proficient" 4 "Advanced"
label values levnum levels

*** Step 1: distribution with cumulative percentages [not run]
tabulate levnum

*** Steps 2 and 3: the cumulative logit model and odds ratios [not run]
* ologit subtracts the linear predictor from the cutpoints, as the book
* does.
ologit levnum hours tutor
estimates store parallel
ologit levnum hours tutor, or

*** Step 4: predicted probabilities for four profiles [not run]
margins, at(hours=(4 8) tutor=(0 1))

*** Step 5: a separate binary logistic regression at each cut [not run]
forvalues j = 1/3 {
    generate byte above`j' = levnum > `j'
    logit above`j' hours tutor
}

*** Step 5: the test of parallel lines [not run]
* Official Stata has no such test after ologit. The community-
* contributed command gologit2 fits the model with a slope for each
* cut.
ssc install gologit2
gologit2 levnum hours tutor
estimates store free
lrtest parallel free, force

*** Step 6: the link functions Stata offers [not run]
* Official Stata fits the logit and the probit; the other three links
* are not available for an ordered outcome.
oprobit levnum hours tutor
estat ic
ologit levnum hours tutor
estat ic
