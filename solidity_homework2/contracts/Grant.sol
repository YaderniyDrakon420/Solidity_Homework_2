// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract EducationGrant {

    address public owner;

    address public student;

    uint256 public grantAmount;

    bool public completed;

    bool public paid;

    constructor(address _student) {
        owner = msg.sender;
        student = _student;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyStudent() {
        require(msg.sender == student, "Only student");
        _;
    }

    event FundsDeposited(uint256 amount);
    event EducationCompleted();
    event GrantPaid(uint256 amount);
    event GrantFrozen();

    function deposit() public payable onlyOwner {
        grantAmount += msg.value;

        emit FundsDeposited(msg.value);
    }

    function confirmEducation() public onlyOwner {
        completed = true;

        emit EducationCompleted();
    }

    function withdrawGrant() public onlyStudent {
        require(completed, "Education not completed");
        require(!paid, "Grant already paid");
        require(address(this).balance >= grantAmount, "Not enough funds");

        paid = true;

        (bool success, ) = payable(student).call{value: grantAmount}("");

        require(success, "Transfer failed");

        emit GrantPaid(grantAmount);
    }

    function freezeGrant() public onlyOwner {
        completed = false;

        emit GrantFrozen();
    }
}