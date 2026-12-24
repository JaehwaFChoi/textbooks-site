* REG-017 Multinomial regression: the worked example in Stata.
* Change the folder below to the one that holds
* tracks.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "tracks.csv", varnames(1) clear

*** Step 1: describe [not run]
label define trackl 1 "Business" 2 "Arts" 3 "STEM"
encode track, generate(trackn) label(trackl)
tabulate trackn
tabstat math reading, by(trackn) statistics(n mean sd)

*** Step 2: the model, Business as the reference [not run]
mlogit trackn math reading, baseoutcome(1)
estimates store full
mlogit, rrr

*** Step 3: each predictor as a whole [not run]
quietly mlogit trackn reading, baseoutcome(1)
lrtest full
quietly mlogit trackn math, baseoutcome(1)
lrtest full

*** Step 4: relative risk ratios per ten points [not run]
generate math10 = math/10
generate read10 = reading/10
mlogit trackn math10 read10, baseoutcome(1) rrr

*** Step 5: the same model with Arts as the reference [not run]
mlogit trackn math reading, baseoutcome(2)

*** Step 6: predicted probabilities [not run]
quietly mlogit trackn math reading, baseoutcome(1)
margins, at(math = 60 reading = 50) at(math = 40 reading = 50)

*** Step 7: classification [not run]
predict p1 p2 p3, pr
generate likeliest = 1
replace likeliest = 2 if p2 > p1
replace likeliest = 3 if p3 > max(p1, p2)
tabulate trackn likeliest, row

*** Step 8: STEM against Business without the Arts students [not run]
generate stem = (trackn == 3)
logit stem math reading if trackn != 2
