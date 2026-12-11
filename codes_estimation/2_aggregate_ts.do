/////////////////////////////////////////////////////////////////////////
//
// THIS DO-FILE PRODUCES FIGURE 2 IN CALVERT JUMP ET AL. (2025)
//
/////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////
// PREAMBLE (CHANGE CD HERE)

clear
if "${MASTER_RUN}" == "" cd /home/robert/Documents/git/jump-rabensteiner/codes  // skipped when run from 0_master.do
*cd "C:\Users\raben\OneDrive - University of Greenwich\Research\jump-rabensteiner\codes"

///////////////////////////////////////////////////////
// OPEN DATASET

// Panel A: GB employment rate (16+), summed over districts from the APS
// district data (aps_clean.dta, built by 1_make_dataset.do)
use aps_clean, clear
collapse (sum) empall allpeople, by(year)
gen emprate = 100 * empall / allpeople
keep year emprate
tempfile aps_total
save `aps_total'

// Panels B-D: ONS aggregate series (panel B uses emp_rate, aged 16-64)
import delim ../data_raw/aggregate_data/agg_data.csv, clear
merge 1:1 year using `aps_total', nogenerate

tsset year
keep if year >= 2004 & year <= 2019

gen real_hourly_pay = hourly_pay / (cpi / 100)

label var real_hourly_pay "real hourly pay"
label var labour_share "labour share "

// Ensure x-axis stops at 2019
local xaxis xscale(range(2004 2019)) xlabel(2004(2)2019, grid)

/////////////////////
// FIGURE 2 PANEL 1

tsline emprate, ///
graphregion(color(white)) lcolor("black") ///
ylab(, grid) `xaxis' ///
ytitle("") xtitle("", height(5)) ///
title("Panel A: Employment rate (in %)", position(11))
graph export ../figures/figure_2_emprate.pdf, as(pdf) replace

/////////////////////
// FIGURE 2 PANEL 2 (aged 16 to 64)

tsline emp_rate, ///
graphregion(color(white)) lcolor("black") ///
ylab(, grid) `xaxis' ///
ytitle("") xtitle("", height(5)) ///
title("Panel B: Employment rate (aged 16 to 64, in %)", position(11))
graph export ../figures/figure_2_emprate_16_64.pdf, as(pdf) replace

/////////////////////
// FIGURE 2 PANEL 3

tsline real_hourly_pay, ///
graphregion(color(white)) lcolor("black") ///
ylab(, grid) `xaxis' ///
ytitle("") xtitle("", height(5)) ///
title("Panel C: Real hourly pay (£/h, 2015 prices)", position(11))
graph export ../figures/figure_2_real_hourly_pay.pdf, as(pdf) replace

/////////////////////
// FIGURE 2 PANEL 4

tsline labour_share, ///
graphregion(color(white)) lcolor("black") ///
ylab(, grid) `xaxis' ///
ytitle("") xtitle("", height(5)) ///
title("Panel D: Labour share of income (in %)", position(11))
graph export ../figures/figure_2_labour_share.pdf, as(pdf) replace
