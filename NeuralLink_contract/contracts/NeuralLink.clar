;; title: NeuralLink
;; version: 1.0.0
;; summary: Brain-computer interface and neurotechnology sector synthetic primitives
;; description: A decentralized protocol for managing synthetic assets representing
;;              the neurotech sector, including data recording, staking, and governance

;; traits
;;

;; token definitions
(define-fungible-token neuro-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-already-registered (err u104))
(define-constant err-not-registered (err u105))
(define-constant err-invalid-stake (err u106))
(define-constant err-no-rewards (err u107))

;; Initial supply: 1 billion tokens (with 6 decimals)
(define-constant initial-supply u1000000000000000)
(define-constant min-stake-amount u1000000) ;; 1 token minimum

;; data vars
(define-data-var total-staked uint u0)
(define-data-var protocol-fee-rate uint u25) ;; 0.25% fee (25 basis points)
(define-data-var reward-pool uint u0)
(define-data-var contract-paused bool false)

;; data maps
(define-map user-stakes
  principal
  {
    amount: uint,
    staked-at: uint,
    rewards-earned: uint
  }
)

(define-map neural-data-records
  {user: principal, timestamp: uint}
  {
    data-hash: (buff 32),
    device-id: (string-ascii 64),
    verified: bool
  }
)

(define-map authorized-devices
  (string-ascii 64)
  {
    owner: principal,
    registered-at: uint,
    active: bool
  }
)

(define-map governance-votes
  {proposal-id: uint, voter: principal}
  {vote: bool, weight: uint}
)

(define-map proposals
  uint
  {
    proposer: principal,
    description: (string-utf8 256),
    votes-for: uint,
    votes-against: uint,
    end-block: uint,
    executed: bool
  }
)

(define-data-var proposal-count uint u0)

;; private functions

(define-private (calculate-rewards (stake-amount uint) (blocks-staked uint))
  ;; Simple reward calculation: 5% APY approximation
  ;; Assuming ~4380 blocks per month (10 min block time)
  (/ (* (* stake-amount blocks-staked) u5) u525600)
)

;; public functions

;; Initialize the contract and mint initial supply
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (ft-mint? neuro-token initial-supply contract-owner))
    (ok true)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (not (var-get contract-paused)) err-not-authorized)
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? neuro-token amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Stake tokens
(define-public (stake (amount uint))
  (let
    (
      (sender tx-sender)
      (current-stake (default-to
        {amount: u0, staked-at: u0, rewards-earned: u0}
        (map-get? user-stakes sender)
      ))
      (current-block stacks-block-height)
    )
    (asserts! (not (var-get contract-paused)) err-not-authorized)
    (asserts! (>= amount min-stake-amount) err-invalid-stake)
    (asserts! (>= (ft-get-balance neuro-token sender) amount) err-insufficient-balance)

    ;; Transfer tokens to contract
    (try! (ft-transfer? neuro-token amount sender (as-contract tx-sender)))

    ;; Update stake record
    (map-set user-stakes sender {
      amount: (+ (get amount current-stake) amount),
      staked-at: current-block,
      rewards-earned: (get rewards-earned current-stake)
    })

    ;; Update total staked
    (var-set total-staked (+ (var-get total-staked) amount))

    (ok amount)
  )
)

;; Unstake tokens
(define-public (unstake (amount uint))
  (let
    (
      (sender tx-sender)
      (stake-data (unwrap! (map-get? user-stakes sender) err-not-registered))
      (staked-amount (get amount stake-data))
      (staked-at (get staked-at stake-data))
      (blocks-staked (- stacks-block-height staked-at))
      (rewards (calculate-rewards staked-amount blocks-staked))
    )
    (asserts! (not (var-get contract-paused)) err-not-authorized)
    (asserts! (>= staked-amount amount) err-insufficient-balance)

    ;; Transfer tokens back to user
    (try! (as-contract (ft-transfer? neuro-token amount tx-sender sender)))

    ;; Update stake record
    (if (is-eq amount staked-amount)
      (map-delete user-stakes sender)
      (map-set user-stakes sender {
        amount: (- staked-amount amount),
        staked-at: stacks-block-height,
        rewards-earned: (+ (get rewards-earned stake-data) rewards)
      })
    )

    ;; Update total staked
    (var-set total-staked (- (var-get total-staked) amount))

    (ok amount)
  )
)

