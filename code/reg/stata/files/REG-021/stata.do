* REG-021 Bayesian regression: the worked example in Stata.
* Change the folder below to the one that holds
* statscourse.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "statscourse.csv", varnames(1) clear

*** Step 1: least squares, the reference posterior [not run]
regress exam quant verbal
regress exam quant verbal if student <= 20

*** Step 1 and Example B: the posterior by MCMC, flat priors [not run]
* Results vary a little from the book because the draws are random.
bayes, prior({exam:quant verbal _cons}, flat) ///
    prior({sigma2}, jeffreys) ///
    burnin(2000) mcmcsize(18000) rseed(2026): ///
    regress exam quant verbal
bayesgraph diagnostics {exam:quant}
bayesstats ess
bayestest interval {exam:verbal}, lower(0)

*** Step 2: the agreeing and the skeptical prior [not run]
* The prior variance of the slope is on the scale of the error
* variance {sigma2}, as in the book: 0.05^2/64 times {sigma2}.
foreach center in 0.5 0.2 {
    bayes, prior({exam:quant}, ///
        normal(`center', 0.0000390625*{sigma2})) ///
        prior({exam:verbal _cons}, normal(0, 15625*{sigma2})) ///
        prior({sigma2}, igamma(3, 128)) rseed(2026): ///
        regress exam quant verbal
}

*** Step 5: Bayes factor from the BIC [not run]
quietly regress exam quant
quietly estat ic
matrix a = r(S)
quietly regress exam quant verbal
quietly estat ic
matrix b = r(S)
display "BF10 = " exp((a[1, 6] - b[1, 6])/2)
