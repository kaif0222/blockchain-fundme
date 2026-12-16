// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundMeTest is Test {
    FundMe public fundMe;
    address public owner = makeAddr("owner");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    function setUp() public {
        // Deploy as `owner`, so owner is the contract owner.
        vm.prank(owner);
        fundMe = new FundMe();

        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.i_owner(), owner);
    }

    /// fund() records the amount for the sender and holds the ETH.
    function testFundRecordsContribution() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();

        assertEq(fundMe.addressToAmountFunded(alice), 1 ether);
        assertEq(address(fundMe).balance, 1 ether);
        assertEq(fundMe.getFundersCount(), 1);
        assertEq(fundMe.funders(0), alice);
    }

    /// Funding twice adds up, but the funder appears in the list once.
    function testFundTwiceNoDuplicateFunder() public {
        vm.startPrank(alice);
        fundMe.fund{value: 1 ether}();
        fundMe.fund{value: 2 ether}();
        vm.stopPrank();

        assertEq(fundMe.addressToAmountFunded(alice), 3 ether);
        assertEq(fundMe.getFundersCount(), 1);
    }

    /// Two different funders are both recorded.
    function testMultipleFunders() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        vm.prank(bob);
        fundMe.fund{value: 0.5 ether}();

        assertEq(fundMe.getFundersCount(), 2);
        assertEq(address(fundMe).balance, 1.5 ether);
    }


}
