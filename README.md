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
