// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";

import {PendleFacet} from "src/facets/utilityFacets/pendle/PendleFacet.sol";
import {IPendleV2} from "src/facets/utilityFacets/pendle/IPendleV2.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@pendle/interfaces/IPAllActionTypeV3.sol";

contract PendleFacetKaitoTest is Test {
    PendleFacet pendleFacet;
    IPendleV2 pendle;

    // Treat this test contract as owner for onlyOwner checks
    address owner = address(this);

    // Pendle router on Base
    address constant PENDLE_ROUTER_BASE =
        0x888888888889758F76e7103c6CbF23ABbF58F946;

    // Kaito market + tokens on Base (checksummed)
    address constant MARKET =
        0x53fb20ff03Ef94EF224557CC6262e0f11c20f718;
    address constant UNDERLYING =
        0x548D3B444da39686d1a6F1544781d154e7cD1EF7;
    address constant SY =
        0x4B272672A58da22B213E733F5ABA48cfec534D30;
    address constant PT_TOKEN =
        0xC7EB21815B9698d627410f7b1dffd9E65C980eBD;

    function setUp() public {
        // Fork Base mainnet
        vm.createSelectFork("http://127.0.0.1:8545");


        // Deploy facet directly
        pendleFacet = new PendleFacet();
        pendle = IPendleV2(address(pendleFacet));

        // onlyOwner in PendleFacet must allow msg.sender == address(this)
        pendleFacet.setPendleRouter(PENDLE_ROUTER_BASE);

        // Fund facet with underlying + PT
        deal(UNDERLYING, address(pendleFacet), 1_000e18);
        deal(PT_TOKEN, address(pendleFacet), 100e18);
    }

    function _defaultApprox()
        internal
        pure
        returns (ApproxParams memory a)
    {
        a = ApproxParams({
            guessMin: 0,
            guessMax: type(uint256).max,
            guessOffchain: 0,
            maxIteration: 256,
            eps: 1e14
        });
    }

    function _noAggregatorSwapData()
        internal
        pure
        returns (SwapData memory s)
    {
        s = SwapData({
            swapType: SwapType.NONE,
            extRouter: address(0),
            extCalldata: "",
            needScale: false
        });
    }

    function _emptyLimitOrder()
        internal
        pure
        returns (LimitOrderData memory l)
    {
        l = LimitOrderData({
            limitRouter: address(0),
            epsSkipMarket: 0,
            normalFills: new FillOrderParams[](0),
            flashFills: new FillOrderParams[](0),
            optData: ""
        });
    }

    function test_swapExactTokenForPt() public {
        uint256 amountIn = 10e18;

        TokenInput memory input = TokenInput({
            tokenIn: UNDERLYING,
            netTokenIn: amountIn,
            tokenMintSy: UNDERLYING,
            pendleSwap: address(0),
            swapData: _noAggregatorSwapData()
        });

        ApproxParams memory approx = _defaultApprox();
        LimitOrderData memory limit = _emptyLimitOrder();

        uint256 ptBefore =
            IERC20(PT_TOKEN).balanceOf(address(pendleFacet));

        (uint256 netPtOut,,) = pendle.swapExactTokenForPt(
            address(pendleFacet),
            MARKET,
            0,
            approx,
            input,
            limit
        );

        uint256 ptAfter =
            IERC20(PT_TOKEN).balanceOf(address(pendleFacet));

        console2.log("netPtOut", netPtOut);
        console2.log("PT delta", ptAfter - ptBefore);
    }


    
    function test_swapExactPtForToken() public {
        console2.log("allowance before", IERC20(PT_TOKEN).allowance(address(pendleFacet), PENDLE_ROUTER_BASE));

        uint256 ptAmount = 1e18;

        TokenOutput memory output = TokenOutput({
            tokenOut: UNDERLYING,
            minTokenOut: 0,
            tokenRedeemSy: UNDERLYING,
            pendleSwap: address(0),
            swapData: _noAggregatorSwapData()
        });

        LimitOrderData memory limit = _emptyLimitOrder();

        (uint256 netTokenOut,,) = pendle.swapExactPtForToken(
            address(pendleFacet),
            MARKET,
            ptAmount,
            output,
            limit
        );

        console2.log("netTokenOut", netTokenOut);
    }

    function test_addLiquiditySingleToken() public {
        uint256 amountIn = 10e18;

        TokenInput memory input = TokenInput({
            tokenIn: UNDERLYING,
            netTokenIn: amountIn,
            tokenMintSy: UNDERLYING,
            pendleSwap: address(0),
            swapData: _noAggregatorSwapData()
        });

        ApproxParams memory approx = _defaultApprox();
        LimitOrderData memory limit = _emptyLimitOrder();

        (uint256 netLpOut,,) = pendle.addLiquiditySingleToken(
            address(pendleFacet),
            MARKET,
            0,
            approx,
            input,
            limit
        );

        console2.log("netLpOut", netLpOut);
    }

    function test_removeLiquiditySingleToken() public {
        uint256 lpBal =
            IERC20(MARKET).balanceOf(address(pendleFacet));
        if (lpBal == 0) {
            console2.log(
                "No LP balance on fork; skipping removeLiquiditySingleToken test"
            );
            return;
        }

        TokenOutput memory output = TokenOutput({
            tokenOut: UNDERLYING,
            minTokenOut: 0,
            tokenRedeemSy: UNDERLYING,
            pendleSwap: address(0),
            swapData: _noAggregatorSwapData()
        });

        LimitOrderData memory limit = _emptyLimitOrder();

        (uint256 netTokenOut,,) = pendle.removeLiquiditySingleToken(
            address(pendleFacet),
            MARKET,
            lpBal,
            output,
            limit
        );

        console2.log("netTokenOut from remove", netTokenOut);
    }
}
