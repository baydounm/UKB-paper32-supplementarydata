//STEP 1: DIRECTORY//

cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\DATA"

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\DATA_MANAGEMENT1.smcl",replace


//STEP 2: NFL DATASET MANAGEMENT//

use 2024-04-30_nfl_hcys,clear

tab HNDwave

**2A: Rename variables**

capture rename HNDid HNDID

save, replace

destring HNDwave, replace

capture rename DilCorAvgConc NFL

save, replace

**2B: Create wide NFL variables for each wave**

use 2024-04-30_nfl_hcys,clear
save NFL_DATAW1W3W4,replace


use NFL_DATAW1W3W4,clear
keep if HNDwave==1
keep HNDID NFL
capture rename NFL NFLw1
save NFL_DATAW1, replace



use NFL_DATAW1W3W4,clear
keep if HNDwave==3
keep HNDID NFL
capture rename NFL NFLw3
save NFL_DATAW3, replace


use NFL_DATAW1W3W4,clear
keep if HNDwave==4
keep HNDID NFL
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

////STEP 3: CREATE EXPOSURE AND COVARIATES FILE, INCLUDING HCY, ALLOSTATIC LOAD, BMI AND CHANGE IN ALLOSTATIC LOAD AND BMI: WAVES 1, 3 and 4 AND BETWEEN WAVES 1 AND 4/////////

use 2024-04-30_nfl_hcys,clear
capture rename HNDid HNDID
sort HNDID
save, replace
capture drop rownames
save, replace

*****3A: COMPUTE HCY EXPOSURES FOR ALL 3 WAVES*********

***LOG TRANSFORMED HCY*******

capture drop LnHCys
gen LnHCys=ln(HCys)

save, replace


*****3B: COMPUTE ALLOSTATIC LOAD FOR ALL 3 WAVES*********

su BPsitRsys BPsitLsys BPsitRdia BPsitLdia WHR Albumin CRP Chol HDL HgbA1C HR


            
**Albumin (g/dL)	< 3.8 

capture drop allostatic_albumin
gen allostatic_albumin=.
replace allostatic_albumin=1 if Albumin<3.8 & Albumin~=.
replace allostatic_albumin=0 if allostatic_albumin~=1 & Albumin~=.

tab allostatic_albumin

save, replace

**C-reactive protein (mg/dL)	≥ 0.3 or >=3 in mg/L

capture drop allostatic_CRP
gen allostatic_CRP=.
replace allostatic_CRP=1 if CRP>=3 & CRP~=.
replace allostatic_CRP=0 if allostatic_CRP~=1 & CRP~=.

tab allostatic_CRP

save, replace


**Waist:Hip	>0.9 for men; > 0.85 for women 

capture drop allostatic_WHR
gen allostatic_WHR=.
replace allostatic_WHR=1 if WHR>0.90 & Sex==2 & WHR~=. | WHR>0.85 & Sex==1 & WHR~=.
replace allostatic_WHR=0 if allostatic_WHR~=1 & WHR~=.


tab allostatic_WHR

save, replace

**Total cholesterol (mg/dL)	≥240

capture drop allostatic_Chol
gen allostatic_Chol=.
replace allostatic_Chol=1 if Chol>=240 & Chol~=.
replace allostatic_Chol=0 if allostatic_Chol~=1 & Chol~=.

tab allostatic_Chol

save, replace


**HDL (mg/dL)	<40

capture drop allostatic_HDL
gen allostatic_HDL=.
replace allostatic_HDL=1 if HDL<40 & HDL~=.
replace allostatic_HDL=0 if allostatic_HDL~=1 & HDL~=.

tab  allostatic_HDL

save, replace


**Glycated hemoglobin (%)	≥6.4

capture drop allostatic_HbA1c
gen allostatic_HbA1c=.
replace allostatic_HbA1c=1 if HgbA1C>=6.4 & HgbA1C~=.
replace allostatic_HbA1c=0 if allostatic_HbA1c~=1 & HgbA1C~=.

tab allostatic_HbA1c

save, replace


**Resting heart rate (beat/min)	≥90

capture drop allostatic_RHR
gen allostatic_RHR=.
replace allostatic_RHR=1 if HR>=90 & HR~=.
replace allostatic_RHR=0 if allostatic_RHR~=1 & HR~=.

tab allostatic_RHR

save, replace


**Systolic BP	≥140
su BPsitRsys BPsitLsys 

capture drop SBP
egen SBP=rmean(BPsitRsys BPsitLsys)

su BPsitRsys BPsitLsys SBP


capture drop allostatic_SBP
gen allostatic_SBP=.
replace allostatic_SBP=1 if SBP>=140 & SBP~=.
replace allostatic_SBP=0 if allostatic_SBP~=1 & SBP~=.

tab allostatic_SBP

save, replace




**Diastolic BP	≥90
su BPsitRdia BPsitLdia

capture drop DBP
egen DBP=rmean(BPsitRdia BPsitLdia)

capture drop allostatic_DBP
gen allostatic_DBP=.
replace allostatic_DBP=1 if DBP>=90 & DBP~=.
replace allostatic_DBP=0 if allostatic_DBP~=1 & DBP~=.

tab allostatic_DBP

save, replace


******ALLOSTATIC LOAD***********

capture drop allostatic_load
gen allostatic_load=allostatic_WHR+allostatic_albumin+allostatic_SBP+allostatic_DBP+allostatic_Chol+allostatic_CRP+allostatic_HDL+allostatic_RHR+allostatic_HbA1c

tab allostatic_load

su allostatic_load 
histogram allostatic_load

save  EXPOSURES_COVARIATES_WAVES134, replace

*****3C: CREATE COVARIATES FOR ALL 3 WAVES***************

use EXPOSURES_COVARIATES_WAVES134,clear


**EDUCATION**

capture drop edubr
gen edubr=.
replace edubr=1 if Education>=1 & Education<=8
replace edubr=2 if Education>=9 & Education<=12
replace edubr=3 if Education>=13 & Education~=.

tab edubr if HNDwave==1
tab edubr Education

save, replace


**Current drug use**

tab1 MarijCurr CokeCurr OpiateCurr

capture drop currdrugs
gen currdrugs=.
replace currdrugs=1 if MarijCurr==1 | CokeCurr==1 | OpiateCurr==1
replace currdrugs=0 if currdrugs~=1 & MarijCurr~=. & CokeCurr~=. & OpiateCurr~=.
replace currdrugs=9 if currdrugs==.

tab currdrugs

tab currdrugs MarijCurr
tab currdrugs CokeCurr
tab currdrugs OpiateCurr


save, replace

**Current smoking status**

tab  CigaretteCurr
su CigaretteCurr

capture drop smoke
gen smoke=.
replace smoke=1 if CigaretteCurr==1 
replace smoke=0 if CigaretteCurr~=1 & CigaretteCurr~=.
replace smoke=9 if smoke==.

tab smoke CigaretteCurr

capture drop smoke1 smoke9
gen smoke1=1 if smoke==1
replace smoke1=0 if smoke~=1

gen smoke9=1 if smoke==9
replace smoke9=0 if smoke~=9

sort HNDID

save, replace


**Self-rated health**

capture drop SRH
gen SRH=.
replace SRH=1 if SF01==1 | SF01==2
replace SRH=2 if SF01==3
replace SRH=3 if SF01==4 | SF01==5


tab SRH

save, replace

**Hypertension and Diabetes**


su dxHTN dxDiabetes

tab1 dxHTN dxDiabetes


**Dyslipidemia**
su CVhighChol rxCholesterolemia
tab1 CVhighChol rxCholesterolemia

capture drop HypercholesterolemiarxCV
gen HypercholesterolemiarxCV=.
replace HypercholesterolemiarxCV=1 if CVhighChol==2 | rxCholesterolemia==2
replace HypercholesterolemiarxCV=0 if HypercholesterolemiarxCV~=1 & CVhighChol~=. & rxCholesterolemia~=.

tab HypercholesterolemiarxCV 

tab HypercholesterolemiarxCV  CVhighChol
tab HypercholesterolemiarxCV rxCholesterolemia

save, replace


**CVD**

tab1  CVaFib CVangina CVcad CVchf CVmi

capture drop cvdbr
gen cvdbr=.
replace cvdbr=1 if CVaFib==2 | CVangina==2 | CVcad==2 | CVchf==2 | CVmi==2
replace cvdbr=0 if cvdbr~=1 & CVaFib~=. & CVangina~=. & CVcad~=. & CVchf~=. & CVmi~=.


tab cvdbr


**Energy intake**

capture drop Energy_mean
gen Energy_mean=(Energy_d1+Energy_d2)/2

su Energy_mean
histogram Energy_mean


**HEI**

su hei2010_total_score
histogram hei2010_total_score


save, replace

*****3C: SPLIT DATA BY WAVE AND RE-NAME VARIABLES*********

**WAVE 1 EXPOSURE AND COVARIATE DATA**

use  EXPOSURES_COVARIATES_WAVES134,clear

keep if HNDwave==1

capture drop HNDwave

save EXPOSURES_COVARIATES_WAVE1, replace

addstub Education-Energy_mean, stub(w1)

save, replace

