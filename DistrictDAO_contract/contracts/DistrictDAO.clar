;; title: DistrictDAO
;; version: 1.0.0
;; summary: Regional administration contract for spatial planning and development
;; description: Regional administration contract for spatial planning determinations and metropolitan development
;;              authorizations featuring public consultation phases and transparent land-use modification voting.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-consultation-not-active (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-voting-not-active (err u107))
(define-constant err-invalid-vote (err u108))
(define-constant err-insufficient-quorum (err u109))

;; Proposal status constants
(define-constant status-draft u0)
(define-constant status-consultation u1)
(define-constant status-voting u2)
(define-constant status-approved u3)
(define-constant status-rejected u4)
(define-constant status-implemented u5)

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var consultation-period uint u1440) ;; blocks (~10 days)
(define-data-var voting-period uint u720) ;; blocks (~5 days)
(define-data-var quorum-percentage uint u50) ;; 50% quorum required

;; data maps

;; Land use proposals
(define-map proposals
    { proposal-id: uint }
    {
        title: (string-ascii 100),
        description: (string-utf8 500),
        location: (string-ascii 100),
        proposer: principal,
        status: uint,
        consultation-start: uint,
        consultation-end: uint,
        voting-start: uint,
        voting-end: uint,
        votes-for: uint,
        votes-against: uint,
        total-voters: uint,
        created-at: uint
    }
)

;; Administrator roles
(define-map administrators
    { address: principal }
    {
        is-admin: bool,
        can-approve: bool,
        added-at: uint
    }
)

;; Public consultation comments
(define-map consultations
    { proposal-id: uint, commenter: principal }
    {
        comment: (string-utf8 500),
        submitted-at: uint
    }
)

;; Voting records
(define-map votes
    { proposal-id: uint, voter: principal }
    {
        vote: bool, ;; true = for, false = against
        weight: uint,
        voted-at: uint
    }
)

;; Registered voters (eligible participants)
(define-map registered-voters
    { address: principal }
    {
        is-registered: bool,
        voting-weight: uint,
        registered-at: uint
    }
)

