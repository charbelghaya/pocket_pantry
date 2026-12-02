# PocketPantry

**Name:** Charbel Ghaya
**Student ID:** 202400075
**Course:** GIN528 – Mobile Programming, Final Exam Part 1

PocketPantry records the food you have at home and shows what expires soon.

## My personal rules (from ID 202400075)

| Rule | Calculation | Result |
|---|---|---|
| A. Soon threshold | Last digit is 5 | **2 days** |
| B. Sort order | Second-to-last digit is 7 (odd) | **By name** A-Z; same name: fewest days left first |
| C. Extra field | 2+0+2+4+0+0+0+7+5 = 20; 20 ÷ 3 = 6 remainder 2 | **Quantity and unit** (whole number > 0, unit pcs / kg / L) |

Status: `daysLeft < 0` Expired, `0..2` Soon, `> 2` OK.

## Framework

Flutter, because one Dart codebase builds the Android app, and it has built-in
testing and a simple widget system.

## How to run

    flutter pub get
    flutter run

## How to run the tests

    flutter test

## Screenshots

| Empty list | List (Expired, Soon, OK) |
|---|---|
| <img src="screenshots/empty.jpeg" width="250"> | <img src="screenshots/list.jpeg" width="250"> |

| Add form | Form with errors |
|---|---|
| <img src="screenshots/form.jpeg" width="250"> | <img src="screenshots/form_errors.jpeg" width="250"> |

| Detail | Delete dialog |
|---|---|
| <img src="screenshots/detail.jpeg" width="250"> | <img src="screenshots/delete_dialog.jpeg" width="250"> |

## One thing I would improve

## One thing I would improve

Add a search box and status filter chips (All, Expired, Soon, OK) above the
list on the main screen. The search box would show only the items whose name
contains the typed text, and the chips would show only the items with the
chosen status. Both would only change what is displayed: the sort rule (by
name A-Z, same name: fewest days left first) and the status rule stay the same.