**WAVE 3 EXPOSURE AND COVARIATE DATA**

use  EXPOSURES_COVARIATES_WAVES134,clear

keep if HNDwave==3

capture drop HNDwave

capture drop Sex Race PovStat Education

save EXPOSURES_COVARIATES_WAVE3, replace

addstub Age-Energy_mean, stub(w3)

save, replace

**WAVE 4 EXPOSURE AND COVARIATE DATA**

use  EXPOSURES_COVARIATES_WAVES134,clear

keep if HNDwave==4

capture drop HNDwave

capture drop Sex Race PovStat Education


save EXPOSURES_COVARIATES_WAVE4, replace


addstub Age-Energy_mean, stub(w4)

save, replace




*****3D: CREATE THE WIDE DATA FORMAT FOR EXPOSURES AND COVARIATES, MERGE ALL 3 WAVES*********

use EXPOSURES_COVARIATES_WAVE1,clear
sort HNDID
save, replace


use EXPOSURES_COVARIATES_WAVE3,clear
sort HNDID
save, replace


use EXPOSURES_COVARIATES_WAVE4,clear
sort HNDID
save, replace

use EXPOSURES_COVARIATES_WAVE1,clear
merge HNDID using EXPOSURES_COVARIATES_WAVE3
tab _merge
capture drop _merge
sort HNDID
merge HNDID using EXPOSURES_COVARIATES_WAVE4
tab _merge
capture drop _merge
sort HNDID
save EXPOSURES_COVARIATES_WAVES134_WIDE, replace

////////STEP 4: MERGE LONGITUDINAL EXPOSURE/COVARIATE DATA WITH WIDE EXPOSURE/COVARIATE DATA//////////////////////////////

use EXPOSURES_COVARIATES_WAVES134_WIDE,clear
sort HNDID
capture drop Sex Race PovStat 
save, replace


use EXPOSURES_COVARIATES_WAVES134,clear
sort HNDID
capture drop _merge
save, replace



merge HNDID using EXPOSURES_COVARIATES_WAVES134_WIDE
save EXPOSURES_COVARIATES_WAVES134_FINAL,replace



///////STEP 5A: CREATE A WIDE OUTCOME DATA FROM LONGITUDINAL OUTCOME DATA/////////////////////

**Wave 1 NFL and Loge transformed NFL**

use NFL_DATAW1W3W4_merge,clear
destring HNDID,replace
sort HNDID
capture drop _merge
save, replace

keep if HNDwave==1
save NFL_DATAW1_merge, replace
keep HNDID NFLw1 LnNFLw1 
save NFL_DATAW1_small, replace


**Wave 3 NFL and Loge transformed NFL**

use NFL_DATAW1W3W4_merge,clear
destring HNDID,replace
sort HNDID
capture drop _merge
save, replace

keep if HNDwave==3
save NFL_DATAW3_merge, replace
keep HNDID NFLw3 LnNFLw3 
save NFL_DATAW3_small, replace



**Wave 4 NFL and Loge transformed NFL**

use NFL_DATAW1W3W4_merge,clear
destring HNDID,replace
sort HNDID
capture drop _merge
save, replace

keep if HNDwave==4
save NFL_DATAW4_merge, replace
keep HNDID NFLw4 LnNFLw4 
save NFL_DATAW4_small, replace


**Empirical bayes estimators for NFL**


use bayesLnNFLcollapse,clear
destring HNDID,replace
sort HNDID
capture drop _merge
save, replace

***MERGE ALL SMALL FILES**

use NFL_DATAW1_small,clear
sort HNDID
merge HNDID using NFL_DATAW3_small
tab _merge
capture drop _merge
sort HNDID
merge HNDID using NFL_DATAW4_small
tab _merge
capture drop _merge
sort HNDID
merge HNDID using bayesLnNFLcollapse
save NFL_DATAw1w3W4bayes_WIDE, replace
tab _merge
capture drop _merge
sort HNDID
save, replace




///////STEP 5B: MERGE WIDE OUTCOME DATA WITH LONGITUDINAL EXPOSURE AND COVARIATES DATA/////////////////////

use EXPOSURES_COVARIATES_WAVES134_FINAL,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using NFL_DATAw1w3W4bayes_WIDE
tab _merge
capture drop _merge
sort HNDID


save HANDLS_PAPER68_NFLHCY, replace


///////STEP 5C: REGENERATE LONGITUDIANL OUTCOME AND TIME VARIABLE/////////////////////

use HANDLS_PAPER68_NFLHCY,clear

gen LnNFL=.
replace LnNFL=LnNFLw1 if HNDwave==1
replace LnNFL=LnNFLw3 if HNDwave==3
replace LnNFL=LnNFLw4 if HNDwave==4

save, replace


capture drop timew1w3w4
gen timew1w3w4=Age-w1Age
save, replace




//////STEP 6: CONDUCT MIXED-EFFECT REGRESSION MODELS FOR MAIN EXPOSURE VARIABLES: BMI AND ALLOSTATIC LOAD AND GENERATE EMIRICAL BAYES ESTIMATORS/////

use HANDLS_PAPER68_NFLHCY,clear

////STEP 6A: LnHCys trajectory w1 through w4**

capture drop w1Agecenter
gen w1Agecenter=w1Age-50

save, replace


xtmixed LnHCys c.timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMELnHCys e_consLnHCys
predict  e_TIMELnHCys e_consLnHCys, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0LnHCys
gen bayes0LnHCys=         2.155631    +   e_consLnHCys

corr bayes0LnHCys w1LnHCys if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1LnHCys
gen bayes1LnHCys=     .0185261    + e_TIMELnHCys


save, replace


capture drop deltaLnHCysw1w4
gen deltaLnHCysw1w4=(w4LnHCys-w1LnHCys)/(w4Age-w1Age)

corr deltaLnHCysw1w4 bayes1LnHCys

save, replace



////STEP 6B: BMI trajectory w1 through w4**

capture drop w1Agecenter
gen w1Agecenter=w1Age-50

save, replace


xtmixed BMI c.timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEBMI e_consBMI
predict  e_TIMEBMI e_consBMI, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0BMI
gen bayes0BMI=        30.02788   +   e_consBMI

corr bayes0BMI w1BMI if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1BMI
gen bayes1BMI=     .0862623   + e_TIMEBMI


save, replace


capture drop deltaBMIw1w4
gen deltaBMIw1w4=(w4BMI-w1BMI)/(w4Age-w1Age)

corr deltaBMIw1w4 bayes1BMI

save, replace



capture drop deltaBMIw1w3
gen deltaBMIw1w3=(w3BMI-w1BMI)/(w3Age-w1Age)

corr deltaBMIw1w3 bayes1BMI

save, replace



capture drop deltaBMIw3w4
gen deltaBMIw3w4=(w4BMI-w3BMI)/(w4Age-w3Age)

corr deltaBMIw3w4 bayes1BMI

save, replace


keep HNDID bayes*BMI
save bayesBMI, replace

collapse (mean) bayes*BMI, by(HNDID)

save bayesBMIcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesBMIcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C: ALLOSTATIC LOAD trajectory w1 through w4**

xtmixed allostatic_load c.timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEallostatic_load e_consallostatic_load
predict  e_TIMEallostatic_load e_consallostatic_load, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0allostatic_load
gen bayes0allostatic_load=        1.963471 + e_consallostatic_load

corr bayes0allostatic_load w1allostatic_load if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1allostatic_load
gen bayes1allostatic_load=       .0120847  + e_TIMEallostatic_load


save, replace


capture drop deltaallostatic_loadw1w4
gen deltaallostatic_loadw1w4=(w4allostatic_load-w1allostatic_load)/(w4Age-w1Age)

corr deltaallostatic_loadw1w4 bayes1allostatic_load

save, replace



capture drop deltaallostatic_loadw1w3
gen deltaallostatic_loadw1w3=(w3allostatic_load-w1allostatic_load)/(w3Age-w1Age)

corr deltaallostatic_loadw1w3 bayes1allostatic_load

save, replace



capture drop deltaallostatic_loadw3w4
gen deltaallostatic_loadw3w4=(w4allostatic_load-w3allostatic_load)/(w4Age-w3Age)

corr deltaallostatic_loadw3w4 bayes1allostatic_load

save, replace


keep HNDID bayes*allostatic_load
save bayesallostatic_load, replace

collapse (mean) bayes*allostatic_load, by(HNDID)

save bayesallostatic_loadcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesallostatic_loadcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C.1.: WHR trajectory w1 through w4**

xtmixed WHR c.timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEWHR e_consWHR
predict  e_TIMEWHR e_consWHR, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0WHR
gen bayes0WHR=          .9293451  + e_consWHR

corr bayes0WHR w1WHR if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1WHR
gen bayes1WHR=        .0031495  + e_TIMEWHR


save, replace


capture drop deltaWHRw1w4
gen deltaWHRw1w4=(w4WHR-w1WHR)/(w4Age-w1Age)

corr deltaWHRw1w4 bayes1WHR

save, replace



capture drop deltaWHRw1w3
gen deltaWHRw1w3=(w3WHR-w1WHR)/(w3Age-w1Age)

corr deltaWHRw1w3 bayes1WHR

save, replace



