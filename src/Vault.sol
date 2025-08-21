//SPDX-License-Identifier:MIT
pragma solidity ^0.8.19;
import {IRebaseToken} from "src/interfaces/IRebaseToken.sol";
contract Vault{
    /**
     * we need to pass the token address to the constructor
     * create a deposit function that mints token to be the user equal to the amount of eth the user deposited
     * create a redeem function that burns token from the user and sends the user ETH
     * create a way to add rewards to the vault
     */
    error Vault_RedeemFailed();
    event Deposit(address indexed user,uint256 amount);
    event Redeem (address indexed user,uint256 amount);
    IRebaseToken private immutable i_rebaseToken;
    constructor(IRebaseToken _rebaseToken){
        i_rebaseToken = _rebaseToken;
    }

    receive()external payable{

    }

    function deposit() external payable{ // the input is gonna be eth,and user "SEND" eth so we can use payable here
        // we need to use the amount of eth the user has sent to mint tokens to the user
        uint256 InterestRate = i_rebaseToken.getInterestRate();
        i_rebaseToken.mint(msg.sender,msg.value,InterestRate);
        emit Deposit(msg.sender,msg.value);
    }
    function redeem(uint256 _amount)external{ // the input is token amount and user's "RECEIVE" ETH but payable is only for sending so there will be no payable attribute here.
        // 1. burn the token from the user
        if(_amount == type(uint256).max){
            _amount = i_rebaseToken.balanceOf(msg.sender);
        }
        i_rebaseToken.burn(msg.sender,_amount);
        // 2. we need to send the user ETH
        (bool success,)=payable(msg.sender).call{value:_amount}("");
        if(!success){
            revert Vault_RedeemFailed();
        }
        emit Redeem(msg.sender,_amount);
    }
    function getRebaseTokenAddress() external view returns(address){
        return address(i_rebaseToken);
    }
}