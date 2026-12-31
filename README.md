# snow-test-data

Fake laptop data for a ServiceNow PDI practice integration.
ServiceNow fetches `laptops.csv` from this repo on a schedule and updates the CMDB.

**All data here is fake. This repo is public. Never put real serials, names or company data here.**

## Flow

```
Edit laptops.csv on Mac -> git push -> GitHub raw URL
    -> ServiceNow Scheduled Import (HTTPS fetch)
    -> staging table u_test_laptop_import
    -> transform map "Mac to Computer" (coalesce on serial_number)
    -> cmdb_ci_computer
```

## Columns

| Column | ServiceNow field |
|---|---|
| name | Name |
| serial_number | Serial number (coalesce = match key) |
| manufacturer | Manufacturer |
| model | Model ID |
| os | Operating System |

Keep the header row exactly as is. If editing in Excel, save as **CSV UTF-8**.

## Raw URL

```
https://raw.githubusercontent.com/IrfanWolfiz/snow-test-data/main/laptops.csv
```

## ServiceNow setup (one time)

1. **Data source**: System Import Sets > Administration > Data Sources > Test Laptops
   - Type: File, Format: CSV, Header row: 1
   - File retrieval method: HTTPS
   - Server: `raw.githubusercontent.com`
   - File path: `/IrfanWolfiz/snow-test-data/main/laptops.csv`
   - Save, then Test Load 20 Records
2. **Transform map**: Mac to Computer (already built), source `u_test_laptop_import`, target `cmdb_ci_computer`, coalesce on serial number.
3. **Scheduled import**: System Import Sets > Administration > Scheduled Imports > New
   - Name: Fetch Laptops
   - Data source: Test Laptops
   - Run: Periodically, every 1 hour
   - Active: ticked
   - Save, then Execute Now

## Update cycle

```bash
# edit laptops.csv, then:
./push.sh "update laptop data"
```

Then in ServiceNow: Scheduled Imports > Fetch Laptops > Execute Now (or wait for the hourly run).
GitHub raw can cache up to ~5 minutes after a push.

## Behaviour

| Change in CSV | Result in ServiceNow |
|---|---|
| New row | New computer record (inserted) |
| Edit a value | Same record updated |
| No change | Ignored |
| Delete a row | Record stays (not deleted) |
| Change serial number | New record created |
