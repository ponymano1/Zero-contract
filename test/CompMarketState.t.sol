// SPDX-License-Identifier: BSD-3-Clause
pragma solidity ^0.8.10;

import "forge-std/Test.sol";
import "../src/Comptroller.sol";
import "../src/ComptrollerStorage.sol";
import "../src/ExponentialNoError.sol";

contract ComptrollerHarness is Comptroller {
    function getCompSupplyState(address cToken) external view returns (uint216 index, uint40 blockNum) {
        CompMarketState memory state = compSupplyState[cToken];
        return (state.index, state.block);
    }

    function getCompBorrowState(address cToken) external view returns (uint216 index, uint40 blockNum) {
        CompMarketState memory state = compBorrowState[cToken];
        return (state.index, state.block);
    }

    function setCompSupplyState(address cToken, uint216 index, uint40 blockNum) external {
        compSupplyState[cToken] = CompMarketState({index: index, block: blockNum});
    }

    function setCompBorrowState(address cToken, uint216 index, uint40 blockNum) external {
        compBorrowState[cToken] = CompMarketState({index: index, block: blockNum});
    }
}

contract ExponentialHarness is ExponentialNoError {
    function callSafe40(uint n) public pure returns (uint40) {
        return safe40(n, "exceeds 40 bits");
    }

    function callSafe216(uint n) public pure returns (uint216) {
        return safe216(n, "exceeds 216 bits");
    }
}

contract CompMarketStateTest is Test {
    uint internal constant SECONDS_PER_YEAR = 31536000;
    ExponentialHarness harness;
    ComptrollerHarness comptroller;

    function setUp() public {
        harness = new ExponentialHarness();
        comptroller = new ComptrollerHarness();
    }

    function testSafe40ForYear30000() public view {
        uint40 result = harness.callSafe40(30000 * SECONDS_PER_YEAR);
        assertEq(result, 30000 * SECONDS_PER_YEAR);
    }


    function testSafe40CurrentTimestamp() public view {
        uint40 result = harness.callSafe40(block.timestamp);
        assertEq(result, uint40(block.timestamp));
    }

    function testSafe40Overflow() public {
        uint tooLarge = uint(type(uint40).max) + 1;
        vm.expectRevert("exceeds 40 bits");
        harness.callSafe40(tooLarge);
        
    }

    function testSafe216ValidValue() public view {
        uint216 result = harness.callSafe216(1e36);
        assertEq(result, 1e36);
    }

    function testSafe216Overflow() public {
        uint tooLarge = uint(type(uint216).max) + 1;
        vm.expectRevert("exceeds 216 bits");
        harness.callSafe216(tooLarge);
        
    }

    function testCompInitialIndexFitsUint216() public pure {
        uint216 compInitialIndex = 1e36;
        assertLt(compInitialIndex, type(uint216).max);
    }


    function testSetAndGetCompSupplyStateWithLargeYearAndIndex() public {
        address mockToken = address(0x123);
        uint216 testIndex = 1e36 * 1e20;
        uint40 testBlock = harness.callSafe40(30000 * SECONDS_PER_YEAR);

        comptroller.setCompSupplyState(mockToken, testIndex, testBlock);

        (uint216 index, uint40 blockNum) = comptroller.getCompSupplyState(mockToken);
        assertEq(index, testIndex);
        assertEq(blockNum, testBlock);
    }


    function testCompMarketStateWithMaxValues() public {
        address mockToken = address(0x789);
        uint216 maxIndex = type(uint216).max;
        uint40 maxBlock = type(uint40).max;

        comptroller.setCompSupplyState(mockToken, maxIndex, maxBlock);

        (uint216 index, uint40 blockNum) = comptroller.getCompSupplyState(mockToken);
        assertEq(index, maxIndex);
        assertEq(blockNum, maxBlock);
    }

    function testFuzzSafe40(uint256 value) public {
        if (value <= type(uint40).max) {
            uint40 result = harness.callSafe40(value);
            assertEq(result, uint40(value));
        } else {
            vm.expectRevert("exceeds 40 bits");
            harness.callSafe40(value);
        }
    }

    function testFuzzSafe216(uint256 value) public {
        if (value <= type(uint216).max) {
            uint216 result = harness.callSafe216(value);
            assertEq(result, uint216(value));
        } else {
            vm.expectRevert("exceeds 216 bits");
            harness.callSafe216(value);
        }
    }

    function testFuzzCompMarketState(uint216 index, uint40 blockNum) public {
        address mockToken = address(0xabc);
        comptroller.setCompSupplyState(mockToken, index, blockNum);

        (uint216 storedIndex, uint40 storedBlock) = comptroller.getCompSupplyState(mockToken);
        assertEq(storedIndex, index);
        assertEq(storedBlock, blockNum);
    }
}
