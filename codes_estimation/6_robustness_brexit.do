    /////////////////////////////////////////////////////////////////////////
    //
    // THIS DO-FILE PRODUCES THE EU REFERENDUM ROBUSTNESS CHECKS (APPENDIX D)
    // IN CALVERT JUMP ET AL. (2025)
    //
    //   Figure set 1 (industry composition, BRES, measured in 2009):
    //     - manufacturing employment share
    //     - retail employment share
    //     - tradable goods employment share (SIC 2007 sections A, B, C)
    //
    //   Figure set 2 (referendum exposure):
    //     - Leave vote share, 2016
    //     - Brexit output gap: mean % gap in real GVA against a synthetic
    //       control, post-2016 (Alabrese, Edenhofer, Fetzer and Wang, 2026;
    //       https://brexitcost.org/). NB this is a post-treatment object.
    //
    // Each specification uses all observations available for its control.
    // Only the Brexit output gap is missing for some districts (the 2023
    // reorganisations in Cumbria, North Yorkshire and Somerset).
    //
    // DATA.
    //   data_processed/bres_sector_shares.csv  (BRES NM_172_1, NOMIS)
    //   data_processed/brexitcost_lad.csv      (brexitcost.org)
    //
    // The earlier, more exploratory versions of this analysis are in
    // archive/6_brexit.do to archive/9_bres.do.
    //
    /////////////////////////////////////////////////////////////////////////

    clear all
    set more off

    ///////////////////////////////////////////////////////
    // PREAMBLE (CHANGE CD HERE)

    /* cd /home/robert/Documents/git/jump-rabensteiner/codes */
    if "${MASTER_RUN}" == "" cd "C:\Users\raben\OneDrive - University of Greenwich\Research\jump-rabensteiner\codes"  // skipped when run from 0_master.do

    ///////////////////////////////////////////////////////
    // 1. BUILD THE CONTROL DATASETS
    ///////////////////////////////////////////////////////

    /////////////////////
    // 1a. BRES INDUSTRY SHARES, 2009 (PRE-TREATMENT)

    import delimited ../data_processed/bres_sector_shares.csv, clear varnames(1)

    keep if year == 2009
    keep geogcode sh_manuf sh_retail sh_tradable
    rename sh_* sh_*09

    label var sh_manuf09    "Manufacturing employment share, 2009 (%)"
    label var sh_retail09   "Retail employment share, 2009 (%)"
    label var sh_tradable09 "Tradable goods employment share, 2009 (%)"

    sort geogcode
    save bres_shares_2009, replace

    /////////////////////
    // 1b. LEAVE SHARES AND BREXIT OUTPUT GAPS

    import delimited ../data_processed/brexitcost_lad.csv, clear varnames(1)

    rename code lad20cd
    rename loss_pct_gva_post2016 bxgap_gva16

    label var pct_leave   "Leave vote share, 2016 (%)"
    label var bxgap_gva16 "Brexit output gap: mean % real GVA gap, post-2016"

    keep lad20cd pct_leave bxgap_gva16
    sort lad20cd
    save brexitcost_clean, replace

    ///////////////////////////////////////////////////////
    // 2. MERGE INTO THE PANEL
    ///////////////////////////////////////////////////////

    use austerity_dataset.dta, clear
    xtset id year

    // industry shares are on our (2016) geography
    merge m:1 geogcode using bres_shares_2009, keep(master match) nogen

    // the Brexit estimates are on 2020 geography: four Scottish codes were
    // renumbered, and a number of English districts were merged in 2019-21.
    // Merged districts inherit the value of their successor authority.
    gen lad20cd = geogcode

    replace lad20cd = "S12000047" if geogcode == "S12000015"   // Fife
    replace lad20cd = "S12000048" if geogcode == "S12000024"   // Perth and Kinross
    replace lad20cd = "S12000049" if geogcode == "S12000046"   // Glasgow City
    replace lad20cd = "S12000050" if geogcode == "S12000044"   // North Lanarkshire

    replace lad20cd = "E06000058" if inlist(geogcode, "E06000028", "E06000029", "E07000048")
    replace lad20cd = "E06000059" if inlist(geogcode, "E07000049", "E07000050", "E07000051", ///
                                                    "E07000052", "E07000053")
    replace lad20cd = "E06000060" if inlist(geogcode, "E07000004", "E07000005", "E07000006", ///
                                                    "E07000007")
    replace lad20cd = "E06000061" if inlist(geogcode, "E07000150", "E07000152", "E07000153", ///
                                                    "E07000156")
    replace lad20cd = "E06000062" if inlist(geogcode, "E07000151", "E07000154", "E07000155")
    replace lad20cd = "E07000244" if inlist(geogcode, "E07000205", "E07000206")
    replace lad20cd = "E07000245" if inlist(geogcode, "E07000201", "E07000204")
    replace lad20cd = "E07000246" if inlist(geogcode, "E07000190", "E07000191")

    merge m:1 lad20cd using brexitcost_clean, keep(master match) nogen

    di "=== districts with each control available ==="
    foreach v in sh_manuf09 sh_retail09 sh_tradable09 pct_leave bxgap_gva16 {
        qui count if year == 2019 & !missing(`v')
        di %-15s "`v'" r(N)
    }
    list geogcode if year == 2019 & missing(bxgap_gva16), noobs clean

    ///////////////////////////////////////////////////////
    // MAKE DESCRIPTIVE STATISTICS TABLE (TABLE D1)

    // all controls are time-invariant, so one observation per district. N is
    // the number of districts with the variable available, not the common
    // estimation sample.
    preserve
    keep if year == 2019

    file open td using ../tables/table_d1.tex, write replace
    file write td "\begin{tabular}{lrrrrr}" _n "\toprule" _n
    file write td "Variable & Mean & Std. Dev. & Min & Max & N \\" _n "\midrule" _n
    foreach v in sh_manuf09 sh_retail09 sh_tradable09 pct_leave bxgap_gva16 {
        if "`v'" == "sh_manuf09"    local lab "Manufacturing employment share, 2009 (\%)"
        if "`v'" == "sh_retail09"   local lab "Retail employment share, 2009 (\%)"
        if "`v'" == "sh_tradable09" local lab "Tradable goods employment share, 2009 (\%)"
        if "`v'" == "pct_leave"     local lab "Leave vote share, 2016 (\%)"
        if "`v'" == "bxgap_gva16"   local lab "Brexit output gap, post-2016 (\% of real GVA)"
        qui summarize `v'
        file write td "`lab' & " %5.2f (r(mean)) " & " %5.2f (r(sd)) " & " ///
            %5.2f (r(min)) " & " %5.2f (r(max)) " & " %3.0f (r(N)) " \\" _n
    }
    file write td "\bottomrule" _n "\end{tabular}" _n
    file close td

    type ../tables/table_d1.tex
    restore

    // standardise, so that each control is in s.d. units
    foreach v in sh_manuf09 sh_retail09 sh_tradable09 pct_leave bxgap_gva16 {
        egen z_`v' = std(`v')
    }

    ///////////////////////////////////////////////////////
    // 3. GENERATE LEADS AND LAGS (AS IN 3_main_results_and_appendix.do)
    ///////////////////////////////////////////////////////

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

    replace lead1 = 0

    ///////////////////////////////////////////////////////
    // 4. EVENT STUDIES WITH CONTROLS
    ///////////////////////////////////////////////////////

    // each control enters on its own, interacted with year. GVA is only
    // available to 2016, so its event window ends at lag6 (as in Figure 4).

    local ctrl_base
    local ctrl_manuf  c.z_sh_manuf09#i.year
    local ctrl_retail c.z_sh_retail09#i.year
    local ctrl_trad   c.z_sh_tradable09#i.year
    local ctrl_leave  c.z_pct_leave#i.year
    local ctrl_gap    c.z_bxgap_gva16#i.year

    local lags_emprate  lag*
    local lags_grosspay lag*
    local lags_loggva   lag1 lag2 lag3 lag4 lag5 lag6

    di "=== final-year coefficient across specifications ==="
    foreach y in emprate grosspay loggva {
        local last = cond("`y'" == "loggva", "lag6", "lag9")
        foreach s in base manuf retail trad leave gap {
            qui xtreg `y' lead* t_0 `lags_`y'' i.year `ctrl_`s'', fe cluster(id)
            estimates store `y'_`s'
            qui test lead6 lead5 lead4 lead3 lead2
            di %-9s "`y'" %-7s "`s'" " b_`last' = " %8.4f _b[`last'] ///
            "  se = " %7.4f _se[`last'] "  pre-trend p = " %5.3f r(p) ///
            "  N = " e(N)
        }
    }

    ///////////////////////////////////////////////////////
    // 5. FIGURES
    ///////////////////////////////////////////////////////

    capture program drop brexit_plot
    program define brexit_plot
        syntax, y(string) s1(string) s2(string) l1(string) l2(string) ///
                title(string) subtitle(string) file(string)           ///
                [s3(string) l3(string) lastyear(integer 2019)]

        local third
        if "`s3'" != "" {
            local third (`y'_`s3', label("`l3'") msymbol(Dh) mcolor(black) ///
                            ciopts(recast(rcap) lcolor(black)))
        }

        local xlab
        forvalues t = 2004/`lastyear' {
            local xlab `xlab' `=`t'-2003' "`t'"
        }

        // top of the highest confidence interval, to place the referendum
        // label at the top of the plot area
        local ytop = 0
        foreach m in base `s1' `s2' `s3' {
            qui estimates restore `y'_`m'
            foreach c in lead6 lead5 lead4 lead3 lead2 t_0 lag1 lag2 lag3 ///
                         lag4 lag5 lag6 lag7 lag8 lag9 {
                capture local u = _b[`c'] + invttail(e(df_r), .025) * _se[`c']
                if !_rc & `u' < . local ytop = max(`ytop', `u')
            }
        }

        coefplot (`y'_base, label("Baseline") mcolor(black)                        ///
                    ciopts(recast(rcap) lcolor(black)))                          ///
                (`y'_`s1', label("`l1'") msymbol(S) mcolor(gs6)                   ///
                    ciopts(recast(rcap) lcolor(gs6)))                            ///
                (`y'_`s2', label("`l2'") msymbol(T) mcolor(gs10)                  ///
                    ciopts(recast(rcap) lcolor(gs10)))                           ///
                `third',                                                          ///
        omitted vertical keep(lead* t_0 lag*) msize(small)                         ///
        scheme(sj) graphregion(color(white))                                       ///
        yline(0, lcolor(black)) xline(6.5, lcolor(gs5) lpattern(dash))             ///
        xline(13, lcolor(black) lpattern(shortdash))                               ///
        text(`ytop' 13 "Brexit referendum, June 2016", placement(w) size(vsmall)    ///
             box fcolor(white) lcolor(black) lwidth(vthin) margin(small))          ///
        xlabel(`xlab', labsize(small) grid)                                        ///
        ylab(, labsize(small) grid) ytitle("") xtitle("", height(5))               ///
        legend(size(small) rows(2) region(lstyle(none)))                           ///
        subtitle("`subtitle'", position(11) size(medsmall))                        ///
        title("`title'", position(11) size(medium))
        graph export ../figures/`file'.pdf, as(pdf) replace
        graph export ../figures/`file'.png, as(png) width(1200) replace
    end

    local sub_emp "Estimated %-point impact of £100 of austerity cuts per working age adult"
    local sub_pay "Estimated £/h impact of £100 of austerity cuts per working age adult"
    local sub_gva "Estimated log impact of £100 of austerity cuts per working age adult"

    local shares s1(manuf) s2(retail) s3(trad)                                     ///
        l1("+ Manufacturing share x year") l2("+ Retail share x year")             ///
        l3("+ Tradable goods share x year")
    local brexit s1(leave) s2(gap)                                                 ///
        l1("+ Leave share x year") l2("+ Brexit output gap x year")

    /////////////////////
    // EMPLOYMENT RATE

    brexit_plot, y(emprate) `shares' subtitle("`sub_emp'")                         ///
        title("Panel A: Employment rate, 2009 industry share controls")                    ///
        file(figure_d1_emp_shares)

    brexit_plot, y(emprate) `brexit' subtitle("`sub_emp'")                         ///
        title("Panel B: Employment rate, referendum exposure as control")                     ///
        file(figure_d1_emp_brexit)

    /////////////////////
    // MEDIAN GROSS HOURLY PAY

    brexit_plot, y(grosspay) `shares' subtitle("`sub_pay'")                        ///
        title("Panel C: Median gross hourly pay, 2009 industry share controls")            ///
        file(figure_d1_pay_shares)

    brexit_plot, y(grosspay) `brexit' subtitle("`sub_pay'")                        ///
        title("Panel D: Median gross hourly pay, referendum exposure")             ///
        file(figure_d1_pay_brexit)

    /////////////////////
    // LOG GROSS VALUE ADDED (TO 2016)

    brexit_plot, y(loggva) `shares' subtitle("`sub_gva'") lastyear(2016)          ///
        title("Panel E: Log gross value added, 2009 industry shares")              ///
        file(figure_d1_gva_shares)

    brexit_plot, y(loggva) `brexit' subtitle("`sub_gva'") lastyear(2016)          ///
        title("Panel F: Log gross value added, referendum exposure")               ///
        file(figure_d1_gva_brexit)

    di "=== DONE ==="
