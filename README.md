# BTC Things

A collection of Bitcoin-related data visualization tools built with Astro.

## Tools

Twelve static pages, live at **https://afa7789.github.io/btc-hub/**.

The shell (nav, layout, copy) is prerendered HTML. Most charts are client-side vanilla
JS and need JavaScript enabled, with three deliberate exceptions: `/dca` and
`/how-much-i-fucked-up` compute a default scenario at build time so they show real
numbers with JS off, and `/rainbow` is inline SVG that never needs JS at all. A banner
tells the visitor when a page is showing its prerendered default.

### `/` — Home

Opens on "Right now": six numbers computed at build time from the site's own
datasets (no JS, no API), each linking to the page that explains it: the last
bitcoin close and its distance from the high, sats per dollar, how far through the
halving cycle we are (`nextHalvingMs()` in `src/utils/prerender.ts`, shared with
`/halving`), the rainbow band, bitcoin priced in gold, and the dollar in reais
(PTAX). Six on purpose, so the grid closes 3x2 or 2x3 with no orphan card. Below,
the index lists every page as a terminal-style row grouped as Charts, Tools and
Guides, then the source repositories. A scrolling price ticker (`Ticker.astro`)
pulls the top 10 coins plus gold (`tether-gold`) from CoinGecko, caches the payload
in `localStorage` for 2 minutes, and serves stale data on a failed fetch.

### `/sem-melhores` — SEM MELHORES

Top 100 cryptocurrency browser, live from the CoinGecko API. The only tool written in
TypeScript (`src/scripts/sem-melhores/script.ts`); the rest are plain JS. Has name
search, a per-coin detail modal, a PT/EN language toggle, and its own theme button
(it hides the global one). Stablecoins and staked derivatives (stETH and friends) are
filtered out via `public/datasets/sem-melhores/blacklist.json` — that filtering is the
point of the name. Fully network-dependent: no CoinGecko, no list.

### `/all-the-money` — ALL THE MONEY IN THE WORLD

Block visualization of global wealth where **one block = $100 billion USD**. Reads the
curated `public/datasets/all-the-money/data.json`, which carries `excludeFromTotal`
rules so aggregates are not double-counted (gold is not summed on top of commodities).
`public/scripts/all-the-money/script.js` lays each item out as a 40-column grid of
squares, so height alone compares values, grouped by category under its description
(after Visual Capitalist's money visualization). Colour carries meaning only: bitcoin,
ether, gold, fiat money and debt use the site's series tokens, everything else is
neutral grey, all on the fixed dark chart canvas. Supports filtering, sorting, a flat
mode, a compare mode and JSON export.

### `/dca` — DCA CALCULATOR

Dollar cost averaging simulator. Pick an asset (BTC, ETH, XMR, gold, silver), an
amount per buy, a frequency and a date range; it walks the matching historical CSV in
`/datasets/` and simulates buy by buy. The `ASSETS` map in
`public/scripts/dca/dca.js` knows each CSV's shape (`crypto`:
`Start,End,Open,High,Low,Close` vs `commodity`: `Price,Close,High,Low,Open,Volume`)
and per-asset precision (8 decimals for BTC, 4 for a troy ounce). Outputs total
invested, accumulated quantity, average price, current value, P/L, and the full
transaction table. Runs offline once the CSV is fetched.

### `/dolarizacao` — DOLARIZAÇÃO

The one page in Portuguese (`<html lang="pt-BR">`), because its subject — the
real, the CDI, IOF — only exists for people living in Brazil. It turns Gabriel
Duarte's (Era de Ouro) gradual dollarization spreadsheet into a planner, then
backtests the same method on what actually happened: PTAX and daily CDI from
the Central Bank (`brl.csv`, 1999 onward, the start of the floating rate). Three
uses of the same money are valued on the same day — all at once, in monthly
lots with the rest earning CDI, or never converting — for one chosen window and
for every monthly start in the series, drawn as one bar per start. The target
can be the dollar or bitcoin. The calculation lives once, in
`src/utils/dolarizacao.ts`, and both the build (default scenario, works with JS
off) and the page script import it, so the prerender and the live result cannot
drift apart the way `/dca`'s two copies once did.

