
////////////////////////////////////DATA MANAGEMENT//////////////////////////////////////////

***STEP 0: DIRECTORY**

cd "D:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_paper31_VITAMINDSLEEP\DATA"



***STEP 1A: WAVE 1 DATA: Add w1 stubs**

use 2020-04-17_wave1,clear

describe
su

capture drop dup
duplicates tag HNDid, gen(dup)
tab dup



capture rename w1* *

save, replace

addstub DOV Age Education WRATgrade-rxHypercholesterolemia, stub(w1)

save Wave1_HANDLSdata, replace

capture rename HNDid HNDID
sort HNDID

su w1*

save, replace



**STEP 1B: WAVE 3 DATA: Add w3 stubs**

use 2020-04-17_wave3, clear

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

addstub DOV-PSQglobal, stub(w3)


su w3*

save, replace

**STEP 2C: WAVE 3 DATA: Add w4 stubs**

use 2020-04-17_wave4, clear

describe 
summarize

capture drop dup
duplicates tag HNDid, gen(dup)
tab dup

keep if dup==0

save 2020-04-17_wave4undup,replace

capture rename w4* *

save, replace

capture rename HNDid HNDID
sort HNDID

addstub DOV-PSQItotCat, stub(w4)


save Wave4_HANDLSdata, replace

su w4*

save, replace


**STEP 2: WAVE 3 AND 4 LONG FORMAT SLEEP VARIABLES**


use 2020-04-17_wave3, clear

keep  HNDID HNDwave DOV PSQ1-PSQglobal

save SLEEPVARIABLESw3long, replace

use 2020-04-17_wave4undup, clear

capture rename HNDid HNDID

save SLEEPVARIABLESw4long, replace


**STEP 3: APPEND WAVES 3 AND 4 

use SLEEPVARIABLESw3long,clear
append using SLEEPVARIABLESw4long

save SLEEPVARIABLESw3w4long, replace




**STEP 4: RE-CREATE MAIN OUTCOME VARIABLES IN LONG FORMAT**

use SLEEPVARIABLESw3w4long,replace

************************Sleep duration***********************************

tab PSQ4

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


tab PSQI04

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

**tab PSQC7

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

use SLEEPVARIABLESw3w4long,clear
sort HNDID
capture drop _merge
save, replace


use Wave1_HANDLSdata,clear
sort HNDID
capture drop _merge
capture drop HNDwave
save Wave1_HANDLSdatasmall, replace


use SLEEPVARIABLESw3w4long,clear
merge HNDID using Wave1_HANDLSdatasmall
save SLEEPVARIABLESw3w4long_W1, replace

tab _merge

**     _merge |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          2 |      1,022       18.05       18.05
**          3 |      4,639       81.95      100.00
**------------+-----------------------------------
**      Total |      5,661      100.00




**STEP 6: APPEND THIS DATASET WITH THE WAVE 1 DATASET**

use SLEEPVARIABLESw3w4long_W1,clear

append using Wave1_HANDLSdata

save HANDLS_paper31_VITAMINDSLEEP, replace

tab HNDwave


**    HNDwave |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |      3,720       44.50       44.50
**          3 |      2,468       29.53       74.03
**          4 |      2,171       25.97      100.00
**------------+-----------------------------------
**      Total |      8,359      100.00


save, replace

**STEP 6: MERGE WITH WAVE 3 DATASET**

use HANDLS_paper31_VITAMINDSLEEP,clear
capture drop _merge
sort HNDID
save, replace


use Wave3_HANDLSdata,clear
capture drop HNDwave
save Wave3_HANDLSdatasmall, replace
capture drop _merge
sort HNDID
save, replace

use HANDLS_paper31_VITAMINDSLEEP,clear
merge HNDID using Wave3_HANDLSdatasmall
save, replace


tab HNDwave


**    HNDwave |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |      3,720       44.50       44.50
**          3 |      2,468       29.53       74.03
**          4 |      2,171       25.97      100.00
**------------+-----------------------------------
**      Total |      8,359      100.00




**STEP 7: MERGE WITH WAVE 4 SLEEP DATASET**


use 2020-04-17_wave4, clear

capture rename HNDid HNDID

capture drop HNDwave

addstub DOV-PSQItotCat, stub(w4)

save SLEEPVARIABLESW4, replace
sort HNDID
save, replace


use HANDLS_paper31_VITAMINDSLEEP,clear
capture drop _merge
sort HNDID
save, replace

merge HNDID using SLEEPVARIABLESW4

tab _merge
tab HNDwave

save, replace

**STEP 8: SPLIT LONG DATA WITH NEWLY CREATED VARIABLES INTO WAVES 3 AND 4 VARAIBLES, ADD STUBS**

use SLEEPVARIABLESw3w4long,replace

keep if HNDwave==3
keep HNDID SleepDuration DaytimeDysfunction SleepDisturbance SleepLatency SleepQuality
save SLEEPVARIABLESw3small, replace
addstub SleepDuration-SleepQuality, stub(w3)
sort HNDID

save, replace


use SLEEPVARIABLESw3w4long,replace

keep if HNDwave==4
keep HNDID SleepDuration DaytimeDysfunction SleepDisturbance SleepLatency SleepQuality
save SLEEPVARIABLESw4small, replace
addstub SleepDuration-SleepQuality, stub(w4)
sort HNDID

save, replace


**STEP 9: MERGE FINAL DATASET WITH THE NEW SMALL SLEEP DATASETS FOR WAVES 3 AND 4**


use HANDLS_paper31_VITAMINDSLEEP,clear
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

**STEP 10: CREATE TIME VARIABLES**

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


**STEP 11: GENERATE AND MEAN CENTER EXPOSURES**

**Vitamin D status, wave 3**

su w3VitDtotal25OH if HNDwave==1
histogram w3VitDtotal25OH if HNDwave==1


capture drop w3VitDtotal25OHcenter22
gen w3VitDtotal25OHcenter22=w3VitDtotal25OH-22


su w3VitDtotal25OHcenter22 if HNDwave==1
histogram w3VitDtotal25OHcenter22 if HNDwave==1

save, replace

**Dietary vitamin D, wave 3**

capture drop w3VitaminD_diet
gen w3VitaminD_diet=(w3VitaminD_D2_D3__d1+w3VitaminD_D2_D3__d2)/2


