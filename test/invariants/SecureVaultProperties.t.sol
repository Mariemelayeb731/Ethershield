// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../../src/fixed/SecureVault.sol";

// ---------- FUZZING : valeurs aleatoires ----------
contract SecureVaultFuzzTest is Test {
    SecureVault vault;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        vault = new SecureVault();
    }

    // Deposer un montant quelconque puis retirer rend exactement ce montant
    function testFuzz_DepositThenWithdraw(uint256 amount) public {
        amount = bound(amount, 1, 1000 ether);
        vm.deal(alice, amount);

        vm.startPrank(alice);
        vault.deposit{value: amount}();
        vault.withdraw();
        vm.stopPrank();

        assertEq(alice.balance, amount);
        assertEq(vault.balances(alice), 0);
        assertEq(address(vault).balance, 0);
    }

    // Le retrait d'un utilisateur ne touche jamais l'argent des autres
    function testFuzz_UsersAreIsolated(uint256 a, uint256 b) public {
        a = bound(a, 1, 1000 ether);
        b = bound(b, 1, 1000 ether);
        vm.deal(alice, a);
        vm.deal(bob, b);

        vm.prank(alice);
        vault.deposit{value: a}();
        vm.prank(bob);
        vault.deposit{value: b}();

        vm.prank(alice);
        vault.withdraw();

        assertEq(alice.balance, a);
        assertEq(vault.balances(bob), b);
        assertEq(address(vault).balance, b);
    }
}

// ---------- INVARIANT : regle toujours vraie ----------
// Le "handler" joue des actions aleatoires (depots et retraits d'acteurs differents)
contract VaultHandler is Test {
    SecureVault public vault;
    address[] public actors;
    uint256 public ghostSum; // somme attendue des soldes, calculee par le handler

    constructor(SecureVault _vault) {
        vault = _vault;
        actors.push(makeAddr("actor1"));
        actors.push(makeAddr("actor2"));
        actors.push(makeAddr("actor3"));
    }

    function deposit(uint256 actorSeed, uint256 amount) external {
        address actor = actors[actorSeed % actors.length];
        amount = bound(amount, 1, 100 ether);
        vm.deal(actor, amount);

        vm.prank(actor);
        vault.deposit{value: amount}();
        ghostSum += amount;
    }

    function withdraw(uint256 actorSeed) external {
        address actor = actors[actorSeed % actors.length];
        uint256 bal = vault.balances(actor);
        if (bal == 0) return;

        vm.prank(actor);
        vault.withdraw();
        ghostSum -= bal;
    }
}

contract SecureVaultInvariantTest is Test {
    SecureVault vault;
    VaultHandler handler;

    function setUp() public {
        vault = new SecureVault();
        handler = new VaultHandler(vault);
        targetContract(address(handler));
    }

    // Regle : l'ETH detenu par le coffre est toujours egal a la somme des soldes
    function invariant_VaultBalanceEqualsSumOfBalances() public view {
        assertEq(address(vault).balance, handler.ghostSum());
    }
}
