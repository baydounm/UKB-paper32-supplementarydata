clear
clear matrix
clear mata
set maxvar 100000, permanently


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\DATA_MANAGEMENT.txt", text replace

**STEP 0: OPEN FILES AND CREATE HHIDPN VARIABLE, SORT BY THIS VARIABLE**

cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HRS\FINAL_DATA"

use randhrs1992_2018v2,clear


capture drop HHID PN
gen HHID=hhid
gen PN=pn
destring HHID, replace
destring PN, replace

capture drop HHIDPN
egen HHIDPN = concat(HHID PN)

destring HHIDPN, replace
sort HHIDPN

save, replace

use trk2020tr_r,clear
capture rename HHID-VERSION,lower
save, replace

capture drop HHID PN
gen HHID=hhid
gen PN=pn
destring HHID, replace
destring PN, replace

capture drop HHIDPN
egen HHIDPN = concat(HHID PN)

destring HHIDPN, replace
sort HHIDPN

save, replace

**STEP 1: REDUCE RAND FILE TO RESPONDENT VARIABLE FILE****

use randhrs1992_2018v2,clear
 
keep HHIDPN r* inw* h*

save randhrs1992_2018v2_resp, replace



**STEP 2: MERGE REDUCED RAND FILE WITH TRACKER FILE****

use randhrs1992_2018v2_resp,clear
capture drop _merge
merge HHIDPN using trk2020tr_r
tab _merge
capture drop _merge
sort HHIDPN
save randhrs1992_2018v2_resp_tracker, replace




**STEP 3: DESCRIBE AND SUMMARIZE THE FILE****

describe 

su 

**STEP 4: IDENTIFY THE REQUIRED VARIABLES USING RAND AND TRACKER FILE DOCUMENTATION AND LIST THEM ****
use randhrs1992_2018v2_resp_tracker,clear


**DEPRESSIVE SYMPTOMS IN 2006:

**2006 is r8: r8cesd

su r8cesd 

**LIST OF AGE VARIABLES (2006-2018):
**2006 is r8: r8agey_e
**2008 is r9: r9agey_e
**2010 is r10: r10agey_e
**2012 is r11: r11agey_e
**2014 is r12: r12agey_e
**2016 is r13: r13agey_e
**2018 is r14: r14agey_e

su r8agey_e r9agey_e r10agey_e r11agey_e r12agey_e r13agey_e r14agey_e


**LIST OF VARIABLES NEEDED TO CREATE THE RACE/ETHNICITY (fixed):

**RACE: need to impute, n=5 missing**

capture drop RACE
gen RACE=rarace

tab RACE 

**Ethnicity: 1=Hispanic, 0=Non-Hispanic: n=1 missing

capture drop ETHNICITY
gen ETHNICITY=rahispan

tab ETHNICITY 

**RACE/ETHNICITY: 

capture drop RACE_ETHN
gen RACE_ETHN=.
replace RACE_ETHN=1 if RACE==1 & ETHNICITY==0
replace RACE_ETHN=2 if RACE==2 & ETHNICITY==0
replace RACE_ETHN=3 if ETHNICITY==1 & RACE~=.
replace RACE_ETHN=4 if RACE==3 & ETHNICITY==0

tab RACE_ETHN,missing
tab RACE_ETHN 


**GENDER (fixed):

capture drop SEX
gen SEX=ragender

tab SEX 


**EDUCATION (fixed):

tab raeduc, missing 

capture drop education
gen education = .
replace education = 1 if raeduc == 1 /*< HS*/
replace education = 2 if raeduc == 2 /*GED*/
replace education = 3 if raeduc == 3 /*HS GRADUATE*/
replace education = 4 if raeduc == 4 /*SOME COLLEGE*/
replace education = 5 if raeduc == 5 /*COLLEGE AND ABOVE*/

tab education , missing
tab education 


**INCOME VARIABLE (2016):

tab h8itot, missing

 /*< 25,000*/ 
/*25,000–124,999*/ 
/*125,000–299,999*/ 
/*300,000–649,999*/ 
/*≥ 650,000*/


capture drop totwealth_2016
gen totwealth_2016 = .
replace totwealth_2016 = 1 if h8itot < 25000
replace totwealth_2016 = 2 if h8itot >= 25000 & h8itot < 125000
replace totwealth_2016 = 3 if h8itot >= 125000 & h8itot < 300000
replace totwealth_2016 = 4 if h8itot >= 300000 & h8itot < 650000
replace totwealth_2016 = 5 if h8itot >= 650000 & h8itot ~= .


tab totwealth_2016 , missing
tab totwealth_2016 

save, replace

**MARITAL STATUS (2016)**

tab r13mstat, missing

capture drop marital_2016
gen marital_2016 = .
replace marital_2016 = 1 if r13mstat == 8 /*never married*/
replace marital_2016 = 2 if (r13mstat == 1 | r13mstat == 2 | r13mstat == 3) /*married / partnered*/
replace marital_2016 = 3 if (r13mstat == 4 | r13mstat == 5 | r13mstat == 6) /*separated / divorced*/
replace marital_2016 = 4 if (r13mstat == 7) /*widowed*/

tab marital_2016, missing
tab marital_2016

**EMPLOYMENT (2016):

tab r13work, missing

capture drop work_st_2016
gen work_st_2016 = .
replace work_st_2016 = 0 if r13work == 0
replace work_st_2016 = 1 if r13work == 1

tab work_st_2016, missing
tab work_st_2016


**CIGARETTE SMOKING (2016): 
tab r13smokev, missing
tab r13smoken, missing

capture drop smoking_2016
gen smoking_2016 = .
replace smoking_2016 = 1 if r13smokev == 0
replace smoking_2016 = 2 if r13smokev == 1 & r13smoken == 0
replace smoking_2016 = 3 if r13smokev == 1 & r13smoken == 1

