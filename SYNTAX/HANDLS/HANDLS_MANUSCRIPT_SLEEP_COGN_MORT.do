cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\DATA"

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\OUTPUT\DATA_MANAGEMENT.smcl"


***STEP 0: PRELIMINARY DATA MANAGEMENT**

use 2023-04-07_sleepcogmort,clear
capture rename HNDid HNDID
sort HNDID
save, replace

use DOVw3,clear
sort HNDIDAB
save, replace

use 2023-04-07_sleepcogmort,clear
merge HNDID using DOVw3
save HANDLS_MANUSRIPT_SLEEP_COGN_MORT,replace


**Age at death**
capture drop Age_death
gen  Age_death=Age+(DOD-DOV)/365.25

su Age_death,det
histogram Age_death

**Died**
capture drop died
gen Died=1 if Age_death~=.
replace Died=0 if Died~=1

tab Died


**Age follow-up: Time variable**

capture drop Age_follow
gen Age_follow=Age+(mdy(1,1,2020)-DOV)/365.25 if Died==0
replace Age_follow=Age_death if Died==1

save, replace

**Demographics**
tab Sex
tab Race
tab PovStat
su Age

save, replace


stset Age_follow, failure(Died==1) time0(Age) scale(1)


**STEP 1: SUMMARIZE SLEEP VARIABLES***


**SLEEP SUB-SCALES and global score (missing sleep efficiency)**


**Wave	File	Variable
**name	Variable label	Factor levels
**3	ACASIscales	PSQC1	PSQ Sleep quality	
**3	ACASIscales	PSQC2	PSQ Sleep latency	
**3	ACASIscales	PSQC3	PSQ Sleep duration	
**3	ACASIscales	PSQC5	PSQ Sleep disturbances	
**3	ACASIscales	PSQC6	PSQ Sleep medication use	
**3	ACASIscales	PSQC7	PSQ Daytime dysfunction	


su PSQC7 PSQC6 PSQC5 PSQC3 PSQC1 PSQglobal,det



**STEP 2: GENERATE NORMALIZED MMSE**

su MMStot

capture drop MMStotnorm
gen MMStotnorm=.
replace MMStotnorm=0 if MMStot==0
replace MMStotnorm=2.91 if MMStot==1
replace MMStotnorm=5.48 if MMStot==2
replace MMStotnorm=7.76 if MMStot==3
replace MMStotnorm=9.77 if MMStot==4
replace MMStotnorm=11.57 if MMStot==5
replace MMStotnorm=13.19 if MMStot==6
replace MMStotnorm=14.67 if MMStot==7
replace MMStotnorm=16.05 if MMStot==8
replace MMStotnorm=17.37 if MMStot==9
replace MMStotnorm=18.68 if MMStot==10
replace MMStotnorm=20.01 if MMStot==11
replace MMStotnorm=21.38 if MMStot==12
replace MMStotnorm=22.83 if MMStot==13
replace MMStotnorm=24.39 if MMStot==14
replace MMStotnorm=26.07 if MMStot==15
replace MMStotnorm=27.91 if MMStot==16
replace MMStotnorm=29.93 if MMStot==17
replace MMStotnorm=32.17 if MMStot==18
replace MMStotnorm=34.64 if MMStot==19
replace MMStotnorm=37.37 if MMStot==20
replace MMStotnorm=40.40 if MMStot==21
replace MMStotnorm=43.70 if MMStot==22
replace MMStotnorm=47.40 if MMStot==23
replace MMStotnorm=51.44 if MMStot==24
replace MMStotnorm=55.98 if MMStot==25
replace MMStotnorm=61.18 if MMStot==26
replace MMStotnorm=67.25 if MMStot==27
replace MMStotnorm=74.61 if MMStot==28
replace MMStotnorm=84.32 if MMStot==29
replace MMStotnorm=100 if MMStot==30

save, replace


capture drop selectmms
gen selectmms=.
replace selectmms=1 if tagMMS==1 & MMStot~=.
replace selectmms=0 if selectmms~=1 & MMStot~=.
tab selectmms

su MMStotnorm if selectmms==1

