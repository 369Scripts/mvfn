require("@nomicfoundation/hardhat-ethers");
require("@nomicfoundation/hardhat-chai-matchers");
require("dotenv").config();
const fs = require("fs");
const path = require("path");
const { task } = require("hardhat/config");
const {
  TASK_COMPILE_SOLIDITY_GET_SOLC_BUILD,
} = require("hardhat/builtin-tasks/task-names");

const {
  SEPOLIA_RPC_URL,
  BASE_SEPOLIA_RPC_URL,
  PRIVATE_KEY,
} = process.env;

const ZERO_KEY =
  "0x0000000000000000000000000000000000000000000000000000000000000000";
const accounts =
  PRIVATE_KEY && PRIVATE_KEY !== ZERO_KEY ? [PRIVATE_KEY] : [];

// Local-compiler override for restricted-network environments.
// Hardhat normally fetches solc from binaries.soliditylang.org. When that
// domain is blocked (e.g. sandbox / corporate proxy) but the `solc` npm
// package is installed locally, this hook routes the compile through the
// local soljson.js instead.
const LOCAL_SOLC_PATH = path.join(
  __dirname,
  "node_modules",
  "solc",
  "soljson.js"
);
const LOCAL_SOLC_LONG_VERSION = "0.8.27+commit.40a35a09";

if (fs.existsSync(LOCAL_SOLC_PATH)) {
  task(TASK_COMPILE_SOLIDITY_GET_SOLC_BUILD, async (args, hre, runSuper) => {
    if (args.solcVersion === "0.8.27") {
      return {
        compilerPath: LOCAL_SOLC_PATH,
        isSolcJs: true,
        version: "0.8.27",
        longVersion: LOCAL_SOLC_LONG_VERSION,
      };
    }
    return runSuper(args);
  });
}

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: {
    version: "0.8.27",
    settings: {
      optimizer: { enabled: true, runs: 200 },
      viaIR: false,
      evmVersion: "cancun",
    },
  },
  paths: {
    sources: "./contracts",
    tests: "./test",
    cache: "./cache",
    artifacts: "./artifacts",
  },
  networks: {
    hardhat: { chainId: 31337 },
    localhost: { url: "http://127.0.0.1:8545" },
    sepolia: { url: SEPOLIA_RPC_URL || "", accounts },
    baseSepolia: {
      url: BASE_SEPOLIA_RPC_URL || "https://sepolia.base.org",
      chainId: 84532,
      accounts,
    },
  },
  mocha: { timeout: 120000 },
};