tab smoking_2016, missing
tab smoking_2016 

save, replace


*Alcohol driking:(abstinent, 1-3 days per month, 1-2 days per week, ≥3 days per week) *2016* n=173 missing/


tab r13drink, missing
tab r13drinkd, missing


capture drop alcohol_2016
gen alcohol_2016 = .
replace alcohol_2016 = 1 if r13drink == 0
replace alcohol_2016 = 2 if r13drink == 1 & r13drinkd == 0
replace alcohol_2016 = 3 if r13drink == 1 & (r13drinkd == 1 | r13drinkd == 2)
replace alcohol_2016 = 4 if r13drink == 1 & (r13drinkd > 3 & r13drinkd ~= . & r13drinkd ~= .d & r13drinkd ~= .m & r13drinkd ~= .r)

tab alcohol_2016, missing



**PHYSICAL ACTIVITY (2016):
tab r13vgactx, missing
tab r13mdactx, missing

capture drop physic_act_2016
gen physic_act_2016 = .
replace physic_act_2016 = 1 if (r13vgactx ==  5 & r13mdactx == 5)
replace physic_act_2016 = 2 if (r13vgactx ==  3 | r13mdactx == 3 | r13vgactx ==  4 | r13mdactx == 4)
replace physic_act_2016 = 3 if (r13vgactx ==  1 | r13mdactx == 1 | r13vgactx ==  2 | r13mdactx == 2)

tab physic_act_2016, missing
tab physic_act_2016


**SELF-RATED HEALTH (2016):


/*   Excellent/very good/good
    Fair/poor 
*/


tab r10shlt, missing

capture drop srh_2016
gen srh_2016 = .
replace srh_2016 = 1 if (r13shlt == 1 | r13shlt == 2 | r13shlt == 3)
replace srh_2016 = 2 if (r13shlt == 4 | r13shlt == 5)

tab srh_2016, missing
tab srh_2016 

save, replace


**WEIGTH STATUS, 2016**
/*body mass index*/

/*2016*/

*<25 
**  25-29.9
**  ≥30


tab r13pmbmi, missing
tab r13bmi, missing
tab r13bmi , missing
tab r13bmi 
su r13bmi ,det


capture drop bmi_2016
gen bmi_2016 = r13pmbmi if r13pmbmi < 100
else replace bmi_2016 = r13bmi if r13bmi < 100

tab bmi_2016, missing
tab bmi_2016 , missing
tab bmi_2016 
su bmi_2016 , det



capture drop bmibr_2016
gen bmibr_2016 = 1 if bmi_2016 < 25
replace bmibr_2016 = 2 if bmi_2016 >= 25 & bmi_2016 < 30
replace bmibr_2016 = 3 if bmi_2016 >= 30 & bmi_2016 ~= .

tab bmibr_2016, missing


/*cardiometabolic risk factors and chronic conditions, 2016*/

/*HYPERTENSION*/

tab r13hibpe, missing

capture drop hbp_ever_2016
gen hbp_ever_2016 = .
replace hbp_ever_2016 = 0 if r13hibpe == 0
replace hbp_ever_2016 = 1 if r13hibpe == 1

tab hbp_ever_2016, missing
tab hbp_ever_2016 


/*DIABETES*/

tab r13diabe, missing

capture drop diab_ever_2016
gen diab_ever_2016 = .
replace diab_ever_2016 = 0 if r13diabe == 0
replace diab_ever_2016 = 1 if r13diabe == 1

tab diab_ever_2016, missing
tab diab_ever_2016 


/*HEART PROBLEMS*/

tab r13hearte, missing

capture drop heart_ever_2016
gen heart_ever_2016 = .
replace heart_ever_2016 = 0 if r13hearte == 0
replace heart_ever_2016 = 1 if r13hearte == 1

tab heart_ever_2016, missing
tab heart_ever_2016 


/*STROKE*/

tab r13stroke, missing

capture drop stroke_ever_2016
gen stroke_ever_2016 = .
replace stroke_ever_2016 = 0 if r13stroke == 0
replace stroke_ever_2016 = 1 if r13stroke == 1

tab stroke_ever_2016, missing
tab stroke_ever_2016 , missing
tab stroke_ever_2016 


/*NUMBER OF CONDITIONS*/
**  0
**    1-2
**    ≥ 3


capture drop cardiometcond_2016
gen cardiometcond_2016 = .
replace cardiometcond_2016 = hbp_ever_2016 + diab_ever_2016 + heart_ever_2016 + stroke_ever_2016

tab cardiometcond_2016, missing
tab cardiometcond_2016 , missing
tab cardiometcond_2016 


capture drop cardiometcondbr_2016
gen cardiometcondbr_2016 = .
replace cardiometcondbr_2016 = 1 if cardiometcond_2016 ==0
replace cardiometcondbr_2016 = 2 if (cardiometcond_2016 == 1 | cardiometcond_2016 == 2)
replace cardiometcondbr_2016 = 3 if (cardiometcond_2016 == 3 | cardiometcond_2016 == 4)

tab cardiometcondbr_2016, missing
tab cardiometcondbr_2016 

**2016 CESD**
capture drop cesd_2016
gen cesd_2016=r13cesd


save, replace


**INW VARIABLES FROM TRACKER FILE (2006-2018):

tab1 inw*

save, replace

**PSU, STRATUM AND WEIGHT VARIABLES (NOT NEEDED FOR THIS ANALYSIS):
tab1 secu stratum kwgtr

**STEP 5: GENERATE THE MAIN VARIABLES NEEDED FOR THE ANALYSIS, CHANGE THEIR NAMES FOR EASE OF USE**



**AGE VARIABLES**

su r8agey_e r9agey_e r10agey_e r11agey_e r12agey_e r13agey_e r14agey_e 


**REMAINING COVARIATES**