capture drop deltaWHRw3w4
gen deltaWHRw3w4=(w4WHR-w3WHR)/(w4Age-w3Age)

corr deltaWHRw3w4 bayes1WHR

save, replace


keep HNDID bayes*WHR
save bayesWHR, replace

collapse (mean) bayes*WHR, by(HNDID)

save bayesWHRcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesWHRcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C.2.: Albumin trajectory w1 through w4**

xtmixed Albumin c.timew1w3w4|| HNDID: timew1w3w4



capture drop e_TIMEAlbumin e_consAlbumin
predict  e_TIMEAlbumin e_consAlbumin, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0Albumin
gen bayes0Albumin=           4.287744  + e_consAlbumin

corr bayes0Albumin w1Albumin if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1Albumin
gen bayes1Albumin=         -.0018344   + e_TIMEAlbumin


save, replace


capture drop deltaAlbuminw1w4
gen deltaAlbuminw1w4=(w4Albumin-w1Albumin)/(w4Age-w1Age)

corr deltaAlbuminw1w4 bayes1Albumin

save, replace



capture drop deltaAlbuminw1w3
gen deltaAlbuminw1w3=(w3Albumin-w1Albumin)/(w3Age-w1Age)

corr deltaAlbuminw1w3 bayes1Albumin

save, replace



capture drop deltaAlbuminw3w4
gen deltaAlbuminw3w4=(w4Albumin-w3Albumin)/(w4Age-w3Age)

corr deltaAlbuminw3w4 bayes1Albumin

save, replace


keep HNDID bayes*Albumin
save bayesAlbumin, replace

collapse (mean) bayes*Albumin, by(HNDID)

save bayesAlbumincollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesAlbumincollapse
tab _merge
capture drop _merge
sort HNDID
save, replace



////STEP 6C.3.: CRP trajectory w1 through w4**

xtmixed CRP timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMECRP e_consCRP
predict  e_TIMECRP e_consCRP, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0CRP
gen bayes0CRP=          5.494901    +     e_consCRP

corr bayes0CRP w1CRP if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1CRP
gen bayes1CRP=        .2316772  + e_TIMECRP


save, replace


capture drop deltaCRPw1w4
gen deltaCRPw1w4=(w4CRP-w1CRP)/(w4Age-w1Age)

corr deltaCRPw1w4 bayes1CRP

save, replace



capture drop deltaCRPw1w3
gen deltaCRPw1w3=(w3CRP-w1CRP)/(w3Age-w1Age)

corr deltaCRPw1w3 bayes1CRP

save, replace



capture drop deltaCRPw3w4
gen deltaCRPw3w4=(w4CRP-w3CRP)/(w4Age-w3Age)

corr deltaCRPw3w4 bayes1CRP

save, replace


keep HNDID bayes*CRP
save bayesCRP, replace

collapse (mean) bayes*CRP, by(HNDID)

save bayesCRPcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesCRPcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C.4.: Chol trajectory w1 through w4**

xtmixed Chol timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEChol e_consChol
predict  e_TIMEChol e_consChol, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0Chol
gen bayes0Chol=          187.149  + e_consChol

corr bayes0Chol w1Chol if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1Chol
gen bayes1Chol=        .0844043     +    e_TIMEChol


save, replace


capture drop deltaCholw1w4
gen deltaCholw1w4=(w4Chol-w1Chol)/(w4Age-w1Age)

corr deltaCholw1w4 bayes1Chol

save, replace



capture drop deltaCholw1w3
gen deltaCholw1w3=(w3Chol-w1Chol)/(w3Age-w1Age)

corr deltaCholw1w3 bayes1Chol

save, replace



capture drop deltaCholw3w4
gen deltaCholw3w4=(w4Chol-w3Chol)/(w4Age-w3Age)

corr deltaCholw3w4 bayes1Chol

save, replace


keep HNDID bayes*Chol
save bayesChol, replace

collapse (mean) bayes*Chol, by(HNDID)

save bayesCholcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesCholcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C.5.: HDL trajectory w1 through w4**

xtmixed HDL timew1w3w4 || HNDID: timew1w3w4 
estat ic



capture drop e_TIMEHDL e_consHDL
predict  e_TIMEHDL e_consHDL, reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0HDL
gen bayes0HDL=           53.18694    +  e_consHDL

corr bayes0HDL w1HDL if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1HDL
gen bayes1HDL=  .4879872  + e_TIMEHDL


save, replace




capture drop deltaHDLw1w4
gen deltaHDLw1w4=(w4HDL-w1HDL)/(w4Age-w1Age)

corr deltaHDLw1w4 bayes1HDL

save, replace



capture drop deltaHDLw1w3
gen deltaHDLw1w3=(w3HDL-w1HDL)/(w3Age-w1Age)

corr deltaHDLw1w3 bayes1HDL

save, replace



capture drop deltaHDLw3w4
gen deltaHDLw3w4=(w4HDL-w3HDL)/(w4Age-w3Age)

corr deltaHDLw3w4 bayes1HDL

save, replace


keep HNDID bayes*HDL
save bayesHDL, replace

collapse (mean) bayes*HDL, by(HNDID)

save bayesHDLcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesHDLcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace



////STEP 6C.6.: HgbA1C trajectory w1 through w4**

xtmixed HgbA1C  timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEHgbA1C  e_consHgbA1C 
predict  e_TIMEHgbA1C  e_consHgbA1C , reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0HgbA1C 
gen bayes0HgbA1C =           5.992462  + e_consHgbA1C 

corr bayes0HgbA1C  w1HgbA1C  if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1HgbA1C 
gen bayes1HgbA1C =         .0256388  + e_TIMEHgbA1C 


save, replace


capture drop deltaHgbA1Cw1w4
gen deltaHgbA1Cw1w4=(w4HgbA1C -w1HgbA1C )/(w4Age-w1Age)

corr deltaHgbA1Cw1w4 bayes1HgbA1C 

save, replace



capture drop deltaHgbA1Cw1w3
gen deltaHgbA1Cw1w3=(w3HgbA1C -w1HgbA1C )/(w3Age-w1Age)

corr deltaHgbA1Cw1w3 bayes1HgbA1C 

save, replace



capture drop deltaHgbA1Cw3w4
gen deltaHgbA1Cw3w4=(w4HgbA1C -w3HgbA1C )/(w4Age-w3Age)

corr deltaHgbA1Cw3w4 bayes1HgbA1C 

save, replace


keep HNDID bayes*HgbA1C 
save bayesHgbA1C , replace

collapse (mean) bayes*HgbA1C , by(HNDID)

save bayesHgbA1Ccollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesHgbA1Ccollapse
tab _merge
capture drop _merge
sort HNDID
save, replace




////STEP 6C.7.: HR trajectory w1 through w4**

xtmixed HR timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEHR e_consHR
predict  e_TIMEHR e_consHR , reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0HR 
gen bayes0HR =           67.78283  + e_consHR

corr bayes0HR w1HR if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1HR 
gen bayes1HR =         -.0368083  + e_TIMEHR 


save, replace


capture drop deltaHRw1w4
gen deltaHRw1w4=(w4HR -w1HR )/(w4Age-w1Age)

corr deltaHRw1w4 bayes1HR 

save, replace



capture drop deltaHRw1w3
gen deltaHRw1w3=(w3HR -w1HR )/(w3Age-w1Age)

corr deltaHRw1w3 bayes1HR 

save, replace



capture drop deltaHRw3w4
gen deltaHRw3w4=(w4HR -w3HR )/(w4Age-w3Age)

corr deltaHRw3w4 bayes1HR

save, replace


keep HNDID bayes*HR
save bayesHR , replace

collapse (mean) bayes*HR , by(HNDID)

save bayesHRcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesHRcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C.8.: SBP trajectory w1 through w4**

xtmixed SBP timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMESBP e_consSBP
predict  e_TIMESBP e_consSBP , reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0SBP 
gen bayes0SBP =            121.2658     +    e_consSBP

corr bayes0SBP w1SBP if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1SBP 
gen bayes1SBP =         -.0587343   + e_TIMESBP 


save, replace


capture drop deltaSBPw1w4
gen deltaSBPw1w4=(w4SBP -w1SBP )/(w4Age-w1Age)

corr deltaSBPw1w4 bayes1SBP 

save, replace



capture drop deltaSBPw1w3
gen deltaSBPw1w3=(w3SBP -w1SBP )/(w3Age-w1Age)

corr deltaSBPw1w3 bayes1SBP 

save, replace



capture drop deltaSBPw3w4
gen deltaSBPw3w4=(w4SBP -w3SBP )/(w4Age-w3Age)

corr deltaSBPw3w4 bayes1SBP

save, replace


keep HNDID bayes*SBP
save bayesSBP , replace

collapse (mean) bayes*SBP , by(HNDID)

save bayesSBPcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesSBPcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace


////STEP 6C.9.: DBP trajectory w1 through w4**

xtmixed DBP  timew1w3w4 || HNDID: timew1w3w4



capture drop e_TIMEDBP e_consDBP
predict  e_TIMEDBP e_consDBP , reffects level(HNDID)

estat ic

save, replace

***bayes0: empirical bayes estimator of level-1 intercept**

