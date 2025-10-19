;; FlightCrew Credentials Registry
;; A decentralized registry for storing and verifying pilot and flight attendant credentials

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))

;; Data Variables
(define-data-var credential-counter uint u0)

;; Data Maps
(define-map credentials
    { credential-id: uint }
    {
        crew-member: principal,
        credential-type: (string-ascii 50),
        license-number: (string-ascii 50),
        issue-date: uint,
        expiry-date: uint,
        issuing-authority: (string-ascii 100),
        status: (string-ascii 20)
    }
)

(define-map crew-member-credentials
    { crew-member: principal }
    { credential-ids: (list 50 uint) }
)

(define-map authorized-verifiers
    { verifier: principal }
    { authorized: bool }
)

;; Public Functions

;; Register a new credential
(define-public (register-credential 
    (credential-type (string-ascii 50))
    (license-number (string-ascii 50))
    (issue-date uint)
    (expiry-date uint)
    (issuing-authority (string-ascii 100)))
    (let
        (
            (new-id (+ (var-get credential-counter) u1))
        )
        (asserts! (> expiry-date issue-date) (err u104))
        (map-set credentials
            { credential-id: new-id }
            {
                crew-member: tx-sender,
                credential-type: credential-type,
                license-number: license-number,
                issue-date: issue-date,
                expiry-date: expiry-date,
                issuing-authority: issuing-authority,
                status: "active"
            }
        )
        (match (map-get? crew-member-credentials { crew-member: tx-sender })
            existing-record (map-set crew-member-credentials
                { crew-member: tx-sender }
                { credential-ids: (unwrap-panic (as-max-len? (append (get credential-ids existing-record) new-id) u50)) }
            )
            (map-set crew-member-credentials
                { crew-member: tx-sender }
                { credential-ids: (list new-id) }
            )
        )
        (var-set credential-counter new-id)
        (ok new-id)
    )
)

;; Update credential status
(define-public (update-credential-status (credential-id uint) (new-status (string-ascii 20)))
    (let
        (
            (credential (unwrap! (map-get? credentials { credential-id: credential-id }) err-not-found))
        )
        (asserts! (is-eq (get crew-member credential) tx-sender) err-unauthorized)
        (map-set credentials
            { credential-id: credential-id }
            (merge credential { status: new-status })
        )
        (ok true)
    )
)

;; Authorize a verifier
(define-public (authorize-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers { verifier: verifier } { authorized: true }))
    )
)

;; Read-only Functions

;; Get credential details
(define-read-only (get-credential (credential-id uint))
    (map-get? credentials { credential-id: credential-id })
)

;; Get all credentials for a crew member
(define-read-only (get-crew-member-credentials (crew-member principal))
    (map-get? crew-member-credentials { crew-member: crew-member })
)

;; Verify if a credential is valid and active
(define-read-only (verify-credential (credential-id uint) (current-block-height uint))
    (match (map-get? credentials { credential-id: credential-id })
        credential (ok {
            is-valid: (and 
                (is-eq (get status credential) "active")
                (> (get expiry-date credential) current-block-height)
            ),
            credential-type: (get credential-type credential),
            expiry-date: (get expiry-date credential)
        })
        err-not-found
    )
)

;; Check if verifier is authorized
(define-read-only (is-authorized-verifier (verifier principal))
    (default-to false (get authorized (map-get? authorized-verifiers { verifier: verifier })))
)

;; Get total credentials count
(define-read-only (get-credential-count)
    (ok (var-get credential-counter))
)