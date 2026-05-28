// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract BlockBaseNFT is ERC721 {

    // State Variables

    address public owner;
    uint256 public mintPrice;
    uint256 public nextTokenId;
    uint256 public constant MAX_SUPPLY = 100;

    struct TokenData {
        string name;
        uint256 time;
    }

    mapping (uint256 => TokenData) private tokenData;
    mapping (address => uint256[]) private ownedTokens;

    // Events

    event Minted(address indexed to, uint256 indexed tokenId, string name);
    event MintPriceChange(uint256 newPrice);

    // Modifier

    modifier onlyOwner {
        require(msg.sender == owner, "Only owner can access this function");
        _;
    }

    // Constructors

    constructor() ERC721("BlockBaseNFT", "BBNFT") {
        owner = msg.sender;
        mintPrice = 0.001 ether;
        nextTokenId = 0;
    }

    // Functions

    // Allows user to mint NFTs

    function mint(string calldata name) public payable {
        require(nextTokenId < MAX_SUPPLY, "Max Supply reached! Cannot mint anymore tokens");
        require(bytes(name).length > 0, "Name cannont be empty");
        require(msg.value >= mintPrice, "Insufficient funds");

        uint256 currentId = nextTokenId;
        nextTokenId++;

        _safeMint(msg.sender, currentId);

        tokenData[currentId] = TokenData({
            name: name,
            time: block.timestamp
        });

        ownedTokens[msg.sender].push(currentId);

        emit Minted(msg.sender, currentId, name);

        if (msg.value > mintPrice){
            (bool refund, ) = payable (msg.sender).call{value: msg.value - mintPrice}("");
            require(refund, "Refund failed");
        }
    }

    // Allows owner to change the mint price

    function setMintPrice(uint256 newPrice) public onlyOwner {
        mintPrice = newPrice;
        emit MintPriceChange(newPrice);
    }

    // Allows owner to withdraw any deposits made

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance>0, "No balance to withdraw");

        (bool status, ) = payable (owner).call{value: balance}("");
        require(status, "Withdraw failed"); 
    }

    // Returns the tokens owned by a user

    function getOwnedTokens(address user) public view returns (uint256[] memory) {
        return ownedTokens[user];
    }

    // Returns the data associated with a token ID

    function getTokenData(uint256 tokenId) public view returns (string memory name, address tokenOwner, uint256 mintedAt) {
        TokenData memory data = tokenData[tokenId];
        address ownerof = ownerOf(tokenId);
        return (data.name, ownerof, data.time);        
    }

    // Returns value of max cap

    function maxSupply() external pure returns (uint256) {
        return MAX_SUPPLY;
    }
}