// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    // To deploy a script we always use function run()
    function run() external returns (FundMe){

        // Before startBroadcast -> Not a real transaction
        // HelperConfig before the broadcast, so we don't have to spend gas to deploy this on a real chain.
        HelperConfig helperConfig = new HelperConfig();
        address ethUsdPriceFeed = helperConfig.activeNetworkConfig();

        // After startBroadcast -> Real transaction
        vm.startBroadcast();
        // We can create a Mock contract so we can test locally - create our own fake price feed.
        // Now we can test our contract with all price feeds, we just to implement to chain id.
        FundMe fundMe = new FundMe(ethUsdPriceFeed);
        
        vm.stopBroadcast();
        return fundMe;
    }
}