su w3VitaminD_diet if HNDwave==1

capture drop w3VitaminD_dietcenter4
gen w3VitaminD_dietcenter4=w3VitaminD_diet-4


su w3VitaminD_dietcenter4 if HNDwave==1
histogram w3VitaminD_dietcenter4 if HNDwave==1

save, replace

**Supplemental vitamin D, wave 3**

su w3vitaminsup w3vitamind_daily w3vitamind_lengthdays w3vitamind_lengthprod if HNDwave==1

capture w3vitamind_lengthprodyears
gen w3vitamind_lengthprodyears=w3vitamind_lengthprod/365

save, replace

su w3vitamind_lengthprodyears if HNDwave==1 & w3vitamind_lengthprodyears~=0,det


**                 w3vitamind_lengthprodyears
**-------------------------------------------------------------
**      Percentiles      Smallest
** 1%     2.191781       .0722565
** 5%     15.34247       .7671233
**10%     33.31507        1.09589       Obs                 759
**25%     199.8904       1.265753       Sum of Wgt.         759
**
**50%      999.452                      Mean            6248.95
**                        Largest       Std. Dev.      59742.61
**75%     3287.671       101609.6
**90%         9000         150000       Variance       3.57e+09
**95%     19333.33       151233.3       Skewness       25.97509
**99%        54000        1618000       Kurtosis       699.8856


**0; <25th, 25th-50th, 50-75th, >75th, exclude outliars above 100000:

capture drop w3vitamind_lengthprodyearsbr
gen w3vitamind_lengthprodyearsbr=0 if w3vitamind_lengthprodyears==0
replace w3vitamind_lengthprodyearsbr=1 if w3vitamind_lengthprodyears>0 & w3vitamind_lengthprodyears<200
replace w3vitamind_lengthprodyearsbr=2 if w3vitamind_lengthprodyears>0 & w3vitamind_lengthprodyears>=200 & w3vitamind_lengthprodyears<1000
replace w3vitamind_lengthprodyearsbr=3 if w3vitamind_lengthprodyears>0 & w3vitamind_lengthprodyears>=1000 & w3vitamind_lengthprodyears<3300
replace w3vitamind_lengthprodyearsbr=4 if w3vitamind_lengthprodyears>0 & w3vitamind_lengthprodyears>=3300 & w3vitamind_lengthprodyears<100000

bysort  w3vitamind_lengthprodyearsbr: su w3vitamind_lengthprodyears if HNDwave==1

tab w3vitamind_lengthprodyearsbr if HNDwave==1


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

**Sex, Race, PovStat**

tab1 Sex Race PovStat if HNDwave==1

save, replace

**Education**

tab w1Education if HNDwave==1

capture drop w1edubr
gen w1edubr=.
replace w1edubr=1 if w1Education<=8 & w1Education~=.
replace w1edubr=2 if w1Education>8 & w1Education<=12
replace w1edubr=3 if w1Education>12 & w1Education~=.


tab w1edubr if HNDwave==1

save, replace


**WRAT total score**

su w1WRATtotal if HNDwave==1

capture drop w1WRATtotalcenter42
gen w1WRATtotalcenter42=w1WRATtotal-42

save, replace


**Season variable, w3**

capture drop w3season
gen w3season=quarter(w3DOV)

tab w3season if HNDwave==1



**Lifestyle: smoking, drug use, healthy eating index, w1 and w3**

**Current Cigarette Smoking, w1 or w3**

tab1 w1CigaretteStatus w3CigaretteStatus if HNDwave==1 

capture drop w1w3currsmoke
gen w1w3currsmoke=.
replace w1w3currsmoke=1 if w1CigaretteStatus==3 | w3CigaretteStatus==3
replace w1w3currsmoke=0 if w1w3currsmoke~=1 & w1CigaretteStatus~=. & w3CigaretteStatus~=.


tab w1w3currsmoke if HNDwave==1



capture drop w1currsmoke
gen w1currsmoke=.
replace w1currsmoke=1 if w1CigaretteStatus==3
replace w1currsmoke=0 if w1currsmoke~=1 & w1CigaretteStatus~=.


tab w1currsmoke if HNDwave==1

capture drop w3currsmoke
gen w3currsmoke=.
replace w3currsmoke=1 if w3CigaretteStatus==3
replace w3currsmoke=0 if w3currsmoke~=1 & w3CigaretteStatus~=.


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

**Adiposity: BMI and WC, mean of w1 and w3**

capture drop w1w3BMI
egen w1w3BMI=rowmean(w1BMI w3BMI)

su w1w3BMI if HNDwave==1
su w1BMI if HNDwave==1
su w3BMI if HNDwave==1


capture drop w1w3WaistSize
egen w1w3WaistSize=rowmean(w1WaistSize w3WaistSize)

su w1w3WaistSize if HNDwave==1 
su w1WaistSize if HNDwave==1
su w3WaistSize if HNDwave==1



save, replace

**Elevated Hcy index: mean of waves 1 and 3**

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

**Change Creatinine to SI units: mg/dL to micromols/L**


capture drop w1CreatinineSI
gen w1CreatinineSI=w1Creatinine/0.0113

su w1CreatinineSI

save, replace

**Change UricAcid to SI units: mg/dL to micromols/L**

capture drop w1UricAcidSI
gen w1UricAcidSI=w1UricAcid*1000/16.69


su w1UricAcidSI

save, replace


**RDW: no change: as %**

su w1RDW

save, replace


**MCH: no change: in pg**

su w1MCH

save, replace

**Alkaline phosphatase: U/L, no change

su w1ALP
 
save, replace 

************************Categorical elements of the index**********

//Folate//

capture drop w1invlnFolSI
gen w1invlnFolSI=-1*ln(w1FolateSI)

capture drop w1invlnFolSIbr
gen w1invlnFolSIbr=1 if w1invlnFolSI>=-2.83 & w1invlnFolSI~=.
replace w1invlnFolSIbr=0 if w1invlnFolSIbr~=1 & w1invlnFolSI~=.

tab w1invlnFolSIbr
bysort w1invlnFolSIbr: su w1Folate if HNDwave==1

save, replace

//Creatinine//

capture drop w1lnLBDSCRSI
gen w1lnLBDSCRSI=ln(w1CreatinineSI)

