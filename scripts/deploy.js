/*
 * MVFN deploy script
 *
 * Resolves the chicken-and-egg between MoralToken and GameVault:
 *   1. Deploy MoralToken with the deployer as the temporary MINTER_ROLE
 *   2. Deploy CourseNFT with the deployer as temporary MINTER_ROLE
 *   3. Deploy MockZKVerifier (replace with real Groth16 verifier for prod)
 *   4. Deploy GameVault — it now has both token + NFT addresses
 *   5. Grant MINTER_ROLE on MoralToken and CourseNFT to the GameVault
 *   6. Revoke deployer's MINTER_ROLE on both
 *   7. Deploy MVFNItems (uses MoralToken)
 *   8. Deploy TimelockController + MVFNGovernor
 *
 * Run:
 *   npx hardhat run scripts/deploy.js --network localhost
 *   npx hardhat run scripts/deploy.js --network baseSepolia
 */

const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const net = hre.network.name;

  console.log("=".repeat(70));
  console.log(`MVFN deployment — network: ${net}`);
  console.log(`Deployer:        ${deployer.address}`);
  console.log(
    `Balance:         ${hre.ethers.formatEther(
      await hre.ethers.provider.getBalance(deployer.address)
    )} ETH`
  );
  console.log("=".repeat(70));

  // Resolve config from env with sensible local-net defaults
  const pauser = process.env.PAUSER_ADDRESS || deployer.address;
  const foundingMultisig =
    process.env.FOUNDING_MULTISIG || deployer.address;
  const baseURI = process.env.COURSE_NFT_BASE_URI || "ipfs://placeholder/";

  // 1. MoralToken — deployer is temp minter so we can later grant to vault
  console.log("\n[1/8] Deploying MoralToken...");
  const MoralToken = await hre.ethers.getContractFactory("MoralToken");
  const moralToken = await MoralToken.deploy(
    deployer.address, // defaultAdmin
    pauser,
    deployer.address // minter (temp — replaced after GameVault deploy)
  );
  await moralToken.waitForDeployment();
  const moralTokenAddr = await moralToken.getAddress();
  console.log(`   MoralToken:   ${moralTokenAddr}`);

  // 2. CourseNFT — deployer temp minter
  console.log("\n[2/8] Deploying CourseNFT...");
  const CourseNFT = await hre.ethers.getContractFactory("CourseNFT");
  const courseNFT = await CourseNFT.deploy(
    deployer.address, // defaultAdmin
    pauser,
    deployer.address, // minter (temp)
    baseURI
  );
  await courseNFT.waitForDeployment();
  const courseNFTAddr = await courseNFT.getAddress();
  console.log(`   CourseNFT:    ${courseNFTAddr}`);

  // 3. ZK verifier (mock for dev/test)
  console.log("\n[3/8] Deploying MockZKVerifier (replace before mainnet)...");
  const MockZK = await hre.ethers.getContractFactory("MockZKVerifier");
  const zkVerifier = await MockZK.deploy();
  await zkVerifier.waitForDeployment();
  const zkAddr = await zkVerifier.getAddress();
  console.log(`   ZK verifier:  ${zkAddr}`);

  // 4. GameVault — now has all dependencies
  console.log("\n[4/8] Deploying GameVault...");
  const GameVault = await hre.ethers.getContractFactory("GameVault");
  const gameVault = await GameVault.deploy(
    deployer.address, // initialOwner
    moralTokenAddr,
    courseNFTAddr,
    zkAddr
  );
  await gameVault.waitForDeployment();
  const gameVaultAddr = await gameVault.getAddress();
  console.log(`   GameVault:    ${gameVaultAddr}`);

  // 5-6. Transfer MINTER_ROLE from deployer to GameVault on both token + NFT
  console.log("\n[5/8] Transferring MINTER_ROLE → GameVault...");
  const MINTER_ROLE_TOKEN = await moralToken.MINTER_ROLE();
  const MINTER_ROLE_NFT = await courseNFT.MINTER_ROLE();

  await (await moralToken.grantRole(MINTER_ROLE_TOKEN, gameVaultAddr)).wait();
  await (await moralToken.revokeRole(MINTER_ROLE_TOKEN, deployer.address)).wait();
  console.log("   MoralToken.MINTER_ROLE: deployer → GameVault");

  await (await courseNFT.grantRole(MINTER_ROLE_NFT, gameVaultAddr)).wait();
  await (await courseNFT.revokeRole(MINTER_ROLE_NFT, deployer.address)).wait();
  console.log("   CourseNFT.MINTER_ROLE:  deployer → GameVault");

  // 7. MVFNItems — uses MoralToken; minter starts as deployer (event drops)
  console.log("\n[6/8] Deploying MVFNItems...");
  const MVFNItems = await hre.ethers.getContractFactory("MVFNItems");
  const items = await MVFNItems.deploy(
    deployer.address, // defaultAdmin
    pauser,
    deployer.address, // minter (deployer — for genesis/event drops)
    moralTokenAddr
  );
  await items.waitForDeployment();
  const itemsAddr = await items.getAddress();
  console.log(`   MVFNItems:    ${itemsAddr}`);

  // 8. TimelockController + Governor
  console.log("\n[7/8] Deploying TimelockController...");
  const Timelock = await hre.ethers.getContractFactory("TimelockController");
  // 2-day delay; deployer is proposer + executor + admin for bootstrap, swap to DAO later
  const MIN_DELAY = 2 * 24 * 60 * 60;
  const timelock = await Timelock.deploy(
    MIN_DELAY,
    [deployer.address], // proposers — swap to Governor after deploy
    [hre.ethers.ZeroAddress], // executors — anyone
    deployer.address // admin — renounce after handoff
  );
  await timelock.waitForDeployment();
  const timelockAddr = await timelock.getAddress();
  console.log(`   Timelock:     ${timelockAddr}`);

  console.log("\n[8/8] Deploying MVFNGovernor...");
  const Governor = await hre.ethers.getContractFactory("MVFNGovernor");
  const governor = await Governor.deploy(
    moralTokenAddr, // IVotes
    timelockAddr,
    foundingMultisig
  );
  await governor.waitForDeployment();
  const governorAddr = await governor.getAddress();
  console.log(`   Governor:     ${governorAddr}`);

  // Final summary
  console.log("\n" + "=".repeat(70));
  console.log("Deployment complete\n");
  console.log(`  MoralToken         ${moralTokenAddr}`);
  console.log(`  CourseNFT          ${courseNFTAddr}`);
  console.log(`  MockZKVerifier     ${zkAddr}`);
  console.log(`  GameVault          ${gameVaultAddr}`);
  console.log(`  MVFNItems          ${itemsAddr}`);
  console.log(`  TimelockController ${timelockAddr}`);
  console.log(`  MVFNGovernor       ${governorAddr}`);
  console.log("=".repeat(70));
  console.log(`
Post-deploy TODO:
  1. Grant PROPOSER_ROLE on Timelock to Governor, revoke from deployer.
  2. Replace MockZKVerifier with a real Groth16 verifier (snarkjs export).
  3. Seed courseRewards on GameVault via setCourseReward().
  4. Set itemPrices on MVFNItems via setItemPrice().
  5. Move DEFAULT_ADMIN_ROLE on token + NFT to a Gnosis Safe multisig.
`);
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
