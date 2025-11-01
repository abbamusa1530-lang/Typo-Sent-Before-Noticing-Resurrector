;; Regret Timeline Calculator
;; Determines exact moment boss noticed 'thnak you' email

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data variables
(define-data-var incident-counter uint u0)

;; Data maps
(define-map typo-incidents
  { incident-id: uint }
  {
    sender: principal,
    email-subject: (string-ascii 200),
    typo-text: (string-ascii 100),
    sent-timestamp: uint,
    discovered-timestamp: uint,
    severity-score: uint,
    estimated-notice-time: uint,
    regret-intensity: uint,
    recipient-type: (string-ascii 50)
  }
)

(define-map user-incident-count
  { user: principal }
  { count: uint }
)

(define-map detection-probabilities
  { time-window: uint }
  { probability: uint }
)

;; Private functions
(define-private (calculate-notice-time (sent-time uint) (discovered-time uint) (severity uint))
  (let
    (
      (time-diff (- discovered-time sent-time))
      (base-estimate (/ time-diff u2))
      (severity-factor (/ severity u10))
    )
    (+ base-estimate (* severity-factor u60)) ;; Add severity impact in seconds
  )
)

(define-private (calculate-regret-intensity (severity uint) (recipient-type (string-ascii 50)))
  (let
    (
      (base-intensity severity)
      (type-multiplier 
        (if (is-eq recipient-type "boss")
          u3
          (if (is-eq recipient-type "client")
            u2
            u1
          )
        )
      )
    )
    (* base-intensity type-multiplier)
  )
)

(define-private (increment-user-count (user principal))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? user-incident-count { user: user })))
    )
    (map-set user-incident-count
      { user: user }
      { count: (+ (get count current-count) u1) }
    )
  )
)

;; Read-only functions
(define-read-only (get-incident (incident-id uint))
  (ok (map-get? typo-incidents { incident-id: incident-id }))
)

(define-read-only (get-user-incident-count (user principal))
  (ok (default-to { count: u0 } (map-get? user-incident-count { user: user })))
)

(define-read-only (get-total-incidents)
  (ok (var-get incident-counter))
)

(define-read-only (calculate-time-until-notice (sent-time uint) (current-time uint) (severity uint))
  (let
    (
      (elapsed (- current-time sent-time))
      (base-window u300) ;; 5 minutes baseline
      (severity-adjustment (/ (* severity u60) u100)) ;; Scale with severity
    )
    (ok (if (< elapsed base-window)
      (- (+ base-window severity-adjustment) elapsed)
      u0
    ))
  )
)

(define-read-only (get-detection-probability (time-window uint))
  (ok (default-to { probability: u50 } (map-get? detection-probabilities { time-window: time-window })))
)

(define-read-only (estimate-regret-level (severity uint) (time-elapsed uint))
  (let
    (
      (time-factor (if (< time-elapsed u60) u10 (if (< time-elapsed u300) u5 u2)))
      (regret-score (* severity time-factor))
    )
    (ok regret-score)
  )
)

;; Public functions
(define-public (record-typo-incident
  (email-subject (string-ascii 200))
  (typo-text (string-ascii 100))
  (sent-timestamp uint)
  (discovered-timestamp uint)
  (severity-score uint)
  (recipient-type (string-ascii 50))
  )
  (let
    (
      (incident-id (+ (var-get incident-counter) u1))
      (estimated-notice (calculate-notice-time sent-timestamp discovered-timestamp severity-score))
      (regret-intensity (calculate-regret-intensity severity-score recipient-type))
    )
    (asserts! (> discovered-timestamp sent-timestamp) err-invalid-input)
    (asserts! (<= severity-score u100) err-invalid-input)
    
    (map-set typo-incidents
      { incident-id: incident-id }
      {
        sender: tx-sender,
        email-subject: email-subject,
        typo-text: typo-text,
        sent-timestamp: sent-timestamp,
        discovered-timestamp: discovered-timestamp,
        severity-score: severity-score,
        estimated-notice-time: estimated-notice,
        regret-intensity: regret-intensity,
        recipient-type: recipient-type
      }
    )
    
    (var-set incident-counter incident-id)
    (increment-user-count tx-sender)
    (ok incident-id)
  )
)

(define-public (update-detection-probability (time-window uint) (probability uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= probability u100) err-invalid-input)
    
    (map-set detection-probabilities
      { time-window: time-window }
      { probability: probability }
    )
    (ok true)
  )
)

(define-public (analyze-incident (incident-id uint))
  (let
    (
      (incident (unwrap! (map-get? typo-incidents { incident-id: incident-id }) err-not-found))
    )
    (ok {
      severity: (get severity-score incident),
      estimated-notice: (get estimated-notice-time incident),
      regret-level: (get regret-intensity incident),
      time-elapsed: (- (get discovered-timestamp incident) (get sent-timestamp incident))
    })
  )
)

;; title: regret-timeline-calculator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

