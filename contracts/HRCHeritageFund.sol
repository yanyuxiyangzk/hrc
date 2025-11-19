// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

/**
 * @title HRCHeritageFund
 * @dev HRC传承基金智能合约
 *
 * 功能:
 * - 接收NFT交易收益
 * - 按规则分配给传承人
 * - 资金提取管理
 * - 应急暂停机制
 *
 * @author HRC Platform Team
 */
contract HRCHeritageFund is Ownable, ReentrancyGuard, Pausable {
    // ============================================
    // 状态变量
    // ============================================

    /// @dev 传承人收益余额
    mapping(address => uint256) public balances;

    /// @dev 总存款金额
    uint256 public totalDeposits;

    /// @dev 总提款金额
    uint256 public totalWithdrawals;

    /// @dev 最小提款金额
    uint256 public minimumWithdrawal = 0.01 ether;

    // ============================================
    // 事件
    // ============================================

    event FundDeposited(
        address indexed from,
        uint256 amount,
        uint256 timestamp
    );

    event FundAllocated(
        address indexed recipient,
        uint256 amount,
        string reason
    );

    event FundWithdrawn(
        address indexed recipient,
        uint256 amount,
        uint256 timestamp
    );

    event MinimumWithdrawalUpdated(
        uint256 oldAmount,
        uint256 newAmount
    );

    // ============================================
    // 构造函数
    // ============================================

    constructor() {
        // 初始化时无需特殊配置
    }

    // ============================================
    // 核心功能
    // ============================================

    /**
     * @dev 分配资金给传承人
     * @param recipient 接收地址
     * @param amount 分配金额
     * @param reason 分配原因
     */
    function allocateFunds(
        address recipient,
        uint256 amount,
        string memory reason
    ) external onlyOwner {
        require(recipient != address(0), "Invalid recipient address");
        require(amount > 0, "Amount must be greater than zero");
        require(
            address(this).balance >= amount,
            "Insufficient contract balance"
        );

        balances[recipient] += amount;

        emit FundAllocated(recipient, amount, reason);
    }

    /**
     * @dev 批量分配资金
     * @param recipients 接收地址数组
     * @param amounts 分配金额数组
     * @param reason 分配原因
     */
    function batchAllocateFunds(
        address[] memory recipients,
        uint256[] memory amounts,
        string memory reason
    ) external onlyOwner {
        require(
            recipients.length == amounts.length,
            "Recipients and amounts length mismatch"
        );
        require(recipients.length > 0, "Must provide at least one recipient");

        uint256 totalAmount = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            totalAmount += amounts[i];
        }

        require(
            address(this).balance >= totalAmount,
            "Insufficient contract balance"
        );

        for (uint256 i = 0; i < recipients.length; i++) {
            require(recipients[i] != address(0), "Invalid recipient address");
            require(amounts[i] > 0, "Amount must be greater than zero");

            balances[recipients[i]] += amounts[i];

            emit FundAllocated(recipients[i], amounts[i], reason);
        }
    }

    /**
     * @dev 传承人提取资金
     */
    function withdraw() external nonReentrant whenNotPaused {
        uint256 amount = balances[msg.sender];

        require(amount > 0, "No funds available for withdrawal");
        require(
            amount >= minimumWithdrawal,
            "Amount below minimum withdrawal threshold"
        );

        balances[msg.sender] = 0;
        totalWithdrawals += amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Withdrawal failed");

        emit FundWithdrawn(msg.sender, amount, block.timestamp);
    }

    /**
     * @dev 部分提取资金
     * @param amount 提取金额
     */
    function withdrawPartial(uint256 amount)
        external
        nonReentrant
        whenNotPaused
    {
        require(amount > 0, "Amount must be greater than zero");
        require(
            amount >= minimumWithdrawal,
            "Amount below minimum withdrawal threshold"
        );
        require(
            balances[msg.sender] >= amount,
            "Insufficient balance"
        );

        balances[msg.sender] -= amount;
        totalWithdrawals += amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Withdrawal failed");

        emit FundWithdrawn(msg.sender, amount, block.timestamp);
    }

    // ============================================
    // 管理功能
    // ============================================

    /**
     * @dev 更新最小提款金额
     * @param newMinimum 新的最小提款金额
     */
    function setMinimumWithdrawal(uint256 newMinimum) external onlyOwner {
        uint256 oldMinimum = minimumWithdrawal;
        minimumWithdrawal = newMinimum;

        emit MinimumWithdrawalUpdated(oldMinimum, newMinimum);
    }

    /**
     * @dev 暂停合约(应急功能)
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @dev 恢复合约
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    /**
     * @dev 应急提取(仅合约所有者)
     * @param recipient 接收地址
     * @param amount 提取金额
     */
    function emergencyWithdraw(address recipient, uint256 amount)
        external
        onlyOwner
        whenPaused
    {
        require(recipient != address(0), "Invalid recipient address");
        require(amount > 0, "Amount must be greater than zero");
        require(
            address(this).balance >= amount,
            "Insufficient contract balance"
        );

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Emergency withdrawal failed");
    }

    // ============================================
    // 查询功能
    // ============================================

    /**
     * @dev 查询传承人可提取余额
     * @param account 传承人地址
     * @return 可提取余额
     */
    function getBalance(address account) public view returns (uint256) {
        return balances[account];
    }

    /**
     * @dev 查询合约总余额
     * @return 合约总余额
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @dev 查询未分配资金(合约余额 - 已分配未提取)
     * @return 未分配资金
     */
    function getUnallocatedFunds() public view returns (uint256) {
        uint256 allocatedBalance = totalDeposits - totalWithdrawals;
        uint256 contractBalance = address(this).balance;

        if (contractBalance > allocatedBalance) {
            return contractBalance - allocatedBalance;
        }
        return 0;
    }

    // ============================================
    // 接收资金
    // ============================================

    /**
     * @dev 接收资金(从NFT合约或其他来源)
     */
    receive() external payable {
        totalDeposits += msg.value;
        emit FundDeposited(msg.sender, msg.value, block.timestamp);
    }

    fallback() external payable {
        totalDeposits += msg.value;
        emit FundDeposited(msg.sender, msg.value, block.timestamp);
    }
}
