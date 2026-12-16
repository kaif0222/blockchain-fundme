// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


contract FundMe {
    
    address public immutable i_owner;

    
    mapping(address => uint256) public addressToAmountFunded;

    
    address[] public funders;

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    error FundMe__NotOwner();
    error FundMe__ZeroContribution();
    error FundMe__WithdrawFailed();

    constructor() {
        i_owner = msg.sender;
    }

   
    function fund() public payable {
        if (msg.value == 0) revert FundMe__ZeroContribution();


        if (addressToAmountFunded[msg.sender] == 0) {
            funders.push(msg.sender);
        }
        addressToAmountFunded[msg.sender] += msg.value;

        emit Funded(msg.sender, msg.value);
    }


    function withdraw() public {
        if (msg.sender != i_owner) revert FundMe__NotOwner();

        // Reset every funder's recorded amount, then clear the list.
        for (uint256 i = 0; i < funders.length; i++) {
            addressToAmountFunded[funders[i]] = 0;
        }
        funders = new address[](0);

        // Send the entire balance to the owner.
        uint256 amount = address(this).balance;
        (bool success,) = payable(i_owner).call{value: amount}("");
        if (!success) revert FundMe__WithdrawFailed();

        emit Withdrawn(i_owner, amount);
    }


    function getFundersCount() public view returns (uint256) {
        return funders.length;
    }

    // If someone sends ETH directly to the contract address (no function
    // call), receive() runs and treats it as a contribution.
    receive() external payable {
        fund();
    }

    // If someone calls a function that does not exist (with ETH attached),
    // fallback() runs and also treats it as a contribution.
    fallback() external payable {
        fund();
    }
}
