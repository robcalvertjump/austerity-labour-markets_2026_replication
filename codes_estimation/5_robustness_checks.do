/////////////////////////////////////////////////////////////////////////
//
// THIS DO-FILE PRODUCES THE ROBUSTNESS RESULTS IN CALVERT JUMP ET AL. (2025)
//
/////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////
// PREAMBLE (CHANGE CD HERE)

clear
if "${MASTER_RUN}" == "" cd /home/robert/Documents/git/jump-rabensteiner/codes  // skipped when run from 0_master.do

///////////////////////////////////////////////////////
// OPEN DATASET

use austerity_dataset

xtset id year

///////////////////////////////////////////////////////
// GENERATE LEADS AND LAGS
 
tabulate year, gen(period)
gen lead6 = impact*period1    //(2004)
gen lead5 = impact*period2    //(2005)
gen lead4 = impact*period3    //(2006)
gen lead3 = impact*period4    //(2007)
gen lead2 = impact*period5    //(2008)
gen lead1 = impact*period6    //(2009)
gen t_0   = impact*period7    //(2010)
gen lag1  = impact*period8    //(2011)
gen lag2  = impact*period9    //(2012)
gen lag3  = impact*period10   //(2013)
gen lag4  = impact*period11   //(2014)
gen lag5  = impact*period12   //(2015)
gen lag6  = impact*period13   //(2016)
gen lag7  = impact*period14   //(2017)
gen lag8  = impact*period15   //(2018)
gen lag9  = impact*period16   //(2019)

drop period*

label variable lead6 "-6"
label variable lead5 "-5"
label variable lead4 "-4"
label variable lead3 "-3"
label variable lead2 "-2"
label variable lead1 "-1"
label variable t_0   "0"
label variable lag1  "1"
label variable lag2  "2"
label variable lag3  "3"
label variable lag4  "4"
label variable lag5  "5"
label variable lag6  "6"
label variable lag7  "7"
label variable lag8  "8"
label variable lag9  "9"

replace lead1 = 0

gen D = 0
replace D = 1 if year > 2009
gen Du_ausimpact = D * impact

///////////////////////////////////////////////////////
// ENCODE REGION

*encode region, generate(regdum)

///////////////////////////////////////////////////////
// PLOT FIGURES

/*

/////////////////////
// REGION-BY-YEAR FIXED EFFECTS: EMPLOYMENT

xtreg emprate lead* t_0 lag* i.year##i.regdum, fe cluster(id)
estimates store results_emprate

coefplot results_emprate, omitted vertical keep(lead* t_0 lag*) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) addplot(line @b @at ) ///
ylab(, grid) xlab(, grid) ///
ytitle("Estimated %pt impact of £100 of austerity", height(5)) ///
xtitle("Years in relation to austerity (0 = 2010)", height(5)) ///
title("Total employment rate")

/////////////////////
// REGION-BY-YEAR FIXED EFFECTS: WAGES

xtreg grosspay lead* t_0 lag* i.year##regdum, fe cluster(id)
estimates store results_grosspay

coefplot results_grosspay, omitted vertical keep(lead* t_0 lag*) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) addplot(line @b @at ) ///
ylab(, grid) xlab(, grid) ///
ytitle("Estimated £/h impact of £100 of austerity", height(5)) ///
xtitle("Years in relation to austerity (0 = 2010)", height(5)) ///
title("Median gross hourly pay")

/////////////////////
// REGION-BY-YEAR FIXED EFFECTS: GVA

xtreg loggva lead* t_0 lag1 lag2 lag3 lag4 lag5 lag6 i.year##regdum, fe cluster(id)
estimates store results_loggva

coefplot results_loggva, omitted vertical keep(lead* t_0 lag*) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) addplot(line @b @at ) ///
ylab(, grid) xlab(, grid) ///
ytitle("Estimated log impact of £100 of austerity", height(5)) ///
xtitle("Years in relation to austerity (0 = 2010)", height(5)) ///
title("Log gross value added")

*/

////////////////////////////
// FIGURE B1 PANEL 1

preserve
drop if Region == "East"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_East
restore

preserve
drop if Region == "East Midlands"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_EastMid
restore

preserve
drop if Region == "London"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_London
restore

preserve
drop if Region == "North East"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_NorthEast
restore

