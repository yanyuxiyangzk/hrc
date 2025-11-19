// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

/**
 * @title HRCHeritageNFT
 * @dev HRC非遗通平台 - 非遗作品NFT智能合约
 *
 * 功能:
 * - ERC-721标准NFT铸造
 * - 元数据URI管理(IPFS)
 * - 版税自动分配(EIP-2981)
 * - 传承基金集成
 * - 转让和交易支持
 *
 * @author HRC Platform Team
 */
contract HRCHeritageNFT is ERC721URIStorage, Ownable, ReentrancyGuard {
    using Counters for Counters.Counter;

    // ============================================
    // 状态变量
    // ============================================

    Counters.Counter private _tokenIds;

    /// @dev 传承人地址映射 (tokenId => 传承人地址)
    mapping(uint256 => address) public heritageOwners;

    /// @dev 版税百分比 (tokenId => 版税基点, 10000基点 = 100%)
    mapping(uint256 => uint256) public royaltyPercentages;

    /// @dev 传承基金合约地址
    address public heritageFund;

    /// @dev 平台手续费百分比 (基点)
    uint256 public platformFeePercentage = 200; // 2%

    /// @dev 平台手续费接收地址
    address public platformFeeRecipient;

    /// @dev 最大版税百分比限制
    uint256 public constant MAX_ROYALTY_PERCENTAGE = 1000; // 10%

    // ============================================
    // 事件
    // ============================================

    event NFTMinted(
        uint256 indexed tokenId,
        address indexed heritageOwner,
        string metadataURI,
        uint256 royaltyPercentage
    );

    event RoyaltyPaid(
        uint256 indexed tokenId,
        address indexed recipient,
        uint256 amount
    );

    event PlatformFeePaid(
        uint256 amount,
        address indexed recipient
    );

    event HeritageFundUpdated(
        address indexed oldFund,
        address indexed newFund
    );

    // ============================================
    // 构造函数
    // ============================================

    /**
     * @dev 初始化HRC非遗NFT合约
     * @param _heritageFund 传承基金合约地址
     * @param _platformFeeRecipient 平台手续费接收地址
     */
    constructor(
        address _heritageFund,
        address _platformFeeRecipient
    ) ERC721("HRC Heritage NFT", "HRCNFT") {
        require(_heritageFund != address(0), "Invalid heritage fund address");
        require(_platformFeeRecipient != address(0), "Invalid platform fee recipient");

        heritageFund = _heritageFund;
        platformFeeRecipient = _platformFeeRecipient;
    }

    // ============================================
    // 核心功能
    // ============================================

    /**
     * @dev 铸造非遗作品NFT
     * @param heritageOwner 传承人地址
     * @param metadataURI IPFS元数据URI
     * @param royaltyPercentage 版税百分比(基点, 例如500 = 5%)
     * @return newTokenId 新铸造的NFT Token ID
     */
    function mintHeritageNFT(
        address heritageOwner,
        string memory metadataURI,
        uint256 royaltyPercentage
    ) public onlyOwner returns (uint256) {
        require(heritageOwner != address(0), "Invalid heritage owner address");
        require(bytes(metadataURI).length > 0, "Metadata URI cannot be empty");
        require(
            royaltyPercentage <= MAX_ROYALTY_PERCENTAGE,
            "Royalty percentage exceeds maximum"
        );

        _tokenIds.increment();
        uint256 newTokenId = _tokenIds.current();

        _safeMint(heritageOwner, newTokenId);
        _setTokenURI(newTokenId, metadataURI);

        heritageOwners[newTokenId] = heritageOwner;
        royaltyPercentages[newTokenId] = royaltyPercentage;

        emit NFTMinted(newTokenId, heritageOwner, metadataURI, royaltyPercentage);

        return newTokenId;
    }

    /**
     * @dev 批量铸造非遗作品NFT
     * @param heritageOwner 传承人地址
     * @param metadataURIs IPFS元数据URI数组
     * @param royaltyPercentage 统一版税百分比
     * @return tokenIds 新铸造的NFT Token ID数组
     */
    function batchMintHeritageNFT(
        address heritageOwner,
        string[] memory metadataURIs,
        uint256 royaltyPercentage
    ) public onlyOwner returns (uint256[] memory) {
        require(metadataURIs.length > 0, "Must provide at least one metadata URI");
        require(metadataURIs.length <= 50, "Cannot mint more than 50 NFTs at once");

        uint256[] memory tokenIds = new uint256[](metadataURIs.length);

        for (uint256 i = 0; i < metadataURIs.length; i++) {
            tokenIds[i] = mintHeritageNFT(
                heritageOwner,
                metadataURIs[i],
                royaltyPercentage
            );
        }

        return tokenIds;
    }

    // ============================================
    // 版税功能 (EIP-2981)
    // ============================================

    /**
     * @dev 获取NFT版税信息 (EIP-2981标准)
     * @param tokenId NFT Token ID
     * @param salePrice 销售价格
     * @return receiver 版税接收地址
     * @return royaltyAmount 版税金额
     */
    function royaltyInfo(uint256 tokenId, uint256 salePrice)
        external
        view
        returns (address receiver, uint256 royaltyAmount)
    {
        require(_exists(tokenId), "Token does not exist");

        receiver = heritageOwners[tokenId];
        royaltyAmount = (salePrice * royaltyPercentages[tokenId]) / 10000;
    }

    /**
     * @dev 支付版税给传承人
     * @param tokenId NFT Token ID
     */
    function payRoyalty(uint256 tokenId) external payable nonReentrant {
        require(_exists(tokenId), "Token does not exist");
        require(msg.value > 0, "Payment must be greater than zero");

        address heritageOwner = heritageOwners[tokenId];
        uint256 royaltyAmount = (msg.value * royaltyPercentages[tokenId]) / 10000;
        uint256 platformFee = (msg.value * platformFeePercentage) / 10000;
        uint256 remainingAmount = msg.value - royaltyAmount - platformFee;

        // 支付版税给传承人
        if (royaltyAmount > 0) {
            (bool royaltySuccess, ) = heritageOwner.call{value: royaltyAmount}("");
            require(royaltySuccess, "Royalty payment failed");
            emit RoyaltyPaid(tokenId, heritageOwner, royaltyAmount);
        }

        // 支付平台手续费
        if (platformFee > 0) {
            (bool feeSuccess, ) = platformFeeRecipient.call{value: platformFee}("");
            require(feeSuccess, "Platform fee payment failed");
            emit PlatformFeePaid(platformFee, platformFeeRecipient);
        }

        // 剩余金额发送到传承基金
        if (remainingAmount > 0) {
            (bool fundSuccess, ) = heritageFund.call{value: remainingAmount}("");
            require(fundSuccess, "Heritage fund payment failed");
        }
    }

    // ============================================
    // 管理功能
    // ============================================

    /**
     * @dev 更新传承基金地址
     * @param newFund 新的传承基金地址
     */
    function setHeritageFund(address newFund) external onlyOwner {
        require(newFund != address(0), "Invalid fund address");

        address oldFund = heritageFund;
        heritageFund = newFund;

        emit HeritageFundUpdated(oldFund, newFund);
    }

    /**
     * @dev 更新平台手续费百分比
     * @param newPercentage 新的手续费百分比(基点)
     */
    function setPlatformFeePercentage(uint256 newPercentage) external onlyOwner {
        require(newPercentage <= 500, "Platform fee cannot exceed 5%");
        platformFeePercentage = newPercentage;
    }

    /**
     * @dev 更新平台手续费接收地址
     * @param newRecipient 新的接收地址
     */
    function setPlatformFeeRecipient(address newRecipient) external onlyOwner {
        require(newRecipient != address(0), "Invalid recipient address");
        platformFeeRecipient = newRecipient;
    }

    /**
     * @dev 更新特定NFT的版税百分比
     * @param tokenId NFT Token ID
     * @param newPercentage 新的版税百分比
     */
    function updateRoyaltyPercentage(uint256 tokenId, uint256 newPercentage)
        external
        onlyOwner
    {
        require(_exists(tokenId), "Token does not exist");
        require(
            newPercentage <= MAX_ROYALTY_PERCENTAGE,
            "Royalty percentage exceeds maximum"
        );

        royaltyPercentages[tokenId] = newPercentage;
    }

    // ============================================
    // 查询功能
    // ============================================

    /**
     * @dev 获取当前NFT总数
     * @return 已铸造的NFT总数
     */
    function totalSupply() public view returns (uint256) {
        return _tokenIds.current();
    }

    /**
     * @dev 获取特定NFT的传承人地址
     * @param tokenId NFT Token ID
     * @return 传承人地址
     */
    function getHeritageOwner(uint256 tokenId) public view returns (address) {
        require(_exists(tokenId), "Token does not exist");
        return heritageOwners[tokenId];
    }

    /**
     * @dev 检查接口支持(EIP-165)
     * @param interfaceId 接口ID
     * @return 是否支持该接口
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override(ERC721URIStorage)
        returns (bool)
    {
        // EIP-2981: NFT Royalty Standard
        return interfaceId == 0x2a55205a || super.supportsInterface(interfaceId);
    }

    // ============================================
    // 接收ETH/MATIC
    // ============================================

    receive() external payable {}

    fallback() external payable {}
}
