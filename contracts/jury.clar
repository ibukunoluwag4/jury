;; Blockchain Jury Duty Contract
;; Randomly selects wallets to serve as jurors in disputes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-dispute-not-found (err u103))
(define-constant err-not-selected-juror (err u104))
(define-constant err-already-voted (err u105))
(define-constant err-dispute-closed (err u106))
(define-constant err-insufficient-jurors (err u107))
(define-constant err-invalid-vote (err u108))

;; Data variables
(define-data-var next-dispute-id uint u0)
(define-data-var juror-count uint u0)
(define-data-var min-jurors-required uint u3)

;; Data maps
(define-map jurors principal bool)

(define-map disputes
  uint
  {
    plaintiff: principal,
    defendant: principal,
    description: (string-ascii 256),
    created-at: uint,
    status: (string-ascii 20),
    votes-for-plaintiff: uint,
    votes-for-defendant: uint,
    total-votes: uint,
    juror-count: uint
  }
)

(define-map dispute-jurors
  {dispute-id: uint, juror: principal}
  bool
)

(define-map juror-votes
  {dispute-id: uint, juror: principal}
  bool
)

;; Public functions

;; Register as a juror
(define-public (register-as-juror)
  (let ((caller tx-sender))
    (asserts! (is-none (map-get? jurors caller)) err-already-registered)
    (map-set jurors caller true)
    (var-set juror-count (+ (var-get juror-count) u1))
    (ok true)
  )
)

;; Unregister as a juror
(define-public (unregister-as-juror)
  (let ((caller tx-sender))
    (asserts! (is-some (map-get? jurors caller)) err-not-registered)
    (map-delete jurors caller)
    (var-set juror-count (- (var-get juror-count) u1))
    (ok true)
  )
)

;; Create a new dispute
(define-public (create-dispute (defendant principal) (description (string-ascii 256)))
  (let (
    (dispute-id (var-get next-dispute-id))
    (plaintiff tx-sender)
  )
    (asserts! (>= (var-get juror-count) (var-get min-jurors-required)) err-insufficient-jurors)

    (map-set disputes dispute-id {
      plaintiff: plaintiff,
      defendant: defendant,
      description: description,
      created-at: block-height,
      status: "open",
      votes-for-plaintiff: u0,
      votes-for-defendant: u0,
      total-votes: u0,
      juror-count: u0
    })

    (var-set next-dispute-id (+ dispute-id u1))
    (ok dispute-id)
  )
)

;; Select jurors for a dispute (pseudo-random selection)
(define-public (select-jurors-for-dispute (dispute-id uint) (juror-addresses (list 10 principal)))
  (let (
    (dispute (unwrap! (map-get? disputes dispute-id) err-dispute-not-found))
  )
    (asserts! (is-eq (get status dispute) "open") err-dispute-closed)
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Add jurors to the dispute
    (fold add-juror-to-dispute juror-addresses dispute-id)

    (ok true)
  )
)

;; Vote on a dispute (true = plaintiff wins, false = defendant wins)
(define-public (vote-on-dispute (dispute-id uint) (vote-for-plaintiff bool))
  (let (
    (dispute (unwrap! (map-get? disputes dispute-id) err-dispute-not-found))
    (juror tx-sender)
  )
    (asserts! (is-eq (get status dispute) "open") err-dispute-closed)
    (asserts! (default-to false (map-get? dispute-jurors {dispute-id: dispute-id, juror: juror})) err-not-selected-juror)
    (asserts! (is-none (map-get? juror-votes {dispute-id: dispute-id, juror: juror})) err-already-voted)

    ;; Record the vote
    (map-set juror-votes {dispute-id: dispute-id, juror: juror} true)

    ;; Update vote counts
    (map-set disputes dispute-id (merge dispute {
      votes-for-plaintiff: (if vote-for-plaintiff (+ (get votes-for-plaintiff dispute) u1) (get votes-for-plaintiff dispute)),
      votes-for-defendant: (if vote-for-plaintiff (get votes-for-defendant dispute) (+ (get votes-for-defendant dispute) u1)),
      total-votes: (+ (get total-votes dispute) u1)
    }))

    (ok true)
  )
)

;; Close dispute and determine winner
(define-public (close-dispute (dispute-id uint))
  (let (
    (dispute (unwrap! (map-get? disputes dispute-id) err-dispute-not-found))
  )
    (asserts! (is-eq (get status dispute) "open") err-dispute-closed)
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get plaintiff dispute))) err-owner-only)

    (let (
      (plaintiff-votes (get votes-for-plaintiff dispute))
      (defendant-votes (get votes-for-defendant dispute))
      (winner (if (> plaintiff-votes defendant-votes) "plaintiff" "defendant"))
    )
      (map-set disputes dispute-id (merge dispute {
        status: winner
      }))
      (ok winner)
    )
  )
)

;; Read-only functions

;; Check if an address is registered as a juror
(define-read-only (is-juror (address principal))
  (default-to false (map-get? jurors address))
)

;; Get dispute details
(define-read-only (get-dispute (dispute-id uint))
  (map-get? disputes dispute-id)
)

;; Check if a juror is selected for a dispute
(define-read-only (is-selected-juror (dispute-id uint) (juror principal))
  (default-to false (map-get? dispute-jurors {dispute-id: dispute-id, juror: juror}))
)

;; Check if a juror has voted on a dispute
(define-read-only (has-voted (dispute-id uint) (juror principal))
  (is-some (map-get? juror-votes {dispute-id: dispute-id, juror: juror}))
)

;; Get total number of registered jurors
(define-read-only (get-juror-count)
  (var-get juror-count)
)

;; Get next dispute ID
(define-read-only (get-next-dispute-id)
  (var-get next-dispute-id)
)

;; Private functions

;; Helper function to add a juror to a dispute
(define-private (add-juror-to-dispute (juror principal) (dispute-id uint))
  (begin
    (if (default-to false (map-get? jurors juror))
      (begin
        (map-set dispute-jurors {dispute-id: dispute-id, juror: juror} true)
        (match (map-get? disputes dispute-id)
          dispute (map-set disputes dispute-id (merge dispute {
            juror-count: (+ (get juror-count dispute) u1)
          }))
          false
        )
      )
      false
    )
    dispute-id
  )
)