preserve
drop if Region == "North West"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_NorthWest
restore

preserve
drop if Region == "Scotland"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_Scot
restore

preserve
drop if Region == "South East"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_SouthEast
restore

preserve
drop if Region == "South West"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_SouthWest
restore

preserve
drop if Region == "Wales"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_Wales
restore

preserve
drop if Region == "West Midlands"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_WestMid
restore

preserve
drop if Region == "Yorkshire and The Humber"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store no_Yorks
restore

coefplot no_East no_EastMid no_London no_NorthEast no_NorthWest no_Scot ///
         no_SouthEast no_SouthWest no_Wales no_WestMid no_Yorks, ///
	 omitted drop(20* _cons) aseq swapnames ///
	 coeflabels(no_East = "East" ///
                    no_EastMid = "East Midlands" ///
                    no_London = "London" ///
		    no_NorthEast = "North East" ///
		    no_NorthWest = "North West" ///
		    no_Scot = "Scotland" ///
		    no_SouthEast = "South East" ///
		    no_SouthWest = "South West" ///
		    no_Wales = "Wales" ///
		    no_WestMid = "West Midlands" ///
		    no_Yorks = "Yorks & Humber") ///
         graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated %-point impact of £100 of cuts per working age adult", position(11) size(medsmall)) ///
         title("Panel A: Employment rate (leave one out)", margin(b=5))
graph export ../figures/figure_b1_emp.pdf, as(pdf) replace
graph export ../figures/figure_b1_emp.png, as(png) width(1200) replace
	 
////////////////////////////
// FIGURE B1 PANEL 2

preserve
drop if Region == "East"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_East
restore

preserve
drop if Region == "East Midlands"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_EastMid
restore

preserve
drop if Region == "London"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_London
restore

preserve
drop if Region == "North East"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_NorthEast
restore

preserve
drop if Region == "North West"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_NorthWest
restore

preserve
drop if Region == "Scotland"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_Scot
restore

preserve
drop if Region == "South East"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_SouthEast
restore

preserve
drop if Region == "South West"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_SouthWest
restore

preserve
drop if Region == "Wales"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_Wales
restore

preserve
drop if Region == "West Midlands"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_WestMid
restore

preserve
drop if Region == "Yorkshire and The Humber"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store no_Yorks
restore

coefplot no_East no_EastMid no_London no_NorthEast no_NorthWest no_Scot ///
         no_SouthEast no_SouthWest no_Wales no_WestMid no_Yorks, ///
	 omitted drop(20* _cons) aseq swapnames ///
	 coeflabels(no_East = "East" ///
                    no_EastMid = "East Midlands" ///
                    no_London = "London" ///
		    no_NorthEast = "North East" ///
		    no_NorthWest = "North West" ///
		    no_Scot = "Scotland" ///
		    no_SouthEast = "South East" ///
		    no_SouthWest = "South West" ///
		    no_Wales = "Wales" ///
		    no_WestMid = "West Midlands" ///
		    no_Yorks = "Yorks & Humber") ///
         graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated £/h impact of £100 of cuts per working age adult", position(11) size(medsmall)) ///
         title("Panel B: Median gross hourly pay (leave one out)", margin(b=5))
graph export ../figures/figure_b1_pay.pdf, as(pdf) replace
graph export ../figures/figure_b1_pay.png, as(png) width(1200) replace

////////////////////////////
// FIGURE B2 PANEL 1

preserve
keep if Region == "East"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_East
restore

preserve
keep if Region == "East Midlands"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_EastMid
restore

preserve
keep if Region == "London"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_London
restore

preserve
keep if Region == "North East"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_NorthEast
restore

preserve
keep if Region == "North West"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_NorthWest
restore

preserve
keep if Region == "Scotland"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_Scot
restore

preserve
keep if Region == "South East"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_SouthEast
restore

preserve
keep if Region == "South West"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_SouthWest
restore

preserve
keep if Region == "Wales"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_Wales
restore

preserve
keep if Region == "West Midlands"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_WestMid
restore

preserve
keep if Region == "Yorkshire and The Humber"
qui xtreg emprate Du_ausimpact i.year, fe cluster(id)
estimates store yes_Yorks
restore

