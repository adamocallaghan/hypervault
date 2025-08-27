## HyperVault

**An ERC4626 vault on HyperEVM that uses CoreWriter & Precompiles (via hyper-evm-lib) to tokenise HLP or any other vault on HyperCore for use throughout HyperEVM DeFi**

# Pre-Deployment...

You need to activate your own wallet (i.e. 'depositor') address/account on HyperCore Testnet:
- log into HyperCore Testnet: https://app.hyperliquid-testnet.xyz
- and getting 1000 USDC from the faucet: https://app.hyperliquid-testnet.xyz/drip
- get some HYPE for gas on HyperEVM: https://www.gas.zip/faucet/hyperevm

Big Blocks:
- switch your deployer account to 'Big Blocks': https://hyperevm-block-toggle.vercel.app/
- if you haven't activated your address/account switching to Big Blocks will fail

...you should be ready to deploy a contract to HyperEVM now 🙂

# hyper-evm-lib changes...

I have made a couple of changes to functions in hyper-evm-lib to avoid testnet reverts; these are detailed in the video: 

# process...

1) rename .env.example to .env
2) add your own wallet public address (that you'll use to deposit into HyperVault) into the ENV as "DEPLOYER_PUBLIC_ADDRESS"
3) for the commands to work as they are you'll need to import your wallet private key (under the name "deployer") using "cast wallet import"
4) deploy HyperVault using the deployment command in the Makefile (see note above about hyper-evm-lib changes!)
5) add the contract address of the deployed HyperVault into the ENV file as "HYPERVAULT"
6) once you have the above done (and have sufficient USDC and HYPE on HyperEVM) you should be good to start using the rest of the Makefile commands to deposit, withdraw, check balances, etc