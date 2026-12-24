import * as fs from "node:fs"
import { Wallet, Provider, Contract, ContractFactory } from "zksync-ethers"
import "dotenv/config"

async function main() {
    const provider = new Provider(
        process.env.ZKSYNC_SEPOLIA_DEPLOY_RPC_URL ??
            "https://sepolia.era.zksync.dev"
    )
    let wallet = new Wallet(process.env.PRIVATE_KEY!)
    wallet = wallet.connect(provider)
    console.log(`Working with wallet: ${await wallet.getAddress()}`)
    const artifact = JSON.parse(
        fs.readFileSync(
            "./zkout/ZkMinimalAccount.sol/ZkMinimalAccount.json",
            "utf8"
        )
    )
    const abi = artifact.abi
    const bytecode = artifact.bytecode.object

    const zkMinimalAccountFactory = new ContractFactory<any[], Contract>(
        abi,
        bytecode,
        wallet,
        "createAccount"
    )

    console.log("Deploying ZkMinimalAccount...")

    const zkMinimalAccount = await zkMinimalAccountFactory.deploy()

    const tx = await zkMinimalAccount.deploymentTransaction()!

    console.log("Transaction submitted:", tx.hash)

    await zkMinimalAccount.waitForDeployment()

    console.log(`zkMinimalAccount deployed to: ${await zkMinimalAccount.getAddress()}`)
    console.log(`With transaction hash: ${(await zkMinimalAccount.deploymentTransaction())!.hash}`)
}

main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error)
        process.exit(1)
    })