coefplot yes_East yes_EastMid yes_London yes_NorthEast yes_NorthWest yes_Scot ///
         yes_SouthEast yes_SouthWest yes_Wales yes_WestMid yes_Yorks, ///
	 omitted drop(20* _cons) aseq swapnames ///
	 coeflabels(yes_East = "East" ///
                    yes_EastMid = "East Midlands" ///
                    yes_London = "London" ///
		    yes_NorthEast = "North East" ///
		    yes_NorthWest = "North West" ///
		    yes_Scot = "Scotland" ///
		    yes_SouthEast = "South East" ///
		    yes_SouthWest = "South West" ///
		    yes_Wales = "Wales" ///
		    yes_WestMid = "West Midlands" ///
		    yes_Yorks = "Yorks & Humber") ///
         graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated %-point impact of £100 of cuts per working age adult", position(11) size(medsmall)) ///
         title("Panel A: Employment rate (keep one in)", margin(b=5))
graph export ../figures/figure_b2_emp.pdf, as(pdf) replace
graph export ../figures/figure_b2_emp.png, as(png) width(1200) replace

////////////////////////////
// FIGURE B2 PANEL 2

preserve
keep if Region == "East"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_East
restore

preserve
keep if Region == "East Midlands"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_EastMid
restore

preserve
keep if Region == "London"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_London
restore

preserve
keep if Region == "North East"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_NorthEast
restore

preserve
keep if Region == "North West"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_NorthWest
restore

preserve
keep if Region == "Scotland"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_Scot
restore

preserve
keep if Region == "South East"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_SouthEast
restore

preserve
keep if Region == "South West"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_SouthWest
restore

preserve
keep if Region == "Wales"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_Wales
restore

preserve
keep if Region == "West Midlands"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_WestMid
restore

preserve
keep if Region == "Yorkshire and The Humber"
qui xtreg grosspay Du_ausimpact i.year, fe cluster(id)
estimates store yes_Yorks
restore

coefplot yes_East yes_EastMid yes_London yes_NorthEast yes_NorthWest yes_Scot ///
         yes_SouthEast yes_SouthWest yes_Wales yes_WestMid yes_Yorks, ///
	 omitted drop(20* _cons) aseq swapnames ///
	 coeflabels(yes_East = "East" ///
                    yes_EastMid = "East Midlands" ///
                    yes_London = "London" ///
		    yes_NorthEast = "North East" ///
		    yes_NorthWest = "North West" ///
		    yes_Scot = "Scotland" ///
		    yes_SouthEast = "South East" ///
		    yes_SouthWest = "South West" ///
		    yes_Wales = "Wales" ///
		    yes_WestMid = "West Midlands" ///
		    yes_Yorks = "Yorks & Humber") ///
         graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated £/h impact of £100 of cuts per working age adult", position(11) size(medsmall)) ///
         title("Panel B: Median gross hourly pay (keep one in)", margin(b=5))
graph export ../figures/figure_b2_pay.pdf, as(pdf) replace
graph export ../figures/figure_b2_pay.png, as(png) width(1200) replace
	 
////////////////////////////
// FIGURE B3

* tabulate missing values for ausimpact, emprate and grosspay
misstable sum ausimpact emprate grosspay, all

* tabulate missing values for GVA
preserve
drop if year > 2016
misstable sum loggva, all
restore

* generate missing value indicators
misstable sum ausimpact grosspay, all gen(miss_)

* model missing values
logit miss_grosspay emprate ausimpact i.year

* multiple imputation for gross pay
mi set wide
mi register imputed grosspay
mi register regular emprate lead* t_0 lag* year id
mi impute regress grosspay = emprate lead* t_0 lag* i.year i.id, ///
                                add(5) rseed(1234) noisily replace
* midiagplots grosspay, m(1/5) combine

* run regression
mi estimate: xtreg grosspay lead* t_0 lag* i.year, fe cluster(id)
estimates store results_grosspay

* make plot
coefplot results_grosspay, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
subtitle("Estimated £/h impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ylab(-.2(.05).1, labsize(small) grid) ///
ytitle("") xtitle("", height(5)) ///
title("Median gross hourly pay (multiple imputation)", position(11) size(medium))
graph export ../figures/figure_b3_pay.pdf, as(pdf) replace
graph export ../figures/figure_b3_pay.png, as(png) width(1200) replace




