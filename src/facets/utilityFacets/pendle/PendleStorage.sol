// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library PendleStorage {
    bytes32 internal constant PENDLE_STORAGE_POSITION =
        keccak256("pendle.v2.storage");

    struct Layout {
        address router;
    }

    function layout() internal pure returns (Layout storage l) {
        bytes32 position = PENDLE_STORAGE_POSITION;
        assembly {
            l.slot := position
        }
    }
}