tab1 SEX RACE_ETHN education  totwealth_2016 marital_2016 work_st_2016 smoking_2016 physic_act_2016 srh_2016  bmibr_2016 cardiometcondbr_2016 cesd_2016 alcohol_2016

save, replace

**STEP 6: SLEEP DATA, 2016**

use H16C_R,clear

tab1 PC083 PC084 PC085 PC086

capture rename HHID-PVERSION, lower

save H16C_R_fin, replace


capture drop HHID PN
gen HHID=hhid
gen PN=pn
destring HHID, replace
destring PN, replace

capture drop HHIDPN
egen HHIDPN = concat(HHID PN)

destring HHIDPN, replace
sort HHIDPN

save, replace

******************************Create a poorsleep variable**********************************************************

**Trouble fall asleep: 1: most of the time; 2:sometimes; 3:rarely or never (reverse code); 8/9 change to missing**
capture drop pc083r
gen pc083r=.
replace pc083r=3 if pc083==1
replace pc083r=2 if pc083==2
replace pc083r=1 if pc083==3
replace pc083r=. if pc083==8 | pc083==9


**Trouble waking up during the night: 1: most of the time; 2:sometimes; 3:rarely or never (reverse code); 8/9 change to missing**

capture drop pc084r
gen pc084r=.
replace pc084r=3 if pc084==1
replace pc084r=2 if pc084==2
replace pc084r=1 if pc084==3
replace pc084r=. if pc084==8 | pc084==9

**Trouble waking up too early: 1: most of the time; 2:sometimes; 3:rarely or never (reverse code); 8/9 change to missing**
capture drop pc085r
gen pc085r=.
replace pc085r=3 if pc085==1
replace pc085r=2 if pc085==2
replace pc085r=1 if pc085==3
replace pc085r=. if pc085==8 | pc085==9


**Feel rested in the morning: 1: most of the time; 2:sometimes; 3:rarely or never;  8/9 change to missing**

capture drop pc086r
gen pc086r=.
replace pc086r=3 if pc086==3
replace pc086r=2 if pc086==2
replace pc086r=1 if pc086==1
replace pc086r=. if pc086==8 | pc086==9



**Alternative poor sleep score excluding medication use, re-scaled 0 to 8**
capture drop poorsleepalt_2016
gen poorsleepalt_2016=.
replace poorsleepalt_2016=(pc083r+pc084r+pc085r+pc086r)-4

su poorsleepalt_2016,detail
histogram poorsleepalt_2016

save, replace

sort HHIDPN
save, replace



merge HHIDPN using  randhrs1992_2018v2_resp_tracker

save HRS_PROJECTSLEEPNFL_PROTEOMICS_fin, replace


**STEP 7: DEMENTIA PROBABILITY DATA 2006 THROUGH 2016**
use HRS_PROJECTSLEEPNFL_PROTEOMICS_fin,clear

sort HHIDPN
capture drop _merge

use Dementia_prob2000_2016,clear

destring HHID, replace
destring PN, replace

capture rename HHID-HRS_year,lower
save, replace

capture drop HHID PN
gen HHID=hhid
gen PN=pn
destring HHID, replace
destring PN, replace


capture drop HHIDPN
egen HHIDPN = concat(HHID PN)

destring HHIDPN, replace
sort HHIDPN



sort HHIDPN
save, replace

**HRS year 2016**
keep if hrs_year==2016

save Dementia_prob2016, replace


use HRS_PROJECTSLEEPNFL_PROTEOMICS_fin,clear
sort HHIDPN
capture drop _merge
save, replace


merge HHIDPN using Dementia_prob2016

save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG, replace

***STEP 9: NEUROPATHOLOGICAL MARKERS

use HCAPBIOPILOTA_R,clear
capture drop _merge
save HCAPBIOPILOTA_R,replace

su 

destring hhid, replace
destring pn, replace

capture drop HHIDPN
egen HHIDPN = concat(hhid pn)

destring HHIDPN, replace
sort HHIDPN
 
save HCAPBIOPILOTA_Rfin,replace

use HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG,clear
sort HHIDPN
capture drop _merge
save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG,replace

merge HHIDPN using HCAPBIOPILOTA_Rfin
tab _merge
capture drop _merge


save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG,replace

use HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG,clear

***STEP 9: GENERATE LN-TRANSFORMED BIOMARKERS, REMOVE OUTLIERS****

**REMOVE OUTLIERS****

* List of variables
local vars pNfL pGFAP pAbeta42 pAB42_40_ratio pptau181 pGDF_15 puPAR pTSH pT3 pT4

foreach v of local vars {
    
    quietly summarize `v', detail
    
    local p25 = r(p25)
    local p75 = r(p75)
    local iqr = `p75' - `p25'
    
    local lb = `p25' - 1.5*`iqr'
    local ub = `p75' + 1.5*`iqr'
    
    * Set outliers to missing
    replace `v' = . if `v' < `lb' | `v' > `ub'
}


local vars pNfL pGFAP pAbeta42 pAB42_40_ratio pptau181 pGDF_15 puPAR pTSH pT3 pT4

foreach v of local vars {
    capture drop Ln`v'
    gen Ln`v' = . 
    replace Ln`v' = ln(`v') if `v' > 0
}

save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final,replace

su Ln*

histogram LnpNfL
graph save HIST_NFL.gph,replace

histogram LnpGDF_15
graph save HIST_GDF15.gph,replace


histogram LnpGFAP
graph save HIST_GFAP.gph,replace

save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final,replace



************GENERATE ALL SLEEP PHENOTYPES*******************

**To capture insomnia symptoms from PSQI, the simplest approach would be using the two components "sleep latency" and "sleep disturbances". Each component score ranges **from 0 to 3, and a sleep component score >1 suggests a moderate to severe problem in that area. So you can define a binary insomnia variable if "sleep latency" score **>1 OR "sleep disturbances" score >1. One caveat is that this captures broader insomnia symptoms, not just primary insomnia but also poor sleep due to other **causes/disturbances.

