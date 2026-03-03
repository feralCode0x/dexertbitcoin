// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

interface IReceiveApproval {

    function receiveApproval(
        address _from,
        uint256 _amount,
        address _token,
        bytes calldata _extraData
    ) external;
}