capture drop w1lnLBDSCRSIbr
gen w1lnLBDSCRSIbr=1 if w1lnLBDSCRSI>=4.481 & w1lnLBDSCRSI~=.
replace w1lnLBDSCRSIbr=0 if w1lnLBDSCRSIbr~=1 & w1lnLBDSCRSI~=.

tab w1lnLBDSCRSIbr
bysort w1lnLBDSCRSIbr: su w1Creatinine

save, replace

//Age//

capture drop w1Agebr
gen w1Agebr=1 if w1Age>=49 & w1Age~=.
replace w1Agebr=0 if w1Agebr~=1 & w1Age~=.

bysort w1Agebr: su w1Age

save, replace

//B12//

capture drop w1invlnLBDB12SI
gen w1invlnLBDB12SI=-1*ln(w1B12SI)

capture drop w1invlnLBDB12SIbr
gen w1invlnLBDB12SIbr=1 if w1invlnLBDB12SI>=-5.74 & w1invlnLBDB12SI~=.
replace w1invlnLBDB12SIbr=0 if w1invlnLBDB12SIbr~=1 & w1invlnLBDB12SI~=.

tab w1invlnLBDB12SIbr if HNDwave==1

bysort w1invlnLBDB12SIbr: su w1B12 if HNDwave==1

save, replace

//MCH//

capture drop w1lnLBXMCHSI
gen w1lnLBXMCHSI=ln(w1MCH)

capture drop w1lnLBXMCHSIbr
gen w1lnLBXMCHSIbr=1 if w1lnLBXMCHSI>=3.422 & w1lnLBXMCHSI~=.
replace w1lnLBXMCHSIbr=0 if w1lnLBXMCHSIbr~=1 & w1lnLBXMCHSI~=.

tab w1lnLBXMCHSIbr if HNDwave==1

bysort w1lnLBXMCHSIbr: su w1MCH if HNDwave==1

save, replace


//RDW//

capture drop w1lnLBXRDW
gen w1lnLBXRDW=ln(w1RDW)

capture drop w1lnLBXRDWbr
gen w1lnLBXRDWbr=1 if w1lnLBXRDW>=2.553 & w1lnLBXRDW~=.
replace w1lnLBXRDWbr=0 if w1lnLBXRDWbr~=1 & w1lnLBXRDW~=.

tab w1lnLBXRDWbr if HNDwave==1

bysort w1lnLBXRDWbr: su w1RDW if HNDwave==1

save, replace

//SUA//

capture drop w1lnLBDSUASI
gen w1lnLBDSUASI=ln(w1UricAcidSI)


capture drop w1lnLBDSUASIbr
gen w1lnLBDSUASIbr=1 if w1lnLBDSUASI>=5.826 & w1lnLBDSUASI~=.
replace w1lnLBDSUASIbr=0 if w1lnLBDSUASIbr~=1 & w1lnLBDSUASI~=.

tab w1lnLBDSUASIbr if HNDwave==1

bysort w1lnLBDSUASIbr: su w1UricAcidSI if HNDwave==1

save, replace

//ALP//

capture drop w1lnLBXPAPSI
gen w1lnLBXPAPSI=ln(w1ALP)


capture drop w1lnLBXSAPSIbr
gen w1lnLBXSAPSIbr=.
replace w1lnLBXSAPSIbr=1 if w1lnLBXPAPS>=4.356 & w1lnLBXPAPSI ~=.
replace w1lnLBXSAPSIbr=0 if w1lnLBXSAPSIbr~=1 & w1lnLBXPAPSI ~=.


tab w1lnLBXSAPSIbr if HNDwave==1

bysort w1lnLBXSAPSIbr: su w1ALP if HNDwave==1

save, replace

capture drop w1EIGHT_RISKFACTOR_HOPSI
gen w1EIGHT_RISKFACTOR_HOPSI=w1invlnFolSIbr+w1lnLBDSCRSIbr+w1Agebr+w1invlnLBDB12SIbr+w1lnLBXMCHSIbr+w1lnLBXRDWbr+w1lnLBDSUASIbr+w1lnLBXSAPSIbr

tab  w1EIGHT_RISKFACTOR_HOPSI if HNDwave==1

save, replace


*********Wave 3****************

**Change Folate to SI units: ng/mL to nmols/L**


capture drop w3FolateSI
gen w3FolateSI=w3Folate*2.260

su w3FolateSI if HNDwave==1
 
**Change B-12 to SI units: pg/mL  to pmols/L**

capture drop w3B12SI
gen w3B12SI=w3B12*0.7380


su w3B12SI if HNDwave==1

save, replace

**Change Creatinine to SI units: mg/dL to micromols/L**


capture drop w3CreatinineSI
gen w3CreatinineSI=w3Creatinine/0.0113

su w3CreatinineSI

save, replace

**Change UricAcid to SI units: mg/dL to micromols/L**

capture drop w3UricAcidSI
gen w3UricAcidSI=w3UricAcid*1000/16.69


su w3UricAcidSI

save, replace


**RDW: no change: as %**

su w3RDW

save, replace


**MCH: no change: in pg**

su w3MCH

save, replace

**Alkaline phosphatase: U/L, no change

su w3ALP
 
save, replace 

************************Categorical elements of the index**********

//Folate//

capture drop w3invlnFolSI
gen w3invlnFolSI=-1*ln(w3FolateSI)

capture drop w3invlnFolSIbr
gen w3invlnFolSIbr=1 if w3invlnFolSI>=-2.83 & w3invlnFolSI~=.
replace w3invlnFolSIbr=0 if w3invlnFolSIbr~=1 & w3invlnFolSI~=.

tab w3invlnFolSIbr
bysort w3invlnFolSIbr: su w3Folate if HNDwave==1

save, replace

//Creatinine//

capture drop w3lnLBDSCRSI
gen w3lnLBDSCRSI=ln(w3CreatinineSI)

capture drop w3lnLBDSCRSIbr
gen w3lnLBDSCRSIbr=1 if w3lnLBDSCRSI>=4.481 & w3lnLBDSCRSI~=.
replace w3lnLBDSCRSIbr=0 if w3lnLBDSCRSIbr~=1 & w3lnLBDSCRSI~=.

tab w3lnLBDSCRSIbr
bysort w3lnLBDSCRSIbr: su w3Creatinine

