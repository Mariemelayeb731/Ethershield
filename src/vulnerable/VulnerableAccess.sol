// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice CONTRAT VOLONTAIREMENT VULNERABLE - usage pedagogique uniquement.
contract VulnerableAccess {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    receive() external payable {}

    // FAILLE : aucune verification, tout le monde peut changer le proprietaire
    function setOwner(address newOwner) external {
        owner = newOwner;
    }

    function withdrawAll() external {
        require(msg.sender == owner, "not owner");
        (bool ok, ) = owner.call{value: address(this).balance}("");
        require(ok, "transfer failed");
    }
}
