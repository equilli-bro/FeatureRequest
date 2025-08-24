
;; title: FeatureRequest
;; version: 1.0.0
;; summary: A voting system smart contract for software feature prioritization
;; description: This contract allows users to submit feature requests, vote on them, 
;;              and helps prioritize development based on community feedback.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-INVALID-FEATURE (err u103))
(define-constant ERR-FEATURE-CLOSED (err u104))

;; data vars
(define-data-var next-feature-id uint u1)

;; data maps
;; Map to store feature requests
(define-map features
  uint ;; feature-id
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    submitter: principal,
    votes: uint,
    status: (string-ascii 20), ;; "open", "closed", "implemented"
    created-at: uint
  }
)

;; Map to track user votes for each feature
(define-map user-votes
  { feature-id: uint, voter: principal }
  { voted: bool }
)

;; public functions

;; Submit a new feature request
(define-public (submit-feature (title (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (feature-id (var-get next-feature-id))
    )
    (begin
      (map-set features feature-id
        {
          title: title,
          description: description,
          submitter: tx-sender,
          votes: u0,
          status: "open",
          created-at: block-height
        }
      )
      (var-set next-feature-id (+ feature-id u1))
      (ok feature-id)
    )
  )
)

;; Vote for a feature request
(define-public (vote-feature (feature-id uint))
  (let
    (
      (feature (unwrap! (map-get? features feature-id) ERR-NOT-FOUND))
      (voter-key { feature-id: feature-id, voter: tx-sender })
    )
    (begin
      ;; Check if feature exists and is open
      (asserts! (is-eq (get status feature) "open") ERR-FEATURE-CLOSED)
      ;; Check if user hasn't voted already
      (asserts! (is-none (map-get? user-votes voter-key)) ERR-ALREADY-VOTED)
      ;; Record the vote
      (map-set user-votes voter-key { voted: true })
      ;; Increment vote count
      (map-set features feature-id
        (merge feature { votes: (+ (get votes feature) u1) })
      )
      (ok true)
    )
  )
)

;; Remove vote from a feature request
(define-public (remove-vote (feature-id uint))
  (let
    (
      (feature (unwrap! (map-get? features feature-id) ERR-NOT-FOUND))
      (voter-key { feature-id: feature-id, voter: tx-sender })
    )
    (begin
      ;; Check if feature exists and is open
      (asserts! (is-eq (get status feature) "open") ERR-FEATURE-CLOSED)
      ;; Check if user has voted
      (asserts! (is-some (map-get? user-votes voter-key)) ERR-NOT-FOUND)
      ;; Remove the vote record
      (map-delete user-votes voter-key)
      ;; Decrement vote count
      (map-set features feature-id
        (merge feature { votes: (- (get votes feature) u1) })
      )
      (ok true)
    )
  )
)

;; Owner function to update feature status
(define-public (update-feature-status (feature-id uint) (new-status (string-ascii 20)))
  (let
    (
      (feature (unwrap! (map-get? features feature-id) ERR-NOT-FOUND))
    )
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
      (map-set features feature-id
        (merge feature { status: new-status })
      )
      (ok true)
    )
  )
)

;; read only functions

;; Get feature details by ID
(define-read-only (get-feature (feature-id uint))
  (map-get? features feature-id)
)

;; Check if a user has voted for a specific feature
(define-read-only (has-user-voted (feature-id uint) (voter principal))
  (is-some (map-get? user-votes { feature-id: feature-id, voter: voter }))
)

;; Get the next feature ID (useful for frontends)
(define-read-only (get-next-feature-id)
  (var-get next-feature-id)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  CONTRACT-OWNER
)

;; Get total number of features submitted
(define-read-only (get-total-features)
  (- (var-get next-feature-id) u1)
)

;; private functions
;;

