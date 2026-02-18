//STEP 1: DIRECTORY//

cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\DATA_MANAGEMENT1.txt",text replace


//STEP 2: NFL DATASET MANAGEMENT//

use 2026-01-16_gdf_nfl,clear

tab HNDwave

**2A: Rename variables**

capture rename HNDid HNDID

save, replace

destring HNDwave, replace

capture rename DilCorAvgConc NFL

save, replace

**2B: Create wide NFL variables for each wave**

use 2026-01-16_gdf_nfl,clear
save NFL_DATAW1W3W4,replace


use NFL_DATAW1W3W4,clear
keep if HNDwave==1
capture rename NFL NFLw1
save NFL_DATAW1, replace



use NFL_DATAW1W3W4,clear
keep if HNDwave==3
capture rename NFL NFLw3
save NFL_DATAW3, replace


use NFL_DATAW1W3W4,clear
keep if HNDwave==4
capture rename NFL NFLw4
save NFL_DATAW4, replace



**2C: Merge wave-specific wide NFL variables with long dataset**

use NFL_DATAW1W3W4,clear
capture drop _merge
sort HNDID
save, replace


use NFL_DATAW1,clear
capture drop _merge
sort HNDID
save, replace



use NFL_DATAW3,clear
capture drop _merge
sort HNDID
save, replace


use NFL_DATAW4,clear
capture drop _merge
sort HNDID
save, replace


use NFL_DATAW1W3W4,clear
merge HNDID using NFL_DATAW1
tab _merge
capture drop _merge
sort HNDID
save NFL_DATAW1W3W4_merge,replace
merge HNDID using NFL_DATAW3
tab _merge
capture drop _merge
sort HNDID
save, replace
merge HNDID using NFL_DATAW4
tab _merge
capture drop _merge
sort HNDID
save, replace

**2D: Loge transform NFL long and wide variables***

capture drop LnNFL
gen LnNFL=ln(NFL)
su LnNFL
histogram LnNFL
save, replace

capture drop LnNFLw1
gen LnNFLw1=ln(NFLw1)
su LnNFLw1
histogram LnNFLw1
save,replace


capture drop LnNFLw3
gen LnNFLw3=ln(NFLw3)
su LnNFLw3
histogram LnNFLw3
save,replace


capture drop LnNFLw4
gen LnNFLw4=ln(NFLw4)
su LnNFLw4
histogram LnNFLw4
save,replace



**2E: WIDE AGE variables, EMPIRICAL BAYES ESTIMATOR FOR ANNUAL RATE OF CHANGE IN LnNFL: MODEL with baseline age, sex, Race and Poverty status**

use NFL_DATAW1W3W4_merge,clear

keep if HNDwave==1
keep HNDID Age
rename Age Agew1NFL
save Agew1NFL, replace
sort HNDID
save, replace


use NFL_DATAW1W3W4_merge,clear

keep if HNDwave==3
keep HNDID Age
rename Age Agew3NFL
save Agew3NFL, replace
sort HNDID
save, replace



use NFL_DATAW1W3W4_merge,clear

keep if HNDwave==4
keep HNDID Age
rename Age Agew4NFL
save Agew4NFL, replace
sort HNDID
save, replace



use NFL_DATAW1W3W4_merge,clear
capture drop _merge
sort HNDID
save, replace
merge HNDID using Agew1NFL
tab _merge
capture drop _merge
sort HNDID
su Agew1NFL,det
histogram Agew1NFL
save, replace


use NFL_DATAW1W3W4_merge,clear
capture drop _merge
sort HNDID
save, replace
merge HNDID using Agew3NFL
tab _merge
capture drop _merge
sort HNDID
su Agew3NFL,det
histogram Agew3NFL
save, replace


use NFL_DATAW1W3W4_merge,clear
capture drop _merge
sort HNDID
save, replace
merge HNDID using Agew4NFL
tab _merge
capture drop _merge
sort HNDID
su Agew4NFL,det
histogram Agew4NFL
save, replace


capture drop timew1w3w4
gen timew1w3w4=Age-Agew1NFL
save, replace


capture drop Agew1NFLcenter
gen Agew1NFLcenter=Agew1NFL-50

save, replace


xtmixed LnNFL timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMELnNFL e_consLnNFL
predict  e_TIMELnNFL e_consLnNFL, reffects level(HNDID)

estat ic

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0LnNFL
gen bayes0LnNFL=      1.978816   + e_consLnNFL

corr bayes0LnNFL LnNFLw1 if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1LnNFL
gen bayes1LnNFL=     .0477386  + e_TIMELnNFL


save, replace


capture drop deltaLnNFLw1w4
gen deltaLnNFLw1w4=(LnNFLw4-LnNFLw1)/(Agew4NFL-Agew1NFL)

corr deltaLnNFLw1w4 bayes1LnNFL

save, replace



capture drop deltaLnNFLw1w3
gen deltaLnNFLw1w3=(LnNFLw3-LnNFLw1)/(Agew3NFL-Agew1NFL)

corr deltaLnNFLw1w3 bayes1LnNFL

save, replace



capture drop deltaLnNFLw3w4
gen deltaLnNFLw3w4=(LnNFLw4-LnNFLw3)/(Agew4NFL-Agew3NFL)

corr deltaLnNFLw3w4 bayes1LnNFL

save, replace


keep HNDID bayes*
save bayesLnNFL, replace

collapse (mean) bayes*, by(HNDID)

save bayesLnNFLcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use NFL_DATAW1W3W4_merge,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesLnNFLcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\DATA_MANAGEMENT2.txt",text replace



****************************************GENERATE WAVES 1, 3 AND 4 EXPOSURE AND COVARIATE FILES**************************

***STEP 1A: WAVE 1 DATA: Add w1 stubs**
use 2026-01-16_gdf_nfl
keep if HNDwave==1
save 2026-01-16_gdf_nfl_wave1,replace

use 2026-01-16_gdf_nfl_wave1,clear

describe
su

capture drop dup
duplicates tag HNDID, gen(dup)
tab dup



capture rename w1* *

save, replace

addstub EducationYr EducationHS WRATlett WRATword WRATtotal WRATgrade DOV Age SF01 NFL Plate BMI BPsitRsys BPsitRdia BPsitLsys BPsitLdia Albumin CRP HDL Chol HgbA1C Fasting RDW Folate B12  CigaretteCurr CokeCurr MarijCurr OpiateCurr CVhighChol CVaFib CVangina CVcad CVchf CVmi dxHTN dxDiabetes CES hei2010_total_score Energy_d1 Energy_d2 rxCholesterolemia GDF_conc allostatic_load, stub(w1)

save Wave1_HANDLSdata, replace

capture rename HNDid HNDID
sort HNDID

su w1*

save 2026-01-16_gdf_nfl_wave1, replace

**STEP 1B: WAVE 3 DATA: Add w3 stubs**

use 2026-01-16_gdf_nfl,clear

keep if HNDwave==3

save 2026-01-16_gdf_nfl_wave3, replace


use 2026-01-16_gdf_nfl_wave3,clear

describe
summarize

capture drop dup
duplicates tag HNDID, gen(dup)
tab dup



capture rename w3* *

save, replace

capture rename HNDid HNDID
sort HNDID

save Wave3_HANDLSdata, replace

addstub EducationYr EducationHS WRATlett WRATword WRATtotal WRATgrade DOV Age SF01 NFL Plate PSQC7 PSQC6 PSQC5 PSQC3 PSQC2 PSQC1 BMI BPsitRsys BPsitRdia BPsitLsys BPsitLdia Albumin CRP HDL Chol HgbA1C Fasting RDW Folate B12 VitDtotal25OHd3 CigaretteCurr CokeCurr MarijCurr OpiateCurr CVhighChol CVaFib CVangina CVcad CVchf CVmi dxHTN dxDiabetes CES hei2010_total_score Energy_d1 Energy_d2 rxCholesterolemia allostatic_load, stub(w3)


su w3*

save, replace

**STEP 2C: WAVE 4 DATA: Add w4 stubs**

use 2026-01-16_gdf_nfl
keep if HNDwave==4
save 2026-01-16_gdf_nfl_wave4,replace


use 2026-01-16_gdf_nfl_wave4, clear

describe 
summarize

capture rename HNDid HNDID
sort HNDID

capture drop dup
duplicates tag HNDID, gen(dup)
tab dup

keep if dup==0

save 2026-01-16_gdf_nfl_wave4undup,replace

capture rename w4* *

save, replace


addstub EducationYr EducationHS WRATlett WRATword WRATtotal WRATgrade DOV Age SF01 NFL Plate PSQIsleepDur PSQIsleepDis PSQIsleepLat PSQIdysfunc PSQIsleepEffic PSQIsleepQual PSQIsleepMeds PSQItotal PSQItotCat BMI BPsitRsys BPsitRdia BPsitLsys BPsitLdia Albumin CRP HDL Chol HgbA1C Fasting RDW Folate B12 VitDtotal25OHd3 CigaretteCurr CokeCurr MarijCurr OpiateCurr CVhighChol CVaFib CVangina CVcad CVchf CVmi dxHTN dxDiabetes CES hei2010_total_score Energy_d1 Energy_d2 rxCholesterolemia allostatic_load, stub(w4)





save Wave4_HANDLSdata, replace

su w4*

save, replace



capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\DATA_MANAGEMENT3.txt",text replace





***************************GENERATE LONGITUDINAL SLEEP VARIABLES HERE***************************************************

use  NFL_DATAW1W3W4_merge.dta,clear

************************Sleep duration***********************************

**tab PSQ4

**   Hours of |
**     actual |
**  sleep per |
**   night in |
** past month |      Freq.     Percent        Cum.
**------------+-----------------------------------
**         >7 |        219       13.86       13.86
**        6-7 |        527       33.35       47.22
**        5-6 |        523       33.10       80.32
**         <5 |        311       19.68      100.00
**------------+-----------------------------------
**      Total |      1,580      100.00


**tab PSQI04

**     PSQI04 |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |          1        0.05        0.05
**          1 |          6        0.31        0.36
**          2 |         33        1.72        2.08
**        2.5 |          4        0.21        2.29
**          3 |         81        4.22        6.51
**        3.5 |         16        0.83        7.35
**          4 |        251       13.08       20.43
**        4.5 |         34        1.77       22.20
**          5 |        340       17.72       39.92
**        5.5 |         44        2.29       42.21
**          6 |        407       21.21       63.42
**        6.5 |         48        2.50       65.92
**       6.75 |          1        0.05       65.97
**          7 |        310       16.15       82.13
**        7.5 |         18        0.94       83.06
**          8 |        237       12.35       95.41
**        8.5 |         12        0.63       96.04
**          9 |         41        2.14       98.18
**         10 |         24        1.25       99.43
**         11 |          2        0.10       99.53
**         12 |          6        0.31       99.84
**        500 |          1        0.05       99.90
**       1400 |          1        0.05       99.95
**       1800 |          1        0.05      100.00
**------------+-----------------------------------
**      Total |      1,919      100.00



su PSQC3 if HNDwave==3
tab PSQC3 if HNDwave==3
describe PSQC3

su PSQIsleepDur if HNDwave==4
tab PSQIsleepDur if HNDwave==4
describe PSQIsleepDur 