**For sleepiness, you can either use the single question from PSQI (use the frequency similar to other cohorts as the cutoff) or use the "daytime dysfunction" component **score >1. Again, one caveat for using the "daytime dysfunction" is that it may capture more than sleepiness, such as fatigue, depression, etc.


use HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final,clear

tab1 pc083r pc084r pc085r pc086r
tab1 pc083 pc084 pc085 pc086 

**. tab1 pc083r pc084r pc085r pc086r

**-> tabulation of pc083r  

**     pc083r |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |     10,358       49.72       49.72
**          2 |      6,935       33.29       83.02
**          3 |      3,538       16.98      100.00
**------------+-----------------------------------
**      Total |     20,831      100.00

**-> tabulation of pc084r  

**     pc084r |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |      8,109       39.01       39.01
**          2 |      7,860       37.82       76.83
**          3 |      4,816       23.17      100.00
**------------+-----------------------------------
**      Total |     20,785      100.00

**-> tabulation of pc085r  

**     pc085r |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |     10,876       52.20       52.20
**          2 |      6,867       32.96       85.15
**          3 |      3,094       14.85      100.00
**------------+-----------------------------------
**      Total |     20,837      100.00

**-> tabulation of pc086r  

**     pc086r |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |     10,317       49.53       49.53
**          2 |      6,772       32.51       82.04
**          3 |      3,741       17.96      100.00
**------------+-----------------------------------
**      Total |     20,830      100.00

**. tab1 pc083 pc084 pc085 pc086 

**-> tabulation of pc083  

**    TROUBLE |
**    FALLING |
**     ASLEEP |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |      3,538       16.92       16.92
**          2 |      6,935       33.16       50.08
**          3 |     10,358       49.53       99.62
**          8 |         69        0.33       99.95
**          9 |         11        0.05      100.00
**------------+-----------------------------------
**      Total |     20,911      100.00

**-> tabulation of pc084  

**    TROUBLE |
**  WAKING UP |
**     DURING |
**      NIGHT |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |      4,816       23.03       23.03
**          2 |      7,860       37.59       60.62
**          3 |      8,109       38.78       99.40
**          8 |        113        0.54       99.94
**          9 |         13        0.06      100.00
**------------+-----------------------------------
**      Total |     20,911      100.00

**-> tabulation of pc085  
**
**    TROUBLE |
**  WAKING UP |
**  TOO EARLY |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |      3,094       14.80       14.80
**          2 |      6,867       32.84       47.64
**          3 |     10,876       52.01       99.65
**          8 |         67        0.32       99.97
**          9 |          7        0.03      100.00
**------------+-----------------------------------
**      Total |     20,911      100.00

**-> tabulation of pc086  
**
**FEEL RESTED |
** IN MORNING |      Freq.     Percent        Cum.
**------------+-----------------------------------
**          1 |     10,317       49.34       49.34
**          2 |      6,772       32.38       81.72
**          3 |      3,741       17.89       99.61
**          8 |         76        0.36       99.98
**          9 |          5        0.02      100.00
**------------+-----------------------------------
**      Total |     20,911      100.00

**********Daytime dysfunction*******

capture drop daytimedysfunction
gen daytimedysfunction=.
replace daytimedysfunction=1 if pc086r==2 | pc086r==3
replace daytimedysfunction=0 if daytimedysfunction~=1 & pc086r~=.

tab daytimedysfunction

**********Insomnia symptoms****************

capture drop insomnia_symptoms

gen insomnia_symptoms=.
replace insomnia_symptoms=1 if pc083r==3
replace insomnia_symptoms=1 if pc084r==3
replace insomnia_symptoms=1 if pc085r==3
replace insomnia_symptoms=0 if insomnia_symptoms~=1 & pc083r~=. & pc084r~=. & pc085r~=.

tab insomnia_symptoms

 
**********Sleep composite***************

capture drop sleep_composite

gen sleep_composite=poorsleepalt_2016

su sleep_composite 



**********PRELIMINARY ANALYSES*******************

foreach x of varlist sleep_composite insomnia_symptoms daytimedysfunction {
	reg LnpNfL `x' SEX r13agey_e  SEX i.RACE_ETHN bmi_2016
	
}

foreach x of varlist sleep_composite insomnia_symptoms daytimedysfunction {
	reg LnpNfL `x'##c.LnpGDF_15 SEX r13agey_e  SEX i.RACE_ETHN bmi_2016
	
}


foreach x of varlist sleep_composite insomnia_symptoms daytimedysfunction {
foreach z of varlist LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 {
	reg LnpNfL c.`x'##c.`z' SEX r13agey_e  SEX i.RACE_ETHN bmi_2016
	
}
}


save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final,replace

capture log close

**********PARTICIPANT FLOWCHART*********************************
capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\FIGURE1.txt", text replace

cd "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\DATA\HRS\FINAL_DATA"


**STEP 8: DETERMINE SAMPLE WITH COMPLETE DATA ON SLEEP TOTAL SCORE IN 2006, DEMENTIA PROBABILITY DATA AT 2006, AND WHERE RESPONDENT'S AGE IS >50 IN 2006**

use HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final,clear


**AGE >50 in 2016**

capture drop sample50plus2016
gen sample50plus2016=.
replace sample50plus2016=1 if r13agey_e>50 & r13agey_e~=.
replace sample50plus2016=0 if sample50plus2016~=1 & r13agey_e~=.

tab sample50plus2016


**ALIVE IN 2016**
capture drop samplealivein2016
gen samplealivein2016=.
replace samplealivein2016=1 if inw13==1
replace samplealivein2016=0 if samplealivein2016~=1

tab samplealivein2016

