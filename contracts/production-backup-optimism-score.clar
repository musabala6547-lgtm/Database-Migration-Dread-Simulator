;; Production Backup Optimism Score Contract
;; Rates confidence in backups you've never tested vs. panic when DROP TABLE actually runs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-confidence (err u101))
(define-constant err-user-not-found (err u102))
(define-constant err-invalid-panic-level (err u103))
(define-constant err-already-initialized (err u104))
(define-constant err-not-initialized (err u105))

;; Maximum confidence score (0-100)
(define-constant max-confidence-score u100)
(define-constant min-confidence-score u0)

;; Panic level thresholds
(define-constant panic-mild u1)
(define-constant panic-moderate u2)
(define-constant panic-severe u3)
(define-constant panic-critical u4)
(define-constant panic-existential u5)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-panic-events uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
;; User confidence tracking
(define-map user-confidence
  { user: principal }
  {
    initial-confidence: uint,
    current-confidence: uint,
    total-panic-events: uint,
    last-panic-timestamp: uint,
    initialized: bool
  }
)

;; Panic event history
(define-map panic-events
  { user: principal, event-id: uint }
  {
    panic-level: uint,
    confidence-before: uint,
    confidence-after: uint,
    timestamp: uint,
    description: (string-ascii 256)
  }
)

;; Backup test history
(define-map backup-tests
  { user: principal, test-id: uint }
  {
    tested: bool,
    success: bool,
    timestamp: uint,
    confidence-impact: int
  }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    backups-never-tested: uint,
    successful-recoveries: uint,
    failed-recoveries: uint,
    three-am-incidents: uint
  }
)

;; Read-only functions

;; Get user confidence data
(define-read-only (get-user-confidence (user principal))
  (map-get? user-confidence { user: user })
)

;; Get specific panic event
(define-read-only (get-panic-event (user principal) (event-id uint))
  (map-get? panic-events { user: user, event-id: event-id })
)

;; Get backup test record
(define-read-only (get-backup-test (user principal) (test-id uint))
  (map-get? backup-tests { user: user, test-id: test-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Calculate anxiety score (inverse of confidence)
(define-read-only (calculate-anxiety-score (user principal))
  (let
    (
      (confidence-data (unwrap! (get-user-confidence user) err-user-not-found))
      (current-conf (get current-confidence confidence-data))
    )
    (ok (- max-confidence-score current-conf))
  )
)

;; Get total users
(define-read-only (get-total-users)
  (ok (var-get total-users))
)

;; Get total panic events
(define-read-only (get-total-panic-events)
  (ok (var-get total-panic-events))
)

;; Check if contract is paused
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; Calculate confidence degradation based on panic events
(define-read-only (calculate-confidence-degradation (panic-count uint))
  (ok (* panic-count u5)) ;; Each panic event reduces confidence by 5 points
)

;; Public functions

;; Initialize user confidence tracking
(define-public (initialize-user (initial-confidence uint))
  (let
    (
      (user tx-sender)
      (existing (get-user-confidence user))
    )
    (asserts! (is-none existing) err-already-initialized)
    (asserts! (<= initial-confidence max-confidence-score) err-invalid-confidence)
    (asserts! (>= initial-confidence min-confidence-score) err-invalid-confidence)
    
    (map-set user-confidence
      { user: user }
      {
        initial-confidence: initial-confidence,
        current-confidence: initial-confidence,
        total-panic-events: u0,
        last-panic-timestamp: stacks-block-height,
        initialized: true
      }
    )
    
    (map-set user-stats
      { user: user }
      {
        backups-never-tested: u0,
        successful-recoveries: u0,
        failed-recoveries: u0,
        three-am-incidents: u0
      }
    )
    
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Record a panic event
(define-public (record-panic-event (panic-level uint) (description (string-ascii 256)))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (get-user-confidence user) err-not-initialized))
      (current-conf (get current-confidence user-data))
      (event-count (get total-panic-events user-data))
      (confidence-drop (if (is-eq panic-level panic-existential) u30
                        (if (is-eq panic-level panic-critical) u25
                        (if (is-eq panic-level panic-severe) u20
                        (if (is-eq panic-level panic-moderate) u10 u5)))))
      (new-confidence (if (> current-conf confidence-drop)
                        (- current-conf confidence-drop)
                        u0))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    (asserts! (<= panic-level panic-existential) err-invalid-panic-level)
    (asserts! (>= panic-level panic-mild) err-invalid-panic-level)
    
    ;; Record panic event
    (map-set panic-events
      { user: user, event-id: event-count }
      {
        panic-level: panic-level,
        confidence-before: current-conf,
        confidence-after: new-confidence,
        timestamp: stacks-block-height,
        description: description
      }
    )
    
    ;; Update user confidence
    (map-set user-confidence
      { user: user }
      (merge user-data {
        current-confidence: new-confidence,
        total-panic-events: (+ event-count u1),
        last-panic-timestamp: stacks-block-height
      })
    )
    
    (var-set total-panic-events (+ (var-get total-panic-events) u1))
    (ok new-confidence)
  )
)

;; Record backup test
(define-public (record-backup-test (test-id uint) (success bool))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (get-user-confidence user) err-not-initialized))
      (current-conf (get current-confidence user-data))
      (new-confidence (if success
                        (if (< (+ current-conf u10) max-confidence-score)
                          (+ current-conf u10)
                          max-confidence-score)
                        (if (> current-conf u5) (- current-conf u5) u0)))
      (stats (unwrap! (get-user-stats user) err-user-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    
    ;; Record test
    (map-set backup-tests
      { user: user, test-id: test-id }
      {
        tested: true,
        success: success,
        timestamp: stacks-block-height,
        confidence-impact: (if success 10 -5)
      }
    )
    
    ;; Update confidence
    (map-set user-confidence
      { user: user }
      (merge user-data { current-confidence: new-confidence })
    )
    
    ;; Update stats
    (map-set user-stats
      { user: user }
      (merge stats {
        successful-recoveries: (if success (+ (get successful-recoveries stats) u1) (get successful-recoveries stats)),
        failed-recoveries: (if (not success) (+ (get failed-recoveries stats) u1) (get failed-recoveries stats))
      })
    )
    
    (ok new-confidence)
  )
)

;; Record 3 AM incident
(define-public (record-three-am-incident)
  (let
    (
      (user tx-sender)
      (stats (unwrap! (get-user-stats user) err-not-initialized))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    
    (map-set user-stats
      { user: user }
      (merge stats {
        three-am-incidents: (+ (get three-am-incidents stats) u1)
      })
    )
    
    (ok (+ (get three-am-incidents stats) u1))
  )
)

;; Admin functions

;; Pause contract
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Resume contract
(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)