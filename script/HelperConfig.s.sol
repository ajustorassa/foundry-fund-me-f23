// SPDX-License-Identifier: MIT

// We can create a Mock contract so we can test locally - create our own fake price feed

// 1. Deploy mocks when we are on a local anvil chain
// 2. Keep track of contract addresses across different chains
// Sepolia ETH/USD Different Address
// Mainnet ETH/USD Different Address

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    // If we are on a local anvil chain, we deploy mocks
    // Otherwise, grab the existing address from the live network

    NetworkConfig public activeNetworkConfig;

    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8; // these are magic numbers, we don't want that, so we make them constants

    struct NetworkConfig { // We create types with structs
        address priceFeed; // ETH/USD price feed address
    }

    constructor() {
        // here we get the chain ids https://chainlist.org/chain/11155111
        if (block.chainid == 11155111) { // chains current id, every network has their own chain id
            activeNetworkConfig = getSepoliaEthConfig();
        }
        else if (block.chainid == 1) {
            activeNetworkConfig = getMainnetEthConfig();
        }
        else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    // we have to use memory because we are returning a struct, special type object
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory){ // pure = does not read or modify or interact with the blockchain state
        // price feed address
        NetworkConfig memory sepoliaConfig = NetworkConfig({priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306}); // ETH/USD Sepolia testnet
        return sepoliaConfig;
    }

    // we have to use memory because we are returning a struct, special type object
    function getMainnetEthConfig() public pure returns (NetworkConfig memory){ // pure = does not read or modify or interact with the blockchain state
        // price feed address
        NetworkConfig memory ethConfig = NetworkConfig({priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419}); // ETH/USD Mainnet
        return ethConfig;
    }

    // we have to use memory because we are returning a struct, special type object
    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory){ // NO PURE = because we gonna use vm.Broadcast() = interact with blockchain state
        
        // If we've already deployed one, we don't wat to deploy a new one
        if (activeNetworkConfig.priceFeed != address(0)){ // address(0) = represents a null or empty
            return activeNetworkConfig;
        }

        // 1. Deploy the mocks
        // 2. Return the mock addresses
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        // price feed address
        NetworkConfig memory anvilConfig = NetworkConfig({priceFeed: address(mockPriceFeed)});
        
        return anvilConfig;
    }
}