capture drop SleepDuration
gen SleepDuration=.
replace SleepDuration=PSQC3 if HNDwave==3
replace SleepDuration=PSQIsleepDur if HNDwave==4

label var SleepDuration "Sleep duration, categorical, waves 3 and 4"
label define SleepDuration 0 ">7" 1 "6-7" 2 "5-6" 3 "<5"
label var SleepDuration SleepDuration

tab SleepDuration

bysort HNDwave: su SleepDuration

corr SleepDuration PSQC3 

corr SleepDuration PSQIsleepDur

tab SleepDuration if HNDwave==3
tab SleepDuration if HNDwave==4

save, replace

*********************Sleep-related Daytime Dysfunction*****************************

**wave 3

tab PSQC7

**PSQ Daytime |
**dysfunction |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        672       42.99       42.99
**          1 |        561       35.89       78.89
**          2 |        271       17.34       96.23
**          3 |         59        3.77      100.00
**------------+-----------------------------------
**      Total |      1,563      100.00


**wave 4**


tab PSQIdysfunc

**PSQIdysfunc |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |      1,149       60.00       60.00
**          1 |        322       16.81       76.81
**          2 |        296       15.46       92.27
**          3 |        148        7.73      100.00
**------------+-----------------------------------
**      Total |      1,915      100.00




su PSQC7 if HNDwave==3
tab PSQC7 if HNDwave==3
describe PSQC7

su PSQIdysfunc if HNDwave==4
tab PSQIdysfunc if HNDwave==4
describe PSQIdysfunc 


capture drop DaytimeDysfunction
gen DaytimeDysfunction=.
replace DaytimeDysfunction=PSQC7 if HNDwave==3
replace DaytimeDysfunction=PSQIdysfunc if HNDwave==4



label var DaytimeDysfunction "Daytime Dysfunction, categorical, waves 3 and 4"
label define DaytimeDysfunction 0 "Good" 1 "Acceptable" 2 "Fair" 3 "Poor"
label var DaytimeDysfunction DaytimeDysfunction

tab DaytimeDysfunction

bysort HNDwave: su DaytimeDysfunction

corr DaytimeDysfunction PSQC7

corr DaytimeDysfunction PSQIdysfunc

tab DaytimeDysfunction if HNDwave==3
tab DaytimeDysfunction if HNDwave==4


save, replace


****************Sleep Disturbance*********************

**Wave 3**

tab PSQC5


**PSQ Sleep |
**disturbance |
**          s |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        155        9.92        9.92
**          1 |        903       57.77       67.69
**          2 |        441       28.21       95.91
**          3 |         64        4.09      100.00
**------------+-----------------------------------
**      Total |      1,563      100.00


**wave 4**


tab PSQIsleepDis


**PSQIsleepDi |
**          s |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        129        6.72        6.72
**          1 |      1,067       55.60       62.32
**          2 |        681       35.49       97.81
**          3 |         42        2.19      100.00
**------------+-----------------------------------
**      Total |      1,919      100.00

su PSQC5 if HNDwave==3
tab PSQC5 if HNDwave==3
describe PSQC5

su PSQIsleepDis if HNDwave==4
tab PSQIsleepDis if HNDwave==4
describe PSQIsleepDis 



capture drop SleepDisturbance
gen SleepDisturbance=.
replace SleepDisturbance=PSQC5 if HNDwave==3
replace SleepDisturbance=PSQIsleepDis if HNDwave==4



label var SleepDisturbance "Sleep Disturbance, categorical, waves 3 and 4"
label define SleepDisturbance 0 "Good" 1 "Acceptable" 2 "Fair" 3 "Poor"
label var SleepDisturbance SleepDisturbance

tab SleepDisturbance

bysort HNDwave: su SleepDisturbance

corr SleepDisturbance PSQC5

corr SleepDisturbance PSQIsleepDis

tab SleepDisturbance if HNDwave==3
tab SleepDisturbance if HNDwave==4


save, replace

**************SLEEP LATENCY******************

**Wave 3**

tab PSQC2

**  PSQ Sleep |
**    latency |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        294       18.63       18.63
**          1 |        502       31.81       50.44
**          2 |        396       25.10       75.54
**          3 |        386       24.46      100.00
**------------+-----------------------------------
**      Total |      1,578      100.00


**wave 4**


tab PSQIsleepLat

**PSQIsleepLa |
**          t |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        803       41.95       41.95
**          1 |        275       14.37       56.32
**          2 |        290       15.15       71.47
**          3 |        546       28.53      100.00
**------------+-----------------------------------
**      Total |      1,914      100.00




su PSQC2 if HNDwave==3
tab PSQC2 if HNDwave==3
describe PSQC2

su PSQIsleepLat if HNDwave==4
tab PSQIsleepLat if HNDwave==4
describe PSQIsleepLat 



capture drop SleepLatency
gen SleepLatency=.
replace SleepLatency=PSQC2 if HNDwave==3
replace SleepLatency=PSQIsleepLat if HNDwave==4



label var SleepLatency "Sleep Latency, categorical, waves 3 and 4"
label define SleepLatency 0 "Good" 1 "Acceptable" 2 "Fair" 3 "Poor"
label var SleepLatency SleepLatency

tab SleepLatency

bysort HNDwave: su SleepLatency

corr SleepLatency PSQC2

corr SleepLatency PSQIsleepLat

tab SleepLatency if HNDwave==3
tab SleepLatency if HNDwave==4


save, replace



*************SLEEP QUALITY*******************
**Wave 3**

tab PSQC1

**  PSQ Sleep |
**    quality |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        279       17.69       17.69
**          1 |        807       51.17       68.86
**          2 |        340       21.56       90.42
**          3 |        151        9.58      100.00
**------------+-----------------------------------
**      Total |      1,577      100.00



**wave 4**


tab PSQIsleepQual

**PSQIsleepQu |
**         al |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          0 |        467       24.34       24.34
**          1 |        756       39.40       63.73
**          2 |        446       23.24       86.97
**          3 |        250       13.03      100.00
**------------+-----------------------------------
**      Total |      1,919      100.00



su PSQC1 if HNDwave==3
tab PSQC1 if HNDwave==3
describe PSQC1

su PSQIsleepQual if HNDwave==4
tab PSQIsleepQual if HNDwave==4
describe PSQIsleepQual 



capture drop SleepQuality
gen SleepQuality=.
replace SleepQuality=PSQC1 if HNDwave==3
replace SleepQuality=PSQIsleepQual if HNDwave==4



label var SleepQuality "Sleep Quality, categorical, waves 3 and 4"
label define SleepQuality 0 "Good" 1 "Acceptable" 2 "Fair" 3 "Poor"
label var SleepQuality SleepQuality

tab SleepQuality

bysort HNDwave: su SleepQuality

corr SleepQuality PSQC1

corr SleepQuality PSQIsleepQual

tab SleepQuality if HNDwave==3
tab SleepQuality if HNDwave==4


save, replace



**STEP 5: MERGE SLEEP LONG FORMAT WITH WAVE 1 COVARIATES**

use  NFL_DATAW1W3W4_merge,clear
sort HNDID
capture drop _merge
save, replace


use Wave1_HANDLSdata,clear
sort HNDID
capture drop _merge
capture drop HNDwave
save Wave1_HANDLSdatasmall, replace


use  NFL_DATAW1W3W4_merge,clear
merge HNDID using Wave1_HANDLSdatasmall
save  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, replace

tab _merge


**     _merge |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          3 |      8,359      100.00      100.00
**------------+-----------------------------------
**      Total |      8,359      100.00



**STEP 8: MERGE WITH WAVE 3 HANDLS DATASET**

use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
capture drop _merge
sort HNDID
save, replace


use Wave3_HANDLSdata,clear
capture drop HNDwave
save Wave3_HANDLSdatasmall, replace
capture drop _merge
sort HNDID
save, replace

use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
merge HNDID using Wave3_HANDLSdatasmall
save, replace


tab HNDwave



**STEP 9: MERGE WITH WAVE 4 SLEEP DATASET**

use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
capture drop _merge
sort HNDID
save, replace


use Wave4_HANDLSdata,clear
capture drop HNDwave
save Wave4_HANDLSdatasmall, replace
capture drop _merge
sort HNDID
save, replace

use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
merge HNDID using Wave4_HANDLSdatasmall
save, replace


tab HNDwave


save, replace

**STEP 10: SPLIT LONG DATA WITH NEWLY CREATED VARIABLES INTO WAVES 3 AND 4 VARAIBLES, ADD STUBS**

use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,replace

keep if HNDwave==3
keep HNDID SleepDuration DaytimeDysfunction SleepDisturbance SleepLatency SleepQuality
save SLEEPVARIABLESw3small, replace
addstub SleepDuration-SleepQuality, stub(w3)
sort HNDID

save, replace


use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,replace

keep if HNDwave==4
keep HNDID SleepDuration DaytimeDysfunction SleepDisturbance SleepLatency SleepQuality
save SLEEPVARIABLESw4small, replace
addstub SleepDuration-SleepQuality, stub(w4)
sort HNDID

save, replace


**STEP 11: MERGE FINAL DATASET WITH THE NEW SMALL SLEEP DATASETS FOR WAVES 3 AND 4**


use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
capture drop _merge
sort HNDID
save, replace

merge HNDID using SLEEPVARIABLESw3small
tab _merge
capture drop _merge
sort HNDID
save, replace

merge HNDID using SLEEPVARIABLESw4small
tab _merge
capture drop _merge
sort HNDID
save, replace

keep if HNDwave==1 | HNDwave==3 | HNDwave==4


save, replace

**STEP 12: CREATE TIME VARIABLES**

**TIMEW3W4**

capture drop timew3w4
gen timew3w4=w4Age-w3Age
replace timew3w4=0 if HNDwave==3
replace timew3w4=. if HNDwave==1

save, replace

**TIMEW1W3**

capture drop timew1w3
gen timew1w3=w3Age-w1Age
replace timew1w3=0 if HNDwave==1
replace timew1w3=. if HNDwave==4


save, replace


**STEP 13: GENERATE AND MEAN CENTER EXPOSURES**

**MAIN EXPOSURE: NFL AT WAVE 3**

capture log Lnw3NFL
gen Lnw3NFL=ln(w3NFL)

su Lnw3NFL if HNDwave==3

capture drop Lnw3NFLcenter
gen Lnw3NFLcenter=Lnw3NFL- 2.173124

save, replace




**STEP 12: GENERATE AND MEAN CENTER MAIN COVARIATES**

**Demographics, w1 and w3**

**w1Age**
su w1Age if HNDwave==1
gen w1Agecenter48=w1Age-48

save, replace


**w3Age**
su w3Age if HNDwave==3
gen w3Agecenter53=w3Age-53

save, replace

**w1w3Agemean**

capture drop w1w3Agemean
gen w1w3Agemean=(w1Age+w3Age)/2

su w1w3Agemean if HNDwave==1

save, replace

capture drop w1w3Agemeancenter50
gen w1w3Agemeancenter50=w1w3Agemean-50

save, replace

**w1w3Agemeanbr**

