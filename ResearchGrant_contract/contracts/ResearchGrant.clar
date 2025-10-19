;; title: ResearchGrant
;; version: 1.0.0
;; summary: Multi-signature wallet for academic research grants
;; description: A smart contract that manages research grants requiring approval from both institution and researcher

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-grant-not-found (err u101))
(define-constant err-not-authorized (err u102))
(define-constant err-already-approved (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-not-fully-approved (err u105))
(define-constant err-grant-already-exists (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-already-withdrawn (err u108))

;; data vars
(define-data-var grant-nonce uint u0)

;; data maps
;; Stores grant information
(define-map grants
    uint
    {
        researcher: principal,
        institution: principal,
        amount: uint,
        description: (string-ascii 256),
        researcher-approved: bool,
        institution-approved: bool,
        withdrawn: bool,
        created-at: uint
    }
)

;; Tracks grants by researcher
(define-map researcher-grants principal (list 100 uint))

;; Tracks grants by institution
(define-map institution-grants principal (list 100 uint))

;; public functions

;; Create a new research grant
(define-public (create-grant (researcher principal) (institution principal) (amount uint) (description (string-ascii 256)))
    (let
        (
            (grant-id (var-get grant-nonce))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Create the grant
        (map-set grants grant-id
            {
                researcher: researcher,
                institution: institution,
                amount: amount,
                description: description,
                researcher-approved: false,
                institution-approved: false,
                withdrawn: false,
                created-at: stacks-block-height
            }
        )

        ;; Update researcher grants list
        (map-set researcher-grants researcher
            (unwrap-panic (as-max-len? (append (default-to (list) (map-get? researcher-grants researcher)) grant-id) u100))
        )

        ;; Update institution grants list
        (map-set institution-grants institution
            (unwrap-panic (as-max-len? (append (default-to (list) (map-get? institution-grants institution)) grant-id) u100))
        )

        ;; Increment nonce
        (var-set grant-nonce (+ grant-id u1))

        (ok grant-id)
    )
)

;; Researcher approves the grant
(define-public (approve-as-researcher (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
        )
        (asserts! (is-eq tx-sender (get researcher grant)) err-not-authorized)
        (asserts! (not (get researcher-approved grant)) err-already-approved)

        (map-set grants grant-id
            (merge grant { researcher-approved: true })
        )

        (ok true)
    )
)

;; Institution approves the grant
(define-public (approve-as-institution (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
        )
        (asserts! (is-eq tx-sender (get institution grant)) err-not-authorized)
        (asserts! (not (get institution-approved grant)) err-already-approved)

        (map-set grants grant-id
            (merge grant { institution-approved: true })
        )

        (ok true)
    )
)

;; Fund a grant (contract owner deposits STX)
(define-public (fund-grant (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Transfer STX from sender to contract
        (try! (stx-transfer? (get amount grant) tx-sender (as-contract tx-sender)))

        (ok true)
    )
)

;; Withdraw grant funds (only when both parties have approved)
(define-public (withdraw-grant (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
        )
        ;; Only researcher can withdraw
        (asserts! (is-eq tx-sender (get researcher grant)) err-not-authorized)

        ;; Check both parties have approved
        (asserts! (get researcher-approved grant) err-not-fully-approved)
        (asserts! (get institution-approved grant) err-not-fully-approved)

        ;; Check not already withdrawn
        (asserts! (not (get withdrawn grant)) err-already-withdrawn)

        ;; Transfer STX from contract to researcher
        (try! (as-contract (stx-transfer? (get amount grant) tx-sender (get researcher grant))))

        ;; Mark as withdrawn
        (map-set grants grant-id
            (merge grant { withdrawn: true })
        )

        (ok true)
    )
)

;; read only functions

;; Get grant details
(define-read-only (get-grant (grant-id uint))
    (ok (map-get? grants grant-id))
)

;; Check if grant is fully approved
(define-read-only (is-fully-approved (grant-id uint))
    (match (map-get? grants grant-id)
        grant (ok (and (get researcher-approved grant) (get institution-approved grant)))
        (ok false)
    )
)

;; Get grants by researcher
(define-read-only (get-researcher-grants (researcher principal))
    (ok (default-to (list) (map-get? researcher-grants researcher)))
)

;; Get grants by institution
(define-read-only (get-institution-grants (institution principal))
    (ok (default-to (list) (map-get? institution-grants institution)))
)

;; Get current grant nonce
(define-read-only (get-grant-nonce)
    (ok (var-get grant-nonce))
)

;; Get contract balance
(define-read-only (get-contract-balance)
    (ok (stx-get-balance (as-contract tx-sender)))
)

;; Check approval status
(define-read-only (get-approval-status (grant-id uint))
    (match (map-get? grants grant-id)
        grant (ok {
            researcher-approved: (get researcher-approved grant),
            institution-approved: (get institution-approved grant),
            fully-approved: (and (get researcher-approved grant) (get institution-approved grant)),
            withdrawn: (get withdrawn grant)
        })
        err-grant-not-found
    )
)