### `/debase` — DEBASE

The heaviest page. Compares BTC/ETH/XMR/gold/silver **adjusted for inflation** (CPI-U)
to show real purchasing-power performance rather than nominal dollars. Uses D3 v7 from
the CDN plus three helpers in `public/scripts/debase/`: `dataset_manager.js` (loads the
CSVs and **caches them in IndexedDB** through `idb`, exposing `iterateRange` /
`getDataRange` so the full series never has to sit in memory), `chart_draw.js` for the
brutalist rendering, and the `import_from_*.js` fetchers. Marks the Bitcoin halvings
from `/datasets/halvings.txt` and shows inflation-adjusted ATHs.
`daily_cpi_inflation.csv` is the denominator for everything on the page.

Under the "Crypto Priced in Gold" chart, a build-time table splits bitcoin in
ounces of gold halving to halving: each cycle's peak, the low after it, the drop
and how much each peak cleared the last (`src/utils/btcgold.ts`). Two readings
follow from those numbers, both computed from the CSVs: Gabriel Duarte's (Era
de Ouro) November 2025 bear call and the shrinking peaks, against higher lows
and shrinking drops.

### `/halving` — HALVING

The supply schedule on its own page, split out of `/debase` because it answers a
different question: not "what did money do" but "where are we in the cycle". Plots
every halving from `/datasets/halvings.txt` against price, and states the current
500-day window with its open and close dates. The copy argues both sides — why the
schedule is read as a reason to buy, and why that reading can fail — instead of
presenting the cycle as a forecast.

The page also draws Bitcoin's 4-year polar cycle, after Sebastián Serrano's
chart at polar.sserrano.com. One clockwise turn is four years of calendar time,
with 1 January of every year divisible by four at three o'clock; distance from
the centre is the daily close on a log scale, and the line's colour marks
progress from one halving (0%) to the next (100%). Rings mark the halvings,
small dots the all-time-high closes, a large dot the latest close, with days
since the high, drawdown and the 1-month, 1-year and 4-year changes above it.
It is inline SVG computed at build time in `src/utils/polar.ts`, so it renders
without JavaScript. The copy says how to read it, then argues the other side:
four turns is a small sample, a log scale shrinks large drawdowns, and the
angle lines up with the halvings only because they come about every four years.

### `/rainbow` — RAINBOW

