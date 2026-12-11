/////////////////////////////////////////////////////////////////////////
//
// THIS DO-FILE MAKES THE DATASET FOR CALVERT JUMP ET AL. (2025)
//
/////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////
// PREAMBLE (CHANGE CD HERE)

clear
if "${MASTER_RUN}" == "" cd /home/robert/Documents/git/jump-rabensteiner/codes  // skipped when run from 0_master.do
*cd "C:\Users\raben\OneDrive - University of Greenwich\Research\jump-rabensteiner\codes"

///////////////////////////////////////////////////////
// PREP FETZER DATA 

/* import delimited ../data_processed/fetzer_austerity_data.csv, clear */
use "../data_raw/DISTRICT.dta", clear
drop if substr(code, 1, 1) == "N"

rename code geogcode
rename totalimpact_finlosswapyr ausimpact
rename housing_allowance_finlosswapyr housingallowance
rename bedroom_tax_finlosswapyr bedroomtax
rename nondep_deductions_finlosswapyr nondepdeduct
rename benefit_cap_finlosswapyr benefitcap
rename counciltaxbenefit_finlosswapyr counciltaxbenefit // check 
rename disabilitylivingallow_finlosswap disabilityallowance
rename incapacitybenefits_finlosswapyr incapacityben
rename childbenefit_finlosswapyr childbenefit
rename taxcredits_finlosswapyr taxcredits
rename indexing_finlosswapyr indexing

keep geogcode lad16cdo Area Region year ausimpact housingallowance ///
     bedroomtax nondepdeduct benefitcap counciltaxbenefit ///
     disabilityallowance incapacityben childbenefit taxcredits indexing

drop if year < 2004
expand 5 if year == 2015, generate(new)
sort geogcode year new
by geogcode: replace year = _n + 2003 if new == 1

drop new
sort geogcode year
destring housingallowance - ausimpact, force replace

* INFER MISSING AUSIMPACT OBSERVATION FOR MERTHYR TYDFIL
replace ausimpact = housingallowance + bedroomtax + nondepdeduct + ///
                    benefitcap + counciltaxbenefit + disabilityallowance + ///
		    incapacityben + childbenefit + taxcredits + indexing ///
		    if Area == "Merthyr Tydfil"

save fetzer_clean, replace 

///////////////////////////////////////////////////////
// PREP ANNUAL POPULATION SURVEY DATA

import delimited ../data_processed/aps_aggregates.csv, clear

rename date year
rename t011allaged16overallallpeople allpeople
rename t012allaged16overallmales allmale
rename t013allaged16overallfemales allfem

rename t017allaged16overinemploymentall empall
rename t018allaged16overinemploymentmal empmales
rename t019allaged16overinemploymentfem empfemales

rename t0122aged1664allallpeople allpeople1664
rename t0123aged1664allmales allmale1664
rename t0124aged1664allfemales allfem1664

rename t0128aged1664inemploymentallpeop empall1664
rename t0129aged1664inemploymentmales empmales1664
rename t0130aged1664inemploymentfemales empfemales1664

sort geogcode year
drop if geogcode == "Column Total"

destring allpeople - empfemales1664, force replace

save aps_clean, replace

///////////////////////////////////////////////////////
// PREP ASHE DATA

import delimited ../data_processed/ashe_aggregates.csv, clear

keep geogcode date total_hourlypaygross total_hourlypayexcludingovertime 

rename date year
rename total_hourlypaygross grosspay
rename total_hourlypayexcludingovertime basicpay

sort geogcode year
drop if geogcode == "Column Total"

destring grosspay - basicpay, force replace

save ashe_clean, replace

//

import delimited ../data_processed/ashe_malefemale.csv, clear

rename date year
rename male_hourlypaygross grosspaymales
rename female_hourlypaygross grosspayfemales

sort geogcode year
drop if geogcode == "Column Total"

destring grosspaymales - grosspayfemales, force replace

save ashe_clean_malefemale, replace

//

import delimited ../data_processed/ashe_malefemaletime.csv, clear

rename date year
rename malefulltimeworkers_hourlypaygro grosspaymalesfulltime
rename maleparttimeworkers_hourlypaygro grosspaymalesparttime
rename femalefulltimeworkers_hourlypayg grosspayfemalesfulltime
rename femaleparttimeworkers_hourlypayg grosspayfemalesparttime
keep geogcode year grosspaymalesfulltime grosspaymalesparttime grosspayfemalesfulltime grosspayfemalesparttime

sort geogcode year
drop if geogcode == "Column Total"
drop if year == 2024

destring grosspaymalesfulltime - grosspayfemalesparttime, force replace

save ashe_clean_malefemaletime, replace

//

import delimited ../data_processed/ashe_percentiles.csv, clear

rename date year

sort geogcode year
drop if geogcode == "Column Total"

order geogcode year pct_90_hourlypaygross pct_80_hourlypaygross pct_70_hourlypaygross ///
      pct_60_hourlypaygross pct_50_hourlypaygross pct_40_hourlypaygross pct_30_hourlypaygross ///
      pct_20_hourlypaygross pct_10_hourlypaygross

destring pct_90_hourlypaygross - pct_10_hourlypaygross, force replace

save ashe_clean_percentiles, replace
///////////////////////////////////////////////////////
// PREP ONS GVA DATA

import delimited ../data_processed/ons_gva_data.csv, clear

save ons_gva, replace

///////////////////////////////////////////////////////
// MERGE FETZER WITH APS, ASHE AND ONS DATA

use fetzer_clean, clear

merge 1:1 geogcode year using aps_clean
drop _merge

merge 1:1 geogcode year using ashe_clean
drop _merge

merge 1:1 geogcode year using ashe_clean_malefemale
drop _merge

merge 1:1 geogcode year using ashe_clean_malefemaletime
drop _merge

merge 1:1 geogcode year using ashe_clean_percentiles
drop _merge

merge 1:1 geogcode year using ons_gva // note only goes up to 2016
drop _merge

egen id = group(geogcode)
xtset id year

///////////////////////////////////////////////////////
// PREP SHOCK AND OUTCOME VARIABLES

gen impact = ausimpact / 100

gen emprate = 100 * empall / allpeople
gen emprate_16_64 = 100 * empall1664 / allpeople1664

gen empratemales = 100 * empmales / allmale
gen empratefemales = 100 * empfemales / allfem

gen loggva = log(gva_total)
gen loggvapc = log(gva_percap)
gen gva_perworker = gva_total / empall
gen loggvapw = log(gva_perworker)

///////////////////////////////////////////////////////
// DROP CITY OF LONDON AND SCILLY ISLES
drop if Area == "City of London"
drop if Area == "Isles of Scilly"

* note City of London is a significant outlier,
* and is usually dropped from LAD-based analyses

///////////////////////////////////////////////////////
// KEEP ONLY THE VARIABLES USED IN STAGES 3-6

keep geogcode year id Region ///
     impact ausimpact housingallowance bedroomtax nondepdeduct benefitcap ///
     counciltaxbenefit disabilityallowance incapacityben childbenefit ///
     taxcredits indexing ///
     emprate emprate_16_64 empratemales empratefemales ///
     grosspay grosspaymales grosspayfemales ///
     grosspaymalesfulltime grosspayfemalesfulltime ///
     pct_80_hourlypaygross pct_70_hourlypaygross pct_60_hourlypaygross ///
     pct_50_hourlypaygross pct_40_hourlypaygross pct_30_hourlypaygross ///
     pct_20_hourlypaygross ///
     gva_percap loggva loggvapc loggvapw

///////////////////////////////////////////////////////
// SAVE DATASET

save austerity_dataset, replace