**SAMPLE 1: AGE >50 in 2016 and ALIVE IN 2016**
capture drop sample1
gen sample1=.
replace sample1=1 if sample50plus2016==1 & samplealivein2016==1
replace sample1=0 if sample1~=1 

tab sample1 


**WITH DATA ON POOR SLEEP COMPOSITE SCORE**
capture drop samplepoorsleep2016
gen samplepoorsleep2016=.
replace samplepoorsleep2016=1 if sleep_composite~=. 
replace samplepoorsleep2016=0 if samplepoorsleep2016~=1

tab samplepoorsleep2016 

**SAMPLE 2: SAMPLE 1 WITH SLEEP MEASURES**

capture drop sample2
gen sample2=.
replace sample2=1 if sample1==1 & samplepoorsleep2016==1
replace sample2=0 if sample2~=1

tab sample2

**WITH DATA ON NFL, GDF-15, GRAP and ALL OTHER KEY BIOMARKERS**

capture drop samplebiomarkers
gen samplebiomarkers=.
replace samplebiomarkers=1 if LnpNfL~=. & LnpGDF_15~=. & LnpGFAP~=. & LnpAB42_40_ratio~=. & LnpAbeta42~=. & Lnpptau181~=. & LnpuPAR~=.
replace samplebiomarkers=0 if samplebiomarkers~=1 

tab samplebiomarkers

**SAMPLE 3: SAMPLE 2 WITH BIOMARKERS**

capture drop sample3
gen sample3=.
replace sample3=1 if sample2==1 & samplebiomarkers==1 & vbs1618wgtr~=.
replace sample3=0 if sample3~=1

tab sample3

save, replace

capture drop sample_final
gen sample_final=.
replace sample_final=1 if sample3==1   
replace sample_final=0 if sample_final~=1

tab sample_final

save HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final, replace




**STEP 9: MORTALITY VARIABLES FROM 2008 THROUGH 2020: TRACKER FILE INW**

**dead vs. alive: 2008-2020

capture drop died
gen died=.
replace died=1 if (sample_final==1 & knowndeceasedyr~=. & knowndeceasedmo~=.)
replace died=0 if died!=1 & sample_final==1

tab died if sample_final==1


**Date of death: dod**

su knowndeceasedmo knowndeceasedyr if sample_final==1
tab1 knowndeceasedmo knowndeceasedyr if sample_final==1

capture drop deathmonth
gen deathmonth=knowndeceasedmo if knowndeceasedmo~=98

capture drop deathyear
gen deathyear=knowndeceasedyr

capture drop deathday
gen deathday=14

capture drop dod
gen dod=mdy(deathmonth, deathday, deathyear)

**Date of entry: doenter**
capture drop doenter
gen doenter=mdy(01,01,2016)

**Date of exit if still alive: doexit**
capture drop doexit
gen doexit=mdy(12,31,2020) 

**Date of exit for censor or dead**
capture drop doevent
gen doevent=.
replace doevent=dod if died==1 & sample_final==1
replace doevent=doexit if died==0 & sample_final==1

su doevent

***Estimated birth date**

capture drop dob
gen dob=mdy(birthmo,14,birthyr)



capture drop ageevent
gen ageevent=(doevent-dob)/365.5

capture drop ageenter
gen ageenter=r13agey_e

save, replace

**STEP 10: STSET FOR MORTALITY OUTCOME***

capture drop AGE2016
gen AGE2016=ageenter

save, replace

stset ageevent if sample_final==1, failure(died==1) enter(AGE2016) origin(AGE2016) scale(1)


stdescribe if sample_final==1
stsum if sample_final==1
strate if sample_final==1

save, replace

capture log close


**********MULTIPLE IMPUTATIONS***********************************
capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\IMPUTATION.txt", text replace


**STEP 12: MULTIPLE IMPUTATION FOR COVARIATES: MARCH 14TH: USE THE AD PGS PAPER********************** 

**//RUN IMPUTATIONS FOR 2006 COVARIATE DATA: 


**DESIGN VARIABLES**
**svyset secu [pweight=kwgtr], strata(stratum) 

**SAMPLING VARIABLES**
**sample*

**OUTCOME AND OTHER RELATED VARIABLES**
**died  doexit doevent doenter dob _t _st _d _t0 

**EXPOSURE AND MEDIATOR VARIABLES**
**poorsleep_2016  hurd_p hurd_dem expert_p expert_dem lasso_p lasso_dem 

**Year variable and age variables**
**hrs_year r8agey_e r9agey_e r10agey_e r11agey_e r12agey_e r13agey_e r14agey_e 


**COVARIATES USED FOR OR REQUIRING IMPUTATION:
**marital_2016 education work_st_2016 totwealth_2016 smoking_2016 alcohol_2016 physic_act_2016 bmi_2016 hbp_ever_2016 diab_ever_2016 heart_ever_2016 stroke_ever_2016 srh_2016 cesd_2016

**OTHER COVARIATES:
**AGE2006 SEX RACE ETHNICITY RACE_ETHN

**--> re-compute categorical BMI and cardiometabolic risk variables after imputation

use HRS_PROJECTSLEEPNFL_PROTEOMICS_finLONG_final,clear
sort HHIDPN
capture drop AGE2016
gen AGE2016=r13agey_e

save, replace

keep HHIDPN HHID hhid pn kwgtr stratum secu sample* died  doexit doevent doenter dob _t _st _d _t0 sleep_composite daytimedysfunction insomnia_symptoms  hurd_p hurd_dem expert_p expert_dem lasso_p lasso_dem hrs_year AGE2016 SEX RACE ETHNICITY RACE_ETHN marital_2016 education work_st_2016 totwealth_2016 smoking_2016 physic_act_2016 bmi_2016 bmibr_2016 hbp_ever_2016 diab_ever_2016 heart_ever_2016 stroke_ever_2016 cardiometcond_2016 cardiometcondbr_2016 srh_2016 cesd_2016 r8agey_e r9agey_e r10agey_e r11agey_e r12agey_e r13agey_e r14agey_e ageevent ageenter alcohol_2016 pc083r pc084r pc085r pc086r Ln* pNfL pGDF_15 pGFAP vbs1618wgtr


