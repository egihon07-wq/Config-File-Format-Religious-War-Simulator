;; title: config-format-migration-regret-log
;; version: 1.0.0
;; summary: Documents the endless cycle of config format migrations and resulting regret
;; description: Tracks the predictable pattern of migrating between JSON, YAML, TOML, and other
;;              config formats, recording the initial enthusiasm and inevitable regret

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_MIGRATION_NOT_FOUND (err u201))
(define-constant ERR_INVALID_REGRET_LEVEL (err u202))
(define-constant ERR_INVALID_FORMAT (err u203))
(define-constant ERR_SAME_FORMAT (err u204))
(define-constant ERR_REASON_TOO_LONG (err u205))
(define-constant ERR_ALREADY_HAS_REGRET (err u206))
(define-constant MAX_REGRET_LEVEL u100)
(define-constant MAX_REASON_LENGTH u500)

;; Config format constants
(define-constant FORMAT_JSON "json")
(define-constant FORMAT_YAML "yaml")
(define-constant FORMAT_TOML "toml")
(define-constant FORMAT_JSON5 "json5")
(define-constant FORMAT_HCL "hcl")
(define-constant FORMAT_ENV "env")
(define-constant FORMAT_XML "xml")
(define-constant FORMAT_INI "ini")

;; Data Variables
(define-data-var total-migrations uint u0)
(define-data-var total-regret-accumulated uint u0)
(define-data-var migrations-with-regret uint u0)

;; Data Maps

;; Stores migration records
(define-map migrations
  { migration-id: uint }
  {
    project-owner: principal,
    from-format: (string-ascii 20),
    to-format: (string-ascii 20),
    reason: (string-ascii 500),
    regret-level: (optional uint),
    regret-reason: (optional (string-ascii 500)),
    block-height: uint,
    days-to-regret: (optional uint)
  }
)

;; Tracks migration statistics per project owner
(define-map project-migration-stats
  { project-owner: principal }
  {
    total-migrations: uint,
    total-regrets: uint,
    average-regret: uint,
    last-migration-id: uint,
    cycles-detected: uint
  }
)

;; Tracks which format combinations result in most regret
(define-map format-pair-stats
  { from-format: (string-ascii 20), to-format: (string-ascii 20) }
  {
    migration-count: uint,
    regret-count: uint,
    total-regret: uint,
    average-regret: uint
  }
)

;; Tracks format popularity over time
(define-map format-adoption-stats
  { format: (string-ascii 20) }
  {
    adoptions: uint,
    abandonments: uint,
    net-popularity: int
  }
)

;; Public Functions

;; Log a new format migration
(define-public (log-migration (from-format (string-ascii 20)) (to-format (string-ascii 20)) (reason (string-ascii 500)))
  (let
    (
      (migration-id (+ (var-get total-migrations) u1))
      (project-owner tx-sender)
      (current-block stacks-block-height)
    )
    ;; Validate formats are different
    (asserts! (not (is-eq from-format to-format)) ERR_SAME_FORMAT)
    
    ;; Validate both formats are supported
    (asserts! (is-valid-format from-format) ERR_INVALID_FORMAT)
    (asserts! (is-valid-format to-format) ERR_INVALID_FORMAT)
    
    ;; Validate reason length
    (asserts! (<= (len reason) MAX_REASON_LENGTH) ERR_REASON_TOO_LONG)
    
    ;; Store the migration
    (map-set migrations
      { migration-id: migration-id }
      {
        project-owner: project-owner,
        from-format: from-format,
        to-format: to-format,
        reason: reason,
        regret-level: none,
        regret-reason: none,
        block-height: current-block,
        days-to-regret: none
      }
    )
    
    ;; Update project stats
    (update-project-stats project-owner migration-id)
    
    ;; Update format pair stats
    (update-format-pair-stats from-format to-format u0 false)
    
    ;; Update format adoption stats
    (update-format-adoption from-format to-format)
    
    ;; Update global counter
    (var-set total-migrations migration-id)
    
    (ok migration-id)
  )
)

