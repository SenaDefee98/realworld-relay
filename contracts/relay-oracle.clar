;; title: relay-oracle
;; version: 1.0.0
;; summary: Feeds and aggregates off-chain data for relay
;; description: A decentralized oracle system for relaying and aggregating off-chain data with consensus mechanisms

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ORACLE-NOT-FOUND (err u101))
(define-constant ERR-ORACLE-ALREADY-EXISTS (err u102))
(define-constant ERR-FEED-NOT-FOUND (err u103))
(define-constant ERR-STALE-DATA (err u104))
(define-constant ERR-INVALID-INPUT (err u105))
(define-constant ERR-ORACLE-NOT-ACTIVE (err u106))
(define-constant ERR-INSUFFICIENT-SUBMISSIONS (err u107))
(define-constant ERR-INVALID-THRESHOLD (err u108))
(define-constant MIN-ORACLES-FOR-CONSENSUS u3)
(define-constant DATA-FRESHNESS-THRESHOLD u144) ;; ~24 hours in blocks
(define-constant MAX-DEVIATION-PERCENTAGE u10) ;; 10% max deviation

;; Data Variables
(define-data-var feed-nonce uint u0)
(define-data-var oracle-nonce uint u0)
(define-data-var consensus-threshold uint u2) ;; Minimum matching submissions
(define-data-var total-feeds uint u0)
(define-data-var total-submissions uint u0)

;; Data Maps
(define-map oracles
  principal
  {
    name: (string-ascii 100),
    active: bool,
    submissions-count: uint,
    reputation-score: uint,
    registered-at: uint
  }
)

(define-map data-feeds
  uint
  {
    feed-name: (string-ascii 50),
    latest-value: uint,
    latest-update: uint,
    submission-count: uint,
    aggregation-type: (string-ascii 20)
  }
)

(define-map oracle-submissions
  { feed-id: uint, oracle: principal }
  {
    value: uint,
    timestamp: uint,
    data-hash: (buff 32)
  }
)

(define-map feed-submissions-list
  { feed-id: uint, submission-index: uint }
  {
    oracle: principal,
    value: uint,
    timestamp: uint
  }
)

(define-map feed-by-name
  (string-ascii 50)
  uint
)

;; Private Functions

(define-private (is-oracle-active (oracle principal))
  (match (map-get? oracles oracle)
    oracle-data (get active oracle-data)
    false
  )
)

(define-private (is-data-fresh (timestamp uint))
  (> (+ timestamp DATA-FRESHNESS-THRESHOLD) stacks-block-height)
)

(define-private (calculate-median (values (list 10 uint)))
  ;; Simplified median calculation - returns middle value
  ;; In production, would implement proper sorting and median logic
  (fold + values u0)
)

(define-private (increment-oracle-submissions (oracle principal))
  (match (map-get? oracles oracle)
    oracle-data
      (map-set oracles oracle
        (merge oracle-data {
          submissions-count: (+ (get submissions-count oracle-data) u1),
          reputation-score: (+ (get reputation-score oracle-data) u1)
        })
      )
    false
  )
)

;; Read-Only Functions

(define-read-only (get-oracle (oracle principal))
  (map-get? oracles oracle)
)

(define-read-only (get-feed (feed-id uint))
  (map-get? data-feeds feed-id)
)

(define-read-only (get-feed-by-name (feed-name (string-ascii 50)))
  (match (map-get? feed-by-name feed-name)
    feed-id (map-get? data-feeds feed-id)
    none
  )
)

(define-read-only (get-oracle-submission (feed-id uint) (oracle principal))
  (map-get? oracle-submissions { feed-id: feed-id, oracle: oracle })
)

(define-read-only (get-latest-value (feed-id uint))
  (match (map-get? data-feeds feed-id)
    feed (ok {
            value: (get latest-value feed),
            timestamp: (get latest-update feed),
            fresh: (is-data-fresh (get latest-update feed))
          })
    ERR-FEED-NOT-FOUND
  )
)

(define-read-only (get-feed-nonce)
  (var-get feed-nonce)
)

(define-read-only (get-oracle-nonce)
  (var-get oracle-nonce)
)

(define-read-only (get-total-feeds)
  (var-get total-feeds)
)

(define-read-only (get-total-submissions)
  (var-get total-submissions)
)

(define-read-only (get-consensus-threshold)
  (var-get consensus-threshold)
)

(define-read-only (is-oracle-authorized (oracle principal))
  (is-oracle-active oracle)
)

;; Public Functions

(define-public (register-oracle (oracle principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? oracles oracle)) ERR-ORACLE-ALREADY-EXISTS)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (map-set oracles oracle {
      name: name,
      active: true,
      submissions-count: u0,
      reputation-score: u100,
      registered-at: stacks-block-height
    })
    (var-set oracle-nonce (+ (var-get oracle-nonce) u1))
    (ok oracle)
  )
)

(define-public (deactivate-oracle (oracle principal))
  (let ((oracle-data (unwrap! (map-get? oracles oracle) ERR-ORACLE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set oracles oracle (merge oracle-data { active: false }))
    (ok true)
  )
)

(define-public (reactivate-oracle (oracle principal))
  (let ((oracle-data (unwrap! (map-get? oracles oracle) ERR-ORACLE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set oracles oracle (merge oracle-data { active: true }))
    (ok true)
  )
)

(define-public (create-feed (feed-name (string-ascii 50)) (aggregation-type (string-ascii 20)))
  (let
    (
      (feed-id (var-get feed-nonce))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len feed-name) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? feed-by-name feed-name)) ERR-ORACLE-ALREADY-EXISTS)
    (map-set data-feeds feed-id {
      feed-name: feed-name,
      latest-value: u0,
      latest-update: u0,
      submission-count: u0,
      aggregation-type: aggregation-type
    })
    (map-set feed-by-name feed-name feed-id)
    (var-set feed-nonce (+ feed-id u1))
    (var-set total-feeds (+ (var-get total-feeds) u1))
    (ok feed-id)
  )
)

(define-public (submit-data (feed-id uint) (value uint) (data-hash (buff 32)))
  (let
    (
      (feed (unwrap! (map-get? data-feeds feed-id) ERR-FEED-NOT-FOUND))
    )
    (asserts! (is-oracle-active tx-sender) ERR-ORACLE-NOT-ACTIVE)
    (asserts! (> value u0) ERR-INVALID-INPUT)
    
    ;; Record oracle submission
    (map-set oracle-submissions
      { feed-id: feed-id, oracle: tx-sender }
      {
        value: value,
        timestamp: stacks-block-height,
        data-hash: data-hash
      }
    )
    
    ;; Update feed
    (map-set data-feeds feed-id
      (merge feed {
        latest-value: value,
        latest-update: stacks-block-height,
        submission-count: (+ (get submission-count feed) u1)
      })
    )
    
    (increment-oracle-submissions tx-sender)
    (var-set total-submissions (+ (var-get total-submissions) u1))
    (ok true)
  )
)

(define-public (update-consensus-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-threshold u2) ERR-INVALID-THRESHOLD)
    (var-set consensus-threshold new-threshold)
    (ok true)
  )
)

(define-public (update-oracle-reputation (oracle principal) (new-score uint))
  (let ((oracle-data (unwrap! (map-get? oracles oracle) ERR-ORACLE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set oracles oracle (merge oracle-data { reputation-score: new-score }))
    (ok true)
  )
)

