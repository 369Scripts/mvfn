// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import {Governor}                    from "@openzeppelin/contracts/governance/Governor.sol";
import {TimelockController}          from "@openzeppelin/contracts/governance/TimelockController.sol";
import {GovernorCountingSimple}      from "@openzeppelin/contracts/governance/extensions/GovernorCountingSimple.sol";
import {GovernorSettings}            from "@openzeppelin/contracts/governance/extensions/GovernorSettings.sol";
import {GovernorStorage}             from "@openzeppelin/contracts/governance/extensions/GovernorStorage.sol";
import {GovernorTimelockControl}     from "@openzeppelin/contracts/governance/extensions/GovernorTimelockControl.sol";
import {GovernorVotes}               from "@openzeppelin/contracts/governance/extensions/GovernorVotes.sol";
import {GovernorVotesQuorumFraction} from "@openzeppelin/contracts/governance/extensions/GovernorVotesQuorumFraction.sol";
import {IVotes}                      from "@openzeppelin/contracts/governance/utils/IVotes.sol";

/// @title  MVFNGovernor
/// @notice MRL-weighted DAO governance for the MVFN platform.
///
///         Parameters (all adjustable by the DAO via GovernorSettings):
///         - Voting delay:      1 day  after proposal creation
///         - Voting period:     7 days (FR-6.3)
///         - Proposal threshold: 50,000 MRL — must hold to create a proposal
///         - Quorum:            4% of circulating MRL supply (GovernorVotesQuorumFraction)
///         - Timelock:          OpenZeppelin TimelockController — executions are delayed
///
///         Founding governance (PRD assumption FR-6 / OQ-5):
///         A `foundingMultisig` address holds veto power over executed proposals
///         until MIN_UNIQUE_VOTERS (1,000) distinct wallets have cast at least
///         one on-chain vote. After that threshold is crossed the veto is
///         permanently renounced and governance is fully community-owned.
///
/// @custom:security-contact security@mvfn.io
contract MVFNGovernor is
    Governor,
    GovernorSettings,
    GovernorCountingSimple,
    GovernorStorage,
    GovernorVotes,
    GovernorVotesQuorumFraction,
    GovernorTimelockControl
{
    // ─── Founding governance ──────────────────────────────────────────────────
    /// @notice Minimum unique voter wallets before founding veto is lifted
    uint256 public constant MIN_UNIQUE_VOTERS = 1_000;

    /// @notice 3-of-5 founding multisig; veto power until MIN_UNIQUE_VOTERS reached
    address public foundingMultisig;

    /// @notice Count of distinct wallets that have cast at least one vote
    uint256 public uniqueVoterCount;

    /// @notice Whether a wallet has ever voted (for unique-voter tracking)
    mapping(address => bool) public hasVoted;

    /// @notice True once the veto is permanently lifted
    bool public foundingVetoLifted;

    // ─── Events ───────────────────────────────────────────────────────────────
    event FoundingVetoLifted(uint256 uniqueVoters);
    event ProposalVetoed(uint256 indexed proposalId, address indexed vetoer);

    // ─── Constructor ──────────────────────────────────────────────────────────
    /// @param _token            MoralToken address — must implement IVotes (ERC20Votes)
    /// @param _timelock         Deployed TimelockController
    /// @param _foundingMultisig 3-of-5 multisig address for founding veto
    constructor(
        IVotes              _token,
        TimelockController  _timelock,
        address             _foundingMultisig
    )
        Governor("MVFNGovernor")
        GovernorSettings(
            1 days,                  // voting delay
            7 days,                  // voting period (FR-6.3)
            50_000 * 10 ** 18        // proposal threshold: 50,000 MRL
        )
        GovernorVotes(_token)
        GovernorVotesQuorumFraction(4) // 4% quorum (configurable by DAO — FR-6.6)
        GovernorTimelockControl(_timelock)
    {
        foundingMultisig = _foundingMultisig;
    }

    // ─── Founding Veto ────────────────────────────────────────────────────────
    /// @notice Founding multisig can veto any queued proposal before it executes,
    ///         but only while uniqueVoterCount < MIN_UNIQUE_VOTERS.
    /// @dev    Calls internal _cancel which removes it from the timelock queue.
    function vetoProposal(
        address[] memory targets,
        uint256[] memory values,
        bytes[]   memory calldatas,
        bytes32          descriptionHash
    ) external returns (uint256 proposalId) {
        require(!foundingVetoLifted,         "MVFNGovernor: founding veto has been lifted");
        require(msg.sender == foundingMultisig, "MVFNGovernor: caller is not founding multisig");

        proposalId = _cancel(targets, values, calldatas, descriptionHash);
        emit ProposalVetoed(proposalId, msg.sender);
    }

    // ─── Unique voter tracking ────────────────────────────────────────────────
    /// @dev Hook into GovernorCountingSimple's vote path to track unique voters.
    ///      Once MIN_UNIQUE_VOTERS is reached the founding veto is permanently lifted.
    function _countVote(
        uint256 proposalId,
        address account,
        uint8   support,
        uint256 totalWeight,
        bytes memory params
    ) internal override(Governor, GovernorCountingSimple) returns (uint256) {
        uint256 weightCounted = super._countVote(proposalId, account, support, totalWeight, params);

        if (!hasVoted[account]) {
            hasVoted[account] = true;
            uniqueVoterCount++;

            if (!foundingVetoLifted && uniqueVoterCount >= MIN_UNIQUE_VOTERS) {
                foundingVetoLifted = true;
                emit FoundingVetoLifted(uniqueVoterCount);
            }
        }

        return weightCounted;
    }

    // ─── Required overrides ───────────────────────────────────────────────────
    function state(uint256 proposalId)
        public view
        override(Governor, GovernorTimelockControl)
        returns (ProposalState)
    {
        return super.state(proposalId);
    }

    function proposalNeedsQueuing(uint256 proposalId)
        public view
        override(Governor, GovernorTimelockControl)
        returns (bool)
    {
        return super.proposalNeedsQueuing(proposalId);
    }

    function proposalThreshold()
        public view
        override(Governor, GovernorSettings)
        returns (uint256)
    {
        return super.proposalThreshold();
    }

    function _propose(
        address[] memory targets,
        uint256[] memory values,
        bytes[]   memory calldatas,
        string    memory description,
        address          proposer
    )
        internal
        override(Governor, GovernorStorage)
        returns (uint256)
    {
        return super._propose(targets, values, calldatas, description, proposer);
    }

    function _queueOperations(
        uint256          proposalId,
        address[] memory targets,
        uint256[] memory values,
        bytes[]   memory calldatas,
        bytes32          descriptionHash
    )
        internal
        override(Governor, GovernorTimelockControl)
        returns (uint48)
    {
        return super._queueOperations(proposalId, targets, values, calldatas, descriptionHash);
    }

    function _executeOperations(
        uint256          proposalId,
        address[] memory targets,
        uint256[] memory values,
        bytes[]   memory calldatas,
        bytes32          descriptionHash
    )
        internal
        override(Governor, GovernorTimelockControl)
    {
        super._executeOperations(proposalId, targets, values, calldatas, descriptionHash);
    }

    function _cancel(
        address[] memory targets,
        uint256[] memory values,
        bytes[]   memory calldatas,
        bytes32          descriptionHash
    )
        internal
        override(Governor, GovernorTimelockControl)
        returns (uint256)
    {
        return super._cancel(targets, values, calldatas, descriptionHash);
    }

    function _executor()
        internal view
        override(Governor, GovernorTimelockControl)
        returns (address)
    {
        return super._executor();
    }
}
