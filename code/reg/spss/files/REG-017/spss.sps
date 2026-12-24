* Encoding: UTF-8.
* REG-017 Multinomial regression: the worked example in SPSS.
* Change the folder below to the one that holds
* tracks.csv.
CD 'C:\textbook'.

*** Data: read the file [PSPP].
GET DATA /TYPE=TXT /FILE='tracks.csv' /ARRANGEMENT=DELIMITED
  /DELIMITERS=',' /QUALIFIER='"' /FIRSTCASE=2
  /VARIABLES=student F3.0 math F2.0 reading F2.0 track A8.
EXECUTE.

*** Step 1: describe [PSPP; count_arts@Arts count_business@Business count_stem@STEM r_math_read@math].
RECODE track ('Business'=1) ('Arts'=2) ('STEM'=3) INTO trackn.
VALUE LABELS trackn 1 'Business' 2 'Arts' 3 'STEM'.
FREQUENCIES VARIABLES=trackn.
FORMATS math reading (F8.2).
MEANS TABLES=math reading BY trackn /CELLS=COUNT MEAN STDDEV.
CORRELATIONS /VARIABLES=math reading.

*** Steps 2, 3, 6 and 7: the model, Business as the reference [not run].
* LRT gives the likelihood-ratio test of each predictor. ESTPROB
* saves one probability per track, PREDCAT the likeliest track.
NOMREG trackn (BASE=FIRST ORDER=ASCENDING) WITH math reading
  /MODEL=math reading
  /INTERCEPT=INCLUDE
  /PRINT=CLASSTABLE FIT PARAMETER SUMMARY LRT CPS MFI IC
  /SAVE=ESTPROB(prob) PREDCAT(likeliest).

*** Step 4: relative risk ratios per ten points [not run].
COMPUTE math10 = math/10.
COMPUTE read10 = reading/10.
NOMREG trackn (BASE=FIRST ORDER=ASCENDING) WITH math10 read10
  /MODEL=math10 read10
  /INTERCEPT=INCLUDE
  /PRINT=PARAMETER.

*** Step 5: the same model with Arts as the reference [not run].
NOMREG trackn (BASE=2 ORDER=ASCENDING) WITH math reading
  /MODEL=math reading
  /INTERCEPT=INCLUDE
  /PRINT=PARAMETER.

*** Step 8: STEM against Business without the Arts students [PSPP; iia_math@math iia_se_math@math iia_read@reading].
COMPUTE stem = (trackn = 3).
SELECT IF (trackn <> 2).
FORMATS stem (F1.0).
LOGISTIC REGRESSION VARIABLES stem WITH math reading.
