* REG-019 Count regression: the worked example in Stata.
* Change the folder below to the one that holds
* absences.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "absences.csv", varnames(1) clear

*** Step 1: describe the outcome [not run]
summarize absences, detail
tabulate absences
tabstat days, by(program) statistics(n mean)

*** Step 2: Poisson model with an offset [not run]
poisson absences belonging program, exposure(days)
poisson, irr
estimates store pois
estat gof

*** Step 3: standard errors adjusted for overdispersion [not run]
generate logdays = ln(days)
glm absences belonging program, family(poisson) link(log) ///
    offset(logdays) scale(x2)

*** Steps 4 and 5: negative binomial model [not run]
* alpha in the output is the dispersion parameter of the book.
nbreg absences belonging program, exposure(days)
nbreg, irr
estimates store nb
estimates stats pois nb

*** Step 6: expected counts for a full year and half a year [not run]
margins, at(belonging = 4 program = (0 1) days = 180) ///
    at(belonging = 4 program = 0 days = 90)

*** Step 7: the same model without the offset [not run]
nbreg absences belonging program, irr
