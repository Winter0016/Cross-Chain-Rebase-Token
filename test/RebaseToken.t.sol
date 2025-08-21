//SPDX-License-Identifier:MIT

pragma solidity ^0.8.19;

import {Test,console} from "forge-std/Test.sol";
import {RebaseToken} from "src/RebaseToken.sol";
import {Vault} from "src/Vault.sol";
import {IRebaseToken} from "src/interfaces/IRebaseToken.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";

contract RebaseTokenTest is Test{
    RebaseToken private rebaseToken;
    Vault private vault;

    address public owner = makeAddr("owner");
    address public user = makeAddr("user");
    function setUp() public{
        vm.startPrank(owner);
        rebaseToken = new RebaseToken();
        vault = new Vault(IRebaseToken(address(rebaseToken)));
        rebaseToken.grantMintAndBurnRole(address(vault));
        // (bool success,) = payable(address(vault)).call{value:1e18}("");
        vm.stopPrank();
    }
    function addRewardsToVault(uint256 rewardsAmount) public {
        (bool success,) = payable(address(vault)).call{value:rewardsAmount}("");
    }
    function testDepositLinear(uint256 amount)public{
        vm.assume(amount > 1e5);
        amount = bound(amount,1e5,type(uint96).max);
        // 1. deposit
        vm.startPrank(user);
        vm.deal(user,amount);
        vault.deposit{value: amount}();
        //2. check our rebase token balance
        uint256 startBalance = rebaseToken.balanceOf(user);
        console.log("startbalance: ",startBalance);
        assertEq(startBalance,amount,"error 1");
        //3. warp the time and check the balance again
        vm.warp(block.timestamp + 1 hours);
        uint256 middleBalance = rebaseToken.balanceOf(user);
        assertGt(middleBalance, startBalance);
        //4. warp the time again by the same amount and check the balance again
        vm.warp(block.timestamp + 1 hours);
        uint256 endBalance = rebaseToken.balanceOf(user);
        assertGt(endBalance,middleBalance);
        assertApproxEqAbs(endBalance - middleBalance , middleBalance - startBalance,1);
        vm.stopPrank();
    }
    function testRedeemStraightAway(uint256 amount) public{
        amount = bound(amount,1e5,type(uint96).max);
        vm.startPrank(user);
        vm.deal(user,amount);
        vault.deposit{value:amount}();
        assertEq(rebaseToken.balanceOf(user), amount);
        // redeem
        vault.redeem(type(uint256).max);
        assertEq(rebaseToken.balanceOf(user),0);
        assertEq(address(user).balance,amount);
        vm.stopPrank();
    }
    function testRedeemAfterTimePassed(uint256 depositAmount,uint256 time) public{
        time = bound(time,1000,type(uint96).max);
        depositAmount = bound(depositAmount,1e5,type(uint96).max);
        //1.deposit
        vm.deal(user, depositAmount);
        vm.prank(user);
        vault.deposit{value:depositAmount}();
        //2.time warp
        vm.warp(block.timestamp + time);
        uint256 balance = rebaseToken.balanceOf(user);
        //3.owner add rewards and user redeem the money
        vm.deal(owner, balance - depositAmount);
        vm.prank(owner);
        addRewardsToVault(balance - depositAmount);
        vm.prank(user);
        vault.redeem(type(uint256).max);
        uint256 ethbalance = address(user).balance;
        assertEq(ethbalance,balance);
        assertGt(ethbalance, depositAmount,"error : depositamout is greater!");
    }
    function testTransfer(uint256 amount,uint256 amountToSend) public{
        amount = bound(amount, 1e5 + 1e5, type(uint96).max);
        amountToSend = bound(amountToSend, 1e5, amount - 1e5);
        vm.deal(user,amount);
        vm.prank(user);
        vault.deposit{value:amount}();

        address user2 = makeAddr("user2");
        uint256 userBalance = rebaseToken.balanceOf(user);
        uint256 user2balance = rebaseToken.balanceOf(user2);
        assertEq(userBalance,amount);
        assertEq(user2balance,0);

        vm.prank(owner);
        rebaseToken.setInterestRate(4e10);

        vm.prank(user);
        rebaseToken.transfer(user2,amountToSend);
        uint256 userBalanceAfterTransfer = rebaseToken.balanceOf(user);
        uint256 user2balanceAfterTransfer = rebaseToken.balanceOf(user2);
        assertEq(userBalanceAfterTransfer, userBalance - amountToSend);
        assertEq(user2balanceAfterTransfer, amountToSend);

        uint256 userInterestRate = rebaseToken.getUserInterestRate(address(user));
        uint256 user2InterestRate = rebaseToken.getUserInterestRate(address(user2));
        assertEq(userInterestRate, user2InterestRate);
    }
    function testCannotSetInterestRate(uint256 newInterestRate) public {
        vm.prank(user);
        vm.expectPartialRevert(bytes4(Ownable.OwnableUnauthorizedAccount.selector));
        rebaseToken.setInterestRate(newInterestRate);
    }
    function testCannotMintAndBurn() public {
        vm.startPrank(user);
        vm.expectPartialRevert(IAccessControl.AccessControlUnauthorizedAccount.selector);
        rebaseToken.mint(user,100,rebaseToken.getInterestRate());
        vm.expectPartialRevert(IAccessControl.AccessControlUnauthorizedAccount.selector);        
        rebaseToken.burn(user,100);
        vm.stopPrank();
    }
    function testGetPrincipalAmount(uint256 amount)public{
        amount = bound(amount,1e5,type(uint96).max);
        vm.deal(user,amount);
        vm.prank(user);
        vault.deposit{value:amount}();
        assertEq(rebaseToken.principleBalanceOf(address(user)), amount);
    }
    function testInterestRateCanOnlyDecrease(uint256 newInterestRate) public{
        uint256 initalInterestRate = rebaseToken.getInterestRate();
        newInterestRate = bound(newInterestRate,initalInterestRate,type(uint96).max);
        vm.prank(owner);
        vm.expectPartialRevert(RebaseToken.RebaseToken_InterestRateCanOnlyDecrease.selector);
        rebaseToken.setInterestRate(newInterestRate);
        assertEq(rebaseToken.getInterestRate(),initalInterestRate);
    }
}