-include .env

.PHONY: all clean update format anvil slither aderyn scope scopefile build test testFork snapshot \
	deployEth getCalldata estimate install zkbuild zktest zkanvil flatten zkdeploy

DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
DEFAULT_ZKSYNC_LOCAL_KEY := 0x7726827caac94a7f9e1b160f7ea819f172f7b6f9d2a97f992c38edeab82d4110
CONTRACT_DEPLOYER_MAINNET := 0x0000000000000000000000000000000000008006

all: install build

# Clean the repo
clean :; forge clean

install :; forge install foundry-rs/forge-std@v1.17.0 && forge install openzeppelin/openzeppelin-contracts@v5.7.0 && forge install eth-infinitism/account-abstraction@v0.7.0 && forge install cyfrin/foundry-era-contracts@0.0.3

# Update Dependencies
update:; forge update

format :; forge fmt

anvil :; anvil -m 'test test test test test test test test test test test junk' --steps-tracing --block-time 1

# /*//////////////////////////////////////////////////////////////
#                               EVM
# //////////////////////////////////////////////////////////////*/
build:; forge build 

test :; forge test

testFork :; forge test --fork-url mainnet

snapshot :; forge snapshot 

# /*//////////////////////////////////////////////////////////////
#                          EVM - SCRIPTS
# //////////////////////////////////////////////////////////////*/
deployEth :; @forge script script/DeployMinimal.s.sol --rpc-url ${SEPOLIA_RPC_URL} --private-key ${PRIVATE_KEY} --broadcast --verify --etherscan-api-key ${SEPOLIA_ETH_API_KEY} -vvvv

getCalldata :; cast calldata "approve(address,uint256)" 0x9EA9b0cc1919def1A3CfAEF4F7A66eE3c36F86fC 100000000000000000000

estimate :; cast estimate "approve(address,uint256)" "approve(address,uint256)" 0x9EA9b0cc1919def1A3CfAEF4F7A66eE3c36F86fC 100000000000000000000

# /*//////////////////////////////////////////////////////////////
#                              ZKSYNC
# //////////////////////////////////////////////////////////////*/
zkbuild:; foundryup-zksync && forge build --zksync; status=$$?; foundryup; exit $$status

zktest :; foundryup-zksync && forge test --zksync --system-mode=true; status=$$?; foundryup; exit $$status

# /*//////////////////////////////////////////////////////////////
#                         ZKSYNC -SCRIPTS
# //////////////////////////////////////////////////////////////*/
zkanvil :; npx zksync-cli dev start

flatten :; forge flatten src/Zksync/ZkMinimalAccount.sol | tail -n +4 > ZkMinimalFlat.sol

zkdeploy :; yarn deploy 