save finaldata_unimputed, replace

sort HHIDPN 

save, replace

set matsize 11000

capture mi set, clear

mi set flong

capture mi svyset, clear

mi svyset secu [pweight=vbs1618wgtr], strata(stratum) vce(linearized) singleunit(missing)

mi stset ageevent if sample_final==1, failure(died==1) enter(AGE2016) origin(AGE2016) scale(1)


mi unregister HHIDPN HHID hhid pn kwgtr stratum secu sample* died  doexit doevent doenter dob _t _st _d _t0 sleep_composite daytimedysfunction insomnia_symptoms  hurd_p hurd_dem expert_p expert_dem lasso_p lasso_dem hrs_year AGE2016 SEX RACE ETHNICITY RACE_ETHN marital_2016 education work_st_2016 totwealth_2016 smoking_2016 physic_act_2016 bmi_2016 bmibr_2016 hbp_ever_2016 diab_ever_2016 heart_ever_2016 stroke_ever_2016 cardiometcond_2016 cardiometcondbr_2016 srh_2016 cesd_2016 r8agey_e r9agey_e r10agey_e r11agey_e r12agey_e r13agey_e r14agey_e ageevent ageenter alcohol_2016 pc083r pc084r pc085r pc086r Ln* pNfL pGDF_15 pGFAP vbs1618wgtr


mi register imputed  marital_2016 education work_st_2016 totwealth_2016 smoking_2016 physic_act_2016 bmi_2016 hbp_ever_2016 diab_ever_2016 heart_ever_2016 stroke_ever_2016 srh_2016 cesd_2016

mi register passive sleep_composite daytimedysfunction insomnia_symptoms hurd_p hurd_dem expert_p expert_dem lasso_p lasso_dem hrs_year alcohol_2016

tab1 marital_2016 education work_st_2016 totwealth_2016 smoking_2016 physic_act_2016 bmi_2016 hbp_ever_2016 diab_ever_2016 heart_ever_2016 stroke_ever_2016 srh_2016

mi impute chained (mlogit) marital_2016 education work_st_2016  totwealth_2016 smoking_2016 physic_act_2016 hbp_ever_2016 diab_ever_2016 heart_ever_2016 stroke_ever_2016 srh_2016 (regress) bmi_2016 cesd_2016 = AGE2016 SEX i.RACE_ETHN  if AGE2016>50 & AGE2016~=., force augment noisily  add(5) rseed(1234) savetrace(tracefile, replace) 



save finaldata_imputed, replace

sort HHIDPN


capture drop male
mi passive: gen male=.
mi passive: replace male=1 if SEX==1 & sample_final==1
mi passive: replace male=0 if SEX==2 & sample_final==1

capture drop female
mi passive: gen female=.
mi passive: replace female=1 if SEX==2 & sample_final==1
mi passive: replace female=0 if SEX==1 & sample_final==1


capture drop cardiometcond_2016
mi passive: gen cardiometcond_2016 = .
mi passive: replace cardiometcond_2016 = hbp_ever_2016 + diab_ever_2016 + heart_ever_2016 + stroke_ever_2016


capture drop bmibr_2016
mi passive: gen bmibr_2016 = 1 if bmi_2016 < 25
mi passive: replace bmibr_2016 = 2 if bmi_2016 >= 25 & bmi_2016 < 30
mi passive: replace bmibr_2016 = 3 if bmi_2016 >= 30 & bmi_2016 ~= .

capture drop NonWhite
mi passive: gen NonWhite=0 if RACE_ETHN==1 & sample_final==1
mi passive: replace NonWhite=1 if RACE_ETHN!=1 & RACE_ETHN!=. & sample_final==1

capture drop AGEBR
mi passive: gen AGEBR=0 if AGE2016<=50 & sample_final==1
mi passive: replace AGEBR=1 if AGE2016>50 & AGE2016~=. &  sample_final==1

save finaldata_imputed_FINAL, replace

capture log close 




capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\TABLE1_S1.txt", text replace

**********TABLES 1 AND S1*************************


**STEP 13: DESCRIPTIVE TABLE BY SEX AND RACE/ETHNICITY, WITHOUT TAKING INTO ACCOUNT SAMPLING DESIGN COMPLEXITY, ON UNIMPUTED DATA***

use finaldata_imputed_FINAL,clear

******Z-scoring of CE-SD paper**************

capture drop zcesd_2016
egen zcesd_2016=std(cesd_2016) if sample_final==1

save finaldata_imputed_FINAL,replace

***********UNIMPUTED DATA ANALYSIS***************************************
mi extract 0

save finaldata_unimputed_FINAL, replace

su AGE2016 pNfL pGDF_15 pGFAP LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR zcesd_2016 if sample_final==1 

tab1 SEX RACE_ETHN education  totwealth_2016 marital_2016 work_st_2016 smoking_2016 physic_act_2016 srh_2016  bmibr_2016 cardiometcondbr_2016 if sample_final==1 


***********************BY SEX************************************

reg AGE2016 i.SEX if sample_final==1 

