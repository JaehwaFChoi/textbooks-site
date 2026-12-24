* REG-014 Causal inference: the worked example in Stata.
* Change the folder below to the one that holds
* roles.csv and lottery.csv.
version 19
cd "C:\textbook"

*** Data: read the file [not run]
import delimited using "roles.csv", varnames(1) clear

*** Part 2: which variables to control [not run]
correlate tutor prior hwdone score commend
regress score tutor
regress score tutor prior
regress score tutor prior hwdone
regress score tutor prior commend

*** Part 3: read the second file [not run]
import delimited using "lottery.csv", varnames(1) clear

*** Part 3: least squares and the first stage [not run]
regress score sessions prior
regress sessions invited prior
test invited
ttest prior, by(invited)

*** Part 3: two-stage least squares [not run]
* The small option gives the t tests and intervals of the book.
ivregress 2sls score prior (sessions = invited), small
estat firststage

*** Part 3: the Wald estimator [not run]
tabstat score sessions, by(invited) statistics(mean)
ivregress 2sls score (sessions = invited), small
