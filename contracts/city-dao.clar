;; City DAO - A fully governed digital municipality smart contract
;; This contract manages governance, voting, treasury, and municipal functions

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INSUFFICIENT_FUNDS (err u103))
(define-constant ERR_VOTING_CLOSED (err u104))
(define-constant ERR_ALREADY_VOTED (err u105))
(define-constant ERR_INVALID_AMOUNT (err u106))
(define-constant ERR_PROPOSAL_EXPIRED (err u107))
(define-constant ERR_NOT_CITIZEN (err u108))
(define-constant ERR_INVALID_DURATION (err u109))

;; Data Variables
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var city-name (string-ascii 50) "Digital City")
(define-data-var treasury-balance uint u0)
(define-data-var proposal-id-counter uint u0)
(define-data-var citizen-count uint u0)
(define-data-var voting-period uint u1440) ;; Default 1440 blocks (~10 days)
(define-data-var minimum-proposal-deposit uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map citizens principal {
    is-active: bool,
    registration-height: uint,
    voting-power: uint,
    reputation: uint
})

(define-map proposals uint {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposal-type: (string-ascii 20),
    amount: uint,
    recipient: (optional principal),
    start-height: uint,
    end-height: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool,
    deposit: uint
})

(define-map votes {proposal-id: uint, voter: principal} {
    vote: bool, ;; true for yes, false for no
    voting-power: uint
})

(define-map municipal-services (string-ascii 50) {
    name: (string-ascii 50),
    description: (string-ascii 200),
    budget: uint,
    active: bool,
    manager: principal
})

(define-map city-ordinances uint {
    title: (string-ascii 100),
    content: (string-ascii 500),
    enacted-height: uint,
    active: bool
})

;; Public Functions

;; Citizen Registration
(define-public (register-citizen)
    (let (
        (caller tx-sender)
        (current-height stacks-block-height)
    )
        (if (is-none (map-get? citizens caller))
            (begin
                (map-set citizens caller {
                    is-active: true,
                    registration-height: current-height,
                    voting-power: u1,
                    reputation: u0
                })
                (var-set citizen-count (+ (var-get citizen-count) u1))
                (ok "Citizen registered successfully")
            )
            ERR_ALREADY_EXISTS
        )
    )
)

;; Proposal Creation
(define-public (create-proposal 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (proposal-type (string-ascii 20))
    (amount uint)
    (recipient (optional principal))
    (duration uint))
    (let (
        (caller tx-sender)
        (current-height stacks-block-height)
        (new-proposal-id (+ (var-get proposal-id-counter) u1))
        (deposit (var-get minimum-proposal-deposit))
    )
        (asserts! (is-citizen caller) ERR_NOT_CITIZEN)
        (asserts! (> duration u0) ERR_INVALID_DURATION)
        (asserts! (>= (stx-get-balance caller) deposit) ERR_INSUFFICIENT_FUNDS)
        
        (try! (stx-transfer? deposit caller (as-contract tx-sender)))
        
        (map-set proposals new-proposal-id {
            proposer: caller,
            title: title,
            description: description,
            proposal-type: proposal-type,
            amount: amount,
            recipient: recipient,
            start-height: current-height,
            end-height: (+ current-height duration),
            votes-for: u0,
            votes-against: u0,
            executed: false,
            deposit: deposit
        })
        
        (var-set proposal-id-counter new-proposal-id)
        (ok new-proposal-id)
    )
)

;; Voting Function
(define-public (vote-on-proposal (proposal-id uint) (vote bool))
    (let (
        (caller tx-sender)
        (proposal (unwrap! (map-get? proposals proposal-id) ERR_NOT_FOUND))
        (citizen (unwrap! (map-get? citizens caller) ERR_NOT_CITIZEN))
        (current-height stacks-block-height)
        (voting-power (get voting-power citizen))
    )
        (asserts! (< current-height (get end-height proposal)) ERR_VOTING_CLOSED)
        (asserts! (get is-active citizen) ERR_NOT_CITIZEN)
        (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: caller})) ERR_ALREADY_VOTED)
        
        (map-set votes {proposal-id: proposal-id, voter: caller} {
            vote: vote,
            voting-power: voting-power
        })
        
        (if vote
            (map-set proposals proposal-id 
                (merge proposal {votes-for: (+ (get votes-for proposal) voting-power)}))
            (map-set proposals proposal-id 
                (merge proposal {votes-against: (+ (get votes-against proposal) voting-power)}))
        )
        
        ;; Increase voter reputation
        (map-set citizens caller 
            (merge citizen {reputation: (+ (get reputation citizen) u1)}))
        
        (ok "Vote cast successfully")
    )
)

