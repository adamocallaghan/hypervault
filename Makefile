-include .env

# Deploy HyperVault to HyperEVM Testnet
deploy-hypervault-contract:
	NETWORK=testnet forge script script/DeployHyperVault.s.sol:DeployHyperVault --broadcast --legacy --account deployer -vvvvv

# Approve USDC to contract
approve-usdc-to-hypervault:
	cast send $(USDC_TESTNET) "approve(address,uint256)(bool)" $(HYPERVAULT) 1e18 --account deployer --rpc-url $(HYPEREVM_TESTNET_RPC)

# Deposit to HyperVault on HyperEVM Testnet
deposit-usdc-to-hypervault:
	cast send $(HYPERVAULT) "deposit(uint256,address)(bool)" 7e8 $(DEPLOYER_PUBLIC_ADDRESS) --account deployer --rpc-url $(HYPEREVM_TESTNET_RPC)

# Withdraw from Vault on Core
withdraw-usdc-from-hypervault-on-core:
	cast send $(HYPERVAULT) "withdraw(uint256,address,address)(uint256)" 6e8 $(DEPLOYER_PUBLIC_ADDRESS) $(DEPLOYER_PUBLIC_ADDRESS) --account deployer --rpc-url $(HYPEREVM_TESTNET_RPC)

# Check our USDC staged for withdrawal
staged-for-withdrawal-check:
	cast call $(HYPERVAULT) "stagedForWithdrawal(address)(uint64)" $(DEPLOYER_PUBLIC_ADDRESS) --rpc-url $(HYPEREVM_TESTNET_RPC)

# Get our USDC back on Core
withdraw-usdc-spot-to-user-on-core:
	cast send $(HYPERVAULT) "withdrawToUserSpot(uint64)" 5e8 --account deployer --rpc-url $(HYPEREVM_TESTNET_RPC)

# Handy global balance checks to see where we're at
get-all-balances:
	@echo "################"
	@echo "### HyperEVM ###"
	@echo "################"
	@echo ""
	@total_assets=$$(cast call $(HYPERVAULT) "totalAssets()(uint256)" --rpc-url $(HYPEREVM_TESTNET_RPC)); \
	hypervault_usdc=$$(cast call $(USDC_TESTNET) "balanceOf(address)(uint256)" $(HYPERVAULT) --rpc-url $(HYPEREVM_TESTNET_RPC)); \
	my_usdc=$$(cast call $(USDC_TESTNET) "balanceOf(address)(uint256)" $(DEPLOYER_PUBLIC_ADDRESS) --rpc-url $(HYPEREVM_TESTNET_RPC)); \
	\
	echo "HyperVault:"; \
	echo "- Assets Deposited: $$total_assets"; \
	echo "- USDC Balance: $$hypervault_usdc"; \
	echo ""; \
	echo "User Wallet:"; \
	echo "- USDC Balance: $$my_usdc"; \
	\
	echo ""; \
	echo "#################"; \
	echo "### HyperCore ###"; \
	echo "#################"; \
	echo ""; \
	\
	hv_core=$$(curl -s -s -X POST https://api.hyperliquid-testnet.xyz/info -H "Content-Type: application/json" -d '{"type": "spotClearinghouseState","user": "$(HYPERVAULT)"}'); \
	user_core=$$(curl -s -s -X POST https://api.hyperliquid-testnet.xyz/info -H "Content-Type: application/json" -d '{"type": "spotClearinghouseState","user": "$(DEPLOYER_PUBLIC_ADDRESS)"}'); \
	\
	hv_spot=$$(echo "$$hv_core" | jq -r '.balances[] | select(.coin=="USDC") | .total'); \
	user_spot=$$(echo "$$user_core" | jq -r '.balances[] | select(.coin=="USDC") | .total'); \
	\
	random_vault_equity=$$(curl -s -X POST https://api.hyperliquid-testnet.xyz/info \
	  -H "Content-Type: application/json" \
	  -d '{"type": "userVaultEquities","user": "$(HYPERVAULT)"}' \
	  | jq -r '.[] | select(.vaultAddress=="0x3ea541c902e9da1679b1f0422d30594a81fbc398") | .equity'); \
	\
	echo "HyperVault:"; \
	echo "- USDC Spot: $$hv_spot"; \
	echo ""; \
	echo "User Wallet:"; \
	echo "- USDC Spot: $$user_spot"; \
	echo ""; \
	echo "Deposit Vault:"; \
	echo "- USDC Equity: $$random_vault_equity"

