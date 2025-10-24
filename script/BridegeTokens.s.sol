// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {Script} from "forge-std/Script.sol";
import {IERC20} from "ccip.git/contracts/src/v0.8/vendor/openzeppelin-solidity/v4.8.3/contracts/token/ERC20/IERC20.sol";
import {Client} from "ccip.git/contracts/src/v0.8/ccip/libraries/Client.sol";
import {IRouterClient} from "ccip.git/contracts/src/v0.8/ccip/interfaces/IRouterClient.sol";

contract BridgeTokensScript is Script {
    function run(
        uint256 amountToBridge,
        address routerAddress,
        address receiveraddress,
        address tokentosend,
        address linktokenaddress,
        uint64 destinationChainSelector
    ) public{
        vm.startBroadcast();
    // struct EVM2AnyMessage {
    //     bytes receiver; // abi.encode(receiver address) for dest EVM chains
    //     bytes data; // Data payload
    //     EVMTokenAmount[] tokenAmounts; // Token transfers
    //     address feeToken; // Address of feeToken. address(0) means you will send msg.value.
    //     bytes extraArgs; // Populate this with _argsToBytes(EVMExtraArgsV2)
    // }
        Client.EVMTokenAmount[] memory tokenAmounts = new Client.EVMTokenAmount[](1);
        tokenAmounts[0] = Client.EVMTokenAmount({
            token: address(tokentosend),
            amount: amountToBridge
        });
        Client.EVM2AnyMessage memory message = Client.EVM2AnyMessage({
            receiver:abi.encode(receiveraddress),
            data:"",
            tokenAmounts: tokenAmounts,
            feeToken: address(linktokenaddress), // Use native token for fees
            extraArgs: Client._argsToBytes(Client.EVMExtraArgsV1({
                gasLimit: 0
            })) 
        });
        uint256 ccipFee = IRouterClient(routerAddress).getFee(destinationChainSelector, message);
        IERC20(linktokenaddress).approve(routerAddress, ccipFee);
        IERC20(tokentosend).approve(routerAddress, amountToBridge);
        IRouterClient(routerAddress).ccipSend(destinationChainSelector, message);
        vm.stopBroadcast();
    }
}