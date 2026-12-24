* REG-020 Nonlinear regression: the worked example in Stata.
* Change the folder below to the one that holds
* tutoring.csv and mastery.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "tutoring.csv", varnames(1) clear

*** Example A, Step 1: line, quadratic and cubic [not run]
regress score c.hours
regress score c.hours##c.hours
margins, dydx(hours) at(hours = (0 10 20 30))
regress score c.hours##c.hours##c.hours

*** Example A, Step 2: a transformation and a spline [not run]
generate loghours = ln(hours + 1)
regress score loghours
mkspline seg1 10 seg2 20 seg3 = hours
regress score seg1 seg2 seg3

*** Example A, Steps 3 and 4: the asymptotic curve and forecasts [not run]
nl (score = {a=83.9} - ({a} - {s=51.7})*exp(-{c=0.05}*hours))
nlcom (h60: _b[/a] - (_b[/a] - _b[/s])*exp(-60*_b[/c])) ///
    (h80: _b[/a] - (_b[/a] - _b[/s])*exp(-80*_b[/c]))

*** Example B: read the second file [not run]
import delimited using "mastery.csv", varnames(1) clear

*** Example B: the logistic curve [not run]
generate logit = ln(prop/(1 - prop))
regress logit week
nl (prop = {u=0.95}/(1 + exp(-{k=0.4}*(week - {t0=10}))))
