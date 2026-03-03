// SPDX-License-Identifier: GPL-3.0-only

pragma solidity ^0.8.0;

/// @notice Interface of the TBTCVault contract.
/// @dev See vault/DBTCVault.sol
interface IDBTCVault {
    /// @dev See {TBTCVault#optimisticMintingRequests}
    function optimisticMintingRequests(uint256 depositKey)
        external
        returns (uint64 requestedAt, uint64 finalizedAt);

    /// @dev See {TBTCVault#optimisticMintingFeeDivisor}
    function optimisticMintingFeeDivisor() external view returns (uint32);

    /// @dev See {TBTCVault#tbtcToken}
    function dbtcToken() external view returns (address);

    /// @dev See {TBTCVault#unmint}
    function unmint(uint256 amount) external;
}