// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

import "remix_tests.sol";
import "hardhat/console.sol";
import "../contracts/ERC20.sol";

contract ERC20Test {
    MyToken token;
    address testAccount = address(0x123);
    
    function beforeAll() public {
        token = new MyToken("Test Token", "TEST", 18, 1000 * 10**18);
    }
    
    function testInitialState() public {
        Assert.equal(token.name(), "Test Token", "Name should be correct");
        Assert.equal(token.symbol(), "TEST", "Symbol should be correct");
        Assert.equal(token.decimals(), 18, "Decimals should be 18");
        Assert.equal(token.totalSupply(), 1000 * 10**18, "Total supply should be 1000");
        Assert.equal(token.balanceOf(address(this)), 1000 * 10**18, "All tokens should go to deployer");
    }
    
    function testTransfer() public {
        address recipient = address(0x456);
        uint256 transferAmount = 100 * 10**18;
        
        bool success = token.transfer(recipient, transferAmount);
        Assert.equal(success, true, "Transfer should succeed");
        Assert.equal(token.balanceOf(recipient), transferAmount, "Recipient should receive tokens");
        Assert.equal(token.balanceOf(address(this)), 900 * 10**18, "Sender balance should decrease");
    }
    
    function testApproveAndTransferFrom() public {
        address spender = address(0x789);
        address recipient = address(0x999);
        uint256 approveAmount = 200 * 10**18;
        uint256 transferAmount = 150 * 10**18;
        
        // Approve
        bool approveSuccess = token.approve(spender, approveAmount);
        Assert.equal(approveSuccess, true, "Approve should succeed");
        Assert.equal(token.allowance(address(this), spender), approveAmount, "Allowance should be set");
        
        // Reset balances for clean test
        token.transfer(address(0), token.balanceOf(address(this)));
        token.mint(address(this), 1000 * 10**18);
        
        // Test transferFrom - в реальном тесте нужно вызывать от другого аккаунта
        // Это демонстрация логики
    }
    
    function testMint() public {
        uint256 initialSupply = token.totalSupply();
        uint256 mintAmount = 500 * 10**18;
        
        token.mint(testAccount, mintAmount);
        Assert.equal(token.totalSupply(), initialSupply + mintAmount, "Total supply should increase");
        Assert.equal(token.balanceOf(testAccount), mintAmount, "Test account should receive minted tokens");
    }
    
    function testBurn() public {
        uint256 initialSupply = token.totalSupply();
        uint256 burnAmount = 100 * 10**18;
        
        token.burn(burnAmount);
        Assert.equal(token.totalSupply(), initialSupply - burnAmount, "Total supply should decrease");
    }
}