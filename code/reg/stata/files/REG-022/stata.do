* REG-022 Factor models: the worked example in Stata.
* Change the folder below to the one that holds
* survey.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "survey.csv", varnames(1) clear

*** Step 1: correlations [not run]
correlate sc1-sc4 ax1-ax4

*** Steps 2 and 3: two factors, varimax and promax [not run]
* ipf iterates the communalities, as principal axis factoring does.
factor sc1-sc4 ax1-ax4, ipf factors(2)
screeplot
rotate, varimax
rotate, promax(4)
estat common

*** Step 2: parallel analysis [not run]
* Eigenvalues of 1,000 random data sets of the same size.
preserve
set seed 2026
program define pa, rclass
    drop _all
    set obs 400
    forvalues j = 1/8 {
        generate z`j' = rnormal()
    }
    quietly correlate z1-z8
    matrix R = r(C)
    matrix symeigen V L = R
    return scalar e1 = L[1, 1]
    return scalar e2 = L[1, 2]
    return scalar e3 = L[1, 3]
end
simulate e1=r(e1) e2=r(e2) e3=r(e3), reps(1000): pa
tabstat e1 e2 e3, statistics(mean p95)
restore

*** Step 4: confirmatory models with two factors and with one [not run]
sem (SC -> sc1 sc2 sc3 sc4) (AX -> ax1 ax2 ax3 ax4), ///
    variance(SC@1 AX@1) standardized
estat gof, stats(all)
estat eqgof
estimates store two
sem (F -> sc1 sc2 sc3 sc4 ax1 ax2 ax3 ax4), ///
    variance(F@1) standardized
estat gof, stats(all)
lrtest two .

*** Step 5: reliability and factor scores [not run]
alpha sc1-sc4, item
alpha ax1-ax4, item
quietly factor sc1-sc4 ax1-ax4, ipf factors(2)
quietly rotate, promax(4)
predict fs1 fs2, regression

*** Step 6: regression on composites, factors and items [not run]
egen sc = rowmean(sc1-sc4)
egen ax = rowmean(ax1-ax4)
correlate sc ax math
regress math sc ax, beta
estat vif
regress math sc1-sc4 ax1-ax4
estat vif
sem (SC -> sc1 sc2 sc3 sc4) (AX -> ax1 ax2 ax3 ax4) ///
    (math <- SC AX), standardized
