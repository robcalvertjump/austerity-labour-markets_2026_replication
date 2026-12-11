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
// MAKE DESCRIPTIVE STATISTICS TABLE

preserve

keep if year == 2004 | year == 2009 | year == 2016 | year == 2019
collect clear

label var ausimpact "Cuts per working age adult"
label var emprate "Employment rate (16+)"
label var emprate_16_64 "Employment rate (16-64)"
label var grosspay "Median gross hourly pay"
label var gva_percap "GVA per capita"

local vlist ausimpact emprate emprate_16_64 grosspay gva_percap

* compute summary stats
table (var year) (result), stat(mean `vlist') ///
                           stat(sd `vlist') ///
			   stat(min `vlist') ///
                           stat(max `vlist') ///
			   name(by) nototals

* format and eyeball
collect style cell result, nformat(%18.2fc)
collect style header year, title(hide)
collect preview

* export to latex
collect export ../tables/table_a1.tex, replace
			   
restore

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

///////////////////////////////////////////////////////
// PLOT FIGURES

/////////////////////
// FIGURE 3 PANEL 1

xtreg emprate lead* t_0 lag* i.year, fe cluster(id)
estimates store results_emprate

coefplot results_emprate, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small)grid) ///
subtitle("Estimated %-point impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5)) ///
title("Panel A: Employment rate", position(11) size(medium))
graph export ../figures/figure_3_emp.pdf, as(pdf) replace
graph export ../figures/figure_3_emp.png, as(png) width(1200)replace

* Employment rate 16-64
xtreg emprate_16_64 lead* t_0 lag* i.year, fe cluster(id)
estimates store results_emprate_16_64

coefplot results_emprate_16_64, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small)grid) ///
subtitle("Estimated %-point impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5)) ///
title("Employment rate (aged 16-64)", position(11) size(medium))
graph export ../figures/figure_b0_emp_16_64.pdf, as(pdf) replace
graph export ../figures/figure_b0_emp_16_64.png, as(png) width(1200) replace

// Joint graph
coefplot results_emprate results_emprate_16_64, omitted vertical drop(20* _cons) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small)grid) ///
subtitle("Estimated %-point impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5))

/////////////////////
// FIGURE 3 PANEL 2

xtreg grosspay lead* t_0 lag* i.year, fe cluster(id)
estimates store results_grosspay

coefplot results_grosspay, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
subtitle("Estimated £/h impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ylab(-.2(.05).1, labsize(small) grid) ///
ytitle("") xtitle("", height(5)) ///
title("Panel B: Median gross hourly pay", position(11) size(medium))
graph export ../figures/figure_3_pay.pdf, as(pdf) replace
graph export ../figures/figure_3_pay.png, as(png) width(1200) replace

/////////////////////
// FIGURE 4 PANEL 1

xtreg loggva lead* t_0 lag1 lag2 lag3 lag4 lag5 lag6 i.year, fe cluster(id)
estimates store results_loggva

coefplot results_loggva, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
ytitle("") xtitle("", height(5)) ///
subtitle("Estimated log impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
title("Panel A: Log gross value added", position(11) size(medium))
graph export ../figures/figure_4_gva.pdf, as(pdf) replace

/////////////////////
// FIGURE 4 PANEL 2

xtreg loggvapc lead* t_0 lag1 lag2 lag3 lag4 lag5 lag6 i.year, fe cluster(id)
estimates store results_loggvapc

coefplot results_loggvapc, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
ytitle("") xtitle("", height(5)) ///
subtitle("Estimated log impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
title("Panel B: Log gross value added per capita", position(11) size(medium))
graph export ../figures/figure_4_gvapercap.pdf, as(pdf) replace

/////////////////////
// FIGURE 4 PANEL 3

xtreg loggvapw lead* t_0 lag1 lag2 lag3 lag4 lag5 lag6 i.year, fe cluster(id)
estimates store results_loggvapw

coefplot results_loggvapw, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
ytitle("") xtitle("", height(5)) ///
subtitle("Estimated log impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
title("Panel C: Log gross value added per worker", position(11) size(medium))
graph export ../figures/figure_4_gvaperworker.pdf, as(pdf) replace

/////////////////////
// FIGURE A1 PANEL 1

xtreg empratemales lead* t_0 lag* i.year, fe cluster(id)
estimates store results_empratemales

coefplot results_empratemales, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
subtitle("Estimated %-point impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5)) ///
title("Panel A: Male employment rate", position(11) size(medium))
graph export ../figures/figure_A1_empmale.pdf, as(pdf) replace

/////////////////////
// FIGURE A1 PANEL 2

xtreg empratefemales lead* t_0 lag* i.year, fe cluster(id)
estimates store results_empratefemales

coefplot results_empratefemales, omitted vertical drop(20* _cons) ///
ciopts(recast(rcap)) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash)) addplot(line @b @at ) ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
subtitle("Estimated %-point impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5)) ///
title("Panel B: Female employment rate", position(11) size(medium))
graph export ../figures/figure_A1_empfemale.pdf, as(pdf) replace


/////////////////////
// FIGURE A1 PANEL 3

xtreg grosspaymales lead* t_0 lag* i.year, fe cluster(id)
estimates store results_grosspaymales

xtreg grosspaymalesfulltime lead* t_0 lag* i.year, fe cluster(id)
estimates store results_grosspaymalesft

coefplot (results_grosspaymalesft, recast(connected) ciopts(recast(rcap)) label(full-time)) ///
(results_grosspaymales, label(overall)) , ///
omitted vertical drop(20* _cons) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash))  ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
subtitle("Estimated £/h impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5)) ///
title("Panel C: Median male gross hourly pay", position(11) size(medium))
graph export ../figures/figure_A1_paymale.pdf, as(pdf) replace

/////////////////////
// FIGURE A1 PANEL 4

xtreg grosspayfemales lead* t_0 lag* i.year, fe cluster(id)
estimates store results_grosspayfemales

xtreg grosspayfemalesfulltime lead* t_0 lag* i.year, fe cluster(id)
estimates store results_grosspayfemalesft

coefplot (results_grosspayfemalesft, recast(connected) ciopts(recast(rcap)) label(full-time)) ///
(results_grosspayfemales, label(overall)) , ///
omitted vertical drop(20* _cons) ///
scheme(sj) graphregion(color(white)) ///
yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash))  ///
ylab(, grid) xlabel(1 "2004" 2 "2005" 3 "2006" 4 "2007" 5 "2008" 6 "2009" 7 "2010" 8 "2011" 9 "2012" 10 "2013" 11 "2014" 12 "2015" 13 "2016" 14 "2017" 15 "2018" 16 "2019", labsize(small) grid) /// 
ylab(, labsize(small) grid) ///
subtitle("Estimated £/h impact of £100 of austerity cuts per working age adult", position(11) size(medsmall)) ///
ytitle("") xtitle("", height(5)) ///
title("Panel D: Median female gross hourly pay", position(11) size(medium))
graph export ../figures/figure_A1_payfemales.pdf, as(pdf) replace


///////////////////////////////////////////////////////
// SIMPLE DIFF-IN-DIFFS WITH DIFFERENT IMPACT VARIABLES

gen D = 0
replace D = 1 if year > 2009
egen z_ausimpact = std(ausimpact)
egen z_housingallowance = std(housingallowance)
egen z_bedroomtax = std(bedroomtax)
egen z_nondepdeduct = std(nondepdeduct)
egen z_benefitcap = std(benefitcap)
egen z_counciltaxbenefit = std(counciltaxbenefit)
egen z_disabilityallowance = std(disabilityallowance)
egen z_incapacityben = std(incapacityben)
egen z_childbenefit = std(childbenefit)
egen z_taxcredits = std(taxcredits)
egen z_indexing = std(indexing)

gen Du_ausimpact = D * impact

gen D_ausimpact = D * z_ausimpact
gen D_housingallowance = D * z_housingallowance
gen D_bedroomtax = D * z_bedroomtax
gen D_nondepdeduct = D * z_nondepdeduct
gen D_benefitcap = D * z_benefitcap
gen D_counciltaxbenefit = D * z_counciltaxbenefit
gen D_disabilityallowance = D * z_disabilityallowance
gen D_incapacityben = D * z_incapacityben
gen D_childbenefit = D * z_childbenefit
gen D_taxcredits = D * z_taxcredits
gen D_indexing = D * z_indexing

label var D_ausimpact "Overall impact"
label var D_housingallowance "Housing allowance"
label var D_bedroomtax "Bedroom tax"
label var D_nondepdeduct "Dep. deductible"
label var D_benefitcap "Benefit cap"
label var D_counciltaxbenefit "Council tax benefit"
label var D_disabilityallowance "Disability allowance"
label var D_incapacityben "Incapacity benefit"
label var D_childbenefit "Child benefit"
label var D_taxcredits "Tax credits"
label var D_indexing "Indexing"

////////////////////////////
// FIGURE C2 PANEL 1

foreach var of varlist D_ausimpact D_housingallowance D_bedroomtax D_nondepdeduct ///
			   D_benefitcap D_counciltaxbenefit D_disabilityallowance ///
		   D_incapacityben D_childbenefit D_taxcredits D_indexing {
	
	qui xtreg empratemales `var' i.year, fe cluster(id)
	estimates store rm_`var'
	
}

coefplot rm_D_ausimpact rm_D_housingallowance rm_D_bedroomtax rm_D_nondepdeduct ///
		 rm_D_benefitcap rm_D_counciltaxbenefit rm_D_disabilityallowance ///
	 rm_D_incapacityben rm_D_childbenefit rm_D_taxcredits rm_D_indexing, ///
	 omitted drop(20* _cons) ///
		 graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated %pt impact of 1 s.d. of austerity", size(medsmall) position(11)) ///
		 title("Panel A: Male employment rate", position(11) size(medium))
graph export ../figures/figure_A2_empmales.pdf, as(pdf) replace

////////////////////////////
// FIGURE C2 PANEL 2

foreach var of varlist D_ausimpact D_housingallowance D_bedroomtax D_nondepdeduct ///
			   D_benefitcap D_counciltaxbenefit D_disabilityallowance ///
		   D_incapacityben D_childbenefit D_taxcredits D_indexing {
	
	qui xtreg empratefemales `var' i.year, fe cluster(id)
	estimates store rm_`var'
	
}

coefplot rm_D_ausimpact rm_D_housingallowance rm_D_bedroomtax rm_D_nondepdeduct ///
		 rm_D_benefitcap rm_D_counciltaxbenefit rm_D_disabilityallowance ///
	 rm_D_incapacityben rm_D_childbenefit rm_D_taxcredits rm_D_indexing, ///
	 omitted drop(20* _cons) ///
		 graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated %pt impact of 1 s.d. of austerity", size(medsmall) position(11)) ///
		 title("Panel B: Female employment rate", position(11) size(medium))
graph export ../figures/figure_A2_empfemales.pdf, as(pdf) replace

////////////////////////////
// FIGURE C2 PANEL 3

foreach var of varlist D_ausimpact D_housingallowance D_bedroomtax D_nondepdeduct ///
			   D_benefitcap D_counciltaxbenefit D_disabilityallowance ///
		   D_incapacityben D_childbenefit D_taxcredits D_indexing {
	
	qui xtreg grosspaymales `var' i.year, fe cluster(id)
	estimates store rm_`var'
	
}

coefplot rm_D_ausimpact rm_D_housingallowance rm_D_bedroomtax rm_D_nondepdeduct ///
		 rm_D_benefitcap rm_D_counciltaxbenefit rm_D_disabilityallowance ///
	 rm_D_incapacityben rm_D_childbenefit rm_D_taxcredits rm_D_indexing, ///
	 omitted drop(20* _cons) ///
		 graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated £/h impact of 1 s.d. of austerity", size(medsmall) position(11)) ///
		 title("Panel C: Median male gross hourly pay", position(11) size(medium))
graph export ../figures/figure_A2_paymales.pdf, as(pdf) replace

////////////////////////////
// FIGURE A2 PANEL 4

foreach var of varlist D_ausimpact D_housingallowance D_bedroomtax D_nondepdeduct ///
			   D_benefitcap D_counciltaxbenefit D_disabilityallowance ///
		   D_incapacityben D_childbenefit D_taxcredits D_indexing {
	
	qui xtreg grosspayfemales `var' i.year, fe cluster(id)
	estimates store rm_`var'
	
}

coefplot rm_D_ausimpact rm_D_housingallowance rm_D_bedroomtax rm_D_nondepdeduct ///
		 rm_D_benefitcap rm_D_counciltaxbenefit rm_D_disabilityallowance ///
	 rm_D_incapacityben rm_D_childbenefit rm_D_taxcredits rm_D_indexing, ///
	 omitted drop(20* _cons) ///
		 graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated £/h impact of 1 s.d. of austerity", size(medsmall) position(11)) ///
		 title("Panel D: Median female gross hourly pay", position(11) size(medium))
graph export ../figures/figure_A2_payfemales.pdf, as(pdf) replace

////////////////////////////
// FIGURE A3

foreach var of varlist pct_80_hourlypaygross pct_70_hourlypaygross pct_60_hourlypaygross ///
					   pct_50_hourlypaygross pct_40_hourlypaygross pct_30_hourlypaygross ///
			   pct_20_hourlypaygross {
	
	qui xtreg `var' Du_ausimpact i.year, fe cluster(id)
	estimates store rm_`var'
	
}

coefplot rm_pct_80_hourlypaygross rm_pct_70_hourlypaygross rm_pct_60_hourlypaygross ///
		 rm_pct_50_hourlypaygross rm_pct_40_hourlypaygross rm_pct_30_hourlypaygross ///
	 rm_pct_20_hourlypaygross, ///
	 omitted drop(20* _cons) aseq swapnames ///
	 coeflabels(rm_pct_80_hourlypaygross = "80th pct" ///
					rm_pct_70_hourlypaygross = "70th pct" ///
					rm_pct_60_hourlypaygross = "60th pct" ///
			rm_pct_50_hourlypaygross = "50th pct" ///
			rm_pct_40_hourlypaygross = "40th pct" ///
			rm_pct_30_hourlypaygross = "30th pct" ///
			rm_pct_20_hourlypaygross = "20th pct") ///
		 graphregion(color(white)) scheme(s2mono) legend(off) ///
	 subtitle("Estimated £/h impact of £100 of austerity cuts per working age adult", size(medsmall) position(11)) ///	 
		 title("Percentiles of gross hourly pay", size(medium) position(11))
graph export ../figures/figure_A3_percentiles.pdf, as(pdf) replace
