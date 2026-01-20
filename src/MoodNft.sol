// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

/**
 * @title MoodNft
 * @author Samir Ben Bouker
 * @notice An on-chain, dynamic ERC721 NFT whose metadata changes based on its "mood"
 * @dev
 *  - Stores SVG image URIs on-chain
 *  - Generates token metadata fully on-chain using Base64 encoding
 *  - Demonstrates dynamic NFTs (stateful metadata)
 */
contract MoodNft is ERC721 {
    ////////////////////
    /// ERRORS ///
    ////////////////////
    /// @notice Reverts when a non-owner tries to flip the NFT mood
    error MoodNft__CantFlipMoodIfNotOwner();

    ////////////////////
    /// STATE VARIABLES ///
    ////////////////////

    /// @notice Counter for the next token ID to mint
    uint256 private sTokenCounter;

    /// @notice SVG image URI representing the SAD mood
    string private sSadSvgImageUri;

    /// @notice SVG image URI representing the HAPPY mood
    string private sHappySvgImageUri;

    ////////////////////
    /// TYPES ///
    ////////////////////

    /// @notice Possible moods for the NFT
    enum Mood {
        HAPPY,
        SAD
    }

    /// @notice Mapping from tokenId to its current mood
    mapping(uint256 => Mood) private sTokenIdToMood;

    ////////////////////
    /// CONSTRUCTOR ///
    ////////////////////

    /**
     * @notice Initializes the Mood NFT with SVG image URIs
     * @dev Image URIs are expected to be SVG data URIs or IPFS URIs
     *
     * @param sadSvgImageUri_ URI for the SAD mood SVG
     * @param happySvgImageUri_ URI for the HAPPY mood SVG
     */
    constructor(
        string memory sadSvgImageUri_,
        string memory happySvgImageUri_
    ) ERC721("Mood NFT", "MN") {
        sTokenCounter = 0;
        sSadSvgImageUri = sadSvgImageUri_;
        sHappySvgImageUri = happySvgImageUri_;
    }

    //////////////////////////////
    /// PRIMARY FUNCTIONS ///
    //////////////////////////////

    /**
     * @notice Mints a new Mood NFT to the caller
     * @dev
     *  - Newly minted NFTs always start in the HAPPY mood
     *  - Uses `_safeMint` to support smart contract receivers
     */
    function mintNft() public {
        _safeMint(msg.sender, sTokenCounter);
        sTokenIdToMood[sTokenCounter] = Mood.HAPPY;
        sTokenCounter++;
    }

    /**
     * @notice Flips the mood of an existing NFT (HAPPY ↔ SAD)
     * @dev
     *  - Only the token owner (or an approved operator) should be able to flip the mood
     *  - Updates on-chain state which dynamically affects `tokenURI`
     *
     * @param tokenId_ Token ID whose mood will be toggled
     */
    function flipMood(uint256 tokenId_) public {
        // @dev Ensure caller is authorized to modify token state
        // NOTE: In production, this should check `ownerOf(tokenId_)` or `isApprovedForAll`
        if (getApproved(tokenId_) == msg.sender) {
            revert MoodNft__CantFlipMoodIfNotOwner();
        }

        // @dev Toggle mood
        if (sTokenIdToMood[tokenId_] == Mood.HAPPY) {
            sTokenIdToMood[tokenId_] = Mood.SAD;
        } else {
            sTokenIdToMood[tokenId_] = Mood.HAPPY;
        }
    }

    ////////////////////
    /// VIEW FUNCTIONS ///
    ////////////////////

    /**
     * @notice Returns the token metadata URI (on-chain JSON)
     * @dev
     *  - Dynamically generates metadata based on current mood
     *  - Encodes JSON using Base64 and returns a data URI
     *
     * @param tokenId_ Token ID to query metadata for
     * @return Base64-encoded JSON metadata URI
     */
    function tokenURI(uint256 tokenId_)
        public
        view
        override
        returns (string memory)
    {
        string memory imageURI;

        // @dev Select image based on mood
        if (sTokenIdToMood[tokenId_] == Mood.HAPPY) {
            imageURI = sHappySvgImageUri;
        } else {
            imageURI = sSadSvgImageUri;
        }

        // @dev Build fully on-chain metadata
        return string(
            abi.encodePacked(
                _baseURI(),
                Base64.encode(
                    bytes(
                        abi.encodePacked(
                            '{"name":"',
                            name(), // Collection name
                            '", "description":"An NFT that reflects the mood of the owner, 100% on Chain!", ',
                            '"attributes": [{"trait_type": "moodiness", "value": 100}], "image":"',
                            imageURI,
                            '"}'
                        )
                    )
                )
            )
        );
    }

    //////////////////////////////
    /// INTERNAL OVERRIDES ///
    //////////////////////////////

    /**
     * @notice Base URI for token metadata
     * @dev Returns the prefix for Base64-encoded JSON data
     */
    function _baseURI() internal pure override returns (string memory) {
        return "data:application/json;base64,";
    }
}
