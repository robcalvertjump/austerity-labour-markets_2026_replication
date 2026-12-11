/////////////////////////////////////////////////////////////////////////
//
// MASTER DO-FILE FOR CALVERT JUMP, MICHELL, RABENSTEINER AND NORVAISA,
// "ESTIMATING THE EFFECTS OF AUSTERITY ON THE LABOUR MARKET: EVIDENCE
// FROM GREAT BRITAIN"
//
// Runs all Stata stages in order. Set the ROOT folder below (the folder
// that contains codes_estimation/, data_raw/, data_processed/, figures/ and
// tables/) and run this file.
// Nothing else needs editing: the cd lines in the individual do-files are
// skipped when they are run from here.
//
// Requires Stata 17 or later (table/collect in 3_main_results_and_appendix.do)
// and the SSC packages coefplot and midiagplots, installed below if missing.
//
// Before running: the data-processing scripts in codes_data_processing/ (R)
// must already have produced data_processed/*.csv. Figure 1 is made
// separately by codes_estimation/plot_figure_1.ipynb (see the end of this file).
//
// Outputs: figures in figures/, tables (table_a1.tex, table_d1.tex) in tables/,
// intermediate datasets in codes_estimation.
//
/////////////////////////////////////////////////////////////////////////

version 17
clear all
set more off

///////////////////////////////////////////////////////
// SET ROOT FOLDER HERE

global ROOT " "

///////////////////////////////////////////////////////
// CHECK FOLDERS AND SET WORKING DIRECTORY

foreach d in codes_estimation data_raw data_processed figures tables {
    mata: st_local("ok", strofreal(direxists("${ROOT}/`d'")))
    if !`ok' {
        di as error "Folder ${ROOT}/`d' not found: set global ROOT at the top of 0_master.do"
        exit 601
    }
}
cd "${ROOT}/codes_estimation"

// tells the individual do-files to skip their own cd line
global MASTER_RUN 1

///////////////////////////////////////////////////////
// INSTALL SSC PACKAGES IF MISSING

foreach p in coefplot {
    capture which `p'
    if _rc ssc install `p'
}

///////////////////////////////////////////////////////
// RUN STAGES

do 1_make_dataset.do                 // builds austerity_dataset.dta
do 2_aggregate_ts.do                 // Figure 2
do 3_main_results_and_appendix.do    // Table A.1, Figures 3, 4, B.0, C.1-C.3 (files figure_A*)
do 4_causality.do                    // Figure 5 (linearity)
do 5_robustness_checks.do            // Figures B.1-B.3
do 6_robustness_brexit.do            // Table D.1, Figures D.1-D.2

di "Run finished: `c(current_date)' `c(current_time)'"

///////////////////////////////////////////////////////
// FIGURE 1 (R)
//
// The four map panels are drawn by plot_figure_1.ipynb (R), run from
// codes_estimation/, which writes figures/map/*.svg. The panels were combined into
// figures/map/map.pdf with minor manual adjustments in Inkscape.


//// Delete temporary files in codes_estimation folder.
local dtafiles : dir . files "*.dta"
foreach f of local dtafiles {
    erase "`f'"
}

macro drop MASTER_RUN