histogram MMStotnorm if selectmms==1

save, replace


**STEP 3: GENERATE ALL OTHER COVARIATES**

// EDUCATION//

tab EducationYr 

capture drop w3edubr
gen w3edubr=.
replace w3edubr=1 if EducationYr>=1 & EducationYr<=8
replace w3edubr=2 if EducationYr>=9 & EducationYr<=12
replace w3edubr=3 if EducationYr>=13 & EducationYr~=.

tab w3edubr 
tab w3edubr EducationYr

save, replace


//LIFESTYLE FACTORS: SMOKING AND DRUG USE: CigaretteStatus and MarijCurr, CokeCurr, OpiateCurr//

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

tab  CigaretteStatus
su CigaretteStatus

capture drop smoke
gen smoke=.
replace smoke=1 if CigaretteStatus==4 
replace smoke=0 if CigaretteStatus~=4 & CigaretteStatus~=.
replace smoke=9 if smoke==.

tab smoke CigaretteStatus

capture drop smoke1 smoke9
gen smoke1=1 if smoke==1
replace smoke1=0 if smoke~=1

gen smoke9=1 if smoke==9
replace smoke9=0 if smoke~=9

sort HNDID

save, replace

// CES-D, BMI, SELF-RATED HEALTH AND CO-MORBIND CONDITIONS//


tab SF01


capture drop SRH
gen SRH=.
replace SRH=1 if SF01==1 | SF01==2
replace SRH=2 if SF01==3
replace SRH=3 if SF01==4 | SF01==5


tab SRH

save, replace

su dxHTN dxDiabetes

tab1 dxHTN dxDiabetes


tab1 CVhighChol rxCholesterolemia

capture drop HypercholesterolemiarxCV
gen HypercholesterolemiarxCV=.
replace HypercholesterolemiarxCV=1 if CVhighChol==2 | rxCholesterolemia==2
replace HypercholesterolemiarxCV=0 if HypercholesterolemiarxCV~=1 & CVhighChol~=. & rxCholesterolemia~=.

tab HypercholesterolemiarxCV 

tab HypercholesterolemiarxCV  CVhighChol
tab HypercholesterolemiarxCV rxCholesterolemia

save, replace

tab1  CVaFib CVangina CVcad CVchf CVmi

capture drop cvdbr
gen cvdbr=.
replace cvdbr=1 if CVaFib==2 | CVangina==2 | CVcad==2 | CVchf==2 | CVmi==2
replace cvdbr=0 if cvdbr~=1 & CVaFib~=. & CVangina~=. & CVcad~=. & CVchf~=. & CVmi~=.


tab cvdbr


sort HNDID
save, replace

//OTHER DIETARY FACTORS, Wave 1//


**Energy intake**

capture drop Energy_mean
gen Energy_mean=(Energy_d1+Energy_d2)/2

su Energy_mean
histogram Energy_mean


**HEI**

su hei2010_total_score
histogram hei2010_total_score

**CES-D**
su CES

**WRATtotal**
su WRATtotal


sort HNDID

save, replace



**STEP 4: FIGURE 1: SAMPLE SELECTION PROCESS** 

**INITAL SAMPLE WITH WAVE 3 DEMOGRAPHICS: sample1, n=2,468**
capture drop sample1
gen sample1=1 if Age~=.
replace sample1=0 if sample1~=1
tab sample1


**COMPLETE SLEEP DATA: sample2: n=1,548**
capture drop sample2
gen sample2=1 if sample1==1 & PSQglobal~=.
replace sample2=0 if sample2~=1

tab sample2


**COMPLETE MMSE DATA: sample3: n=1,933**
capture drop sample3
gen sample3=1 if sample1==1 & MMStotnorm~=. & selectmms==1
replace sample3=0 if sample3~=1

tab sample3


**COMPLETE DATA ON BOTH SLEEP AND MMSE: sample4: n=1,364**
capture drop sample4
gen sample4=1 if sample1==1 & sample2==1 & sample3==1
replace sample4=0 if sample4~=1


tab sample4



capture drop sample_final
gen sample_final=sample4

