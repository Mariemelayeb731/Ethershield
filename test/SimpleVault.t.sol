// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/SimpleVault.sol";

contract SimpleVaultTest is Test {
    SimpleVault vault;
    address alice = makeAddr("alice");

    function setUp() public {
        vault = new SimpleVault();
        vm.deal(alice, 10 ether);
    }

    function test_Deposit() public {
        vm.prank(alice);
        vault.deposit{value: 1 ether}();
        assertEq(vault.balances(alice), 1 ether);
        assertEq(address(vault).balance, 1 ether);
    }

    function test_Withdraw() public {
        vm.startPrank(alice);
        vault.deposit{value: 1 ether}();
        vault.withdraw();
        vm.stopPrank();
        assertEq(vault.balances(alice), 0);
        assertEq(alice.balance, 10 ether);
    }

    function test_RevertWhen_WithdrawWithoutBalance() public {
        vm.prank(alice);
        vm.expectRevert("no balance");
        vault.withdraw();
    }
}
