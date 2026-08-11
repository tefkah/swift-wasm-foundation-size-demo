# Swift WASM Binary Size: FoundationEssentials vs Foundation

Compares WASM output sizes when using `FoundationEssentials` vs `Foundation` in Swift.

## Targets

| Target             | Import                 | Code                                  |
| ------------------ | ---------------------- | ------------------------------------- |
| `hello-essentials` | `FoundationEssentials` | `print("Hello, World!")`              |
| `hello-foundation` | `Foundation`           | `print("Hello, World!")`              |
| `usage-essentials` | `FoundationEssentials` | JSONEncoder, UUID, Date, URL, ISO8601 |
| `usage-foundation` | `Foundation`           | JSONEncoder, UUID, Date, URL, ISO8601 |

## Results (Swift 6.3.3, release)

### Raw release build

| Target             | Size     |
| ------------------ | -------- |
| `hello-essentials` | 6.75 MB  |
| `hello-foundation` | 6.75 MB  |
| `usage-essentials` | 16.05 MB |
| `usage-foundation` | 57.31 MB |

### After `wasm-opt -Oz` + strip (deployment size)

| Target             | Size     |
| ------------------ | -------- |
| `hello-essentials` | 3.16 MB  |
| `hello-foundation` | 3.16 MB  |
| `usage-essentials` | 7.40 MB  |
| `usage-foundation` | 43.60 MB |

## What Foundation pulls in

The 43 MB minimum size for Foundation comes almost entirely from ICU (International Components for Unicode) data tables embedded as `.rodata`:

| Section            | FoundationEssentials | Foundation |
| ------------------ | -------------------- | ---------- |
| CODE (executable)  | 9.8 MB               | 14.9 MB    |
| DATA (.rodata)     | 1.6 MB               | 35.3 MB    |
| name (debug names) | 3.9 MB               | 6.1 MB     |

The 35 MB `.rodata` blob is ICU data: Unicode tables, locale rules, timezone definitions, collation orderings, and calendar data required by `FoundationInternationalization`. The linker cannot dead-code-eliminate data sections, i don't think.

Top contributors by symbol count:

- `FoundationInternationalization` (2838 symbols): calendars, locales, formatters
- `DateV.FoundationInternationalization` (2189): locale-aware date formatting
- `_RegexParser` / Unicode properties (~500): full Unicode property tables
- `NSRegularExpression`, `NSKeyedUnarchiver`: ObjC compatibility layers

## Prerequisites

- Swift 6.3.3 (swift.org open-source toolchain, not Xcode's)
- WASM SDK: `swift sdk install swift-6.3.3-RELEASE_wasm`
- `wasm-opt` (optional, for optimized sizes): `brew install binaryen`
- `TOOLCHAINS` must point to the swift.org toolchain (Xcode lacks the WASM backend)

## Build

```
./build.sh
```

Or manually:

```
export TOOLCHAINS=org.swift.633202606251a
swift build --swift-sdk swift-6.3.3-RELEASE_wasm -c release
```
