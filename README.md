# Restaurant Operations System

![Reservation scheduling in Prolog and ingredient planning in Haskell](docs/cover.png)

How can a restaurant seat every group with limited staff, and when should it order ingredients for a given service date? This team project explores those questions through logic programming and functional programming.

**German University in Cairo · Concepts of Programming Languages · Spring 2026**

## Plan reservations with Prolog

The [scheduler](prolog/restaurant.pl) uses backtracking to assign each group a table that fits its size and requested time. It checks table availability and per-shift staffing limits as it builds a schedule. Orders and recipes determine which ingredients each day requires.

Run the examples from the repository root with SWI-Prolog 9.2.9 and GHC 9.6.6, the versions used for the checks below.

```sh
swipl -q -s prolog/demo.pl -g demo -t halt
```

The demo writes or replaces `reservations.csv` and `shopping.csv` in the current directory. Compare them with the [reservation schedule](examples/reservations.csv) and [ingredient list](examples/shopping.csv). With one staff member on February 15, the scheduler seats one group in each shift and moves the other two groups to February 16.

For a larger example, start a fresh session with `swipl -s prolog/restaurant.pl` and enter these queries.

```prolog
consult('prolog/public.pl').
once(schedule_all_reservations([day(2,3),day(4,3)], Schedule)).
```

## Plan supplies with Haskell

The [Haskell module](haskell/Restaurant.hs) breaks recipes into ingredients, subtracts lead times and combines quantities and costs by delivery date. It also computes dish popularity and totals nested expense categories.

```sh
ghci haskell/Restaurant.hs
```

In GHCi, try the following expressions.

```haskell
let supplies = summarizeAllDeliveries [(15,Feb,2026)]
supplies
calculateTotalExpenses (getDeliveryExpenses supplies)
mostPopularDish ["soup","cake","cake"]
```

| Delivery date | Ingredients | Total |
| --- | --- | ---: |
| January 26, 2026 | Rice | 1.20 |
| February 14, 2026 | Eggs and flour | 2.50 |

The two modules use separate course datasets. Haskell reads its own shopping list. It does not import the Prolog CSV files. Ingredient names must exist in the price and lead-time table.

## Run the checks

```sh
swipl -q -s tests/check.pl -g check -t halt
ghc -ihaskell tests/Check.hs -e main
```

The checks cover scheduling, insufficient staffing, ingredient counts, date boundaries, recipe expansion, expense totals and dish popularity. The Prolog generator avoids double bookings. Its separate verification mode checks only a subset of the constraints, so use the generator for new schedules.

## Project notes

The repository combines the team's implementation with the course data definitions and knowledge bases. The demo, generated CSV examples and smoke tests were added for this edition. Keep the source private under the course's team-sharing rules.
