//SPDX-License-Identifier: MIT

//1.deploy mocks when we are on a local anvil chain
//2. keep track of contract address across different chains
//sepolia Eth/USD
//Mainnet ETH/USD
pragma solidity ^0.8.0;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    //if we are on a local anvil, we deploy mocks
    //Otherwise, grab the existing contract address from the live 
   
    NetworkConfig public activeNetworkConfig;

    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8;

    struct NetworkConfig {
        address priceFeed;
    }

    constructor(){
        if(block.chainid == 11155111){
            activeNetworkConfig = getSepoliaEthConfig();
        }else if(block.chainid == 1){
            activeNetworkConfig = getMainnrtETHConfig();
        }
        else{
            activeNetworkConfig = getAnvilConfig();
        }

    }

    function getSepoliaEthConfig() public view returns (NetworkConfig memory) {
        NetworkConfig memory SepoliaConfig = NetworkConfig({ priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306 });
        return SepoliaConfig;
    }

    function getMainnrtETHConfig() public   returns (NetworkConfig memory) {
        NetworkConfig memory ethConfig = NetworkConfig({ priceFeed: 0xc0053f3FBcCD593758258334Dfce24C2A9A673aD });
        return ethConfig;
    }

    function getAnvilConfig() public  returns (NetworkConfig memory) {
        //PricefeedAddress
        //Deploy the mocks
        //Return the mock address
        if(activeNetworkConfig.priceFeed != address(0)){
            return activeNetworkConfig;
        }
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig({ priceFeed: address(mockPriceFeed) });
        return anvilConfig;
    }

}
 