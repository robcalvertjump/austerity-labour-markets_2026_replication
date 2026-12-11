/////////////////////////////////////////////////////////////////////////
//
// THIS DO-FILE PRODUCES THE MAIN RESULTS IN CALVERT JUMP ET AL. (2025)
//
/////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////
// PREAMBLE (CHANGE CD HERE)

clear
if "${MASTER_RUN}" == "" cd /home/robert/Documents/git/jump-rabensteiner/codes  // skipped when run from 0_master.do
*cd "C:\Users\raben\OneDrive - University of Greenwich\Research\jump-rabensteiner\codes"

///////////////////////////////////////////////////////
// OPEN DATASET

use austerity_dataset

xtset id year

///////////////////////////////////////////////////////
// AGGREGATE TO TWO PERIODS (PRE-TREAT AND POST-TREAT)

sort id year
gen period = 1
replace period = 2 if year > 2009
collapse (mean) impact emprate grosspay loggva, by(id period)
xtset id period

///////////////////////////////////////////////////////
// GENERATE DIFFERENCES

by id: gen d_emprate = emprate - L.emprate
by id: gen d_grosspay = grosspay - L.grosspay
by id: gen d_loggva = loggva - L.loggva

drop if period == 1

///////////////////////////////////////////////////////
// CHECK LINEAR REGRESSIONS

reg d_emprate impact
reg d_grosspay impact
reg d_loggva impact

///////////////////////////////////////////////////////
// PLOT SCATTERS

graph twoway (scatter d_emprate impact, mcolor(black)) ///
             (fpfitci d_emprate impact, estopts(degree(3)) ///
          lcolor(black) fcolor(%90)), ///
graphregion(color(white)) ///
ylab(, grid) xlab(, grid) legend(off) xsize(6) ///
ytitle("Change in employment rate (%pts)", height(5)) ///
xtitle("Overall austerity impact (in 100s of £ per working age adult)", height(5)) ///
title("Panel A: Linearity of treatment effect on employment rate", margin(b=5) position(11) size(medium))
graph export ../figures/figure_causality_emprate.pdf, as(pdf) replace

graph twoway (scatter d_grosspay impact, mcolor(black)) ///
             (fpfitci d_grosspay impact, estopts(degree(3)) ///
          lcolor(black) fcolor(%90)), ///
graphregion(color(white)) ///
ylab(, grid) xlab(, grid) legend(off) xsize(6) ///
ytitle("Change in median gross pay (£/h)", height(5)) ///
xtitle("Overall austerity impact (in 100s of £ per working age adult)", height(5)) ///
title("Panel B: Linearity of treatment effect on median gross pay", margin(b=5) position(11) size(medium))
graph export ../figures/figure_causality_grosspay.pdf, as(pdf) replace

graph twoway (scatter d_loggva impact, mcolor(black)) ///
             (fpfitci d_loggva impact, estopts(degree(3)) ///
          lcolor(black) fcolor(%90)), ///
graphregion(color(white)) ///
ylab(, grid) xlab(, grid) legend(off) xsize(6) ///
ytitle("Change in log gross value added", height(5)) ///
xtitle("Overall austerity impact (in 100s of £ per working age adult)", height(5)) ///
title("Panel C: Linearity of treatment effect on log GVA", margin(b=5) position(11) size(medium))
graph export ../figures/figure_causality_gva.pdf, as(pdf) replace




