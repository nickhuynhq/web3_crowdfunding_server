// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {CrowdFunding} from "./CrowdFunding.sol";

// The subset of Hardhat's built-in cheatcodes these tests use
interface Vm {
    function warp(uint256) external;
    function deal(address, uint256) external;
    function prank(address) external;
    function expectRevert(bytes calldata) external;
}

contract RejectsEther {
    receive() external payable {
        revert("no thanks");
    }
}

contract CrowdFundingTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    CrowdFunding crowdFunding;
    address owner = address(0xA11CE);
    address donor = address(0xB0B);

    function setUp() public {
        crowdFunding = new CrowdFunding();
        vm.warp(1_000_000);
        vm.deal(donor, 10 ether);
    }

    function createAs(address caller, address campaignOwner, uint256 deadline) internal returns (uint256) {
        vm.prank(caller);
        return crowdFunding.createCampaign(campaignOwner, "Title", "Category", "Description", 1 ether, deadline, "image");
    }

    function testCreateCampaign() public {
        uint256 id = createAs(owner, owner, block.timestamp + 1 days);
        require(id == 0, "first id should be 0");
        require(crowdFunding.numberOfCampaigns() == 1, "count should be 1");
    }

    function testCreateRejectsPastDeadline() public {
        vm.expectRevert("The deadline should be a date in the future.");
        createAs(owner, owner, block.timestamp - 1);
    }

    function testCreateRejectsSomeoneElseAsOwner() public {
        vm.expectRevert("The owner must be the caller.");
        createAs(donor, owner, block.timestamp + 1 days);
    }

    function testCreateRejectsZeroTarget() public {
        vm.prank(owner);
        vm.expectRevert("The target should be greater than zero.");
        crowdFunding.createCampaign(owner, "T", "C", "D", 0, block.timestamp + 1 days, "i");
    }

    function testDonateSendsToOwner() public {
        uint256 id = createAs(owner, owner, block.timestamp + 1 days);

        vm.prank(donor);
        crowdFunding.donateToCampaign{value: 1 ether}(id);

        require(owner.balance == 1 ether, "owner should receive the donation");
        (address[] memory donators, uint256[] memory donations) = crowdFunding.getDonators(id);
        require(donators.length == 1 && donators[0] == donor, "donor should be recorded");
        require(donations[0] == 1 ether, "amount should be recorded");
        (, , , , , , uint256 amountCollected, ) = crowdFunding.campaigns(id);
        require(amountCollected == 1 ether, "amountCollected should update");
    }

    function testDonateToUnknownCampaignReverts() public {
        vm.prank(donor);
        vm.expectRevert("Campaign does not exist.");
        crowdFunding.donateToCampaign{value: 1 ether}(42);
    }

    function testDonateAfterDeadlineReverts() public {
        uint256 id = createAs(owner, owner, block.timestamp + 1 days);
        vm.warp(block.timestamp + 2 days);

        vm.prank(donor);
        vm.expectRevert("Campaign has ended.");
        crowdFunding.donateToCampaign{value: 1 ether}(id);
    }

    function testDonateZeroReverts() public {
        uint256 id = createAs(owner, owner, block.timestamp + 1 days);

        vm.prank(donor);
        vm.expectRevert("Donation should be greater than zero.");
        crowdFunding.donateToCampaign{value: 0}(id);
    }

    function testRevertWhenTransferFails() public {
        RejectsEther rejecter = new RejectsEther();
        uint256 id = createAs(address(rejecter), address(rejecter), block.timestamp + 1 days);

        vm.prank(donor);
        vm.expectRevert("Transfer to campaign owner failed.");
        crowdFunding.donateToCampaign{value: 1 ether}(id);

        require(address(crowdFunding).balance == 0, "contract should hold no ether");
        require(donor.balance == 10 ether, "donor should keep their ether");
    }
}