capture drop bayes0DBP 
gen bayes0DBP =            73.19642     +    e_consDBP

corr bayes0DBP w1DBP if HNDwave==1

save, replace

***bayes1: empirical bayes estimator of level-1 coefficient**

capture drop bayes1DBP 
gen bayes1DBP =         -.6452199   +  e_TIMEDBP 


save, replace


capture drop deltaDBPw1w4
gen deltaDBPw1w4=(w4DBP -w1DBP )/(w4Age-w1Age)

corr deltaDBPw1w4 bayes1DBP 

save, replace



capture drop deltaDBPw1w3
gen deltaDBPw1w3=(w3DBP -w1DBP )/(w3Age-w1Age)

corr deltaDBPw1w3 bayes1DBP 

save, replace



capture drop deltaDBPw3w4
gen deltaDBPw3w4=(w4DBP -w3DBP )/(w4Age-w3Age)

corr deltaDBPw3w4 bayes1DBP

save, replace


keep HNDID bayes*DBP
save bayesDBP , replace

collapse (mean) bayes*DBP , by(HNDID)

save bayesDBPcollapse,replace
sort HNDID
capture rename bayes* w1w3w4bayes*
save, replace


use HANDLS_PAPER68_NFLHCY,clear
sort HNDID
capture drop _merge
save, replace

merge HNDID using bayesDBPcollapse
tab _merge
capture drop _merge
sort HNDID
save, replace

//////////////GENERATE LnHCY trajectory groups/////////////////////////////









capture log close

log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TRAJ_onegroup.smcl",replace

/////////////////////ONE GROUP////////////////////////////////////////////////////////


use HANDLS_PAPER68_NFLHCY,clear

keep if HNDwave==1
save HANDLS_PAPER68_NFLHCY_wide, replace

capture drop sampleHCY
gen sampleHCY=.
replace sampleHCY=1 if (w1HCys~=. & w1Age~=. | w3HCys~=. & w1Age~=. & w3Age~=. |w4HCys~=. & w1Age~=. & w4Age~=. )
replace sampleHCY=0 if sampleHCY~=1

tab sampleHCY
tab sampleHCY if HNDwave==1
tab sampleHCY if HNDwave==3
tab sampleHCY if HNDwave==4


su w1Age if sampleHCY==1 & HNDwave==1
su w3Age if sampleHCY==1 & HNDwave==1
su w4Age if sampleHCY==1 & HNDwave==1


su w1HCys if sampleHCY==1 & HNDwave==1
su w3HCys if sampleHCY==1 & HNDwave==1
su w4HCys if sampleHCY==1 & HNDwave==1


**Log transformation of HCY***

capture drop Lnw1HCys Lnw3HCys  Lnw4HCys
foreach x of varlist w1HCys w3HCys  w4HCys {
gen Ln`x'=ln(`x')	
}
 
save HANDLS_PAPER68_NFLHCY_wide, replace

**w1w3HCysTRAJ**

traj if sampleHCY==1, var(Lnw1HCys Lnw3HCys  Lnw4HCys) indep(w1Age w3Age w4Age) model(cnorm) max1(400) order(1) sigmabygroup detail

trajplot, xtitle(Age (years)) ytitle(HCY) ci

graph save "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURE2_1GROUP.gph",replace

capture rename _traj_Group R_traj_GroupHCY_1g 
capture rename _traj_ProbG1 R_traj_ProbG1HCY_1g 


save, replace

corr R_traj_ProbG1HCY_1g Lnw1HCys Lnw3HCys Lnw4HCys

bysort R_traj_GroupHCY_1g: su Lnw1HCys Lnw3HCys Lnw4HCys if (sampleHCY==1 & HNDwave==1)

save, replace


capture drop w1w3w4HCysTRAJ
gen w1w3w4HCysTRAJ_1g=R_traj_ProbG1HCY

save, replace


capture log close


log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TRAJ_twogroups.smcl",replace

/////////////////////TWO GROUPS////////////////////////////////////////////////////////


use HANDLS_PAPER68_NFLHCY,clear

keep if HNDwave==1
save HANDLS_PAPER68_NFLHCY_wide, replace

capture drop sampleHCY
gen sampleHCY=.
replace sampleHCY=1 if (w1HCys~=. & w1Age~=. | w3HCys~=. & w1Age~=. & w3Age~=. |w4HCys~=. & w1Age~=. & w4Age~=. )
replace sampleHCY=0 if sampleHCY~=1

tab sampleHCY
tab sampleHCY if HNDwave==1
tab sampleHCY if HNDwave==3
tab sampleHCY if HNDwave==4


su w1Age if sampleHCY==1 & HNDwave==1
su w3Age if sampleHCY==1 & HNDwave==1
su w4Age if sampleHCY==1 & HNDwave==1


su w1HCys if sampleHCY==1 & HNDwave==1
su w3HCys if sampleHCY==1 & HNDwave==1
su w4HCys if sampleHCY==1 & HNDwave==1


**Log transformation of HCY***

capture drop Lnw1HCys Lnw3HCys  Lnw4HCys
foreach x of varlist w1HCys w3HCys  w4HCys {
gen Ln`x'=ln(`x')	
}
 
save HANDLS_PAPER68_NFLHCY_wide, replace

**w1w3HCysTRAJ**

traj if sampleHCY==1, var(Lnw1HCys Lnw3HCys  Lnw4HCys) indep(w1Age w3Age w4Age) model(cnorm) max1(400) order(1 1) sigmabygroup detail

trajplot, xtitle(Age (years)) ytitle(HCY) ci

graph save "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURE2_2GROUPS.gph",replace

capture rename _traj_Group R_traj_GroupHCY_2g 
capture rename _traj_ProbG1 R_traj_ProbG1HCY_2g 
capture rename _traj_ProbG2  R_traj_ProbG2HCY_2g


save, replace

corr R_traj_ProbG1HCY_2g Lnw1HCys Lnw3HCys Lnw4HCys
corr R_traj_ProbG2HCY_2g Lnw1HCys Lnw3HCys Lnw4HCys

bysort R_traj_GroupHCY_2g: su Lnw1HCys Lnw3HCys Lnw4HCys if (sampleHCY==1 & HNDwave==1)

save, replace


capture drop w1w3w4HCysTRAJ
gen w1w3w4HCysTRAJ_2g=R_traj_ProbG2HCY

save, replace


capture log close

log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TRAJ.smcl",replace


//////////////////////THREE GROUPS: SELECTED GBTM/////////////////////////////////////
use HANDLS_PAPER68_NFLHCY,clear

keep if HNDwave==1
save HANDLS_PAPER68_NFLHCY_wide, replace

capture drop sampleHCY
gen sampleHCY=.
replace sampleHCY=1 if (w1HCys~=. & w1Age~=. | w3HCys~=. & w1Age~=. & w3Age~=. |w4HCys~=. & w1Age~=. & w4Age~=. )
replace sampleHCY=0 if sampleHCY~=1

tab sampleHCY
tab sampleHCY if HNDwave==1
tab sampleHCY if HNDwave==3
tab sampleHCY if HNDwave==4


su w1Age if sampleHCY==1 & HNDwave==1
su w3Age if sampleHCY==1 & HNDwave==1
su w4Age if sampleHCY==1 & HNDwave==1


su w1HCys if sampleHCY==1 & HNDwave==1
su w3HCys if sampleHCY==1 & HNDwave==1
su w4HCys if sampleHCY==1 & HNDwave==1


**Log transformation of HCY***

capture drop Lnw1HCys Lnw3HCys  Lnw4HCys
foreach x of varlist w1HCys w3HCys  w4HCys {
gen Ln`x'=ln(`x')	
}
 
save HANDLS_PAPER68_NFLHCY_wide, replace

**w1w3HCysTRAJ**

traj if sampleHCY==1, var(Lnw1HCys Lnw3HCys  Lnw4HCys) indep(w1Age w3Age w4Age) model(cnorm) max1(400) order(1 1 1) sigmabygroup detail

trajplot, xtitle(Age (years)) ytitle(HCY) ci

graph save "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURE2.gph",replace

capture rename _traj_Group R_traj_GroupHCY 
capture rename _traj_ProbG1 R_traj_ProbG1HCY 
capture rename _traj_ProbG2  R_traj_ProbG2HCY
capture rename _traj_ProbG3  R_traj_ProbG3HCY

save, replace

corr R_traj_ProbG1HCY Lnw1HCys Lnw3HCys Lnw4HCys
corr R_traj_ProbG2HCY Lnw1HCys Lnw3HCys Lnw4HCys
corr R_traj_ProbG3HCY Lnw1HCys Lnw3HCys Lnw4HCys

bysort R_traj_GroupHCY: su Lnw1HCys Lnw3HCys Lnw4HCys if (sampleHCY==1 & HNDwave==1)

recode R_traj_GroupHCY (2=1) (3=3) (1=2)

save, replace


capture drop w1w3w4HCysTRAJ
gen w1w3w4HCysTRAJ=R_traj_ProbG3HCY

save, replace

keep HNDID R_traj* w1w3w4HCysTRAJ

save HCY_TRAJ_DATA, replace
sort HNDID
save, replace

