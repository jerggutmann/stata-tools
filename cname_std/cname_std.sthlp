{smcl}
{* *! version 0.3.0  21nov2026  Jerg Gutmann}{...}
{vieweralsosee "cname_std_add" "help cname_std_add"}{...}
{vieweralsosee "kountry" "help kountry"}{...}
{viewerjumpto "Syntax" "cname_std##syntax"}{...}
{viewerjumpto "Description" "cname_std##description"}{...}
{viewerjumpto "Options" "cname_std##options"}{...}
{viewerjumpto "Examples" "cname_std##examples"}{...}
{viewerjumpto "Remarks" "cname_std##remarks"}{...}
{viewerjumpto "Modifying the dictionary" "cname_std##dictionary"}{...}
{viewerjumpto "Conventions" "cname_std##conventions"}{...}
{viewerjumpto "Country codes" "cname_std##codes"}{...}
{viewerjumpto "Stored results" "cname_std##results"}{...}
{title:Title}

{phang}{bf:cname_std} {hline 2} Standardize spellings of country names


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}{cmd:cname_std} [{cmd:,} {it:options}]{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Variables}
{synopt:{opt var:name(varname)}}standardize {it:varname} instead of {cmd:cname}{p_end}
{synopt:{opt new}[{cmd:(}{it:newvar}{cmd:)}]}write the result to {cmd:cname_new} or {it:newvar}; source stays unchanged{p_end}
{synopt:{opt replace}}overwrite an existing target variable{p_end}

{syntab:Standardization}
{synopt:{opt alt(groups)}}switch the convention of one or more groups, e.g. {cmd:germany ussr}{p_end}
{synopt:{opt noproper}}do not capitalize names that are not recognized{p_end}
{synopt:{opt extra(filename)}}read an additional dictionary{p_end}

{syntab:Country codes}
{synopt:{opt to:code(type)}}write the code of each standardized name to {opt new()}; {it:type} is {cmd:iso3}, {cmd:isonum}, {cmd:cow} or {cmd:cownum}{p_end}
{synopt:{opt from:code(type)}}read {opt varname()} as codes of {it:type} and write the standardized names to {opt new()}{p_end}