capture drop w1w3Agemeanbr
gen w1w3Agemeanbr=.
replace w1w3Agemeanbr=0 if w1w3Agemean<50 & w1w3Agemean~=.
replace w1w3Agemeanbr=1 if w1w3Agemean>=50 & w1w3Agemean~=.

tab w1w3Agemeanbr if HNDwave==1
tab w1w3Agemeanbr if HNDwave==3


save, replace


**Vitamin D status, wave 3**

su w3VitDtotal25OH if HNDwave==1
histogram w3VitDtotal25OH if HNDwave==1


capture drop w3VitDtotal25OHcenter22
gen w3VitDtotal25OHcenter22=w3VitDtotal25OH-22


su w3VitDtotal25OHcenter22 if HNDwave==1
histogram w3VitDtotal25OHcenter22 if HNDwave==1

save, replace


**Sex, Race, PovStat**

tab1 Sex Race PovStat if HNDwave==1

save, replace

**Education**

tab w1EducationYr if HNDwave==1

capture drop w1edubr
gen w1edubr=.
replace w1edubr=1 if w1EducationYr<=8 & w1EducationYr~=.
replace w1edubr=2 if w1EducationYr>8 & w1EducationYr<=12
replace w1edubr=3 if w1EducationYr>12 & w1EducationYr~=.


tab w1edubr if HNDwave==1
tab w1edubr if HNDwave==3
tab w1edubr if HNDwave==4

save, replace


**WRAT total score**

su w1WRATtotal if HNDwave==1

capture drop w1WRATtotalcenter42
gen w1WRATtotalcenter42=w1WRATtotal-42

save, replace


**Lifestyle: smoking, drug use, healthy eating index, w1 and w3**

**Current Cigarette Smoking, w1 or w3**

tab1 w1CigaretteCurr w3CigaretteCurr if HNDwave==1 

capture drop w1w3currsmoke
gen w1w3currsmoke=.
replace w1w3currsmoke=1 if w1CigaretteCurr==1 | w3CigaretteCurr==1
replace w1w3currsmoke=0 if w1w3currsmoke~=1 & w1CigaretteCurr~=. & w3CigaretteCurr~=.


tab w1w3currsmoke if HNDwave==1



capture drop w1currsmoke
gen w1currsmoke=.
replace w1currsmoke=1 if w1CigaretteCurr==1
replace w1currsmoke=0 if w1currsmoke~=1 & w1CigaretteCurr~=.


tab w1currsmoke if HNDwave==1

capture drop w3currsmoke
gen w3currsmoke=.
replace w3currsmoke=1 if w3CigaretteCurr==1
replace w3currsmoke=0 if w3currsmoke~=1 & w3CigaretteCurr~=.


tab w3currsmoke if HNDwave==1

save, replace

**Current drug use, w1 or w3**

tab1 w1MarijCurr w1CokeCurr w1OpiateCurr if HNDwave==1
tab1 w3MarijCurr w3CokeCurr w3OpiateCurr if HNDwave==1


capture drop w1w3currdrugs
gen w1w3currdrugs=.
replace w1w3currdrugs=1 if w1MarijCurr==1 | w1CokeCurr==1 | w1OpiateCurr==1 | w3MarijCurr==1 | w3CokeCurr==1 | w3OpiateCurr==1
replace w1w3currdrugs=0 if w1w3currdrugs~=1 & w1MarijCurr~=. & w1CokeCurr~=. & w1OpiateCurr~=. & w3MarijCurr~=. & w3CokeCurr~=. & w3OpiateCurr~=.

tab w1w3currdrugs if HNDwave==1



capture drop w3currdrugs
gen w3currdrugs=.
replace w3currdrugs=1 if w3MarijCurr==1 | w3CokeCurr==1 | w3OpiateCurr==1
replace w3currdrugs=0 if w3currdrugs~=1 & w3MarijCurr~=. & w3CokeCurr~=. & w3OpiateCurr~=.

tab w3currdrugs if HNDwave==1


capture drop w1currdrugs
gen w1currdrugs=.
replace w1currdrugs=1 if w1MarijCurr==1 | w1CokeCurr==1 | w1OpiateCurr==1
replace w1currdrugs=0 if w1currdrugs~=1 & w1MarijCurr~=. & w1CokeCurr~=. & w1OpiateCurr~=.

tab w1currdrugs if HNDwave==1


save, replace

**Healthy Eating Index, mean of w1 and w3**


capture drop w1w3HEI
egen w1w3HEI= rowmean(w1hei2010_total_score w3hei2010_total_score)

su w1w3HEI if HNDwave==1

capture drop w1HEI
gen w1HEI=w1hei2010_total_score


capture drop w3HEI
gen w3HEI=w3hei2010_total_score

save, replace

su w1HEI if HNDwave==1
su w3HEI if HNDwave==1

save, replace

**Adiposity: BMI mean of w1 and w3**

capture drop w1w3BMI
egen w1w3BMI=rowmean(w1BMI w3BMI)

su w1w3BMI if HNDwave==1
su w1BMI if HNDwave==1
su w3BMI if HNDwave==1


save, replace

*******FOLATE, B-12 AND RDW************

********Wave 1***************


**Change Folate to SI units: ng/mL to nmols/L**


capture drop w1FolateSI
gen w1FolateSI=w1Folate*2.260

su w1FolateSI if HNDwave==1
 
**Change B-12 to SI units: pg/mL  to pmols/L**

capture drop w1B12SI
gen w1B12SI=w1B12*0.7380


su w1B12SI if HNDwave==1

save, replace

**RDW: no change: as %**

su w1RDW

********Wave 3***************


**Change Folate to SI units: ng/mL to nmols/L**


capture drop w3FolateSI
gen w3FolateSI=w3Folate*2.260

su w3FolateSI if HNDwave==1
 
**Change B-12 to SI units: pg/mL  to pmols/L**

capture drop w3B12SI
gen w3B12SI=w3B12*0.7380


su w3B12SI if HNDwave==1

save, replace

**RDW: no change: as %**

su w3RDW


save, replace 


**CES-D: mean of waves 1 and 3**

capture drop w1w3CESmean
egen w1w3CESmean=rowmean(w1CES w3CES)


su w1w3CESmean if HNDwave==1
su w1CES if HNDwave==1
su w3CES if HNDwave==1

save, replace


**Chronic conditions, w1 or w3**

**w1CVhighChol w1CVaFib w1CVangina w1CVcad w1CVchf w1CVmi w1dxHTN w1dxDiabetes
**w3CVhighChol w3CVaFib w3CVangina w3CVcad w3CVchf w3CVmi w3dxHTN w3dxDiabetes

//Dyslipidemia, w1 or w3: w1w3CVhighChol//

capture drop w1w3CVhighChol
gen w1w3CVhighChol=1 if w1CVhighChol==2 | w3CVhighChol==2
replace w1w3CVhighChol=0 if w1w3CVhighChol~=1 & w1CVhighChol~=. & w3CVhighChol~=.

tab w1w3CVhighChol
tab w1w3CVhighChol if HNDwave==1


tab w1CVhighChol
tab w1CVhighChol if HNDwave==1


tab w3CVhighChol
tab w3CVhighChol if HNDwave==1


save, replace

//Hypertension//

capture drop w1w3dxHTN
gen w1w3dxHTN=1 if w1dxHTN==2 | w3dxHTN==2
replace w1w3dxHTN=0 if w1w3dxHTN~=1 & w1dxHTN~=. & w3dxHTN~=.


tab w1w3dxHTN
tab w1w3dxHTN if HNDwave==1



tab w1dxHTN
tab w1dxHTN if HNDwave==1


tab w3dxHTN
tab w3dxHTN if HNDwave==1


save, replace


//Diabetes//

capture drop w1w3dxDiabetesbr
gen w1w3dxDiabetesbr=1 if w1dxDiabetes==2 | w3dxDiabetes==2
replace w1w3dxDiabetesbr=0 if w1w3dxDiabetesbr~=1 & w1dxDiabetes~=. & w3dxDiabetes~=.


capture drop w1dxDiabetesbr
gen w1dxDiabetesbr=1 if w1dxDiabetes==2 
replace w1dxDiabetesbr=0 if w1dxDiabetesbr~=1 & w1dxDiabetes~=. 


capture drop w3dxDiabetesbr
gen w3dxDiabetesbr=1 if w3dxDiabetes==2 
replace w3dxDiabetesbr=0 if w3dxDiabetesbr~=1 & w3dxDiabetes~=. 


tab w1w3dxDiabetesbr
tab w1w3dxDiabetesbr if HNDwave==1

tab w1dxDiabetesbr
tab w1dxDiabetesbr if HNDwave==1


tab w3dxDiabetesbr
tab w3dxDiabetesbr if HNDwave==1


save, replace




//Cardiovascular disease, w1 or w3: w1w3cvdbr///

capture drop w1w3cvdbr
gen w1w3cvdbr=.
replace w1w3cvdbr=1 if w1CVaFib==2 | w1CVangina==2 | w1CVcad==2 | w1CVchf==2 | w1CVmi==2 | w3CVaFib==2 | w3CVangina==2 | w3CVcad==2 | w3CVchf==2 | w3CVmi==2 //
replace w1w3cvdbr=0 if w1w3cvdbr~=1 & w1CVaFib~=. & w1CVangina~=. & w1CVcad~=. & w1CVchf~=. & w1CVmi~=. & w3CVaFib~=. & w3CVangina~=. & w3CVcad~=. & w3CVchf~=. & w3CVmi~=. 

tab w1w3cvdbr if HNDwave==1


capture drop w1cvdbr
gen w1cvdbr=.
replace w1cvdbr=1 if w1CVaFib==2 | w1CVangina==2 | w1CVcad==2 | w1CVchf==2 | w1CVmi==2 //
replace w1cvdbr=0 if w1cvdbr~=1 & w1CVaFib~=. & w1CVangina~=. & w1CVcad~=. & w1CVchf~=. & w1CVmi~=. 

tab w1cvdbr if HNDwave==1



capture drop w3cvdbr
gen w3cvdbr=.
replace w3cvdbr=1 if w3CVaFib==2 | w3CVangina==2 | w3CVcad==2 | w3CVchf==2 | w3CVmi==2 //
replace w3cvdbr=0 if w3cvdbr~=1 & w3CVaFib~=. & w3CVangina~=. & w3CVcad~=. & w3CVchf~=. & w3CVmi~=. 

tab w3cvdbr if HNDwave==1



save, replace




capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\DATA_MANAGEMENT4.txt",text replace


**STEP 13: SAMPLE SELECTION AND INVERSE MILLS RATIO**


//Participants with complete wave 1 data: N=3,720//

capture drop sample1a
gen sample1a=. 
replace sample1a=1 if w1Age~=.
replace sample1a=0 if sample1a~=1

tab sample1a
tab sample1a if HNDwave==1

**Method Output**

tab w1Age if HNDwave==1
su w1Age if HNDwave==1
tab Sex if HNDwave==1
tab Race if HNDwave==1
tab PovStat if HNDwave==1

save, replace

//Participants with complete wave 3 data: N=2,468//


capture drop sample1b
gen sample1b=. 
replace sample1b=1 if w3Age~=.
replace sample1b=0 if sample1b~=1

tab sample1b
tab sample1b if HNDwave==3

**Method Output**