save, replace

//Age//

capture drop w3Agebr2
gen w3Agebr2=1 if w3Age>=49 & w3Age~=.
replace w3Agebr2=0 if w3Agebr2~=1 & w3Age~=.

bysort w3Agebr2: su w3Age

save, replace

//B12//

capture drop w3invlnLBDB12SI
gen w3invlnLBDB12SI=-1*ln(w3B12SI)

capture drop w3invlnLBDB12SIbr
gen w3invlnLBDB12SIbr=1 if w3invlnLBDB12SI>=-5.74 & w3invlnLBDB12SI~=.
replace w3invlnLBDB12SIbr=0 if w3invlnLBDB12SIbr~=1 & w3invlnLBDB12SI~=.

tab w3invlnLBDB12SIbr if HNDwave==1

bysort w3invlnLBDB12SIbr: su w3B12 if HNDwave==1

save, replace

//MCH//

capture drop w3lnLBXMCHSI
gen w3lnLBXMCHSI=ln(w3MCH)

capture drop w3lnLBXMCHSIbr
gen w3lnLBXMCHSIbr=1 if w3lnLBXMCHSI>=3.422 & w3lnLBXMCHSI~=.
replace w3lnLBXMCHSIbr=0 if w3lnLBXMCHSIbr~=1 & w3lnLBXMCHSI~=.

tab w3lnLBXMCHSIbr if HNDwave==1

bysort w3lnLBXMCHSIbr: su w3MCH if HNDwave==1

save, replace


//RDW//

capture drop w3lnLBXRDW
gen w3lnLBXRDW=ln(w3RDW)

capture drop w3lnLBXRDWbr
gen w3lnLBXRDWbr=1 if w3lnLBXRDW>=2.553 & w3lnLBXRDW~=.
replace w3lnLBXRDWbr=0 if w3lnLBXRDWbr~=1 & w3lnLBXRDW~=.

tab w3lnLBXRDWbr if HNDwave==1

bysort w3lnLBXRDWbr: su w3RDW if HNDwave==1

save, replace

//SUA//

capture drop w3lnLBDSUASI
gen w3lnLBDSUASI=ln(w3UricAcidSI)


capture drop w3lnLBDSUASIbr
gen w3lnLBDSUASIbr=1 if w3lnLBDSUASI>=5.826 & w3lnLBDSUASI~=.
replace w3lnLBDSUASIbr=0 if w3lnLBDSUASIbr~=1 & w3lnLBDSUASI~=.

tab w3lnLBDSUASIbr if HNDwave==1

bysort w3lnLBDSUASIbr: su w3UricAcidSI if HNDwave==1

save, replace

//ALP//

capture drop w3lnLBXPAPSI
gen w3lnLBXPAPSI=ln(w3ALP)


capture drop w3lnLBXSAPSIbr
gen w3lnLBXSAPSIbr=.
replace w3lnLBXSAPSIbr=1 if w3lnLBXPAPS>=4.356 & w3lnLBXPAPSI ~=.
replace w3lnLBXSAPSIbr=0 if w3lnLBXSAPSIbr~=1 & w3lnLBXPAPSI ~=.


tab w3lnLBXSAPSIbr if HNDwave==1

bysort w3lnLBXSAPSIbr: su w3ALP if HNDwave==1

save, replace

capture drop w3EIGHT_RISKFACTOR_HOPSI
gen w3EIGHT_RISKFACTOR_HOPSI=w3invlnFolSIbr+w3lnLBDSCRSIbr+w3Agebr2+w3invlnLBDB12SIbr+w3lnLBXMCHSIbr+w3lnLBXRDWbr+w3lnLBDSUASIbr+w3lnLBXSAPSIbr

tab  w3EIGHT_RISKFACTOR_HOPSI if HNDwave==1

save, replace

****Correlation and scatter in indices between waves 1 and 3**

corr w3EIGHT_RISKFACTOR_HOPSI w1EIGHT_RISKFACTOR_HOPSI if HNDwave==1

scatter w3EIGHT_RISKFACTOR_HOPSI w1EIGHT_RISKFACTOR_HOPSI if HNDwave==1


***Means of indices for waves 1 and 3**

capture drop w1w3EIGHT_RISKFACTOR_HOPSI
egen w1w3EIGHT_RISKFACTOR_HOPSI=rowmean(w1EIGHT_RISKFACTOR_HOPSI w3EIGHT_RISKFACTOR_HOPSI)

tab w1w3EIGHT_RISKFACTOR_HOPSI if HNDwave==1

save, replace

**Inflammatory composite Score: means of waves 1 and 3**

**Wave 1**
use  HANDLS_paper31_VITAMINDSLEEP,clear


keep if HNDwave==1
keep HNDID w1CRP w1Albumin w1Fe w1ESR

save Inflamm_markersw1, replace

pca w1CRP w1Albumin w1Fe w1ESR,factors(1)

capture drop w1ICS
predict w1ICS

save, replace



**Wave 3**
use  HANDLS_paper31_VITAMINDSLEEP,clear


keep if HNDwave==3
keep HNDID w3CRP w3Albumin w3Fe w3ESR


save Inflamm_markersw3, replace


pca w3CRP w3Albumin w3Fe w3ESR,factors(1)

capture drop w3ICS
predict w3ICS

save, replace

**Merge ICSs from both waves*

use Inflamm_markersw1,clear
sort HNDID
save, replace

use Inflamm_markersw3,clear
sort HNDID
save, replace

use Inflamm_markersw1,clear
merge HNDID using Inflamm_markersw3

save  Inflamm_markersw1w3, replace

keep HNDID w1ICS w3ICS

save Inflamm_markersw1w3small, replace

corr w1ICS w3ICS


**Merge ICS variables with original dataset**
use  HANDLS_paper31_VITAMINDSLEEP,clear
capture drop _merge
sort HNDID
save, replace

use Inflamm_markersw1w3small,clear
capture drop _merge
sort HNDID
save, replace

use  HANDLS_paper31_VITAMINDSLEEP,clear
merge HNDID using Inflamm_markersw1w3small

tab _merge
save, replace

**Means of ICS between waves 1 and 3**

capture drop w1w3ICS
egen w1w3ICS=rowmean(w1ICS w3ICS)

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




//Participants with complete exposure data at waves 3//

