;; Timezone Chaos Normalizer
;; Explains why 3am is 'flexible' for someone
;; A smart contract for managing timezone differences and meeting time proposals

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-timezone (err u102))
(define-constant err-invalid-time (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-offset (err u106))

;; Timezone offset limits (-12 to +14 hours)
(define-constant min-timezone-offset -12)
(define-constant max-timezone-offset 14)

;; Data Variables
(define-data-var meeting-counter uint u0)
(define-data-var participant-counter uint u0)

;; Data Maps
;; Store participant timezone information
(define-map participant-timezones
  principal
  {
    timezone-offset: int,
    registered-at: uint,
    preferred-start-hour: uint,
    preferred-end-hour: uint
  }
)

;; Store meeting proposals
(define-map meeting-proposals
  uint
  {
    proposer: principal,
    base-timestamp: uint,
    base-timezone: int,
    description: (string-ascii 256),
    created-at: uint,
    active: bool
  }
)

;; Store meeting participants
(define-map meeting-participants
  { meeting-id: uint, participant: principal }
  {
    local-time: uint,
    flexibility-score: uint,
    accepted: bool
  }
)

;; Store timezone justifications
(define-map timezone-justifications
  { meeting-id: uint, participant: principal }
  (string-ascii 512)
)

;; Read-only functions

(define-read-only (get-participant-timezone (participant principal))
  (ok (map-get? participant-timezones participant))
)

(define-read-only (get-meeting-proposal (meeting-id uint))
  (ok (map-get? meeting-proposals meeting-id))
)

(define-read-only (get-meeting-participant-info (meeting-id uint) (participant principal))
  (ok (map-get? meeting-participants { meeting-id: meeting-id, participant: participant }))
)

(define-read-only (get-justification (meeting-id uint) (participant principal))
  (ok (map-get? timezone-justifications { meeting-id: meeting-id, participant: participant }))
)

(define-read-only (calculate-local-time (base-time uint) (from-offset int) (to-offset int))
  (let
    (
      (offset-diff (- to-offset from-offset))
      (hours-in-seconds (* offset-diff 3600))
    )
    (if (>= hours-in-seconds 0)
      (ok (+ base-time (to-uint hours-in-seconds)))
      (ok (- base-time (to-uint (* hours-in-seconds -1))))
    )
  )
)

(define-read-only (get-hour-from-timestamp (timestamp uint))
  (ok (/ (mod timestamp u86400) u3600))
)

(define-read-only (is-timezone-valid (offset int))
  (and (>= offset min-timezone-offset) (<= offset max-timezone-offset))
)

(define-read-only (calculate-flexibility-score (hour uint))
  ;; Score is higher for unreasonable hours
  ;; 0-6am and 10pm-midnight get high scores (less flexible)
  (if (or (<= hour u6) (>= hour u22))
    u90  ;; Very inflexible
    (if (or (<= hour u8) (>= hour u20))
      u60  ;; Moderately inflexible
      u20  ;; Flexible business hours
    )
  )
)

(define-read-only (get-meeting-counter)
  (ok (var-get meeting-counter))
)

(define-read-only (get-participant-counter)
  (ok (var-get participant-counter))
)

;; Public functions

(define-public (register-timezone (timezone-offset int) (preferred-start uint) (preferred-end uint) (current-height uint))
  (begin
    (asserts! (is-timezone-valid timezone-offset) err-invalid-timezone)
    (asserts! (< preferred-start u24) err-invalid-time)
    (asserts! (< preferred-end u24) err-invalid-time)
    (asserts! (< preferred-start preferred-end) err-invalid-time)
    (map-set participant-timezones tx-sender
      {
        timezone-offset: timezone-offset,
        registered-at: current-height,
        preferred-start-hour: preferred-start,
        preferred-end-hour: preferred-end
      }
    )
    (var-set participant-counter (+ (var-get participant-counter) u1))
    (ok true)
  )
)

(define-public (update-timezone (timezone-offset int))
  (let
    (
      (existing (unwrap! (map-get? participant-timezones tx-sender) err-not-found))
    )
    (asserts! (is-timezone-valid timezone-offset) err-invalid-timezone)
    (map-set participant-timezones tx-sender
      (merge existing { timezone-offset: timezone-offset })
    )
    (ok true)
  )
)

(define-public (propose-meeting-time (base-timestamp uint) (base-timezone int) (description (string-ascii 256)) (current-height uint))
  (let
    (
      (meeting-id (+ (var-get meeting-counter) u1))
    )
    (asserts! (is-timezone-valid base-timezone) err-invalid-timezone)
    (asserts! (is-some (map-get? participant-timezones tx-sender)) err-not-found)
    (map-set meeting-proposals meeting-id
      {
        proposer: tx-sender,
        base-timestamp: base-timestamp,
        base-timezone: base-timezone,
        description: description,
        created-at: current-height,
        active: true
      }
    )
    (var-set meeting-counter meeting-id)
    (ok meeting-id)
  )
)

(define-public (add-participant-to-meeting (meeting-id uint) (participant principal))
  (let
    (
      (meeting (unwrap! (map-get? meeting-proposals meeting-id) err-not-found))
      (participant-tz (unwrap! (map-get? participant-timezones participant) err-not-found))
      (local-time-result (unwrap-panic (calculate-local-time 
        (get base-timestamp meeting)
        (get base-timezone meeting)
        (get timezone-offset participant-tz)
      )))
      (hour (unwrap-panic (get-hour-from-timestamp local-time-result)))
      (flexibility (calculate-flexibility-score hour))
    )
    (asserts! (is-eq tx-sender (get proposer meeting)) err-unauthorized)
    (map-set meeting-participants
      { meeting-id: meeting-id, participant: participant }
      {
        local-time: local-time-result,
        flexibility-score: flexibility,
        accepted: false
      }
    )
    (ok true)
  )
)

(define-public (accept-meeting-time (meeting-id uint))
  (let
    (
      (participant-info (unwrap! (map-get? meeting-participants 
        { meeting-id: meeting-id, participant: tx-sender }) err-not-found))
    )
    (map-set meeting-participants
      { meeting-id: meeting-id, participant: tx-sender }
      (merge participant-info { accepted: true })
    )
    (ok true)
  )
)

(define-public (set-justification (meeting-id uint) (justification (string-ascii 512)))
  (let
    (
      (meeting (unwrap! (map-get? meeting-proposals meeting-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get proposer meeting)) err-unauthorized)
    (map-set timezone-justifications
      { meeting-id: meeting-id, participant: tx-sender }
      justification
    )
    (ok true)
  )
)

(define-public (cancel-meeting (meeting-id uint))
  (let
    (
      (meeting (unwrap! (map-get? meeting-proposals meeting-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get proposer meeting)) err-unauthorized)
    (map-set meeting-proposals meeting-id
      (merge meeting { active: false })
    )
    (ok true)
  )
)

(define-public (update-preferred-hours (start-hour uint) (end-hour uint))
  (let
    (
      (existing (unwrap! (map-get? participant-timezones tx-sender) err-not-found))
    )
    (asserts! (< start-hour u24) err-invalid-time)
    (asserts! (< end-hour u24) err-invalid-time)
    (asserts! (< start-hour end-hour) err-invalid-time)
    (map-set participant-timezones tx-sender
      (merge existing 
        { 
          preferred-start-hour: start-hour,
          preferred-end-hour: end-hour 
        }
      )
    )
    (ok true)
  )
)

;; title: timezone-chaos-normalizer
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

