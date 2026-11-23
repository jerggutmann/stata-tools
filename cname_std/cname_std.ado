*! cname_std 0.3.1  23nov2026  Jerg Gutmann
*! Standardizes spellings of country names using the dictionary cname_std_dict.csv
program define cname_std, rclass
    version 16.0
    syntax [, VARname(name) REPLACE QUIet EXTRA(string) ALT(string) NOPROPER MARKer FROMcode(name) TOcode(name) *]

    * new / new(name) is parsed by hand because Stata cannot tell "new" from "new()"
    local donew 0
    local newname ""
    local opt = strtrim(`"`options'"')
    if `"`opt'"' != "" {
        if regexm(`"`opt'"', "^[nN][eE][wW]$") {
            local donew 1
        }
        else if regexm(`"`opt'"', "^[nN][eE][wW][ ]*\(([^)]*)\)$") {
            local donew 1
            local newname = strtrim(regexs(1))
        }
        else {
            display as error `"option `opt' not allowed"'
            exit 198
        }
    }

    * country codes: fromcode() reads codes, tocode() writes codes
    local fromcode = lower("`fromcode'")
    local tocode = lower("`tocode'")
    if "`fromcode'" != "" & "`tocode'" != "" {
        display as error "fromcode() and tocode() cannot be combined"
        exit 198
    }
    local ctype "`fromcode'`tocode'"
    local copt = cond("`fromcode'" != "", "fromcode()", "tocode()")
    if "`ctype'" != "" {
        if !inlist("`ctype'", "iso3", "isonum", "cow", "cownum") {
            display as error "`copt': `ctype' is not a code type; use iso3, isonum, cow or cownum"
            exit 198
        }
        if "`newname'" == "" {
            display as error "`copt' requires new(newvar)"
            exit 198
        }
    }
    if "`fromcode'" != "" {
        if "`varname'" == "" {
            display as error "fromcode() requires varname()"
            exit 198
        }
        if `"`extra'"' != "" | "`noproper'" != "" {
            display as error "extra() and noproper cannot be combined with fromcode()"
            exit 198
        }
    }
    local numcode = inlist("`ctype'", "isonum", "cownum")

    * source variable
    local src = cond("`varname'" == "", "cname", "`varname'")
    capture unab _full : `src'
    if _rc | "`_full'" != "`src'" {
        display as error "variable `src' not found"
        exit 111
    }
    if "`fromcode'" != "" & `numcode' {
        capture confirm numeric variable `src'
        if _rc {
            display as error "variable `src' must be numeric for fromcode(`fromcode')"
            exit 109
        }
    }
    else {
        capture confirm string variable `src'
        if _rc {
            display as error "variable `src' must be a string variable"
            exit 109
        }
    }

    * target variable
    local inplace 0
    if "`newname'" != "" {
        local tgt "`newname'"
    }
    else if `donew' {
        local tgt "cname_new"
    }
    else if "`src'" != "cname" {
        local tgt "cname"
    }
    else {
        local tgt "`src'"
    }
    capture confirm name `tgt'
    if _rc {
        display as error "`tgt' is not a valid variable name"
        exit 198
    }
    if "`tgt'" == "`src'" & "`ctype'" != "" {
        display as error "`copt': new() must differ from the source variable"
        exit 198
    }
    if "`tgt'" == "`src'" {
        local inplace 1
        if `donew' & "`replace'" == "" {
            display as error "new variable would overwrite `src'; use option replace"
            exit 110
        }
    }
    else {
        capture unab _t : `tgt'
        if !_rc & "`_t'" == "`tgt'" & "`replace'" == "" {
            display as error "variable `tgt' already defined; use option replace"
            exit 110
        }
    }

    * marker variable: <target>_marker
    local mname ""
    if "`marker'" != "" {
        local mname "`tgt'_marker"
        capture confirm name `mname'
        if _rc {
            display as error "`mname' is not a valid variable name"
            exit 198
        }
        capture unab _m : `mname'
        if !_rc & "`_m'" == "`mname'" & "`replace'" == "" {
            display as error "variable `mname' already defined; use option replace"
            exit 110
        }
    }

    * codes -> names does not use the spelling dictionary
    if "`fromcode'" != "" {
        local fopts ""
        if "`alt'" != "" local fopts "alt(`alt')"
        if "`mname'" != "" local fopts "`fopts' mname(`mname')"
        _cname_std_fromcode, src(`src') tgt(`tgt') type(`fromcode') ///
            `fopts' `replace' `quiet'
        return add
        exit
    }

    * dictionary files: package dictionary, patterns, optional personal file, optional extra()
    capture findfile cname_std_dict.csv
    if _rc {
        display as error "dictionary file cname_std_dict.csv not found in the ado path"
        exit 601
    }
    local dictfile `"`r(fn)'"'
    capture findfile cname_std_patterns.csv
    local patfile = cond(_rc, "", `"`r(fn)'"')
    capture findfile cname_std_extra.csv
    local personal = cond(_rc, "", `"`r(fn)'"')
    if `"`extra'"' != "" confirm file `"`extra'"'

    tempname fr fp
    tempvar cl key lnk hit std mt out chg mrg
    local rc 0
    local baddict 0
    capture noisily {
        quietly frame create `fr'
        frame `fr' {
            tempfile t2 t3
            local have2 0
            local have3 0
            if `"`personal'"' != "" {
                _cname_std_load `"`personal'"' 2
                quietly save `"`t2'"'
                local have2 1
            }
            if `"`extra'"' != "" {
                _cname_std_load `"`extra'"' 3
                quietly save `"`t3'"'
                local have3 1
            }
            _cname_std_load `"`dictfile'"' 1
            if `have2' quietly append using `"`t2'"'
            if `have3' quietly append using `"`t3'"'

            * alternative conventions: rows of a group use their alternative standard name
            foreach g of local alt {
                quietly count if group == "`g'" & alt != ""
                if r(N) == 0 {
                    display as error `"alt(): unknown group `g'"'
                    quietly levelsof group if group != "" & alt != "", local(groups) clean
                    display as error "available groups: `groups'"
                    exit 198
                }
                quietly replace standard = alt if group == "`g'" & alt != ""
            }

            * spellings of historical states that are standardized to the name of another state
            quietly {
                generate byte _g = group != "" & alt != ""
                bysort standard (_g): generate byte merged = _g & !_g[1]
            }

            * every standard name also matches itself (lowest priority, [keep] excluded)
            quietly {
                generate long _id = _n
                expand 2 if !inlist(standard, "", "[keep]")
                bysort _id: replace variant = standard if _n == 2 & _N == 2
                bysort _id: replace prio = 0 if _n == 2 & _N == 2
                bysort _id: replace merged = 0 if _n == 2 & _N == 2
            }
            _cname_std_key ckey variant
            quietly {
                drop if ckey == ""
                bysort ckey prio (standard): generate byte bad = standard[1] != standard[_N]
                count if bad
            }
            if r(N) {
                display as error "dictionary contains one spelling with different standard names:"
                list variant standard prio if bad, noobs sepby(ckey)
                local baddict 1
            }
            * later files take precedence
            quietly {
                bysort ckey (prio): keep if _n == _N
                keep ckey standard merged
                rename standard cstd
            }
        }

        quietly frame create `fp'
        local np 0
        if `"`patfile'"' != "" {
            frame `fp' {
                quietly import delimited using `"`patfile'"', delimiter(";") varnames(1) stringcols(_all) bindquote(nobind) encoding("utf-8") clear
                local np = _N
                forvalues i = 1/`np' {
                    local pat`i' = pattern[`i']
                    local pstd`i' = standard[`i']
                }
            }
        }

        _cname_std_clean `cl' `src' `noproper'
        _cname_std_key `key' `cl'
        quietly frlink m:1 `key', frame(`fr' ckey) generate(`lnk')
        quietly frget `std' = cstd, from(`lnk')
        quietly frget `mrg' = merged, from(`lnk')
        quietly generate byte `hit' = !missing(`lnk') & `key' != ""
        quietly drop `lnk'

        * wildcard-like rules (regular expressions on the key) for spellings not in the dictionary
        forvalues i = 1/`np' {
            quietly generate byte `mt' = !`hit' & `key' != "" & ustrregexm(`key', `"`pat`i''"')
            quietly replace `std' = `"`pstd`i''"' if `mt'
            quietly replace `hit' = 1 if `mt'
            quietly drop `mt'
        }
    }
    local rc = _rc
    capture frame drop `fr'
    capture frame drop `fp'
    if `rc' == 0 & `baddict' local rc 498
    if `rc' exit `rc'

    * [keep] = ambiguous spelling, deliberately not standardized
    tempvar amb
    quietly generate byte `amb' = `hit' & `std' == "[keep]"
    quietly replace `hit' = 0 if `amb'

    quietly generate str244 `out' = `cl'
    quietly replace `out' = `std' if `hit'
    quietly count if `key' != ""
    local nnonblank = r(N)
    quietly count if `hit'
    local nhit = r(N)
    quietly count if `amb'
    local namb = r(N)
    quietly generate byte `chg' = `out' != `src' & `key' != ""
    quietly count if `chg'
    local nchg = r(N)
    quietly count if `hit' & `std' == "Great Britain"
    local ngb = r(N)

    if "`tocode'" != "" {
        * names -> codes: look up the standardized names in the code table
        tempname fc
        tempvar lnk2 code nocode also
        local nlab 0
        capture noisily {
            quietly frame create `fc'
            frame `fc' {
                _cname_std_codeload `tocode' to `"`alt'"'
            }
            quietly frlink m:1 `out', frame(`fc' ckey) generate(`lnk2')
            quietly frget `code' = code, from(`lnk2')
            quietly frget `also' = also, from(`lnk2')
            if `numcode' {
                * value label: the name each code stands for
                frame `fc' {
                    _cname_std_codeload `tocode' from `"`alt'"'
                    local nlab = _N
                    forvalues i = 1/`nlab' {
                        local lc`i' = ckey[`i']
                        local ln`i' = cname[`i']
                    }
                }
            }
        }
        local rc = _rc
        capture frame drop `fc'
        if `rc' exit `rc'

        * an empty standard name (e.g. "No Answer") gives a missing code, not "no code"
        quietly generate byte `nocode' = `hit' & missing(`lnk2') & `out' != ""
        quietly count if `nocode'
        local nnoc = r(N)
        local ncoded = `nhit' - `nnoc'
        local nocodelist ""
        capture quietly levelsof `out' if `nocode', local(nocodelist)

        * notes: historical states, and names with several codes
        tempvar cstr pair pold
        if `numcode' quietly generate str244 `cstr' = strofreal(`code') if `hit' & !`nocode'
        else quietly generate str244 `cstr' = `code' if `hit' & !`nocode'
        quietly generate str244 `pair' = `cl' + " -> " + `cstr' + " (" + `out' + ")" if `cstr' != "" & `mrg' == 1
        quietly generate str244 `pold' = `out' + " -> " + `cstr' + " (also " + `also' + ")" if `cstr' != "" & `also' != ""
        quietly count if `pair' != ""
        local nmrg = r(N)
        local mrglist ""
        if `nmrg' quietly levelsof `pair' if `pair' != "", local(mrglist)
        quietly count if `pold' != ""
        local nold = r(N)
        local oldlist ""
        if `nold' quietly levelsof `pold' if `pold' != "", local(oldlist)

        if "`replace'" != "" capture drop `tgt'
        if `numcode' {
            quietly generate int `tgt' = `code' if `hit' & !`nocode'
            capture label drop `tgt'
            forvalues i = 1/`nlab' {
                label define `tgt' `lc`i'' `"`ln`i''"', add
            }
            label values `tgt' `tgt'
        }
        else {
            quietly generate str3 `tgt' = cond(`hit' & !`nocode', `code', "")
        }
        quietly order `tgt', after(`src')
        label variable `tgt' "`src', `tocode' code (cname_std)"
    }
    else if `inplace' {
        quietly replace `src' = `out' if `key' != ""
    }
    else {
        if "`replace'" != "" capture drop `tgt'
        quietly generate `tgt' = `src'
        quietly replace `tgt' = `out' if `key' != ""
        capture quietly compress `tgt'
        quietly order `tgt', after(`src')
        label variable `tgt' "`src', standardized spelling (cname_std)"
    }

    if "`mname'" != "" {
        if "`replace'" != "" capture drop `mname'
        if "`tocode'" != "" {
            quietly generate byte `mname' = cond(`key' == "", ., cond(`amb', 3, cond(!`hit', 2, cond(`nocode', 4, 1))))
            label variable `mname' "`tgt': 1 coded, 2 not recognized, 3 ambiguous, 4 no `tocode' code (cname_std)"
        }
        else {
            quietly generate byte `mname' = `chg'
            quietly replace `mname' = 2 if !`hit' & !`amb' & `key' != ""
            quietly replace `mname' = 3 if `amb'
            label variable `mname' "`tgt': 0 unchanged, 1 changed, 2 not recognized, 3 ambiguous (cname_std)"
        }
    }

    local unmatched ""
    local ambiguous ""
    capture quietly levelsof `cl' if !`hit' & !`amb' & `key' != "", local(unmatched)
    capture quietly levelsof `cl' if `amb', local(ambiguous)
    local nunm = `nnonblank' - `nhit' - `namb'

    * link to a GitHub issue prefilled with the unrecognized spellings (URL kept below 6,000 characters)
    local suggest_url ""
    local nsugg 0
    if `nunm' > 0 {
        local enc ""
        foreach u of local unmatched {
            mata: st_local("e", _cname_std_urlenc(st_local("u")))
            if strlen("`enc'") + strlen("`e'") + 3 > 6000 continue, break
            if `nsugg' == 0 local enc "`e'"
            else local enc "`enc'%0A`e'"
            local ++nsugg
        }
        if `nsugg' > 0 local suggest_url "https://github.com/jerggutmann/stata-tools/issues/new?template=cname_std_spelling.yml&spellings=`enc'"
    }

    if `ngb' > 0 {
        display as text "note: " as result `ngb' as text " observations are 'Great Britain'. They are NOT merged into 'United Kingdom'."
    }
    if "`quiet'" == "" {
        if "`tocode'" != "" {
            display as text "cname_std: " as result `ncoded' as text " of " as result `nnonblank' ///
                as text " non-empty observations coded (`tocode')" as text " -> " as result "`tgt'"
        }
        else {
            display as text "cname_std: " as result `nhit' as text " of " as result `nnonblank' ///
                as text " non-empty observations recognized, " as result `nchg' as text " changed" ///
                as text " -> " as result "`tgt'"
        }
        if `namb' > 0 {
            display as text "ambiguous, not standardized (check by hand):"
            foreach u of local ambiguous {
                display as text `"   `u'"'
            }
        }
        if `nunm' > 0 {
            if "`tocode'" != "" display as text "not recognized, no code (add them with cname_std_add):"
            else display as text "not recognized (only trimmed/capitalized; add them with cname_std_add):"
            local k 0
            foreach u of local unmatched {
                local ++k
                if `k' <= 100 display as text `"   `u'"'
            }
            if `k' > 100 display as text "   ... (" (`k' - 100) " more, see r(unmatched))"
            if `nsugg' > 0 {
                display as text `"suggest them for the package dictionary: {browse "`suggest_url'":open a prefilled GitHub issue}"'
                if `nsugg' < `k' display as text "   (the link contains the first " `nsugg' " of " `k' " spellings)"
            }
        }
        if "`tocode'" != "" {
            if `nnoc' > 0 {
                display as text "recognized, but without a `tocode' code:"
                foreach u of local nocodelist {
                    display as text `"   `u'"'
                }
            }
            _cname_std_note `nmrg' "are historical states and got the code of their standardized name (see alt())" `"`mrglist'"'
            _cname_std_note `nold' "have names with several `tocode' codes and got the latest code" `"`oldlist'"'
        }
    }

    if "`tocode'" != "" {
        return scalar N_coded = `ncoded'
        return scalar N_nocode = `nnoc'
        return local nocode `"`nocodelist'"'
    }
    else {
        return scalar N_changed = `nchg'
    }
    return scalar N_recognized = `nhit'
    return scalar N_ambiguous = `namb'
    return scalar N_greatbritain = `ngb'
    return scalar N_unmatched = `nunm'
    return local unmatched `"`unmatched'"'
    return local ambiguous `"`ambiguous'"'
    return local suggest_url `"`suggest_url'"'
    return local varname "`tgt'"
end

* codes -> standardized names
program define _cname_std_fromcode, rclass
    version 16.0
    syntax, src(varname) tgt(name) type(name) [alt(string) mname(name) replace quiet]
    local numcode = inlist("`type'", "isonum", "cownum")

    tempname fc
    tempvar key lnk out hit hst oth ckey pair pold
    if `numcode' {
        quietly generate double `key' = `src'
        local nonmis "!missing(`key')"
    }
    else {
        quietly generate str244 `key' = ustrupper(ustrtrim(`src'))
        local nonmis `"`key' != """'
    }
    capture noisily {
        quietly frame create `fc'
        frame `fc' {
            _cname_std_codeload `type' from `"`alt'"'
        }
        quietly frlink m:1 `key', frame(`fc' ckey) generate(`lnk')
        quietly frget `out' = cname, from(`lnk')
        quietly frget `hst' = hist, from(`lnk')
        quietly frget `oth' = others, from(`lnk')
    }
    local rc = _rc
    capture frame drop `fc'
    if `rc' exit `rc'

    quietly generate byte `hit' = !missing(`lnk') & `nonmis'
    quietly count if `nonmis'
    local nnonmis = r(N)
    quietly count if `hit'
    local nhit = r(N)
    local nunm = `nnonmis' - `nhit'
    local unmatched ""
    if `nunm' > 0 {
        if `numcode' quietly levelsof `key' if !`hit' & `nonmis', local(unmatched) clean
        else quietly levelsof `key' if !`hit' & `nonmis', local(unmatched)
    }

    * notes: codes of historical states, and codes with several names
    if `numcode' quietly generate str244 `ckey' = strofreal(`key') if `hit'
    else quietly generate str244 `ckey' = `key' if `hit'
    quietly generate str244 `pair' = `ckey' + " -> " + `out' if `hit' & `hst' == 1
    quietly generate str244 `pold' = `ckey' + " -> " + `out' + " (also " + `oth' + ")" if `hit' & `oth' != ""
    quietly count if `pair' != ""
    local nmrg = r(N)
    local mrglist ""
    if `nmrg' quietly levelsof `pair' if `pair' != "", local(mrglist)
    quietly count if `pold' != ""
    local nold = r(N)
    local oldlist ""
    if `nold' quietly levelsof `pold' if `pold' != "", local(oldlist)

    if "`replace'" != "" capture drop `tgt'
    quietly generate str244 `tgt' = cond(`hit', `out', "")
    capture quietly compress `tgt'
    quietly order `tgt', after(`src')
    label variable `tgt' "`src' (`type' code), standardized country name (cname_std)"

    if "`mname'" != "" {
        if "`replace'" != "" capture drop `mname'
        quietly generate byte `mname' = cond(!(`nonmis'), ., cond(`hit', 1, 2))
        label variable `mname' "`tgt': 1 name found, 2 code not recognized (cname_std)"
    }

    if "`quiet'" == "" {
        display as text "cname_std: " as result `nhit' as text " of " as result `nnonmis' ///
            as text " non-missing `type' codes recognized -> " as result "`tgt'"
        if `nunm' > 0 {
            display as text "not recognized:"
            local k 0
            foreach u of local unmatched {
                local ++k
                if `k' <= 100 display as text `"   `u'"'
            }
            if `k' > 100 display as text "   ... (" (`k' - 100) " more, see r(unmatched))"
        }
        _cname_std_note `nmrg' "are codes of historical states and got their standardized name (see alt())" `"`mrglist'"'
        _cname_std_note `nold' "have codes with several names and got the latest name" `"`oldlist'"'
    }

    return scalar N_recognized = `nhit'
    return scalar N_unmatched = `nunm'
    return local unmatched `"`unmatched'"'
    return local varname "`tgt'"
