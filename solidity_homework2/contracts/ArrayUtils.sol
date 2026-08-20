// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./ArrayLibrary.sol";

contract ArrayUtils {
    using ArrayLibrary for uint[];

    uint[] public numbers;

    function setArray(uint[] memory _numbers) public {
        numbers = _numbers;
    }

    function find(uint value) public view returns (bool) {
        return numbers.find(value);
    }

    function sort() public view returns (uint[] memory) {
        return numbers.sort();
    }

    function remove(uint index) public view returns (uint[] memory) {
        return numbers.remove(index);
    }
}