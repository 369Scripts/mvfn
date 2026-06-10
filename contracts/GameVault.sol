// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import {Ownable}         from "@openzeppelin/contracts/access/Ownable.sol";
import {Pausable}        from "@openzeppelin/contracts/utils/Pausable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

// ─── Interfaces ───────────────────────────────────────────────────────────────

/// @notice Stub interface for ZK proof verification.
/// @dev    Replace with the compiled Groth verifier contract once the
///         Circom quiz circuit is finalised in Phase 3.
///         Public inputs layout: [0] = courseId, [1] = score (uint256).
interface IZKVerifier {
    function verifyProof(
        uint256[2]    calldata a,
        uint256[2][2] calldata b,
        uint256[2]    calldata c,
        uint256[]     calldata publicInputs
    ) external view returns (bool valid);
}

/// @notice Subset of MoralToken needed by GameVault
interface IMoralToken {
    function mint(address to, uint256 amount) external;
    function burn(uint256 amount) external;
    function totalSupply() external view returns (uint256);
}

/// @notice Subset of CourseNFT needed by GameVault
interface ICourseNFT {
    function mintCredential(
        address        learner,
        uint256        courseId,
        string calldata pillarName,
        uint8          score
    ) external returns (uint256 tokenId);
}

// ─── GameVault ────────────────────────────────────────────────────────────────