end

* displays a note on the observations concerned, with up to 20 cases
program define _cname_std_note
    version 16.0
    args n text list
    if `n' == 0 exit
    display as text "note: " as result `n' as text " observations `text':"
    local k 0
    foreach u of local list {
        local ++k
        if `k' <= 20 display as text `"   `u'"'
    }
    if `k' > 20 display as text "   ... (" (`k' - 20) " more)"
end

* puts the code table for one code type into the current frame
*   mode "to":   ckey = standardized name, code = its latest code, also = its older codes (one row per name)
*   mode "from": ckey = code, cname = the name it stands for (one row per code),
*                hist = 1 if the code is that of a historical state standardized to another name,
*                others = the other names the code stands for (it gets the latest one)
* rows of an alt() group use their alternative name; in mode "from", rows marked "first"
* win over other rows, and rows without a group over rows with one
program define _cname_std_codeload
    version 16.0
    args type mode alt
    clear
    mata: _cname_std_codeput()
    if "`mode'" == "from" {
        foreach g of local alt {
            quietly count if group == "`g'"
            if r(N) == 0 {
                display as error `"alt(): unknown group `g'"'
                quietly levelsof group if group != "", local(groups) clean
                display as error "available groups: `groups'"
                exit 198
            }
        }
    }
    quietly {
        generate byte act = 0
        foreach g of local alt {
            replace act = 1 if group == "`g'"
        }
        generate str244 name = cond(act, alt, standard)
        generate byte only = strpos(" " + from + " ", " only ") > 0
        generate byte first = strpos(" " + from + " ", " first ") > 0
        bysort name: egen byte hasmain = max(group == "")
        keep if `type' != ""
        if "`mode'" == "to" {
            * older codes of the same name (for the note); the name gets its latest code
            generate str244 mainc = `type' if !only & group == ""
            bysort name (mainc): replace mainc = mainc[_N]
            generate str244 also = `type' if only & group == "" & `type' != mainc
            sort name also
            by name: replace also = also[_n - 1] + cond(also[_n - 1] != "" & also != "", ", ", "") + also if _n > 1
            by name: replace also = also[_N]
            drop if only
            generate byte pr = group != ""
            bysort name (pr): keep if _n == 1
            rename name ckey
            if inlist("`type'", "isonum", "cownum") generate double code = real(`type')
            else generate str3 code = `type'
            keep ckey code also
        }
        else {
            generate byte pr = cond(first, 1, cond(group == "", 2, 3))
            bysort `type' pr (name): generate byte bad = name[1] != name[_N]
            bysort `type' (pr name): generate str244 chosen = name[1]
            bysort `type' (name): generate str244 others = name if name != chosen & (_n == 1 | name != name[_n - 1])
            by `type': replace others = others[_n - 1] + cond(others[_n - 1] != "" & others != "", ", ", "") + others if _n > 1
            by `type': replace others = others[_N]
            bysort `type' (pr name): keep if _n == 1
            generate byte hist = group != "" & hasmain & others == ""
            count if bad
            if r(N) {
                noisily display as error "code table: a `type' code stands for several names"
                exit 498
            }
            rename name cname
            if inlist("`type'", "isonum", "cownum") generate double ckey = real(`type')
            else generate str3 ckey = `type'
            keep ckey cname hist others
        }
    }
end

* reads one dictionary file into the current frame: variant, standard, group, alt, prio
* (an empty standard means: set the entry to missing)
program define _cname_std_load
    version 16.0
    args file prio
    quietly import delimited using `"`file'"', delimiter(";") varnames(1) stringcols(_all) bindquote(nobind) encoding("utf-8") clear
    quietly describe, varlist
    local vl `r(varlist)'
    if `: word count `vl'' < 2 {
        display as error `"`file' needs at least two columns (variant;standard)"'
        exit 198
    }
    local v1 : word 1 of `vl'
    local v2 : word 2 of `vl'
    quietly {
        capture rename `v1' variant
        capture rename `v2' standard
        foreach v in group alt {
            capture confirm variable `v'
            if _rc generate str1 `v' = ""
        }
        keep variant standard group alt
        replace variant = strtrim(variant)
        replace standard = strtrim(standard)
        drop if variant == "" & standard == ""
        generate byte prio = `prio'
    }
end

* cleans a spelling: unusual blanks, leading "The", mojibake prefix, trim; then proper case
program define _cname_std_clean
    version 16.0
    args cl src noproper
    quietly {
        generate str244 `cl' = ustrregexra(`src', "\s+", " ")
        replace `cl' = ustrregexra(`cl', "^(ï¿½)?Â ", "")
        replace `cl' = ustrregexra(`cl', "(?i)^the ", "")
        replace `cl' = ustrtrim(`cl')
        if "`noproper'" == "" replace `cl' = ustrtitle(`cl', "en")
    }