tab w3Age if HNDwave==3 & sample1b==1
su w3Age if HNDwave==3 & sample1b==1
tab Sex if HNDwave==3 & sample1b==1
tab Race if HNDwave==3 & sample1b==1
tab PovStat if HNDwave==3 & sample1b==1





save, replace

//Participants with complete wave 4 data: N=2,171//

capture drop sample1c
gen sample1c=. 
replace sample1c=1 if w4Age~=.
replace sample1c=0 if sample1c~=1

tab sample1c
tab sample1c if HNDwave==4

save, replace

**Method Output**

tab w4Age if HNDwave==4 & sample1c==1
su w4Age if HNDwave==4 & sample1c==1
tab Sex if HNDwave==4 & sample1c==1
tab Race if HNDwave==4 & sample1c==1
tab PovStat if HNDwave==4 & sample1c==1

save, replace

//Participants with complete sleep data at wave 3: N=1,548//

su w3SleepDuration w3DaytimeDysfunction w3SleepDisturbance w3SleepLatency w3SleepQuality

capture drop sample2a
gen sample2a=.
replace sample2a=1 if w3SleepDuration~=. & w3DaytimeDysfunction~=. & w3SleepDisturbance~=. & w3SleepLatency~=. & w3SleepQuality~=.
replace sample2a=0 if sample2a~=1

tab sample2a
tab sample2a if HNDwave==3

save, replace 

//Participants with complete sleep data at wave 4: N=1,907//

su w4SleepDuration w4DaytimeDysfunction w4SleepDisturbance w4SleepLatency w4SleepQuality

capture drop sample2b
gen sample2b=.
replace sample2b=1 if w4SleepDuration~=. & w4DaytimeDysfunction~=. & w4SleepDisturbance~=. & w4SleepLatency~=. & w4SleepQuality~=.
replace sample2b=0 if sample2b~=1

tab sample2b
tab sample2b if HNDwave==4

save, replace

//Participants with complete sleep data waves 3 and 4: N=1,200//

capture drop sample2c
gen sample2c=.
replace sample2c=1 if sample2a==1 & sample2b==1
replace sample2c=0 if sample2c~=1

tab sample2c
tab sample2c if HNDwave==1

save, replace

//Participants with complete sleep data waves 3 OR 4: N=2,255//
capture drop sample2d
gen sample2d=.
replace sample2d=1 if sample2a==1 | sample2b==1
replace sample2d=0 if sample2d~=1

tab sample2d
tab sample2d if HNDwave==1

save, replace


//Participants with complete exposure data at waves 3: NFL//

**Lnw3NFL: N=709**

capture drop sample3a
gen sample3a=.
replace sample3a=1 if Lnw3NFL~=.
replace sample3a=0 if sample3a~=1

tab sample3a
tab sample3a if HNDwave==1


////Participants with complete exposure data at waves 3 OR 4: NFL//

capture drop Lnw4NFL
gen Lnw4NFL=ln(w4NFL)

capture drop sample3b
gen sample3b=.
replace sample3b=1 if Lnw3NFL~=. | Lnw4NFL~=.
replace sample3b=0 if sample3b~=1

tab sample3b
tab sample3b if HNDwave==1

save, replace


//Participants with complete other covariate data at waves 1 and 3//

**w3Age
**Sex
**Race
**PovStat
**w1edubr
**w1WRATtotal
**w3currsmoke
**w3currdrugs
**w3HEI
**w3BMI
**w3RDW
**w3FolateSI
**w3B12SI
**w3WaistSize
**w3CESmean
**w3CVhighChol
**w3dxHTN
**w3dxDiabetesbr
**w3cvdbr

**Basic socio-demographics at wave 3: N=2,468**

capture drop sample4a
gen sample4a=.
replace sample4a=1 if w3Age~=. & Sex~=. & Race~=. & PovStat~=.
replace sample4a=0 if sample4a~=1

tab sample4a
tab sample4a if HNDwave==1

save, replace


**All Other covariates at wave 3, N=1,659**

capture drop sample4b
gen sample4b=.
replace sample4b=1 if sample4a==1 & w1edubr~=. & w1WRATtotal~=. & w3currsmoke~=. & w3currdrugs~=. & w3HEI~=. & w3BMI~=. & w3VitDtotal25OHd3~=. & w3RDW~=. & w3FolateSI~=.  & w3B12SI~=. ///
& w3CES~=. & w3CVhighChol~=. & w3dxHTN~=. & w3dxDiabetesbr~=. & w3cvdbr~=.
replace sample4b=0 if sample4b~=1


tab sample4b
tab sample4b if HNDwave==1


**Supplement Output**


//backward elimination for LnNFL at wave 3: N=617//

reg Lnw3NFL w3Age Sex Race PovStat i.w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI  w3RDW w3FolateSI w3B12SI w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr if HNDwave==3


** Backward selected covariates:  N=704**

reg Lnw3NFL w3Age Sex Race w3BMI w3CES w3dxHTN w3dxDiabetesbr if HNDwave==3


*****Selected data with with complete selected covariates for the NFL --> SLEEP analysis: N= 2,113***

capture drop sample4c
gen sample4c=.
replace sample4c=1 if sample4a==1 & w3BMI~=. & w3HEI~=. & w3dxHTN~=. & w3dxDiabetesbr~=. & w3CES~=.  
replace sample4c=0 if sample4c~=1


tab sample4c
tab sample4c if HNDwave==1

save, replace

**Final sample for serum NFL analysis; sleep data at waves 3 OR 4: N=1,760**

capture drop sample_finalNFLSLEEP
gen sample_finalNFLSLEEP=.
replace sample_finalNFLSLEEP=1 if sample4b==1 & sample3a==1 & sample2d==1
replace sample_finalNFLSLEEP=0 if sample_finalNFLSLEEP~=1

tab sample_finalNFLSLEEP
tab sample_finalNFLSLEEP if HNDwave==3
tab sample_finalNFLSLEEP if HNDwave==3 | HNDwave==4



**Method Output**

logistic  sample_finalNFLSLEEP w3Age Sex Race PovStat if HNDwave==3


save, replace



******CREATE INVERSE MILLS RATIO FOR MAIN ANALYSIS*******
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
keep if HNDwave==1
save invmills_final, replace

xi:probit sample_finalNFLSLEEP w3Age Sex Race PovStat Race

capture drop p1
predict p1, xb

capture drop phi
capture drop caphi
capture drop invmills

gen phi=(1/sqrt(2*_pi))*exp(-(p1^2/2))

egen caphi=std(p1)

capture drop invmills
gen invmills=phi/caphi

save, replace


keep HNDID invmills
save, replace

sort HNDID
capture drop _merge
save, replace


*******************************MERGE INVERSE MILLS RATIOS WITH ORIGINAL DATASETS*******************
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
sort HNDID
capture drop _merge
save HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,replace


use invmills_final,clear
sort HNDID
capture drop _merge
save invmills_final,replace


use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear

merge HNDID using invmills_final
tab _merge
capture drop _merge
sort HNDID

save, replace


**Final sample for serum NFL analysis: v2 or v3; NfL and sleep data at v2;  sleep data at v2 or v3: N= 497 **

capture drop sample_finalSLEEPNFL
gen sample_finalSLEEPNFL=.
replace sample_finalSLEEPNFL=1 if sample4b==1 & sample3b==1 & sample2a==1 & sample_finalNFLSLEEP==1
replace sample_finalSLEEPNFL=0 if sample_finalSLEEPNFL~=1

tab sample_finalSLEEPNFL
tab sample_finalSLEEPNFL if HNDwave==3
tab sample_finalSLEEPNFL if HNDwave==3 | HNDwave==4



**Method Output**

logistic  sample_finalSLEEPNFL w3Age Sex Race PovStat if HNDwave==3


save, replace



******CREATE INVERSE MILLS RATIO FOR MAIN ANALYSIS*******
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
keep if HNDwave==1
save invmills_final2, replace

xi:probit sample_finalSLEEPNFL w3Age Sex Race PovStat Race

capture drop p2
predict p2, xb

capture drop phi2
capture drop caphi2
capture drop invmills2

gen phi2=(1/sqrt(2*_pi))*exp(-(p2^2/2))

egen caphi2=std(p2)

capture drop invmills2
gen invmills2=phi2/caphi2

save, replace


keep HNDID invmills2
save, replace

sort HNDID
capture drop _merge
save, replace


*******************************MERGE INVERSE MILLS RATIOS WITH ORIGINAL DATASETS*******************
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear
sort HNDID
capture drop _merge
save HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,replace

use invmills_final2,clear
sort HNDID
capture drop _merge
save invmills_final2,replace

use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP,clear

merge HNDID using invmills_final2
tab _merge
capture drop _merge
sort HNDID

save, replace





***LIST ALL w3 and fixed COVARIATES TO MODELS INCLUDING DIABETES, CVD AND CES-D

///////////ALL COVARIATES//////////////
**w3Age
**Sex
**Race
**PovStat
**w1edubr
**w1WRATtotal
**w3currsmoke
**w3currdrugs
**w3HEI
**w3BMI
**w3VitDtotal25OHd3
**w3FolateSI
**w3B12SI
**w3RDW
**w3CES
**w3CVhighChol
**w3dxHTN
**w3dxDiabetesbr
**w3cvdbr
**invmills

///////REDUCED SET COVARIATES////////////////
**w3Age
**Sex
**Race
**w3BMI



su w3Age w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills

tab1 w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills




su w3Age w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills if sample_finalNFLSLEEP==1

tab1 w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills if sample_finalNFLSLEEP==1


capture drop sample_final2
gen sample_final2=sample_finalNFLSLEEP


su w3Age w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills if sample_finalSLEEPNFL==1

tab1 w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills if sample_finalSLEEPNFL==1

capture drop sample_final
gen sample_final=sample_finalSLEEPNFL


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\DATA_MANAGEMENT5.txt",text replace


************DATA MANAGEMENT FOR THE NFL --> SLEEP AND SLEEP --> NFL ANALYSIS***********************

***CENTER CONTINUOUS VARIABLES INCLUDING EXPOSURES AND BASELINE SLEEP DURATION VARIABLES*************

**CENTER LNNFL: WAVES 1, 3 AND 4**


**WAVE 1**
capture drop Lnw1NFL
gen Lnw1NFL=ln(w1NFL)

su Lnw1NFL if HNDwave==1

capture drop Lnw1NFLcenter
gen Lnw1NFLcenter=Lnw1NFL-1.98066 


**WAVE 3**
capture drop Lnw3NFL
gen Lnw3NFL=ln(w3NFL)

su Lnw3NFL if HNDwave==3

capture drop Lnw3NFLcenter
gen Lnw3NFLcenter=Lnw3NFL- 2.173124 

**WAVE 4**
capture drop Lnw4NFL
gen Lnw4NFL=ln(w4NFL)

su Lnw4NFL if HNDwave==4

capture drop Lnw4NFLcenter
gen Lnw4NFLcenter=Lnw4NFL-  2.342472 


**RE-LN TRANSFORM V1 GDF15**

capture drop Lnw1GDF15
gen Lnw1GDF15=ln(w1GDF_conc)



**CENTER LNGDF-15: WAVE 1**
su Lnw1GDF15 if HNDwave==1

