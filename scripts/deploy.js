async function main() {
  const StableCoin = await ethers.getContractFactory("StableCoin");
  const stableCoin = await StableCoin.deploy();
  await stableCoin.deployed();
  console.log("StableCoin deployed to:", stableCoin.address);

  const LendingPlatform = await ethers.getContractFactory("LendingPlatform");
  const lending = await LendingPlatform.deploy(stableCoin.address);
  await lending.deployed();
  console.log("LendingPlatform deployed to:", lending.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