foreach x of varlist pNfL pGDF_15 pGFAP LnpNfL LnpGDF_15 LnpGFAP {
 reg `x' i.SEX if sample_final==1
 
 }

tab SEX RACE_ETHN if sample_final==1 , row col chi
tab SEX education if sample_final==1 , row col chi
tab SEX totwealth_2016 if sample_final==1 , row col chi
tab SEX marital_2016 if sample_final==1 , row col chi
tab SEX work_st_2016 if sample_final==1 , row col chi
tab SEX smoking_2016 if sample_final==1 , row col chi
tab SEX physic_act_2016 if sample_final==1 , row col chi
tab SEX srh_2016 if sample_final==1, row col chi
tab SEX bmibr_2016 if sample_final==1, row col chi
tab SEX cardiometcondbr_2016 if sample_final==1, row col chi
tab SEX daytimedysfunction if sample_final==1, row col chi
tab SEX insomnia_symptoms if sample_final==1, row col chi


reg AGE2016 i.SEX if sample_final==1
reg zcesd_2016 i.SEX if sample_final==1
reg bmi_2016 i.SEX if sample_final==1
reg sleep_composite i.SEX if sample_final==1

save finaldata_unimputed_FINAL, replace


**TAKE INTO ACCOUNT SAMPLING DESIGN COMPLEXITY, ON IMPUTED DATA*** 
use finaldata_imputed_FINAL,clear

mi svyset secu [pweight=vbs1618wgtr], strata(stratum)
 
foreach x1 of varlist  SEX RACE_ETHN NonWhite education  totwealth_2016 marital_2016 work_st_2016 smoking_2016 physic_act_2016 srh_2016  bmibr_2016 cardiometcondbr_2016 hurd_dem expert_dem lasso_dem  alcohol_2016  daytimedysfunction insomnia_symptoms {
	mi estimate: svy, subpop(sample_final): prop `x1'
}
 

foreach x2 of varlist AGE2016 zcesd_2016 bmi_2016 sleep_composite pNfL pGDF_15 pGFAP LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR  {
	mi estimate: svy, subpop(sample_final): mean `x2'
}

**************SEX-STRATIFIED ANALYSIS***************************

capture drop Men
mi passive: gen Men=1 if SEX==1 & sample_final==1
mi passive: replace Men=0 if Men~=1 & SEX~=. & sample_final==1

capture drop Women
mi passive: gen Women=1 if SEX==2 & sample_final==1
mi passive: replace Women=0 if Women~=1 & SEX~=. & sample_final==1

capture drop NHW
mi passive: gen NHW=1 if RACE_ETHN==1 & sample_final==1
mi passive: replace NHW=0 if NHW~=1 & RACE_ETHN~=. & sample_final==1

capture drop NHB
mi passive: gen NHB=1 if RACE_ETHN==2 & sample_final==1
mi passive: replace NHB=0 if NHB~=1 & RACE_ETHN~=. & sample_final==1


capture drop HISP
mi passive: gen HISP=1 if RACE_ETHN==3 & sample_final==1
mi passive: replace HISP=0 if HISP~=1 & RACE_ETHN~=. & sample_final==1 


capture drop OTHER
mi passive: gen OTHER=1 if RACE_ETHN==4 & sample_final==1
mi passive: replace OTHER=0 if OTHER~=1 & RACE_ETHN~=. & sample_final==1


capture drop NonWhite
mi passive: gen NonWhite=0 if RACE_ETHN==1 & sample_final==1
mi passive: replace NonWhite=1 if RACE_ETHN!=1 & RACE_ETHN!=. & sample_final==1



**Men**

foreach x1 of varlist SEX RACE_ETHN NonWhite education  totwealth_2016 marital_2016 work_st_2016 smoking_2016 physic_act_2016 srh_2016  bmibr_2016 cardiometcondbr_2016 hurd_dem expert_dem lasso_dem alcohol_2016 daytimedysfunction insomnia_symptoms {
	mi estimate: svy, subpop(Men): prop `x1' 
}
 

foreach x2 of varlist AGE2016 zcesd_2016 bmi_2016 sleep_composite pNfL pGDF_15 pGFAP LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
	mi estimate: svy, subpop(Men): mean `x2'
}


**Women**


foreach x1 of varlist SEX RACE_ETHN NonWhite education  totwealth_2016 marital_2016 work_st_2016 smoking_2016 physic_act_2016 srh_2016  bmibr_2016 cardiometcondbr_2016 hurd_dem expert_dem lasso_dem alcohol_2016 daytimedysfunction insomnia_symptoms {
	mi estimate: svy, subpop(Women): prop `x1' 
}
 

foreach x2 of varlist AGE2016 zcesd_2016 bmi_2016 sleep_composite pNfL pGDF_15 pGFAP LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
	mi estimate: svy, subpop(Women): mean `x2'
}



************************DIFFERENCES BY SEX **************************

foreach x1 of varlist RACE_ETHN NonWhite education  totwealth_2016 marital_2016 work_st_2016 smoking_2016 physic_act_2016 srh_2016  bmibr_2016 cardiometcondbr_2016 hurd_dem expert_dem lasso_dem   alcohol_2016 daytimedysfunction insomnia_symptoms {
	mi estimate: svy, subpop(sample_final): mlogit `x1' SEX
}

 

foreach x2 of varlist AGE2016 zcesd_2016 bmi_2016 sleep_composite pNfL pGDF_15 pGFAP LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
	mi estimate: svy, subpop(sample_final): reg `x2' SEX
}



save finaldata_imputed_FINAL, replace


capture log close





capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\TABLE2.txt", text replace



****************************TABLE 2***********************************

use finaldata_imputed_FINAL,clear

capture drop zsleep_composite
egen zsleep_composite=std(sleep_composite) if sample_final==1

**********************MODEL 1****************************

***Overall***


foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(sample_final): reg `y' `x' SEX AGE2016 NonWhite bmi_2016
}
}


****MEN*******



foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(Men): reg `y' `x' SEX AGE2016 NonWhite bmi_2016
}
}




****WOMEN*******


foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(Women): reg `y' `x' SEX AGE2016 NonWhite bmi_2016
}
}


*************Difference by sex******************


foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(sample_final): reg `y' c.`x'##c.SEX AGE2016 NonWhite bmi_2016
}
}


