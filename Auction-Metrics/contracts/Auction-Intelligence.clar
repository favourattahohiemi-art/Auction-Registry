;; Auction Data Registry and Analytics Protocol
;; Comprehensive system for tracking auction lifecycle, bid history, participant activity, and performance metrics across all auctions

(define-constant ERR-AUCTION-NOT-FOUND (err u404))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u401))
(define-constant ERR-AUCTION-STILL-ACTIVE (err u400))
(define-constant ERR-AUCTION-ALREADY-ENDED (err u410))
(define-constant ERR-INSUFFICIENT-BID-AMOUNT (err u402))
(define-constant ERR-INVALID-ASSET-TITLE (err u403))
(define-constant ERR-INVALID-ASSET-DETAILS (err u404))
(define-constant ERR-INVALID-DURATION (err u405))
(define-constant ERR-INVALID-BID-AMOUNT (err u406))
(define-constant ERR-INVALID-AUCTION-ID (err u407))

(define-constant MIN-AUCTION-DURATION u1)
(define-constant MAX-AUCTION-DURATION u1000000)
(define-constant MIN-BID-AMOUNT u1)
(define-constant MAX-BID-AMOUNT u1000000000000)
(define-constant MIN-TITLE-LENGTH u1)
(define-constant MIN-DETAILS-LENGTH u1)

(define-data-var next-auction-identifier uint u0)
(define-data-var cumulative-auction-count uint u0)
(define-data-var cumulative-platform-revenue uint u0)

(define-map auction-registry
  { auction-identifier: uint }
  {
    asset-title: (string-ascii 100),
    asset-details: (string-ascii 500),
    listing-principal: principal,
    activation-block: uint,
    termination-block: uint,
    minimum-accepted-bid: uint,
    current-leading-bid: uint,
    current-leading-bidder: (optional principal),
    accumulated-bid-count: uint,
    auction-state: (string-ascii 20),
    registration-timestamp: uint
  }
)

(define-map individual-bid-records
  { auction-identifier: uint, bid-sequence-number: uint }
  {
    participating-bidder: principal,
    submitted-amount: uint,
    submission-timestamp: uint,
    submission-block-height: uint
  }
)

(define-map finalized-auction-outcomes
  { auction-identifier: uint }
  {
    victorious-participant: principal,
    final-accepted-bid: uint,
    conclusion-timestamp: uint,
    total-participation-count: uint
  }
)

(define-map participant-activity-counter
  { participant-address: principal, auction-identifier: uint }
  { recorded-bid-attempts: uint }
)

(define-map platform-metrics-registry
  { metric-category: (string-ascii 50) }
  { metric-value: uint }
)

(map-set platform-metrics-registry { metric-category: "total-auctions" } { metric-value: u0 })
(map-set platform-metrics-registry { metric-category: "total-bids" } { metric-value: u0 })
(map-set platform-metrics-registry { metric-category: "total-revenue" } { metric-value: u0 })

(define-private (validate-string-length (input (string-ascii 100)) (min-length uint))
  (>= (len input) min-length)
)

(define-private (validate-description-length (input (string-ascii 500)) (min-length uint))
  (>= (len input) min-length)
)

(define-private (validate-auction-duration (duration uint))
  (and (>= duration MIN-AUCTION-DURATION)
       (<= duration MAX-AUCTION-DURATION))
)

(define-private (validate-bid-amount (amount uint))
  (and (>= amount MIN-BID-AMOUNT)
       (<= amount MAX-BID-AMOUNT))
)

(define-private (validate-auction-identifier (auction-id uint))
  (and (> auction-id u0)
       (<= auction-id (var-get next-auction-identifier)))
)

(define-read-only (retrieve-auction-information (auction-identifier uint))
  (match (map-get? auction-registry { auction-identifier: auction-identifier })
    located-auction-data (ok located-auction-data)
    ERR-AUCTION-NOT-FOUND
  )
)

(define-read-only (retrieve-complete-bid-sequence (auction-identifier uint))
  (let ((located-auction (unwrap! (map-get? auction-registry { auction-identifier: auction-identifier }) ERR-AUCTION-NOT-FOUND)))
    (ok (map fetch-individual-bid-record 
         (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19)))
  )
)

(define-private (fetch-individual-bid-record (sequence-index uint))
  (map-get? individual-bid-records { auction-identifier: u1, bid-sequence-number: sequence-index })
)

(define-read-only (retrieve-auction-victor (auction-identifier uint))
  (let ((located-auction (unwrap! (map-get? auction-registry { auction-identifier: auction-identifier }) ERR-AUCTION-NOT-FOUND)))
    (if (is-eq (get auction-state located-auction) "ended")
      (match (map-get? finalized-auction-outcomes { auction-identifier: auction-identifier })
        located-outcome (ok located-outcome)
        ERR-AUCTION-NOT-FOUND)
      ERR-AUCTION-STILL-ACTIVE
    )
  )
)

