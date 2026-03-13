// SPDX-License-Identifier: BSD-3-Clause
pragma solidity ^0.8.10;

import "forge-std/Test.sol";
import "../src/CTokenInterfaces.sol";

// Test harness to expose internal constant
contract CTokenStorageHarness is CTokenStorage {
    function getBorrowRateMaxMantissa() public pure returns (uint) {
        return borrowRateMaxMantissa;
    }
}

contract BorrowRateMaxTest is Test {
    uint internal constant SECONDS_PER_YEAR = 31536000;
    CTokenStorageHarness harness;

    function setUp() public {
        harness = new CTokenStorageHarness();
    }

    function testBorrowRateMaxMantissaValue() public {
        uint borrowRateMax = harness.getBorrowRateMaxMantissa();
        assertEq(
            borrowRateMax,
            0.00004166e16,
            "Borrow rate max should be 0.00004166e16"
        );
    }

    function testAnnualizedBorrowRateMax() public {
        uint borrowRateMax = harness.getBorrowRateMaxMantissa();
        uint annualizedRate = borrowRateMax * SECONDS_PER_YEAR;

        // Expected: ~1314% APR (4.166e11 * 31536000 ≈ 1.314e19)
        // In mantissa terms (1e18 = 100%), this is 13.14e18
        assertApproxEqRel(
            annualizedRate,
            13.14e18,
            0.01e18,
            "Annualized rate should be ~1314%"
        );
    }

    function testBorrowRateNotExcessive() public {
        uint borrowRateMax = harness.getBorrowRateMaxMantissa();
        assertLt(
            borrowRateMax,
            0.0005e16,
            "Borrow rate should be less than old value"
        );
    }

    function testAnnualizedRateConsistencyBeforeAndAfter() public {
        // Old: 0.0005e16 per block, 12s per block
        uint oldRatePerBlock = 0.0005e16;
        uint blockTime = 12;
        uint blocksPerYear = SECONDS_PER_YEAR / blockTime;
        uint oldAnnualizedRate = oldRatePerBlock * blocksPerYear;

        // New: per second accrual
        uint newRatePerSecond = harness.getBorrowRateMaxMantissa();
        uint newAnnualizedRate = newRatePerSecond * SECONDS_PER_YEAR;

        // Both should yield the same annualized rate
        assertApproxEqRel(
            newAnnualizedRate,
            oldAnnualizedRate,
            0.01e18,
            "Annualized rates should match before and after"
        );
    }
}
