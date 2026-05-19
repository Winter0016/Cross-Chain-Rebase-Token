// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {RebaseToken} from "src/RebaseToken.sol";
import {RebaseTokenPool} from "src/RebaseTokenPool.sol";
import {Vault} from "src/Vault.sol";
import {IRebaseToken} from "src/interfaces/IRebaseToken.sol";
import {
    TokenAdminRegistry
} from "ccip.git/contracts/src/v0.8/ccip/tokenAdminRegistry/TokenAdminRegistry.sol";
import {
    IERC20
} from "ccip.git/contracts/src/v0.8/vendor/openzeppelin-solidity/v4.8.3/contracts/token/ERC20/IERC20.sol";
import {
    RegistryModuleOwnerCustom
} from "ccip.git/contracts/src/v0.8/ccip/tokenAdminRegistry/RegistryModuleOwnerCustom.sol";
import {
    IRouterClient
} from "ccip.git/contracts/src/v0.8/ccip/interfaces/IRouterClient.sol";
import {Client} from "ccip.git/contracts/src/v0.8/ccip/libraries/Client.sol";

address constant SEPOLIA_REGISTRY_MODULE_OWNER_CUSTOM = 0x62e731218d0D47305aba2BE3751E7EE9E5520790;
address constant SEPOLIA_TOKEN_ADMIN_REGISTRY = 0x95F29FEE11c5C55d26cCcf1DB6772DE953B37B82;
address constant SEPOLIA_ROUTER = 0x0BF3dE8c5D3e8A2B34D2BEeB17ABfCeBaf363A59;
address constant SEPOLIA_RNM_PROXY_ADDRESS = 0xba3f6251de62dED61Ff98590cB2fDf6871FbB991;
uint64 constant SEPOLIA_CHAIN_SELECTOR = 16015286601757825753;
address constant SEPOLIA_LINK_ADDRESS = 0x779877A7B0D9E8603169DdbD7836e478b4624789;

address constant ArbitrumSepolia_REGISTRY_MODULE_OWNER_CUSTOM = 0xE625f0b8b0Ac86946035a7729Aba124c8A64cf69;
address constant ArbitrumSepolia_TOKEN_ADMIN_REGISTRY = 0x8126bE56454B628a88C17849B9ED99dd5a11Bd2f;
address constant ArbitrumSepolia_ROUTER = 0x2a9C5afB0d0e4BAb2BCdaE109EC4b0c4Be15a165;
address constant ArbitrumSepolia_RNM_PROXY_ADDRESS = 0x9527E2d01A3064ef6b50c1Da1C0cC523803BCFF2;
uint64 constant ArbitrumSepolia_CHAIN_SELECTOR = 3478487238524512106;
address constant ArbitrumSepolia_LINK_ADDRESS = 0xb1D4538B4571d411F07960EF2838Ce337FE1E80E;

contract TokenAndPoolDeployerSepolia is Script {
    function run()
        external
        returns (RebaseToken rebaseToken, RebaseTokenPool rebaseTokenPool)
    {
        // Get network-specific addresses (router, registry, etc.)
        // CCIPLocalSimulatorFork ccipLocalSimulatorFork = new CCIPLocalSimulatorFork();
        // Register.NetworkDetails memory NetworkDetails = ccipLocalSimulatorFork.getNetworkDetails(block.chainid);

        vm.startBroadcast();

        // 1. Deploy the token
        rebaseToken = new RebaseToken();

        // 2. Deploy the pool that will mint/burn tokens
        rebaseTokenPool = new RebaseTokenPool(
            IERC20(address(rebaseToken)),
            new address[](0), //allow everyone
            SEPOLIA_RNM_PROXY_ADDRESS,
            SEPOLIA_ROUTER
        );

        // 3. Give the pool permission to mint and burn this token
        rebaseToken.grantMintAndBurnRole(address(rebaseTokenPool));

        // -----------------------------
        // Admin registration process
        // -----------------------------

        // 4. Register the token with the RegistryModuleOwnerCustom.
        // This step is like "signing up" the RebaseToken in the system.
        // It creates a pending admin entry in the TokenAdminRegistry,
        // but does not activate it yet.
        RegistryModuleOwnerCustom registryModuleOwnerCustom = RegistryModuleOwnerCustom(
                SEPOLIA_REGISTRY_MODULE_OWNER_CUSTOM
            );
        registryModuleOwnerCustom.registerAdminViaOwner(address(rebaseToken));
        // Self-service registration: RegistryModuleOwnerCustom will call rebaseToken.owner() (Ownable) to get the token admin (you).
        // It then proposes that address in TokenAdminRegistry (creates a pending admin entry).
        // NOTE: this does NOT immediately give control — the proposed admin (token owner) must call
        // TokenAdminRegistry.acceptAdminRole(address(rebaseToken)) to finish the process.

        // 5. Accept the admin role for the RebaseToken inside TokenAdminRegistry.
        // This is the confirmation step — the token (or its deployer)
        // acknowledges that the registry will manage its admin role.
        // Without this, the registration is incomplete.
        TokenAdminRegistry tokenAdminRegistry = TokenAdminRegistry(
            SEPOLIA_TOKEN_ADMIN_REGISTRY
        );
        tokenAdminRegistry.acceptAdminRole(address(rebaseToken)); //TokenAdminRegistry becomes the official admin for RebaseToken contract.

        // 6. Link the token to its pool in the registry.
        // Now the system knows that this RebaseToken uses this RebaseTokenPool.
        tokenAdminRegistry.setPool(
            address(rebaseToken),
            address(rebaseTokenPool)
        );
        vm.stopBroadcast();
    }
}

