{smcl}
{* *! version 0.1.1  05dec2026  Jerg Gutmann}{...}
{vieweralsosee "lpdid" "help lpdid"}{...}
{vieweralsosee "lpdid_plot" "help lpdid_plot"}{...}
{vieweralsosee "dcdh_compare" "help dcdh_compare"}{...}
{vieweralsosee "[G-2] graph twoway" "help twoway"}{...}
{vieweralsosee "[G-2] graph export" "help graph_export"}{...}
{vieweralsosee "[R] estimates store" "help estimates_store"}{...}
{viewerjumpto "Syntax" "lpdid_compare##syntax"}{...}
{viewerjumpto "Description" "lpdid_compare##description"}{...}
{viewerjumpto "Options" "lpdid_compare##options"}{...}
{viewerjumpto "Examples" "lpdid_compare##examples"}{...}
{viewerjumpto "Stored results" "lpdid_compare##results"}{...}
{viewerjumpto "Remarks" "lpdid_compare##remarks"}{...}
{title:Title}

{phang}{bf:lpdid_compare} {hline 2} Two {cmd:lpdid} models in one event-study plot


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}{cmd:lpdid_compare}
{cmd:(}{it:Y} [{it:if}] [{it:in}] [{it:weight}]{cmd:,} {it:lpdid_options}{cmd:)}
{cmd:(}{it:Y} [{it:if}] [{it:in}] [{it:weight}]{cmd:,} {it:lpdid_options}{cmd:)}
[{cmd:,} {it:plot_options}]{p_end}

{p 8 17 2}{cmd:lpdid_compare}{cmd:,} {opt redraw} [{it:plot_options}]{p_end}

