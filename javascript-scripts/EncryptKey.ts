import { Wallet } from "zksync-ethers"
import * as fs from "node:fs"
import "dotenv/config"

async function main() {
    const wallet = new Wallet(process.env.PRIVATE_KEY!)

    const encryptedJson = await wallet.encrypt(
        process.env.PRIVATE_KEY_PASSWORD!
    )

    fs.writeFileSync(".encryptedKey.json", encryptedJson)
}

main()