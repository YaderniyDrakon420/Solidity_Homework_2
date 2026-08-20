// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract EmergencyFund {

    address public owner;

    uint256 public requiredApprovals;

    mapping(address => bool) public participants;

    address[] public participantList;

    struct Request {
        address payable recipient;
        uint256 amount;
        string reason;
        uint256 approvals;
        bool paid;
    }

    Request[] public requests;

    mapping(uint256 => mapping(address => bool)) public approved;

    event ParticipantAdded(address participant);
    event FundsDeposited(address participant, uint256 amount);
    event RequestCreated(uint256 requestId, address recipient, uint256 amount, string reason);
    event RequestApproved(uint256 requestId, address participant);
    event EmergencyPayment(uint256 requestId, address recipient, uint256 amount);

    constructor(uint256 _requiredApprovals) {
        owner = msg.sender;
        requiredApprovals = _requiredApprovals;

        participants[msg.sender] = true;
        participantList.push(msg.sender);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyParticipant() {
        require(participants[msg.sender], "Only participant");
        _;
    }

    function addParticipant(address participant) public onlyOwner {
        require(!participants[participant], "Already participant");

        participants[participant] = true;
        participantList.push(participant);

        emit ParticipantAdded(participant);
    }

    function deposit() public payable onlyParticipant {
        require(msg.value > 0, "Amount must be greater than zero");

        emit FundsDeposited(msg.sender, msg.value);
    }

    function createRequest(
        address payable recipient,
        uint256 amount,
        string memory reason
    ) public onlyOwner {

        require(
            keccak256(bytes(reason)) == keccak256(bytes("Medical treatment")) ||
            keccak256(bytes(reason)) == keccak256(bytes("Emergency assistance")),
            "Invalid reason"
        );

        require(amount <= address(this).balance, "Not enough funds");

        requests.push(
            Request(
                recipient,
                amount,
                reason,
                0,
                false
            )
        );

        emit RequestCreated(
            requests.length - 1,
            recipient,
            amount,
            reason
        );
    }

    function approveRequest(uint256 requestId) public onlyParticipant {

        require(requestId < requests.length, "Invalid request");

        require(
            !approved[requestId][msg.sender],
            "Already approved"
        );

        require(
            !requests[requestId].paid,
            "Already paid"
        );

        approved[requestId][msg.sender] = true;
        requests[requestId].approvals++;

        emit RequestApproved(requestId, msg.sender);

        if (requests[requestId].approvals >= requiredApprovals) {
            payRequest(requestId);
        }
    }

    function payRequest(uint256 requestId) internal {

        require(!requests[requestId].paid, "Already paid");

        requests[requestId].paid = true;

        (bool success, ) = requests[requestId].recipient.call{
            value: requests[requestId].amount
        }("");

        require(success, "Transfer failed");

        emit EmergencyPayment(
            requestId,
            requests[requestId].recipient,
            requests[requestId].amount
        );
    }

    receive() external payable {}
}