;; Land use zones
(define-map land-zones
    { zone-id: (string-ascii 50) }
    {
        zone-name: (string-ascii 100),
        current-use: (string-ascii 100),
        restrictions: (string-utf8 300),
        last-modified: uint
    }
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

;; Check if address is administrator
(define-read-only (is-administrator (address principal))
    (default-to false (get is-admin (map-get? administrators { address: address })))
)

;; Check if address is registered voter
(define-read-only (is-registered-voter (address principal))
    (default-to false (get is-registered (map-get? registered-voters { address: address })))
)

;; Get consultation comment
(define-read-only (get-consultation (proposal-id uint) (commenter principal))
    (map-get? consultations { proposal-id: proposal-id, commenter: commenter })
)

;; Get vote record
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get land zone information
(define-read-only (get-land-zone (zone-id (string-ascii 50)))
    (map-get? land-zones { zone-id: zone-id })
)

;; Get current proposal count
(define-read-only (get-proposal-count)
    (ok (var-get proposal-nonce))
)

;; Get voting parameters
(define-read-only (get-voting-parameters)
    (ok {
        consultation-period: (var-get consultation-period),
        voting-period: (var-get voting-period),
        quorum-percentage: (var-get quorum-percentage)
    })
)

;; Calculate if quorum is met
(define-read-only (check-quorum (proposal-id uint) (total-eligible uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal
        (let
            (
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                (required-votes (/ (* total-eligible (var-get quorum-percentage)) u100))
            )
            (ok (>= total-votes required-votes))
        )
        (err err-not-found)
    )
)

;; public functions

;; Initialize contract owner as first administrator
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set administrators
            { address: contract-owner }
            {
                is-admin: true,
                can-approve: true,
                added-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Add administrator
(define-public (add-administrator (new-admin principal) (can-approve bool))
    (begin
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (asserts! (is-none (map-get? administrators { address: new-admin })) err-already-exists)
        (map-set administrators
            { address: new-admin }
            {
                is-admin: true,
                can-approve: can-approve,
                added-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Register voter
(define-public (register-voter (voter principal) (weight uint))
    (begin
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (map-set registered-voters
            { address: voter }
            {
                is-registered: true,
                voting-weight: weight,
                registered-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Create new land use proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (location (string-ascii 100)))
    (let
        (
            (proposal-id (+ (var-get proposal-nonce) u1))
        )
        (asserts! (is-registered-voter tx-sender) err-unauthorized)
        (map-set proposals
            { proposal-id: proposal-id }
            {
                title: title,
                description: description,
                location: location,
                proposer: tx-sender,
                status: status-draft,
                consultation-start: u0,
                consultation-end: u0,
                voting-start: u0,
                voting-end: u0,
                votes-for: u0,
                votes-against: u0,
                total-voters: u0,
                created-at: stacks-block-height
            }
        )
        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Start public consultation phase
(define-public (start-consultation (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (consultation-end (+ stacks-block-height (var-get consultation-period)))
        )
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-draft) err-invalid-status)
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                status: status-consultation,
                consultation-start: stacks-block-height,
                consultation-end: consultation-end
            })
        )
        (ok true)
    )
)

;; Submit consultation comment
(define-public (submit-consultation
    (proposal-id uint)
    (comment (string-utf8 500)))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        (asserts! (is-registered-voter tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-consultation) err-consultation-not-active)
        (asserts! (<= stacks-block-height (get consultation-end proposal)) err-consultation-not-active)
        (map-set consultations
            { proposal-id: proposal-id, commenter: tx-sender }
            {
                comment: comment,
                submitted-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Start voting phase
(define-public (start-voting (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (voting-end (+ stacks-block-height (var-get voting-period)))
        )
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-consultation) err-invalid-status)
        (asserts! (> stacks-block-height (get consultation-end proposal)) err-consultation-not-active)
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                status: status-voting,
                voting-start: stacks-block-height,
                voting-end: voting-end
            })
        )
        (ok true)
    )
)

;; Cast vote on proposal
(define-public (cast-vote (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (voter-info (unwrap! (map-get? registered-voters { address: tx-sender }) err-unauthorized))
            (weight (get voting-weight voter-info))
        )
        (asserts! (is-eq (get status proposal) status-voting) err-voting-not-active)
        (asserts! (<= stacks-block-height (get voting-end proposal)) err-voting-not-active)
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) err-already-voted)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            {
                vote: vote-for,
                weight: weight,
                voted-at: stacks-block-height
            }
        )

        ;; Update proposal vote counts
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                votes-for: (if vote-for (+ (get votes-for proposal) weight) (get votes-for proposal)),
                votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) weight)),
                total-voters: (+ (get total-voters proposal) u1)
            })
        )
        (ok true)
    )
)

;; Finalize proposal after voting
(define-public (finalize-proposal (proposal-id uint) (total-eligible-voters uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (quorum-met (unwrap! (check-quorum proposal-id total-eligible-voters) err-not-found))
            (approved (> (get votes-for proposal) (get votes-against proposal)))
        )
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-voting) err-invalid-status)
        (asserts! (> stacks-block-height (get voting-end proposal)) err-voting-not-active)
        (asserts! quorum-met err-insufficient-quorum)

        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                status: (if approved status-approved status-rejected)
            })
        )
        (ok approved)
    )
)

;; Mark proposal as implemented
(define-public (mark-implemented (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-approved) err-invalid-status)
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                status: status-implemented
            })
        )
        (ok true)
    )
)

;; Register or update land zone
(define-public (register-land-zone
    (zone-id (string-ascii 50))
    (zone-name (string-ascii 100))
    (current-use (string-ascii 100))
    (restrictions (string-utf8 300)))
    (begin
        (asserts! (is-administrator tx-sender) err-unauthorized)
        (map-set land-zones
            { zone-id: zone-id }
            {
                zone-name: zone-name,
                current-use: current-use,
                restrictions: restrictions,
                last-modified: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Update voting parameters
(define-public (set-consultation-period (blocks uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set consultation-period blocks)
        (ok true)
    )
)

(define-public (set-voting-period (blocks uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set voting-period blocks)
        (ok true)
    )
)

(define-public (set-quorum-percentage (percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= percentage u100) err-invalid-vote)
        (var-set quorum-percentage percentage)
        (ok true)
    )
)
