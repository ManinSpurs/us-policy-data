* Overnight camping reservations, FY 2022 to FY 2025
* Data from Recreation.gov, RIDB historical reservations (May 2026 update).
* https://ridb.recreation.gov/download
* Put the four original ZIP files in 01_raw. Run do clean_camping.do in the parent folder.

version 19.0
preserve
capture mkdir "03_data"

* If a checksum stops the script, check the year and ZIP against the May 2026 release.
checksum "01_raw/reservations2022.zip"
if r(checksum) != 3334992409 exit 459
checksum "01_raw/reservations2023.zip"
if r(checksum) != 4164837245 exit 459
checksum "01_raw/reservations2024.zip"
if r(checksum) != 1903422003 exit 459
checksum "01_raw/reservations2025.zip"
if r(checksum) != 1453854892 exit 459

* 1. Read one year at a time. The CSVs are too large for many laptops.
local home "`c(pwd)'"
tempfile work
mkdir "`work'"

forvalues yy = 22/25 {
    local year = 2000 + `yy'
    local csv "`work'/FY`yy' Historical Reservations Full.csv"
    cd "`work'"
    capture noisily unzipfile "`home'/01_raw/reservations`year'.zip"
    local rc = _rc
    cd "`home'"
    if `rc' != 0 exit `rc'

    * Row 1 has names. Only FY 2023 fits in nine blocks of one million rows.
    local blocks = 10
    if `year' == 2023 local blocks = 9
    forvalues b = 1/`blocks' {
        local first = 2 + (`b' - 1) * 1000000
        local last = `first' + 999999
        display "Reading FY `year', block `b' of `blocks'"
        import delimited using "`csv'", clear varnames(1) stringcols(_all) ///
            rowrange(`first':`last') colrange(1:32) encoding("UTF-8") bindquote(loose)
        generate long lineno = `first' + _n - 1
        generate byte overnight = inventorytype == "CAMPING" & usetype == "Overnight"
        generate byte irregular = inventorytype == "" | historicalreservationid == ""
        keep if overnight == 1 | irregular == 1
        keep lineno historicalreservationid ordernumber agency facilityid ///
            facilitylatitude facilitylongitude customerzip startdate orderdate ///
            nights overnight irregular
        compress
        save "`work'/block`b'.dta", replace
    }
    erase "`csv'"

    use "`work'/block1.dta", clear
    forvalues b = 2/`blocks' {
        append using "`work'/block`b'.dta"
    }
    forvalues b = 1/`blocks' {
        erase "`work'/block`b'.dta"
    }

    * 2. The fiscal year follows the scheduled stay. Order times are in UTC.
    generate int fy = `year'
    generate arrival_date = daily(substr(startdate, 1, 10), "YMD")
    generate order_date_utc = daily(substr(orderdate, 1, 10), "YMD")
    generate minute_utc = 60 * real(substr(orderdate, 12, 2)) + real(substr(orderdate, 15, 2))
    format arrival_date order_date_utc %td

    generate byte badtime = missing(arrival_date, order_date_utc)
    replace badtime = 1 if !inrange(minute_utc, 0, 1439) | substr(orderdate, -1, 1) != "Z"
    generate byte badkey = historicalreservationid == "" | ordernumber == ""
    generate byte wrongyear = !inrange(arrival_date, mdy(10, 1, fy - 1), mdy(9, 30, fy))
    generate byte problem = irregular | badtime | badkey | wrongyear

    * Save the rows to review separately. The row position can shift at blank lines.
    compress
    save "`work'/screen.dta", replace
    keep if problem == 1
    keep lineno overnight irregular badtime badkey wrongyear fy
    order lineno overnight irregular badtime badkey wrongyear fy
    sort lineno
    save "03_data/line_review`yy'.dta", replace

    use "`work'/screen.dta", clear
    erase "`work'/screen.dta"
    keep if overnight == 1 & problem == 0
    generate double lon = real(facilitylongitude)
    generate double lat = real(facilitylatitude)
    generate int nights_reported = real(word(nights, 1))
    generate str10 zipcode = strtrim(customerzip) if strlen(strtrim(customerzip)) <= 10
    generate byte nozip = strtrim(customerzip) == ""
    keep fy agency facilityid arrival_date order_date_utc minute_utc historicalreservationid ///
        ordernumber lineno lon lat nights_reported zipcode nozip
    compress
    save "`work'/camp`yy'.dta"
}