{syntab:Output}
{synopt:{opt mark:er}}create {it:target}{cmd:_marker} (0 unchanged, 1 changed, 2 not recognized, 3 ambiguous; with codes, see {help cname_std##codes:Country codes}){p_end}
{synopt:{opt qui:et}}suppress the report{p_end}
{synoptline}
{p2colreset}{...}

{p 8 17 2}{cmd:cname_std_add} {cmd:"}{it:spelling}{cmd:"} {cmd:"}{it:standard name}{cmd:"}
[{cmd:,} {opt file(filename)} {opt force}]{p_end}

{pstd}{cmd:cname_std_add} is described in {help cname_std_add} and in the section
{help cname_std##dictionary:Modifying the dictionary}.{p_end}


{marker description}{...}
{title:Description}

{pstd}{cmd:cname_std} standardizes the spelling of country names in a string variable, by default {cmd:cname}.
It first cleans each entry (unusual blanks and a leading "The" removed, trimmed, proper case).
It then looks the entry up in a dictionary of about 2,000 known spellings
and replaces each recognized entry by one standard name.
Entries that are not in the dictionary are only cleaned and are listed after the run.{p_end}

{pstd}With {opt tocode()} or {opt fromcode()}, the command translates standardized names into one of four country codes,
or such codes into standardized names; see {help cname_std##codes:Country codes}.{p_end}

{pstd}Spellings are compared in a normalized form: case, accents, punctuation, spaces and "the" are ignored.
"Bahamas, The", "the bahamas" and "BAHAMAS" are therefore the same spelling.{p_end}

{pstd}By default the entries of {cmd:cname} are overwritten in place.
The command only standardizes spellings. It does not merge countries, see {help cname_std##conventions:Conventions}.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:Variables}

{phang}{opt varname(varname)} standardizes {it:varname} instead of {cmd:cname}.
The result is written to a new variable {cmd:cname}; {it:varname} stays unchanged.
The command stops with an error if the variable does not exist.{p_end}

{phang}{opt new} writes the result to a new variable {cmd:cname_new} and leaves the source variable unchanged.
{opt new(newvar)} chooses the name of the new variable.
{opt new} can be combined with {opt varname()}.{p_end}

{phang}{opt replace} allows overwriting an existing target variable.
It is not needed for the default, which overwrites {cmd:cname} in place.{p_end}

{dlgtab:Standardization}

{phang}{opt alt(groups)} switches the convention of one or more groups of the dictionary.
Several groups are separated by blanks, e.g. {cmd:alt(germany ussr)}.
The groups are:{p_end}

{p2colset 9 26 28 2}{...}
{p2col:{cmd:germany}}West Germany stays "Germany, West" instead of "Germany"{p_end}
{p2col:{cmd:ussr}}USSR stays "USSR" instead of "Russia"{p_end}
{p2col:{cmd:czechoslovakia}}Czechoslovakia stays "Czechoslovakia" instead of "Czechia"{p_end}
{p2col:{cmd:vietnam}}North and South Vietnam both become "Vietnam"{p_end}
{p2col:{cmd:yemen}}North and South Yemen both become "Yemen"{p_end}
{p2colreset}{...}

{phang}{opt noproper} skips the proper-case step for names that are not recognized.
They are still trimmed.{p_end}

{phang}{opt extra(filename)} reads an additional dictionary in the same format as {cmd:cname_std_dict.csv}.
Its entries take precedence over everything else.{p_end}

{dlgtab:Country codes}

{phang}{opt tocode(type)} writes the code of type {it:type} for each standardized name to a new variable;
{opt new(newvar)} is required.
The names are standardized as usual (including {opt alt()} and {opt extra()}), but the new variable holds codes instead of names.
Names that are recognized but have no code of this type, and names that are not recognized, get a missing code.{p_end}

{phang}{opt fromcode(type)} treats {opt varname()} as a variable of codes of type {it:type}
and writes the corresponding standardized names to a new variable;
{opt varname()} and {opt new(newvar)} are required.
{opt alt()} is applied to the names; {opt extra()} and {opt noproper} cannot be combined with {opt fromcode()}.{p_end}

{phang}{opt tocode()} and {opt fromcode()} cannot be combined; the command does not convert one code into another.{p_end}

{dlgtab:Output}

{phang}{opt marker} creates the variable {it:target}{cmd:_marker}, where {it:target} is the variable that holds the result.
The default is {cmd:cname_marker}; with {opt new} it is {cmd:cname_new_marker}.
The values are:{p_end}

{p2colset 9 17 19 2}{...}
{p2col:0}recognized and unchanged (or empty){p_end}
{p2col:1}changed{p_end}
{p2col:2}not recognized, only cleaned{p_end}
{p2col:3}ambiguous, deliberately not standardized{p_end}
{p2colreset}{...}

{pstd}Entries with value 2 are the spellings to add to the dictionary.
{opt replace} also overwrites an existing marker variable.
With {opt tocode()} or {opt fromcode()} the values differ slightly, see {help cname_std##codes:Country codes}.{p_end}

{phang}{opt quiet} suppresses the report.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}A small dataset with three spellings (the first line clears the data in memory){p_end}
{phang2}{stata "clear":. clear}{p_end}
{phang2}{stata "set obs 3":. set obs 3}{p_end}
{phang2}{stata `"generate cname = "Deutschland" in 1"':. generate cname = "Deutschland" in 1}{p_end}
{phang2}{stata `"replace cname = "Korea, Rep." in 2"':. replace cname = "Korea, Rep." in 2}{p_end}
{phang2}{stata `"replace cname = "Atlantis" in 3"':. replace cname = "Atlantis" in 3}{p_end}

{pstd}Standardize {cmd:cname} in place{p_end}
{phang2}{stata "cname_std":. cname_std}{p_end}

{pstd}Keep the original, write the result to {cmd:cname_new} and flag every entry{p_end}
{phang2}{stata "cname_std, new marker":. cname_std, new marker}{p_end}

{pstd}List the spellings that are not yet in the dictionary{p_end}
{phang2}{stata "list cname if cname_new_marker == 2":. list cname if cname_new_marker == 2}{p_end}

{pstd}Standardize the variable {cmd:country} into a new variable {cmd:country_std}; this needs a variable of that name{p_end}
{phang2}{cmd:. cname_std, varname(country) new(country_std)}{p_end}

{pstd}Keep West Germany and the USSR as separate entries{p_end}
{phang2}{stata "cname_std, alt(germany ussr)":. cname_std, alt(germany ussr)}{p_end}

{pstd}Add ISO alpha-3 codes and COW numbers in two new variables (one code type per run){p_end}
{phang2}{stata "cname_std, new(iso3) tocode(iso3)":. cname_std, new(iso3) tocode(iso3)}{p_end}
{phang2}{stata "cname_std, new(ccode) tocode(cownum)":. cname_std, new(ccode) tocode(cownum)}{p_end}

{pstd}Translate the COW numbers back into standardized names{p_end}
{phang2}{stata "cname_std, varname(ccode) new(cname_cow) fromcode(cownum)":. cname_std, varname(ccode) new(cname_cow) fromcode(cownum)}{p_end}

{pstd}Teach the command a new spelling, then run it again; {cmd:cname_std_add} changes a file in your PERSONAL directory, so this line is not clickable{p_end}
{phang2}{cmd:. cname_std_add "Netherlands, The" "Netherlands"}{p_end}
{phang2}{stata "cname_std":. cname_std}{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}Requires Stata 16 or newer (frames).{p_end}

{pstd}The idea of a spelling dictionary follows {cmd:kountry} by Rafal Raciborski (available from SSC).
The dictionary combines the spellings of {cmd:kountry} with an own list
and German, French and Spanish names.
{cmd:cname_std} translates names into four country codes and back, but does not convert one code into another; for that use {cmd:kountry}.{p_end}

{pstd}The two sections below describe how to extend the dictionary and which conventions it follows.{p_end}


{marker dictionary}{...}
{title:Modifying the dictionary}

{pstd}A spelling that {cmd:cname_std} does not know stays unchanged (apart from cleaning)
and is listed in the report and in {cmd:r(unmatched)}.
You can teach the command new spellings in three ways.{p_end}

{phang}1. {bf:Your own dictionary.}
{cmd:cname_std_add "Netherlands, The" "Netherlands"} appends one line to the file {cmd:cname_std_extra.csv}
in your PERSONAL directory ({stata sysdir} shows where it is).
{cmd:cname_std} reads this file automatically, and it is not overwritten when you update the package.
The standard name must already exist in the dictionary, otherwise the command stops (option {opt force} overrides this).
{opt file()} writes to another file instead.{p_end}

{phang}2. {bf:A dictionary file for one project.}
Create a file in the format below and pass it with {opt extra(filename)}.{p_end}

{phang}3. {bf:The package dictionary.}
The report ends with a link that opens a GitHub issue prefilled with the unrecognized spellings
(also stored in {cmd:r(suggest_url)}); adding the standard names is optional.
Spellings can also be suggested at {browse "https://github.com/jerggutmann/stata-tools/issues"}.
They enter the package dictionary with the next update.{p_end}

{pstd}Entries of {cmd:extra()} override your PERSONAL file, and both override the package dictionary.
If one file contains the same spelling with two different standard names, the command stops with error 498.{p_end}

{pstd}{bf:File format.} Dictionary files are plain text (UTF-8) with a semicolon as separator and one line per spelling.
The first line is a header.{p_end}

{p2colset 9 20 22 2}{...}
{p2col:{it:variant}}the spelling as it appears in your data{p_end}
{p2col:{it:standard}}the standard name. Each standard name also matches itself.
An empty standard sets the entry to missing (e.g. "No Answer").
The value {cmd:[keep]} marks an ambiguous spelling (e.g. "Kongo", "Virgin Islands") that is not standardized
and gets marker value 3.{p_end}
{p2col:{it:note}}free text, ignored{p_end}
{p2col:{it:group}, {it:alt}}used by {opt alt()}: rows with a {it:group} use the name in {it:alt} when that group is switched.
Leave empty in your own files.{p_end}
{p2colreset}{...}

{pstd}Files for {opt extra()} and {cmd:cname_std_extra.csv} need only the columns {it:variant} and {it:standard}.{p_end}

{pstd}A few pattern rules for broken spellings (regular expressions on the normalized spelling,
e.g. mangled accents in "Cote d'Ivoire") are in {cmd:cname_std_patterns.csv}.
They apply only to spellings that are not found in the dictionary.{p_end}


{marker conventions}{...}
{title:Conventions}

{pstd}{cmd:cname_std} standardizes spellings; it does not merge or aggregate entries
(no Hong Kong into China, no Palestinian Territories into Israel).
Where a spelling stands for a state that changed its name or form, these conventions apply:{p_end}

{phang}1. {bf:Historical continuity.}
West Germany is "Germany", the USSR and the Russian Federation are "Russia",
Czechoslovakia and the Czech Republic are "Czechia".
Switch off with {opt alt(germany ussr czechoslovakia)}.{p_end}

{phang}2. {bf:Entities that split or unified keep separate names.}
"Germany, East", "Korea, North", "Korea, South", "Vietnam, North", "Vietnam, South",
"Yemen, North" and "Yemen, South", besides "Vietnam" and "Yemen" for the unified states.
Switch off for Vietnam and Yemen with {opt alt(vietnam yemen)}.{p_end}

{phang}3. {bf:Former Yugoslavia.}
"Serbia", "Serbia and Montenegro", "Montenegro" and "Yugoslavia" are four separate entries.
Plain "Yugoslavia" and "Yugoslavia, FR (Serbia/Montenegro)" are "Yugoslavia".{p_end}

{phang}4. {bf:Current official names.}
"Turkiye" (not Turkey), "Eswatini" (not Swaziland), "Czechia", "Timor-Leste", "Cote d'Ivoire", "Myanmar".
"North Macedonia" is also used for plain "Macedonia", which is not used for the region.{p_end}

{phang}5. {bf:Defaults without further information.}
"Korea" is "Korea, South", "Israel/Palestine" is "Israel", "China Republic" is "Taiwan", "BRN" is "Brunei".
Gaza, West Bank and all their combinations are "Palestinian Territories" (not a recognized state).{p_end}

{phang}6. {bf:Ambiguous spellings are not standardized.}
"Kongo" (both Congos) and "Virgin Islands" (US or British) stay as they are.
They get marker value 3 and are reported in {cmd:r(ambiguous)}.
The US territory is "US Virgin Islands".{p_end}

{phang}7. {bf:United Kingdom.}
"England", "Wales", "England and Wales", "Scotland", "Northern Ireland", "Great Britain" and "United Kingdom"
are separate entries and none is merged into another.
A note is displayed if "Great Britain" occurs in the data.{p_end}

{phang}8. {bf:Languages.}
Names in English, German, French and Spanish are recognized.
Regions and aggregates ("Africa", "OECD Members") are not part of the dictionary; they are only cleaned.{p_end}


{marker codes}{...}
{title:Country codes}

{pstd}Four code types are available:{p_end}

{p2colset 9 20 22 2}{...}
{p2col:{cmd:iso3}}ISO 3166-1 alpha-3, e.g. {cmd:DEU}{p_end}
{p2col:{cmd:isonum}}ISO 3166-1 numeric, e.g. {cmd:276}{p_end}
{p2col:{cmd:cow}}Correlates of War state abbreviation, e.g. {cmd:GMY}{p_end}
{p2col:{cmd:cownum}}Correlates of War state number ({cmd:ccode}), e.g. {cmd:255}{p_end}
{p2colreset}{...}

{pstd}{bf:Sources.} ISO 3166-1, including the withdrawn codes of ISO 3166-3 that have not been reassigned
(e.g. {cmd:DDR}, {cmd:SUN}, {cmd:CSK}, {cmd:YUG}, numeric 280 for West Germany);
Correlates of War Project, State System Membership List, v2024.
Only official codes are included; unofficial codes such as {cmd:XKX} for Kosovo are not recognized.{p_end}

{pstd}{bf:Codes follow the standardized names.} Codes are allocated the same way as names:
a name gets the code of the state it stands for after standardization.
With the default conventions, West Germany gets the code of Germany (COW 255, not 260) and Czechoslovakia that of Czechia;
with {opt alt(germany czechoslovakia)} they get their own codes (COW 260 and 315).
In the other direction, a code gets the name it stands for under the same conventions;
if it stands for several standardized names, it gets the latest one,
e.g. COW 345 gives "Serbia", COW {cmd:YUG} and ISO 891 "Serbia and Montenegro", and COW 365 "Russia".
Likewise, a name that had several codes of the same type over time gets the latest one
(e.g. "Yugoslavia" gets ISO 891, not 890, and "Sudan" 729, not 736); the older codes are still recognized by {opt fromcode()}.
Historical codes of the same state are recognized too, e.g. COW 260 gives "Germany" (or "Germany, West" with {opt alt(germany)})
and ISO {cmd:BUR} gives "Myanmar".
Notes after the report list the observations concerned, in the same form in both directions:{p_end}

{p2colset 9 66 68 2}{...}
{p2col:{cmd:West Germany -> 255 (Germany)}}historical state, code of its standardized name{p_end}
{p2col:{cmd:Yugoslavia -> 891 (also 890)}}name with several codes, latest code{p_end}
{p2col:{cmd:CSK -> Czechia}}code of a historical state, its standardized name{p_end}
{p2col:{cmd:345 -> Serbia (also Serbia and Montenegro, Yugoslavia)}}code with several names, latest name{p_end}
{p2colreset}{...}

{pstd}{bf:Input and output.} Numeric codes ({cmd:isonum}, {cmd:cownum}) must be stored in a numeric variable;
the new variable is numeric too and gets a value label with the standardized names (named like the new variable).
Alphabetic codes are trimmed and capitalized before they are looked up; the new variable is a string.{p_end}

{pstd}{bf:Report and marker.} With {opt tocode()}, the report lists the names that are not recognized
and, separately, the names that are recognized but have no code of the chosen type (e.g. "England" or territories without a COW code).
With {opt fromcode()}, it lists the codes that are not recognized.
The values of {opt marker} are:{p_end}

{p2colset 9 17 19 2}{...}
{p2col:1}code found ({opt tocode()}) or name found ({opt fromcode()}){p_end}
{p2col:2}not recognized{p_end}
{p2col:3}ambiguous name, no code ({opt tocode()} only){p_end}
{p2col:4}recognized, but no code of this type ({opt tocode()} only){p_end}
{p2colreset}{...}

{pstd}Empty or missing entries get a missing marker.
How a name was spelled does not matter for the marker.{p_end}

{pstd}{bf:Code table.} The codes are part of the command and are updated with new versions of the package;
unlike the spelling dictionary, they cannot be extended by users.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}{cmd:cname_std} stores the following in {cmd:r()}.
With {opt fromcode()}, only {cmd:r(N_recognized)}, {cmd:r(N_unmatched)}, {cmd:r(unmatched)} and {cmd:r(varname)} are stored, and they refer to codes.{p_end}

{synoptset 22 tabbed}{...}
{syntab:Scalars}
{synopt:{cmd:r(N_recognized)}}observations with a recognized name{p_end}
{synopt:{cmd:r(N_changed)}}observations whose entry changed (not with codes){p_end}
{synopt:{cmd:r(N_coded)}}observations that got a code ({opt tocode()} only){p_end}
{synopt:{cmd:r(N_nocode)}}observations recognized but without a code ({opt tocode()} only){p_end}
{synopt:{cmd:r(N_ambiguous)}}observations with an ambiguous name{p_end}
{synopt:{cmd:r(N_greatbritain)}}observations "Great Britain"{p_end}
{synopt:{cmd:r(N_unmatched)}}non-empty observations not found in the dictionary{p_end}

{syntab:Macros}
{synopt:{cmd:r(unmatched)}}distinct unrecognized names (or codes with {opt fromcode()}){p_end}
{synopt:{cmd:r(nocode)}}distinct names without a code ({opt tocode()} only){p_end}
{synopt:{cmd:r(ambiguous)}}distinct ambiguous names{p_end}
{synopt:{cmd:r(suggest_url)}}link to a GitHub issue prefilled with the unrecognized names (empty if all are recognized){p_end}
{synopt:{cmd:r(varname)}}name of the variable that holds the result{p_end}
{p2colreset}{...}


{title:Author}

{pstd}Jerg Gutmann{break}
{browse "https://github.com/jerggutmann/stata-tools"}{p_end}

{pstd}License: MIT, see {browse "https://github.com/jerggutmann/stata-tools/blob/main/LICENSE":LICENSE} in the repository.{p_end}

{title:Support and updates}

{pstd}This is a beta version. Please report problems and missing spellings at
{browse "https://github.com/jerggutmann/stata-tools/issues"}.
Run {cmd:ado update cname_std, update} to get the latest dictionary.{p_end}


{title:Also see}

{psee}
Help: {help cname_std_add}, {help kountry} (if installed){p_end}