**Serum vitamin D: w3VitDtotal25OH: N=2,264**

capture drop sample3a
gen sample3a=.
replace sample3a=1 if w3VitDtotal25OH~=.
replace sample3a=0 if sample3a~=1

tab sample3a
tab sample3a if HNDwave==1


**Dietary vitamin D: N=2,141**

capture drop sample3b
gen sample3b=.
replace sample3b=1 if w3VitaminD_diet~=.
replace sample3b=0 if sample3b~=1

tab sample3b
tab sample3b if HNDwave==1



**Supplemental vitamin D: N=2,154**

capture drop sample3c
gen sample3c=.
replace sample3c=1 if w3vitamind_lengthprodyearsbr~=.
replace sample3c=0 if sample3c~=1

tab sample3c
tab sample3c if HNDwave==1

save, replace
//Participants with complete other covariate data at waves 1 and 3//

**w3Age
**Sex
**Race
**PovStat
**w1edubr
**w1WRATtotal
**w3season
**w3currsmoke
**w3currdrugs
**w3HEI
**w3BMI
**w3WaistSize
**w3EIGHT_RISKFACTOR_HOPSI
**w3ICS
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


**All Other covariates at wave 3, N=1,548**

capture drop sample4b
gen sample4b=.
replace sample4b=1 if sample4a==1 & w1edubr~=. & w1WRATtotal~=. & w3season~=. & w3currsmoke~=. & w3currdrugs~=. & w3HEI~=. & w3BMI~=. & w3WaistSize~=. & w3EIGHT_RISKFACTOR_HOPSI~=. & w3ICS~=. & w3CES~=. & w3CVhighChol~=. & w3dxHTN~=. & w3dxDiabetesbr~=. & w3cvdbr~=.
replace sample4b=0 if sample4b~=1


tab sample4b
tab sample4b if HNDwave==1

**Supplement Output**


//backward elimination for vitamin D status at wave 3//

reg w3VitDtotal25OH w3Age Sex Race PovStat i.w1edubr w1WRATtotal i.w3season w3currsmoke w3currdrugs w3HEI w3BMI w3WaistSize w3EIGHT_RISKFACTOR_HOPSI w3ICS w3CES w3CVhighChol w3dxHTN  w3dxDiabetesbr w3cvdbr if HNDwave==3

**Exclude i.w1edubr w1WRATtotal w3currsmoke w3currdrugs w3BMI w3WaistSize w3dxHTN  w3dxDiabetesbr w3cvdbr

reg w3VitDtotal25OH w3Age Sex Race PovStat i.w3season w3HEI w3EIGHT_RISKFACTOR_HOPSI w3ICS w3CES w3CVhighChol if HNDwave==3

**Selected covariates: i.w3season w3HEI w3EIGHT_RISKFACTOR_HOPSI w3ICS w3CES w3CVhighChol, N=1,968**

capture drop sample4c
gen sample4c=.
replace sample4c=1 if sample4a==1 & w3season~=. & w3HEI~=. & w3EIGHT_RISKFACTOR_HOPSI~=. & w3ICS~=. & w3CES~=. & w3CVhighChol~=. 
replace sample4c=0 if sample4c~=1


tab sample4c
tab sample4c if HNDwave==1

save, replace

**Additional vitamin D-related covariates, N=1,959***

capture drop sample4d
gen sample4d=.
replace sample4d=1 if sample4c==1 & w3vitamind_daily~=. & w3vitamind_lengthprodyears~=.
replace sample4d=0 if sample4d~=1 

tab sample4d
tab sample4d if HNDwave==1

save, replace


**Final sample for serum vitamin D analysis; sleep data at waves 3 and 4: N=1,067**

capture drop sample_finalserumD
gen sample_finalserumD=.
replace sample_finalserumD=1 if sample4d==1 & sample3a==1 & sample2c==1
replace sample_finalserumD=0 if sample_finalserumD~=1

tab sample_finalserumD
tab sample_finalserumD if HNDwave==3
tab sample_finalserumD if HNDwave==3 | HNDwave==4

**Method Output**

logistic  sample_finalserumD w3Age Sex Race PovStat if HNDwave==3


save, replace

**Final sample for serum vitamin D analysis; sleep data at waves 3 OR 4: N=1,760**


capture drop sample_finalserumDsens
gen sample_finalserumDsens=.
replace sample_finalserumDsens=1 if sample4d==1 & sample3a==1 & sample2d==1
replace sample_finalserumDsens=0 if sample_finalserumDsens~=1

tab sample_finalserumDsens
tab sample_finalserumDsens if HNDwave==3
tab sample_finalserumDsens if HNDwave==3 | HNDwave==4

**Method Output**

logistic  sample_finalserumDsens w3Age Sex Race PovStat if HNDwave==3


save, replace


save, replace




******CREATE INVERSE MILLS RATIO FOR MAIN ANALYSIS*******

keep if HNDwave==1
save invmills_final, replace

xi:probit sample_finalserumD w3Age Sex Race PovStat Race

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

****************CREATE INVERSE MILLS RATIO FOR SECONDARY ANALYSIS****************


use HANDLS_paper31_VITAMINDSLEEP,clear

keep if HNDwave==1
save invmills_finalsens, replace

xi:probit sample_finalserumDsens w3Age Sex Race PovStat Race

capture drop p1
predict p1, xb

capture drop phi
capture drop caphi
capture drop invmillssens

gen phi=(1/sqrt(2*_pi))*exp(-(p1^2/2))

egen caphi=std(p1)

capture drop invmillssens
gen invmillssens=phi/caphi

save, replace


keep HNDID invmillssens
save, replace

sort HNDID
capture drop _merge
save, replace

*******************************MERGE INVERSE MILLS RATIOS WITH ORIGINAL DATASETS*******************


use HANDLS_paper31_VITAMINDSLEEP,clear

capture drop _merge
sort HNDID
save, replace

merge HNDID using invmills_final
tab _merge
capture drop _merge
sort HNDID

merge HNDID using invmills_finalsens
save, replace




***LIST ALL w3 and fixed COVARIATES TO MODELS INCLUDING DIABETES, CVD AND CES-D