contract TokenAndPoolDeployerArbitrumSepolia is Script {
    function run()
        external
        returns (RebaseToken rebaseToken, RebaseTokenPool rebaseTokenPool)
    {
        // Get network-specific addresses (router, registry, etc.)
        // CCIPLocalSimulatorFork ccipLocalSimulatorFork = new CCIPLocalSimulatorFork();
        // Register.NetworkDetails memory NetworkDetails = ccipLocalSimulatorFork.getNetworkDetails(block.chainid);

        vm.startBroadcast();

        // 1. Deploy the token
        rebaseToken = new RebaseToken();

        // 2. Deploy the pool that will mint/burn tokens
        rebaseTokenPool = new RebaseTokenPool(
            IERC20(address(rebaseToken)),
            new address[](0), //allow everyone
            ArbitrumSepolia_RNM_PROXY_ADDRESS,
            ArbitrumSepolia_ROUTER
        );

        // 3. Give the pool permission to mint and burn this token
        rebaseToken.grantMintAndBurnRole(address(rebaseTokenPool));

        // -----------------------------
        // Admin registration process
        // -----------------------------

        // 4. Register the token with the RegistryModuleOwnerCustom.
        // This step is like "signing up" the RebaseToken in the system.
        // It creates a pending admin entry in the TokenAdminRegistry,
        // but does not activate it yet.
        RegistryModuleOwnerCustom registryModuleOwnerCustom = RegistryModuleOwnerCustom(
                ArbitrumSepolia_REGISTRY_MODULE_OWNER_CUSTOM
            );
        registryModuleOwnerCustom.registerAdminViaOwner(address(rebaseToken));
        // Self-service registration: RegistryModuleOwnerCustom will call rebaseToken.owner() (Ownable) to get the token admin (you).
        // It then proposes that address in TokenAdminRegistry (creates a pending admin entry).
        // NOTE: this does NOT immediately give control — the proposed admin (token owner) must call
        // TokenAdminRegistry.acceptAdminRole(address(rebaseToken)) to finish the process.

        // 5. Accept the admin role for the RebaseToken inside TokenAdminRegistry.
        // This is the confirmation step — the token (or its deployer)
        // acknowledges that the registry will manage its admin role.
        // Without this, the registration is incomplete.
        TokenAdminRegistry tokenAdminRegistry = TokenAdminRegistry(
            ArbitrumSepolia_TOKEN_ADMIN_REGISTRY
        );
        tokenAdminRegistry.acceptAdminRole(address(rebaseToken)); //TokenAdminRegistry becomes the official admin for RebaseToken contract.

        // 6. Link the token to its pool in the registry.
        // Now the system knows that this RebaseToken uses this RebaseTokenPool.
        tokenAdminRegistry.setPool(
            address(rebaseToken),
            address(rebaseTokenPool)
        );
        vm.stopBroadcast();
    }
}

contract SetPermissions is Script {
    function grantRole(address token, address pool) public {
        vm.startBroadcast();
        IRebaseToken(token).grantMintAndBurnRole(address(pool));
        vm.stopBroadcast();
    }
    function setAdmin(address token, address pool) public {
        // CCIPLocalSimulatorFork CCIPLocalSimulatorFork = new CCIPLocalSimulatorFork();
        // Register.NetworkDetails memory NetworkDetails = CCIPLocalSimulatorFork.getNetworkDetails(block.chainid);

        vm.startBroadcast();
        RegistryModuleOwnerCustom(SEPOLIA_REGISTRY_MODULE_OWNER_CUSTOM)
            .registerAdminViaOwner(token);

        TokenAdminRegistry(SEPOLIA_TOKEN_ADMIN_REGISTRY).acceptAdminRole(
            address(token)
        );

        TokenAdminRegistry(SEPOLIA_TOKEN_ADMIN_REGISTRY).setPool(
            address(token),
            address(pool)
        );
        vm.stopBroadcast();
    }
}

contract VaultDeployer is Script {
    function run(address _rebasetoken) external returns (Vault vault) {
        vm.startBroadcast();
        vault = new Vault(IRebaseToken(_rebasetoken));
        IRebaseToken(_rebasetoken).grantMintAndBurnRole(address(vault));
        vm.stopBroadcast();
    }
}

contract BridgeToArbitrum is Script {
    function run(
        address tokenAddress,
        address routerAddress,
        address linkAddress,
        uint64 destChainSelector
    ) external {
        // You run this script targeting the SEPOLIA RPC
        vm.startBroadcast(); // Uses your real wallet!

        // 1. Build your TokenAmounts array
        Client.EVMTokenAmount[]
            memory tokenToSendDetails = new Client.EVMTokenAmount[](1);
        tokenToSendDetails[0] = Client.EVMTokenAmount({
            token: tokenAddress,
            amount: 0.002 ether
        });

        // 2. Build the Message
        Client.EVM2AnyMessage memory message = Client.EVM2AnyMessage({
            receiver: abi.encode(msg.sender),
            data: "",
            tokenAmounts: tokenToSendDetails,
            extraArgs: Client._argsToBytes(
                Client.EVMExtraArgsV1({gasLimit: 500_000})
            ),
            feeToken: linkAddress
        });

        // 3. Approve Token and LINK
        IERC20(tokenAddress).approve(routerAddress, 0.005 ether);
        uint256 fee = IRouterClient(routerAddress).getFee(
            destChainSelector,
            message
        );
        IERC20(linkAddress).approve(routerAddress, fee);

        // 4. Send the cross-chain message
        IRouterClient(routerAddress).ccipSend(destChainSelector, message);

        vm.stopBroadcast();

        // AND THE SCRIPT ENDS HERE!
    }
}
