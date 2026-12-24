* REG-018 The generalized linear model: the worked example in Stata.
* Change the folder below to the one that holds
* students.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "students.csv", varnames(1) clear

*** Describe [not run]
tabstat engage score absences, statistics(mean sd variance max)
tabulate mentor passed

*** Example A: normal distribution, identity link [not run]
* glm reports AIC divided by n; estat ic gives the usual AIC, which
* here does not count the residual variance as a parameter.
glm score engage mentor, family(gaussian) link(identity)
estat ic
regress score engage mentor

*** Example B: binomial distribution, logit link [not run]
glm passed engage mentor, family(binomial) link(logit)
glm, eform
estat ic

*** Example C: Poisson distribution, log link [not run]
glm absences engage mentor, family(poisson) link(log)
glm, eform
estat ic

*** Choosing the family: days absent with a normal distribution [not run]
glm absences engage mentor, family(gaussian) link(identity)
estat ic
