// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract BasicNft is ERC721 {
    uint256 private sTokenCounter;
    mapping(uint256 => string) private sTokenIdToUri;

    constructor() ERC721("Dogie", "DOG") {}

    function mintNft(string memory _tokenUri) public {
        sTokenIdToUri[sTokenCounter] = _tokenUri;
        _safeMint(msg.sender, sTokenCounter);
        sTokenCounter++;
    }

    function tokenURI(uint256 _tokenId) public view override returns (string memory) {
        return sTokenIdToUri[_tokenId];
    }
}
