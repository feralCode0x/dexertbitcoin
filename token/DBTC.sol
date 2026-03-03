// SPDX-License-Identifier: GPL-3.0-or-later
 pragma solidity ^0.8.17;

import "./ERC20/ERC20WithPermit.sol";
import { Ownable } from "../access/Ownable.sol";
import {SafeERC20} from "./ERC20/utils/SafeERC20.sol";
import {IERC20Upgradeable} from "./ERC20/IERC20Upgradeable.sol";
import "./ERC20/utils/SafeERC20Upgradeable.sol";
import "./ERC721/IERC721Upgradeable.sol";
contract DBTC is Ownable, ERC20WithPermit {
    using SafeERC20 for IERC20;
    using SafeERC20 for DBTC;
    using SafeERC20Upgradeable for IERC20Upgradeable;

    mapping(address => uint256) private _balances;

    mapping(address=> mapping(address => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;


    error ERC20InsufficientBalance(address sender, uint256 balance, uint256 needed);
    error ERC20InvalidReceiver(address receiver);
    
    constructor()  ERC20WithPermit('dbtcv2', 'dBTC') {}

    function mint(address to, uint256 amount) public virtual override onlyOwner {
        _mint(to, amount);        
    }

     /**
     * @dev Transfers a `value` amount of tokens from `from` to `to`, or alternatively mints (or burns) if `from`
     * (or `to`) is the zero address. All customizations to transfers, mints, and burns should be done by overriding
     * this function.
     *
     * Emits a {Transfer} event.
     */
    function _update(address from, address to, uint256 value) internal virtual {
        if (from == address(0)) {
            // Overflow check required: The rest of the code assumes that totalSupply never overflows
            _totalSupply += value;
        } else {
            uint256 fromBalance = _balances[from];
            if (fromBalance < value) {
                revert ERC20InsufficientBalance(from, fromBalance, value);
            }
            unchecked {
                // Overflow not possible: value <= fromBalance <= totalSupply.
                _balances[from] = fromBalance - value;
            }
        }

        if (to == address(0)) {
            unchecked {
                // Overflow not possible: value <= totalSupply or value <= fromBalance <= totalSupply.
                _totalSupply -= value;
            }
        } else {
            unchecked {
                // Overflow not possible: balance + value is at most totalSupply, which we know fits into a uint256.
                _balances[to] += value;
            }
        }

        emit Transfer(from, to, value);
    }

    /**
     * @dev Creates a `value` amount of tokens and assigns them to `account`, by transferring it from address(0).
     * Relies on the `_update` mechanism
     *
     * Emits a {Transfer} event with `from` set to the zero address.
     *
     * NOTE: This function is not virtual, {_update} should be overridden instead.
     */
    function _mint(address account, uint256 value) internal {
        if (account == address(0)) {
            revert ERC20InvalidReceiver(address(0));
        }
        _update(address(0), account, value);
    }

function burnFrom(address account, uint256 amount) external virtual override {
    uint256 currentAllowance = allowance[account][msg.sender];
    require(currentAllowance >= amount, "ERC20: burn amount exceeds allowance");
    
    // Llamamos al _burn interno que ya tiene tu contrato
    _approve(account, msg.sender, currentAllowance - amount);

    _burn(account, amount);
    
}
    /// @notice Allows the governance of the token contract to recover any ERC20
    ///         sent mistakenly to the token contract address.
    /// @param token The address of the token to be recovered.
    /// @param recipient The token recipient address that will receive recovered
    ///        tokens.
    /// @param amount The amount to be recovered.
    function recoverERC20(
        IERC20Upgradeable token,
        address recipient,
        uint256 amount
    ) external onlyOwner {
        token.safeTransfer(recipient, amount);
    }


    /// @notice Allows the governance of the TBTCVault to recover any ERC721
    ///         token sent mistakenly to the vault address.
    /// @param token Address of the recovered ERC721 token contract.
    /// @param recipient Address the recovered token should be sent to.
    /// @param tokenId Identifier of the recovered token.
    /// @param data Additional data.
    function recoverERC721(
        IERC721Upgradeable token,
        address recipient,
        uint256 tokenId,
        bytes calldata data
    ) external onlyOwner {
        token.safeTransferFrom(address(this), recipient, tokenId, data);
    }
} 