capture drop Lnw1GDF15center
gen Lnw1GDF15center=Lnw1GDF15- 6.557166 

**Generate Global SLEEP MEASURES -- LONGITUDINAL**
capture drop SleepGlobalscore
gen SleepGlobalscore=SleepDuration+DaytimeDysfunction+SleepDisturbance+SleepLatency+SleepQuality 

su SleepGlobalscore if HNDwave==3
su SleepGlobalscore if HNDwave==4

**Generate Global SLEEP MEASURES, W3 -- LONGITUDINAL**
capture drop w3SleepGlobalscore
gen w3SleepGlobalscore=w3SleepDuration+w3DaytimeDysfunction+w3SleepDisturbance+w3SleepLatency+w3SleepQuality 

su w3SleepGlobalscore if HNDwave==3

**Generate Global SLEEP MEASURES, W4 -- LONGITUDINAL**
capture drop w4SleepGlobalscore
gen w4SleepGlobalscore=w4SleepDuration+w4DaytimeDysfunction+w4SleepDisturbance+w4SleepLatency+w4SleepQuality 

su w4SleepGlobalscore if HNDwave==4

**CENTER W3 SLEEP MEASURES**
* Center variables at their sample means
foreach var in w3SleepDuration w3DaytimeDysfunction w3SleepDisturbance ///
               w3SleepLatency w3SleepQuality {

    quietly summarize `var' if !missing(`var') & HNDwave==3
    generate `var'center = `var' - r(mean)
    label variable `var'center "`var' centered at mean"
}


**w3Age**

su w3Age if HNDwave==1

capture drop w3Agecenter53
gen w3Agecenter53=w3Age-53

capture drop w3Agebr
gen w3Agebr=.
replace w3Agebr=0 if w3Age<=50 & w3Age~=.
replace w3Agebr=1 if w3Age>50 & w3Age~=.

tab w3Agebr if HNDwave==1

save, replace


**w1WRATtotal**

su w1WRATtotal if HNDwave==1

capture drop w1WRATtotalcenter42
gen w1WRATtotalcenter42=w1WRATtotal-42

save, replace

**w3HEI**

su w3HEI if HNDwave==1

capture drop w3HEIcenter46
gen w3HEIcenter46=w3HEI-46

save, replace


**w3BMI

su w3BMI if HNDwave==1

capture drop w3BMIcenter30
gen w3BMIcenter30=w3BMI-30


save, replace



**w3CES

su w3CES if HNDwave==1

capture drop w3CEScenter16
gen w3CEScenter16=w3CES-16

save, replace


**w3VitDtotal25OHd3**

su w3VitDtotal25OHd3 if HNDwave==1

capture drop w3VitDtotal25OHcenter22
gen w3VitDtotal25OHcenter22=w3VitDtotal25OH-22



**w3RDW**
su w3RDW if HNDwave==1

capture drop w3RDWcenter14
gen w3RDWcenter14=w3RDW-14


**w3FolateSI**

su w3FolateSI if HNDwave==1

capture drop w3FolateSIcenter34
gen w3FolateSIcenter34=w3FolateSI-34



**w3B12SI**
 
su w3B12SI if HNDwave==1

capture drop w3B12SIcenter354
gen w3B12SIcenter354=w3B12SI-354


save, replace



capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\FIGURE1.txt",text replace


**************************FIGURE 1: PARTICIPANT FLOWCHART****************


**Initial HANDLS cohort**
tab sample1a if HNDwave==1
tab w1Age if HNDwave==1 & sample1a==1
su w1Age if HNDwave==1 & sample1a==1
tab Sex if HNDwave==1 & sample1a==1
tab Race if HNDwave==1 & sample1a==1
tab PovStat if HNDwave==1 & sample1a==1


**Complete v2 data: baseline**

tab sample1b if HNDwave==3
tab w3Age if HNDwave==3 & sample1b==1
su w3Age if HNDwave==3 & sample1b==1
tab Sex if HNDwave==3 & sample1b==1
tab Race if HNDwave==3 & sample1b==1
tab PovStat if HNDwave==3 & sample1b==1

**Complete v2 data with v2 NFL: baseline**

tab sample3a if HNDwave==3
tab w3Age if HNDwave==3 & sample3a==1
su w3Age if HNDwave==3 & sample3a==1
tab Sex if HNDwave==3 & sample3a==1
tab Race if HNDwave==3 & sample3a==1
tab PovStat if HNDwave==3 & sample3a==1


**Complete v2 data with v2 NFL: baseline and v2 or v3 PSQI scores**

capture drop sample_outexp
gen sample_outexp=.
replace sample_outexp=1 if sample3a==1 & sample2d==1
replace sample_outexp=0 if sample_outexp~=1


tab sample_outexp if HNDwave==3
tab w3Age if HNDwave==3 & sample_outexp==1
su w3Age if HNDwave==3 & sample_outexp==1
tab Sex if HNDwave==3 & sample_outexp==1
tab Race if HNDwave==3 & sample_outexp==1
tab PovStat if HNDwave==3 & sample_outexp==1

**********Complete v2 or v3 data with PSQI scores available at v2 + v2 or v3 NfL + v2 NfL + v2 covariates: FINAL SAMPLE: PRIMARY ANALYSIS**
capture drop sample_final
gen sample_final=sample_finalSLEEPNFL


tab sample_final if HNDwave==3
tab w3Age if HNDwave==3 & sample_final==1
su w3Age if HNDwave==3 & sample_final==1
tab Sex if HNDwave==3 & sample_final==1
tab Race if HNDwave==3 & sample_final==1
tab PovStat if HNDwave==3 & sample_final==1

******************INTERACTION WITH GDF-15 ANALYSIS***********************

*********PRIMARY ANALYSIS WITH INTERACTIONS*************
capture drop sample_finalINT
gen sample_finalINT=.
replace sample_finalINT=1 if sample_final==1 & Lnw1GDF15~=.
replace sample_finalINT=0 if sample_finalINT~=1

tab sample_finalINT if HNDwave==3 
tab sample_finalINT if HNDwave==4


save, replace

capture log close

***********************************************************************************************************************************
capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE1.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 1**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear


//////////////Z-SCORING OF MAIN EXPOSURES AND OUTCOMES//////////////////////

capture drop zw3SleepGlobalScore
egen zw3SleepGlobalScore=std(w3SleepGlobalscore) if sample_final==1 

capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1

capture drop zLnw1GDF15
egen zLnw1GDF15=std(Lnw1GDF15) if sample_final==1

capture drop zSleepGlobalScore
egen zSleepGlobalScore=std(SleepGlobalscore) if sample_final==1

capture drop zLnNFL
egen zLnNFL=std(LnNFL) if sample_final==1


/////

///////SELECTED COVARIATES////////////////

**w3Age
**Sex
**Race
**PovStat
**w1edubr
**w1WRATtotal
**w3currsmoke
**w3currdrugs
**w3HEI
**w3BMI
**w3VitDtotal25OHd3
**w3FolateSI
**w3B12SI
**w3RDW
**w3CES
**w3CVhighChol
**w3dxHTN
**w3dxDiabetesbr
**w3cvdbr
**invmills


foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	su `x' if sample_final==1 & HNDwave==3
	
}


foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr   {
	tab1 `x' if sample_final==1 & HNDwave==3
	
}


foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	su `x' if sample_final==1 & HNDwave==3 & Sex==2
	
}


foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr   {
	tab1 `x' if sample_final==1 & HNDwave==3 & Sex==2
	
}


foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	su `x' if sample_final==1 & HNDwave==3 & Sex==1
	
}


foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr   {
	tab1 `x' if sample_final==1 & HNDwave==3 & Sex==1
	
}


foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	reg `x' Sex if sample_final==1 & HNDwave==3 
	
}


foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr  {
	tab `x' Sex if sample_final==1 & HNDwave==3, row col chi 
	
}



foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES ///
w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	su `x'  if sample_final==1 & HNDwave==3 & w3Agebr==0
	
}


foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr  {
	tab1 `x' if sample_final==1 & HNDwave==3 & w3Agebr==0
	
}

	foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	su `x'  if sample_final==1 & HNDwave==3 & w3Agebr==1
	
}


foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr   {
	tab1 `x' if sample_final==1 & HNDwave==3 &  w3Agebr==1
	
}
	
	

foreach x of varlist w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills LnNFL zLnNFL Lnw1NFL Lnw3NFL SleepGlobalscore zSleepGlobalScore   {
	reg `x' w3Agebr if sample_final==1 & HNDwave==3
}
	 
	



foreach x of varlist Sex Race PovStat w1edubr w3currsmoke w3currdrugs w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr  {
	tab `x' w3Agebr if sample_final==1 & HNDwave==3, row col chi
}
	 
	

	

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE2.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 2: MIXED-EFFECT LINEAR REGRESSION MODELS**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear


capture drop sexnum
gen sexnum=1 if Sex==2
replace sexnum=0 if Sex==1

capture drop racenum
gen racenum=1 if Race==2
replace racenum=0 if Race==1

capture drop povstatnum
gen povstatnum=1 if PovStat==2
replace povstatnum=0 if PovStat==1

capture drop w3CVhighCholnum
gen w3CVhighCholnum=1 if w3CVhighChol==2
replace w3CVhighCholnum=0 if w3CVhighChol==1


save, replace



/****************************************************************************************
FULL MIXED-EFFECTS MODEL SET (ALL INCLUDE timew3w4 INTERACTIONS)
Tables:
  (A) Table 4  : Sleep (zSleepGlobalScore)  -> NfL (zLnNFL)
  (B) Table S4 : NfL (zLnNFL)               -> Sleep (zSleepGlobalScore)

Design:
  - Long format, waves 3 & 4 only
  - Random intercept + random slope for time (timew3w4) at participant (HNDID)
  - time interactions included throughout:
      * exposure#timew3w4 (baseline vs change)
      * covariate#timew3w4 (time-varying adjustment pattern)
      * GDF15#timew3w4 and exposure#GDF15#timew3w4 (effect modification of slope)

Assumes variables already exist:
  timew3w4, zLnNFL, zSleepGlobalScore, zLnw1GDF15,
  w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI
  w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN
  w3dxDiabetesbr w3cvdbr invmills, plus sample_final==1
****************************************************************************************/

*---------------------------*
* 0) Load + analysis sample *
*---------------------------*
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear
keep if inlist(HNDwave,3,4) & sample_final==1

* Safety: time coded 0 at wave 3, >0 at wave 4 (already in your script)
assert timew3w4==0 if HNDwave==3

*---------------------------*
* 1) Covariate macros       *
*    (all time-interacted)  *
*---------------------------*

* Model 1: demo/SES (all interacted with timew3w4)
local M1_TIME ///
    c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4

* Model 2: + education/cognition + lifestyle (all time-interacted)
local M2_TIME ///
    $M1_TIME ///
    i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///

* Model 3: + clinical/labs + BMI + IMR (all time-interacted)
local M3_TIME ///
    $M2_TIME ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    c.w3CES##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///

*---------------------------*
* 2) Exposure specifications*
*    (always include time)  *
*---------------------------*

* Sleep -> NfL: exposure is zSleepGlobalScore
global EXP_SLEEP_TIME  c.zSleepGlobalScore##c.timew3w4