end

* canonical form of a spelling: lower case, no accents, no punctuation, no spaces, no "the"
program define _cname_std_key
    version 16.0
    args key src
    quietly {
        generate str244 `key' = ustrlower(`src')
        replace `key' = ustrnormalize(`key', "nfd")
        replace `key' = ustrregexra(`key', "\p{M}", "")
        replace `key' = ustrregexra(`key', "&", " and ")
        replace `key' = ustrregexra(`key', "[^a-z0-9]+", " ")
        replace `key' = " " + `key' + " "
        replace `key' = ustrregexra(`key', "\bthe\b", " ")
        replace `key' = ustrregexra(`key', "\s+", "")
    }
end

* percent-encodes a string (UTF-8 bytes) for use in a URL query
version 16.0
mata:
string scalar _cname_std_urlenc(string scalar s)
{
    real rowvector b
    real scalar i
    string scalar r, h

    h = "0123456789ABCDEF"
    b = ascii(s)
    r = ""
    for (i = 1; i <= cols(b); i++) {
        if ((b[i] >= 48 & b[i] <= 57) | (b[i] >= 65 & b[i] <= 90) | (b[i] >= 97 & b[i] <= 122) | b[i] == 45 | b[i] == 46 | b[i] == 95 | b[i] == 126) {
            r = r + char(b[i])
        }
        else {
            r = r + "%" + substr(h, floor(b[i] / 16) + 1, 1) + substr(h, mod(b[i], 16) + 1, 1)
        }
    }
    return(r)
}
end

