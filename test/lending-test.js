const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Lending Platform", function () {
  let StableCoin, stableCoin, LendingPlatform, lending, owner, user;

  beforeEach(async function () {
    [owner, user] = await ethers.getSigners();

    StableCoin = await ethers.getContractFactory("StableCoin");
    stableCoin = await StableCoin.deploy();
    await stableCoin.deployed();

    LendingPlatform = await ethers.getContractFactory("LendingPlatform");
    lending = await LendingPlatform.deploy(stableCoin.address);
    await lending.deployed();

    // Give lending contract minting permission by making admin owner
    await stableCoin.transferOwnership(lending.address).catch(() => {});

    // User deposits 1 ETH collateral
    await lending.connect(user).depositCollateral({ value: ethers.utils.parseEther("1") });
  });

  it("User can borrow stablecoins", async function () {
    // Borrow some stablecoins
    await lending.connect(user).borrow(ethers.utils.parseEther("0.5"));

    const borrower = await lending.borrowers(user.address);
    expect(borrower.debt).to.be.gt(0);
  });

  it("User cannot borrow more than collateral allows", async function () {
    await expect(lending.connect(user).borrow(ethers.utils.parseEther("2"))).to.be.reverted;
  });

  it("User can repay loan", async function () {
    await lending.connect(user).borrow(ethers.utils.parseEther("0.5"));
    await stableCoin.connect(user).approve(lending.address, ethers.utils.parseEther("0.5"));
    await lending.connect(user).repay(ethers.utils.parseEther("0.5"));

    const borrower = await lending.borrowers(user.address);
    expect(borrower.debt).to.equal(0);
  });
});