* NfL -> Sleep: exposure is zLnNFL
global EXP_NFL_TIME    c.zLnNFL##c.timew3w4

* GDF-15 term set (always time-interacted)
global GDF_TIME        c.zLnw1GDF15##c.timew3w4

* Effect-modification of exposure by GDF-15 INCLUDING slope modification
* (i.e., baseline interaction + interaction*TIME)
global INT_SLEEP_GDF_TIME  c.zSleepGlobalScore#c.zLnw1GDF15##c.timew3w4
global INT_NFL_GDF_TIME    c.zLnNFL#c.zLnw1GDF15##c.timew3w4

*---------------------------*
* 3) Random effects         *
*---------------------------*
global RE_SPEC  || HNDID: c.timew3w4, covariance(unstructured)
global VCE_SPEC 

*========================================================================================
* (A) TABLE 4: zSleepGlobalScore -> zLnNFL
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITHOUT GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepGlobalScore##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store T4_M1_noGDF

* Model 2
mixed zLnNFL c.zw3SleepGlobalScore##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 



margins, at(c.timew3w4=(0(1)8) zw3SleepGlobalScore=(-1(1)1)) 

marginsplot, ///
    recast(line) ///
    plot1opts(lcolor(forest_green) lpattern(solid) lwidth(thick)) ///
    plot2opts(lcolor(navy)         lpattern(solid) lwidth(thick)) ///
    plot3opts(lcolor(maroon)       lpattern(solid) lwidth(thick)) ///
    ci1opts(color(forest_green%50) lcolor(forest_green) lwidth(vthick)) ///
    ci2opts(color(navy%50)         lcolor(navy)         lwidth(vthick)) ///
    ci3opts(color(maroon%50)       lcolor(maroon)       lwidth(vthick)) ///
    legend( ///
        order(1 "Good sleep quality" ///
              2 "Medium sleep quality" ///
              3 "Poor sleep quality") ///
        cols(1) ///
        ring(0) pos(11) ///
        region(lcolor(none) fcolor(white)) ///
        symxsize(10) ///
        symysize(4) ///
        size(medsmall) ///
    ) ///
    ytitle("Predicted LnNFL, z-scored") ///
    xtitle("Time") ///
    graphregion(color(white)) ///
    plotregion(color(white))


graph save "FIGURE5.gph",replace 

	
est store T4_M2_noGDF

* Model 3
mixed zLnNFL c.zw3SleepGlobalScore##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITH GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepGlobalScore##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M1_GDF

* Model 2
mixed zLnNFL c.zw3SleepGlobalScore##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M2_GDF

* Model 3
mixed zLnNFL c.zw3SleepGlobalScore##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store T4_M3_GDF

*========================================================================================
* (B) TABLE S4:  zLnNFLz -> SleepGlobalScore 
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE S4 (zLnNFLz -> SleepGlobalScore) : Models WITHOUT GDF-15 interaction"


capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1


* Model 1
mixed  c.zSleepGlobalScore c.zLnw3NFL##c.timew3w4 /// 
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store TS4_M1_noGDF

* Model 2
mixed  zSleepGlobalScore  c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store TS4_M2_noGDF

* Model 3
mixed zSleepGlobalScore   c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE S4 (NfL -> Sleep) : Models WITH GDF-15 interaction"

* Model 1
mixed zSleepGlobalScore  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M1_GDF

* Model 2
mixed zSleepGlobalScore  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M2_GDF

* Model 3
mixed zSleepGlobalScore  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store TS4_M3_GDF


*========================================================================================
* Optional: display the exact coefficient names you'll pull into tables
*========================================================================================
di as txt "Coefficient guide for Table cells:"
di as txt "  Sleep->NfL baseline effect:              zSleepGlobalScore"
di as txt "  Sleep->NfL annual change effect:         zSleepGlobalScore#timew3w4"
di as txt "  Sleep->NfL GDF-15 effect modification:   zSleepGlobalScore#zLnw1GDF15"
di as txt "  Sleep->NfL GDF-15 x TIME modification:   zSleepGlobalScore#zLnw1GDF15#timew3w4"
di as txt "  NfL->Sleep baseline effect:              zLnNFL"
di as txt "  NfL->Sleep annual change effect:         zLnNFL#timew3w4"
di as txt "  NfL->Sleep GDF-15 effect modification:   zLnNFL#zLnw1GDF15"
di as txt "  NfL->Sleep GDF-15 x TIME modification:   zLnNFL#zLnw1GDF15#timew3w4"

capture log close



capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE2A.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 2A: MIXED-EFFECT LINEAR REGRESSION MODELS**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear

capture drop zSleepDuration
egen zSleepDuration=std(SleepDuration) if sample_final==1

capture drop zw3SleepDuration
egen zw3SleepDuration=std(w3SleepDuration) if sample_final==1


save, replace



/****************************************************************************************
FULL MIXED-EFFECTS MODEL SET (ALL INCLUDE timew3w4 INTERACTIONS)
Tables:
  (A) Table 4  : Sleep (zSleepDuration)  -> NfL (zLnNFL)
  (B) Table S4 : NfL (zLnNFL)               -> Sleep (zSleepDuration)

Design:
  - Long format, waves 3 & 4 only
  - Random intercept + random slope for time (timew3w4) at participant (HNDID)
  - time interactions included throughout:
      * exposure#timew3w4 (baseline vs change)
      * covariate#timew3w4 (time-varying adjustment pattern)
      * GDF15#timew3w4 and exposure#GDF15#timew3w4 (effect modification of slope)

Assumes variables already exist:
  timew3w4, zLnNFL, zSleepDuration, zLnw1GDF15,
  w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI
  w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN
  w3dxDiabetesbr w3cvdbr invmills, plus sample_final==1
****************************************************************************************/

*---------------------------*
* 0) Load + analysis sample *
*---------------------------*
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear
keep if inlist(HNDwave,3,4) & sample_final==1

* Safety: time coded 0 at wave 3, >0 at wave 4 (already in your script)
assert timew3w4==0 if HNDwave==3

*---------------------------*
* 1) Covariate macros       *
*    (all time-interacted)  *
*---------------------------*

* Model 1: demo/SES (all interacted with timew3w4)
local M1_TIME ///
    c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4

* Model 2: + education/cognition + lifestyle (all time-interacted)
local M2_TIME ///
    $M1_TIME ///
    i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///

* Model 3: + clinical/labs + BMI + IMR (all time-interacted)
local M3_TIME ///
    $M2_TIME ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    c.w3CES##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///

*---------------------------*
* 2) Exposure specifications*
*    (always include time)  *
*---------------------------*

* Sleep -> NfL: exposure is zSleepDuration
global EXP_SLEEP_TIME  c.zSleepDuration##c.timew3w4

* NfL -> Sleep: exposure is zLnNFL
global EXP_NFL_TIME    c.zLnNFL##c.timew3w4

* GDF-15 term set (always time-interacted)
global GDF_TIME        c.zLnw1GDF15##c.timew3w4

* Effect-modification of exposure by GDF-15 INCLUDING slope modification
* (i.e., baseline interaction + interaction*TIME)
global INT_SLEEP_GDF_TIME  c.zSleepDuration#c.zLnw1GDF15##c.timew3w4
global INT_NFL_GDF_TIME    c.zLnNFL#c.zLnw1GDF15##c.timew3w4

*---------------------------*
* 3) Random effects         *
*---------------------------*
global RE_SPEC  || HNDID: c.timew3w4, covariance(unstructured)
global VCE_SPEC 

*========================================================================================
* (A) TABLE 4: zSleepDuration -> zLnNFL
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITHOUT GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepDuration##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store T4_M1_noGDF

* Model 2
mixed zLnNFL c.zw3SleepDuration##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store T4_M2_noGDF

* Model 3
mixed zLnNFL c.zw3SleepDuration##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITH GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepDuration##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M1_GDF

* Model 2
mixed zLnNFL c.zw3SleepDuration##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M2_GDF

* Model 3
mixed zLnNFL c.zw3SleepDuration##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store T4_M3_GDF

*========================================================================================
* (B) TABLE S4:  zLnNFLz -> SleepDuration 
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE S4 (zLnNFLz -> SleepDuration) : Models WITHOUT GDF-15 interaction"


capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1


* Model 1
mixed  c.zSleepDuration c.zLnw3NFL##c.timew3w4 /// 
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store TS4_M1_noGDF

* Model 2
mixed  zSleepDuration  c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store TS4_M2_noGDF

* Model 3
mixed zSleepDuration   c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE S4 (NfL -> Sleep) : Models WITH GDF-15 interaction"

* Model 1
mixed zSleepDuration  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M1_GDF

* Model 2
mixed zSleepDuration  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M2_GDF

* Model 3
mixed zSleepDuration  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store TS4_M3_GDF


*========================================================================================
* Optional: display the exact coefficient names you'll pull into tables
*========================================================================================
di as txt "Coefficient guide for Table cells:"
di as txt "  Sleep->NfL baseline effect:              zSleepDuration"
di as txt "  Sleep->NfL annual change effect:         zSleepDuration#timew3w4"
di as txt "  Sleep->NfL GDF-15 effect modification:   zSleepDuration#zLnw1GDF15"
di as txt "  Sleep->NfL GDF-15 x TIME modification:   zSleepDuration#zLnw1GDF15#timew3w4"
di as txt "  NfL->Sleep baseline effect:              zLnNFL"
di as txt "  NfL->Sleep annual change effect:         zLnNFL#timew3w4"
di as txt "  NfL->Sleep GDF-15 effect modification:   zLnNFL#zLnw1GDF15"
di as txt "  NfL->Sleep GDF-15 x TIME modification:   zLnNFL#zLnw1GDF15#timew3w4"

capture log close

*****

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE2B.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 2B: MIXED-EFFECT LINEAR REGRESSION MODELS**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear

capture drop zSleepDisturbance
egen zSleepDisturbance=std(SleepDisturbance) if sample_final==1

capture drop zw3SleepDisturbance
egen zw3SleepDisturbance=std(w3SleepDisturbance) if sample_final==1


save, replace



/****************************************************************************************
FULL MIXED-EFFECTS MODEL SET (ALL INCLUDE timew3w4 INTERACTIONS)
Tables:
  (A) Table 4  : Sleep (zSleepDisturbance)  -> NfL (zLnNFL)
  (B) Table S4 : NfL (zLnNFL)               -> Sleep (zSleepDisturbance)

Design:
  - Long format, waves 3 & 4 only
  - Random intercept + random slope for time (timew3w4) at participant (HNDID)
  - time interactions included throughout:
      * exposure#timew3w4 (baseline vs change)
      * covariate#timew3w4 (time-varying adjustment pattern)
      * GDF15#timew3w4 and exposure#GDF15#timew3w4 (effect modification of slope)

Assumes variables already exist:
  timew3w4, zLnNFL, zSleepDisturbance, zLnw1GDF15,
  w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI
  w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN
  w3dxDiabetesbr w3cvdbr invmills, plus sample_final==1
****************************************************************************************/

*---------------------------*
* 0) Load + analysis sample *
*---------------------------*
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear
keep if inlist(HNDwave,3,4) & sample_final==1