Bitcoin against blockchaincenter.net's Dynamic Rainbow Chart, recomputed at build
time in `src/utils/rainbow.ts` on our own series. Method and constants are read from
their chart code, not their prose: a cycle low is a close with no lower close within
180 rows either side; the lows dated 2012-01-01 to 2032-12-31 are fitted by least
squares as log10(price) = slope · log10(days since 2009-01-03) + intercept. That
line is the top of "Basically a Fire Sale"; each band above is 1.3× the one below,
nine bands up to 1.3^8 × the line, with their names and colours. The x-axis runs
2012 to the end of 2032, so the bands project past the last close. On the current
dataset: slope 5.8992, intercept −17.5159, R² 0.966 over 8 lows. Run on the
reference's own series, the same code returns their 5.6715 / −16.6773 / 97.14%. Our
bands sit about 9–15% above theirs in 2028–2032 because their series has $111.60 on
2014-02-21 (Mt. Gox's collapse) where ours has $574, which adds a 2014 low to their
fit.

The plot is inline SVG, so it works with JavaScript disabled. Band labels carry
their own colour and the "right now" verdict puts the band colour in a swatch, so
the colour-to-band mapping survives both themes. Fills are solid and the price line
has a canvas-coloured casing, so the line stays visible over the yellow bands.

### `/big-mac` — BIG MAC INDEX

How many satoshis a Big Mac costs over time. Dual-axis D3 chart: the Big Mac price in
USD on the left (linear, drawn with `curveStepAfter` because the price only moves in
discrete steps) and the cost in satoshis on the right (**log scale**, since it has
fallen by orders of magnitude). Source is `/datasets/satsukashii/prices.json`, derived
from The Economist's official Big Mac Index dataset by `scripts/compute-satsukashii.ts`,
which pairs each Big Mac USD price with that day's bitcoin close.

### `/bitcoin-core` — BITCOIN CORE

The odd one out: no dataset, no chart. A guide to building Bitcoin Core from
source and running a node — cloning, the macOS build with Berkeley DB for legacy
support, pruning, and both wallet formats (legacy dump/export versus descriptor
wallets, where the old key-export commands simply do not work). Every other page
here assumes you already run a node; this one covers that step.

The commands are checked literal against the source text after each build, since
a mangled character is a broken command in someone's terminal. They live in the
page frontmatter rather than inline because JSX would read `{` and `$` as
interpolation.

### `/off-ramp` — OFF-RAMP

The other guide: no dataset, no chart, no commands. A transcription of Eric's
summary on off-ramping crypto in high-tax countries without a straight exchange
sale — structured P2P (Peer, p2p.me), crypto credit cards, crypto-backed loans,
the Telegram exchanger market, and Colossus Pay. Every tax claim stays
attributed to him; the page reports his take, it does not give tax advice.
A closing section, marked as ours, links services grouped by use: P2P (Peer,
RoboSats via its GitHub, since no source confirmed its domain), gift cards and
travel (Bitrefill, Cake Pay, Piggy Cards, Travala), merchant payments (Flexa,
CipherPay, BTCPay Server), cards (KAST), crypto payroll (Zebec, Opolis) and
on-chain companies (MetaLeX). The list lives as data in the page frontmatter.
Before it, also marked as ours, "Where the tax line sits" gives HelloSafe's
January 2025 snapshot of crypto capital-gains rates by country (via Visual
Capitalist) and the Brazilian rules: the R$35,000 monthly exemption the Receita
states, and MP 1.303/2025, which would have ended it and lapsed in October 2025.

### `/how-much-i-fucked-up` — HOW MUCH I FUCKED UP

The regret calculator: "if I had put $X into BTC on date Y, what would I have today?"
Reads the historical Bitcoin CSV for the entry price and hits CoinGecko's
`simple/price` for the current one, caching that response in **IndexedDB** (an
`apiCache` store) to stay under the rate limit. Shows how much BTC the money would have
bought, what it is worth now, and the multiple. The only tool that mixes local history
with a live quote.

## Local Development

Using Bun (recommended):
```bash
bun install
bun run dev
```

Or with npm:
```bash
npm install
npm run dev
```

## Build

```bash
bun run build
bun run preview  # preview production build
```

## Updating Data

`bash scripts/update.sh` is the single entry point. It refreshes every dataset that
*can* be refreshed automatically, then prints a summary table and fails loudly if
anything came back stale.

```bash
bash scripts/update.sh                 # fetch everything, summarise, enforce freshness
bash scripts/update.sh --summary-only  # read-only: print the table, touch nothing
bash scripts/update.sh --no-fail-stale # report staleness without a non-zero exit
bash scripts/update.sh --max-age-days 7  # tighten the gate for every dataset

bash update-and-rebuild.sh             # update + rebuild the site
bash update-and-rebuild.sh --deploy    # update + rebuild + deploy
```

Exit codes: `0` clean, `1` an updater failed, `2` a dataset is stale or missing,
`3` both.

### Daily cron

`script.sh` is the scheduled run: `scripts/update.sh` (one 60s retry, because the
Central Bank SGS answers a transient 502 now and then), `bun run build` as the
gate, then commit + push `public/datasets` so the Pages workflow republishes the
homepage and `/debase`. An updater failure aborts before git, so a bad fetch never
reaches `main`.

```
17 6 * * * /Users/afa/Developer/arthur/outros/bitcoin_things_site/new_site_here/script.sh >> /Users/afa/Developer/arthur/outros/bitcoin_things_site/new_site_here/cron-update.log 2>&1
```

Output lands in `cron-update.log` (gitignored, like every `*.log`). Nothing to
publish is a clean exit, not an error.

### What updates what

Every updater is TypeScript and runs under Bun (or `npx tsx` as a fallback). There is
no Python and no Docker in the update path any more.

| Dataset | Updated by | Used by |
| --- | --- | --- |
| `CPI_U.csv` | `update-cpi.ts` (BLS API) | `/debase` |
| `daily_cpi_inflation.csv` | `update-cpi.ts`, which calls `generate-daily-cpi.ts` to interpolate the monthly CPI into a daily series | `/debase` |
| `gold.csv`, `silver.csv` | `update-metals.ts` (Yahoo Finance) | `/debase`, `/dca` |
| `brl.csv` | `update-brl.ts` (Central Bank SGS series 1, PTAX sell, and 12, daily CDI) | `/dolarizacao` |
| `bitcoin_*.csv`, `ethereum_*.csv`, `monero_*.csv` | `update-crypto.ts` (Kraken OHLC) | `/debase`, `/dca`, `/rainbow`, `/how-much-i-fucked-up` |
| `satsukashii/big-mac-source-data-v2.csv` | `update-bigmac.ts` (The Economist's published Big Mac Index) | source for the next row |
| `satsukashii/prices.json` | `compute-satsukashii.ts`, derived from the Big Mac CSV plus the bitcoin CSV | `/satsukashii` |

`update.sh` runs the four fetchers in parallel and then runs `compute-satsukashii.ts`
serially, because the derived JSON needs both of its inputs to have landed first.

### What is NOT automated

#### Refreshing `all-the-money/data.json`

Those figures come from annual reports, not APIs, so the refresh is a web search
with a script guarding the write:

```bash
node scripts/update-all-the-money.mjs --dry-run              # lists every live figure + a search query
node scripts/update-all-the-money.mjs --apply f.json --dry-run   # preview what would change
node scripts/update-all-the-money.mjs --apply f.json          # write
node scripts/update-all-the-money.mjs --fix-endpoints         # null out broken API endpoints
```

`--apply` takes `[{id, valueBillions, lastUpdated, sourceUrl}]` and writes an item
**only** when `lastUpdated` is strictly newer than what is stored. When no newer
source exists the old value is kept untouched — that is the rule, not a fallback.

These are never touched by `scripts/update.sh`. The summary table still lists them, so
they stay visible, but they are exempt from the freshness gate.

| Dataset | Why | How to refresh |
| --- | --- | --- |
| `sem-melhores/blacklist.json` | Hand-curated judgement call — which coins count as stablecoins or staked derivatives. No upstream feed to pull. | Edit the JSON by hand. |
| `all-the-money/data.json` | Curated aggregate of global wealth figures with hand-written `excludeFromTotal` rules; sources are reports, not APIs. | `bun run scripts/update-all-the-money.mjs`, then review the diff by hand. |
| `M2SL.csv` | One-off FRED export; nothing in the repo fetches it. | Re-download the M2SL series from FRED. |
| `halvings.txt` | Static — the halving schedule is fixed by the protocol. | Never. |

### The freshness gate

After the fetch, `update.sh` reads the newest date out of each dataset (the max date
column for the CSVs, `biggest_date` / `metadata.lastUpdated` for the JSONs) and fails
if an automated dataset is older than its allowed window. The default is 30 days;
per-dataset windows account for the upstream release cadence — crypto and metals are
held to a few days, monthly CPI to 75 (a month is dated to its first day and only
replaced ~72 days later, when the next one is published), and the Big Mac index
publishes only twice a year. This exists because a silently failing updater used to look exactly like a
successful run.

### Prerequisites for data updates

- Bun (recommended) or Node.js 20+ with `npx tsx`
- Network access (BLS, Yahoo Finance, Kraken, The Economist's GitHub)

## Deploy to GitHub Pages

Live URL: **https://afa7789.github.io/btc-hub/**

Pushing to `main` runs `.github/workflows/deploy.yml`, which builds with bun and
publishes `dist/` through `actions/deploy-pages`. Nothing is committed to a
`gh-pages` branch.

### The base path — read this before changing any URL

The site is a *project* Pages site, so it is served from `/btc-hub/`, not from
the root of the domain. `astro.config.mjs` therefore sets `base: "/btc-hub"`,
and **every absolute path in the codebase has to be prefixed with it**. A single
missed path is a 404 in production and a chart that never draws.

The prefix comes from two places, depending on whether the file passes through
the bundler:

| Where the code lives | How to build a URL |
| --- | --- |
| `.astro`, `.ts` (bundled) | `withBase("/datasets/gold.csv")` from `src/utils/base.ts` |
| `public/scripts/*.js` (served literally) | `window.__BASE__` / `window.withBase(...)`, published by `BaseLayout.astro` in `<head>` |

`public/` files never see `import.meta.env.BASE_URL` — they are copied byte for
byte into `dist/`. That is why `BaseLayout.astro` writes the prefix onto
`window` before any page script runs.

`src/components/Nav.astro` runs the same idea backwards: `stripBase()` removes
the prefix from `Astro.url.pathname` before comparing it with the hrefs in
`src/data/routes.ts`, otherwise the active nav item goes dead in production and
only in production.

### Verifying the base path locally

`bun run preview` already serves under `/btc-hub/`, but the closest reproduction
of the real deploy is to stage the build under the prefix by hand:

```bash
bun run build
rm -rf dist-pages && mkdir -p dist-pages && cp -R dist dist-pages/btc-hub
python3 -m http.server 8110 --directory dist-pages
# then open http://127.0.0.1:8110/btc-hub/
```

Walk every route with the devtools network tab open. **Zero 404 responses** is
the acceptance criterion — that is the number that catches a forgotten dataset
path.

### `.nojekyll`

`public/.nojekyll` is copied to `dist/.nojekyll` on every build. Without it,
GitHub Pages runs the artifact through Jekyll, which silently drops directories
whose name starts with an underscore — and `build.assets` is `_assets/`, so the
whole site would load without CSS or JS.

### First-deploy setup (already done)

Pages is enabled with **Source: GitHub Actions**, the first run is green, and the
site answers 200 on every route. Nothing here needs repeating — later pushes to
`main` deploy on their own, with no DNS, `CNAME` or personal access token.

Recorded because the failure is silent and confusing if it ever recurs: the first
deploy did not happen simply because the workflow file had never been pushed. The
Actions tab showed no runs at all, which reads like a broken workflow but actually
means the remote had no workflow to run. If Pages ever looks stuck again, check
`git rev-list --count origin/main..HEAD` before debugging the YAML.

## Architecture

- **Astro 5** static site generator, `output: "static"` — `bun run build` emits plain
  HTML into `dist/`. There is no server runtime; `dist/` is the whole site,
  published as-is by GitHub Pages.
- **No UI framework.** Astro ships zero framework JS; each page carries its own vanilla
  script, either inlined with `is:inline` or served from `public/scripts/`.
- **D3.js v7** (CDN) for the `/debase`, `/halving` and `/big-mac` charts. `/rainbow`
  uses no charting library — its SVG is generated at build time.
- **IndexedDB** (via `idb`) for CSV and API caching on the heavier pages;
  `localStorage` for the ticker and the theme preference.
- **`public/datasets/`** holds every CSV and JSON the pages read at runtime.
- **TypeScript scripts** in `scripts/`, run with Bun, for all data fetching.
- **GitHub Pages** for serving, from `.github/workflows/deploy.yml` on push to `main`.

The standalone folders in the parent directory (`all_the_money_in_the_world/`,
`SemMelhores/`, `debase/`, `dca_btc_brutalist/`, `satsukashii/`) are the original
prototypes; this Astro site is their consolidation.
