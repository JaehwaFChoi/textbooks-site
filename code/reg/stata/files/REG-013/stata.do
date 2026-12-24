* REG-013 Mediation: the worked example in Stata.
* Change the folder below to the one that holds
* support.csv and homework.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "support.csv", varnames(1) clear

*** Describe [not run]
summarize support efficacy math
correlate support efficacy math

*** Step 1: the three regressions [not run]
regress math support
regress efficacy support
regress math support efficacy

*** Steps 2 and 3: the effects and the Sobel test [not run]
* sem uses n in place of the residual degrees of freedom, so its
* standard errors are a little smaller than those in the book.
sem (efficacy <- support) (math <- efficacy support)
estat teffects

*** Step 4: bootstrap the indirect effect [not run]
* The resamples are random: expect values close to the book.
program define indirect, rclass
    quietly regress efficacy support
    local a = _b[support]
    quietly regress math support efficacy
    return scalar ab = `a'*_b[efficacy]
end
bootstrap ab = r(ab), reps(5000) seed(2026): indirect
estat bootstrap, percentile

*** Example B: read the second file [not run]
import delimited using "homework.csv", varnames(1) clear

*** Example B: no total effect, two indirect paths [not run]
regress grade load
regress study load
regress grade load study
sem (study <- load) (grade <- study load)
estat teffects