use HANDLS_PAPER68_NFLHCY,clear
capture drop _merge
sort HNDID
save, replace

merge HNDID using HCY_TRAJ_DATA
save HANDLS_PAPER68_NFLHCY, replace




capture log close

log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURE1.smcl",replace



///////////SAMPLE SELECTION PROCESS///////////////////////////////////////

use HANDLS_PAPER68_NFLHCY,clear


////SAMPLE 1: INITIAL SAMPLE: N=3,720, N'=8,359///////


capture drop sample1obs
gen sample1obs=.
replace sample1obs=1 
replace sample1obs=0 if sample1obs~=1

tab sample1obs  



capture drop sample1part
gen sample1part=.
replace sample1part=1 if HNDwave==1
replace sample1part=0 if sample1part~=1 & HNDwave==1

tab sample1part 


////SAMPLE 2: SAMPLE WITH COMPLETE NFL DATA AT EITHER VISITS 1 THROUGH 4: N=731, N'=2,167///////////////

capture drop sample2obs
gen sample2obs=.
replace sample2obs=1 if w1w3w4bayes1LnNFL~=.
replace sample2obs=0 if sample2obs~=1

tab sample2obs  



capture drop sample2part
gen sample2part=.
replace sample2part=1 if  HNDwave==1 & w1w3w4bayes1LnNFL~=.
replace sample2part=0 if sample2part~=1 & HNDwave==1

tab sample2part  


////SAMPLE 2A: SAMPLE WITH COMPLETE HCY DATA AT EITHER VISITS 1 THROUGH 4: N=1,460, N'=4,124: USE THIS FOR FLOWCHART///////////////

capture drop sample2aobs
gen sample2aobs=.
replace sample2aobs=1 if w1HCys~=.  & R_traj_GroupHCY~=.
replace sample2aobs=0 if sample2aobs~=1

tab sample2aobs  



capture drop sample2apart
gen sample2apart=.
replace sample2apart=1 if  HNDwave==1 & w1HCys~=.  & R_traj_GroupHCY~=.
replace sample2apart=0 if sample2apart~=1 & HNDwave==1

tab sample2apart  



////SAMPLE 3: SAMPLE WITH COMPLETE NFL AT  EITHER VISITS 1 THROUGH 4 AND HCY AT VISIT 1: FINAL SAMPLE FOR FLOWCHART: N=690, N'=2,048///////////////


capture drop sample3obs
gen sample3obs=.
replace sample3obs=1 if  w1w3w4bayes1LnNFL~=. & w1HCys~=.  & R_traj_GroupHCY~=.
replace sample3obs=0 if sample3obs~=1

tab sample3obs  



capture drop sample3part
gen sample3part=.
replace sample3part=1 if  HNDwave==1 & w1w3w4bayes1LnNFL~=. & w1HCys~=.  & R_traj_GroupHCY~=.
replace sample3part=0 if sample3part~=1 & HNDwave==1

tab sample3part  


save, replace





////STEP 9: INVERSE MILLS RATIO AND SAMPLE SELECTIVITY////////////////////////////////////////


capture drop sample_finalpart
gen sample_finalpart=sample3part



capture drop sample_finalobs
gen sample_finalobs=sample3obs


xi:probit sample_finalobs w1Age Race PovStat Sex

capture drop p1final
predict p1final, xb

capture drop phifinal
capture drop caphifinal
capture drop invmillsfinal

gen phifinal=(1/sqrt(2*_pi))*exp(-(p1final^2/2))

egen caphifinal=std(p1final)

capture drop invmillsfinal
gen invmillsfinal=phifinal/caphifinal


su invmillsfinal
histogram invmillsfinal


save HANDLS_PAPER68_NFLHCY, replace




capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\IMPUTATIONS.smcl",replace




////STEP 7: CONDUCT MULTIPLE IMPUTATION ON SELECT WAVE 1 AND LONGITUDINAL COVARIATES USING ALL AVAILABLE DATA AND DEMOGRAPHICS/////////

use HANDLS_PAPER68_NFLHCY,clear
save finaldata_imputedw1, replace

sort HNDID HNDwave

capture drop ID
gen ID=_n


save, replace

**Covariates to be imputed at wave 1: w1edubr w1smoke w1currdrugs  w1SRH w1HypercholesterolemiarxCV w1dxDiabetes w1cvdbr w1CES w1hei2010_total_score w1Energy_mean**

use finaldata_imputedw1,clear

capture set matsize 11000

capture mi set flong

capture mi xtset, clear

capture mi stset, clear

save, replace

tab HNDwave 


su w1Age Sex Race PovStat w1edubr w1currdrugs w1smoke  w1SRH w1hei2010_total_score w1Energy_mean w1CES  w1BMI w1allostatic_load w1dxHTN  w1HypercholesterolemiarxCV w1dxDiabetes w1cvdbr invmillsfinal  if HNDwave==1



replace w1smoke=. if w1smoke==9
save, replace

replace w1currdrugs=. if w1currdrugs==9
save, replace

replace w1SRH=. if w1SRH==9
save, replace

mi unregister HNDID HNDwave w1Age Sex Race PovStat w1edubr w1currdrugs w1smoke  w1SRH w1hei2010_total_score w1Energy_mean w1CES w1BMI w1allostatic_load w1dxHTN  w1HypercholesterolemiarxCV w1dxDiabetes w1cvdbr invmillsfinal

mi register imputed  w1edubr w1smoke w1currdrugs  w1SRH w1hei2010_total_score w1Energy_mean w1CES w1BMI w1allostatic_load w1dxHTN  w1HypercholesterolemiarxCV w1dxDiabetes w1cvdbr



mi impute chained (ologit) w1edubr w1smoke w1currdrugs w1allostatic_load (mlogit) w1dxHTN  w1HypercholesterolemiarxCV w1dxDiabetes w1cvdbr (regress)   w1hei2010_total_score  w1CES w1Energy_mean w1BMI  =w1Age Sex Race PovStat   if w1Age~=. & sample_finalobs==1, force augment noisily  add(5) rseed(1234) savetrace(tracefile, replace) 


save finaldata_imputedw1, replace

 

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\DATA_MANAGEMENT2.smcl",replace


///////STEP 8: SAMPLE SELECTION PROCEDURE////////////////////////////////////////////////////////

use finaldata_imputedw1,clear


////SAMPLE 1: INITIAL SAMPLE: N=3,720, N'=8,359///////


capture drop sample1obs
gen sample1obs=.
replace sample1obs=1 
replace sample1obs=0 if sample1obs~=1

tab sample1obs if _mi_m==0 



capture drop sample1part
gen sample1part=.
replace sample1part=1 if HNDwave==1
replace sample1part=0 if sample1part~=1 & HNDwave==1

tab sample1part if _mi_m==0


////SAMPLE 2: SAMPLE WITH COMPLETE NFL DATA AT EITHER VISITS 1 THROUGH 4: N=731, N'=2,167///////////////

capture drop sample2obs
gen sample2obs=.
replace sample2obs=1 if w1w3w4bayes1LnNFL~=.
replace sample2obs=0 if sample2obs~=1

tab sample2obs if _mi_m==0 



capture drop sample2part
gen sample2part=.
replace sample2part=1 if  HNDwave==1 & w1w3w4bayes1LnNFL~=.
replace sample2part=0 if sample2part~=1 & HNDwave==1

tab sample2part if _mi_m==0 


////SAMPLE 2A: SAMPLE WITH COMPLETE HCY DATA AT EITHER VISITS 1 THROUGH 4: N=1,460, N'=4,124: USE THIS FOR FLOWCHART///////////////

capture drop sample2aobs
gen sample2aobs=.
replace sample2aobs=1 if w1HCys~=.  & R_traj_GroupHCY~=.
replace sample2aobs=0 if sample2aobs~=1

tab sample2aobs if _mi_m==0 



capture drop sample2apart
gen sample2apart=.
replace sample2apart=1 if  HNDwave==1 & w1HCys~=.  & R_traj_GroupHCY~=.
replace sample2apart=0 if sample2apart~=1 & HNDwave==1

tab sample2apart if _mi_m==0 



////SAMPLE 3: SAMPLE WITH COMPLETE NFL AT  EITHER VISITS 1 THROUGH 4 AND HCY AT VISIT 1: FINAL SAMPLE FOR FLOWCHART: N=690, N'=2,048///////////////


capture drop sample3obs
gen sample3obs=.
replace sample3obs=1 if  w1w3w4bayes1LnNFL~=. & w1HCys~=.  & R_traj_GroupHCY~=.
replace sample3obs=0 if sample3obs~=1

tab sample3obs if _mi_m==0 



capture drop sample3part
gen sample3part=.
replace sample3part=1 if  HNDwave==1 & w1w3w4bayes1LnNFL~=. & w1HCys~=.  & R_traj_GroupHCY~=.
replace sample3part=0 if sample3part~=1 & HNDwave==1

tab sample3part if _mi_m==0 


save, replace




capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\DATA_MANAGEMENT3.smcl",replace

///////////////////////////////////MAIN ANALYSIS///////////////////////////////////////////////



///////////////METHODS SECTION//////////////////////


use finaldata_imputedw1,clear


