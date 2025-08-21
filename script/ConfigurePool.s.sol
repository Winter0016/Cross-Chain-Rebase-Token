// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {Script} from "forge-std/Script.sol";
import {TokenPool} from "ccip.git/contracts/src/v0.8/ccip/pools/TokenPool.sol";
import {RateLimiter} from "ccip.git/contracts/src/v0.8/ccip/libraries/RateLimiter.sol";
contract ConfigurePoolScript is Script {
    function run(address localPool,uint64 remoteChainSelector,address remotePool,address remoteToken,bool outboundRateLimiterIsEnabled,uint128 outboundRateLimiterCapacity,uint128 outboundRateLimiterRate,bool inboundRateLimiterIsEnabled,uint128 inboundRateLimiterCapacity,uint128 inboundRateLimiterRate
) external{
        vm.startBroadcast();
        TokenPool.ChainUpdate[] memory chains = new TokenPool.ChainUpdate[](1);
        bytes memory remotePoolAddress = abi.encode(address(remotePool));
        bytes memory remoteTokenAddress = abi.encode(address(remoteToken));
        chains[0] = TokenPool.ChainUpdate({
            remoteChainSelector: remoteChainSelector,
            allowed:true,
            remotePoolAddress: remotePoolAddress,
            remoteTokenAddress: remoteTokenAddress,
            outboundRateLimiterConfig: RateLimiter.Config({
                isEnabled: outboundRateLimiterIsEnabled,
                capacity: outboundRateLimiterCapacity,
                rate: outboundRateLimiterRate
            }),
            inboundRateLimiterConfig: RateLimiter.Config({
                isEnabled: inboundRateLimiterIsEnabled,
                capacity: inboundRateLimiterCapacity,
                rate: inboundRateLimiterRate
            })
        });
        TokenPool(address(localPool)).applyChainUpdates(chains);
        vm.stopBroadcast();
    }
}