;; Add regret to an existing migration
(define-public (log-regret (migration-id uint) (regret-level uint) (regret-reason (string-ascii 500)))
  (let
    (
      (migration (unwrap! (map-get? migrations { migration-id: migration-id }) ERR_MIGRATION_NOT_FOUND))
      (current-block stacks-block-height)
      (migration-block (get block-height migration))
      (blocks-passed (- current-block migration-block))
      ;; Approximate days (assuming ~10 min blocks, 144 blocks per day)
      (days-to-regret (/ blocks-passed u144))
    )
    ;; Only project owner can add regret
    (asserts! (is-eq tx-sender (get project-owner migration)) ERR_UNAUTHORIZED)
    
    ;; Check if already has regret
    (asserts! (is-none (get regret-level migration)) ERR_ALREADY_HAS_REGRET)
    
    ;; Validate regret level
    (asserts! (<= regret-level MAX_REGRET_LEVEL) ERR_INVALID_REGRET_LEVEL)
    
    ;; Validate reason length
    (asserts! (<= (len regret-reason) MAX_REASON_LENGTH) ERR_REASON_TOO_LONG)
    
    ;; Update the migration with regret
    (map-set migrations
      { migration-id: migration-id }
      (merge migration {
        regret-level: (some regret-level),
        regret-reason: (some regret-reason),
        days-to-regret: (some days-to-regret)
      })
    )
    
    ;; Update format pair stats with regret
    (update-format-pair-stats 
      (get from-format migration) 
      (get to-format migration) 
      regret-level 
      true
    )
    
    ;; Update global regret counters
    (var-set migrations-with-regret (+ (var-get migrations-with-regret) u1))
    (var-set total-regret-accumulated (+ (var-get total-regret-accumulated) regret-level))
    
    ;; Update project regret stats
    (update-project-regret-stats tx-sender regret-level)
    
    (ok true)
  )
)