**Mean follow-up time**

su timew1w3w4 if HNDwave==4 & _mi_m==0 & sample_finalobs==1 


**Sample selectivity**

reg w1Age sample_finalpart if _mi_m==0 & HNDwave==1
tab Sex sample_finalpart if _mi_m==0 & HNDwave==1, row col chi
tab Race sample_finalpart if _mi_m==0 & HNDwave==1, row col chi
tab PovStat sample_finalpart if _mi_m==0 & HNDwave==1, row col chi


////////////////////CATEGORICAL WEIGHT STATUS///////////////////////


capture drop w1WEIGHT_STATUS
mi passive: gen w1WEIGHT_STATUS=.
mi passive: replace w1WEIGHT_STATUS=1 if w1BMI<18.5
mi passive: replace w1WEIGHT_STATUS=0 if w1BMI>=18.5 & w1BMI<25
mi passive: replace w1WEIGHT_STATUS=2 if w1BMI>=25 & w1BMI<30
mi passive: replace w1WEIGHT_STATUS=3 if w1BMI>=30 & w1BMI~=.


save finaldata_imputedw1, replace

//////////////////////////MAIN EXPOSURE: HCY AT VISIT 1, LOG TRANSFORMATION////////////////////////////////////////

capture drop w1LnHCys
gen w1LnHCys=ln(w1HCys)

save, replace


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE1.smcl",replace



///////////////////TABLE 1: SAMPLE CHARACTERISTICS BY SEX AND BY RACE/////////////////////////

use finaldata_imputedw1,clear


capture drop w1LnCRP
gen w1LnCRP=ln(CRP)

save, replace


capture drop deltaLnNFLw1w4
gen deltaLnNFLw1w4=(LnNFLw4-LnNFLw1)/(w4Age-w1Age)

capture drop deltaLnNFLw1w3
gen deltaLnNFLw1w3=(LnNFLw3-LnNFLw1)/(w3Age-w1Age)


capture drop deltaLnNFLw3w4
gen deltaLnNFLw3w4=(LnNFLw4-LnNFLw3)/(w4Age-w3Age)

capture drop deltaLnNFLw1w4fin
egen deltaLnNFLw1w4fin=rmean(deltaLnNFLw1w4 deltaLnNFLw1w3 deltaLnNFLw3w4)

save, replace



////////////OVERALL/////////////
 
mi estimate: prop Sex  if HNDwave==1 & sample_finalpart==1 
mi estimate: mean w1Age  if HNDwave==1 & sample_finalpart==1 
mi estimate: prop Race  if HNDwave==1 & sample_finalpart==1 
mi estimate: prop PovStat  if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1edubr  if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1currdrugs if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1smoke1 if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1WEIGHT_STATUS if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1dxHTN if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1dxDiabetes if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1HypercholesterolemiarxCV if HNDwave==1 & sample_finalpart==1 
mi estimate: prop w1cvdbr if HNDwave==1 & sample_finalpart==1 
mi estimate: prop R_traj_GroupHCY if HNDwave==1 & sample_finalpart==1 


mi estimate: mean w1hei2010_total_score if HNDwave==1 & sample_finalpart==1 
mi estimate: mean w1Energy_mean if HNDwave==1 & sample_finalpart==1 
mi estimate: mean w1CES if HNDwave==1 & sample_finalpart==1 

mi estimate: mean w1BMI if HNDwave==1 & sample_finalpart==1 
mi estimate: mean w1allostatic_load if HNDwave==1 & sample_finalpart==1 

mi estimate: mean LnNFLw1 if HNDwave==1 & sample_finalpart==1 
mi estimate: mean LnNFLw4 if HNDwave==1 & sample_finalpart==1 
mi estimate: mean deltaLnNFLw1w4fin if HNDwave==1 & sample_finalpart==1 

mi estimate: mean w1LnHCys if HNDwave==1 & sample_finalpart==1
mi estimate: mean w3LnHCys if HNDwave==1 & sample_finalpart==1
mi estimate: mean w4LnHCys if HNDwave==1 & sample_finalpart==1


save, replace

////////////////////////////////WOMEN////////////////////////////

mi estimate: mean w1Age  if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop Race  if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop PovStat  if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1edubr  if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1currdrugs if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1smoke if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1WEIGHT_STATUS if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1dxHTN if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1dxDiabetes if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1HypercholesterolemiarxCV if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop w1cvdbr if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: prop R_traj_GroupHCY if HNDwave==1 & sample_finalpart==1 & Sex==1


mi estimate: mean w1hei2010_total_score if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean w1Energy_mean if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean w1CES if HNDwave==1 & sample_finalpart==1 & Sex==1

mi estimate: mean w1BMI if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean w1allostatic_load if HNDwave==1 & sample_finalpart==1 & Sex==1


mi estimate: mean LnNFLw1 if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean LnNFLw4 if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean deltaLnNFLw1w4fin if HNDwave==1 & sample_finalpart==1 & Sex==1

mi estimate: mean w1LnHCys if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean w3LnHCys if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean w4LnHCys if HNDwave==1 & sample_finalpart==1 & Sex==1


save, replace

////////////////////////////////MEN////////////////////////////
mi estimate: mean w1Age  if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop Race  if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop PovStat  if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1edubr  if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1currdrugs if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1smoke if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1WEIGHT_STATUS if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1dxHTN if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1dxDiabetes if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1HypercholesterolemiarxCV if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop w1cvdbr if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: prop R_traj_GroupHCY if HNDwave==1 & sample_finalpart==1 & Sex==2


mi estimate: mean w1hei2010_total_score if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean w1Energy_mean if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean w1CES if HNDwave==1 & sample_finalpart==1 & Sex==2

mi estimate: mean w1BMI if HNDwave==1 & sample_finalpart==1 & Sex==1
mi estimate: mean w1allostatic_load if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean LnNFLw1 if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean LnNFLw4 if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean deltaLnNFLw1w4fin if HNDwave==1 & sample_finalpart==1 & Sex==2

mi estimate: mean w1LnHCys if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean w3LnHCys if HNDwave==1 & sample_finalpart==1 & Sex==2
mi estimate: mean w4LnHCys if HNDwave==1 & sample_finalpart==1 & Sex==2


save, replace


////////////////////////////////WHITES////////////////////////////

mi estimate: mean w1Age  if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop Sex if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop PovStat  if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1edubr  if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1currdrugs if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1smoke if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1WEIGHT_STATUS if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1dxHTN if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1dxDiabetes if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1HypercholesterolemiarxCV if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop w1cvdbr if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: prop R_traj_GroupHCY if HNDwave==1 & sample_finalpart==1 & Race==1

mi estimate: mean w1hei2010_total_score if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean w1Energy_mean if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean w1CES if HNDwave==1 & sample_finalpart==1 & Race==1

mi estimate: mean w1BMI if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean w1allostatic_load if HNDwave==1 & sample_finalpart==1 & Race==1


mi estimate: mean LnNFLw1 if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean LnNFLw4 if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean deltaLnNFLw1w4fin if HNDwave==1 & sample_finalpart==1 & Race==1

mi estimate: mean w1LnHCys if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean w3LnHCys if HNDwave==1 & sample_finalpart==1 & Race==1
mi estimate: mean w4LnHCys if HNDwave==1 & sample_finalpart==1 & Race==1


save, replace

////////////////////////////////AA////////////////////////////
mi estimate: mean w1Age  if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop Sex if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop PovStat  if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1edubr  if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1currdrugs if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1smoke if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1WEIGHT_STATUS if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1dxHTN if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1dxDiabetes if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1HypercholesterolemiarxCV if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop w1cvdbr if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: prop R_traj_GroupHCY if HNDwave==1 & sample_finalpart==1 & Race==2


mi estimate: mean w1hei2010_total_score if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean w1Energy_mean if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean w1CES if HNDwave==1 & sample_finalpart==1 & Race==2

mi estimate: mean w1BMI if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean w1allostatic_load if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean LnNFLw1 if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean LnNFLw4 if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean deltaLnNFLw1w4fin if HNDwave==1 & sample_finalpart==1 & Race==2

mi estimate: mean w1LnHCys if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean w3LnHCys if HNDwave==1 & sample_finalpart==1 & Race==2
mi estimate: mean w4LnHCys if HNDwave==1 & sample_finalpart==1 & Race==2


save, replace


****DIFFERENCES BY SEX*****

mi estimate: reg w1Age Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit Race Sex  if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit PovStat Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1edubr Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1currdrugs Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1smoke Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1WEIGHT_STATUS Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1dxHTN Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1dxDiabetes Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1HypercholesterolemiarxCV Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1cvdbr Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit R_traj_GroupHCY Sex if HNDwave==1 & sample_finalpart==1 



mi estimate: reg w1hei2010_total_score Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1Energy_mean Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1CES Sex if HNDwave==1 & sample_finalpart==1 

mi estimate: reg w1BMI Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1allostatic_load Sex if HNDwave==1 & sample_finalpart==1 


mi estimate: reg LnNFLw1 Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg LnNFLw4 Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg deltaLnNFLw1w4fin Sex if HNDwave==1 & sample_finalpart==1 

