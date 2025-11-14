# Auction Data Registry and Analytics Protocol

A comprehensive Clarity smart contract system for managing auction lifecycles, tracking bid history, monitoring participant activity, and analyzing performance metrics across all auctions on the Stacks blockchain.

## Overview

This protocol provides a complete auction platform with built-in data analytics capabilities. It enables users to create auctions, submit competitive bids, and track detailed metrics at both the individual auction and platform-wide level.

## Core Features

### Auction Management
- Create and register new auctions with customizable parameters
- Define asset titles, descriptions, and minimum bid requirements
- Set auction duration with configurable start and end blocks
- Finalize auctions and record winners

### Bidding System
- Submit competitive bids with automatic validation
- Track complete bid history for each auction
- Maintain current leading bid and bidder information
- Enforce minimum bid increments

### Analytics and Reporting
- Comprehensive platform-wide statistics
- Individual auction performance analysis
- Participant activity tracking
- Historical data access with pagination support
- Real-time activity monitoring

## Contract Structure

### Data Variables

- `next-auction-identifier`: Counter for assigning unique auction IDs
- `cumulative-auction-count`: Total number of auctions created
- `cumulative-platform-revenue`: Aggregate revenue across all auctions

### Data Maps

#### auction-registry
Stores complete auction information including asset details, timing, bid status, and state.

#### individual-bid-records
Records every bid submitted with participant, amount, and timestamp data.

#### finalized-auction-outcomes
Captures final results for completed auctions including winner and final bid.

#### participant-activity-counter
Tracks bid attempts per participant per auction.

#### platform-metrics-registry
Maintains aggregate platform statistics by metric category.

## Constants

### Error Codes

- `ERR-AUCTION-NOT-FOUND` (u404): Auction does not exist
- `ERR-UNAUTHORIZED-ACCESS` (u401): Caller lacks permission
- `ERR-AUCTION-STILL-ACTIVE` (u400): Operation requires ended auction
- `ERR-AUCTION-ALREADY-ENDED` (u410): Auction is no longer active
- `ERR-INSUFFICIENT-BID-AMOUNT` (u402): Bid does not exceed current leading bid
- `ERR-INVALID-ASSET-TITLE` (u403): Title does not meet length requirements
- `ERR-INVALID-ASSET-DETAILS` (u404): Details do not meet length requirements
- `ERR-INVALID-DURATION` (u405): Duration outside acceptable range
- `ERR-INVALID-BID-AMOUNT` (u406): Bid amount outside acceptable range
- `ERR-INVALID-AUCTION-ID` (u407): Invalid auction identifier

### Configuration Constants

- `MIN-AUCTION-DURATION`: u1 block
- `MAX-AUCTION-DURATION`: u1000000 blocks
- `MIN-BID-AMOUNT`: u1 microSTX
- `MAX-BID-AMOUNT`: u1000000000000 microSTX
- `MIN-TITLE-LENGTH`: u1 character
- `MIN-DETAILS-LENGTH`: u1 character

## Public Functions

### register-new-auction

Creates a new auction with specified parameters.

**Parameters:**
- `asset-title` (string-ascii 100): Title of the asset being auctioned
- `asset-details` (string-ascii 500): Detailed description of the asset
- `auction-duration` (uint): Duration in blocks
- `minimum-accepted-bid` (uint): Minimum bid required to participate

**Returns:** `(ok uint)` with assigned auction identifier

**Validation:**
- Title must meet minimum length requirement
- Details must meet minimum length requirement
- Duration must be within acceptable range
- Minimum bid must be within acceptable range

### submit-competitive-bid

Submits a bid for an active auction.

**Parameters:**
- `auction-identifier` (uint): ID of the target auction
- `proposed-bid-amount` (uint): Bid amount in microSTX

**Returns:** `(ok true)` on success

**Requirements:**
- Auction must exist and be active
- Current block must be before termination block
- Bid must exceed current leading bid
- Bid amount must be within acceptable range

**Effects:**
- Records bid in individual-bid-records
- Updates current leading bid and bidder
- Increments auction bid count
- Updates platform metrics

### finalize-auction-completion

Ends an auction and records final outcome.

**Parameters:**
- `auction-identifier` (uint): ID of the auction to finalize

**Returns:** `(ok true)` on success

**Authorization:** Must be called by auction creator (listing-principal)

**Requirements:**
- Auction must exist and be active
- Caller must be the auction creator

**Effects:**
- Sets auction state to "ended"
- Records winner and final bid in finalized-auction-outcomes
- Prevents further bids

## Read-Only Functions

### retrieve-auction-information

Returns complete information for a specific auction.

**Parameters:** `auction-identifier` (uint)

**Returns:** Auction record with all fields

### retrieve-complete-bid-sequence

Retrieves all bids submitted for an auction (up to 20 bids).

**Parameters:** `auction-identifier` (uint)

**Returns:** List of bid records

### retrieve-auction-victor

Returns winner information for a completed auction.

**Parameters:** `auction-identifier` (uint)

**Returns:** Finalized outcome including winner, final bid, and participation count

**Note:** Only works for auctions with state "ended"

### retrieve-historical-auctions

Fetches multiple auctions with pagination support.

**Parameters:**
- `maximum-results` (uint): Number of results to return
- `result-offset` (uint): Starting offset

**Returns:** Object containing total auction count and auction list (up to 20)

### retrieve-participant-auction-history

Returns all auctions where a participant has been involved.

**Parameters:** `participant-address` (principal)

**Returns:** Filtered list of auctions where participant is creator or leading bidder

### retrieve-comprehensive-platform-statistics

Returns aggregate platform metrics.

**Returns:** Object containing:
- `total-auctions`: Number of auctions created
- `total-bids`: Number of bids submitted
- `total-revenue`: Sum of all bid amounts
- `average-bid-size`: Mean bid amount
- `average-revenue-per-auction`: Mean revenue per auction

### retrieve-auction-performance-analysis

Provides detailed performance metrics for a specific auction.

**Parameters:** `auction-identifier` (uint)

**Returns:** Object containing:
- `auction-id`: Auction identifier
- `total-bids`: Number of bids received
- `starting-bid`: Minimum accepted bid
- `highest-bid`: Current leading bid
- `bid-increase`: Absolute increase from starting bid
- `bid-increase-percentage`: Percentage increase
- `duration`: Auction duration in blocks
- `status`: Current auction state

### retrieve-bidder-participation-metrics

Returns participation statistics for an auction.

**Parameters:** `auction-identifier` (uint)

**Returns:** Object with total bidders, highest bidder, and total bids

### retrieve-participant-performance-summary

Returns performance summary for a specific participant.

**Parameters:** `participant-address` (principal)

**Returns:** Object with bids placed, auctions won, participation count, and total spent

**Note:** Currently returns placeholder data; requires enhanced implementation

### retrieve-recent-platform-activity

Fetches the most recent auctions (up to 10).

**Parameters:** `maximum-results` (uint)

**Returns:** List of recent auction records in reverse chronological order