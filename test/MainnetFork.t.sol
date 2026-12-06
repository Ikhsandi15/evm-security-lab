// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IWETH {
    function deposit() external payable;
    function balanceOf(address account) external view returns (uint256);
}

interface VmFork {
    function deal(address who, uint256 newBalance) external;
    function prank(address msgSender) external;
}

contract MainnetForkTest {
    VmFork constant vm = VmFork(address(uint160(uint256(keccak256("hevm cheat code")))));
    IWETH constant WETH = IWETH(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2);

    function testWrapFakeETHOnMainnetFork() public {
        address tester = address(0x1337);
        vm.deal(tester, 100 ether);

        vm.prank(tester);
        WETH.deposit{value: 50 ether}();

        require(WETH.balanceOf(tester) == 50 ether, "WETH wrap failed");
    }
}
