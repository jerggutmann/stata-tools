*! lpdid_compare 0.1.1  05dec2026  Jerg Gutmann
*! Runs two lpdid models and plots both event studies in the layout of lpdid_plot
program define lpdid_compare, rclass
	version 16

	* ---- split the call into model 1, model 2 and the plot options ----
	local synerr "syntax: lpdid_compare (Y [if] [in] [weight], options) (Y [if] [in] [weight], options) [, plot_options]"
	local hasmodels = substr(strtrim(`"`0'"'), 1, 1) == "("
	local rest `"`0'"'
	if `hasmodels' {
		gettoken m1 rest : rest, match(par1)
		gettoken m2 rest : rest, match(par2)
		if "`par2'" != "(" | `"`m1'"' == "" | `"`m2'"' == "" {
			di as error "`synerr'"
			exit 198
		}
		* option of the two models that lpdid_compare needs to know
		forvalues k = 1/2 {
			gettoken spec mopts : m`k', parse(",") bind
			local hasopt`k' = `"`mopts'"' != ""
			local 0 `"`mopts'"'
			syntax [, NOGRaph *]
			local goff`k' "`nograph'"
		}
	}

	local 0 `"`rest'"'
	syntax [, REDRAW FAST SHOWPRE(integer -1) SHOWPOST(integer -1) ///
		AVG AVGPre AVGValues PVAlues PNOte ///
		NOCI CIBars NORMalci LEvel(string) CIOpacity(integer 20) ///
		SHADE SHADEColor(string) VLINE ///
		SCale(numlist max=2) PCTof(numlist max=2 >0) ///
		color1(string) color2(string) msymbol1(string) msymbol2(string) msize1(string) msize2(string) ///
		LPAttern(string) LWidth(string) AVGLPattern(string) PRELPattern(string) ///
		lpattern1(string) lpattern2(string) avglpattern1(string) avglpattern2(string) ///
		prelpattern1(string) prelpattern2(string) ///
		NOZero NOCAPtions PRECAPtion(string) POSTCAPtion(string) NOLEGend ///
		lbl1(string) lbl2(string) LBLAvg(string) LBLPre(string) ///
		YTItle(string) XTItle(string) ylab(string) tpos(real -99999) ///
		FMT(string) SAVEData(string) EXPort(string) STUB(name) NAME(string) * ]

	* ---- checks and defaults ----
	if "`redraw'" == "" & !`hasmodels' {
		di as error "`synerr'"
		di as error "or, to redraw stored results: lpdid_compare, redraw [plot_options]"
		exit 198
	}
	if "`redraw'" != "" & `hasmodels' {
		di as text "note: with redraw, the models in parentheses are ignored and the stored results are plotted"
	}
	if "`ylab'" != "" & `tpos' == -99999 {
		di as error "if you set ylab() you must also set tpos()"
		exit 198
	}
	if "`avgvalues'" != "" & "`avg'" == "" & "`avgpre'" == "" {
		di as error "avgvalues requires avg and/or avgpre"
		exit 198
	}
	if ("`shade'" != "" | "`vline'" != "") & "`ylab'" != "" {
		di as error "shade and vline cannot be combined with ylab()"
		exit 198
	}
	if "`scale'" != "" & "`pctof'" != "" {
		di as error "specify either scale() or pctof(), not both"
		exit 198
	}
	if `showpre' == 0 {
		di as error "showpre() must be at least 1"
		exit 198
	}

	* one value applies to both models, two values to model 1 and model 2
	local sc1 = 1
	local sc2 = 1
	foreach opt in scale pctof {
		if "``opt''" != "" {
			local v1 : word 1 of ``opt''
			local nv : word count ``opt''
			local v2 : word `nv' of ``opt''
			if "`opt'" == "scale" {
				local sc1 = `v1'
				local sc2 = `v2'
			}
			else {
				local sc1 = 100/`v1'
				local sc2 = 100/`v2'
			}
		}
	}

	if "`stub'" == "" local stub lp
	if "`color1'" == "" local color1 "0 114 178"
	if "`color2'" == "" local color2 "213 94 0"
	if "`msymbol1'" == "" local msymbol1 o
	if "`msymbol2'" == "" local msymbol2 d
	if "`msize1'" == "" local msize1 medlarge
	if "`msize2'" == "" local msize2 medlarge
	if "`avglpattern'" == "" local avglpattern dash
	if "`prelpattern'" == "" local prelpattern shortdash
	* model-specific line patterns override those for both models
	forvalues m = 1/2 {
		if "`lpattern`m''" == "" local lpattern`m' "`lpattern'"
		if "`avglpattern`m''" == "" local avglpattern`m' "`avglpattern'"
		if "`prelpattern`m''" == "" local prelpattern`m' "`prelpattern'"
	}
	if "`lblavg'" == "" local lblavg "average effect"
	if "`lblpre'" == "" local lblpre "average placebo"
	if "`shadecolor'" == "" local shadecolor "gs12"
	if "`precaption'" == "" local precaption "pre-treatment"
	if "`postcaption'" == "" local postcaption "post-treatment"
	if "`fmt'" == "" local fmt "%5.3f"

	* ---- fast: add nograph to every model that does not have it ----
	if "`fast'" != "" & "`redraw'" != "" {
		di as text "note: fast has no effect with redraw, because nothing is estimated"
	}
	if "`fast'" != "" & "`redraw'" == "" {
		forvalues k = 1/2 {
			if "`goff`k''" == "" {
				local sep = cond(`hasopt`k'', "", ",")
				local m`k' `"`m`k''`sep' nograph"'
				local goff`k' "nograph"
			}
		}
	}

	* ---- estimate both models; keep their graphs and results ----
	if "`redraw'" == "" {
		forvalues k = 1/2 {
			local hdr "lpdid_compare: model `k'"
			if `"`lbl`k''"' != "" local hdr `"`hdr' (`lbl`k'')"'
			di as text _n "{hline}" _n `"`hdr'"' _n "{hline}"
			lpdid `m`k''
			tempname chk
			cap matrix `chk' = e(results)
			if _rc {
				di as error "model `k': lpdid did not leave its results in e(results)"
				exit 301
			}
			if "`goff`k''" == "" {
				cap graph rename Graph `stub'_m`k', replace
			}
			* settings needed by redraw travel with the stored results
			_lpdid_compare_tag, goff(`goff`k'') lbl(`"`lbl`k''"')
			estimates store `stub'_m`k'
		}
		di as text "{hline}"
	}

	* confidence intervals: lpdid's own (default) unless normalci or level() is given
	local cireason
	if "`normalci'" != "" local cireason "normalci specified"
	else if "`level'" != "" local cireason "level() specified"
	if "`level'" == "" {
		local level = 95
	}
	else {
		cap numlist "`level'", min(1) max(2) range(>0 <100) sort
		if _rc {
			di as error "level() must contain one or two numbers between 0 and 100"
			exit 198
		}
		local level `r(numlist)'
	}
	local nlev : word count `level'
	local lev_in  : word 1 of `level'
	local lev_out : word `nlev' of `level'
	local z_out = invnormal(1 - (100 - `lev_out')/200)
	local z_in  = invnormal(1 - (100 - `lev_in')/200)

	* ---- read both models from the stored results ----
	tempname R1 R2 RR PP
	forvalues k = 1/2 {
		cap qui estimates restore `stub'_m`k'
		if _rc {
			di as error "stored results `stub'_m`k' not found; run lpdid_compare with both models first"
			exit 111
		}
		cap matrix `RR' = e(results)
		if _rc {
			di as error "stored results `stub'_m`k' are not from lpdid"
			exit 301
		}
		local goff`k' "`e(lc_goff)'"
		if `"`lbl`k''"' == "" local lbl`k' `"`e(lc_lbl)'"'
		if `"`lbl`k''"' == "" local lbl`k' "model `k'"

		* windows: U pre-treatment periods (baseline pre1 and U-1 placebos), T+1 effects tau0..tauT
		local U`k' = e(pre_window)
		local T`k' = e(post_window)
		if missing(`U`k'') | missing(`T`k'') {
			di as error "model `k': e(pre_window) or e(post_window) not found"
			exit 198
		}
		local P`k' = `U`k'' - 1
		local E`k' = `T`k'' + 1

		* lpdid's own intervals for this model, if available and not overruled
		local usel`k' = "`cireason'" == ""
		local ccl = colnumb(`RR', "ci_low")
		local cch = colnumb(`RR', "ci_high")
		local ccp = colnumb(`RR', "p")
		local cire`k' "`cireason'"
		if `usel`k'' & (`ccl' >= . | `cch' >= .) {
			local usel`k' 0
			local cire`k' "e(results) has no ci_low/ci_high"
		}

		* rows: event time, type (1 placebo, 0 baseline, 2 effect), estimate, se, lpdid's lower, upper bound, p
		matrix `R`k'' = J(`P`k'' + 1 + `E`k'', 7, .)
		local i 0
		forvalues n = `U`k''(-1)2 {
			local ++i
			matrix `R`k''[`i',1] = -`n'
			matrix `R`k''[`i',2] = 1
			local r = rownumb(`RR', "pre`n'")
			if `r' < . {
				matrix `R`k''[`i',3] = `RR'[`r',1]
				matrix `R`k''[`i',4] = `RR'[`r',2]
				if `usel`k'' {
					matrix `R`k''[`i',5] = `RR'[`r',`ccl']
					matrix `R`k''[`i',6] = `RR'[`r',`cch']
					if `ccp' < . matrix `R`k''[`i',7] = `RR'[`r',`ccp']
				}
			}
		}
		local ++i
		matrix `R`k''[`i',1] = -1
		matrix `R`k''[`i',2] = 0
		matrix `R`k''[`i',3] = 0
		matrix `R`k''[`i',4] = 0
		matrix `R`k''[`i',5] = 0
		matrix `R`k''[`i',6] = 0
		forvalues t = 0/`T`k'' {
			local ++i
			matrix `R`k''[`i',1] = `t' + 1
			matrix `R`k''[`i',2] = 2
			local r = rownumb(`RR', "tau`t'")
			if `r' < . {
				matrix `R`k''[`i',3] = `RR'[`r',1]
				matrix `R`k''[`i',4] = `RR'[`r',2]
				if `usel`k'' {
					matrix `R`k''[`i',5] = `RR'[`r',`ccl']
					matrix `R`k''[`i',6] = `RR'[`r',`cch']
					if `ccp' < . matrix `R`k''[`i',7] = `RR'[`r',`ccp']
				}
			}
		}

		* pooled estimates from lpdid (row 1: pre, row 2: post)
		local bavg`k'  = .
		local seavg`k' = .
		local pavg`k'  = .
		local bpre`k'  = .
		local sepre`k' = .
		local ppre`k'  = .
		cap matrix `PP' = e(pooled_results)
		local haspool = (_rc == 0)
		if `haspool' {
			if rowsof(`PP') < 2 | colsof(`PP') < 2 local haspool 0
		}
		if !`haspool' & ("`avg'" != "" | "`avgpre'" != "" | "`pvalues'" != "" | "`pnote'" != "") {
			di as error "model `k': e(pooled_results) not available; run lpdid with option pooled"
			exit 198
		}
		if `haspool' {
			local bavg`k'  = `PP'[2,1]*`sc`k''
			local seavg`k' = `PP'[2,2]*`sc`k''
			local bpre`k'  = `PP'[1,1]*`sc`k''
			local sepre`k' = `PP'[1,2]*`sc`k''
			if !missing(`bavg`k'') & !missing(`seavg`k'') {
				if `seavg`k'' > 0 local pavg`k' = 2*normal(-abs(`bavg`k''/`seavg`k''))
			}
			if !missing(`bpre`k'') & !missing(`sepre`k'') {
				if `sepre`k'' > 0 local ppre`k' = 2*normal(-abs(`bpre`k''/`sepre`k''))
			}
			if `usel`k'' {
				local cpp = colnumb(`PP', "p")
				if `cpp' < . {
					if !missing(`PP'[2,`cpp']) local pavg`k' = `PP'[2,`cpp']
					if !missing(`PP'[1,`cpp']) local ppre`k' = `PP'[1,`cpp']
				}
			}
		}

		* joint pre-trend test, only if lpdid was run with pretrend_test
		local pjp`k' = .
		if !missing(e(pretrend_p)) local pjp`k' = e(pretrend_p)
	}

	* common plot window: the longer of the two models unless set by the user
	local SP = max(`P1', `P2')
	local SE = max(`E1', `E2')
	if `showpre' > 0 {
		if `showpre' - 1 > `SP' {
			di as error "showpre() exceeds the pre-treatment window of both models"
			exit 198
		}
		local SP = `showpre' - 1
	}
	if `showpost' >= 0 {
		if `showpost' + 1 > `SE' {
			di as error "showpost() exceeds the post-treatment window of both models"
			exit 198
		}
		local SE = `showpost' + 1
	}
	if "`avgpre'" != "" & `SP' < 1 {
		di as error "avgpre requires showpre() of at least 2"
		exit 198
	}
	forvalues k = 1/2 {
		local np`k' = min(`P`k'', `SP')
		local ne`k' = min(`E`k'', `SE')
		if "`avg'" != "" & missing(`bavg`k'') {
			di as text "note: model `k' has no pooled post-treatment estimate; its average line is omitted"
		}
		if "`avgpre'" != "" & missing(`bpre`k'') {
			di as text "note: model `k' has no pooled pre-treatment estimate; its average line is omitted"
		}
		if `E`k'' < `SE' | `P`k'' < `SP' {
			di as text "note: model `k' has shorter windows than the plot; the missing periods are not drawn"
		}
		if (`np`k'' < `P`k'' | `ne`k'' < `E`k'') & ("`avg'" != "" | "`avgpre'" != "" | "`pvalues'" != "" | "`pnote'" != "") {
			di as text "note: the pooled estimates of model `k' use all periods of its windows, not only those shown"
		}
	}

	if "`noci'" == "" {
		local lvtxt = cond(`nlev' == 2, "`lev_in'/`lev_out'% levels", "`lev_out'% level")
		forvalues k = 1/2 {
			if !`usel`k'' {
				di as text "note: confidence intervals of model `k' are b +/- z*se at the `lvtxt' and not those of lpdid (`cire`k'')"
			}
		}
	}

	* ---- summary tables, one per model ----
	if "`pvalues'" != "" {
		forvalues k = 1/2 {
			local sb : display string(`bavg`k'', "`fmt'")
			local ss : display string(`seavg`k'', "`fmt'")
			local sp : display string(`pavg`k'', "`fmt'")
			local pb : display string(`bpre`k'', "`fmt'")
			local ps : display string(`sepre`k'', "`fmt'")
			local pp : display string(`ppre`k'', "`fmt'")
			di as text _n "lpdid_compare: summary of model `k' (`lbl`k'')"
			if `sc`k'' != 1 di as text "(estimates multiplied by " as result `sc`k'' as text ")"
			di as text "{hline 62}"
			di as text %-30s "" %10s "estimate" %10s "s.e." %10s "p-value"
			di as text "{hline 62}"
			di as text %-30s "Average effect" as result %10s "`sb'" %10s "`ss'" %10s "`sp'"
			if `P`k'' >= 1 {
				di as text %-30s "Average placebo" as result %10s "`pb'" %10s "`ps'" %10s "`pp'"
			}
			if !missing(`pjp`k'') {
				di as text %-30s "Joint test: all placebos = 0" as result %30s string(`pjp`k'', "`fmt'")
			}
			di as text "{hline 62}"
		}
	}

	* ---- data for the plot ----
	preserve
	qui {
		clear
		local n1 = rowsof(`R1')
		local n2 = rowsof(`R2')
		set obs `=`n1' + `n2''
		gen byte model = cond(_n <= `n1', 1, 2)
		gen eventtime = .
		gen b  = .
		gen se = .
		gen byte tcode = .
		gen double lpl = .
		gen double lph = .
		gen double lpp = .
		forvalues k = 1/2 {
			local off = cond(`k' == 1, 0, `n1')
			forvalues i = 1/`n`k'' {
				local r = `off' + `i'
				replace eventtime = `R`k''[`i',1] in `r'
				replace tcode     = `R`k''[`i',2] in `r'
				replace b         = `R`k''[`i',3]*`sc`k'' in `r'
				replace se        = `R`k''[`i',4]*`sc`k'' in `r'
				replace lpl       = `R`k''[`i',5]*`sc`k'' in `r'
				replace lph       = `R`k''[`i',6]*`sc`k'' in `r'
				replace lpp       = `R`k''[`i',7] in `r'
			}
		}
		drop if tcode == 1 & -eventtime - 1 > `SP'
		drop if tcode == 2 & eventtime > `SE'
		count if missing(b)
		local nmiss = r(N)
		gen str8 type = cond(tcode == 1, "placebo", cond(tcode == 2, "effect", "baseline"))
		gen str8 coefname = ""
		replace coefname = "pre" + string(-eventtime) if tcode <= 1
		replace coefname = "tau" + string(eventtime - 1) if tcode == 2
		gen x = cond(eventtime > 0, eventtime - 1, eventtime)
		* lpdid's own intervals where used, otherwise b +/- z*se
		gen byte usel = cond(model == 1, `usel1', `usel2')
		gen lb = cond(usel, lpl, b - `z_out'*se)
		gen ub = cond(usel, lph, b + `z_out'*se)
		if `nlev' == 2 {
			gen lb_in = b - `z_in'*se
			gen ub_in = b + `z_in'*se
		}
		gen p = cond(usel & !missing(lpp), lpp, 2*normal(-abs(b/se))) if se > 0 & !missing(se)
		drop tcode lpl lph lpp usel
		order model x eventtime type coefname b se
		sort model x
	}
	if `nmiss' > 0 di as text "note: `nmiss' plotted event time(s) have no estimate; shown as gaps"
	if "`savedata'" != "" {
		qui save "`savedata'", replace
		di as text "plotted data saved to `savedata'"
	}

	* with bars, the two models are shifted slightly so that they do not overlap
	qui gen xp = x
	if "`cibars'" != "" {
		qui replace xp = x - 0.12 if model == 1
		qui replace xp = x + 0.12 if model == 2
	}

	* ---- axis geometry (as in lpdid_plot): baseline at -1, pre n at -n, tau k at k, labeled k+1 ----
	local x0   = 0
	local x1   = `SE' - 1
	local xmin = -(`SP' + 1)
	local tx1  = -(`SP' + 2)/2
	local tx2  = (`SE' - 1)/2

	local xlab
	forvalues k = `=`SP'+1'(-1)1 {
		local xlab `xlab' `=-`k'' "-`k'"
	}
	forvalues k = 1/`SE' {
		local xlab `xlab' `=`k'-1' "`k'"
	}

	* y-range covers the intervals and average lines of both models and zero
	local lov lb
	local hiv ub
	if "`noci'" != "" {
		local lov b
		local hiv b
	}
	qui summ `lov', meanonly
	local lo = r(min)
	qui summ `hiv', meanonly
	local hi = r(max)
	local yv
	forvalues k = 1/2 {
		if "`avg'" != "" local yv `yv' `bavg`k''
		if "`avgpre'" != "" & `np`k'' >= 1 local yv `yv' `bpre`k''
	}
	foreach v of local yv {
		if !missing(`v') {
			local lo = min(`lo', `v')
			local hi = max(`hi', `v')
		}
	}
	local lo = min(`lo', 0)
	local hi = max(`hi', 0)
	local rng  = `hi' - `lo'
	if `rng' <= 0 local rng = 1
	local base = 10^(floor(log10(`rng'/6)))
	local step = `base'
	foreach m in 1 2 2.5 5 10 {
		local cand = `base'*`m'
		if `rng'/`cand' <= 8 {
			local step = `cand'
			continue, break
		}
	}
	local lo2 = floor(`lo'/`step')*`step'
	local hi2 = ceil(`hi'/`step')*`step'
	if "`ylab'" == "" {
		local ylab `lo2'(`step')`hi2'
		local tpos = `hi2' + `step'/4
	}

	* ---- plot layers; k counts them so that legend indices stay correct ----
	local plots
	local k 0
	if "`shade'" != "" {
		qui {
			local n0 = _N
			set obs `=`n0' + 2'
			gen shx  = .
			gen shlo = .
			gen shhi = .
			replace shx  = -0.5          in `=`n0'+1'
			replace shx  = `x1' + 0.5    in `=`n0'+2'
			replace shlo = `lo2'         in `=`n0'+1'/`=`n0'+2'
			replace shhi = `hi2'         in `=`n0'+1'/`=`n0'+2'
		}
		local plots `plots' (rarea shhi shlo shx, color("`shadecolor'%45") lcolor("`shadecolor'%0"))
		local ++k
	}
	if "`vline'" != "" {
		local plots `plots' (pci `lo2' -0.5 `hi2' -0.5, lcolor(gs8) lpattern(dash))
		local ++k
	}
	if "`noci'" == "" {
		forvalues m = 1/2 {
			if "`cibars'" != "" {
				local plots `plots' (rcap ub lb xp if model == `m', lcolor("`color`m''"))
				local ++k
				if `nlev' == 2 {
					local plots `plots' (rcap ub_in lb_in xp if model == `m', lcolor("`color`m''") lwidth(thick))
					local ++k
				}
			}
			else {
				local plots `plots' (rarea ub lb xp if model == `m', color("`color`m''%`ciopacity'") lcolor("`color`m''%0"))
				local ++k
				if `nlev' == 2 {
					local op = min(2*`ciopacity', 100)
					local plots `plots' (rarea ub_in lb_in xp if model == `m', color("`color`m''%`op'") lcolor("`color`m''%0"))
					local ++k
				}
			}
		}
	}
	local order
	forvalues m = 1/2 {
		local lopts
		if "`lpattern`m''" != "" local lopts `lopts' lpattern(`lpattern`m'')
		if "`lwidth'" != "" local lopts `lopts' lwidth(`lwidth')
		local plots `plots' (connected b xp if model == `m', msymbol(`msymbol`m'') msize(`msize`m'') mcolor("`color`m''") lcolor("`color`m''") `lopts')
		local ++k
		local order `order' `k' `"`lbl`m''"'
	}
	if "`nozero'" == "" {
		local plots `plots' (pci 0 `xmin' 0 `x1', lcolor(gs8) lpattern(solid))
		local ++k
	}

	* average values: when both lines are close, the labels are moved apart
	local texts
	local xsc
	local pl1 e
	local pl2 e
	local pp1 w
	local pp2 w
	local gap = (`hi2' - `lo2')/15
	if !missing(`bavg1') & !missing(`bavg2') & abs(`bavg1' - `bavg2') < `gap' {
		local pl1 = cond(`bavg1' >= `bavg2', "ne", "se")
		local pl2 = cond(`bavg1' >= `bavg2', "se", "ne")
	}
	if !missing(`bpre1') & !missing(`bpre2') & abs(`bpre1' - `bpre2') < `gap' {
		local pp1 = cond(`bpre1' >= `bpre2', "nw", "sw")
		local pp2 = cond(`bpre1' >= `bpre2', "sw", "nw")
	}
	if "`avg'" != "" {
		forvalues m = 1/2 {
			if !missing(`bavg`m'') {
				local xe = `ne`m'' - 1
				local plots `plots' (pci `bavg`m'' `x0' `bavg`m'' `xe', lcolor("`color`m''") lpattern(`avglpattern`m'') lwidth(medthick))
				local ++k
				local order `order' `k' `"`lblavg'"'
				local plots `plots' (scatteri `bavg`m'' `x0', msymbol(circle_hollow) msize(`msize`m'') mcolor("`color`m''"))
				local plots `plots' (scatteri `bavg`m'' `xe', msymbol(circle_hollow) msize(`msize`m'') mcolor("`color`m''"))
				local k = `k' + 2
				if "`avgvalues'" != "" {
					local s : display string(`bavg`m'', "`fmt'")
					local texts `texts' text(`bavg`m'' `=`xe'+0.2' "`s'", place(`pl`m'') size(small) color("`color`m''"))
					local xsc xscale(range(`=`xmin'-0.5' `=`x1'+1.5'))
				}
			}
			else local order `order' - " "
		}
	}
	if "`avgpre'" != "" {
		forvalues m = 1/2 {
			if !missing(`bpre`m'') & `np`m'' >= 1 {
				local xs = -(`np`m'' + 1)
				local plots `plots' (pci `bpre`m'' `xs' `bpre`m'' -2, lcolor("`color`m''") lpattern(`prelpattern`m'') lwidth(medthick))
				local ++k
				local order `order' `k' `"`lblpre'"'
				local plots `plots' (scatteri `bpre`m'' `xs', msymbol(circle_hollow) msize(`msize`m'') mcolor("`color`m''"))
				local plots `plots' (scatteri `bpre`m'' -2, msymbol(circle_hollow) msize(`msize`m'') mcolor("`color`m''"))
				local k = `k' + 2
				if "`avgvalues'" != "" {
					local s : display string(`bpre`m'', "`fmt'")
					local texts `texts' text(`bpre`m'' `=`xs'-0.2' "`s'", place(`pp`m'') size(small) color("`color`m''"))
					local xsc xscale(range(`=`xmin'-1.5' `=`x1'+1.5'))
				}
			}
			else local order `order' - " "
		}
	}

	* the legend is needed to tell the models apart; one column per model
	local legend legend(order(`order') cols(2) position(6))
	if "`nolegend'" != "" local legend legend(off)
	local captions
	if "`nocaptions'" == "" {
		local captions text(`tpos' `tx1' "`precaption'", size(small)) text(`tpos' `tx2' "`postcaption'", size(small))
	}
	local ytitlecmd
	if "`ytitle'" != "" local ytitlecmd title("`ytitle'", position(9) size(medium))

	* a title or subtitle sits right above the plot region and would overlap the captions: make room for them inside it
	local ysc
	if "`nocaptions'" == "" {
		local topt = lower(`"`options'"')
		while ustrregexm(`"`topt'"', "\([^()]+\)") {
			local topt = ustrregexrf(`"`topt'"', "\([^()]+\)", "()")
		}
		if ustrregexm(`"`topt'"', "(^|[ ,)])(ti|tit|titl|title|su|sub|subt|subti|subtit|subtitl|subtitle|t1title|t2title)\(") {
			local ysc yscale(range(`=`tpos' + 0.06*max(`tpos' - `lo2', `step')'))
		}
	}

	* optional note under the plot with p-values, one line per model
	local notecmd
	if "`pnote'" != "" {
		local nlines
		forvalues m = 1/2 {
			local nt
			if !missing(`pavg`m'') {
				local s1 : display string(`bavg`m'', "`fmt'")
				local s2 : display string(`pavg`m'', "`fmt'")
				local nt "average effect: `s1' (p = `s2')"
			}
			if !missing(`pjp`m'') {
				local s3 : display string(`pjp`m'', "`fmt'")
				if "`nt'" != "" local nt "`nt'; "
				local nt "`nt'joint placebo test: p = `s3'"
			}
			if "`nt'" != "" local nlines `"`nlines' "`lbl`m'': `nt'""'
		}
		if `"`nlines'"' != "" local notecmd note(`nlines', size(small))
	}

	local namecmd name(`stub'_compare, replace)
	if `"`name'"' != "" local namecmd name(`name')

	twoway `plots', xtitle("`xtitle'") ytitle("") xlabel(`xlab') `captions' `texts' `xsc' `ysc' ///
		ylabel(`ylab', grid glcolor(gs14) glwidth(vthin)) ///
		`legend' `ytitlecmd' `notecmd' `namecmd' `options'

	if "`export'" != "" graph export "`export'", replace
	restore

	* results of model 1 are active again; both models stay stored
	qui estimates restore `stub'_m1
	di as text "results stored as " as result "`stub'_m1" as text " and " as result "`stub'_m2" ///
		as text "; active: " as result "`stub'_m1"

	return local est1 "`stub'_m1"
	return local est2 "`stub'_m2"
	if "`goff1'" == "" return local graph1 "`stub'_m1"
	if "`goff2'" == "" return local graph2 "`stub'_m2"
	return local level "`level'"
end

* helper: adds the settings of lpdid_compare to the results of lpdid
program define _lpdid_compare_tag, eclass
	version 16
	syntax , [goff(string) lbl(string asis)]
	ereturn local lc_goff "`goff'"
	ereturn local lc_lbl `lbl'
end