* 3. An ID can repeat within a file or across years. Set aside every row in a tie.
local keys "historicalreservationid ordernumber lineno fy"
use `keys' using "`work'/camp22.dta", clear
forvalues yy = 23/25 {
    append using "`work'/camp`yy'.dta", keep(`keys')
}
isid fy lineno
bysort historicalreservationid (fy): generate byte repeated_id = _N > 1
by historicalreservationid: generate byte across_id = fy[1] != fy[_N]
bysort ordernumber (fy): generate byte repeated_order = _N > 1
by ordernumber: generate byte across_order = fy[1] != fy[_N]
keep if repeated_id == 1 | repeated_order == 1
assert _N == 9402
order historicalreservationid ordernumber lineno fy
sort fy lineno
save "03_data/repeated_rows.dta", replace
keep fy lineno
save "`work'/exclude.dta"

* 4. Write one file per year. Keep unusual booking dates and flag them.
forvalues yy = 22/25 {
    use "`work'/camp`yy'.dta", clear
    merge 1:1 fy lineno using "`work'/exclude.dta", keep(master) nogen
    isid ordernumber
    isid historicalreservationid
    generate arrival_month = mofd(arrival_date)
    format arrival_month %tm
    generate days_ahead_utc = arrival_date - order_date_utc
    generate byte negative_gap = days_ahead_utc < 0
    generate byte missing_point = missing(lat, lon) | lat == 0 | lon == 0
    generate byte zip5 = strlen(zipcode) == 5
    forvalues digit = 1/5 {
        replace zip5 = 0 if !inrange(substr(zipcode, `digit', 1), "0", "9")
    }

    label variable lineno "Position within the import blocks"
    label variable arrival_date "Scheduled start date"
    label variable order_date_utc "Order date in UTC"
    label variable minute_utc "Minutes after midnight UTC"
    label variable nights_reported "First number in the nights field"
    label variable zipcode "Trimmed postal code, omitted if longer than 10 characters"
    label variable nozip "Source postal code was blank"
    label variable zip5 "Five digits, geographic validity unknown"
    label variable days_ahead_utc "Scheduled start minus UTC order date"
    label variable negative_gap "Order date falls after scheduled start"
    label variable missing_point "Missing or zero latitude or longitude"

    order fy agency facilityid arrival_date order_date_utc minute_utc ///
        historicalreservationid ordernumber lineno lon lat nights_reported zipcode nozip
    sort lineno
    compress
    save "03_data/orders20`yy'.dta", replace
    erase "`work'/camp`yy'.dta"

    * A reservation may cover several visitors. Count each order once.
    generate long orders = 1
    collapse (sum) orders zip5_count=zip5 missing_zip=nozip ///
        missing_location=missing_point after_start=negative_gap, ///
        by(fy agency facilityid arrival_month)
    save "`work'/monthly`yy'.dta"
}

* 5. A month without a record is left out. Its actual count is unknown.
use "`work'/monthly22.dta", clear
forvalues yy = 23/25 {
    append using "`work'/monthly`yy'.dta"
}
sort fy agency facilityid arrival_month
isid fy agency facilityid arrival_month, missok
assert _N == 93878
summarize orders, meanonly
assert r(sum) == 16430345
label variable orders "Overnight orders with unique identifiers"
label variable zip5_count "Orders with a five-digit ZIP code"
label variable missing_zip "Orders with a blank postal code"
label variable missing_location "Orders with missing or zero coordinates"
label variable after_start "Orders dated after the scheduled start"
compress
save "03_data/camping_months.dta", replace
restore

* Remove the temporary files made by this run.
forvalues yy = 22/25 {
    erase "`work'/monthly`yy'.dta"
}
erase "`work'/exclude.dta"
rmdir "`work'"
