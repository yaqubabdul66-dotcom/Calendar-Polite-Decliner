;; Optional Attendee Maximizer
;; Marks everyone optional except the organizer
;; Standalone contract with no cross-contract calls or traits

;; Errors
(define-constant err-unauthorized (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid (err u203))

;; Data variables
(define-data-var meeting-counter uint u0)

;; Meeting structure
(define-map meetings
  uint
  {
    organizer: principal,
    title: (string-ascii 128),
    created-at: uint,
    active: bool
  }
)

;; Attendee structure: default optional
(define-map meeting-attendees
  { meeting-id: uint, attendee: principal }
  {
    is-required: bool,
    joined-at: uint
  }
)

;; Read-only functions

(define-read-only (get-meeting (meeting-id uint))
  (ok (map-get? meetings meeting-id))
)

(define-read-only (get-attendee (meeting-id uint) (who principal))
  (ok (map-get? meeting-attendees { meeting-id: meeting-id, attendee: who }))
)

(define-read-only (is-organizer (meeting-id uint) (who principal))
  (let (
      (m (map-get? meetings meeting-id))
    )
    (ok (and (is-some m) (is-eq (get organizer (unwrap-panic m)) who)))
  )
)

;; Internal helpers
(define-private (assert-organizer (meeting-id uint))
  (let ((m (unwrap! (map-get? meetings meeting-id) err-not-found)))
    (asserts! (is-eq tx-sender (get organizer m)) err-unauthorized)
    (ok true)
  )
)

(define-private (attendee-exists? (meeting-id uint) (who principal))
  (is-some (map-get? meeting-attendees { meeting-id: meeting-id, attendee: who }))
)

;; Public functions

(define-public (create-meeting (title (string-ascii 128)) (current-height uint))
  (let ((id (+ (var-get meeting-counter) u1)))
    (map-set meetings id
      {
        organizer: tx-sender,
        title: title,
        created-at: current-height,
        active: true
      }
    )
    ;; Add organizer as required attendee
    (map-set meeting-attendees { meeting-id: id, attendee: tx-sender }
      {
        is-required: true,
        joined-at: current-height
      }
    )
    (var-set meeting-counter id)
    (ok id)
  )
)

(define-public (add-attendee (meeting-id uint) (who principal) (current-height uint))
  (begin
    (unwrap! (assert-organizer meeting-id) err-unauthorized)
    (asserts! (not (attendee-exists? meeting-id who)) err-already-exists)
    (map-set meeting-attendees { meeting-id: meeting-id, attendee: who }
      {
        is-required: false,
        joined-at: current-height
      }
    )
    (ok true)
  )
)

(define-public (remove-attendee (meeting-id uint) (who principal))
  (begin
    (unwrap! (assert-organizer meeting-id) err-unauthorized)
    (unwrap! (map-get? meeting-attendees { meeting-id: meeting-id, attendee: who }) err-not-found)
    (map-delete meeting-attendees { meeting-id: meeting-id, attendee: who })
    (ok true)
  )
)

(define-public (convert-all-to-optional (meeting-id uint))
  ;; Since Clarity lacks iteration over maps, we re-apply rule on-demand per attendee
  ;; The function sets the caller to optional unless they are organizer
  (let ((m (unwrap! (map-get? meetings meeting-id) err-not-found)))
    (if (is-eq tx-sender (get organizer m))
      (ok false)
      (let ((att? (map-get? meeting-attendees { meeting-id: meeting-id, attendee: tx-sender })))
        (if (is-some att?)
          (begin
            (map-set meeting-attendees { meeting-id: meeting-id, attendee: tx-sender }
              (merge (unwrap-panic att?) { is-required: false })
            )
            (ok true)
          )
          (ok false)
        )
      )
    )
  )
)

(define-public (set-required (meeting-id uint) (who principal) (required bool))
  (begin
    (unwrap! (assert-organizer meeting-id) err-unauthorized)
    (let ((att (unwrap! (map-get? meeting-attendees { meeting-id: meeting-id, attendee: who }) err-not-found)))
      (map-set meeting-attendees { meeting-id: meeting-id, attendee: who }
        (merge att { is-required: required })
      )
    )
    (ok true)
  )
)

(define-public (deactivate-meeting (meeting-id uint))
  (begin
    (unwrap! (assert-organizer meeting-id) err-unauthorized)
    (let ((m (unwrap! (map-get? meetings meeting-id) err-not-found)))
      (map-set meetings meeting-id (merge m { active: false }))
    )
    (ok true)
  )
)

;; Utility views
(define-read-only (get-meeting-info (meeting-id uint))
  (let ((m (map-get? meetings meeting-id)))
    (ok m)
  )
)

(define-read-only (is-attendee-required (meeting-id uint) (who principal))
  (let ((att (map-get? meeting-attendees { meeting-id: meeting-id, attendee: who })))
    (ok (and (is-some att) (get is-required (unwrap-panic att))))
  )
)

(define-read-only (list-membership (meeting-id uint) (who principal))
  (ok (map-get? meeting-attendees { meeting-id: meeting-id, attendee: who }))
)

;; Sanity helpers
(define-public (join-as-optional (meeting-id uint) (current-height uint))
  (begin
    (asserts! (is-some (map-get? meetings meeting-id)) err-not-found)
    (if (attendee-exists? meeting-id tx-sender)
      (ok false)
      (begin
        (map-set meeting-attendees { meeting-id: meeting-id, attendee: tx-sender }
          {
            is-required: false,
            joined-at: current-height
          }
        )
        (ok true)
      )
    )
  )
)

;; title: optional-attendee-maximizer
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

