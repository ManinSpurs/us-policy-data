* Crime and drug policy spending in the General Social Survey
* Davern, Bautista, Freese, Herd and Morgan (2026). NORC at the University of Chicago.
* GSS 1972-2024, Release 3a. https://gss.norc.org/get-the-data/stata.html
* Put GSS_stata.zip in 01_raw. Run do clean_gss.do in the parent folder.

version 18.0
preserve
capture mkdir "03_data"

* 1. Open a temporary copy of the July 2026 release.
checksum "01_raw/GSS_stata.zip"
if r(checksum) != 1972622201 {
    display as error "Use the original GSS 1972-2024 Release 3a ZIP."
    exit 459
}
local home "`c(pwd)'"
tempfile work
mkdir "`work'"
cd "`work'"
capture noisily unzipfile "`home'/01_raw/GSS_stata.zip"
local rc = _rc
cd "`home'"
if `rc' != 0 exit `rc'

local folder "`work'/GSS_stata"
use year id form ballot age sex race educ adults mode wtssps wtssnrps vstrat vpsu ///
    natspac natspacy natenvir natenviy natheal nathealy natcity natcityy ///
    natcrime natcrimy natdrug natdrugy nateduc nateducy natrace natracey ///
    natarms natarmsy nataid nataidy natfare natfarey natmass natpark ///
    using "`folder'/gss7224_r3a.dta", clear
isid year id
assert _N == 75699

* 2. Keep forms X and Y on ballots A, B and C.
* NORC's Methodological Report 134 describes assignment errors in some households.
* This extract leaves out all interviews from the five affected years.
keep if inrange(year, 1988, 2024)
keep if inlist(form, 1, 2) & inlist(ballot, 1, 2, 3)
assert _N == 52306
drop if inlist(year, 2002, 2010, 2012, 2016, 2018)
assert _N == 40308

* 3. Read each answer from the form the person received.
generate byte Y = form == 2
generate byte recent = year >= 2021
generate crime = natcrime if form == 1
replace crime = natcrimy if form == 2
generate drug = natdrug if form == 1
replace drug = natdrugy if form == 2
assert missing(natcrime) & missing(natdrug) if form == 2
assert missing(natcrimy) & missing(natdrugy) if form == 1
foreach item in crime drug {
    assert inlist(`item', 1, 2, 3, .d, .i, .n, .s)
}
label values crime drug NATSPEND
label variable Y "1 = form Y, 0 = form X"
label variable recent "Survey year 2021 or later"
label variable crime "Crime or law enforcement spending"
label variable drug "Drug addiction or rehabilitation spending"

* 4. An answer of 1 means too little, 2 about right, and 3 too much.
* Missing responses keep their original codes in crime and drug.
egen cell = group(year ballot)
generate byte both = inrange(crime, 1, 3) & inrange(drug, 1, 3)
generate byte lowc = crime == 1
generate byte highc = crime == 3
generate byte lowd = drug == 1
generate byte highd = drug == 3
generate byte split = (lowc & highd) | (highc & lowd)
generate byte matchup = lowc & lowd
generate byte matchdn = highc & highd
label variable both "Two valid answers"
label variable lowc "Crime item, too little"
label variable highc "Crime item, too much"
label variable lowd "Drug item, too little"
label variable highd "Drug item, too much"
label variable split "One too little and one too much"
label variable matchup "Both too little"
label variable matchdn "Both too much"
assert split == 0 if both == 0

* 5. Keep the original demographics and flag groups for balance checks.
generate byte female = sex == 2
generate byte black = race == 2
generate byte nonwhite = race != 1 & !missing(race)
generate byte grad = educ >= 16 & !missing(educ)
generate byte senior = age >= 65 & !missing(age)
generate double age0 = age
replace age0 = 0 if missing(age)
label variable female "Recorded SEX code 2"
label variable black "Recorded RACE code 2"
label variable nonwhite "Nonmissing RACE code other than 1"
label variable grad "At least 16 years of education"
label variable senior "Age 65 or older"
label variable age0 "Age with zero for missing values"

assert !missing(vstrat, vpsu)
egen cluster = group(year vstrat vpsu)
label variable cell "Survey year and ballot"
label variable cluster "Survey year, sampling stratum and PSU"
order year id ballot form Y recent crime drug both split
sort year id
save "03_data/combined.dta", replace
restore

* Remove only the files extracted in this run.
erase "`folder'/gss7224_r3a.dta"
erase "`folder'/GSS 2024 - Whats New R3a.pdf"
erase "`folder'/GSS 2024 Codebook R3a.pdf"
erase "`folder'/GSS 2024 Release Variables R3a.pdf"
erase "`folder'/ReadMe.txt"
erase "`folder'/Release Notes 7224 R3a.pdf"
rmdir "`folder'"
rmdir "`work'"