mi estimate: reg w1LnHCys Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w3LnHCys Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w4LnHCys Sex if HNDwave==1 & sample_finalpart==1 



****DIFFERENCES BY RACE*****


mi estimate: reg w1Age Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit Sex Race  if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit PovStat Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1edubr Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1currdrugs Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1smoke Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1WEIGHT_STATUS Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1dxHTN Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1dxDiabetes Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1HypercholesterolemiarxCV Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1cvdbr Race if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit R_traj_GroupHCY Race if HNDwave==1 & sample_finalpart==1 


mi estimate: reg w1hei2010_total_score Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1Energy_mean Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1CES Race if HNDwave==1 & sample_finalpart==1 

mi estimate: reg w1BMI Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1allostatic_load Race if HNDwave==1 & sample_finalpart==1 


mi estimate: reg LnNFLw1 Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg LnNFLw4 Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg deltaLnNFLw1w4fin Race if HNDwave==1 & sample_finalpart==1 

mi estimate: reg w1LnHCys Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w3LnHCys Race if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w4LnHCys Race if HNDwave==1 & sample_finalpart==1 



save, replace


*****************DIFFERENCES BY SEX AND RACE, ADJUSTED FOR AGE AND POVERTY STATUS********************

mi estimate: reg w1Age Race Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: reg Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit Sex Race w1Age PovStat  if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit PovStat Race w1Age Sex if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1edubr Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1currdrugs Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1smoke Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1WEIGHT_STATUS Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1dxHTN Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1dxDiabetes Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1HypercholesterolemiarxCV Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit w1cvdbr Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: mlogit R_traj_GroupHCY w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 


mi estimate: reg w1hei2010_total_score Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1Energy_mean Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1CES Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 

mi estimate: reg w1BMI Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: reg w1allostatic_load Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 


mi estimate: reg LnNFLw1 Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: reg LnNFLw4 Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 
mi estimate: reg deltaLnNFLw1w4fin Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1 

mi estimate: reg w1LnHCys Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1
mi estimate: reg w3LnHCys Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1
mi estimate: reg w4LnHCys Race w1Age Sex PovStat if HNDwave==1 & sample_finalpart==1



save, replace


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2_3.smcl",replace


//////////////////TABLES 2 and 3: ASSOCIATION OF HOMOCYSTEINE AT VISIT 1 AND TRAJECTORY  WITH NFL STATUS AND CHANGE: MIXED-EFECTS REGRESSION MODELS: OVERALL, BY SEX AND BY RACE////////////

use finaldata_imputedw1,clear


***Centering of main variables********

***w1BMI and w1w3w4bayes1BMI****

su w1BMI
capture drop w1BMIcenter
gen w1BMIcenter=w1BMI-30

su w1w3w4bayes1BMI
capture drop w1w3w4bayes1BMIcenter
gen w1w3w4bayes1BMIcenter=w1w3w4bayes1BMI-.0867692 


save, replace

capture drop zw1BMIcenter
egen zw1BMIcenter=std(w1BMIcenter)

save, replace

su w1CES
capture drop w1CEScenter
gen w1CEScenter=w1CES-15 

su w1hei2010_total_score
capture drop w1hei2010_total_scorecenter
gen w1hei2010_total_scorecenter=w1hei2010_total_score-42.6

su w1Energy_mean
capture drop w1Energy_meancenter
gen w1Energy_meancenter=w1Energy_mean-2007

save, replace




su w1allostatic_load
capture drop w1allostatic_loadcenter
gen w1allostatic_loadcenter=w1allostatic_load-1.91

capture drop w1w3w4bayes1allostatic_loadcent
su w1w3w4bayes1allostatic_load
gen w1w3w4bayes1allostatic_loadcent=w1w3w4bayes1allostatic_load-(0.012)


capture drop w1LnHCyscent
su w1LnHCys
gen w1LnHCyscent=w1LnHCys-2.15


save, replace

capture drop Agecenter50
gen Agecenter50=Age-50

save, replace

////////////////////////////////////////////Z-SCORING OF OUTCOME, EXPOSURE AND TIME VARIABLES///////////////////////

capture drop zLnNFL
egen zLnNFL=std(LnNFL) if sample_finalobs==1 

capture drop zw1BMIcenter
egen zw1BMIcenter=std(w1BMIcenter) if sample_finalobs==1

capture drop zw1LnHCyscent
egen zw1LnHCyscent=std(w1LnHCyscent) if sample_finalobs==1


capture drop ztimew1w3w4
egen ztimew1w3w4=std(timew1w3w4) if sample_finalobs==1

save, replace


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2A.smcl",replace


use finaldata_imputedw1,clear


/////////////////////////////////////////TABLE 2A: HCYs at visit 1//////////////////////////////////////////////

///////////////////////////OVERALL: VISIT 1 HOMOCYSTEINE///////////////////////////////

*******MODEL 0: RAW******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 || HNDID: timew1w3w4


*****MODEL 0: STD********

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4







///////////////////////////INTERACTION BY SEX: VISIT 1 HOMOCYSTEINE///////////////////////////////


*******MODEL 0: ******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Sex  if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 1******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Sex c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Sex c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



///////////////////////////INTERACTION BY RACE: VISIT 1 HOMOCYSTEINE///////////////////////////////


*******MODEL 0: ******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Race  if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 1******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Race c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Race c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



///////////////AMONG WOMEN////////////////////////////


*******MODEL 0: RAW******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4


*****MODEL 0: STD********

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



/////////////////AMONG MEN////////////////////////////


*******MODEL 0: RAW******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4


*****MODEL 0: STD********

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: 


///////////////AMONG WHITES////////////////////////////


*******MODEL 0: RAW******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4


*****MODEL 0: STD********

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



/////////////////AMONG AFRICAN AMERICANS////////////////////////////

*******MODEL 0: RAW******


mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4


*****MODEL 0: STD********

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4


save, replace

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2B.smcl",replace


use finaldata_imputedw1,clear


/////////////////////////////////////////TABLE 2B: GBTM HCys//////////////////////////////////////////////

///////////////////////////OVERALL: VISIT 1 HOMOCYSTEINE///////////////////////////////

*******MODEL 0: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4  if sample_finalobs==1 || HNDID: timew1w3w4





*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4




///////////////////////////INTERACTION BY SEX: VISIT 1 HOMOCYSTEINE///////////////////////////////


*******MODEL 0******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Sex  if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 1******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Sex c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Sex c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



///////////////////////////INTERACTION BY RACE: VISIT 1 HOMOCYSTEINE///////////////////////////////

******MODEL 0*******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Race  if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 1******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Race c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Race c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



///////////////AMONG WOMEN////////////////////////////

*******MODEL 0: RAW************

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4  if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4






*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4




/////////////////AMONG MEN////////////////////////////



*******MODEL 0: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4  if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4






*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4



///////////////AMONG WHITES////////////////////////////

*******MODEL 0: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4  if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4




*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



/////////////////AMONG AFRICAN AMERICANS////////////////////////////

*******MODEL 0: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4  if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4


save, replace

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURE3.smcl",replace


use finaldata_imputedw1,clear

mi extract 1

save finaldata_imputedw1_one, replace


mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Sex c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4

margins, at(c.timew1w3w4=(0(1)12) R_traj_GroupHCY=(1(1)3)) 


marginsplot, recast(line) recastci(rarea) ciopt(color(gs10) alwidth(none) fintensity(90)) ci1opt(color(gs15) alwidth(none) fintensity(90)) ci2opt(color(gs12) alwidth(none) fintensity(90)) plotopts(lc(gs0) lpattern(solid)) plot1opts(lc(gs0) lpattern(dot)) plot2opts(lc(gs0) lpattern(dash)) legend(order(1 "Low HCYtraj" 2 "Medium HCYtraj" 3 "High HCYtraj") ) 

graph save "FIGURE3.gph",replace 




capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURES1.smcl",replace


use finaldata_imputedw1,clear



corr w1w3w4bayes1LnNFL deltaLnNFLw1w4fin if sample_finalobs==1 & _mi_m==0


scatter w1w3w4bayes1LnNFL deltaLnNFLw1w4fin if sample_finalobs==1 & _mi_m==0


graph save "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\FIGURES1.gph",replace


**********************************************TIME-DEPENDENT LNHCY analysis***************************************************************
capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2C_IMPUTATIONS.smcl",replace



use HANDLS_PAPER68_NFLHCY,clear
save finaldata_imputedlong, replace

sort HNDID HNDwave

capture drop ID
gen ID=_n


save, replace

**Covariates to be imputed at wave 1: w1edubr w1smoke w1currdrugs  w1SRH w1HypercholesterolemiarxCV w1dxDiabetes w1cvdbr w1CES w1hei2010_total_score w1Energy_mean**

use finaldata_imputedlong,clear

capture set matsize 11000

capture mi set flong

capture mi xtset, clear

capture mi stset, clear


mi xtset HNDID HNDwave

save, replace

tab HNDwave 


su Age Sex Race PovStat edubr currdrugs smoke  SRH hei2010_total_score Energy_mean CES  BMI allostatic_load dxHTN  HypercholesterolemiarxCV dxDiabetes cvdbr invmillsfinal  if HNDwave==1



replace smoke=. if smoke==9
save, replace

replace currdrugs=. if currdrugs==9
save, replace

