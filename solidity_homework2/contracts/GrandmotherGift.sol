// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract GrandmotherGift {
    struct Grandchild {
        address wallet;
        uint256 birthday;
        bool received;
    }

    Grandchild[] public grandchildren;

    uint256 public giftAmount;
    address public grandmother;

    constructor() {
        grandmother = msg.sender;
    }

    function addGrandchild(
        address wallet,
        uint256 birthday
    ) public {
        require(msg.sender == grandmother, "Only grandmother");

        grandchildren.push(
            Grandchild(wallet, birthday, false)
        );
    }

    receive() external payable {
        require(grandchildren.length > 0, "No grandchildren");

        giftAmount = address(this).balance / grandchildren.length;
    }

    function withdraw() public {
        uint256 index = findGrandchild(msg.sender);

        require(
            block.timestamp >= grandchildren[index].birthday,
            "Birthday has not arrived"
        );

        require(
            !grandchildren[index].received,
            "Gift already received"
        );

        grandchildren[index].received = true;

        (bool success, ) = payable(msg.sender).call{value: giftAmount}("");
        require(success, "Transfer failed");
    }

    function findGrandchild(address wallet)
        internal
        view
        returns (uint256)
    {
        for (uint256 i = 0; i < grandchildren.length; i++) {
            if (grandchildren[i].wallet == wallet) {
                return i;
            }
        }

        revert("Grandchild not found");
    }
}