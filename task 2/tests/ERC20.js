import { expect } from "chai";
import { ethers } from "hardhat";

describe("ERC20 Token", function () {
    let token;
    let owner;
    let addr1;
    let addr2;

    beforeEach(async function () {
        [owner, addr1, addr2] = await ethers.getSigners();
        
        const Token = await ethers.getContractFactory("MyToken");
        token = await Token.deploy("Test Token", "TEST", 18, ethers.utils.parseEther("1000"));
        await token.deployed();
    });

    it("Should have correct initial values", async function () {
        expect(await token.name()).to.equal("Test Token");
        expect(await token.symbol()).to.equal("TEST");
        expect(await token.decimals()).to.equal(18);
        expect(await token.totalSupply()).to.equal(ethers.utils.parseEther("1000"));
        expect(await token.balanceOf(owner.address)).to.equal(ethers.utils.parseEther("1000"));
    });

    it("Should transfer tokens between accounts", async function () {
        // Transfer 100 tokens from owner to addr1
        await token.transfer(addr1.address, ethers.utils.parseEther("100"));
        expect(await token.balanceOf(addr1.address)).to.equal(ethers.utils.parseEther("100"));
        expect(await token.balanceOf(owner.address)).to.equal(ethers.utils.parseEther("900"));

        // Transfer 50 tokens from addr1 to addr2
        await token.connect(addr1).transfer(addr2.address, ethers.utils.parseEther("50"));
        expect(await token.balanceOf(addr2.address)).to.equal(ethers.utils.parseEther("50"));
        expect(await token.balanceOf(addr1.address)).to.equal(ethers.utils.parseEther("50"));
    });

    it("Should fail if sender doesn't have enough tokens", async function () {
        const initialOwnerBalance = await token.balanceOf(owner.address);
        
        // Try to send 1 token from addr1 (0 tokens) to owner
        await expect(
            token.connect(addr1).transfer(owner.address, 1)
        ).to.be.revertedWith("Insufficient balance");

        // Owner balance shouldn't have changed
        expect(await token.balanceOf(owner.address)).to.equal(initialOwnerBalance);
    });

    it("Should update allowances", async function () {
        await token.approve(addr1.address, ethers.utils.parseEther("100"));
        expect(await token.allowance(owner.address, addr1.address)).to.equal(ethers.utils.parseEther("100"));
    });

    it("Should transfer tokens with transferFrom", async function () {
        // Approve addr1 to spend 100 tokens
        await token.approve(addr1.address, ethers.utils.parseEther("100"));
        
        // addr1 transfers 50 tokens from owner to addr2
        await token.connect(addr1).transferFrom(
            owner.address,
            addr2.address,
            ethers.utils.parseEther("50")
        );

        expect(await token.balanceOf(owner.address)).to.equal(ethers.utils.parseEther("950"));
        expect(await token.balanceOf(addr2.address)).to.equal(ethers.utils.parseEther("50"));
        expect(await token.allowance(owner.address, addr1.address)).to.equal(ethers.utils.parseEther("50"));
    });

    it("Should mint new tokens", async function () {
        await token.mint(addr1.address, ethers.utils.parseEther("500"));
        expect(await token.balanceOf(addr1.address)).to.equal(ethers.utils.parseEther("500"));
        expect(await token.totalSupply()).to.equal(ethers.utils.parseEther("1500"));
    });

    it("Should burn tokens", async function () {
        await token.burn(ethers.utils.parseEther("100"));
        expect(await token.balanceOf(owner.address)).to.equal(ethers.utils.parseEther("900"));
        expect(await token.totalSupply()).to.equal(ethers.utils.parseEther("900"));
    });
});