///////////ALL COVARIATES//////////////
**w3Age
**Sex
**Race
**PovStat
**w1edubr
**w1WRATtotal
**w3season
**w3currsmoke
**w3currdrugs
**w3HEI
**w3BMI
**w3WaistSize
**w3EIGHT_RISKFACTOR_HOPSI
**w3ICS
**w3CES
**w3CVhighChol
**w3dxHTN
**w3dxDiabetesbr
**w3cvdbr
**invmills

///////SELECTED COVARIATES////////////////
**w3Age
**Sex
**Race
**PovStat
**w3season
**w3HEI
**w3EIGHT_RISKFACTOR_HOPSI
**w3ICS
**w3CES
**w3CVhighChol
**invmills


su w3Age Sex Race PovStat w1edubr w1WRATtotal w3season w3currsmoke w3currdrugs w3HEI w3BMI w3WaistSize w3EIGHT_RISKFACTOR_HOPSI w3ICS w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills

tab1 w3Age Sex Race PovStat w1edubr w1WRATtotal w3season w3currsmoke w3currdrugs w3HEI w3BMI w3WaistSize w3EIGHT_RISKFACTOR_HOPSI w3ICS w3CES w3CVhighChol w3dxHTN w3dxDiabetesbr w3cvdbr invmills

***CENTER CONTINUOUS VARIABLES INCLUDING EXPOSURES*************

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

**w3WaistSize

su w3WaistSize if HNDwave==1

capture drop w3WaistSizecenter103
gen w3WaistSizecenter103=w3WaistSize-103

save, replace


**w3EIGHT_RISKFACTOR_HOPSI

su w3EIGHT_RISKFACTOR_HOPSI if HNDwave==1

capture drop w3EIGHT_RISKFACTOR_HOPSIcenter4
gen w3EIGHT_RISKFACTOR_HOPSIcenter4=w3EIGHT_RISKFACTOR_HOPSI-4

save, replace

**w3ICS

su w3ICS if HNDwave==1

**no need to center**


**w3CES

su w3CES if HNDwave==1

capture drop w3CEScenter16
gen w3CEScenter16=w3CES-16

save, replace


**w3VitDtotal25OH**

su w3VitDtotal25OH if HNDwave==1

capture drop w3VitDtotal25OHcenter22
gen w3VitDtotal25OHcenter22=w3VitDtotal25OH-22

save, replace

**w3VitaminD_diet**

su w3VitaminD_diet if HNDwave==1

capture drop w3VitaminD_dietcenter4
gen w3VitaminD_dietcenter4=w3VitaminD_diet-4

save, replace

**Supplemental vitamin D****************************************

su w3vitamind_lengthprodyears if HNDwave==1

capture drop w3vitamind_lengthprodyearsc2k
gen w3vitamind_lengthprodyearsc2k=w3vitamind_lengthprodyears-2000 

save, replace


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

**Complete v2 data with v2 25(OH)D: baseline**

tab sample3a if HNDwave==3
tab w3Age if HNDwave==3 & sample3a==1
su w3Age if HNDwave==3 & sample3a==1
tab Sex if HNDwave==3 & sample3a==1
tab Race if HNDwave==3 & sample3a==1
tab PovStat if HNDwave==3 & sample3a==1




**Complete v2 data with v2 25(OH)D: baseline and v2 or v3 PSQI scores**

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

**********Complete v2 data with v2 25(OH)D: baseline and v2 or v3 PSQI scores + v2 covariates: FINAL SAMPLE SENS: PRIMARY ANALYSIS**
tab sample_finalserumDsens if HNDwave==3
tab w3Age if HNDwave==3 & sample_finalserumDsens==1
su w3Age if HNDwave==3 & sample_finalserumDsens==1
tab Sex if HNDwave==3 & sample_finalserumDsens==1
tab Race if HNDwave==3 & sample_finalserumDsens==1
tab PovStat if HNDwave==3 & sample_finalserumDsens==1



****************************TABLE 1**************************************

cd "D:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_paper31_VITAMINDSLEEP\DATA"
use HANDLS_paper31_VITAMINDSLEEP,clear

///////SELECTED COVARIATES////////////////
**w3Age
**Sex
**Race
**PovStat
**w3season
**w3HEI
**w3EIGHT_RISKFACTOR_HOPSI
**w3ICS
**w3CES
**w3CVhighChol
**invmills

capture drop sample_final
gen sample_final=sample_finalserumD

capture drop sample_final2
gen sample_final2=sample_finalserumDsens

save, replace

******************************MAIN ANALYSIS: WAVES 3 OR 4 AVAILABLE: @@ ADD MULTIPLE LINEAR/LOGISTIC REGRESSION MODELS: MONDAY*************

use HANDLS_paper31_VITAMINDSLEEP,clear


******
su timew3w4 if sample_final2==1 & HNDwave==4

***Overall population**

su w3SleepDuration if sample_final2==1 & HNDwave==1
su w3SleepDisturbance if sample_final2==1 & HNDwave==1
su w3DaytimeDysfunction if sample_final2==1 & HNDwave==1
su w3SleepLatency if sample_final2==1 & HNDwave==1
su w3SleepQuality if sample_final2==1 & HNDwave==1


su w4SleepDuration if sample_final2==1 & HNDwave==1
su w4SleepDisturbance if sample_final2==1 & HNDwave==1
su w4DaytimeDysfunction if sample_final2==1 & HNDwave==1
su w4SleepLatency if sample_final2==1 & HNDwave==1
su w4SleepQuality if sample_final2==1 & HNDwave==1


su w3VitDtotal25OH w3VitaminD_diet w3vitamind_lengthprodyears if sample_final2==1 & HNDwave==1
tab w3vitamind_lengthprodyearsbr if sample_final2==1 & HNDwave==1



su w3Age if sample_final2==1 & HNDwave==1
tab Sex if sample_final2==1 & HNDwave==1
tab Race if sample_final2==1 & HNDwave==1
tab PovStat if sample_final2==1 & HNDwave==1
tab w3season if sample_final2==1 & HNDwave==1
su w3HEI if sample_final2==1 & HNDwave==1
su w3EIGHT_RISKFACTOR_HOPSI if sample_final2==1 & HNDwave==1
su w3ICS if sample_final2==1 & HNDwave==1
su w3CES if sample_final2==1 & HNDwave==1
tab w3CVhighChol if sample_final2==1 & HNDwave==1

save, replace


