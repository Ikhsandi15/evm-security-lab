// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title VulnerableVault
 * @notice Minimal ERC4626-style ETH vault with a classic First-Depositor
 *         Share Inflation vulnerability (no virtual shares / dead shares).
 */
contract VulnerableVault {
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    function deposit() external payable returns (uint256 shares) {
        uint256 assetsBefore = address(this).balance - msg.value;
        if (totalShares == 0) {
            shares = msg.value;
        } else {
            shares = (msg.value * totalShares) / assetsBefore;
        }
        require(shares > 0, "zero shares");
        totalShares += shares;
        sharesOf[msg.sender] += shares;
    }

    function withdraw(uint256 shares) external {
        require(sharesOf[msg.sender] >= shares, "insufficient shares");
        uint256 assets = (shares * address(this).balance) / totalShares;
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        (bool ok, ) = msg.sender.call{value: assets}("");
        require(ok, "eth transfer failed");
    }

    receive() external payable {}
}
