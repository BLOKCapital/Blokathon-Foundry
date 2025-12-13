// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import "@pendle/interfaces/IPAllActionV3.sol";
import "@pendle/interfaces/IPAllActionTypeV3.sol";

import {PendleStorage} from "./PendleStorage.sol";

abstract contract PendleBase {
    function _pendleLayout()
        internal
        pure
        returns (PendleStorage.Layout storage)
    {
        return PendleStorage.layout();
    }

    function _getRouter() internal view returns (IPAllActionV3) {
        address routerAddr = _pendleLayout().router;
        require(routerAddr != address(0), "Pendle: router not set");
        return IPAllActionV3(routerAddr);
    }

    function _approveIfNeeded(
        address token,
        address spender,
        uint256 amount
    ) internal {
        if (amount == 0) return;
        IERC20 erc20 = IERC20(token);
        uint256 current = erc20.allowance(address(this), spender);
        if (current < amount) {
            if (current != 0) {
                erc20.approve(spender, 0);
            }
            erc20.approve(spender, type(uint256).max);
        }
    }

    function _swapExactTokenForPt(
        address receiver,
        address market,
        uint256 minPtOut,
        ApproxParams calldata guessPtOut,
        TokenInput calldata input,
        LimitOrderData calldata limit
    )
        internal
        returns (uint256 netPtOut, uint256 netSyFee, uint256 netSyInterm)
    {
        IPAllActionV3 router = _getRouter();

        _approveIfNeeded(input.tokenIn, address(router), input.netTokenIn);

        (netPtOut, netSyFee, netSyInterm) =
            router.swapExactTokenForPt{value: msg.value}(
                receiver,
                market,
                minPtOut,
                guessPtOut,
                input,
                limit
            );
    }

    function _swapExactPtForToken(
        address receiver,
        address market,
        uint256 exactPtIn,
        TokenOutput calldata output,
        LimitOrderData calldata limit
    )
        internal
        returns (uint256 netTokenOut, uint256 netSyFee, uint256 netSyInterm)
    {
        IPAllActionV3 router = _getRouter();

        (netTokenOut, netSyFee, netSyInterm) = router.swapExactPtForToken(
            receiver,
            market,
            exactPtIn,
            output,
            limit
        );
    }

    function _addLiquiditySingleToken(
        address receiver,
        address market,
        uint256 minLpOut,
        ApproxParams calldata guessPtReceivedFromSy,
        TokenInput calldata input,
        LimitOrderData calldata limit
    )
        internal
        returns (uint256 netLpOut, uint256 netSyFee, uint256 netSyInterm)
    {
        IPAllActionV3 router = _getRouter();

        _approveIfNeeded(input.tokenIn, address(router), input.netTokenIn);

        (netLpOut, netSyFee, netSyInterm) =
            router.addLiquiditySingleToken{value: msg.value}(
                receiver,
                market,
                minLpOut,
                guessPtReceivedFromSy,
                input,
                limit
            );
    }

    function _removeLiquiditySingleToken(
        address receiver,
        address market,
        uint256 netLpToRemove,
        TokenOutput calldata output,
        LimitOrderData calldata limit
    )
        internal
        returns (uint256 netTokenOut, uint256 netSyFee, uint256 netSyInterm)
    {
        IPAllActionV3 router = _getRouter();

        (netTokenOut, netSyFee, netSyInterm) =
            router.removeLiquiditySingleToken(
                receiver,
                market,
                netLpToRemove,
                output,
                limit
            );
    }
}