********************MODEL 2*********************************************

***Overall***


foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(sample_final): reg `y' `x' SEX AGE2016 NonWhite bmi_2016 i.education  i.totwealth_2016 i.marital_2016 i.work_st_2016 i.smoking_2016 i.physic_act_2016 i.srh_2016  i.cardiometcondbr_2016
}
}


****MEN*******



foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(Men): reg `y' `x' SEX AGE2016 NonWhite bmi_2016 i.education  i.totwealth_2016 i.marital_2016 i.work_st_2016 i.smoking_2016 i.physic_act_2016 i.srh_2016  i.cardiometcondbr_2016
}
}




****WOMEN*******


foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(Women): reg `y' `x' SEX AGE2016 NonWhite bmi_2016 i.education  i.totwealth_2016 i.marital_2016 i.work_st_2016 i.smoking_2016 i.physic_act_2016 i.srh_2016  i.cardiometcondbr_2016
}
}


*************Difference by sex******************


foreach y of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(sample_final): reg `y' c.`x'##c.SEX AGE2016 NonWhite bmi_2016 i.education  i.totwealth_2016 i.marital_2016 i.work_st_2016 i.smoking_2016 i.physic_act_2016 i.srh_2016  i.cardiometcondbr_2016
}
}

save finaldata_imputed_FINAL,replace

capture log close


capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\TABLE3_INTERACTIONS.txt", text replace


**********************************TABLE 3: INTERACTIONS***********************************

use finaldata_imputed_FINAL,clear


***ABOVE VS. BELOW MEDIAN PROTEOMIC MODERATORS**********
capture drop *_abovemedian


foreach x of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
xtile `x'_abovemedian=`x' if sample_final==1,nq(2)	
	
}

**Z-SCORING OF PLASMA PROTEINS FOR INTERACTIONS AND FOR NFL OUTCOME**********
capture drop zLn*

foreach x of varlist LnpNfL LnpGDF_15 LnpGFAP LnpAbeta42 LnpAB42_40_ratio Lnpptau181 LnpuPAR {
mi passive: egen z`x'=std(`x') if sample_final==1	
	
}


su z*
tab1 *_abovemedian

**************************************INTERACTIONS**************************************

******INTERACTION WITH GDF-15*******************

foreach y of varlist zLnpNfL zLnpGFAP zLnpAbeta42 zLnpAB42_40_ratio zLnpptau181 zLnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(sample_final): reg `y' c.`x'##c.zLnpGDF_15 SEX AGE2016 NonWhite bmi_2016
}
}


**********INTERACTION WITH GFAP*****************

foreach y of varlist zLnpNfL zLnpGDF_15 zLnpAbeta42 zLnpAB42_40_ratio zLnpptau181 zLnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(sample_final): reg `y' c.`x'##c.zLnpGFAP SEX AGE2016 NonWhite bmi_2016
}
}


save finaldata_imputed_FINAL,replace

capture log close





capture log close
capture log using "E:\16GBBACKUPUSB\BACKUP_USB_SEPTEMBER2014\May Baydoun_folder\UK_BIOBANK_PROJECT\UKB_PAPER32_NFL_SLEEP_HARMONIZED\OUTPUT\HRS\TABLE3_STRATIFIED.txt", text replace


use finaldata_imputed_FINAL,clear


******************************STRATIFIED ANALYSIS***************************************


capture drop GDF15BELOW
gen GDF15BELOW=.
replace GDF15BELOW=1 if LnpGDF_15_abovemedian==1 & sample_final==1
replace GDF15BELOW=0 if GDF15BELOW~=1 & sample_final==1

capture drop GDF15ABOVE
gen GDF15ABOVE=.
replace GDF15ABOVE=1 if LnpGDF_15_abovemedian==2 & sample_final==1
replace GDF15ABOVE=0 if GDF15ABOVE~=1 & sample_final==1



capture drop GFAPBELOW
gen GFAPBELOW=.
replace GFAPBELOW=1 if LnpGFAP_abovemedian==1 & sample_final==1
replace GFAPBELOW=0 if GFAPBELOW~=1 & sample_final==1

capture drop GFAPABOVE
gen GFAPABOVE=.
replace GFAPABOVE=1 if LnpGFAP_abovemedian==2 & sample_final==1
replace GFAPABOVE=0 if GFAPABOVE~=1 & sample_final==1

**************BELOW MEDIAN GDF-15*******************


foreach y of varlist zLnpNfL zLnpGFAP zLnpAbeta42 zLnpAB42_40_ratio zLnpptau181 zLnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(GDF15BELOW): reg `y' c.`x' SEX AGE2016 NonWhite bmi_2016
}
}


**************ABOVE MEDIAN GDF-15*******************


foreach y of varlist zLnpNfL zLnpGFAP zLnpAbeta42 zLnpAB42_40_ratio zLnpptau181 zLnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(GDF15ABOVE): reg `y' c.`x' SEX AGE2016 NonWhite bmi_2016 
}
}

****************BELOW MEDIAN GFAP************************


foreach y of varlist zLnpNfL zLnpGDF_15 zLnpAbeta42 zLnpAB42_40_ratio zLnpptau181 zLnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(GFAPBELOW): reg `y' c.`x' SEX AGE2016 NonWhite bmi_2016
}
}


****************ABOVE MEDIAN GFAP************************


foreach y of varlist zLnpNfL zLnpGDF_15 zLnpAbeta42 zLnpAB42_40_ratio zLnpptau181 zLnpuPAR {
foreach x of varlist zsleep_composite daytimedysfunction insomnia_symptoms {
	
	mi estimate: svy, subpop(GFAPABOVE): reg `y' c.`x' SEX AGE2016 NonWhite bmi_2016 
}
}



save finaldata_imputed_FINAL,replace


capture log close
