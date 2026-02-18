;; title: indentation-error-rage-meter
;; version: 1.0.0
;; summary: Tracks developer blood pressure spikes from invisible whitespace parsing failures
;; description: Records rage incidents caused by config format indentation errors,
;;              particularly YAML, and maintains historical data of developer frustration

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_RAGE_LEVEL (err u101))
(define-constant ERR_INCIDENT_NOT_FOUND (err u102))
(define-constant ERR_INVALID_FORMAT (err u103))
(define-constant ERR_DESCRIPTION_TOO_LONG (err u104))
(define-constant MAX_RAGE_LEVEL u100)
(define-constant MAX_DESCRIPTION_LENGTH u500)

;; Supported config formats
(define-constant FORMAT_YAML "yaml")
(define-constant FORMAT_TOML "toml")
(define-constant FORMAT_JSON "json")
(define-constant FORMAT_JSON5 "json5")
(define-constant FORMAT_HCL "hcl")
(define-constant FORMAT_ENV "env")

;; Data Variables
(define-data-var total-incidents uint u0)
(define-data-var total-rage-accumulated uint u0)

;; Data Maps
;; Stores individual rage incidents
(define-map rage-incidents
  { incident-id: uint }
  {
    developer: principal,
    format: (string-ascii 20),
    rage-level: uint,
    description: (string-ascii 500),
    block-height: uint
  }
)

;; Tracks cumulative rage per developer
(define-map developer-rage-stats
  { developer: principal }
  {
    total-incidents: uint,
    total-rage: uint,
    highest-rage: uint,
    last-incident-id: uint
  }
)

;; Tracks rage statistics per format
(define-map format-rage-stats
  { format: (string-ascii 20) }
  {
    incident-count: uint,
    total-rage: uint,
    average-rage: uint
  }
)

;; Public Functions

;; Record a new rage incident
(define-public (record-rage-incident (format (string-ascii 20)) (rage-level uint) (description (string-ascii 500)))
  (let
    (
      (incident-id (+ (var-get total-incidents) u1))
      (developer tx-sender)
      (current-block stacks-block-height)
    )
    ;; Validate rage level
    (asserts! (<= rage-level MAX_RAGE_LEVEL) ERR_INVALID_RAGE_LEVEL)
    
    ;; Validate format
    (asserts! (is-valid-format format) ERR_INVALID_FORMAT)
    
    ;; Validate description length
    (asserts! (<= (len description) MAX_DESCRIPTION_LENGTH) ERR_DESCRIPTION_TOO_LONG)
    
    ;; Store the incident
    (map-set rage-incidents
      { incident-id: incident-id }
      {
        developer: developer,
        format: format,
        rage-level: rage-level,
        description: description,
        block-height: current-block
      }
    )
    
    ;; Update developer stats
    (update-developer-stats developer rage-level incident-id)
    
    ;; Update format stats
    (update-format-stats format rage-level)
    
    ;; Update global counters
    (var-set total-incidents incident-id)
    (var-set total-rage-accumulated (+ (var-get total-rage-accumulated) rage-level))
    
    (ok incident-id)
  )
)

;; Update an incident description (only by original developer)
(define-public (update-incident-description (incident-id uint) (new-description (string-ascii 500)))
  (let
    (
      (incident (unwrap! (map-get? rage-incidents { incident-id: incident-id }) ERR_INCIDENT_NOT_FOUND))
    )
    ;; Only original developer can update
    (asserts! (is-eq tx-sender (get developer incident)) ERR_UNAUTHORIZED)
    
    ;; Validate description length
    (asserts! (<= (len new-description) MAX_DESCRIPTION_LENGTH) ERR_DESCRIPTION_TOO_LONG)
    
    ;; Update the incident
    (map-set rage-incidents
      { incident-id: incident-id }
      (merge incident { description: new-description })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get incident details
(define-read-only (get-rage-incident (incident-id uint))
  (map-get? rage-incidents { incident-id: incident-id })
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-rage-stats { developer: developer })
)

;; Get format statistics
(define-read-only (get-format-stats (format (string-ascii 20)))
  (map-get? format-rage-stats { format: format })
)

;; Get total incidents count
(define-read-only (get-total-incidents)
  (ok (var-get total-incidents))
)

;; Get total accumulated rage
(define-read-only (get-total-rage-accumulated)
  (ok (var-get total-rage-accumulated))
)

;; Get average rage level across all incidents
(define-read-only (get-global-average-rage)
  (let
    (
      (total (var-get total-incidents))
      (accumulated (var-get total-rage-accumulated))
    )
    (if (> total u0)
      (ok (/ accumulated total))
      (ok u0)
    )
  )
)

;; Check if a developer has any incidents
(define-read-only (has-developer-rage (developer principal))
  (is-some (map-get? developer-rage-stats { developer: developer }))
)

;; Private Functions

;; Validate if format is supported
(define-private (is-valid-format (format (string-ascii 20)))
  (or
    (is-eq format FORMAT_YAML)
    (is-eq format FORMAT_TOML)
    (is-eq format FORMAT_JSON)
    (is-eq format FORMAT_JSON5)
    (is-eq format FORMAT_HCL)
    (is-eq format FORMAT_ENV)
  )
)

;; Update developer rage statistics
(define-private (update-developer-stats (developer principal) (rage-level uint) (incident-id uint))
  (let
    (
      (current-stats (default-to
        { total-incidents: u0, total-rage: u0, highest-rage: u0, last-incident-id: u0 }
        (map-get? developer-rage-stats { developer: developer })
      ))
      (new-total-incidents (+ (get total-incidents current-stats) u1))
      (new-total-rage (+ (get total-rage current-stats) rage-level))
      (new-highest (if (> rage-level (get highest-rage current-stats))
                     rage-level
                     (get highest-rage current-stats)))
    )
    (map-set developer-rage-stats
      { developer: developer }
      {
        total-incidents: new-total-incidents,
        total-rage: new-total-rage,
        highest-rage: new-highest,
        last-incident-id: incident-id
      }
    )
  )
)

;; Update format rage statistics
(define-private (update-format-stats (format (string-ascii 20)) (rage-level uint))
  (let
    (
      (current-stats (default-to
        { incident-count: u0, total-rage: u0, average-rage: u0 }
        (map-get? format-rage-stats { format: format })
      ))
      (new-count (+ (get incident-count current-stats) u1))
      (new-total (+ (get total-rage current-stats) rage-level))
      (new-average (/ new-total new-count))
    )
    (map-set format-rage-stats
      { format: format }
      {
        incident-count: new-count,
        total-rage: new-total,
        average-rage: new-average
      }
    )
  )
)