save, replace


*****PRELIMINARY FINDINGS**
stcox MMStotnorm Age Sex Race PovStat i.w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES  PSQglobal  

stcox  Age Sex Race PovStat i.w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES  c.PSQglobal##c.MMStotnorm 
stcox  Age Sex Race PovStat i.w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES  MMStotnorm if PSQglobal<=7
stcox  Age Sex Race PovStat i.w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES  MMStotnorm if PSQglobal>7
stcox  Age Sex Race PovStat i.w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES  PSQglobal if MMStotnorm<=75
stcox  Age Sex Race PovStat i.w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES  PSQglobal if MMStotnorm>75


save, replace

**STEP 5: MI IMPUTE THE COVARIATES**
use  HANDLS_MANUSRIPT_SLEEP_COGN_MORT,clear


save finaldata_unimputed, replace

sort HNDID 

save, replace

set matsize 11000

capture mi set, clear

mi set flong

capture mi stset, clear

mi stset Age_follow if sample_final==1, failure(Died==1) enter(Age) origin(Age) scale(1)


mi unregister w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES

mi register imputed  w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES

tab1 w3edubr WRATtotal currdrugs smoke SRH cvdbr Energy_mean hei2010_total_score  BMI CES

recode currdrugs 9=.
recode smoke 9=.


save, replace



mi impute chained (mlogit) w3edubr currdrugs smoke SRH cvdbr (regress) WRATtotal Energy_mean hei2010_total_score BMI CES= Age Sex Race PovStat, force augment noisily  add(5) rseed(1234) savetrace(tracefile, replace) 



save finaldata_imputed, replace

sort HNDID

save, replace

save finaldata_imputed_FINAL, replace


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\OUTPUT\TABLE1CORR.smcl"


**STEP 6: MAIN ANALYSIS**

use finaldata_imputed_FINAL,clear

************TABLE 1: SAMPLE CHARACTERISTICS BY SEX AND BY RACE**************************

**Overall**

foreach x1 of varlist Sex Race PovStat w3edubr currdrugs smoke SRH cvdbr Died MMSEnorm_group PSQIglobal_group { 
mi estimate: prop `x1' if sample_final==1 
}

foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMStotnorm {
mi estimate: mean `x2' if sample_final==1
}

**Women**

foreach x1 of varlist Race PovStat w3edubr currdrugs smoke SRH cvdbr Died MMSEnorm_group PSQIglobal_group { 
mi estimate: prop `x1' if sample_final==1 & Sex==1
}

foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMStotnorm {
mi estimate: mean `x2' if sample_final==1 & Sex==1
}

**Men**

foreach x1 of varlist Race PovStat w3edubr currdrugs smoke SRH cvdbr Died MMSEnorm_group PSQIglobal_group { 
mi estimate: prop `x1' if sample_final==1 & Sex==2
}

foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMStotnorm {
mi estimate: mean `x2' if sample_final==1 & Sex==2
}


**White**

foreach x1 of varlist Sex  PovStat w3edubr currdrugs smoke SRH cvdbr Died MMSEnorm_group PSQIglobal_group { 
mi estimate: prop `x1' if sample_final==1 & Race==1
}

foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMStotnorm {
mi estimate: mean `x2' if sample_final==1 & Race==1
}

**AA**

foreach x1 of varlist Sex  PovStat w3edubr currdrugs smoke SRH cvdbr Died MMSEnorm_group PSQIglobal_group { 
mi estimate: prop `x1' if sample_final==1 & Race==2
}

foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMStotnorm {
mi estimate: mean `x2' if sample_final==1 & Race==2
}


**Difference by Sex and by Race**

foreach x1 of varlist Race PovStat w3edubr currdrugs smoke SRH cvdbr Died MMSEnorm_group PSQIglobal_group {
mi estimate: mlogit `x1' Sex if sample_final==1
}


foreach x1 of varlist Sex PovStat w3edubr currdrugs smoke SRH cvdbr Died  MMSEnorm_group  PSQIglobal_group {
mi estimate: mlogit `x1' Race if sample_final==1
}


foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMStotnorm {
mi estimate: reg `x2' Sex if sample_final==1
}



foreach x2 of varlist Age WRATtotal Energy_mean hei2010_total_score  BMI CES PSQglobal PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 MMSEnorm_group {
mi estimate: reg `x2' Race if sample_final==1
}

save, replace

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\OUTPUT\TABLE2.smcl"


use finaldata_imputed_FINAL,clear

capture drop MMSEnorm_group
xtile MMSEnorm_group=MMStotnorm, nq(2)

capture drop PSQIglobal_group
xtile PSQIglobal_group=PSQglobal, nq(2)

save, replace 


************TABLE 2: COX PH MODEL FOR SLEEP MEASURES, NORMALIZED MMSE AND ALL-CAUSE MORTALITY****

**********************************SLEEP MEASURES AS EXPOSURE******************************************

***********************REDUCED MODEL***************************************
**Overall**

foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat   `x' if sample_final==1 
}

**Interaction**
foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat   c.`x'##c.MMSEnorm_group if sample_final==1
}

**Stratified by MMSE group**
foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat   `x' if sample_fina==1 & MMSEnorm_group==1
}

foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat   `x' if sample_fina==1 & MMSEnorm_group==2
}

save, replace


**********************FULL MODEL*****************************************
**Overall**

foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  `x' if sample_final==1 
}

**Interaction**
foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  c.`x'##c.MMSEnorm_group if sample_final==1
}

**Stratified by MMSE group**
foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  `x' if sample_fina==1 & MMSEnorm_group==1
}

foreach x of varlist PSQC1 PSQC2 PSQC3 PSQC5 PSQC6 PSQC7 PSQglobal {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  `x' if sample_fina==1 & MMSEnorm_group==2
}

save, replace


**********************************NORMALIZED MMSE (ABOVE VS. BELOW MEDIAN) AS EXPOSURE******************************************

***********************REDUCED MODEL***************************************
**Overall**

foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat   `x' if sample_final==1 
}

**Interaction**
foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat   c.`x'##c.PSQIglobal_group if sample_final==1
}

**Stratified by MMSE group**
foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat   `x' if sample_fina==1 & PSQIglobal_group==1
}

foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat   `x' if sample_fina==1 & PSQIglobal_group==2
}

save, replace


**********************FULL MODEL*****************************************
**Overall**

foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  `x' if sample_final==1 
}

**Interaction**
foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  c.`x'##c.PSQIglobal_group if sample_final==1
}

**Stratified by PSQI group**
foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  `x' if sample_fina==1 & PSQIglobal_group==1
}

foreach x of varlist MMSEnorm_group {
mi estimate: stcox  Age Sex Race PovStat i.w3edubr WRATtotal i.currdrugs i.smoke i.SRH i.cvdbr Energy_mean hei2010_total_score  BMI CES  `x' if sample_fina==1 & PSQIglobal_group==2
}

save, replace


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\OUTPUT\TABLE3.smcl"


use finaldata_imputed_FINAL,clear


************TABLE 3: 4-WAY DECOMPOSITION: EXPOSURE=SLEEP; MEDIATOR=NORMALIZED MMSE; OUTCOME=MORTALITY****

capture drop zPSQglobal zMMStotnorm zPSQC*
foreach x of varlist PSQglobal MMStotnorm PSQC* {
	mi passive: egen z`x'=std(`x') if sample_final==1
}

capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)

save finaldata_imputed_FINAL, replace

*******************************OVERALL*********************************

**zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7**


**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat  if sample_final==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace


*******************************Women*****************************

**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat  if sample_final==1 & Sex==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Sex==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Sex==1, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace


*******************************Men*****************************
**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat  if sample_final==1 & Sex==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Sex==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Sex==2, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace

*******************************White*****************************

**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat  if sample_final==1 & Race==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Race==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


