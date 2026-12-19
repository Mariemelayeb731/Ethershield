// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import "../../src/fixed/SecureAccess.sol";

contract AccessControlFixTest is Test {
    SecureAccess access;
    address owner = makeAddr("owner");
    address hacker = makeAddr("hacker");

    function setUp() public {
        vm.prank(owner);
        access = new SecureAccess();
        vm.deal(address(access), 5 ether);
    }

    function test_HackerCannotTakeOwnership() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, hacker));
        vm.prank(hacker);
        access.transferOwnership(hacker);
    }

    function test_HackerCannotWithdraw() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, hacker));
        vm.prank(hacker);
        access.withdrawAll();
        assertEq(address(access).balance, 5 ether);
    }

    function test_OwnerCanStillWithdraw() public {
        vm.prank(owner);
        access.withdrawAll();
        assertEq(owner.balance, 5 ether);
    }
}
