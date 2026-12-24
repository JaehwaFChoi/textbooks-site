* REG-012 Moderation and interaction: the worked example in Stata.
* Change the folder below to the one that holds
* anxiety.csv and tutoring.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "anxiety.csv", varnames(1) clear

*** Example A: describe and center [not run]
summarize study anxiety math
correlate study anxiety
quietly summarize study
generate x = study - r(mean)
quietly summarize anxiety
generate m = anxiety - r(mean)

*** Example A, Steps 1 to 3: additive, raw and centered models [not run]
regress math c.study c.anxiety
regress math c.study##c.anxiety
regress math c.x##c.m

*** Example A, Step 2: test of the product term [not run]
test c.x#c.m

*** Example A, Step 4: simple slopes [not run]
quietly summarize m
local s = r(sd)
quietly regress math c.x##c.m
margins, dydx(x) at(m = (-`s' 0 `s'))

*** Example A, Step 5: where the slope stops being significant [not run]
* Official Stata has no Johnson-Neyman command. Read the boundary
* from the slopes along the anxiety scale.
quietly regress math c.study##c.anxiety
margins, dydx(study) at(anxiety = (1(0.25)5))
marginsplot, yline(0)

*** Example A, Step 6: where the lines cross [not run]
nlcom -_b[anxiety]/_b[c.study#c.anxiety]

*** Example B: read the second file [not run]
import delimited using "tutoring.csv", varnames(1) clear

*** Example B: model, test and simple slopes [not run]
quietly summarize prior
generate x = prior - r(mean)
label define progl 1 "none" 2 "peer" 3 "online"
encode program, generate(prog) label(progl)
regress math c.x i.prog
regress math c.x##i.prog
testparm c.x#i.prog
margins prog, dydx(x)