{pstd}Each pair of parentheses contains a complete {helpb lpdid} specification:
everything you would type after {cmd:lpdid}.
The two models may differ in any respect (outcome, treatment, sample, controls, windows, options).
{it:lpdid_options} are the options of {cmd:lpdid}; they belong to one model only and stay inside its parentheses.
{it:plot_options} after the last comma control the joint plot and apply to both models; they are listed below.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr:plot_options}
{synoptline}
{syntab:Contents}
{synopt:{opt redraw}}plot the stored results again without re-estimating{p_end}
{synopt:{opt showpre(#)}}plot only the pre-treatment periods {cmd:pre1} to {cmd:pre}{it:#}{p_end}
{synopt:{opt showpost(#)}}plot only the post-treatment periods {cmd:tau0} to {cmd:tau}{it:#}{p_end}
{synopt:{opt avg}}add the pooled post-treatment estimate of each model{p_end}
{synopt:{opt avgp:re}}add the pooled pre-treatment estimate of each model{p_end}
{synopt:{opt avgv:alues}}print the values of the average lines{p_end}
{synopt:{opt noci}}no confidence intervals{p_end}
{synopt:{opt norm:alci}}normal-based intervals instead of those of {cmd:lpdid}{p_end}
{synopt:{opt cib:ars}}confidence intervals as bars{p_end}
{synopt:{opt le:vel(# [#])}}one or two confidence levels (normal-based){p_end}
{synopt:{opt sc:ale(# [#])}}multiply the estimates by {it:#}; one value per model or one for both{p_end}
{synopt:{opt pct:of(# [#])}}express estimates in percent of {it:#}; one value per model or one for both{p_end}

{syntab:Statistics}
{synopt:{opt pva:lues}}display a table of estimates and p-values for each model{p_end}
{synopt:{opt pno:te}}add p-values as a note below the plot{p_end}
{synopt:{opt fmt(%fmt)}}number format; default is {cmd:%5.3f}{p_end}

{syntab:Appearance}
{synopt:{opt lbl1(string)}, {opt lbl2(string)}}names of the models; default {cmd:model 1}, {cmd:model 2}{p_end}
{synopt:{opt color1(string)}, {opt color2(string)}}colors; default {cmd:0 114 178} and {cmd:213 94 0}{p_end}
{synopt:{opt msymbol1()}, {opt msymbol2()}}marker symbols; default {cmd:o} and {cmd:d}{p_end}
{synopt:{opt msize1()}, {opt msize2()}}marker sizes; default {cmd:medlarge}{p_end}
{synopt:{opt shade}}shade the post-treatment area{p_end}
{synopt:{opt shadec:olor(colorstyle)}}color of the shading; default is {cmd:gs12}{p_end}
{synopt:{opt vline}}vertical line between baseline and first effect{p_end}
{synopt:{opt lpa:ttern(patternstyle)}}line pattern of both series{p_end}
{synopt:{opt lw:idth(linewidthstyle)}}line width of both series{p_end}
{synopt:{opt avgl:pattern(patternstyle)}}line pattern of the average effect lines{p_end}
{synopt:{opt prelp:attern(patternstyle)}}line pattern of the average placebo lines{p_end}
{synopt:{opt lpattern1()}, {opt lpattern2()}}line pattern of the series of each model{p_end}
{synopt:{opt avglpattern1()}, {opt avglpattern2()}}line pattern of the average effect line of each model{p_end}
{synopt:{opt prelpattern1()}, {opt prelpattern2()}}line pattern of the average placebo line of each model{p_end}
{synopt:{opt cio:pacity(#)}}opacity of the confidence bands in percent; default is {cmd:20}{p_end}
{synopt:{opt noz:ero}}no zero line{p_end}
{synopt:{opt nocap:tions}}no pre-/post-treatment captions{p_end}
{synopt:{opt precap:tion(string)}}text of the pre-treatment caption{p_end}
{synopt:{opt postcap:tion(string)}}text of the post-treatment caption{p_end}
{synopt:{opt noleg:end}}no legend{p_end}
{synopt:{opt lbla:vg(string)}}legend label of the average effects{p_end}
{synopt:{opt lblp:re(string)}}legend label of the average placebos{p_end}
{synopt:{opt yti:tle(string)}}title left of the y-axis; default is none{p_end}
{synopt:{opt xti:tle(string)}}title of the x-axis; default is none{p_end}
{synopt:{opt ylab(rule)}}y-axis labels; requires {opt tpos()}{p_end}
{synopt:{opt tpos(#)}}y-position of the captions{p_end}

{syntab:Output}
{synopt:{opt stub(name)}}prefix of the names of graphs and stored estimates; default is {cmd:lp}{p_end}
{synopt:{opt fast}}add {cmd:nograph} to every model that does not have it{p_end}
{synopt:{opt name(name[, replace])}}name of the joint graph; default is {it:stub}{cmd:_compare}{p_end}
{synopt:{opt saved:ata(filename)}}save the plotted data{p_end}
{synopt:{opt exp:ort(filename)}}save the joint graph{p_end}
{synopt:{it:twoway_options}}other options of {helpb twoway_options}{p_end}
{synoptline}
{p2colreset}{...}


{marker description}{...}
{title:Description}

{pstd}{cmd:lpdid_compare} estimates two models with {helpb lpdid} and draws their event studies in one plot.
The plot has the layout and options of {helpb lpdid_plot} and {helpb dcdh_compare}:
the baseline {cmd:pre1} is at -1, {cmd:pre}{it:n} at -{it:n} and {cmd:tau}{it:k} at {it:k}, labeled {it:k}+1.
Each model has its own color and marker; a legend identifies them.{p_end}

{pstd}The output of both estimations appears in the Results window.
The graphs that {cmd:lpdid} draws itself are kept under the names {it:stub}{cmd:_m1} and {it:stub}{cmd:_m2},
so that they can be compared with the joint graph ({it:stub}{cmd:_compare}).
To suppress the graph of a model, specify {cmd:nograph} among the options of that model, inside its parentheses; that graph is then neither drawn nor kept.
The option {opt fast} does this for both models.
The joint graph is always drawn.
The results of both models are stored with {helpb estimates store} under the same names.
After the command, the results of model 1 are active.{p_end}

{pstd}The plot covers the longer of the two pre- and post-treatment windows.
If one model has shorter windows, the missing periods are simply not drawn for that model, and a note says so.
The automatic y-axis covers the intervals and average lines of both models and zero.{p_end}


{marker options}{...}
{title:Options}

{pstd}All {it:plot_options} have the same meaning as the options of {helpb lpdid_plot} and {helpb dcdh_compare}, except those listed here.
{cmd:pre()} and {cmd:post()} of {cmd:lpdid_plot} are not needed; the windows are part of each model specification.{p_end}

{dlgtab:Contents}

{phang}{opt redraw} draws the joint graph again from the results stored by the last call of {cmd:lpdid_compare} (with the same {opt stub()}),
without estimating the models again.
This makes it quick to change the options of the graph.
Model specifications in parentheses are ignored with {opt redraw} (a note says so); both models enter unchanged.
To change a model, run {cmd:lpdid_compare} with both models again.
If the stored results are not found, the command stops with an error.
The labels {opt lbl1()} and {opt lbl2()} are kept from the original call unless you specify them again.{p_end}

{phang}{opt showpre(#)} and {opt showpost(#)} limit the plot for both models to {cmd:pre1} to {cmd:pre}{it:#} and {cmd:tau0} to {cmd:tau}{it:#}.
By default, the plot covers the longer pre- and post-treatment windows of the two models.
A model with shorter windows is drawn with the periods it has.{p_end}

{phang}{opt avg} and {opt avgpre} add the pooled post- and pre-treatment estimates of each model, in the color of the model.
They are read from {cmd:e(pooled_results)}, which {cmd:lpdid} stores only with its option {opt pooled}
(or {opt pre_pooled()}, {opt post_pooled()}, {opt only_pooled}); without it, the command stops with an error that names the model.
The line of a model covers only the periods plotted for that model, while the pooled estimate uses the windows of the model; a note says so if they differ.
If a pooled estimate is missing, its line is omitted and a note says so; its place in the legend is left empty.{p_end}

{phang}{opt avgvalues} prints the values of the average lines next to their ends.
It requires {opt avg} or {opt avgpre}.
If the lines of the two models are close, the values are moved apart vertically.
It sets {cmd:xscale(range())}, so do not also pass {cmd:xscale()}.{p_end}

{phang}{opt noci} suppresses the confidence intervals.{p_end}

{phang}{opt normalci} replaces the intervals and p-values stored by {cmd:lpdid} by normal-based ones, {it:b} ± {it:z} × {it:se}, as in {helpb lpdid_plot}.{p_end}

{phang}{opt cibars} draws the confidence intervals as bars instead of a shaded area.
The two models are then shifted slightly to the left and right so that their bars do not overlap.
The saved data ({opt savedata()}) contain the unshifted positions.{p_end}

{phang}{opt level(# [#])} sets one or two confidence levels; the intervals are then normal-based, {it:b} ± {it:z} × {it:se}.
By default, each model is drawn with the intervals and p-values that {cmd:lpdid} stores in {cmd:e(results)}, as in {helpb lpdid_plot}.
A note says so for each model whose intervals are not those of {cmd:lpdid}
(also if its {cmd:e(results)} has no columns {cmd:ci_low} and {cmd:ci_high}).{p_end}

{phang}{opt scale(# [#])} and {opt pctof(# [#])} rescale the estimates.
With one value, it applies to both models; with two values, the first applies to model 1 and the second to model 2.
This allows, for example, to express two different outcomes in standard deviations of each outcome
or in percent of their own baseline means.{p_end}

{dlgtab:Statistics}

{phang}{opt pvalues} displays the table of {helpb lpdid_plot} once for each model.{p_end}

{phang}{opt pnote} adds one line per model below the plot,
with the pooled post-treatment estimate, its p-value and the p-value of the joint pre-trend test (if {cmd:lpdid} was run with {opt pretrend_test}).
It uses the {cmd:note()} option of the graph, so do not also pass {cmd:note()}.{p_end}

{phang}{opt fmt(%fmt)} sets the number format of the values and p-values.
The default is {cmd:%5.3f}.
The p-values are those stored by {cmd:lpdid}, or normal-based with {opt normalci} or {opt level()}, as in {helpb lpdid_plot}.{p_end}

{pstd}{cmd:lpdid_compare} does not test whether the two models differ.
The models can be specified freely (different samples, outcomes or treatments),
so a valid test of their difference depends on the application.{p_end}

{dlgtab:Appearance}

{phang}{opt lbl1()} and {opt lbl2()} name the models in the legend, in the tables and in the note.{p_end}

{phang}{opt color1()}, {opt color2()}, {opt msymbol1()} and {opt msymbol2()} set the color and marker of each model.
Give colors as RGB triples in quotes, as in {cmd:color1("0 114 178")}.
Any {help symbolstyle} is allowed, for example {cmd:msymbol2(Th)} for a hollow triangle.{p_end}

{phang}{opt msize1()} and {opt msize2()} set the size of all markers of each model, including the hollow circles at the ends of the average lines.
Any {help markersizestyle} is allowed; the default is {cmd:medlarge}.{p_end}

{phang}{opt shade} shades the post-treatment area.
{opt shadecolor()} changes the color; the default is {cmd:gs12}.
The shading and {opt vline} follow the automatically chosen y-axis,
so neither can be combined with {opt ylab()}.{p_end}

{phang}{opt vline} draws a vertical dashed line between the baseline and the first effect.{p_end}

{phang}{opt lpattern()} and {opt lwidth()} set the line pattern and line width of the series of both models.
{opt avglpattern()} and {opt prelpattern()} set the line patterns of the average effect lines and the average placebo lines;
the defaults are {cmd:dash} and {cmd:shortdash}.
{opt lpattern1()}, {opt lpattern2()}, {opt avglpattern1()}, {opt avglpattern2()}, {opt prelpattern1()} and {opt prelpattern2()}
set these patterns for one model only and override the options for both models.
Any {help linepatternstyle} is allowed.{p_end}

{pstd}In black-and-white print, the two default colors become similar grays.
The models then differ only in their markers, unless they are also given different line patterns or colors that differ in lightness.{p_end}

{phang}{opt ciopacity(#)} sets the opacity of the confidence bands in percent.
The default is 20.
With two levels, the inner band is drawn with twice this opacity, up to 100.
The bands of the two models overlap and remain visible.{p_end}

{phang}{opt nozero} suppresses the horizontal line at zero.{p_end}

{phang}{opt nocaptions} suppresses the captions "pre-treatment" and "post-treatment".
{opt precaption()} and {opt postcaption()} change their text.
Unless you set {opt tpos()}, the captions are placed just above the top y-axis label.
If you add a {opt title()} or {opt subtitle()}, the y axis is extended upward so that the captions do not overlap it.{p_end}

{phang}{opt ytitle(string)} and {opt xtitle(string)} add titles to the axes.
By default, neither axis has a title.{p_end}

{phang}{opt ylab(rule)} sets the y-axis labels, for example {cmd:ylab(-1(.5)1)}.
It requires {opt tpos(#)}, the y-position of the captions.
By default, a rounded range is chosen automatically.
It covers the estimates, the intervals, the average lines of both models and zero.{p_end}

{phang}{opt nolegend} suppresses the legend.
Unlike in {cmd:lpdid_plot}, the legend is always drawn otherwise.
It has one column per model.{p_end}

{dlgtab:Output}

{phang}{opt stub(name)} sets the prefix of the names under which the graphs of {cmd:lpdid}, the joint graph and the stored estimates are kept.
The default is {cmd:lp}, giving {cmd:lp_m1}, {cmd:lp_m2} and {cmd:lp_compare}.
Existing graphs and stored estimates with these names are replaced.{p_end}

{phang}{opt fast} adds the option {cmd:nograph} to every model that does not contain it, so that {cmd:lpdid} does not draw its own graph of that model.
This speeds up the estimation, because drawing the graphs is left out; only the joint graph is drawn.
The graphs {it:stub}{cmd:_m1} and {it:stub}{cmd:_m2} are then not kept, and {cmd:r(graph1)} and {cmd:r(graph2)} are not returned.
Models that already contain {cmd:nograph} are not changed.
{cmd:fast} has no effect with {opt redraw}, because nothing is estimated then.{p_end}

{phang}{opt name()} names the joint graph, overriding {it:stub}{cmd:_compare}.{p_end}

{phang}{opt savedata(filename)} saves the plotted data as in {cmd:lpdid_plot},
with the additional variable {cmd:model} (1 or 2).
The variables are {cmd:x}, {cmd:eventtime}, {cmd:type}, {cmd:coefname}, {cmd:b}, {cmd:se}, {cmd:lb}, {cmd:ub} and {cmd:p};
with two levels, {cmd:lb} and {cmd:ub} belong to the larger level, and {cmd:lb_in} and {cmd:ub_in} to the smaller.
The data in memory are not changed.{p_end}

{phang}{opt export(filename)} saves the joint graph with {helpb graph export}.
The file type follows from the extension.
An existing file is replaced.{p_end}

{phang}{it:twoway_options} are all other options of {helpb twoway_options}, for example {cmd:scheme()} or {cmd:title()}.
{cmd:name()} is set by {opt name()} above.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}Install {cmd:lpdid} and load its example data{p_end}
{phang2}{stata "ssc install lpdid":. ssc install lpdid}{p_end}
{phang2}{stata "use http://fmwww.bc.edu/repec/bocode/l/lpdidtestdata1.dta, clear":. use http://fmwww.bc.edu/repec/bocode/l/lpdidtestdata1.dta, clear}{p_end}

{pstd}Specify the models and the legend labels as global macros.
Model 1 is the default variance-weighted estimate, model 2 the equally weighted estimate (option {opt rw} of {cmd:lpdid});
{opt pooled} stores the pooled estimates in both{p_end}
{phang2}{stata "global mod1 Y, time(time) unit(unit) treat(treat) pre(5) post(10) pooled":. global mod1 Y, time(time) unit(unit) treat(treat) pre(5) post(10) pooled}{p_end}
{phang2}{stata "global mod2 $mod1 rw":. global mod2 $mod1 rw}{p_end}
{phang2}{stata `"global lab1 lbl1("variance-weighted") lbl2("equally weighted")"':. global lab1 lbl1("variance-weighted") lbl2("equally weighted")}{p_end}

{pstd}Both models in one plot. Each call of {cmd:lpdid_compare} runs both estimations.
The graphs of {cmd:lpdid} are kept as {cmd:lp_m1} and {cmd:lp_m2}, the joint graph as {cmd:lp_compare}{p_end}
{phang2}{stata "lpdid_compare ($mod1) ($mod2), $lab1":. lpdid_compare ($mod1) ($mod2), $lab1}{p_end}

{pstd}The same with the pooled estimates and their values, the p-values, and other names for the graphs and estimates{p_end}
{phang2}{stata "lpdid_compare ($mod1) ($mod2), $lab1 avg avgpre avgvalues pvalues pnote stub(lp2)":. lpdid_compare ($mod1) ($mod2), $lab1 avg avgpre avgvalues pvalues pnote stub(lp2)}{p_end}

{pstd}Normal-based intervals as bars at the 90 and 95 percent levels, with shading and the baseline line{p_end}
{phang2}{stata "lpdid_compare ($mod1) ($mod2), $lab1 cibars level(90 95) shade vline stub(lp3)":. lpdid_compare ($mod1) ($mod2), $lab1 cibars level(90 95) shade vline stub(lp3)}{p_end}

{pstd}Faster: {cmd:fast} suppresses the graphs of {cmd:lpdid}; only the joint graph is drawn{p_end}
{phang2}{stata "lpdid_compare ($mod1) ($mod2), $lab1 fast stub(lpf)":. lpdid_compare ($mod1) ($mod2), $lab1 fast stub(lpf)}{p_end}

{pstd}Change only the graph, without estimating again: the stored results of the first example are plotted with the average lines and shading,
and only {cmd:pre1} to {cmd:pre3} and {cmd:tau0} to {cmd:tau5}{p_end}
{phang2}{stata "lpdid_compare, redraw avg avgpre shade showpre(3) showpost(5)":. lpdid_compare, redraw avg avgpre shade showpre(3) showpost(5)}{p_end}

{pstd}For black-and-white print: black and gray, a dashed series and dotted average lines for model 2, and hollow triangles as its markers{p_end}
{phang2}{stata `"lpdid_compare, redraw avg color1("0 0 0") color2("150 150 150") lpattern2(dash) avglpattern2(dot) msymbol2(Th) name(lp_bw, replace)"':. lpdid_compare, redraw avg color1("0 0 0") color2("150 150 150") lpattern2(dash) avglpattern2(dot) msymbol2(Th) name(lp_bw, replace)}{p_end}

{pstd}Switch to the stored results of model 2 of the first example{p_end}
{phang2}{stata "estimates restore lp_m2":. estimates restore lp_m2}{p_end}


{marker results}{...}
{title:Stored results}

{pstd}{cmd:lpdid_compare} stores the following in {cmd:r()}:{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:r(est1)}, {cmd:r(est2)}}names of the stored estimates of model 1 and model 2{p_end}
{synopt:{cmd:r(graph1)}, {cmd:r(graph2)}}names of the graphs of {cmd:lpdid} (if drawn){p_end}
{synopt:{cmd:r(level)}}confidence level(s) of normal-based intervals{p_end}
{p2colreset}{...}

{pstd}The results of model 1 are active in {cmd:e()}; both models are stored with {helpb estimates store}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}Requires Stata 16 or newer. The estimation command {cmd:lpdid} must be installed. It may require further packages, as documented by its authors.{p_end}

{pstd}The coefficients, windows and pooled estimates are read from {cmd:e(results)}, {cmd:e(pre_window)}, {cmd:e(post_window)} and {cmd:e(pooled_results)} of each model, as in {helpb lpdid_plot}.
{cmd:pre1} is the omitted baseline and is plotted as zero.
The joint test of the pre-treatment coefficients is only reported if {cmd:lpdid} was run with {opt pretrend_test}.{p_end}

{pstd}This is a beta version. Please check the plotted values against the output of {cmd:lpdid}.{p_end}


{title:Author}

{pstd}Jerg Gutmann{break}
{browse "https://github.com/jerggutmann/stata-tools"}{p_end}

{pstd}License: MIT, see {browse "https://github.com/jerggutmann/stata-tools/blob/main/LICENSE":LICENSE} in the repository.{p_end}

{title:Support and updates}

{pstd}Please report problems and suggestions at
{browse "https://github.com/jerggutmann/stata-tools/issues"}.
Run {cmd:ado update lpdid_compare, update} to get the latest version.{p_end}

{title:Also see}

{psee}
Help: {help lpdid} (if installed), {help lpdid_plot} (if installed), {help dcdh_compare} (if installed), {help estimates_store}, {help twoway_options}, {help graph_export}{p_end}
