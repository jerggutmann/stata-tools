* Smoke test for cname_std. Run from this test folder; the package files are in the parent folder.
* Every assert should pass silently; the last line prints "all tests passed".
clear all
set more off
adopath ++ ".."

* ---- test data (observation number = position in the list below)
input str60 cname
"  Deutschland "
"West Germany"
"Korea"
"Korea, Dem. Rep."
"Kongo"
"Virgin Islands"
"Virgin Islands (U.S.)"
"the BAHAMAS"
"Czechoslovakia"
"Serbia and Montenegro"
"Réunion"
"Corée du Sud"
"Gaza Strip and West Bank"
"England"
"Great Britain"
"atlantis"
"No Answer"
"USSR"
"North Vietnam"
""
end
save _t.dta, replace

* ---- 1. default: in place, no replace needed, marker
cname_std, marker
assert cname[1]  == "Germany"
assert cname[2]  == "Germany"
assert cname[3]  == "Korea, South"
assert cname[4]  == "Korea, North"
assert cname[5]  == "Kongo"
assert cname[6]  == "Virgin Islands"
assert cname[7]  == "US Virgin Islands"
assert cname[8]  == "Bahamas"
assert cname[9]  == "Czechia"
assert cname[10] == "Serbia and Montenegro"
assert cname[11] == "Reunion"
assert cname[12] == "Korea, South"
assert cname[13] == "Palestinian Territories"
assert cname[14] == "England"
assert cname[15] == "Great Britain"
assert cname[16] == "Atlantis"
assert cname[17] == ""
assert cname[18] == "Russia"
assert cname[19] == "Vietnam, North"
assert cname[20] == ""
assert cname_marker[5]  == 3
assert cname_marker[6]  == 3
assert cname_marker[16] == 2
assert cname_marker[3]  == 1
assert cname_marker[20] == 0
assert r(N_greatbritain) == 1
assert r(N_ambiguous) == 2
* a second run changes nothing; only 2 and 3 remain flagged
cname_std, marker replace
assert cname_marker[3] == 0 & cname_marker[16] == 2 & cname_marker[5] == 3

* ---- 2. new: source stays, result in cname_new, marker named after it
use _t.dta, clear
cname_std, new marker
assert cname[2] == "West Germany"
assert cname_new[2] == "Germany"
assert cname_new_marker[2] == 1
capture noisily cname_std, new
assert _rc == 110
cname_std, new replace
cname_std, new(c2)
assert c2[3] == "Korea, South"

* ---- 3. varname(): result goes to cname, source stays
use _t.dta, clear
rename cname raw
cname_std, varname(raw)
assert raw[2] == "West Germany"
assert cname[2] == "Germany"
capture noisily cname_std, varname(raw)
assert _rc == 110
cname_std, varname(raw) replace new(std2) marker
assert std2[2] == "Germany" & std2_marker[2] == 1

* ---- 4. alt(): several conventions at once
use _t.dta, clear
cname_std, alt(germany ussr czechoslovakia vietnam)
assert cname[2]  == "Germany, West"
assert cname[1]  == "Germany"
assert cname[18] == "USSR"
assert cname[9]  == "Czechoslovakia"
assert cname[19] == "Vietnam"
capture noisily cname_std, alt(nonsense)
assert _rc == 198

* ---- 5. errors
use _t.dta, clear
rename cname other
capture noisily cname_std
assert _rc == 111
capture noisily cname_std, varname(nothere)
assert _rc == 111

* ---- 6. personal additions (written to a scratch file, not to PERSONAL)
use _t.dta, clear
cname_std_add "Atlantis" "Greece", file("_extra.csv")
cname_std, extra("_extra.csv")
assert cname[16] == "Greece"
capture noisily cname_std_add "Foo" "Not A Country", file("_extra.csv")
assert _rc == 198

* ---- 7. prefilled issue link for unrecognized spellings
use _t.dta, clear
cname_std, quiet
assert strpos(`"`r(suggest_url)'"', "issues/new?template=cname_std_spelling.yml&spellings=") > 0
assert strpos(`"`r(suggest_url)'"', "Atlantis") > 0
replace cname = "Germany"
cname_std, quiet
assert `"`r(suggest_url)'"' == ""

* ---- 8. names -> codes
use _t.dta, clear
cname_std, new(iso3) tocode(iso3) marker
assert iso3[1] == "DEU" & iso3[2] == "DEU" & iso3[3] == "KOR" & iso3[4] == "PRK"
assert iso3[9] == "CZE" & iso3[10] == "SCG" & iso3[13] == "PSE" & iso3[18] == "RUS" & iso3[19] == "VDR"
assert iso3[5] == "" & iso3[14] == "" & iso3[16] == "" & iso3[20] == ""
assert iso3_marker[1] == 1 & iso3_marker[5] == 3 & iso3_marker[14] == 4 & iso3_marker[16] == 2 & missing(iso3_marker[20])
assert r(N_nocode) == 2
cname_std, new(ccode) tocode(cownum) marker
assert ccode[1] == 255 & ccode[2] == 255 & ccode[3] == 732 & ccode[9] == 316 & ccode[10] == 345 & ccode[18] == 365 & ccode[19] == 816
assert missing(ccode[7]) & ccode_marker[7] == 4
assert "`: label (ccode) 345'" == "Serbia"
cname_std, new(ccode_alt) tocode(cownum) alt(germany czechoslovakia ussr)
assert ccode_alt[2] == 260 & ccode_alt[9] == 315 & ccode_alt[18] == 365
cname_std, new(iso3_alt) tocode(iso3) alt(czechoslovakia ussr)
assert iso3_alt[9] == "CSK" & iso3_alt[18] == "SUN"
capture noisily cname_std, tocode(iso3)
assert _rc == 198
capture noisily cname_std, new(x) tocode(iso2)
assert _rc == 198
capture noisily cname_std, new(x) tocode(iso3) fromcode(iso3)
assert _rc == 198

* ---- 9. codes -> names
cname_std, varname(ccode) new(back) fromcode(cownum) marker
assert back[1] == "Germany" & back[3] == "Korea, South" & back[9] == "Czechia" & back[10] == "Serbia"
assert back[18] == "Russia" & back[19] == "Vietnam" & missing(back_marker[7])
cname_std, varname(ccode_alt) new(back_alt) fromcode(cownum) alt(germany)
assert back_alt[2] == "Germany, West"
cname_std, new(cowc) tocode(cow)
assert cowc[10] == "YUG"
cname_std, varname(cowc) new(back_cow) fromcode(cow)
assert back_cow[10] == "Serbia and Montenegro" & back_cow[18] == "Russia"
clear
input str6 code
" deu "
"sun"
"BUR"
"XKX"
""
end
cname_std, varname(code) new(name) fromcode(iso3) marker
assert name[1] == "Germany" & name[2] == "Russia" & name[3] == "Myanmar" & name[4] == "" & name[5] == ""
assert name_marker[4] == 2 & missing(name_marker[5]) & r(N_unmatched) == 1
cname_std, varname(code) new(name2) fromcode(iso3) alt(ussr)
assert name2[2] == "USSR"
capture noisily cname_std, varname(code) new(x) fromcode(cownum)
assert _rc == 109
capture noisily cname_std, new(x) fromcode(iso3)
assert _rc == 198

erase _t.dta
erase _extra.csv
display as result "all tests passed"
