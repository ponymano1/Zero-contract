# Zero Contract

## Issues Fixed

### Issue 1: Excessive Maximum Borrow Rate

**File affected:** `CTokenInterfaces.sol`

**Description:**
The `borrowRateMaxMantissa` was set to `0.0005e16` (5e12), representing 0.0005% per block. This value was designed for L1 Ethereum with ~12 second block times. However, with interest now accruing every second instead of every block, this upper bound effectively allows for a 12x higher borrowing rate than intended.

**Fix:**
Adjusted `borrowRateMaxMantissa` from `0.0005e16` to `0.00004166e16` (4.166e11) to account for the change from 12-second block intervals to 1-second intervals. This maintains the same effective annual rate cap.

**Add Test File:**
Added `BorrowRateMax.t.sol`

### Issue 2: May Not Be Futureproof

**Files affected:** `Comptroller.sol`, `ComptrollerG7.sol`, `ComptrollerStorage.sol`, `ExponentialNoError.sol`

**Description:**
The Zoro Protocol uses block.timestamp instead of block.number.
However, there is a check in the Comptroller._initializeMarket() function which casts the value returned by getBlockNumber() as uint32 and reverts if the value exceeds 32 bits.
The timestamp currently takes 31 bits, which means that the protocol may experience denial of service in the future when the timestamp exceeds a value that can be represented by a number less than 32 bits


**Fix:**
Upgraded storage types to extend protocol lifespan to year 36812:
- Changed `CompMarketState.block` from `uint32` to `uint40` (supports timestamps up to 2^40 - 1)
- Changed `CompMarketState.index` from `uint224` to `uint216` (maintains 256-bit storage slot packing)
- Added `safe40()` and `safe216()` validation functions
- Modified the code related to CompMarketState. 

**Test File:**
Added `CompMarketState.t.sol` with unit tests and fuzz tests
