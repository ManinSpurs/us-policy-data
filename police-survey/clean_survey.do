* How observers rated a police encounter, Study 2
* Paige Vaughn and Gregory Huber (2025). Yale Dataverse, V1.
* This script uses release 1.1 from January 2026.
* https://doi.org/10.60600/YU/OCEBTW
* Download the original Stata file to 01_raw. Run do clean_survey.do in the parent folder.

version 18.0
preserve
capture mkdir "03_data"

* 1. Start with the file prepared by the authors.
local file "01_raw/Study2data_publicdatafile_cleaned.dta"
checksum "`file'"
if r(checksum) != 2632401364 {
    display as error "Choose the original Stata file for Study 2 on Yale Dataverse."
    exit 459
}
use treat_arrest treat_officerwhite treat_weapon S2treat_demeanor ///
    s2_out_fairnessb4p s2_out_threat_vic s2_out_threat_cop ///
    out_threat_tociv_vig1 s2_out_expectedpun s2_out_fairnesspun ///
    out_fairness_pun_vic_vig2 s2_out_fairnesglob s2_out_preferpun ///
    using "`file'", clear
assert _N == 2147
generate source_row = _n

* 2. Each respondent saw one of 16 scenes, followed by an arrest or a ticket.
rename treat_officerwhite white_officer
rename treat_weapon bat
rename S2treat_demeanor exchange
rename treat_arrest arrest
assert inlist(white_officer, 0, 1)
assert inlist(bat, 0, 1)
assert inlist(exchange, 1, 2, 3, 4)
assert inlist(arrest, 0, 1)
egen scene = group(white_officer exchange bat)

* 3. Keep the original response scales and missing values.
rename s2_out_fairnessb4p before
rename s2_out_threat_vic threat_storms
rename s2_out_threat_cop threat_officer
rename out_threat_tociv_vig1 threat_parsons
rename s2_out_expectedpun expected
rename s2_out_fairnesspun action
rename out_fairness_pun_vic_vig2 storms
rename s2_out_fairnesglob overall
rename s2_out_preferpun preferred
foreach item in before action storms {
    assert inlist(`item', 1, 2, 3, 4, 5) | missing(`item')
}

* The same person rated the action first and the outcome for Storms second.
generate paired = !missing(action, storms)
count if paired == 1
assert r(N) == 2146
label variable source_row "Row in this public file"
label variable scene "Officer race, exchange and bat assignment"
label variable arrest "1 arrest and transport, 0 ticket and removal"
label variable before "Fairness to Parsons before the decision"
label variable action "Fairness of the officer's action"
label variable storms "Fairness of the outcome to Storms"
label variable paired "Both fairness ratings recorded"

order source_row scene white_officer exchange bat arrest
sort source_row
compress
save "03_data/police_survey.dta", replace
restore
