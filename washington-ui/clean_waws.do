* Unemployment insurance claims in Tacoma, Washington
* U.S. Department of Labor, January 2015. Washington Alternative Work Search experiment.
* https://www.dol.gov/agencies/oasp/evaluation/data-repo/jobsearch-jobmatch-data
* Put puf-lachowska.zip in 01_raw. Run do clean_waws.do in the parent folder.

version 18.0
preserve
capture mkdir "03_data"

* 1. Extract the public file in a temporary folder.
checksum "01_raw/puf-lachowska.zip"
if r(checksum) != 3734962912 {
    display as error "Use the original puf-lachowska.zip from the Department of Labor."
    exit 459
}
local home "`c(pwd)'"
tempfile work
mkdir "`work'"
cd "`work'"
capture noisily unzipfile "`home'/01_raw/puf-lachowska.zip"
local rc = _rc
cd "`home'"
if `rc' != 0 exit `rc'

use "`work'/puf-lachowska/pud.dta", clear
erase "`work'/puf-lachowska/pud.dta"
rmdir "`work'/puf-lachowska"
rmdir "`work'"
isid pid
assert _N == 7059
assert inlist(group, 1, 2, 3)

* 2. The appendix uses year and week, even though the source label says YYQ.
* For example, 8640 means week 40 of 1986.
assert inrange(bys, 8627, 8653) | inrange(bys, 8701, 8735)
generate int claim_year = 1900 + floor(bys / 100)
generate byte claim_week = mod(bys, 100)
generate byte study_window = inrange(bys, 8640, 8718)
label variable claim_year "Year the benefit year began"
label variable claim_week "Week the benefit year began"
label variable study_window "Week 40 of 1986 through week 18 of 1987"
sort pid
save "03_data/waws_claims.dta", replace

* 3. Use the window in Lachowska, Meral and Woodbury, appendix pp. 57-60.
* Earlier wage histories are incomplete. The assignment rule changed later.
keep if study_window == 1
assert _N == 4218
keep pid group bys claim_year claim_week earnyr? hrsyr? earnyrpos?

* Year 0 is the benefit year. Turn the ten columns per measure into ten rows per person.
reshape long earnyr hrsyr earnyrpos, i(pid) j(relative_year)
rename earnyr earnings
rename hrsyr hours
rename earnyrpos positive
label variable relative_year "Benefit year (0) and the next nine years (1 to 9)"
label variable earnings "Annual earnings as reported"
label variable hours "Annual hours as reported"
label variable positive "Source indicator for positive earnings"

isid pid relative_year
assert inrange(relative_year, 0, 9)
bysort pid: assert _N == 10
order pid relative_year group bys claim_year claim_week earnings hours positive
sort pid relative_year
save "03_data/waws_years.dta", replace
restore