;; Update migration reason (before regret is added)
(define-public (update-migration-reason (migration-id uint) (new-reason (string-ascii 500)))
  (let
    (
      (migration (unwrap! (map-get? migrations { migration-id: migration-id }) ERR_MIGRATION_NOT_FOUND))
    )
    ;; Only project owner can update
    (asserts! (is-eq tx-sender (get project-owner migration)) ERR_UNAUTHORIZED)
    
    ;; Can only update if no regret yet
    (asserts! (is-none (get regret-level migration)) ERR_ALREADY_HAS_REGRET)
    
    ;; Validate reason length
    (asserts! (<= (len new-reason) MAX_REASON_LENGTH) ERR_REASON_TOO_LONG)
    
    ;; Update the migration
    (map-set migrations
      { migration-id: migration-id }
      (merge migration { reason: new-reason })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get migration details
(define-read-only (get-migration (migration-id uint))
  (map-get? migrations { migration-id: migration-id })
)

;; Get project migration statistics
(define-read-only (get-project-stats (project-owner principal))
  (map-get? project-migration-stats { project-owner: project-owner })
)

;; Get format pair statistics
(define-read-only (get-format-pair-stats (from-format (string-ascii 20)) (to-format (string-ascii 20)))
  (map-get? format-pair-stats { from-format: from-format, to-format: to-format })
)

;; Get format adoption statistics
(define-read-only (get-format-adoption-stats (format (string-ascii 20)))
  (map-get? format-adoption-stats { format: format })
)

;; Get total migrations count
(define-read-only (get-total-migrations)
  (ok (var-get total-migrations))
)

;; Get migrations with regret count
(define-read-only (get-migrations-with-regret)
  (ok (var-get migrations-with-regret))
)

;; Get total regret accumulated
(define-read-only (get-total-regret-accumulated)
  (ok (var-get total-regret-accumulated))
)

;; Calculate overall regret rate
(define-read-only (get-regret-rate)
  (let
    (
      (total (var-get total-migrations))
      (with-regret (var-get migrations-with-regret))
    )
    (if (> total u0)
      (ok (/ (* with-regret u100) total))
      (ok u0)
    )
  )
)

;; Private Functions

;; Validate if format is supported
(define-private (is-valid-format (format (string-ascii 20)))
  (or
    (is-eq format FORMAT_JSON)
    (is-eq format FORMAT_YAML)
    (is-eq format FORMAT_TOML)
    (is-eq format FORMAT_JSON5)
    (is-eq format FORMAT_HCL)
    (is-eq format FORMAT_ENV)
    (is-eq format FORMAT_XML)
    (is-eq format FORMAT_INI)
  )
)

;; Update project migration statistics
(define-private (update-project-stats (project-owner principal) (migration-id uint))
  (let
    (
      (current-stats (default-to
        { total-migrations: u0, total-regrets: u0, average-regret: u0, last-migration-id: u0, cycles-detected: u0 }
        (map-get? project-migration-stats { project-owner: project-owner })
      ))
      (new-total (+ (get total-migrations current-stats) u1))
    )
    (map-set project-migration-stats
      { project-owner: project-owner }
      (merge current-stats {
        total-migrations: new-total,
        last-migration-id: migration-id
      })
    )
  )
)

;; Update project regret statistics
(define-private (update-project-regret-stats (project-owner principal) (regret-level uint))
  (let
    (
      (current-stats (unwrap-panic (map-get? project-migration-stats { project-owner: project-owner })))
      (new-regrets (+ (get total-regrets current-stats) u1))
      (new-average (/ (+ (* (get average-regret current-stats) (get total-regrets current-stats)) regret-level) new-regrets))
    )
    (map-set project-migration-stats
      { project-owner: project-owner }
      (merge current-stats {
        total-regrets: new-regrets,
        average-regret: new-average
      })
    )
  )
)

;; Update format pair statistics
(define-private (update-format-pair-stats (from-format (string-ascii 20)) (to-format (string-ascii 20)) (regret-level uint) (has-regret bool))
  (let
    (
      (current-stats (default-to
        { migration-count: u0, regret-count: u0, total-regret: u0, average-regret: u0 }
        (map-get? format-pair-stats { from-format: from-format, to-format: to-format })
      ))
      (new-migration-count (if has-regret (get migration-count current-stats) (+ (get migration-count current-stats) u1)))
      (new-regret-count (if has-regret (+ (get regret-count current-stats) u1) (get regret-count current-stats)))
      (new-total-regret (if has-regret (+ (get total-regret current-stats) regret-level) (get total-regret current-stats)))
      (new-average (if (> new-regret-count u0) (/ new-total-regret new-regret-count) u0))
    )
    (map-set format-pair-stats
      { from-format: from-format, to-format: to-format }
      {
        migration-count: new-migration-count,
        regret-count: new-regret-count,
        total-regret: new-total-regret,
        average-regret: new-average
      }
    )
  )
)

;; Update format adoption statistics
(define-private (update-format-adoption (from-format (string-ascii 20)) (to-format (string-ascii 20)))
  (begin
    ;; Increment abandonments for from-format
    (let
      (
        (from-stats (default-to
          { adoptions: u0, abandonments: u0, net-popularity: 0 }
          (map-get? format-adoption-stats { format: from-format })
        ))
        (new-abandonments (+ (get abandonments from-stats) u1))
        (new-net (- (to-int (get adoptions from-stats)) (to-int new-abandonments)))
      )
      (map-set format-adoption-stats
        { format: from-format }
        (merge from-stats {
          abandonments: new-abandonments,
          net-popularity: new-net
        })
      )
    )
    ;; Increment adoptions for to-format
    (let
      (
        (to-stats (default-to
          { adoptions: u0, abandonments: u0, net-popularity: 0 }
          (map-get? format-adoption-stats { format: to-format })
        ))
        (new-adoptions (+ (get adoptions to-stats) u1))
        (new-net (- (to-int new-adoptions) (to-int (get abandonments to-stats))))
      )
      (map-set format-adoption-stats
        { format: to-format }
        (merge to-stats {
          adoptions: new-adoptions,
          net-popularity: new-net
        })
      )
    )
  )
)