* Safety: time coded 0 at wave 3, >0 at wave 4 (already in your script)
assert timew3w4==0 if HNDwave==3

*---------------------------*
* 1) Covariate macros       *
*    (all time-interacted)  *
*---------------------------*

* Model 1: demo/SES (all interacted with timew3w4)
local M1_TIME ///
    c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4

* Model 2: + education/cognition + lifestyle (all time-interacted)
local M2_TIME ///
    $M1_TIME ///
    i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///

* Model 3: + clinical/labs + BMI + IMR (all time-interacted)
local M3_TIME ///
    $M2_TIME ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    c.w3CES##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///

*---------------------------*
* 2) Exposure specifications*
*    (always include time)  *
*---------------------------*

* Sleep -> NfL: exposure is zSleepDisturbance
global EXP_SLEEP_TIME  c.zSleepDisturbance##c.timew3w4

* NfL -> Sleep: exposure is zLnNFL
global EXP_NFL_TIME    c.zLnNFL##c.timew3w4

* GDF-15 term set (always time-interacted)
global GDF_TIME        c.zLnw1GDF15##c.timew3w4

* Effect-modification of exposure by GDF-15 INCLUDING slope modification
* (i.e., baseline interaction + interaction*TIME)
global INT_SLEEP_GDF_TIME  c.zSleepDisturbance#c.zLnw1GDF15##c.timew3w4
global INT_NFL_GDF_TIME    c.zLnNFL#c.zLnw1GDF15##c.timew3w4

*---------------------------*
* 3) Random effects         *
*---------------------------*
global RE_SPEC  || HNDID: c.timew3w4, covariance(unstructured)
global VCE_SPEC 

*========================================================================================
* (A) TABLE 4: zSleepDisturbance -> zLnNFL
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITHOUT GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepDisturbance##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store T4_M1_noGDF

* Model 2
mixed zLnNFL c.zw3SleepDisturbance##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store T4_M2_noGDF

* Model 3
mixed zLnNFL c.zw3SleepDisturbance##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITH GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepDisturbance##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M1_GDF

* Model 2
mixed zLnNFL c.zw3SleepDisturbance##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M2_GDF

* Model 3
mixed zLnNFL c.zw3SleepDisturbance##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store T4_M3_GDF

*========================================================================================
* (B) TABLE S4:  zLnNFLz -> SleepDisturbance 
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE S4 (zLnNFLz -> SleepDisturbance) : Models WITHOUT GDF-15 interaction"


capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1


* Model 1
mixed  c.zSleepDisturbance c.zLnw3NFL##c.timew3w4 /// 
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store TS4_M1_noGDF

* Model 2
mixed  zSleepDisturbance  c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store TS4_M2_noGDF

* Model 3
mixed zSleepDisturbance   c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE S4 (NfL -> Sleep) : Models WITH GDF-15 interaction"

* Model 1
mixed zSleepDisturbance  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M1_GDF

* Model 2
mixed zSleepDisturbance  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M2_GDF

* Model 3
mixed zSleepDisturbance  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store TS4_M3_GDF


*========================================================================================
* Optional: display the exact coefficient names you'll pull into tables
*========================================================================================
di as txt "Coefficient guide for Table cells:"
di as txt "  Sleep->NfL baseline effect:              zSleepDisturbance"
di as txt "  Sleep->NfL annual change effect:         zSleepDisturbance#timew3w4"
di as txt "  Sleep->NfL GDF-15 effect modification:   zSleepDisturbance#zLnw1GDF15"
di as txt "  Sleep->NfL GDF-15 x TIME modification:   zSleepDisturbance#zLnw1GDF15#timew3w4"
di as txt "  NfL->Sleep baseline effect:              zLnNFL"
di as txt "  NfL->Sleep annual change effect:         zLnNFL#timew3w4"
di as txt "  NfL->Sleep GDF-15 effect modification:   zLnNFL#zLnw1GDF15"
di as txt "  NfL->Sleep GDF-15 x TIME modification:   zLnNFL#zLnw1GDF15#timew3w4"

capture log close


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE2C.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 2C: MIXED-EFFECT LINEAR REGRESSION MODELS**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear

capture drop zSleepLatency
egen zSleepLatency=std(SleepLatency) if sample_final==1

capture drop zw3SleepLatency
egen zw3SleepLatency=std(w3SleepLatency) if sample_final==1


save, replace



/****************************************************************************************
FULL MIXED-EFFECTS MODEL SET (ALL INCLUDE timew3w4 INTERACTIONS)
Tables:
  (A) Table 4  : Sleep (zSleepLatency)  -> NfL (zLnNFL)
  (B) Table S4 : NfL (zLnNFL)               -> Sleep (zSleepLatency)

Design:
  - Long format, waves 3 & 4 only
  - Random intercept + random slope for time (timew3w4) at participant (HNDID)
  - time interactions included throughout:
      * exposure#timew3w4 (baseline vs change)
      * covariate#timew3w4 (time-varying adjustment pattern)
      * GDF15#timew3w4 and exposure#GDF15#timew3w4 (effect modification of slope)

Assumes variables already exist:
  timew3w4, zLnNFL, zSleepLatency, zLnw1GDF15,
  w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI
  w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN
  w3dxDiabetesbr w3cvdbr invmills, plus sample_final==1
****************************************************************************************/

*---------------------------*
* 0) Load + analysis sample *
*---------------------------*
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear
keep if inlist(HNDwave,3,4) & sample_final==1

* Safety: time coded 0 at wave 3, >0 at wave 4 (already in your script)
assert timew3w4==0 if HNDwave==3

*---------------------------*
* 1) Covariate macros       *
*    (all time-interacted)  *
*---------------------------*

* Model 1: demo/SES (all interacted with timew3w4)
local M1_TIME ///
    c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4

* Model 2: + education/cognition + lifestyle (all time-interacted)
local M2_TIME ///
    $M1_TIME ///
    i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///

* Model 3: + clinical/labs + BMI + IMR (all time-interacted)
local M3_TIME ///
    $M2_TIME ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    c.w3CES##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///

*---------------------------*
* 2) Exposure specifications*
*    (always include time)  *
*---------------------------*

* Sleep -> NfL: exposure is zSleepLatency
global EXP_SLEEP_TIME  c.zSleepLatency##c.timew3w4

* NfL -> Sleep: exposure is zLnNFL
global EXP_NFL_TIME    c.zLnNFL##c.timew3w4

* GDF-15 term set (always time-interacted)
global GDF_TIME        c.zLnw1GDF15##c.timew3w4

* Effect-modification of exposure by GDF-15 INCLUDING slope modification
* (i.e., baseline interaction + interaction*TIME)
global INT_SLEEP_GDF_TIME  c.zSleepLatency#c.zLnw1GDF15##c.timew3w4
global INT_NFL_GDF_TIME    c.zLnNFL#c.zLnw1GDF15##c.timew3w4

*---------------------------*
* 3) Random effects         *
*---------------------------*
global RE_SPEC  || HNDID: c.timew3w4, covariance(unstructured)
global VCE_SPEC 

*========================================================================================
* (A) TABLE 4: zSleepLatency -> zLnNFL
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITHOUT GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepLatency##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(id) 
 
est store T4_M1_noGDF

* Model 2
mixed zLnNFL c.zw3SleepLatency##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store T4_M2_noGDF

* Model 3
mixed zLnNFL c.zw3SleepLatency##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITH GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepLatency##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M1_GDF

* Model 2
mixed zLnNFL c.zw3SleepLatency##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M2_GDF

* Model 3
mixed zLnNFL c.zw3SleepLatency##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store T4_M3_GDF

*========================================================================================
* (B) TABLE S4:  zLnNFLz -> SleepLatency 
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE S4 (zLnNFLz -> SleepLatency) : Models WITHOUT GDF-15 interaction"


capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1


* Model 1
mixed  c.zSleepLatency c.zLnw3NFL##c.timew3w4 /// 
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store TS4_M1_noGDF

* Model 2
mixed  zSleepLatency  c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store TS4_M2_noGDF

* Model 3
mixed zSleepLatency   c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE S4 (NfL -> Sleep) : Models WITH GDF-15 interaction"

* Model 1
mixed zSleepLatency  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M1_GDF

* Model 2
mixed zSleepLatency  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M2_GDF

* Model 3
mixed zSleepLatency  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store TS4_M3_GDF


*========================================================================================
* Optional: display the exact coefficient names you'll pull into tables
*========================================================================================
di as txt "Coefficient guide for Table cells:"
di as txt "  Sleep->NfL baseline effect:              zSleepLatency"
di as txt "  Sleep->NfL annual change effect:         zSleepLatency#timew3w4"
di as txt "  Sleep->NfL GDF-15 effect modification:   zSleepLatency#zLnw1GDF15"
di as txt "  Sleep->NfL GDF-15 x TIME modification:   zSleepLatency#zLnw1GDF15#timew3w4"
di as txt "  NfL->Sleep baseline effect:              zLnNFL"
di as txt "  NfL->Sleep annual change effect:         zLnNFL#timew3w4"
di as txt "  NfL->Sleep GDF-15 effect modification:   zLnNFL#zLnw1GDF15"
di as txt "  NfL->Sleep GDF-15 x TIME modification:   zLnNFL#zLnw1GDF15#timew3w4"

capture log close


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE2D.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 2D: MIXED-EFFECT LINEAR REGRESSION MODELS**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear

capture drop zSleepQuality
egen zSleepQuality=std(SleepQuality) if sample_final==1

capture drop zw3SleepQuality
egen zw3SleepQuality=std(w3SleepQuality) if sample_final==1


save, replace



/****************************************************************************************
FULL MIXED-EFFECTS MODEL SET (ALL INCLUDE timew3w4 INTERACTIONS)
Tables:
  (A) Table 4  : Sleep (zSleepQuality)  -> NfL (zLnNFL)
  (B) Table S4 : NfL (zLnNFL)               -> Sleep (zSleepQuality)

Design:
  - Long format, waves 3 & 4 only
  - Random intercept + random slope for time (timew3w4) at participant (HNDID)
  - time interactions included throughout:
      * exposure#timew3w4 (baseline vs change)
      * covariate#timew3w4 (time-varying adjustment pattern)
      * GDF15#timew3w4 and exposure#GDF15#timew3w4 (effect modification of slope)

Assumes variables already exist:
  timew3w4, zLnNFL, zSleepQuality, zLnw1GDF15,
  w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI
  w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN
  w3dxDiabetesbr w3cvdbr invmills, plus sample_final==1
****************************************************************************************/

*---------------------------*
* 0) Load + analysis sample *
*---------------------------*
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear
keep if inlist(HNDwave,3,4) & sample_final==1

* Safety: time coded 0 at wave 3, >0 at wave 4 (already in your script)
assert timew3w4==0 if HNDwave==3

*---------------------------*
* 1) Covariate macros       *
*    (all time-interacted)  *
*---------------------------*

* Model 1: demo/SES (all interacted with timew3w4)
local M1_TIME ///
    c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4

* Model 2: + education/cognition + lifestyle (all time-interacted)
local M2_TIME ///
    $M1_TIME ///
    i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///

* Model 3: + clinical/labs + BMI + IMR (all time-interacted)
local M3_TIME ///
    $M2_TIME ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    c.w3CES##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///

