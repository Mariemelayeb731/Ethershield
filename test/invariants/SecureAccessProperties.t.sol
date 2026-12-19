// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import "../../src/fixed/SecureAccess.sol";

// ---------- FUZZING : adresses aleatoires ----------
contract SecureAccessFuzzTest is Test {
    SecureAccess access;
    address owner = makeAddr("owner");

    function setUp() public {
        vm.prank(owner);
        access = new SecureAccess();
        vm.deal(address(access), 5 ether);
    }

    // Aucune adresse autre que le proprietaire ne peut retirer
    function testFuzz_OnlyOwnerCanWithdraw(address caller) public {
        vm.assume(caller != owner);

        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, caller));
        vm.prank(caller);
        access.withdrawAll();

        assertEq(address(access).balance, 5 ether);
    }

    // Aucune adresse autre que le proprietaire ne peut prendre le controle
    function testFuzz_OnlyOwnerCanTransferOwnership(address caller) public {
        vm.assume(caller != owner);

        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, caller));
        vm.prank(caller);
        access.transferOwnership(caller);

        assertEq(access.owner(), owner);
    }
}

// ---------- INVARIANT : regle toujours vraie ----------
contract AccessHandler is Test {
    SecureAccess public access;
    address public initialOwner;

    constructor(SecureAccess _access, address _owner) {
        access = _access;
        initialOwner = _owner;
    }

    function tryTakeOwnership(address caller) external {
        if (caller == initialOwner) return;
        vm.prank(caller);
        try access.transferOwnership(caller) {} catch {}
    }

    function tryWithdraw(address caller) external {
        if (caller == initialOwner) return;
        vm.prank(caller);
        try access.withdrawAll() {} catch {}
    }
}

contract SecureAccessInvariantTest is Test {
    SecureAccess access;
    AccessHandler handler;
    address owner = makeAddr("owner");

    function setUp() public {
        vm.prank(owner);
        access = new SecureAccess();
        vm.deal(address(access), 5 ether);

        handler = new AccessHandler(access, owner);
        targetContract(address(handler));
    }

    // Regle 1 : le proprietaire ne change jamais sans son accord
    function invariant_OwnerNeverChanges() public view {
        assertEq(access.owner(), owner);
    }

    // Regle 2 : personne d'autre ne peut vider le contrat
    function invariant_FundsAreNeverStolen() public view {
        assertEq(address(access).balance, 5 ether);
    }
}
