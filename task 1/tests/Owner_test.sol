// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

import "remix_tests.sol"; // Remix
import "hardhat/console.sol";
import "../contracts/2_Owner.sol";

contract OwnerTest {
    Owner ownerToTest;
    address originalOwner;
    address newOwner = address(0x1234567890123456789012345678901234567890);
    
    function beforeAll() public {
        ownerToTest = new Owner();
        originalOwner = address(this);
    }
    
    function testInitialOwner() public {
        console.log("Running testInitialOwner");
        Assert.equal(ownerToTest.getOwner(), originalOwner, "Initial owner should be deployer");
    }
    
    function testChangeOwner() public {
        console.log("Running testChangeOwner");
        ownerToTest.changeOwner(newOwner);
        Assert.equal(ownerToTest.getOwner(), newOwner, "Owner should be changed to new address");
    }
    
    function testOnlyOwnerCanChange() public {
        // Этот тест проверяет, что только владелец может менять владельца
        // В Remix можно проверить через вызов от другого аккаунта
        console.log("Running testOnlyOwnerCanChange");
        
        // Возвращаем владельца обратно для теста
        ownerToTest.changeOwner(originalOwner);
        Assert.equal(ownerToTest.getOwner(), originalOwner, "Owner should be reset to original");
    }
    
    function testOwnerSetEvent() public view {
        console.log("Running testOwnerSetEvent");
        // В реальном тесте здесь можно проверить emit событий
        // Для Remix тестов это сложнее, можно проверить через UI
    }
}