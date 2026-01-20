// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/**
 * @title BasicNft
 * @author Samir Ben Bouker
 * @notice A minimal ERC721 NFT contract with on-chain token URI storage
 * @dev
 *  - Inherits from OpenZeppelin's ERC721 implementation
 *  - Stores token URIs in a mapping (not using ERC721URIStorage)
 *  - Intended for learning and demonstration purposes
 */
contract BasicNft is ERC721 {
    ///////////////////////
    /// STATE VARIABLES ///
    ///////////////////////

    /// @notice Counter for the next token ID to be minted
    uint256 private sTokenCounter;

    /// @notice Mapping from tokenId to token URI metadata
    mapping(uint256 => string) private sTokenIdToUri;

    //////////////////////
    /// CONSTRUCTOR ///
    //////////////////////

    /**
     * @notice Initializes the ERC721 with name and symbol
     * @dev Name = "Dogie", Symbol = "DOG"
     */
    constructor() ERC721("Dogie", "DOG") {}

    //////////////////////////
    /// EXTERNAL FUNCTIONS ///
    //////////////////////////

    /**
     * @notice Mints a new NFT to the caller
     * @dev
     *  - Stores the token URI in a mapping
     *  - Uses `_safeMint` to ensure compatibility with ERC721Receiver contracts
     *
     * @param _tokenUri URI pointing to the token metadata (IPFS / HTTPS / JSON)
     */
    function mintNft(string memory _tokenUri) public {
        // @dev Associate tokenId with its metadata URI
        sTokenIdToUri[sTokenCounter] = _tokenUri;

        // @dev Safely mint the NFT to the caller
        _safeMint(msg.sender, sTokenCounter);

        // @dev Increment token counter for the next mint
        sTokenCounter++;
    }

    ////////////////////
    /// VIEW FUNCTIONS ///
    ////////////////////

    /**
     * @notice Returns the metadata URI for a given token ID
     * @dev Overrides ERC721 `tokenURI` to use custom storage mapping
     *
     * @param _tokenId The NFT token ID
     * @return Token metadata URI
     */
    function tokenURI(uint256 _tokenId)
        public
        view
        override
        returns (string memory)
    {
        return sTokenIdToUri[_tokenId];
    }
}
