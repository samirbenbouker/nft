// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

contract MoodNft is ERC721 {
    // Errors
    error MoodNft__CantFlipMoodIfNotOwner();

    // Variables
    uint256 private sTokenCounter;
    string private sSadSvgImageUri;
    string private sHappySvgImageUri;

    enum Mood {
        HAPPY,
        SAD
    }

    mapping(uint256 => Mood) private sTokenIdToMood;

    constructor(string memory sadSvgImageUri_, string memory happySvgImageUri_) ERC721("Mood NFT", "MN") {
        sTokenCounter = 0;
        sSadSvgImageUri = sadSvgImageUri_;
        sHappySvgImageUri = happySvgImageUri_;
    }

    /**
     * PRINCIPAL FUNCTIONS
     */
    function mintNft() public {
        _safeMint(msg.sender, sTokenCounter);
        sTokenIdToMood[sTokenCounter] = Mood.HAPPY;
        sTokenCounter++;
    }

    function flipMood(uint256 tokenId_) public {
        if (getApproved(tokenId_) == msg.sender) {
            revert MoodNft__CantFlipMoodIfNotOwner();
        }

        if (sTokenIdToMood[tokenId_] == Mood.HAPPY) {
            sTokenIdToMood[tokenId_] = Mood.SAD;
        } else {
            sTokenIdToMood[tokenId_] = Mood.HAPPY;
        }
    }

    function tokenURI(uint256 tokenId_) public view override returns (string memory) {
        string memory imageURI;

        if (sTokenIdToMood[tokenId_] == Mood.HAPPY) {
            imageURI = sHappySvgImageUri;
        } else {
            imageURI = sSadSvgImageUri;
        }

        return string(
            abi.encodePacked(
                _baseURI(),
                Base64.encode(
                    bytes(
                        abi.encodePacked(
                            '{"name":"',
                            name(), // You can add whatever name here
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

    /**
     * OVERRIDE FUNCTIONS
     */
    function _baseURI() internal pure override returns (string memory) {
        return "data:application/json;base64,";
    }
}
