// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import {AccessControl}   from "@openzeppelin/contracts/access/AccessControl.sol";
import {ERC20}           from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable}   from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Pausable}   from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import {ERC20Permit}     from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Votes}      from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import {Nonces}          from "@openzeppelin/contracts/utils/Nonces.sol";

/// @title  MoralToken (MRL)
/// @notice ERC-20 governance and reward token for the MVFN platform.
///         Hard-capped at 100 million MRL. Only the GameVault (MINTER_ROLE)
///         can mint. 10% of every GameVault spend is burned via the
///         burn / burnFrom mechanism inherited from ERC20Burnable.
///         Implements ERC20Votes so MRL balances are usable as voting weight
///         in MVFNGovernor (IVotes interface). Holders must call delegate()
///         to activate their voting power.
/// @custom:security-contact security@mvfn.io
contract MoralToken is ERC20, ERC20Burnable, ERC20Pausable, AccessControl, ERC20Permit, ERC20Votes {

    // Roles
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    // Supply cap: 100,000,000 MRL (18 decimals)
    uint256 public constant MAX_SUPPLY = 100_000_000 * 10**18;

    // Events
    event TokensMinted(address indexed to,   uint256 amount);
    event TokensBurned(address indexed from, uint256 amount);

    constructor(address defaultAdmin, address pauser, address minter)
        ERC20("MoralToken", "MRL")
        ERC20Permit("MoralToken")
    {
        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        _grantRole(PAUSER_ROLE, pauser);
        _grantRole(MINTER_ROLE, minter);
    }

    function pause()   public onlyRole(PAUSER_ROLE) { _pause(); }
    function unpause() public onlyRole(PAUSER_ROLE) { _unpause(); }

    /// @notice Mint new MRL — callable only by GameVault (MINTER_ROLE).
    function mint(address to, uint256 amount) public onlyRole(MINTER_ROLE) {
        require(totalSupply() + amount <= MAX_SUPPLY, "MoralToken: max supply exceeded");
        _mint(to, amount);
        emit TokensMinted(to, amount);
    }

    function burn(uint256 amount) public override {
        super.burn(amount);
        emit TokensBurned(msg.sender, amount);
    }

    function burnFrom(address account, uint256 amount) public override {
        super.burnFrom(account, amount);
        emit TokensBurned(account, amount);
    }

    // Required overrides
    function _update(address from, address to, uint256 value)
        internal override(ERC20, ERC20Pausable, ERC20Votes)
    {
        super._update(from, to, value);
    }

    function nonces(address owner)
        public view override(ERC20Permit, Nonces)
        returns (uint256)
    {
        return super.nonces(owner);
    }
}
