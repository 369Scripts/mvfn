// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import {AccessControl}    from "@openzeppelin/contracts/access/AccessControl.sol";
import {IERC721}          from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ERC721}           from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721Pausable}   from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Pausable.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

// ─── ERC-5192 Interface ───────────────────────────────────────────────────────
/// @notice Minimal Soulbound NFT interface (EIP-5192)
/// @dev    https://eips.ethereum.org/EIPS/eip-5192
interface IERC5192 {
    /// @notice Emitted when the locking status changes to locked.
    event Locked(uint256 tokenId);
    /// @notice Emitted when the locking status changes to unlocked.
    event Unlocked(uint256 tokenId);
    /// @notice Returns the locking status of an NFT (true = soul-bound / non-transferable)
    function locked(uint256 tokenId) external view returns (bool);
}

/// @title  CourseNFT (CNFT)
/// @notice Soul-bound ERC-721 credential token for verified MVFN course completions.
///         Implements ERC-5192: every token is permanently locked — transfers,
///         approvals, and setApprovalForAll all revert.
///         Metadata lives on IPFS; on-chain struct stores verifiable credential data
///         for B2B employer lookups.
/// @custom:security-contact security@mvfn.io
contract CourseNFT is ERC721, ERC721URIStorage, ERC721Pausable, AccessControl, IERC5192 {

    // ─── Roles ────────────────────────────────────────────────────────────────
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    // ─── Token counter ────────────────────────────────────────────────────────
    uint256 private _nextTokenId;

    // ─── Credential struct ────────────────────────────────────────────────────
    struct CourseCredential {
        uint256 courseId;
        string  pillarName;
        uint8   score;        // 0–100
        uint64  completedAt;  // Unix timestamp
        address learner;
    }

    // ─── Storage ──────────────────────────────────────────────────────────────
    string private _baseTokenURI;

    /// @notice tokenId => credential data
    mapping(uint256 => CourseCredential) private _credentials;

    /// @notice learner address => list of their tokenIds
    mapping(address => uint256[]) private _learnerTokens;

    /// @notice learner => courseId => tokenId+1 (0 means never minted)
    ///         The +1 sentinel allows 0 to mean "not minted" while tokenId 0 is valid.
    mapping(address => mapping(uint256 => uint256)) private _courseTokenIndex;

    // ─── Events ───────────────────────────────────────────────────────────────
    event CredentialMinted(
        address indexed learner,
        uint256 indexed tokenId,
        uint256 indexed courseId,
        uint8           score
    );

    // ─── Constructor ──────────────────────────────────────────────────────────
    /// @param defaultAdmin   Multisig / deployer
    /// @param pauser         Emergency pause key
    /// @param minter         GameVault contract address
    /// @param baseTokenURI_  IPFS base URI, e.g. "ipfs://QmXxx/"
    constructor(
        address defaultAdmin,
        address pauser,
        address minter,
        string memory baseTokenURI_
    ) ERC721("CourseNFT", "CNFT") {
        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        _grantRole(PAUSER_ROLE, pauser);
        _grantRole(MINTER_ROLE, minter);
        _baseTokenURI = baseTokenURI_;
    }

    // ─── Admin ────────────────────────────────────────────────────────────────
    function pause()   public onlyRole(PAUSER_ROLE) { _pause(); }
    function unpause() public onlyRole(PAUSER_ROLE) { _unpause(); }

    function setBaseURI(string calldata newBaseURI)
        external onlyRole(DEFAULT_ADMIN_ROLE)
    {
        _baseTokenURI = newBaseURI;
    }

    // ─── ERC-5192: All tokens are permanently locked ──────────────────────────
    /// @inheritdoc IERC5192
    function locked(uint256 tokenId) external view override returns (bool) {
        _requireOwned(tokenId);
        return true; // every CourseNFT is permanently soul-bound
    }

    // ─── Soul-bound: Block all transfer/approval paths ────────────────────────
    function transferFrom(address, address, uint256)
        public pure override(ERC721, IERC721)
    {
        revert("CourseNFT: soul-bound token is non-transferable");
    }

    function safeTransferFrom(address, address, uint256, bytes memory)
        public pure override(ERC721, IERC721)
    {
        revert("CourseNFT: soul-bound token is non-transferable");
    }

    function approve(address, uint256)
        public pure override(ERC721, IERC721)
    {
        revert("CourseNFT: soul-bound token is non-transferable");
    }

    function setApprovalForAll(address, bool)
        public pure override(ERC721, IERC721)
    {
        revert("CourseNFT: soul-bound token is non-transferable");
    }

    // ─── Minting ──────────────────────────────────────────────────────────────
    /// @notice Mint a soul-bound credential to a learner.
    ///         Each learner may hold only one credential per courseId.
    /// @param learner     Receiving wallet address
    /// @param courseId    Identifier of the completed course
    /// @param pillarName  MVFN moral pillar (e.g. "Integrity")
    /// @param score       Verified quiz score (0–100)
    /// @return tokenId    The newly minted token ID
    function mintCredential(
        address        learner,
        uint256        courseId,
        string calldata pillarName,
        uint8          score
    ) external onlyRole(MINTER_ROLE) returns (uint256 tokenId) {
        require(
            _courseTokenIndex[learner][courseId] == 0,
            "CourseNFT: credential already minted for this course"
        );

        tokenId = _nextTokenId++;
        _safeMint(learner, tokenId);

        _credentials[tokenId] = CourseCredential({
            courseId:    courseId,
            pillarName:  pillarName,
            score:       score,
            completedAt: uint64(block.timestamp),
            learner:     learner
        });

        _learnerTokens[learner].push(tokenId);
        _courseTokenIndex[learner][courseId] = tokenId + 1; // sentinel +1

        emit Locked(tokenId);          // ERC-5192
        emit CredentialMinted(learner, tokenId, courseId, score);
    }

    // ─── Verification — B2B Employer API ─────────────────────────────────────
    /// @notice Check whether a learner has a verified credential for a course.
    /// @return exists  true if the credential exists
    /// @return cred    Full CourseCredential struct (tamper-proof on-chain data)
    function verifyCredential(address learner, uint256 courseId)
        external view
        returns (bool exists, CourseCredential memory cred)
    {
        uint256 idx = _courseTokenIndex[learner][courseId];
        if (idx == 0) return (false, cred);
        return (true, _credentials[idx - 1]);
    }

    /// @notice Return all token IDs held by a learner
    function learnerTokens(address learner)
        external view returns (uint256[] memory)
    {
        return _learnerTokens[learner];
    }

    /// @notice Return credential struct for a specific token
    function getCredential(uint256 tokenId)
        external view returns (CourseCredential memory)
    {
        _requireOwned(tokenId);
        return _credentials[tokenId];
    }

    // ─── URI ──────────────────────────────────────────────────────────────────
    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    // ─── Required overrides ───────────────────────────────────────────────────
    function _update(address to, uint256 tokenId, address auth)
        internal override(ERC721, ERC721Pausable)
        returns (address)
    {
        return super._update(to, tokenId, auth);
    }

    function tokenURI(uint256 tokenId)
        public view override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public view override(ERC721, ERC721URIStorage, AccessControl)
        returns (bool)
    {
        return
            interfaceId == type(IERC5192).interfaceId ||
            super.supportsInterface(interfaceId);
    }
}
