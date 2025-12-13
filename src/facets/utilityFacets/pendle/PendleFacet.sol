// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PendleBase} from "./PendleBase.sol";
import {PendleStorage} from "./PendleStorage.sol";
import {IPendleV2} from "./IPendleV2.sol";
import "@pendle/interfaces/IPAllActionTypeV3.sol";

contract PendleFacet is IPendleV2, PendleBase {
    modifier onlyOwner() {
        // TODO: wire this to your diamond’s ownership
        _;
    }

    function getPendleRouter() external view override returns (address) {
        return _pendleLayout().router;
    }

    function setPendleRouter(address router)
        external
        override
        onlyOwner
    {
        require(router != address(0), "Pendle: zero address");
        _pendleLayout().router = router;
    }

    function swapExactTokenForPt(
        address receiver,
        address market,
        uint256 minPtOut,
        ApproxParams calldata guessPtOut,
        TokenInput calldata input,
        LimitOrderData calldata limit
    )
        external
        payable
        override
        onlyOwner
        returns (uint256 netPtOut, uint256 netSyFee, uint256 netSyInterm)
    {
        return _swapExactTokenForPt(
            receiver,
            market,
            minPtOut,
            guessPtOut,
            input,
            limit
        );
    }

    function swapExactPtForToken(
        address receiver,
        address market,
        uint256 exactPtIn,
        TokenOutput calldata output,
        LimitOrderData calldata limit
    )
        external
        override
        onlyOwner
        returns (uint256 netTokenOut, uint256 netSyFee, uint256 netSyInterm)
    {
        return _swapExactPtForToken(
            receiver,
            market,
            exactPtIn,
            output,
            limit
        );
    }

    function addLiquiditySingleToken(
        address receiver,
        address market,
        uint256 minLpOut,
        ApproxParams calldata guessPtReceivedFromSy,
        TokenInput calldata input,
        LimitOrderData calldata limit
    )
        external
        payable
        override
        onlyOwner
        returns (uint256 netLpOut, uint256 netSyFee, uint256 netSyInterm)
    {
        return _addLiquiditySingleToken(
            receiver,
            market,
            minLpOut,
            guessPtReceivedFromSy,
            input,
            limit
        );
    }

    function removeLiquiditySingleToken(
        address receiver,
        address market,
        uint256 netLpToRemove,
        TokenOutput calldata output,
        LimitOrderData calldata limit
    )
        external
        override
        onlyOwner
        returns (uint256 netTokenOut, uint256 netSyFee, uint256 netSyInterm)
    {
        return _removeLiquiditySingleToken(
            receiver,
            market,
            netLpToRemove,
            output,
            limit
        );
    }
}