*---------------------------*
* 2) Exposure specifications*
*    (always include time)  *
*---------------------------*

* Sleep -> NfL: exposure is zSleepQuality
global EXP_SLEEP_TIME  c.zSleepQuality##c.timew3w4

* NfL -> Sleep: exposure is zLnNFL
global EXP_NFL_TIME    c.zLnNFL##c.timew3w4

* GDF-15 term set (always time-interacted)
global GDF_TIME        c.zLnw1GDF15##c.timew3w4

* Effect-modification of exposure by GDF-15 INCLUDING slope modification
* (i.e., baseline interaction + interaction*TIME)
global INT_SLEEP_GDF_TIME  c.zSleepQuality#c.zLnw1GDF15##c.timew3w4
global INT_NFL_GDF_TIME    c.zLnNFL#c.zLnw1GDF15##c.timew3w4

*---------------------------*
* 3) Random effects         *
*---------------------------*
global RE_SPEC  || HNDID: c.timew3w4, covariance(unstructured)
global VCE_SPEC 

*========================================================================================
* (A) TABLE 4: zSleepQuality -> zLnNFL
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITHOUT GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepQuality##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store T4_M1_noGDF

* Model 2
mixed zLnNFL c.zw3SleepQuality##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store T4_M2_noGDF

* Model 3
mixed zLnNFL c.zw3SleepQuality##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(un) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITH GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3SleepQuality##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M1_GDF

* Model 2
mixed zLnNFL c.zw3SleepQuality##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M2_GDF

* Model 3
mixed zLnNFL c.zw3SleepQuality##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(id)

est store T4_M3_GDF

*========================================================================================
* (B) TABLE S4:  zLnNFLz -> SleepQuality 
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE S4 (zLnNFLz -> SleepQuality) : Models WITHOUT GDF-15 interaction"


capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1


* Model 1
mixed  c.zSleepQuality c.zLnw3NFL##c.timew3w4 /// 
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store TS4_M1_noGDF

* Model 2
mixed  zSleepQuality  c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store TS4_M2_noGDF

* Model 3
mixed zSleepQuality   c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE S4 (NfL -> Sleep) : Models WITH GDF-15 interaction"

* Model 1
mixed zSleepQuality  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M1_GDF

* Model 2
mixed zSleepQuality  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M2_GDF

* Model 3
mixed zSleepQuality  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(id)

est store TS4_M3_GDF


*========================================================================================
* Optional: display the exact coefficient names you'll pull into tables
*========================================================================================
di as txt "Coefficient guide for Table cells:"
di as txt "  Sleep->NfL baseline effect:              zSleepQuality"
di as txt "  Sleep->NfL annual change effect:         zSleepQuality#timew3w4"
di as txt "  Sleep->NfL GDF-15 effect modification:   zSleepQuality#zLnw1GDF15"
di as txt "  Sleep->NfL GDF-15 x TIME modification:   zSleepQuality#zLnw1GDF15#timew3w4"
di as txt "  NfL->Sleep baseline effect:              zLnNFL"
di as txt "  NfL->Sleep annual change effect:         zLnNFL#timew3w4"
di as txt "  NfL->Sleep GDF-15 effect modification:   zLnNFL#zLnw1GDF15"
di as txt "  NfL->Sleep GDF-15 x TIME modification:   zLnNFL#zLnw1GDF15#timew3w4"

capture log close


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HANDLS\TABLE2E.txt",text replace


cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HANDLS\FINAL_DATA"


****************************TABLE 2E: MIXED-EFFECT LINEAR REGRESSION MODELS**************************************

use  HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear

capture drop zDaytimeDysfunction
egen zDaytimeDysfunction=std(DaytimeDysfunction) if sample_final==1

capture drop zw3DaytimeDysfunction
egen zw3DaytimeDysfunction=std(w3DaytimeDysfunction) if sample_final==1


save, replace



/****************************************************************************************
FULL MIXED-EFFECTS MODEL SET (ALL INCLUDE timew3w4 INTERACTIONS)
Tables:
  (A) Table 4  : Sleep (zDaytimeDysfunction)  -> NfL (zLnNFL)
  (B) Table S4 : NfL (zLnNFL)               -> Sleep (zDaytimeDysfunction)

Design:
  - Long format, waves 3 & 4 only
  - Random intercept + random slope for time (timew3w4) at participant (HNDID)
  - time interactions included throughout:
      * exposure#timew3w4 (baseline vs change)
      * covariate#timew3w4 (time-varying adjustment pattern)
      * GDF15#timew3w4 and exposure#GDF15#timew3w4 (effect modification of slope)

Assumes variables already exist:
  timew3w4, zLnNFL, zDaytimeDysfunction, zLnw1GDF15,
  w3Age Sex Race PovStat w1edubr w1WRATtotal w3currsmoke w3currdrugs w3HEI
  w3BMI w3VitDtotal25OHd3 w3FolateSI w3B12SI w3RDW w3CES w3CVhighChol w3dxHTN
  w3dxDiabetesbr w3cvdbr invmills, plus sample_final==1
****************************************************************************************/

*---------------------------*
* 0) Load + analysis sample *
*---------------------------*
use HANDLS_paper70_UKBPAPER32_NFLTOSLEEP, clear
keep if inlist(HNDwave,3,4) & sample_final==1

* Safety: time coded 0 at wave 3, >0 at wave 4 (already in your script)
assert timew3w4==0 if HNDwave==3

*---------------------------*
* 1) Covariate macros       *
*    (all time-interacted)  *
*---------------------------*

* Model 1: demo/SES (all interacted with timew3w4)
local M1_TIME ///
    c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4

* Model 2: + education/cognition + lifestyle (all time-interacted)
local M2_TIME ///
    $M1_TIME ///
    i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///

* Model 3: + clinical/labs + BMI + IMR (all time-interacted)
local M3_TIME ///
    $M2_TIME ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    c.w3CES##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///

*---------------------------*
* 2) Exposure specifications*
*    (always include time)  *
*---------------------------*

* Sleep -> NfL: exposure is zDaytimeDysfunction
global EXP_SLEEP_TIME  c.zDaytimeDysfunction##c.timew3w4

* NfL -> Sleep: exposure is zLnNFL
global EXP_NFL_TIME    c.zLnNFL##c.timew3w4

* GDF-15 term set (always time-interacted)
global GDF_TIME        c.zLnw1GDF15##c.timew3w4

* Effect-modification of exposure by GDF-15 INCLUDING slope modification
* (i.e., baseline interaction + interaction*TIME)
global INT_SLEEP_GDF_TIME  c.zDaytimeDysfunction#c.zLnw1GDF15##c.timew3w4
global INT_NFL_GDF_TIME    c.zLnNFL#c.zLnw1GDF15##c.timew3w4

*---------------------------*
* 3) Random effects         *
*---------------------------*
global RE_SPEC  || HNDID: c.timew3w4, covariance(unstructured)
global VCE_SPEC 

*========================================================================================
* (A) TABLE 4: zDaytimeDysfunction -> zLnNFL
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITHOUT GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3DaytimeDysfunction##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store T4_M1_noGDF

* Model 2
mixed zLnNFL c.zw3DaytimeDysfunction##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store T4_M2_noGDF

* Model 3
mixed zLnNFL c.zw3DaytimeDysfunction##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE 4 (Sleep -> NfL) : Models WITH GDF-15 interaction"

* Model 1
mixed zLnNFL c.zw3DaytimeDysfunction##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M1_GDF

* Model 2
mixed zLnNFL c.zw3DaytimeDysfunction##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store T4_M2_GDF

* Model 3
mixed zLnNFL c.zw3DaytimeDysfunction##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store T4_M3_GDF

*========================================================================================
* (B) TABLE S4:  zLnNFLz -> DaytimeDysfunction 
*========================================================================================

*--- WITHOUT GDF-15 interaction (but still adjust for time + covariate*time) ---*
di as txt "TABLE S4 (zLnNFLz -> DaytimeDysfunction) : Models WITHOUT GDF-15 interaction"


capture drop zLnw3NFL
egen zLnw3NFL=std(Lnw3NFL) if sample_final==1


* Model 1
mixed  c.zDaytimeDysfunction c.zLnw3NFL##c.timew3w4 /// 
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 
 
est store TS4_M1_noGDF

* Model 2
mixed  zDaytimeDysfunction  c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

	
est store TS4_M2_noGDF

* Model 3
mixed zDaytimeDysfunction   c.zLnw3NFL##c.timew3w4 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
    c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
	|| HNDID: c.timew3w4, covariance(unstructured) 
est store T4_M3_noGDF


*--- WITH GDF-15 interaction (main GDF + GDF*time + exposure#GDF + exposure#GDF*time) ---*
di as txt "TABLE S4 (NfL -> Sleep) : Models WITH GDF-15 interaction"

* Model 1
mixed zDaytimeDysfunction  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M1_GDF

* Model 2
mixed zDaytimeDysfunction  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured) 

est store TS4_M2_GDF

* Model 3
mixed zDaytimeDysfunction  c.zLnw3NFL##c.timew3w4##c.zLnw1GDF15 ///
c.w3Age##c.timew3w4 ///
    i.Sex##c.timew3w4 ///
    i.Race##c.timew3w4 ///
    i.PovStat##c.timew3w4 ///
	i.w1edubr##c.timew3w4 ///
    c.w1WRATtotal##c.timew3w4 ///
    i.w3currsmoke##c.timew3w4 ///
    i.w3currdrugs##c.timew3w4 ///
    c.w3HEI##c.timew3w4 ///
	c.w3BMI##c.timew3w4 ///
    c.w3VitDtotal25OHd3##c.timew3w4 ///
    c.w3FolateSI##c.timew3w4 ///
    c.w3B12SI##c.timew3w4 ///
    c.w3RDW##c.timew3w4 ///
    i.w3CVhighChol##c.timew3w4 ///
    i.w3dxHTN##c.timew3w4 ///
    i.w3dxDiabetesbr##c.timew3w4 ///
    i.w3cvdbr##c.timew3w4 ///
    c.invmills##c.timew3w4 ///
|| HNDID: c.timew3w4, covariance(unstructured)

est store TS4_M3_GDF


*========================================================================================
* Optional: display the exact coefficient names you'll pull into tables
*========================================================================================
di as txt "Coefficient guide for Table cells:"
di as txt "  Sleep->NfL baseline effect:              zDaytimeDysfunction"
di as txt "  Sleep->NfL annual change effect:         zDaytimeDysfunction#timew3w4"
di as txt "  Sleep->NfL GDF-15 effect modification:   zDaytimeDysfunction#zLnw1GDF15"
di as txt "  Sleep->NfL GDF-15 x TIME modification:   zDaytimeDysfunction#zLnw1GDF15#timew3w4"
di as txt "  NfL->Sleep baseline effect:              zLnNFL"
di as txt "  NfL->Sleep annual change effect:         zLnNFL#timew3w4"
di as txt "  NfL->Sleep GDF-15 effect modification:   zLnNFL#zLnw1GDF15"
di as txt "  NfL->Sleep GDF-15 x TIME modification:   zLnNFL#zLnw1GDF15#timew3w4"

capture log close

