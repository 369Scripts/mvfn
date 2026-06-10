// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import {AccessControl}   from "@openzeppelin/contracts/access/AccessControl.sol";
import {ERC1155}         from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {ERC1155Burnable} from "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155Burnable.sol";
import {ERC1155Pausable} from "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155Pausable.sol";
import {ERC1155Supply}   from "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155Supply.sol";
import {IERC20}          from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title  MVFNItems
/// @notice ERC-1155 multi-token contract for MVFN cosmetic items, achievement
///         badges, and scenario packs. Items are purchased by burning MRL tokens
///         (100% economic sink). Community badges can be batch-minted by the
///         protocol (MINTER_ROLE).
/// @custom:security-contact security@mvfn.io
contract MVFNItems is ERC1155, AccessControl, ERC1155Pausable, ERC1155Burnable, ERC1155Supply {

    // ─── Roles ────────────────────────────────────────────────────────────────
    bytes32 public constant URI_SETTER_ROLE = keccak256("URI_SETTER_ROLE");
    bytes32 public constant PAUSER_ROLE     = keccak256("PAUSER_ROLE");
    bytes32 public constant MINTER_ROLE     = keccak256("MINTER_ROLE");
    bytes32 public constant ADMIN_ROLE      = keccak256("ADMIN_ROLE");

    // ─── Item type constants ──────────────────────────────────────────────────
    uint256 public constant MORAL_ORDER_TITLE  = 1; // profile title cosmetic
    uint256 public constant INTEGRITY_FRAME    = 2; // avatar frame cosmetic
    uint256 public constant VISION_BADGE       = 3; // achievement badge
    uint256 public constant ADVANCED_SCENARIOS = 4; // purchasable scenario pack
    uint256 public constant SEASONAL_BADGE     = 5; // time-limited event badge

    // ─── Storage ──────────────────────────────────────────────────────────────
    IERC20 public mrlToken;

    /// @notice MRL price per unit for each item type (18-decimal token wei)
    mapping(uint256 => uint256) public itemPrices;

    /// @notice Max mintable supply per item type; 0 means unlimited
    mapping(uint256 => uint256) public maxSupplyPerItem;

    // ─── Events ───────────────────────────────────────────────────────────────
    event ItemPurchased(
        address indexed buyer,
        uint256 indexed itemId,
        uint256         quantity,
        uint256         mrlSpent
    );
    event ItemPriceSet(uint256 indexed itemId, uint256 mrlPrice);
    event MaxSupplySet(uint256 indexed itemId, uint256 maxSupply);

    // ─── Constructor ──────────────────────────────────────────────────────────
    /// @param defaultAdmin     Multisig / deployer
    /// @param pauser           Emergency pause key
    /// @param minter           GameVault / event distributor address
    /// @param mrlTokenAddress  Deployed MoralToken contract address
    constructor(
        address defaultAdmin,
        address pauser,
        address minter,
        address mrlTokenAddress
    ) ERC1155("ipfs://mvfn-items/{id}.json") {
        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        _grantRole(ADMIN_ROLE,        defaultAdmin);
        _grantRole(PAUSER_ROLE,       pauser);
        _grantRole(MINTER_ROLE,       minter);

        mrlToken = IERC20(mrlTokenAddress);

        // Default max supplies
        maxSupplyPerItem[MORAL_ORDER_TITLE]  = 10_000;
        maxSupplyPerItem[INTEGRITY_FRAME]    = 10_000;
        maxSupplyPerItem[VISION_BADGE]       = 50_000;
        maxSupplyPerItem[ADVANCED_SCENARIOS] = 0;       // unlimited
        maxSupplyPerItem[SEASONAL_BADGE]     = 5_000;
    }

    // ─── Admin ────────────────────────────────────────────────────────────────
    function pause()   public onlyRole(PAUSER_ROLE) { _pause(); }
    function unpause() public onlyRole(PAUSER_ROLE) { _unpause(); }

    function setURI(string memory newuri) public onlyRole(URI_SETTER_ROLE) {
        _setURI(newuri);
    }

    function setMRLToken(address mrlTokenAddress)
        external onlyRole(ADMIN_ROLE)
    {
        mrlToken = IERC20(mrlTokenAddress);
    }

    /// @notice Set the MRL cost for an item type
    function setItemPrice(uint256 itemId, uint256 mrlPrice)
        external onlyRole(ADMIN_ROLE)
    {
        itemPrices[itemId] = mrlPrice;
        emit ItemPriceSet(itemId, mrlPrice);
    }

    /// @notice Set max mintable supply for an item type (0 = unlimited)
    function setMaxSupply(uint256 itemId, uint256 maxSupply)
        external onlyRole(ADMIN_ROLE)
    {
        maxSupplyPerItem[itemId] = maxSupply;
        emit MaxSupplySet(itemId, maxSupply);
    }

    // ─── Purchase ─────────────────────────────────────────────────────────────
    /// @notice Buy an item by burning MRL. 100% of the MRL paid is burned —
    ///         items are a pure economic sink with no treasury leakage.
    /// @param itemId    One of the item type constants above
    /// @param quantity  Number of items to purchase
    function purchaseItem(uint256 itemId, uint256 quantity)
        external whenNotPaused
    {
        require(quantity > 0, "MVFNItems: quantity must be > 0");

        uint256 unitPrice = itemPrices[itemId];
        require(unitPrice > 0, "MVFNItems: item not for sale");

        uint256 totalCost = unitPrice * quantity;

        // Supply cap check
        uint256 cap = maxSupplyPerItem[itemId];
        if (cap > 0) {
            require(
                totalSupply(itemId) + quantity <= cap,
                "MVFNItems: max supply reached"
            );
        }

        // Pull MRL from buyer into this contract
        require(
            mrlToken.transferFrom(msg.sender, address(this), totalCost),
            "MVFNItems: MRL transfer failed"
        );

        // Burn 100% — call MoralToken.burn(amount) held by this contract
        _burnMRL(totalCost);

        _mint(msg.sender, itemId, quantity, "");
        emit ItemPurchased(msg.sender, itemId, quantity, totalCost);
    }

    // ─── Reward / Event Minting ───────────────────────────────────────────────
    /// @notice Batch-mint one item to each address in `recipients`.
    ///         Used for community events, launch rewards, and DAO initiatives.
    function batchMintReward(
        address[] calldata recipients,
        uint256            itemId
    ) external onlyRole(MINTER_ROLE) whenNotPaused {
        uint256 count = recipients.length;
        require(count > 0, "MVFNItems: empty recipients list");

        uint256 cap = maxSupplyPerItem[itemId];
        if (cap > 0) {
            require(
                totalSupply(itemId) + count <= cap,
                "MVFNItems: max supply reached"
            );
        }

        for (uint256 i = 0; i < count; ) {
            _mint(recipients[i], itemId, 1, "");
            unchecked { ++i; }
        }
    }

    /// @notice Single-address privileged mint (partnerships, genesis drops)
    function mint(
        address account,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public onlyRole(MINTER_ROLE) {
        _mint(account, id, amount, data);
    }

    /// @notice Batch privileged mint
    function mintBatch(
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) public onlyRole(MINTER_ROLE) {
        _mintBatch(to, ids, amounts, data);
    }

    // ─── Internal helpers ─────────────────────────────────────────────────────
    /// @dev Calls MoralToken.burn(amount) on tokens already held by this contract.
    ///      MoralToken inherits ERC20Burnable so `burn(uint256)` exists.
    function _burnMRL(uint256 amount) internal {
        (bool success, ) = address(mrlToken).call(
            abi.encodeWithSignature("burn(uint256)", amount)
        );
        require(success, "MVFNItems: MRL burn failed");
    }

    // ─── Required overrides ───────────────────────────────────────────────────
    function _update(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory values
    ) internal override(ERC1155, ERC1155Pausable, ERC1155Supply) {
        super._update(from, to, ids, values);
    }

    function supportsInterface(bytes4 interfaceId)
        public view override(ERC1155, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
