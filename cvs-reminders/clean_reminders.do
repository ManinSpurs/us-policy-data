* CVS text reminders and vaccination records
* Behavior Change for Good, OSF Files.zip, version 1 (April 2024). https://osf.io/t45d9/
* Milkman et al. (2024). https://doi.org/10.1038/s41586-024-07591-x
* Extract the ZIP into 01_raw/read. Run do clean_reminders.do in the project folder.

version 18.0
preserve
capture mkdir "03_data"

* 1. Check that each study ID occurs once. Keep only its row position.
local file "01_raw/read/Data/Clean/megastudy_clean.dta"
checksum "`file'"
if r(checksum) != 2785425913 {
    display as error "Use megastudy_clean.dta from version 1 of OSF Files.zip."
    exit 459
}
use de_id Control Waiting Lyft Planning Transmission Pharmacist Recommendation ///
    Holidays Misinformation day_dum1 day_dum2 day_dum3 ///
    booster_outcome_30 booster_outcome_90 flu_outcome_30 using "`file'", clear
assert _N == 3662548
isid de_id
drop de_id
* Every remaining field is a yes or no indicator.
foreach x of varlist _all {
    assert inlist(`x', 0, 1)
}
generate long source_row = _n

* 2. Each person has one group and one start date, including the control group.
assert Control + Waiting + Lyft + Planning + Transmission + Pharmacist + ///
    Recommendation + Holidays + Misinformation == 1
assert day_dum1 + day_dum2 + day_dum3 == 1

generate arm = 0 if Control == 1
replace arm = 1 if Waiting == 1
replace arm = 2 if Lyft == 1
replace arm = 3 if Planning == 1
replace arm = 4 if Transmission == 1
replace arm = 5 if Pharmacist == 1
replace arm = 6 if Recommendation == 1
replace arm = 7 if Holidays == 1
replace arm = 8 if Misinformation == 1
label define arm_names 0 "Holdout" 1 "Baseline message" 2 "Free ride" ///
    3 "Default plan" 4 "Infection rates" 5 "Pharmacy team" ///
    6 "CDC recommendation" 7 "Holidays" 8 "Misinformation resources"
label values arm arm_names

generate day = 1 if day_dum1 == 1
replace day = 2 if day_dum2 == 1
replace day = 3 if day_dum3 == 1
label define launch_dates 1 "3 Nov 2022" 2 "5 Nov 2022" 3 "8 Nov 2022"
label values day launch_dates
assert !inlist(arm, 7, 8) if day == 1

* 3. Flag differences between extracts. Keep both original values.
rename booster_outcome_30 booster30
rename booster_outcome_90 booster90
rename flu_outcome_30 flu30
generate window_flag = booster30 == 1 & booster90 == 0
count if window_flag == 1
assert r(N) == 105
label variable source_row "Row in this OSF release"
label variable arm "Assigned study group"
label variable day "Assigned start date"
label variable booster30 "CVS bivalent COVID-19 booster record within 30 days"
label variable booster90 "CVS bivalent COVID-19 booster record within 90 days"
label variable flu30 "CVS flu vaccination record within 30 days"
label variable window_flag "Booster recorded at 30 days and absent at 90"
keep source_row arm day booster30 booster90 flu30 window_flag
order source_row arm day booster30 booster90 flu30 window_flag
sort source_row
compress
save "03_data/reminders.dta", replace

* 4. Count people in the 25 group and date combinations that occurred.
generate long people = 1
collapse (sum) people, by(day arm)
assert _N == 25
summarize people, meanonly
assert r(sum) == 3662548
label variable people "Number of participants"
sort day arm
save "03_data/assignment_counts.dta", replace
restore
