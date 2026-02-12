;; ORM Raw SQL Defeat Metric Contract
;; Tracks the moment developer abandons Prisma's type safety for "fuck it, just use raw queries"

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-user-not-found (err u201))
(define-constant err-already-initialized (err u202))
(define-constant err-invalid-frustration (err u203))
(define-constant err-not-initialized (err u204))
(define-constant err-invalid-complexity (err u205))

;; Frustration level constants
(define-constant frustration-low u1)
(define-constant frustration-medium u2)
(define-constant frustration-high u3)
(define-constant frustration-critical u4)
(define-constant frustration-rage-quit u5)

;; Query complexity levels
(define-constant complexity-simple u1)
(define-constant complexity-moderate u2)
(define-constant complexity-complex u3)
(define-constant complexity-insane u4)

;; Maximum values
(define-constant max-frustration-score u100)
(define-constant max-defeat-count u1000)

;; Data Variables
(define-data-var total-developers uint u0)
(define-data-var total-defeats uint u0)
(define-data-var total-orm-attempts uint u0)
(define-data-var contract-active bool true)

;; Data Maps

;; Developer tracking
(define-map developer-profile
  { developer: principal }
  {
    orm-attempts: uint,
    raw-sql-defeats: uint,
    current-frustration: uint,
    type-safety-abandoned: bool,
    first-defeat-timestamp: uint,
    last-defeat-timestamp: uint,
    initialized: bool
  }
)

;; Defeat event history
(define-map defeat-events
  { developer: principal, event-id: uint }
  {
    frustration-level: uint,
    query-complexity: uint,
    orm-used: (string-ascii 64),
    defeat-reason: (string-ascii 256),
    timestamp: uint,
    recovery-possible: bool
  }
)

;; ORM attempt tracking
(define-map orm-attempts
  { developer: principal, attempt-id: uint }
  {
    orm-name: (string-ascii 64),
    success: bool,
    time-wasted-minutes: uint,
    frustration-gained: uint,
    timestamp: uint
  }
)

;; Frustration accumulation
(define-map frustration-history
  { developer: principal }
  {
    total-hours-wasted: uint,
    prisma-failures: uint,
    typeorm-failures: uint,
    sequelize-failures: uint,
    mongoose-failures: uint,
    total-rage-quits: uint
  }
)

;; Type safety abandonment tracking
(define-map type-safety-stats
  { developer: principal }
  {
    times-abandoned: uint,
    times-returned: uint,
    currently-using-raw-sql: bool,
    last-raw-sql-timestamp: uint,
    typescript-types-deleted: uint
  }
)

;; Read-only functions

;; Get developer profile
(define-read-only (get-developer-profile (developer principal))
  (map-get? developer-profile { developer: developer })
)

;; Get specific defeat event
(define-read-only (get-defeat-event (developer principal) (event-id uint))
  (map-get? defeat-events { developer: developer, event-id: event-id })
)

;; Get ORM attempt
(define-read-only (get-orm-attempt (developer principal) (attempt-id uint))
  (map-get? orm-attempts { developer: developer, attempt-id: attempt-id })
)

;; Get frustration history
(define-read-only (get-frustration-history (developer principal))
  (map-get? frustration-history { developer: developer })
)

;; Get type safety stats
(define-read-only (get-type-safety-stats (developer principal))
  (map-get? type-safety-stats { developer: developer })
)

;; Calculate defeat rate (defeats per ORM attempts)
(define-read-only (calculate-defeat-rate (developer principal))
  (let
    (
      (profile (unwrap! (get-developer-profile developer) err-user-not-found))
      (attempts (get orm-attempts profile))
      (defeats (get raw-sql-defeats profile))
    )
    (if (> attempts u0)
      (ok (/ (* defeats u100) attempts))
      (ok u0)
    )
  )
)

;; Check if developer has rage quit
(define-read-only (has-rage-quit (developer principal))
  (let
    (
      (profile (unwrap! (get-developer-profile developer) err-user-not-found))
    )
    (ok (get type-safety-abandoned profile))
  )
)

;; Get total statistics
(define-read-only (get-total-stats)
  (ok {
    total-developers: (var-get total-developers),
    total-defeats: (var-get total-defeats),
    total-orm-attempts: (var-get total-orm-attempts),
    contract-active: (var-get contract-active)
  })
)

;; Calculate frustration score
(define-read-only (calculate-frustration-score (developer principal))
  (let
    (
      (profile (unwrap! (get-developer-profile developer) err-user-not-found))
      (current-frust (get current-frustration profile))
    )
    (ok current-frust)
  )
)

;; Public functions

;; Initialize developer profile
(define-public (initialize-developer)
  (let
    (
      (developer tx-sender)
      (existing (get-developer-profile developer))
    )
    (asserts! (is-none existing) err-already-initialized)
    
    (map-set developer-profile
      { developer: developer }
      {
        orm-attempts: u0,
        raw-sql-defeats: u0,
        current-frustration: u0,
        type-safety-abandoned: false,
        first-defeat-timestamp: u0,
        last-defeat-timestamp: u0,
        initialized: true
      }
    )
    
    (map-set frustration-history
      { developer: developer }
      {
        total-hours-wasted: u0,
        prisma-failures: u0,
        typeorm-failures: u0,
        sequelize-failures: u0,
        mongoose-failures: u0,
        total-rage-quits: u0
      }
    )
    
    (map-set type-safety-stats
      { developer: developer }
      {
        times-abandoned: u0,
        times-returned: u0,
        currently-using-raw-sql: false,
        last-raw-sql-timestamp: u0,
        typescript-types-deleted: u0
      }
    )
    
    (var-set total-developers (+ (var-get total-developers) u1))
    (ok true)
  )
)