;; Claim staking rewards
(define-public (claim-rewards)
  (let
    (
      (sender tx-sender)
      (stake-data (unwrap! (map-get? user-stakes sender) err-not-registered))
      (staked-amount (get amount stake-data))
      (staked-at (get staked-at stake-data))
      (blocks-staked (- stacks-block-height staked-at))
      (rewards (calculate-rewards staked-amount blocks-staked))
      (total-rewards (+ rewards (get rewards-earned stake-data)))
    )
    (asserts! (> total-rewards u0) err-no-rewards)
    (asserts! (<= total-rewards (var-get reward-pool)) err-no-rewards)

    ;; Transfer rewards
    (try! (as-contract (ft-transfer? neuro-token total-rewards tx-sender sender)))

    ;; Update stake record
    (map-set user-stakes sender {
      amount: staked-amount,
      staked-at: stacks-block-height,
      rewards-earned: u0
    })

    ;; Update reward pool
    (var-set reward-pool (- (var-get reward-pool) total-rewards))

    (ok total-rewards)
  )
)

;; Register a neural interface device
(define-public (register-device (device-id (string-ascii 64)))
  (let ((sender tx-sender))
    (asserts! (is-none (map-get? authorized-devices device-id)) err-already-registered)
    (map-set authorized-devices device-id {
      owner: sender,
      registered-at: stacks-block-height,
      active: true
    })
    (ok true)
  )
)

;; Record neural data
(define-public (record-data (device-id (string-ascii 64)) (data-hash (buff 32)))
  (let
    (
      (sender tx-sender)
      (device-info (unwrap! (map-get? authorized-devices device-id) err-not-registered))
      (timestamp stacks-block-height)
    )
    (asserts! (is-eq (get owner device-info) sender) err-not-authorized)
    (asserts! (get active device-info) err-not-authorized)

    (map-set neural-data-records
      {user: sender, timestamp: timestamp}
      {
        data-hash: data-hash,
        device-id: device-id,
        verified: false
      }
    )
    (ok true)
  )
)

;; Verify recorded data (owner only)
(define-public (verify-data (user principal) (timestamp uint))
  (let
    ((record (unwrap! (map-get? neural-data-records {user: user, timestamp: timestamp}) err-not-registered))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set neural-data-records
      {user: user, timestamp: timestamp}
      (merge record {verified: true})
    )
    (ok true)
  )
)

;; Create a governance proposal
(define-public (create-proposal (description (string-utf8 256)))
  (let
    (
      (sender tx-sender)
      (stake-data (unwrap! (map-get? user-stakes sender) err-not-authorized))
      (proposal-id (+ (var-get proposal-count) u1))
    )
    ;; Must have staked tokens to create proposal
    (asserts! (> (get amount stake-data) u0) err-not-authorized)

    (map-set proposals proposal-id {
      proposer: sender,
      description: description,
      votes-for: u0,
      votes-against: u0,
      end-block: (+ stacks-block-height u1440), ;; ~10 days voting period
      executed: false
    })

    (var-set proposal-count proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let
    (
      (sender tx-sender)
      (stake-data (unwrap! (map-get? user-stakes sender) err-not-authorized))
      (vote-weight (get amount stake-data))
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-registered))
    )
    (asserts! (> vote-weight u0) err-not-authorized)
    (asserts! (< stacks-block-height (get end-block proposal)) err-not-authorized)
    (asserts! (is-none (map-get? governance-votes {proposal-id: proposal-id, voter: sender})) err-already-registered)

    ;; Record vote
    (map-set governance-votes
      {proposal-id: proposal-id, voter: sender}
      {vote: vote-for, weight: vote-weight}
    )

    ;; Update proposal vote counts
    (map-set proposals proposal-id
      (merge proposal {
        votes-for: (if vote-for (+ (get votes-for proposal) vote-weight) (get votes-for proposal)),
        votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) vote-weight))
      })
    )

    (ok true)
  )
)

;; Admin: Fund reward pool
(define-public (fund-rewards (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (ft-transfer? neuro-token amount tx-sender (as-contract tx-sender)))
    (var-set reward-pool (+ (var-get reward-pool) amount))
    (ok true)
  )
)

;; Admin: Toggle contract pause
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; read only functions

;; Get token balance
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance neuro-token account))
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply neuro-token))
)

;; Get stake information
(define-read-only (get-stake (user principal))
  (ok (map-get? user-stakes user))
)

;; Get total staked amount
(define-read-only (get-total-staked)
  (ok (var-get total-staked))
)

;; Get device information
(define-read-only (get-device-info (device-id (string-ascii 64)))
  (ok (map-get? authorized-devices device-id))
)

;; Get data record
(define-read-only (get-data-record (user principal) (timestamp uint))
  (ok (map-get? neural-data-records {user: user, timestamp: timestamp}))
)

;; Get proposal information
(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? governance-votes {proposal-id: proposal-id, voter: voter}))
)

;; Get reward pool balance
(define-read-only (get-reward-pool)
  (ok (var-get reward-pool))
)

;; Get contract status
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; Get token name
(define-read-only (get-name)
  (ok "NeuralLink Token")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "NLINK")
)

;; Get decimals
(define-read-only (get-decimals)
  (ok u6)
)
