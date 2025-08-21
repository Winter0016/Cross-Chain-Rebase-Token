//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
/**
 * @title RebaseToken
 * @author Phuc
 * @notice this is a cross-chain rebase token that incentivises users to deposit into a vault
 * @notice the interest rate in the smart contract can only decrease
 * @notice each user will have their own interest rate that is the global interest ate at the time of the depositing
 */

contract RebaseToken is ERC20,Ownable,AccessControl{
    error RebaseToken_InterestRateCanOnlyDecrease(uint256,uint256);

    event InterestRate(uint256);
    uint256 private s_interestRate = (5*PRECISION_FACTOR)/1e8; // represent for 0.00000005 (because 5 stands for 5e18) which means 0.000005%	
    mapping (address=>uint256) private s_userInterestRate;
    mapping (address => uint256) private s_userLastUpdateTimeStamp;
    uint256 private constant PRECISION_FACTOR = 1e18;
    bytes32 private constant MINT_AND_BURN_ROLE = keccak256("MINT_AND_BURN_ROLE");
    constructor() ERC20("Rebase Token","RBT") Ownable(msg.sender){
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MINT_AND_BURN_ROLE, msg.sender);
    }
    function grantMintAndBurnRole(address _account) external onlyOwner{
        _grantRole(MINT_AND_BURN_ROLE, _account);
    }
    function setInterestRate(uint256 _newInterestRate) external onlyOwner {
        if(_newInterestRate >= s_interestRate){
            revert RebaseToken_InterestRateCanOnlyDecrease(s_interestRate,_newInterestRate);
        }
        s_interestRate = _newInterestRate;
        emit InterestRate(_newInterestRate);
    }
    function mint(address _to,uint256 _amount,uint256 _interestRate) external onlyRole(MINT_AND_BURN_ROLE) {
        _mintAccruedInterest(_to);
        s_userInterestRate[_to] = _interestRate;
        _mint(_to,_amount);

    }
    function burn(address _from, uint256 _amount) external onlyRole(MINT_AND_BURN_ROLE){
        _mintAccruedInterest(_from);
        _burn(_from,_amount);
    }
    function updateAccruedInterestToUserBalance(address _user) external{
        uint256 previousPrincipleBalance = super.balanceOf(_user);
        // (2) calculate their current balance including any interest -> balanceOfs
        uint256 currentBalance = balanceOf(_user);
        // calculate the number of tokens that need to be minted to the user -> (2) - (1)
        uint256 balanceIncreaseAmount = currentBalance - previousPrincipleBalance;
        // call mint to mint the tokens to the user
        // set the users last updated timestamp
        s_userLastUpdateTimeStamp[_user] = block.timestamp;
        super._update(address(0),_user,balanceIncreaseAmount); // adding the increase token amount which user received from PREVIOUS interest rate.
    }


    function transfer(address _recipient,uint256 _amount) public override returns(bool){
        _mintAccruedInterest(msg.sender);
        _mintAccruedInterest(_recipient);
        if(_amount == type(uint256).max){
            _amount = balanceOf(msg.sender);
        }
        if(balanceOf(_recipient) == 0){
            s_userInterestRate[_recipient] =  s_userInterestRate[msg.sender];
        }
        return super.transfer(_recipient,_amount);

    }
    function transferFrom(address _sender, address _recipient, uint256 _amount) public override returns(bool){
        _mintAccruedInterest(msg.sender);
        _mintAccruedInterest(_recipient);
                if(_amount == type(uint256).max){
            _amount = balanceOf(msg.sender);
        }
        if(balanceOf(_recipient) == 0){
            s_userInterestRate[_recipient] =  s_userInterestRate[msg.sender];
        }
        return super.transferFrom(_sender,_recipient,_amount);
    }
    function balanceOf(address _user) public view override returns(uint256){
        // get the current principle balance of the user( number of tokens that have actually been minted to the user)
        //multiple the principle balance by the interest rate that has accumulated in the time since the balance was updated
        return (super.balanceOf(_user) * _calculateUserAccumulatedInterestSinceLastUpdate(_user)) / PRECISION_FACTOR; //why divide e18 because e18 * e18 = ??? but we need to display in e18 decimal so we divide e18
    }
    function _calculateUserAccumulatedInterestSinceLastUpdate(address _user) internal view returns(uint256 linearInterest){
        // calculate the interest that has accumulated since the last update
        // linear gorwth with time
        //1. calculate the time isnce the last update
        //2. calculate the amounnt of linear growth
        // (principal amount) + principal amount * user interest rate * time eplapsed => principal amount * (1 + (user interest * time eplapsed))
        // deposit 10 tokens
        // interest rate 0.5 token per second
        // time elapsed is 2 seconds
        // 10 + (10*0.5 * 2)
        uint256 timeElapsed = block.timestamp - s_userLastUpdateTimeStamp[_user];
        linearInterest = PRECISION_FACTOR + (s_userInterestRate[_user] * timeElapsed); //because s_userInterestRate is already at 18 decimal we can't just plus 1 with 18 decimal numbers so we put 1e18 instead so both are the same decimal
    }
    function _mintAccruedInterest(address _user) internal{
        //When user mint new tokens but they minted like once or twice,... before. this function is for updating user's balance token with their previous minted interest rate(it means that interest rate is now done ,no more apply) before they can mint a new one with possibly a new interest rate if market volatilizes
        // (1) find their current balance of rebase tokens that have been minted to the user
        uint256 previousPrincipleBalance = super.balanceOf(_user);
        // (2) calculate their current balance including any interest -> balanceOfs
        uint256 currentBalance = balanceOf(_user);
        // calculate the number of tokens that need to be minted to the user -> (2) - (1)
        uint256 balanceIncreaseAmount = currentBalance - previousPrincipleBalance;
        // call mint to mint the tokens to the user
        // set the users last updated timestamp
        s_userLastUpdateTimeStamp[_user] = block.timestamp;
        _mint(_user,balanceIncreaseAmount); // adding the increase token amount which user received from PREVIOUS interest rate.
    }
    function getInterestRate()external view returns(uint256){
        return s_interestRate;
    }
    function getUserInterestRate(address _user) external view returns(uint256){
        return s_userInterestRate[_user];
    }
    function principleBalanceOf(address _user) external view returns(uint256){
        return super.balanceOf(_user);
    }
}