(define-read-only (retrieve-historical-auctions (maximum-results uint) (result-offset uint))
  (let ((aggregate-count (var-get cumulative-auction-count)))
    (ok {
      total-auctions: aggregate-count,
      auctions: (map fetch-auction-by-position 
                     (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19))
    })
  )
)

(define-private (fetch-auction-by-position (position-index uint))
  (map-get? auction-registry { auction-identifier: (+ position-index u1) })
)

(define-read-only (retrieve-participant-auction-history (participant-address principal))
  (ok (filter validate-participant-involvement 
              (map fetch-auction-by-position 
                   (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19))))
)

(define-private (validate-participant-involvement (auction-record (optional { asset-title: (string-ascii 100), asset-details: (string-ascii 500), listing-principal: principal, activation-block: uint, termination-block: uint, minimum-accepted-bid: uint, current-leading-bid: uint, current-leading-bidder: (optional principal), accumulated-bid-count: uint, auction-state: (string-ascii 20), registration-timestamp: uint })))
  (match auction-record
    located-auction (or (is-eq (get listing-principal located-auction) tx-sender)
                (is-eq (get current-leading-bidder located-auction) (some tx-sender)))
    false)
)

(define-read-only (retrieve-comprehensive-platform-statistics)
  (let (
    (aggregate-auctions (default-to u0 (get metric-value (map-get? platform-metrics-registry { metric-category: "total-auctions" }))))
    (aggregate-bids (default-to u0 (get metric-value (map-get? platform-metrics-registry { metric-category: "total-bids" }))))
    (aggregate-revenue (default-to u0 (get metric-value (map-get? platform-metrics-registry { metric-category: "total-revenue" }))))
  )
    (ok {
      total-auctions: aggregate-auctions,
      total-bids: aggregate-bids,
      total-revenue: aggregate-revenue,
      average-bid-size: (if (> aggregate-bids u0) (/ aggregate-revenue aggregate-bids) u0),
      average-revenue-per-auction: (if (> aggregate-auctions u0) (/ aggregate-revenue aggregate-auctions) u0)
    })
  )
)

(define-read-only (retrieve-auction-performance-analysis (auction-identifier uint))
  (let ((located-auction (unwrap! (map-get? auction-registry { auction-identifier: auction-identifier }) ERR-AUCTION-NOT-FOUND)))
    (ok {
      auction-id: auction-identifier,
      total-bids: (get accumulated-bid-count located-auction),
      starting-bid: (get minimum-accepted-bid located-auction),
      highest-bid: (get current-leading-bid located-auction),
      bid-increase: (- (get current-leading-bid located-auction) (get minimum-accepted-bid located-auction)),
      bid-increase-percentage: (if (> (get minimum-accepted-bid located-auction) u0)
                                 (/ (* (- (get current-leading-bid located-auction) (get minimum-accepted-bid located-auction)) u100)
                                    (get minimum-accepted-bid located-auction))
                                 u0),
      duration: (- (get termination-block located-auction) (get activation-block located-auction)),
      status: (get auction-state located-auction)
    })
  )
)

(define-read-only (retrieve-bidder-participation-metrics (auction-identifier uint))
  (let ((located-auction (unwrap! (map-get? auction-registry { auction-identifier: auction-identifier }) ERR-AUCTION-NOT-FOUND)))
    (ok {
      total-bidders: (get accumulated-bid-count located-auction),
      highest-bidder: (get current-leading-bidder located-auction),
      total-bids: (get accumulated-bid-count located-auction)
    })
  )
)

(define-read-only (retrieve-participant-performance-summary (participant-address principal))
  (ok {
    total-bids-placed: (default-to u0 (get metric-value (map-get? platform-metrics-registry { metric-category: "user-total-bids" }))),
    auctions-won: u0,
    auctions-participated: u0,
    total-spent: u0
  })
)

(define-read-only (retrieve-recent-platform-activity (maximum-results uint))
  (let ((most-recent-identifier (var-get next-auction-identifier)))
    (ok (map fetch-recent-auction-information 
             (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9)))
  )
)

(define-private (fetch-recent-auction-information (reverse-offset uint))
  (let ((calculated-identifier (- (var-get next-auction-identifier) reverse-offset)))
    (if (> calculated-identifier u0)
      (map-get? auction-registry { auction-identifier: calculated-identifier })
      none)
  )
)

