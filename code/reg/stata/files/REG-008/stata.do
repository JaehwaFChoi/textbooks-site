* REG-008 Bootstrap and robust regression: the worked example in Stata.
* Change the folder below to the one that holds
* tutoring.csv and attendance.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "tutoring.csv", varnames(1) clear

*** Example A, Step 1: the usual analysis [not run]
regress gain hours
predict e, residuals

*** Example A, Step 2: residual spread below and above the median [not run]
quietly summarize hours, detail
generate high = hours >= r(p50)
tabstat e, by(high) statistics(n sd)
rvfplot, yline(0)

*** Example A, Step 3: robust (HC3) standard error [not run]
regress gain hours, vce(hc3)

*** Example A, Step 4: the bootstrap and the jackknife [not run]
* The resamples are random: expect values close to the book, not
* equal to it.
bootstrap _b, reps(2000) seed(2026): regress gain hours
estat bootstrap, percentile
jackknife _b: regress gain hours

*** Example B: read the second file [not run]
import delimited using "attendance.csv", varnames(1) clear

*** Example B, Step 1: least squares [not run]
regress score absences
regress score absences if flag == 0

*** Example B, Step 2: the Huber M-estimate [not run]
* The command rreg adds biweight steps after the Huber steps, so its
* estimate is not the one in the book. This loop repeats weighted
* least squares with Huber weights only.
generate double w = 1
forvalues i = 1/100 {
    quietly regress score absences [aweight = w]
    capture drop u a
    quietly predict double u, residuals
    quietly summarize u, detail
    quietly generate double a = abs(u - r(p50))
    quietly summarize a, detail
    local s = r(p50)/0.6745
    quietly replace w = min(1, 1.345/abs(u/`s'))
}
display "constant " _b[_cons] ", slope " _b[absences] ", scale " `s'