;; Record ORM attempt
(define-public (record-orm-attempt (orm-name (string-ascii 64)) (success bool) (time-wasted uint))
  (let
    (
      (developer tx-sender)
      (profile (unwrap! (get-developer-profile developer) err-not-initialized))
      (attempt-count (get orm-attempts profile))
      (frustration-increase (if success u0 (/ time-wasted u10)))
      (new-frustration (+ (get current-frustration profile) frustration-increase))
      (capped-frustration (if (> new-frustration max-frustration-score)
                            max-frustration-score
                            new-frustration))
    )
    (asserts! (var-get contract-active) err-owner-only)
    
    ;; Record attempt
    (map-set orm-attempts
      { developer: developer, attempt-id: attempt-count }
      {
        orm-name: orm-name,
        success: success,
        time-wasted-minutes: time-wasted,
        frustration-gained: frustration-increase,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update profile
    (map-set developer-profile
      { developer: developer }
      (merge profile {
        orm-attempts: (+ attempt-count u1),
        current-frustration: capped-frustration
      })
    )
    
    (var-set total-orm-attempts (+ (var-get total-orm-attempts) u1))
    (ok capped-frustration)
  )
)

;; Record raw SQL defeat moment
(define-public (record-raw-sql-defeat 
    (frustration-level uint)
    (query-complexity uint)
    (orm-used (string-ascii 64))
    (reason (string-ascii 256)))
  (let
    (
      (developer tx-sender)
      (profile (unwrap! (get-developer-profile developer) err-not-initialized))
      (defeat-count (get raw-sql-defeats profile))
      (is-first-defeat (is-eq defeat-count u0))
      (type-stats (unwrap! (get-type-safety-stats developer) err-user-not-found))
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (<= frustration-level frustration-rage-quit) err-invalid-frustration)
    (asserts! (<= query-complexity complexity-insane) err-invalid-complexity)
    
    ;; Record defeat event
    (map-set defeat-events
      { developer: developer, event-id: defeat-count }
      {
        frustration-level: frustration-level,
        query-complexity: query-complexity,
        orm-used: orm-used,
        defeat-reason: reason,
        timestamp: stacks-block-height,
        recovery-possible: (< frustration-level frustration-rage-quit)
      }
    )
    
    ;; Update profile
    (map-set developer-profile
      { developer: developer }
      (merge profile {
        raw-sql-defeats: (+ defeat-count u1),
        type-safety-abandoned: (>= frustration-level frustration-critical),
        first-defeat-timestamp: (if is-first-defeat stacks-block-height (get first-defeat-timestamp profile)),
        last-defeat-timestamp: stacks-block-height
      })
    )
    
    ;; Update type safety stats if abandoned
    (if (>= frustration-level frustration-critical)
      (map-set type-safety-stats
        { developer: developer }
        (merge type-stats {
          times-abandoned: (+ (get times-abandoned type-stats) u1),
          currently-using-raw-sql: true,
          last-raw-sql-timestamp: stacks-block-height
        })
      )
      true
    )
    
    (var-set total-defeats (+ (var-get total-defeats) u1))
    (ok (+ defeat-count u1))
  )
)

;; Record ORM failure by type
(define-public (record-orm-failure (orm-type (string-ascii 64)) (hours-wasted uint))
  (let
    (
      (developer tx-sender)
      (history (unwrap! (get-frustration-history developer) err-not-initialized))
    )
    (asserts! (var-get contract-active) err-owner-only)
    
    (map-set frustration-history
      { developer: developer }
      (merge history {
        total-hours-wasted: (+ (get total-hours-wasted history) hours-wasted),
        prisma-failures: (if (is-eq orm-type "Prisma") 
                           (+ (get prisma-failures history) u1)
                           (get prisma-failures history)),
        typeorm-failures: (if (is-eq orm-type "TypeORM")
                            (+ (get typeorm-failures history) u1)
                            (get typeorm-failures history)),
        sequelize-failures: (if (is-eq orm-type "Sequelize")
                              (+ (get sequelize-failures history) u1)
                              (get sequelize-failures history)),
        mongoose-failures: (if (is-eq orm-type "Mongoose")
                             (+ (get mongoose-failures history) u1)
                             (get mongoose-failures history))
      })
    )
    
    (ok true)
  )
)

;; Record return to type safety
(define-public (record-type-safety-return)
  (let
    (
      (developer tx-sender)
      (type-stats (unwrap! (get-type-safety-stats developer) err-not-initialized))
      (profile (unwrap! (get-developer-profile developer) err-not-initialized))
    )
    (asserts! (var-get contract-active) err-owner-only)
    
    (map-set type-safety-stats
      { developer: developer }
      (merge type-stats {
        times-returned: (+ (get times-returned type-stats) u1),
        currently-using-raw-sql: false
      })
    )
    
    (map-set developer-profile
      { developer: developer }
      (merge profile {
        type-safety-abandoned: false,
        current-frustration: u0
      })
    )
    
    (ok true)
  )
)

;; Admin functions

;; Deactivate contract
(define-public (deactivate-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active false)
    (ok true)
  )
)

;; Activate contract
(define-public (activate-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active true)
    (ok true)
  )
)