//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

// // what we can do to work with address outside our system?
// // 1. unit: -Testing a specific part of our code
// // 2. integration: -Testing how multiple contracts work together/ how our code works with other parts of our code
// // 3. forked mainnet: -Testing how our code works with live mainnet data
// // 4. staging: -Deploying and testing on a testnet that mimics mainnet as closely as possible

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("User");
    uint256 constant SEND_VALUE = 10e18;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;

//  function setUp() external{
function setUp() external {
    DeployFundMe deployFundMe = new DeployFundMe();
    fundMe = deployFundMe.run();
    vm.deal(USER, STARTING_BALANCE);
}

 function testMinimumDollarISFive() public {
   assertEq(fundMe.MINIMUM_USD(),5e18);  
 }
 function testOwnerIsMsgSender() public {
    console.log("Owner is:", fundMe.getOwner());
    console.log("Msg.sender is:", msg.sender);
   //  assertEq(fundMe.i_owner(), address(this));
   assertEq(fundMe.getOwner(), msg.sender);
 }
 
 function testFundFailWithoutEnoughEth() public {
  vm.expectRevert();
  fundMe.fund();  
 }

 function testFundUpdatedDataStructure() public {
  vm.prank(USER);
  fundMe.fund{value: SEND_VALUE}();
  uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
  assertEq(amountFunded, SEND_VALUE); 
 }
 modifier funded (){
  vm.prank(USER);
  fundMe.fund{value: SEND_VALUE}();
  assert(address(fundMe).balance > 0);
  _;
 }
 
  function testWithdrawFromMultipleFunders() public funded{
    uint160 numberOfFunders = 10;
    uint160 startingFunderIndex = 1;
    for(uint160 i = startingFunderIndex; i < numberOfFunders; i++){
      hoax(address(i), SEND_VALUE);
      fundMe.fund{value: SEND_VALUE}();
    }

    uint256 startingOwnerBalance = fundMe.getOwner().balance;
    uint256 startingFundMeBalance = address(fundMe).balance;

    //ACT
    // uint256 gasStart = gasleft();
    // vm.txGasPrice(GAS_PRICE);
    vm.startPrank(fundMe.getOwner());
    fundMe.withdraw();
    // vm.stopPrank();
    // uint256 gasEnd = gasleft();
    // uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
    // console.log(gasUsed);

    //ASSERT
    uint256 endingOwnerBalance = fundMe.getOwner().balance;
    uint256 endingFundMeBalance = address(fundMe).balance;
    assertEq(endingOwnerBalance, startingOwnerBalance + startingFundMeBalance);
    assertEq(endingFundMeBalance, 0);

  }

    function testWithdrawFromMultipleFundersCheaper() public funded{
    uint160 numberOfFunders = 10;
    uint160 startingFunderIndex = 1;
    for(uint160 i = startingFunderIndex; i < numberOfFunders; i++){
      hoax(address(i), SEND_VALUE);
      fundMe.fund{value: SEND_VALUE}();
    }

    uint256 startingOwnerBalance = fundMe.getOwner().balance;
    uint256 startingFundMeBalance = address(fundMe).balance;

    //ACT
    // uint256 gasStart = gasleft();
    // vm.txGasPrice(GAS_PRICE);
    vm.startPrank(fundMe.getOwner());
    fundMe.cheaperWithdraw();
    // vm.stopPrank();
    // uint256 gasEnd = gasleft();
    // uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
    // console.log(gasUsed);

    //ASSERT
    uint256 endingOwnerBalance = fundMe.getOwner().balance;
    uint256 endingFundMeBalance = address(fundMe).balance;
    assertEq(endingOwnerBalance, startingOwnerBalance + startingFundMeBalance);
    assertEq(endingFundMeBalance, 0);

  }
}