// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {ERC4626} from "solmate/tokens/ERC4626.sol";
import {ERC20} from "solmate/tokens/ERC20.sol";
import {CoreWriterLib, HLConversions} from "@hyper-evm-lib/src/CoreWriterLib.sol";
import {PrecompileLib} from "@hyper-evm-lib/src/PrecompileLib.sol";

/**
 * @title HyperVault
 * @dev ERC4626 vault to tokenise vaults/staking on HyperCore
 */
contract HyperVault is ERC4626 {
    using CoreWriterLib for *;

    uint64 public constant USDC_TOKEN_ID = 0;
    address public vault;

    uint256 public totalAssetsEvmCount;
    mapping(address user => uint64 withdrawAmount) public stagedForWithdrawal;

    error Error__InsufficientFunds();

    constructor(address _vault, ERC20 _token, string memory _name, string memory _symbol) ERC4626(_token, _name, _symbol){
        vault = _vault;
    }

    function beforeWithdraw(uint256 assets, uint256 shares) internal override {
        uint256 withdrawalAssets = convertToAssets(shares);
        totalAssetsEvmCount = totalAssetsEvmCount - withdrawalAssets;

        stagedForWithdrawal[msg.sender] = uint64(withdrawalAssets);

        // calculate coreSharesAmount from evmAmount
        uint64 coreAmount = uint64(shares * (10 ** uint8(-0)));

        // calculate perp amount from core
        uint64 usdcPerpAmount = coreAmount / 10 ** 2;

        // transfer from the HLP vault
        CoreWriterLib.vaultTransfer(vault, false, usdcPerpAmount);
    }

    function withdrawToUserSpot(uint64 coreAmount) external {
        uint64 maxWithdrawable = stagedForWithdrawal[msg.sender];
        if(coreAmount > maxWithdrawable) {
            revert Error__InsufficientFunds();
        }

        // calculate perp amount from core
        uint64 usdcPerpAmount = coreAmount / 10 ** 2;

        CoreWriterLib.transferUsdClass(usdcPerpAmount, false);

        CoreWriterLib.spotSend(msg.sender, USDC_TOKEN_ID, coreAmount);
    }

    function afterDeposit(uint256 assets, uint256 shares) internal override {
        // keep track of deposited USDC
        totalAssetsEvmCount = totalAssetsEvmCount + assets;

        // bridge USDC to HyperCore Spot
        CoreWriterLib.bridgeToCore(address(asset), assets);

        // calc coreAmount
        uint64 coreAmount = uint64(assets * (10 ** uint8(-0)));

        // transfer USDC from Spot to Perps
        uint64 usdcPerpAmount = coreAmount / 10 ** 2;
        CoreWriterLib.transferUsdClass(usdcPerpAmount, true);

        // transfer to the HLP vault
        CoreWriterLib.vaultTransfer(vault, true, uint64(usdcPerpAmount));
    }

    function totalAssets() public view override returns (uint256) {
        return totalAssetsEvmCount;
    }

    // ###################################
    // ### CoreWriter manual functions ###
    // ###################################

    function getTokenIndex(address _tokenAddress) public view returns(uint64) {
        return PrecompileLib.getSpotIndex(_tokenAddress);
    }

    function withdrawFromVault(address vault, uint64 usdcAmount) external {
        CoreWriterLib.vaultTransfer(vault, false, usdcAmount);
    }

    function depositToVault(address vault, uint64 usdcAmount) external {
        CoreWriterLib.vaultTransfer(vault, true, usdcAmount);
    }

    function usdcClassTransferPerpsToSpot(uint64 usdcPerpAmount) external {
        CoreWriterLib.transferUsdClass(usdcPerpAmount, false);
    }

    function usdcClassTransferSpotToPerps(uint64 usdcPerpAmount) external {
        CoreWriterLib.transferUsdClass(usdcPerpAmount, true);
    }

    function bridgeAssetsToCore(uint256 assets) external {
        CoreWriterLib.bridgeToCore(address(asset), assets);
    }

    function spotSendToUser(uint64 coreAmount) external {
        CoreWriterLib.spotSend(msg.sender, USDC_TOKEN_ID, coreAmount);
    }
}