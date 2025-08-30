// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract StableCoin is ERC20 {
    address public admin;

    // Event to log minting actions
    event Mint(address indexed to, uint amount);

    constructor() ERC20("StableCoin", "STBL") {
        admin = msg.sender;
        _mint(admin, 1_000_000 * 10 ** decimals()); // Mint 1 million tokens to admin
    }

    // Mint new tokens
    function mint(address to, uint amount) external {
        require(msg.sender == admin, "only admin can mint");
        _mint(to, amount);
        emit Mint(to, amount); // Emit mint event
    }

    // Getter for admin address (optional)
    function getAdmin() external view returns (address) {
        return admin;
    }
}