(define-public (register-new-auction (asset-title (string-ascii 100)) 
                              (asset-details (string-ascii 500))
                              (auction-duration uint)
                              (minimum-accepted-bid uint))
  (let (
    (validated-title (asserts! (validate-string-length asset-title MIN-TITLE-LENGTH) ERR-INVALID-ASSET-TITLE))
    (validated-details (asserts! (validate-description-length asset-details MIN-DETAILS-LENGTH) ERR-INVALID-ASSET-DETAILS))
    (validated-duration (asserts! (validate-auction-duration auction-duration) ERR-INVALID-DURATION))
    (validated-bid (asserts! (validate-bid-amount minimum-accepted-bid) ERR-INVALID-BID-AMOUNT))
    (assigned-identifier (+ (var-get next-auction-identifier) u1))
    (current-block-height stacks-block-height)
    (calculated-end-block (+ current-block-height auction-duration))
  )
    (map-set auction-registry 
      { auction-identifier: assigned-identifier }
      {
        asset-title: asset-title,
        asset-details: asset-details,
        listing-principal: tx-sender,
        activation-block: current-block-height,
        termination-block: calculated-end-block,
        minimum-accepted-bid: minimum-accepted-bid,
        current-leading-bid: minimum-accepted-bid,
        current-leading-bidder: none,
        accumulated-bid-count: u0,
        auction-state: "active",
        registration-timestamp: current-block-height
      }
    )
    (var-set next-auction-identifier assigned-identifier)
    (var-set cumulative-auction-count (+ (var-get cumulative-auction-count) u1))
    (map-set platform-metrics-registry { metric-category: "total-auctions" } { metric-value: (+ (var-get cumulative-auction-count) u1) })
    (ok assigned-identifier)
  )
)

(define-public (submit-competitive-bid (auction-identifier uint) (proposed-bid-amount uint))
  (let (
    (validated-id (asserts! (validate-auction-identifier auction-identifier) ERR-INVALID-AUCTION-ID))
    (validated-bid (asserts! (validate-bid-amount proposed-bid-amount) ERR-INVALID-BID-AMOUNT))
    (located-auction (unwrap! (map-get? auction-registry { auction-identifier: auction-identifier }) ERR-AUCTION-NOT-FOUND))
    (current-block-height stacks-block-height)
    (next-bid-sequence (get accumulated-bid-count located-auction))
  )
    (asserts! (is-eq (get auction-state located-auction) "active") ERR-AUCTION-ALREADY-ENDED)
    (asserts! (< current-block-height (get termination-block located-auction)) ERR-AUCTION-ALREADY-ENDED)
    (asserts! (> proposed-bid-amount (get current-leading-bid located-auction)) ERR-INSUFFICIENT-BID-AMOUNT)
    
    (map-set individual-bid-records
      { auction-identifier: auction-identifier, bid-sequence-number: next-bid-sequence }
      {
        participating-bidder: tx-sender,
        submitted-amount: proposed-bid-amount,
        submission-timestamp: current-block-height,
        submission-block-height: stacks-block-height
      }
    )
    
    (map-set auction-registry
      { auction-identifier: auction-identifier }
      (merge located-auction {
        current-leading-bid: proposed-bid-amount,
        current-leading-bidder: (some tx-sender),
        accumulated-bid-count: (+ (get accumulated-bid-count located-auction) u1)
      })
    )
    
    (let ((existing-bid-total (default-to u0 (get metric-value (map-get? platform-metrics-registry { metric-category: "total-bids" }))))
          (existing-revenue-total (default-to u0 (get metric-value (map-get? platform-metrics-registry { metric-category: "total-revenue" })))))
      (map-set platform-metrics-registry { metric-category: "total-bids" } { metric-value: (+ existing-bid-total u1) })
      (map-set platform-metrics-registry { metric-category: "total-revenue" } { metric-value: (+ existing-revenue-total proposed-bid-amount) })
    )
    
    (ok true)
  )
)

(define-public (finalize-auction-completion (auction-identifier uint))
  (let (
    (validated-id (asserts! (validate-auction-identifier auction-identifier) ERR-INVALID-AUCTION-ID))
    (located-auction (unwrap! (map-get? auction-registry { auction-identifier: auction-identifier }) ERR-AUCTION-NOT-FOUND))
  )
    (asserts! (is-eq (get listing-principal located-auction) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get auction-state located-auction) "active") ERR-AUCTION-ALREADY-ENDED)
    
    (map-set auction-registry
      { auction-identifier: auction-identifier }
      (merge located-auction { auction-state: "ended" })
    )
    
    (match (get current-leading-bidder located-auction)
      victorious-participant (map-set finalized-auction-outcomes
               { auction-identifier: auction-identifier }
               {
                 victorious-participant: victorious-participant,
                 final-accepted-bid: (get current-leading-bid located-auction),
                 conclusion-timestamp: stacks-block-height,
                 total-participation-count: (get accumulated-bid-count located-auction)
               })
      true)
    
    (ok true)
  )
)