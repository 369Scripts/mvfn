const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MoralToken (MRL)", function () {
  let token, admin, pauser, minter, alice, bob;
  const MAX_SUPPLY = ethers.parseUnits("100000000", 18); // 100M MRL

  beforeEach(async () => {
    [admin, pauser, minter, alice, bob] = await ethers.getSigners();
    const Token = await ethers.getContractFactory("MoralToken");
    token = await Token.deploy(admin.address, pauser.address, minter.address);
    await token.waitForDeployment();
  });

  describe("metadata + supply cap", () => {
    it("has correct name, symbol, decimals", async () => {
      expect(await token.name()).to.equal("MoralToken");
      expect(await token.symbol()).to.equal("MRL");
      expect(await token.decimals()).to.equal(18);
    });

    it("MAX_SUPPLY is exactly 100,000,000 * 1e18", async () => {
      expect(await token.MAX_SUPPLY()).to.equal(MAX_SUPPLY);
    });

    it("starts with zero supply", async () => {
      expect(await token.totalSupply()).to.equal(0n);
    });
  });

  describe("minting", () => {
    it("MINTER_ROLE can mint", async () => {
      const amount = ethers.parseUnits("1000", 18);
      await expect(token.connect(minter).mint(alice.address, amount))
        .to.emit(token, "TokensMinted")
        .withArgs(alice.address, amount);
      expect(await token.balanceOf(alice.address)).to.equal(amount);
    });

    it("non-minter cannot mint", async () => {
      const amount = ethers.parseUnits("1", 18);
      await expect(
        token.connect(alice).mint(alice.address, amount)
      ).to.be.revertedWithCustomError(token, "AccessControlUnauthorizedAccount");
    });

    it("reverts when mint would exceed MAX_SUPPLY", async () => {
      const over = MAX_SUPPLY + 1n;
      await expect(
        token.connect(minter).mint(alice.address, over)
      ).to.be.revertedWith("MoralToken: max supply exceeded");
    });

    it("can mint up to exactly MAX_SUPPLY", async () => {
      await token.connect(minter).mint(alice.address, MAX_SUPPLY);
      expect(await token.totalSupply()).to.equal(MAX_SUPPLY);
      await expect(
        token.connect(minter).mint(alice.address, 1n)
      ).to.be.revertedWith("MoralToken: max supply exceeded");
    });
  });

  describe("burning", () => {
    beforeEach(async () => {
      await token
        .connect(minter)
        .mint(alice.address, ethers.parseUnits("100", 18));
    });

    it("holder can burn own tokens and emits TokensBurned", async () => {
      const burnAmt = ethers.parseUnits("10", 18);
      await expect(token.connect(alice).burn(burnAmt))
        .to.emit(token, "TokensBurned")
        .withArgs(alice.address, burnAmt);
      expect(await token.balanceOf(alice.address)).to.equal(
        ethers.parseUnits("90", 18)
      );
    });

    it("burnFrom requires allowance", async () => {
      const burnAmt = ethers.parseUnits("5", 18);
      await expect(
        token.connect(bob).burnFrom(alice.address, burnAmt)
      ).to.be.revertedWithCustomError(token, "ERC20InsufficientAllowance");
    });

    it("burnFrom works with allowance and emits TokensBurned", async () => {
      const burnAmt = ethers.parseUnits("5", 18);
      await token.connect(alice).approve(bob.address, burnAmt);
      await expect(token.connect(bob).burnFrom(alice.address, burnAmt))
        .to.emit(token, "TokensBurned")
        .withArgs(alice.address, burnAmt);
    });
  });

  describe("pause", () => {
    it("PAUSER_ROLE can pause/unpause", async () => {
      await token.connect(pauser).pause();
      await expect(
        token.connect(minter).mint(alice.address, 1n)
      ).to.be.revertedWithCustomError(token, "EnforcedPause");
      await token.connect(pauser).unpause();
      await token.connect(minter).mint(alice.address, 1n);
      expect(await token.balanceOf(alice.address)).to.equal(1n);
    });

    it("non-pauser cannot pause", async () => {
      await expect(
        token.connect(alice).pause()
      ).to.be.revertedWithCustomError(token, "AccessControlUnauthorizedAccount");
    });
  });

  describe("ERC20Votes", () => {
    it("voting power is zero before delegate", async () => {
      await token
        .connect(minter)
        .mint(alice.address, ethers.parseUnits("1000", 18));
      expect(await token.getVotes(alice.address)).to.equal(0n);
    });

    it("voting power tracks balance after self-delegate", async () => {
      const amt = ethers.parseUnits("1000", 18);
      await token.connect(minter).mint(alice.address, amt);
      await token.connect(alice).delegate(alice.address);
      expect(await token.getVotes(alice.address)).to.equal(amt);
    });
  });
});