foreach x of varlist zPSQ* {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Race==1, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace


*******************************AA*****************************
**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat  if sample_final==1 & Race==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Race==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  `x' zMMStotnorm  Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Race==2, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace

capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\OUTPUT\TABLE4.smcl"


use finaldata_imputed_FINAL,clear


capture drop zPSQglobal zMMStotnorm zPSQC*
foreach x of varlist PSQglobal MMStotnorm PSQC* {
	mi passive: egen z`x'=std(`x') if sample_final==1
}

save finaldata_imputed_FINAL, replace


use finaldata_imputed_FINAL,clear
 

************TABLE 4: 4-WAY DECOMPOSITION: EXPOSURE=NORMALIZED MMSE; MEDIATOR=SLEEP; OUTCOME=MORTALITY****
*******************************OVERALL*********************************


**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat  if sample_final==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)

save, replace

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)

save, replace

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace


*******************************Women*****************************

**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat  if sample_final==1 & Sex==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Sex==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


save, replace


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Sex==1, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace


*******************************Men*****************************
**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat  if sample_final==1 & Sex==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Sex==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


save, replace


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Sex==2, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace

*******************************White*****************************

**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat  if sample_final==1 & Race==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Race==1 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)



save, replace

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Race==1, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace


*******************************AA*****************************
**Model 1: Reduced Model**

foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat  if sample_final==1 & Race==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 2: adjusted for education and WRATT**


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal if sample_final==1 & Race==2 , a0(0) a1(1) m(0) yreg(cox) mreg(linear) 

}

**Model 3: Full Model**
capture drop w3edubrg* 
capture drop currdrugsg* 
capture drop smokeg*
capture drop SRHg* 
capture drop cvdbrg*
tab w3edubr, gen(w3edubrg)
tab currdrugs, gen(currdrugsg)
tab smoke,gen(smokeg)
tab SRH, gen(SRHg)
tab cvdbr,gen(cvdbrg)


save, replace


foreach x of varlist zPSQglobal zPSQC1 zPSQC2 zPSQC3 zPSQC5 zPSQC6 zPSQC7 {

mi estimate, cmdok esampvaryok: med4way  zMMStotnorm `x'   Age Sex Race PovStat w3edubrg* WRATtotal currdrugsg* smokeg* SRHg* cvdbrg* Energy_mean hei2010_total_score  BMI CES if sample_final==1 & Race==2, a0(0) a1(1) m(0) yreg(cox) mreg(linear)

}

save, replace



capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\SUMMER_STUDENT_2023\HANDLS_MANUSCRIPT\OUTPUT\FIGURE2.smcl",replace


use finaldata_imputed_FINAL,clear


mi extract 0

save finaldata_unimputed_FINALIZED, replace


capture stset, clear

stset Age_follow if sample_final==1, failure(Died==1) enter(Age) origin(Age) scale(1)

capture drop MMSEnorm_group
xtile MMSEnorm_group=MMStotnorm, nq(2)

capture drop PSQIglobal_group
xtile PSQIglobal_group=PSQglobal, nq(2)

 

sts graph if sample_final==1 & MMSEnorm_group==1 & _t<10, by(PSQIglobal_group)
graph save "FIGURE2A.gph",replace

sts graph if sample_final==1 & MMSEnorm_group==2 & _t<10, by(PSQIglobal_group)
graph save "FIGURE2B.gph",replace


sts graph if sample_final==1 & PSQIglobal_group==1 & _t<10, by(MMSEnorm_group)
graph save "FIGURE2C.gph",replace

sts graph if sample_final==1 & PSQIglobal_group==2 & _t<10, by(MMSEnorm_group)
graph save "FIGURE2D.gph",replace


graph combine "FIGURE2A.gph" "FIGURE2B.gph" "FIGURE2C.gph" "FIGURE2D.gph"
graph save "FIGURE2.gph", replace


sts test PSQIglobal_group if sample_final==1 & MMSEnorm_group==1
sts test PSQIglobal_group if sample_final==1 & MMSEnorm_group==2
sts test MMSEnorm_group if sample_final==1 & PSQIglobal_group==1
sts test MMSEnorm_group if sample_final==1 & PSQIglobal_group==2


stdescribe if sample_final==1
stsum if sample_final==1

save, replace

capture log close
