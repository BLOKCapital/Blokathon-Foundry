// install: npm i ethers
import { ethers } from "ethers";
import { Wallet } from "ethers";

const mnemonic = "involve evolve section april margin misery thought vapor payment photo frequent donor"; // replace

const path = "m/44'/60'/0'/0/0";   // Foundry/Base default
const wallet = Wallet.fromPhrase(mnemonic, path);

console.log("Private key:", wallet.privateKey);
console.log("Address:   ", wallet.address);