;; Execute Proposal
(define-public (execute-proposal (proposal-id uint))
    (let (
        (proposal (unwrap! (map-get? proposals proposal-id) ERR_NOT_FOUND))
        (current-height stacks-block-height)
    )
        (asserts! (>= current-height (get end-height proposal)) ERR_VOTING_CLOSED)
        (asserts! (not (get executed proposal)) ERR_ALREADY_EXISTS)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR_UNAUTHORIZED)
        
        (map-set proposals proposal-id (merge proposal {executed: true}))
        
        ;; Execute based on proposal type
        (if (is-eq (get proposal-type proposal) "treasury")
            (begin
                (if (is-some (get recipient proposal))
                    (try! (as-contract (stx-transfer? (get amount proposal) tx-sender 
                        (unwrap-panic (get recipient proposal)))))
                    (var-set treasury-balance (+ (var-get treasury-balance) (get amount proposal)))
                )
                (ok "Treasury proposal executed")
            )
            (ok "Proposal executed")
        )
    )
)

;; Treasury Functions
(define-public (contribute-to-treasury (amount uint))
    (let (
        (caller tx-sender)
    )
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (try! (stx-transfer? amount caller (as-contract tx-sender)))
        (var-set treasury-balance (+ (var-get treasury-balance) amount))
        (ok "Contribution successful")
    )
)

;; Municipal Services Management
(define-public (create-municipal-service 
    (service-id (string-ascii 50))
    (name (string-ascii 50))
    (description (string-ascii 200))
    (budget uint)
    (manager principal))
    (let (
        (caller tx-sender)
    )
        (asserts! (is-citizen caller) ERR_NOT_CITIZEN)
        (asserts! (is-none (map-get? municipal-services service-id)) ERR_ALREADY_EXISTS)
        
        (map-set municipal-services service-id {
            name: name,
            description: description,
            budget: budget,
            active: true,
            manager: manager
        })
        
        (ok "Municipal service created")
    )
)

;; City Ordinances
(define-public (enact-ordinance 
    (ordinance-id uint)
    (title (string-ascii 100))
    (content (string-ascii 500)))
    (let (
        (caller tx-sender)
        (current-height stacks-block-height)
    )
        (asserts! (is-eq caller (var-get contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (is-none (map-get? city-ordinances ordinance-id)) ERR_ALREADY_EXISTS)
        
        (map-set city-ordinances ordinance-id {
            title: title,
            content: content,
            enacted-height: current-height,
            active: true
        })
        
        (ok "Ordinance enacted")
    )
)

;; Admin Functions
(define-public (update-voting-period (new-period uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (> new-period u0) ERR_INVALID_DURATION)
        (var-set voting-period new-period)
        (ok "Voting period updated")
    )
)

(define-public (update-city-name (new-name (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (var-set city-name new-name)
        (ok "City name updated")
    )
)

;; Read-only Functions
(define-read-only (get-citizen-info (citizen principal))
    (map-get? citizens citizen)
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes {proposal-id: proposal-id, voter: voter})
)

(define-read-only (get-municipal-service (service-id (string-ascii 50)))
    (map-get? municipal-services service-id)
)

(define-read-only (get-ordinance (ordinance-id uint))
    (map-get? city-ordinances ordinance-id)
)

(define-read-only (get-treasury-balance)
    (var-get treasury-balance)
)

(define-read-only (get-city-stats)
    {
        city-name: (var-get city-name),
        citizen-count: (var-get citizen-count),
        treasury-balance: (var-get treasury-balance),
        total-proposals: (var-get proposal-id-counter),
        voting-period: (var-get voting-period)
    }
)

(define-read-only (get-contract-owner)
    (var-get contract-owner)
)

;; Private Functions
(define-private (is-citizen (address principal))
    (match (map-get? citizens address)
        citizen (get is-active citizen)
        false
    )
)

(define-private (get-citizen-voting-power (address principal))
    (match (map-get? citizens address)
        citizen (get voting-power citizen)
        u0
    )
)

;; Initialize contract
(begin
    (print "City DAO contract deployed successfully")
    (print {city-name: (var-get city-name), owner: (var-get contract-owner)})
)