**********By sex************
ttest w3SleepDuration if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3SleepDisturbance if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3SleepLatency if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3SleepQuality if sample_final2==1 & HNDwave==1, by(Sex)


ttest w4SleepDuration if sample_final2==1 & HNDwave==1, by(Sex)
ttest w4SleepDisturbance if sample_final2==1 & HNDwave==1, by(Sex)
ttest w4DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(Sex)
ttest w4SleepLatency if sample_final2==1 & HNDwave==1, by(Sex)
ttest w4SleepQuality if sample_final2==1 & HNDwave==1, by(Sex)


ttest w3VitDtotal25OH  if sample_final2==1 & HNDwave==1, by(Sex)

ttest w3VitaminD_diet  if sample_final2==1 & HNDwave==1, by(Sex)

ttest w3vitamind_lengthprodyears if sample_final2==1 & HNDwave==1, by(Sex)

tab w3vitamind_lengthprodyearsbr Sex if sample_final2==1 & HNDwave==1, row col chi



ttest w3Age if sample_final2==1 & HNDwave==1, by(Sex)
tab Race Sex if sample_final2==1 & HNDwave==1, row col chi
tab PovStat Sex if sample_final2==1 & HNDwave==1, row col chi
tab w3season Sex if sample_final2==1 & HNDwave==1, row col chi
ttest w3HEI if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3EIGHT_RISKFACTOR_HOPSI if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3ICS if sample_final2==1 & HNDwave==1, by(Sex)
ttest w3CES if sample_final2==1 & HNDwave==1, by(Sex)
tab w3CVhighChol Sex if sample_final2==1 & HNDwave==1, row col chi

*******By w3Agebr**************************
ttest w3SleepDuration if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3SleepDisturbance if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3SleepLatency if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3SleepQuality if sample_final2==1 & HNDwave==1, by(w3Agebr)


ttest w4SleepDuration if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w4SleepDisturbance if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w4DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w4SleepLatency if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w4SleepQuality if sample_final2==1 & HNDwave==1, by(w3Agebr)


ttest w3VitDtotal25OH  if sample_final2==1 & HNDwave==1, by(w3Agebr)

ttest w3VitaminD_diet  if sample_final2==1 & HNDwave==1, by(w3Agebr)

ttest w3vitamind_lengthprodyears if sample_final2==1 & HNDwave==1, by(w3Agebr)

tab w3vitamind_lengthprodyearsbr w3Agebr if sample_final2==1 & HNDwave==1, row col chi



ttest w3Age if sample_final2==1 & HNDwave==1, by(w3Agebr)
tab Race w3Agebr if sample_final2==1 & HNDwave==1, row col chi
tab Sex w3Agebr if sample_final2==1 & HNDwave==1, row col chi
tab PovStat w3Agebr if sample_final2==1 & HNDwave==1, row col chi
tab w3season w3Agebr if sample_final2==1 & HNDwave==1, row col chi
ttest w3HEI if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3EIGHT_RISKFACTOR_HOPSI if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3ICS if sample_final2==1 & HNDwave==1, by(w3Agebr)
ttest w3CES if sample_final2==1 & HNDwave==1, by(w3Agebr)
tab w3CVhighChol w3Agebr if sample_final2==1 & HNDwave==1, row col chi


*******By Race**************************
ttest w3SleepDuration if sample_final2==1 & HNDwave==1, by(Race)
ttest w3SleepDisturbance if sample_final2==1 & HNDwave==1, by(Race)
ttest w3DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(Race)
ttest w3SleepLatency if sample_final2==1 & HNDwave==1, by(Race)
ttest w3SleepQuality if sample_final2==1 & HNDwave==1, by(Race)


ttest w4SleepDuration if sample_final2==1 & HNDwave==1, by(Race)
ttest w4SleepDisturbance if sample_final2==1 & HNDwave==1, by(Race)
ttest w4DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(Race)
ttest w4SleepLatency if sample_final2==1 & HNDwave==1, by(Race)
ttest w4SleepQuality if sample_final2==1 & HNDwave==1, by(Race)


ttest w3VitDtotal25OH  if sample_final2==1 & HNDwave==1, by(Race)

ttest w3VitaminD_diet  if sample_final2==1 & HNDwave==1, by(Race)

ttest w3vitamind_lengthprodyears if sample_final2==1 & HNDwave==1, by(Race)

tab w3vitamind_lengthprodyearsbr Race if sample_final2==1 & HNDwave==1, row col chi



ttest w3Age if sample_final2==1 & HNDwave==1, by(Race)
tab Sex Race if sample_final2==1 & HNDwave==1, row col chi
tab PovStat Race if sample_final2==1 & HNDwave==1, row col chi
tab w3season Race if sample_final2==1 & HNDwave==1, row col chi
ttest w3HEI if sample_final2==1 & HNDwave==1, by(Race)
ttest w3EIGHT_RISKFACTOR_HOPSI if sample_final2==1 & HNDwave==1, by(Race)
ttest w3ICS if sample_final2==1 & HNDwave==1, by(Race)
ttest w3CES if sample_final2==1 & HNDwave==1, by(Race)
tab w3CVhighChol Race if sample_final2==1 & HNDwave==1, row col chi



*******By PovStat**************************
ttest w3SleepDuration if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3SleepDisturbance if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3SleepLatency if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3SleepQuality if sample_final2==1 & HNDwave==1, by(PovStat)


ttest w4SleepDuration if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w4SleepDisturbance if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w4DaytimeDysfunction if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w4SleepLatency if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w4SleepQuality if sample_final2==1 & HNDwave==1, by(PovStat)


ttest w3VitDtotal25OH  if sample_final2==1 & HNDwave==1, by(PovStat)

ttest w3VitaminD_diet  if sample_final2==1 & HNDwave==1, by(PovStat)

ttest w3vitamind_lengthprodyears if sample_final2==1 & HNDwave==1, by(PovStat)

tab w3vitamind_lengthprodyearsbr PovStat if sample_final2==1 & HNDwave==1, row col chi