* code table: standard name; alt() group and alternative name; from (only/first); iso3; isonum; cow; cownum
* sources: ISO 3166-1 and ISO 3166-3 (withdrawn codes that were not reassigned); Correlates of War State System Membership List v2024
mata:
string matrix _cname_std_codetab()
{
    string colvector r

    // one literal per row, because Mata limits the number of string literals per function
    r = J(0, 1, "")
    r = r \ "Aaland||||ALA|248||"
    r = r \ "Afghanistan||||AFG|4|AFG|700"
    r = r \ "Albania||||ALB|8|ALB|339"
    r = r \ "Algeria||||DZA|12|ALG|615"
    r = r \ "American Samoa||||ASM|16||"
    r = r \ "Andorra||||AND|20|AND|232"
    r = r \ "Angola||||AGO|24|ANG|540"
    r = r \ "Anguilla||||AIA|660||"
    r = r \ "Antigua and Barbuda||||ATG|28|AAB|58"
    r = r \ "Argentina||||ARG|32|ARG|160"
    r = r \ "Armenia||||ARM|51|ARM|371"
    r = r \ "Aruba||||ABW|533||"
    r = r \ "Australia||||AUS|36|AUL|900"
    r = r \ "Austria||||AUT|40|AUS|305"
    r = r \ "Austria-Hungary||||||AUH|300"
    r = r \ "Azerbaijan||||AZE|31|AZE|373"
    r = r \ "Baden||||||BAD|267"
    r = r \ "Bahamas||||BHS|44|BHM|31"
    r = r \ "Bahrain||||BHR|48|BAH|692"
    r = r \ "Bangladesh||||BGD|50|BNG|771"
    r = r \ "Barbados||||BRB|52|BAR|53"
    r = r \ "Bavaria||||||BAV|245"
    r = r \ "Belarus||||BLR|112|BLR|370"
    r = r \ "Belarus|||only|BYS|||"
    r = r \ "Belgium||||BEL|56|BEL|211"
    r = r \ "Belize||||BLZ|84|BLZ|80"
    r = r \ "Benin||||BEN|204|BEN|434"
    r = r \ "Benin|||only|DHY|||"
    r = r \ "Bermuda||||BMU|60||"
    r = r \ "Bhutan||||BTN|64|BHU|760"
    r = r \ "Bolivia||||BOL|68|BOL|145"
    r = r \ "Bonaire||||BES|535||"
    r = r \ "Bosnia and Herzegovina||||BIH|70|BOS|346"
    r = r \ "Botswana||||BWA|72|BOT|571"
    r = r \ "Bouvet Island||||BVT|74||"
    r = r \ "Brazil||||BRA|76|BRA|140"
    r = r \ "British Virgin Islands||||VGB|92||"
    r = r \ "Brunei||||BRN|96|BRU|835"
    r = r \ "Bulgaria||||BGR|100|BUL|355"
    r = r \ "Burkina Faso||||BFA|854|BFO|439"
    r = r \ "Burkina Faso|||only|HVO|||"
    r = r \ "Burundi||||BDI|108|BUI|516"
    r = r \ "Cambodia||||KHM|116|CAM|811"
    r = r \ "Cameroon||||CMR|120|CAO|471"
    r = r \ "Canada||||CAN|124|CAN|20"
    r = r \ "Cape Verde||||CPV|132|CAP|402"
    r = r \ "Cayman Islands||||CYM|136||"
    r = r \ "Central African Republic||||CAF|140|CEN|482"
    r = r \ "Chad||||TCD|148|CHA|483"
    r = r \ "Chile||||CHL|152|CHL|155"
    r = r \ "China||||CHN|156|CHN|710"
    r = r \ "Christmas Island||||CXR|162||"
    r = r \ "Cocos Islands||||CCK|166||"
    r = r \ "Colombia||||COL|170|COL|100"
    r = r \ "Comoros||||COM|174|COM|581"
    r = r \ "Congo||||COG|178|CON|484"
    r = r \ "Congo, Democratic Republic||||COD|180|DRC|490"
    r = r \ "Congo, Democratic Republic|||only|ZAR|||"
    r = r \ "Cook Islands||||COK|184||"
    r = r \ "Costa Rica||||CRI|188|COS|94"
    r = r \ "Cote d'Ivoire||||CIV|384|CDI|437"
    r = r \ "Croatia||||HRV|191|CRO|344"
    r = r \ "Cuba||||CUB|192|CUB|40"
    r = r \ "Curacao||||CUW|531||"
    r = r \ "Cyprus||||CYP|196|CYP|352"
    r = r \ "Czechia||||CZE|203|CZR|316"
    r = r \ "Czechia|czechoslovakia|Czechoslovakia||CSK|200|CZE|315"
    r = r \ "Denmark||||DNK|208|DEN|390"
    r = r \ "Djibouti||||DJI|262|DJI|522"
    r = r \ "Djibouti|||only|AFI|||"
    r = r \ "Dominica||||DMA|212|DMA|54"
    r = r \ "Dominican Republic||||DOM|214|DOM|42"
    r = r \ "Ecuador||||ECU|218|ECU|130"
    r = r \ "Egypt||||EGY|818|EGY|651"
    r = r \ "El Salvador||||SLV|222|SAL|92"
    r = r \ "Equatorial Guinea||||GNQ|226|EQG|411"
    r = r \ "Eritrea||||ERI|232|ERI|531"
    r = r \ "Estonia||||EST|233|EST|366"
    r = r \ "Eswatini||||SWZ|748|SWA|572"
    r = r \ "Ethiopia||||ETH|231|ETH|530"
    r = r \ "Ethiopia|||only||230||"
    r = r \ "Falkland Islands||||FLK|238||"
    r = r \ "Faroe Islands||||FRO|234||"
    r = r \ "Fiji||||FJI|242|FIJ|950"
    r = r \ "Finland||||FIN|246|FIN|375"
    r = r \ "France||||FRA|250|FRN|220"
    r = r \ "France|||only|FXX|249||"
    r = r \ "French Guiana||||GUF|254||"
    r = r \ "French Polynesia||||PYF|258||"
    r = r \ "French Southern and Antarctic Lands||||ATF|260||"
    r = r \ "Gabon||||GAB|266|GAB|481"
    r = r \ "Gambia||||GMB|270|GAM|420"
    r = r \ "Georgia||||GEO|268|GRG|372"
    r = r \ "Germany||||DEU|276|GMY|255"
    r = r \ "Germany|germany|Germany, West||DEU|280|GFR|260"
    r = r \ "Germany, East||||DDR|278|GDR|265"
    r = r \ "Ghana||||GHA|288|GHA|452"
    r = r \ "Gibraltar||||GIB|292||"
    r = r \ "Greece||||GRC|300|GRC|350"
    r = r \ "Greenland||||GRL|304||"
    r = r \ "Grenada||||GRD|308|GRN|55"
    r = r \ "Guadeloupe||||GLP|312||"
    r = r \ "Guam||||GUM|316||"
    r = r \ "Guatemala||||GTM|320|GUA|90"
    r = r \ "Guernsey||||GGY|831||"
    r = r \ "Guinea||||GIN|324|GUI|438"
    r = r \ "Guinea-Bissau||||GNB|624|GNB|404"
    r = r \ "Guyana||||GUY|328|GUY|110"
    r = r \ "Haiti||||HTI|332|HAI|41"
    r = r \ "Hanover||||||HAN|240"
    r = r \ "Heard Island and McDonald Islands||||HMD|334||"
    r = r \ "Hesse Electoral||||||HSE|273"
    r = r \ "Hesse Grand Ducal||||||HSG|275"
    r = r \ "Honduras||||HND|340|HON|91"
    r = r \ "Hong Kong||||HKG|344||"
    r = r \ "Hungary||||HUN|348|HUN|310"
    r = r \ "Iceland||||ISL|352|ICE|395"
    r = r \ "India||||IND|356|IND|750"
    r = r \ "Indonesia||||IDN|360|INS|850"
    r = r \ "Iran||||IRN|364|IRN|630"
    r = r \ "Iraq||||IRQ|368|IRQ|645"
    r = r \ "Ireland||||IRL|372|IRE|205"
    r = r \ "Isle of Man||||IMN|833||"
    r = r \ "Israel||||ISR|376|ISR|666"
    r = r \ "Italy||||ITA|380|ITA|325"
    r = r \ "Jamaica||||JAM|388|JAM|51"
    r = r \ "Japan||||JPN|392|JPN|740"
    r = r \ "Jersey||||JEY|832||"
    r = r \ "Jordan||||JOR|400|JOR|663"
    r = r \ "Kazakhstan||||KAZ|398|KZK|705"
    r = r \ "Kenya||||KEN|404|KEN|501"
    r = r \ "Kiribati||||KIR|296|KIR|946"
    r = r \ "Kiribati and Tuvalu||||GEL|||"
    r = r \ "Korea, North||||PRK|408|PRK|731"
    r = r \ "Korea, South||||KOR|410|ROK|732"
    r = r \ "Korea, South|||only|||KOR|730"
    r = r \ "Kosovo||||||KOS|347"
    r = r \ "Kuwait||||KWT|414|KUW|690"
    r = r \ "Kyrgyzstan||||KGZ|417|KYR|703"
    r = r \ "Laos||||LAO|418|LAO|812"
    r = r \ "Latvia||||LVA|428|LAT|367"
    r = r \ "Lebanon||||LBN|422|LEB|660"
    r = r \ "Lesotho||||LSO|426|LES|570"
    r = r \ "Liberia||||LBR|430|LBR|450"
    r = r \ "Libya||||LBY|434|LIB|620"
    r = r \ "Liechtenstein||||LIE|438|LIE|223"
    r = r \ "Lithuania||||LTU|440|LIT|368"
    r = r \ "Luxembourg||||LUX|442|LUX|212"
    r = r \ "Macao||||MAC|446||"
    r = r \ "Madagascar||||MDG|450|MAG|580"
    r = r \ "Malawi||||MWI|454|MAW|553"
    r = r \ "Malaysia||||MYS|458|MAL|820"
    r = r \ "Maldives||||MDV|462|MAD|781"
    r = r \ "Mali||||MLI|466|MLI|432"
    r = r \ "Malta||||MLT|470|MLT|338"
    r = r \ "Marshall Islands||||MHL|584|MSI|983"
    r = r \ "Martinique||||MTQ|474||"
    r = r \ "Mauritania||||MRT|478|MAA|435"
    r = r \ "Mauritius||||MUS|480|MAS|590"
    r = r \ "Mayotte||||MYT|175||"
    r = r \ "Mecklenburg-Schwerin||||||MEC|280"
    r = r \ "Mexico||||MEX|484|MEX|70"
    r = r \ "Micronesia||||FSM|583|FSM|987"
    r = r \ "Modena||||||MOD|332"
    r = r \ "Moldova||||MDA|498|MLD|359"
    r = r \ "Monaco||||MCO|492|MNC|221"
    r = r \ "Mongolia||||MNG|496|MON|712"
    r = r \ "Montenegro||||MNE|499|MNG|341"
    r = r \ "Montserrat||||MSR|500||"
    r = r \ "Morocco||||MAR|504|MOR|600"
    r = r \ "Mozambique||||MOZ|508|MZM|541"
    r = r \ "Myanmar||||MMR|104|MYA|775"
    r = r \ "Myanmar|||only|BUR|||"
    r = r \ "Namibia||||NAM|516|NAM|565"
    r = r \ "Nauru||||NRU|520|NAU|970"
    r = r \ "Nepal||||NPL|524|NEP|790"
    r = r \ "Netherlands||||NLD|528|NTH|210"
    r = r \ "Netherlands Antilles||||ANT|530||"
    r = r \ "Netherlands Antilles|||only||532||"
    r = r \ "New Caledonia||||NCL|540||"
    r = r \ "New Zealand||||NZL|554|NEW|920"
    r = r \ "Nicaragua||||NIC|558|NIC|93"
    r = r \ "Niger||||NER|562|NIR|436"
    r = r \ "Nigeria||||NGA|566|NIG|475"
    r = r \ "Niue||||NIU|570||"
    r = r \ "Norfolk Island||||NFK|574||"
    r = r \ "North Macedonia||||MKD|807|MAC|343"
    r = r \ "Northern Mariana Islands||||MNP|580||"
    r = r \ "Norway||||NOR|578|NOR|385"
    r = r \ "Oman||||OMN|512|OMA|698"
    r = r \ "Pakistan||||PAK|586|PAK|770"
    r = r \ "Palau||||PLW|585|PAL|986"
    r = r \ "Palestinian Territories||||PSE|275||"
    r = r \ "Panama||||PAN|591|PAN|95"
    r = r \ "Panama|||only|PCZ|||"
    r = r \ "Papua New Guinea||||PNG|598|PNG|910"
    r = r \ "Paraguay||||PRY|600|PAR|150"
    r = r \ "Parma||||||PMA|335"
    r = r \ "Peru||||PER|604|PER|135"
    r = r \ "Philippines||||PHL|608|PHI|840"
    r = r \ "Pitcairn Islands||||PCN|612||"
    r = r \ "Poland||||POL|616|POL|290"
    r = r \ "Portugal||||PRT|620|POR|235"
    r = r \ "Puerto Rico||||PRI|630||"
    r = r \ "Qatar||||QAT|634|QAT|694"
    r = r \ "Reunion||||REU|638||"
    r = r \ "Romania||||ROU|642|ROM|360"
    r = r \ "Russia|||first|RUS|643|RUS|365"
    r = r \ "Russia|ussr|USSR||SUN|810|RUS|365"
    r = r \ "Russian Empire||||||RUS|365"
    r = r \ "Rwanda||||RWA|646|RWA|517"
    r = r \ "Samoa||||WSM|882|WSM|990"
    r = r \ "San Marino||||SMR|674|SNM|331"
    r = r \ "Sao Tome and Principe||||STP|678|STP|403"
    r = r \ "Saudi Arabia||||SAU|682|SAU|670"
    r = r \ "Saxony||||||SAX|269"
    r = r \ "Senegal||||SEN|686|SEN|433"
    r = r \ "Serbia|||first|SRB|688|SRB|345"
    r = r \ "Serbia and Montenegro|||first only||891|YUG|"
    r = r \ "Serbia and Montenegro||||SCG|891|YUG|345"
    r = r \ "Seychelles||||SYC|690|SEY|591"
    r = r \ "Sierra Leone||||SLE|694|SIE|451"
    r = r \ "Singapore||||SGP|702|SIN|830"
    r = r \ "Slovakia||||SVK|703|SLO|317"
    r = r \ "Slovenia||||SVN|705|SLV|349"
    r = r \ "Solomon Islands||||SLB|90|SOL|940"
    r = r \ "Somalia||||SOM|706|SOM|520"
    r = r \ "South Africa||||ZAF|710|SAF|560"
    r = r \ "South Georgia and the South Sandwich Islands||||SGS|239||"
    r = r \ "South Sudan||||SSD|728|SSD|626"
    r = r \ "Spain||||ESP|724|SPN|230"
    r = r \ "Sri Lanka||||LKA|144|SRI|780"
    r = r \ "St Barthelemy||||BLM|652||"
    r = r \ "St Helena||||SHN|654||"
    r = r \ "St Kitts and Nevis||||KNA|659|SKN|60"
    r = r \ "St Lucia||||LCA|662|SLU|56"
    r = r \ "St Maarten||||SXM|534||"
    r = r \ "St Martin||||MAF|663||"
    r = r \ "St Pierre and Miquelon||||SPM|666||"
    r = r \ "St Vincent and the Grenadines||||VCT|670|SVG|57"
    r = r \ "Sudan||||SDN|729|SUD|625"
    r = r \ "Sudan|||only||736||"
    r = r \ "Suriname||||SUR|740|SUR|115"
    r = r \ "Svalbard and Jan Mayen||||SJM|744||"
    r = r \ "Sweden||||SWE|752|SWD|380"
    r = r \ "Switzerland||||CHE|756|SWZ|225"
    r = r \ "Syria||||SYR|760|SYR|652"
    r = r \ "Taiwan||||TWN|158|TAW|713"
    r = r \ "Tajikistan||||TJK|762|TAJ|702"
    r = r \ "Tanzania||||TZA|834|TAZ|510"
    r = r \ "Thailand||||THA|764|THI|800"
    r = r \ "Timor-Leste||||TLS|626|ETM|860"
    r = r \ "Timor-Leste|||only|TMP|||"
    r = r \ "Togo||||TGO|768|TOG|461"
    r = r \ "Tokelau||||TKL|772||"
    r = r \ "Tonga||||TON|776|TON|955"
    r = r \ "Trinidad and Tobago||||TTO|780|TRI|52"
    r = r \ "Tunisia||||TUN|788|TUN|616"
    r = r \ "Turkiye||||TUR|792|TUR|640"
    r = r \ "Turkmenistan||||TKM|795|TKM|701"
    r = r \ "Turks and Caicos Islands||||TCA|796||"
    r = r \ "Tuscany||||||TUS|337"
    r = r \ "Tuvalu||||TUV|798|TUV|947"
    r = r \ "Two Sicilies||||||SIC|329"
    r = r \ "Uganda||||UGA|800|UGA|500"
    r = r \ "Ukraine||||UKR|804|UKR|369"
    r = r \ "United Arab Emirates||||ARE|784|UAE|696"
    r = r \ "United Kingdom||||GBR|826|UKG|200"
    r = r \ "United States||||USA|840|USA|2"
    r = r \ "Uruguay||||URY|858|URU|165"
    r = r \ "US Virgin Islands||||VIR|850||"
    r = r \ "Uzbekistan||||UZB|860|UZB|704"
    r = r \ "Vanuatu||||VUT|548|VAN|935"
    r = r \ "Vanuatu|||only|NHB|||"
    r = r \ "Vatican||||VAT|336|PAP|327"
    r = r \ "Venezuela||||VEN|862|VEN|101"
    r = r \ "Vietnam||||VNM|704|DRV|816"
    r = r \ "Vietnam, North|vietnam|Vietnam||VDR||DRV|816"
    r = r \ "Vietnam, South|vietnam|Vietnam||||RVN|817"
    r = r \ "Wallis and Futuna||||WLF|876||"
    r = r \ "Western Sahara||||ESH|732||"
    r = r \ "Wuerttemberg||||||WRT|271"
    r = r \ "Yemen||||YEM|887|YEM|679"
    r = r \ "Yemen, North|yemen|Yemen||YEM|886|YAR|678"
    r = r \ "Yemen, South|yemen|Yemen||YMD|720|YPR|680"
    r = r \ "Yugoslavia||||YUG|891|YUG|345"
    r = r \ "Yugoslavia|||only||890||"
    r = r \ "Zambia||||ZMB|894|ZAM|551"
    r = r \ "Zanzibar||||||ZAN|511"
    r = r \ "Zimbabwe||||ZWE|716|ZIM|552"
    r = r \ "Zimbabwe|||only|RHO|||"
    return(_cname_std_split(r))
}

string matrix _cname_std_split(string colvector r)
{
    string matrix t
    string scalar s
    real scalar i, j, p

    t = J(rows(r), 8, "")
    for (i = 1; i <= rows(r); i++) {
        s = r[i]
        for (j = 1; j < 8; j++) {
            p = strpos(s, "|")
            t[i, j] = (p > 1 ? substr(s, 1, p - 1) : "")
            s = substr(s, p + 1, .)
        }
        t[i, 8] = s
    }
    return(t)
}

void _cname_std_codeput()
{
    string matrix t
    string rowvector v
    real scalar j, w

    t = _cname_std_codetab()
    v = ("standard", "group", "alt", "from", "iso3", "isonum", "cow", "cownum")
    st_addobs(rows(t))
    for (j = 1; j <= cols(t); j++) {
        w = max((1, max(strlen(t[., j]))))
        (void) st_addvar("str" + strofreal(w), v[j])
        st_sstore(., v[j], t[., j])
    }
}
end