/// @title  GameVault
/// @notice Core reward-distribution and anti-cheat contract for the MVFN dApp.
///
///         Responsibilities:
///         - Verify ZK proofs from the Circom quiz circuit (IZKVerifier hook)
///         - Enforce 24-hour claim cooldown per learner per course
///         - Track and update each learner's Moral Alignment Score (MAS 0–100)
///         - Apply MAS multiplier to base MRL rewards (1.0×, 1.5×, or 2.0×)
///         - Burn 10% of the gross reward before minting the net 90% to the learner
///         - Trigger CourseNFT credential mint on successful claim
///         - Handle daily check-in streaks with 2 MRL/day + 0.1 MRL streak bonus
///
/// @custom:security-contact security@mvfn.io
contract GameVault is Pausable, Ownable, ReentrancyGuard {

    // ─── Constants ────────────────────────────────────────────────────────────
    uint256 public constant COOLDOWN_PERIOD    = 24 hours;
    uint8   public constant PASSING_SCORE      = 75;           // minimum quiz score
    uint256 public constant BURN_PERCENT       = 10;           // 10% burned from gross reward
    uint256 public constant DAILY_CHECKIN_MRL  = 2  * 10**18; // 2 MRL
    uint256 public constant STREAK_BONUS_MRL   = 1  * 10**17; // 0.1 MRL per streak day
    uint256 public constant MAX_STREAK_DAYS    = 30;

    // MAS tier thresholds
    uint8  public constant MAS_TIER1_MAX = 33;  // ≤ 33  → 1.0× (bps: 100)
    uint8  public constant MAS_TIER2_MAX = 66;  // ≤ 66  → 1.5× (bps: 150)
    //                                          // > 66  → 2.0× (bps: 200)

    // ─── Contract references ──────────────────────────────────────────────────
    IMoralToken public moralToken;
    ICourseNFT  public courseNFT;
    IZKVerifier public zkVerifier;

    // ─── Storage ──────────────────────────────────────────────────────────────
    /// @notice Base MRL reward for each courseId (18-decimal wei)
    mapping(uint256 => uint256) public courseRewards;

    /// @notice Timestamp of last successful claim per learner per course
    mapping(address => mapping(uint256 => uint256)) public lastClaimed;

    /// @notice Moral Alignment Score (0–100) per learner
    mapping(address => uint8) public moralAlignmentScore;

    /// @notice Unix timestamp of learner's last daily check-in
    mapping(address => uint256) public lastCheckIn;

    /// @notice Current consecutive check-in streak (in days, capped at MAX_STREAK_DAYS)
    mapping(address => uint256) public checkInStreak;

    // ─── Events ───────────────────────────────────────────────────────────────
    event CourseRewardClaimed(
        address indexed learner,
        uint256 indexed courseId,
        uint256         rewardMinted,
        uint256         rewardBurned,
        uint256         tokenId,
        uint8           score,
        uint8           mas
    );
    event MASUpdated(address indexed learner, uint8 oldMAS, uint8 newMAS);
    event DailyCheckIn(address indexed learner, uint256 mrlAwarded, uint256 streak);
    event CourseRewardSet(uint256 indexed courseId, uint256 baseMRL);
    event ZKVerifierUpdated(address indexed newVerifier);

    // ─── Constructor ──────────────────────────────────────────────────────────
    /// @param initialOwner       Deployer / multisig
    /// @param moralTokenAddress  Deployed MoralToken contract
    /// @param courseNFTAddress   Deployed CourseNFT contract
    /// @param zkVerifierAddress  Deployed ZK verifier (stub or real Groth16)
    constructor(
        address initialOwner,
        address moralTokenAddress,
        address courseNFTAddress,
        address zkVerifierAddress
    ) Ownable(initialOwner) {
        moralToken = IMoralToken(moralTokenAddress);
        courseNFT  = ICourseNFT(courseNFTAddress);
        zkVerifier = IZKVerifier(zkVerifierAddress);
    }

    // ─── Admin ────────────────────────────────────────────────────────────────
    function pause()   public onlyOwner { _pause(); }
    function unpause() public onlyOwner { _unpause(); }

    /// @notice Set or update the base MRL reward for a course
    function setCourseReward(uint256 courseId, uint256 baseMRL)
        external onlyOwner
    {
        courseRewards[courseId] = baseMRL;
        emit CourseRewardSet(courseId, baseMRL);
    }

    /// @notice Hot-swap the ZK verifier — used when upgrading circuits
    function setZKVerifier(address newVerifier) external onlyOwner {
        zkVerifier = IZKVerifier(newVerifier);
        emit ZKVerifierUpdated(newVerifier);
    }

    function setMoralToken(address addr) external onlyOwner { moralToken = IMoralToken(addr); }
    function setCourseNFT(address addr)  external onlyOwner { courseNFT  = ICourseNFT(addr); }

    // ─── Core: Claim Course Reward ────────────────────────────────────────────
    /// @notice Claim MRL rewards and a soul-bound CourseNFT after passing a quiz.
    ///
    ///         Flow:
    ///         1. Validate score ≥ 75
    ///         2. Enforce 24-hour cooldown
    ///         3. Verify ZK proof (binds proof to courseId + score)
    ///         4. Update MAS (weighted moving average)
    ///         5. Compute gross reward = base × MAS multiplier
    ///         6. Burn 10% of gross reward
    ///         7. Mint 90% net reward to learner
    ///         8. Mint soul-bound CourseNFT credential
    ///
    /// @param courseId    Identifier of the completed course
    /// @param pillarName  MVFN moral pillar tag (e.g. "Integrity")
    /// @param score       Verified quiz score 0–100 (must be ≥ 75)
    /// @param zkProof     ABI-encoded proof:
    ///                    abi.encode(uint256[2] a, uint256[2][2] b,
    ///                               uint256[2] c, uint256[] publicInputs)
    ///                    publicInputs[0] = courseId, publicInputs[1] = score
    function claimCourseReward(
        uint256         courseId,
        string calldata pillarName,
        uint8           score,
        bytes calldata  zkProof
    ) external nonReentrant whenNotPaused {

        // 1. Passing threshold
        require(score >= PASSING_SCORE, "GameVault: score below passing threshold");

        // 2. Cooldown
        require(
            block.timestamp >= lastClaimed[msg.sender][courseId] + COOLDOWN_PERIOD,
            "GameVault: claim cooldown active"
        );

        // 3. ZK proof verification
        _verifyZKProof(zkProof, courseId, score);

        // 4. Record claim timestamp before any state changes (CEI pattern)
        lastClaimed[msg.sender][courseId] = block.timestamp;

        // 5. Update MAS
        uint8 oldMAS = moralAlignmentScore[msg.sender];
        uint8 newMAS = _computeNewMAS(oldMAS, score);
        moralAlignmentScore[msg.sender] = newMAS;
        if (newMAS != oldMAS) emit MASUpdated(msg.sender, oldMAS, newMAS);

        // 6. Compute gross reward
        uint256 baseReward = courseRewards[courseId];
        require(baseReward > 0, "GameVault: no reward set for this course");
        uint256 grossReward = _applyMASMultiplier(baseReward, newMAS);

        // 7. Split: 10% burn, 90% to learner
        uint256 burnAmount = (grossReward * BURN_PERCENT) / 100;
        uint256 netReward  = grossReward - burnAmount;

        // Mint burn share to this contract then immediately burn it
        // (avoids needing burnFrom approval from the learner)
        moralToken.mint(address(this), burnAmount);
        moralToken.burn(burnAmount);

        // Mint net reward directly to learner
        moralToken.mint(msg.sender, netReward);

        // 8. Mint soul-bound credential NFT
        uint256 tokenId = courseNFT.mintCredential(msg.sender, courseId, pillarName, score);

        emit CourseRewardClaimed(
            msg.sender,
            courseId,
            netReward,
            burnAmount,
            tokenId,
            score,
            newMAS
        );
    }

    // ─── Daily Check-In ───────────────────────────────────────────────────────
    /// @notice Claim the daily MRL check-in reward.
    ///         Base: 2 MRL/day.  Streak bonus: +0.1 MRL × (streak − 1), capped at 30 days.
    ///         Streak resets if more than 48 hours pass between check-ins.
    function dailyCheckIn() external nonReentrant whenNotPaused {
        uint256 last = lastCheckIn[msg.sender];
        require(
            block.timestamp >= last + 24 hours,
            "GameVault: already checked in today"
        );

        // Update streak counter
        bool    streakContinues = (last > 0) && (block.timestamp < last + 48 hours);
        uint256 streak = streakContinues ? checkInStreak[msg.sender] + 1 : 1;
        if (streak > MAX_STREAK_DAYS) streak = MAX_STREAK_DAYS;

        checkInStreak[msg.sender] = streak;
        lastCheckIn[msg.sender]   = block.timestamp;

        // reward = 2 MRL + 0.1 MRL × (streak − 1)
        uint256 bonus  = STREAK_BONUS_MRL * (streak - 1);
        uint256 reward = DAILY_CHECKIN_MRL + bonus;

        moralToken.mint(msg.sender, reward);
        emit DailyCheckIn(msg.sender, reward, streak);
    }

    // ─── Views ────────────────────────────────────────────────────────────────
    /// @notice Returns the MAS multiplier basis points for a learner.
    ///         100 bps = 1.0×  |  150 bps = 1.5×  |  200 bps = 2.0×
    function getMASMultiplier(address learner)
        public view returns (uint256 multiplierBps)
    {
        uint8 mas = moralAlignmentScore[learner];
        if (mas <= MAS_TIER1_MAX) return 100;
        if (mas <= MAS_TIER2_MAX) return 150;
        return 200;
    }

    // ─── Internal ─────────────────────────────────────────────────────────────

    /// @dev Decode and verify the ZK proof, then bind it to courseId + score
    ///      to prevent proof replay across different courses or altered scores.
    function _verifyZKProof(
        bytes calldata zkProof,
        uint256        courseId,
        uint8          score
    ) internal view {
        (
            uint256[2]    memory a,
            uint256[2][2] memory b,
            uint256[2]    memory c,
            uint256[]     memory publicInputs
        ) = abi.decode(zkProof, (uint256[2], uint256[2][2], uint256[2], uint256[]));

        require(
            zkVerifier.verifyProof(a, b, c, publicInputs),
            "GameVault: invalid ZK proof"
        );

        // Bind proof to this specific course and score
        require(
            publicInputs.length >= 2 &&
            publicInputs[0] == courseId &&
            publicInputs[1] == uint256(score),
            "GameVault: proof does not match course or score"
        );
    }

    /// @dev Weighted moving average: newMAS = (oldMAS × 80 + score × 20) / 100
    ///      Gives inertia to the score — a single quiz can't swing MAS wildly.
    ///      Result is clamped to [0, 100].
    function _computeNewMAS(uint8 currentMAS, uint8 score)
        internal pure returns (uint8)
    {
        uint256 newMAS = (uint256(currentMAS) * 80 + uint256(score) * 20) / 100;
        return uint8(newMAS > 100 ? 100 : newMAS);
    }

    /// @dev Multiply baseReward by the MAS tier multiplier (in basis points).
    function _applyMASMultiplier(uint256 baseReward, uint8 mas)
        internal pure returns (uint256)
    {
        uint256 bps;
        if      (mas <= MAS_TIER1_MAX) bps = 100;
        else if (mas <= MAS_TIER2_MAX) bps = 150;
        else                            bps = 200;
        return (baseReward * bps) / 100;
    }
}
