// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

library ArrayLibrary {
    function find(uint[] memory array, uint value)
        internal
        pure
        returns (bool)
    {
        for (uint i = 0; i < array.length; i++) {
            if (array[i] == value) {
                return true;
            }
        }

        return false;
    }

    function sort(uint[] memory array)
        internal
        pure
        returns (uint[] memory)
    {
        for (uint i = 0; i < array.length; i++) {
            for (uint j = 0; j < array.length - 1; j++) {
                if (array[j] > array[j + 1]) {
                    uint temp = array[j];
                    array[j] = array[j + 1];
                    array[j + 1] = temp;
                }
            }
        }

        return array;
    }

    function remove(uint[] memory array, uint index)
        internal
        pure
        returns (uint[] memory)
    {
        require(index < array.length, "Invalid index");

        uint[] memory newArray = new uint[](array.length - 1);

        uint j = 0;

        for (uint i = 0; i < array.length; i++) {
            if (i != index) {
                newArray[j] = array[i];
                j++;
            }
        }

        return newArray;
    }
}