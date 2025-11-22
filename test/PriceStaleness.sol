// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/VulnerablePriceConsumer.sol";
import "../src/MockOracle.sol";

contract PriceStalenessTest is Test {
    VulnerablePriceConsumer consumer;
    MockOracle oracle;

    function setUp() public {
        consumer = new VulnerablePriceConsumer();
        oracle = new MockOracle();
    }

    function test_StalePricePasses() public {
        oracle.setPrice(999e8);
        // Wrap block to simulate time passage
        vm.warp(block.timestamp + 1 days);
        // Assert timestamp is past the oracle last price timestamp
        assertGt(block.timestamp, oracle.timestamp());
        // Set a stale price
        // Oracle timestamp ought to be stale but this contract does not check it and it returns stale price anyway
        uint256 price = consumer.getLatestPrice(oracle);

        emit log_named_uint("Returned Price (should be rejected if staleness was checked checked):", price);
        // Vulnerability: contract accepts price even if stale!
        assertTrue(price > 0, "Stale price accepted!");
    }
}
