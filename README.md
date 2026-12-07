# OpenFIGI SWIFT

**Financial Instrument Global Identifier** is an open data standard defined by the financial industry to consistently identify financial instruments regardless of asset class.
This library wraps OpenFIGI mapping and search requests in Swift with `AsyncThrowingStream`, automatic batching, rate limiting, per-task error handling.

## Usage

```swift
import OpenFIGI

let tasks = [
	MappingTask(id: Identity("NL0010273215", type: .ISIN), exchange: .mic("XAMS"), currency: "EUR", securityType2: "Common Stock"),
	MappingTask(id: Identity("US4592001014", type: .ISIN), exchange: .mic("XNYS")),
]

// one Response per task, in the order of the tasks
for try await response in Service.mapping(tasks: tasks).perform(apiKey: key) {
	let task = response.request as! MappingTask
	switch response.result {

	// [Payload]: figi, compositeFIGI, shareClassFIGI, ticker, exchCode, ...
	case .success(let matches):          
		print(task.id.value, matches.map(\.figi))

	// OpenFIGI had no match ("No identifier found.")
	case .failure(OpenFIGIError.notFound(let why)):   
		print(task.id.value, why)

	// task was rejected, for example "Invalid idValue format."
	case .failure(let error):            
		print(task.id.value, error)
	}
}
```

`Service.search(tasks:)` works the same way with `QueryTask`; it yields one `Response` per page of results and follows
`next` by itself.

- **Limits.** The tasks are sent in requests of 10 (100 with an API key) and paced to OpenFIGI's limits: mapping 25
  requests a minute without a key, 250 with one; search 5 and 20. HTTP 429 is answered by waiting `Retry-After` and asking
  again (`maxRetries`, 3 by default).
- **Errors.** One task failing (no match, an invalid value) is a `.failure` in its `Response`. The stream itself throws when
  a whole request cannot be answered: an HTTP error, an answer that does not decode, or fewer results than jobs.
- **Exchange.** `.mic` (ISO market identification code) and `.code` (OpenFIGI's exchange code) cannot be combined. OpenFIGI
  matches `micCode` against its own market segment MICs: `XNGS` finds NASDAQ Global Select listings, the operating MIC `XNAS`
  does not.
- **Share class and composite.** Every listing found carries its country's `compositeFIGI` and the global
  `shareClassFIGI`. A job without an exchange returns every listing (hundreds for a big share), so add `micCode` or
  `currency` when only some are wanted.
- **Testing.** `perform(transport:)` takes a `Transport`, so tests can answer without the network (see `Tests`).

## Asset model

### Equities
Equities get three levels of FIGI.
```
SHARE CLASS FIGI  (global — links same share class across all countries)
│  e.g. BBG001S5S399
│  "IBM" — same class, traded anywhere on earth
│
├── COMPOSITE FIGI  (country-level — aggregates all venues in one country)
│   │  e.g. BBG000BLNNH6  IBM US  (United States composite)
│   │       BBG000NP2W23  IBM LN  (UK composite)
│   │       BBG000K23JG0  IBM GR  (Germany composite)
│   │
│   ├── FIGI  (trading venue — one per exchange listing)
│   │       BBG000BLNQ16  IBM UN  (NYSE)
│   │       BBG000BLNP28  IBM UW  (NASDAQ)
│   │       ...
│   │
│   └── FIGI  (another venue in same country)
│           BBG000BLNR07  IBM UA  (AMEX)
│
└── COMPOSITE FIGI  (another country)
        BBG000HW8Q13  IBM* MM  (Mexico)
        └── FIGI  IBM MM venue-level
```

### Options
Equity Options get a FIGI at the Composite level and at the Trading Venue level. The same strike can be issued by multiple trading venues.
```
COMPOSITE FIGI  (strike/expiry identity — one per unique contract spec)
│  e.g. BBG002NBPJY9  "IBM US 01/18/14 C100 Equity"
│  represents the option contract across all venues that list it
│
├── FIGI  (trading venue — one per exchange that lists this strike)
│       BBG002NBPK03  IBM UA 01/18/14 C100  (AMEX venue)
│
└── FIGI  (another venue listing same strike)
        BBG002NBPK12  IBM UO 01/18/14 C100  (ISE venue)

NOTE: no Share Class FIGI for options
      shareClassFIGI = null  always
```

### Futures
For all asset classes other than equities and equity options, only one FIGI gets assigned per security. Generic Futures are assigned a FIGI. 
Each additional contract added (each expiration leg) gets its own FIGI.
```
SERIES FIGI  (generic future — the "chain" root / continuous contract)
│  e.g. BBG000S52WG7  IBM=4 OC  "IBM Generic future"
│  represents the rolling front-month generic

FIGI  (specific expiration leg — independent FIGI per contract)
│  e.g. BBG000T6GP65  CLZ02  Crude Oil Dec 2002
│       BBG000VKWPG2  CLZ12  Crude Oil Dec 2012
│  note: same base ticker CLZ2, differentiated by Expanded Year Symbol
│        after 11-month anniversary of last trade date

NOTE: compositeFIGI = null  (no composite level for futures)
      shareClassFIGI = null  (no share class level for futures)
```

### Forex
Spot foreign exchange (FX) pairs and currency crosses follow the single-FIGI rule for non-equity, non-option instruments: each tradable currency pair/convention receives a venue or market FIGI without a Share Class or Composite hierarchy.
- **Filtering:** Because spot FX is over-the-counter (OTC) and fragmented across liquidity venues and feeds, filter mapping/search tasks with `currency`, `securityType` / `securityType2` (such as FX / currency types), or `exchange` when narrowing results.

```
FIGI  (currency pair / market quote feed — single level per instrument)
│  e.g. EUR/USD or USD/JPY quote/market instrument
│       unique FIGI per pair and reporting/execution venue or feed
│
NOTE: compositeFIGI = null  (no country composite level for spot FX)
shareClassFIGI = null  (no share class level for FX)
```