replace SRH=. if SRH==9
save, replace

mi unregister HNDID HNDwave Age Sex Race PovStat edubr currdrugs smoke  SRH hei2010_total_score Energy_mean CES BMI allostatic_load dxHTN  HypercholesterolemiarxCV dxDiabetes cvdbr invmillsfinal

mi register imputed  edubr smoke currdrugs  SRH hei2010_total_score Energy_mean CES BMI allostatic_load dxHTN  HypercholesterolemiarxCV dxDiabetes cvdbr



mi impute chained (ologit) edubr smoke currdrugs allostatic_load (mlogit) dxHTN  HypercholesterolemiarxCV dxDiabetes cvdbr (regress)   hei2010_total_score  CES Energy_mean BMI  =Age Sex Race PovStat   if sample_finalobs==1, force augment noisily  add(5) rseed(1234) savetrace(tracefile, replace) 


save finaldata_imputedlong, replace

 

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2C.smcl",replace

use finaldata_imputedlong,clear


***Centering of main variables********

***BMI****

su BMI
capture drop BMIcenter
gen BMIcenter=BMI-30

save, replace

capture drop zBMIcenter
egen zBMIcenter=std(BMIcenter)

save, replace

su CES
capture drop CEScenter
gen CEScenter=CES-15 

su hei2010_total_score
capture drop hei2010_total_scorecenter
gen hei2010_total_scorecenter=hei2010_total_score-42.6

su Energy_mean
capture drop Energy_meancenter
gen Energy_meancenter=Energy_mean-2007

save, replace




su allostatic_load
capture drop allostatic_loadcenter
gen allostatic_loadcenter=allostatic_load-1.91


capture drop LnHCyscent
su LnHCys
gen LnHCyscent=LnHCys-2.15


save, replace

capture drop Agecenter50
gen Agecenter50=Age-50

save, replace

////////////////////////////////////////////Z-SCORING OF OUTCOME, EXPOSURE AND TIME VARIABLES///////////////////////

capture drop zLnNFL
egen zLnNFL=std(LnNFL) if sample_finalobs==1 

capture drop zBMIcenter
egen zBMIcenter=std(BMIcenter) if sample_finalobs==1

capture drop zLnHCyscent
egen zLnHCyscent=std(LnHCyscent) if sample_finalobs==1


capture drop ztimew1w3w4
egen ztimew1w3w4=std(timew1w3w4) if sample_finalobs==1

save, replace


/////////////////////////////////////////TABLE 2C: TIME-DEPENDENT HCYs//////////////////////////////////////////////

///////////////////////////OVERALL:///////////////////////////////




*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4  if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4  if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4







///////////////////////////INTERACTION BY SEX: TIME-DEPENDENT HCYs///////////////////////////////


*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Sex  if sample_finalobs==1  || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4##Sex  if sample_finalobs==1  || HNDID: timew1w3w4

*******MODEL 1******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Sex c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Sex c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



///////////////////////////INTERACTION BY RACE: TIME-DEPENDENT HCYs///////////////////////////////



*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Race  if sample_finalobs==1  || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4##Race  if sample_finalobs==1  || HNDID: timew1w3w4




*******MODEL 1******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Race c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Race c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 || HNDID: timew1w3w4



///////////////AMONG WOMEN////////////////////////////



*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==1 || HNDID: timew1w3w4



/////////////////AMONG MEN////////////////////////////


*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4


*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Sex==2 || HNDID: 


///////////////AMONG WHITES////////////////////////////


*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==1 || HNDID: timew1w3w4



/////////////////AMONG AFRICAN AMERICANS////////////////////////////


*******MODEL 0: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4



*******MODEL 0: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4  if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobs==1 & Race==2 || HNDID: timew1w3w4


save, replace

capture log close



**********************************************SENSITIIVTY ANALYSIS EXCLUDING NON-FASTING INDIVIDUALS*************************************************



capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2A_SENS.smcl",replace

******************TABLE 2A: v1 Hcy****************************
use finaldata_imputedw1,clear





capture drop sample_finalobsSENS
mi passive: gen sample_finalobsSENS=.
mi passive: replace sample_finalobsSENS=1 if sample_finalobs==1 & w1Fasting==2
mi passive: replace sample_finalobsSENS=0 if sample_finalobsSENS~=1



/////////////////////////////////////////TABLE 2A: HCYs at visit 1//////////////////////////////////////////////

///////////////////////////OVERALL: VISIT 1 HOMOCYSTEINE///////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4







///////////////////////////INTERACTION BY SEX: VISIT 1 HOMOCYSTEINE///////////////////////////////



*******MODEL 1******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Sex c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Sex c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



///////////////////////////INTERACTION BY RACE: VISIT 1 HOMOCYSTEINE///////////////////////////////


*******MODEL 1******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Race c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4##Race c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



///////////////AMONG WOMEN////////////////////////////

*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4



/////////////////AMONG MEN////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: 


///////////////AMONG WHITES////////////////////////////

*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4



/////////////////AMONG AFRICAN AMERICANS////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.w1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zw1LnHCyscent##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4


save, replace

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2BSENS.smcl",replace


******************TABLE 2B: HCY Trajectories******************


/////////////////////////////////////////TABLE 2B: GBTM HCys//////////////////////////////////////////////

///////////////////////////OVERALL: VISIT 1 HOMOCYSTEINE///////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4




///////////////////////////INTERACTION BY SEX: VISIT 1 HOMOCYSTEINE///////////////////////////////



*******MODEL 1******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Sex c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Sex c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



///////////////////////////INTERACTION BY RACE: VISIT 1 HOMOCYSTEINE///////////////////////////////


*******MODEL 1******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Race c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4##Race c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



///////////////AMONG WOMEN////////////////////////////

*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4






*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4




/////////////////AMONG MEN////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4






*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4



///////////////AMONG WHITES////////////////////////////

*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4




*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4



/////////////////AMONG AFRICAN AMERICANS////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 w1edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL R_traj_GroupHCY##c.timew1w3w4 c.w1BMIcenter##c.timew1w3w4 c.w1allostatic_loadcenter##c.timew1w3w4 c.w1dxHTN##c.timew1w3w4 w1dxDiabetes##c.timew1w3w4 w1HypercholesterolemiarxCV##c.timew1w3w4  w1cvdbr##c.timew1w3w4   c.w1Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  w1edubr##c.timew1w3w4 w1smoke##c.timew1w3w4 w1currdrugs##c.timew1w3w4 c.w1CEScenter##c.timew1w3w4 c.w1hei2010_total_scorecenter##c.timew1w3w4 c.w1Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4


save, replace



capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\HANDLS_PAPER68_NFLHCY\OUTPUT\TABLE2CSENS.smcl",replace

use finaldata_imputedlong,clear




capture drop sample_finalobsSENS
mi passive: gen sample_finalobsSENS=.
mi passive: replace sample_finalobsSENS=1 if sample_finalobs==1 & w1Fasting==2
mi passive: replace sample_finalobsSENS=0 if sample_finalobsSENS~=1


save, replace

tab sample_finalobsSENS


******************TABLE 2C: Concurrent Hcy*******************


/////////////////////////////////////////TABLE 2C: TIME-DEPENDENT HCYs//////////////////////////////////////////////

///////////////////////////OVERALL:///////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4







///////////////////////////INTERACTION BY SEX: TIME-DEPENDENT HCYs///////////////////////////////



*******MODEL 1******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Sex c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Sex c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



///////////////////////////INTERACTION BY RACE: TIME-DEPENDENT HCYs///////////////////////////////


*******MODEL 1******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Race c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4


*******MODEL 2******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4##Race c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 || HNDID: timew1w3w4



///////////////AMONG WOMEN////////////////////////////

*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==1 || HNDID: timew1w3w4



/////////////////AMONG MEN////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Sex==2 || HNDID: 


///////////////AMONG WHITES////////////////////////////

*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==1 || HNDID: timew1w3w4



/////////////////AMONG AFRICAN AMERICANS////////////////////////////



*******MODEL 1: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4



*******MODEL 1: STD******

mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4 edubr##c.timew1w3w4 c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4





*******MODEL 2: RAW******

mi estimate: mixed LnNFL c.LnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4

*******MODEL 2: STD******


mi estimate: mixed zLnNFL c.zLnHCyscent##c.timew1w3w4 c.BMIcenter##c.timew1w3w4 c.allostatic_loadcenter##c.timew1w3w4 c.dxHTN##c.timew1w3w4 dxDiabetes##c.timew1w3w4 HypercholesterolemiarxCV##c.timew1w3w4  cvdbr##c.timew1w3w4   c.Agecenter##c.timew1w3w4 c.Sex##c.timew1w3w4 c.Race##c.timew1w3w4 c.PovStat##c.timew1w3w4  edubr##c.timew1w3w4 smoke##c.timew1w3w4 currdrugs##c.timew1w3w4 c.CEScenter##c.timew1w3w4 c.hei2010_total_scorecenter##c.timew1w3w4 c.Energy_meancenter##c.timew1w3w4  c.invmillsfinal##c.timew1w3w4 if sample_finalobsSENS==1 & Race==2 || HNDID: timew1w3w4


save, replace

capture log close


