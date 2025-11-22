// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MockOracle.sol";

contract VulnerablePriceConsumer {
    function getLatestPrice(AggregatorV3Interface oracle) public view returns (uint256) {
        (, int256 price,,,) = oracle.latestRoundData();
        require(price > 0, "Bad price");
        return uint256(price); // No staleness check!
    }
}
