// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../../src/fixed/SecureVault.sol";
import "../helpers/ReentrancyAttacker.sol";

contract ReentrancyFixTest is Test {
    SecureVault vault;
    address victim = makeAddr("victim");
    address hacker = makeAddr("hacker");

    function setUp() public {
        vault = new SecureVault();
        vm.deal(victim, 10 ether);
        vm.deal(hacker, 1 ether);

        vm.prank(victim);
        vault.deposit{value: 10 ether}();
    }

    function test_ExploitFailsOnSecureVault() public {
        vm.startPrank(hacker);
        ReentrancyAttacker attacker = new ReentrancyAttacker(address(vault));
        vm.expectRevert();
        attacker.attack{value: 1 ether}();
        vm.stopPrank();

        // Les fonds de la victime sont intacts
        assertEq(address(vault).balance, 10 ether);
    }

    function test_HonestUserCanStillWithdraw() public {
        vm.prank(victim);
        vault.withdraw();
        assertEq(victim.balance, 10 ether);
    }
}
