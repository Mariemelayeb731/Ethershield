// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract SecureAccess is Ownable {
    constructor() Ownable(msg.sender) {}

    receive() external payable {}

    function withdrawAll() external onlyOwner {
        (bool ok, ) = owner().call{value: address(this).balance}("");
        require(ok, "transfer failed");
    }
}