ttest w3Age if sample_final2==1 & HNDwave==1, by(PovStat)
tab Sex PovStat if sample_final2==1 & HNDwave==1, row col chi
tab Race PovStat if sample_final2==1 & HNDwave==1, row col chi
tab w3season PovStat if sample_final2==1 & HNDwave==1, row col chi
ttest w3HEI if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3EIGHT_RISKFACTOR_HOPSI if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3ICS if sample_final2==1 & HNDwave==1, by(PovStat)
ttest w3CES if sample_final2==1 & HNDwave==1, by(PovStat)
tab w3CVhighChol PovStat if sample_final2==1 & HNDwave==1, row col chi

save, replace

**********Multivariate analysis*********************************

reg w3SleepDuration w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3SleepDisturbance w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3DaytimeDysfunction w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3SleepLatency w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3SleepQuality w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1


reg w4SleepDuration w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w4SleepDisturbance w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w4DaytimeDysfunction w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w4SleepLatency w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w4SleepQuality w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1


reg w3VitDtotal25OH  w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1

reg w3VitaminD_diet  w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1

reg w3vitamind_lengthprodyears w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1

mlogit w3vitamind_lengthprodyearsbr  w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1, baseoutcome(0)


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

reg w3Age  Sex Race PovStat if sample_final2==1 & HNDwave==1
logistic sexnum w3Agebr  Race PovStat if sample_final2==1 & HNDwave==1
logistic racenum w3Agebr Sex  PovStat if sample_final2==1 & HNDwave==1
logistic povstatnum w3Agebr Sex Race if sample_final2==1 & HNDwave==1  
mlogit w3season w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1,baseoutcome(1)
reg w3HEI w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3EIGHT_RISKFACTOR_HOPSI  w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3ICS w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
reg w3CES w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1
logistic w3CVhighCholnum w3Agebr Sex Race PovStat if sample_final2==1 & HNDwave==1

save, replace


***************************TABLE 2: MIXED MODELS****************************************

use HANDLS_paper31_VITAMINDSLEEP,clear


**List of covariates: 

**c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol


////////////SERUM VITAMIN D//////////////////



********************************************MAIN ANALYSIS: ALL AVAILABLE OUTCOME DATA AT WAVES 3 OR 4********************************************

capture drop sample_final2
gen sample_final2=sample_finalserumDsens

tab sample_final2
tab sample_final2 if HNDwave==1

save, replace


**List of covariates: 

**c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol


////////////SERUM VITAMIN D//////////////////

*****************SleepDuration***********************


**Total population**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


**Figure 2A**
set matsize 400
margins, at(c.timew3w4=(0(1)5) w3VitDtotal25OHcenter22=(11(11)44))
marginsplot, noci legend(rows(2)) recast(line) scheme(s1mono)

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace




****************DaytimeDysfunction*******************

**Total population**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 




save, replace

*******************SleepDisturbance********************

**Total population**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace


**********************SleepLatency*******************************
**Total population**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace


**SleepQuality**
**Total population**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 



**Figure 2B**
set matsize 400
margins, at(c.timew3w4=(0(1)5) w3VitDtotal25OHcenter22=(11(11)44))
marginsplot, noci legend(rows(2)) recast(line) scheme(s1mono)


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace




*******************************CONTRIBUTION OF DIETARY AND SUPPLEMENTAL VITAMIN D TO THE EFFECT OF 25-OH-D****************************************

**c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k


*****************SleepDuration***********************


**Total population**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace




****************DaytimeDysfunction*******************

**Total population**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 




save, replace

*******************SleepDisturbance********************

**Total population**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace


**********************SleepLatency*******************************
**Total population**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace


**SleepQuality**
**Total population**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens  if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmillssens if sample_final2==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & Sex==2 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmillssens if sample_final2==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmillssens if sample_final2==1 & PovStat==2 || HNDID: timew3w4 



save, replace

//////////////////////////////////////SENISITIVITY ANALYSIS: COMPLETE CASES; 2 REPEATS///////////////////////////////////////////////////////////////

*****************SleepDuration***********************


**Total population**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 



**Interaction terms**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replace




****************DaytimeDysfunction*******************

**Total population**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 




save, replace

*******************SleepDisturbance********************

**Total population**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replac


**********************SleepLatency*******************************
**Total population**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replace


**SleepQuality**
**Total population**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replace




*******************************CONTRIBUTION OF DIETARY AND SUPPLEMENTAL VITAMIN D TO THE EFFECT OF 25-OH-D****************************************

**c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k


use HANDLS_paper31_VITAMINDSLEEP,clear

*****************SleepDuration***********************


**Total population**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDuration c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replace




****************DaytimeDysfunction*******************

**Total population**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed DaytimeDysfunction c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 




save, replace

*******************SleepDisturbance********************

**Total population**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepDisturbance c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replac


**********************SleepLatency*******************************
**Total population**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepLatency c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replace


**SleepQuality**
**Total population**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22  c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

**Interaction terms**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Race c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills  if sample_final==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##Sex c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##w1w3Agemeanbr c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race ///
c.timew3w4##PovStat c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS ///
c.timew3w4##c.w3CEScenter16 c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22##PovStat c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1|| HNDID: timew3w4 

**Stratified analysis**

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol   c.timew3w4##c.invmills if sample_final==1 & Race==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Race==2 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & Sex==2 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & w3Agebr==0 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 /// 
c.timew3w4##w3CVhighChol  c.timew3w4##c.invmills if sample_final==1 & w3Agebr==1 || HNDID: timew3w4 

xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==1 || HNDID: timew3w4 


xtmixed SleepQuality c.timew3w4##c.w3VitDtotal25OHcenter22 c.timew3w4##c.w3VitaminD_dietcenter4 c.timew3w4##c.w3vitamind_lengthprodyearsc2k c.timew3w4##c.w3Agecenter53 c.timew3w4##Sex c.timew3w4##Race c.timew3w4##PovStat ///
c.timew3w4##w3season c.timew3w4##c.w3HEIcenter46 c.timew3w4##c.w3EIGHT_RISKFACTOR_HOPSIcenter4 c.timew3w4##c.w3ICS c.timew3w4##c.w3CEScenter16 ///
c.timew3w4##w3CVhighChol c.timew3w4##c.invmills if sample_final==1 & PovStat==2 || HNDID: timew3w4 



save, replace



**************Send the literature review to student in end of April and ask her to type the Results Tables until end of July; Ask Sharmin to revise methods; Hind to revise biological mechanisms; MFK to summarize studies; ABZ revise Introduction and abstract; until end of July, submit in August******