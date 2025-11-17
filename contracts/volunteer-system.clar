;; Volunteer Verification System
;; A decentralized platform for NGOs to verify volunteer service and award badges and tokens

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-inactive (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-insufficient-balance (err u107))

;; Badge tier constants
(define-constant badge-bronze u1)
(define-constant badge-silver u2)
(define-constant badge-gold u3)
(define-constant badge-platinum u4)
(define-constant badge-diamond u5)

;; Badge hour requirements
(define-constant hours-bronze u10)
(define-constant hours-silver u50)
(define-constant hours-gold u100)
(define-constant hours-platinum u250)
(define-constant hours-diamond u500)

;; Activity status
(define-constant status-pending u1)
(define-constant status-verified u2)
(define-constant status-rejected u3)

;; Data Variables
(define-data-var next-activity-id uint u1)
(define-data-var contract-initialized bool false)
(define-data-var total-volunteers uint u0)
(define-data-var total-ngos uint u0)
(define-data-var total-hours-served uint u0)
(define-data-var default-reward-rate uint u10)

;; Data Maps
(define-map volunteers
    principal
    {
        name: (string-ascii 100),
        total-hours: uint,
        badge-level: uint,
        active: bool,
        registered-at: uint
    }
)

(define-map ngos
    principal
    {
        name: (string-ascii 100),
        reward-rate: uint,
        total-activities: uint,
        active: bool,
        registered-at: uint
    }
)

(define-map activities
    uint
    {
        volunteer: principal,
        ngo: principal,
        hours: uint,
        activity-type: (string-ascii 50),
        description: (string-ascii 500),
        status: uint,
        submitted-at: uint,
        verified-at: uint
    }
)

(define-map volunteer-badges
    {volunteer: principal, badge-id: uint}
    {
        badge-tier: uint,
        hours-at-award: uint,
        awarded-at: uint
    }
)

(define-map volunteer-activities
    {volunteer: principal, activity-id: uint}
    bool
)

(define-map token-balances
    principal
    uint
)

;; Private Functions

(define-private (calculate-badge-tier (hours uint))
    (if (>= hours hours-diamond)
        badge-diamond
        (if (>= hours hours-platinum)
            badge-platinum
            (if (>= hours hours-gold)
                badge-gold
                (if (>= hours hours-silver)
                    badge-silver
                    (if (>= hours hours-bronze)
                        badge-bronze
                        u0
                    )
                )
            )
        )
    )
)

(define-private (award-badge (volunteer principal) (new-tier uint) (hours uint))
    (let
        (
            (badge-count (default-to u0 (get-volunteer-badge-count volunteer)))
        )
        (map-set volunteer-badges
            {volunteer: volunteer, badge-id: (+ badge-count u1)}
            {
                badge-tier: new-tier,
                hours-at-award: hours,
                awarded-at: burn-block-height
            }
        )
        true
    )
)

(define-private (get-volunteer-badge-count (volunteer principal))
    (let
        (
            (current-badge-1 (map-get? volunteer-badges {volunteer: volunteer, badge-id: u1}))
            (current-badge-2 (map-get? volunteer-badges {volunteer: volunteer, badge-id: u2}))
            (current-badge-3 (map-get? volunteer-badges {volunteer: volunteer, badge-id: u3}))
            (current-badge-4 (map-get? volunteer-badges {volunteer: volunteer, badge-id: u4}))
            (current-badge-5 (map-get? volunteer-badges {volunteer: volunteer, badge-id: u5}))
        )
        (if (is-some current-badge-5)
            (some u5)
            (if (is-some current-badge-4)
                (some u4)
                (if (is-some current-badge-3)
                    (some u3)
                    (if (is-some current-badge-2)
                        (some u2)
                        (if (is-some current-badge-1)
                            (some u1)
                            (some u0)
                        )
                    )
                )
            )
        )
    )
)

(define-private (add-tokens (volunteer principal) (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? token-balances volunteer)))
        )
        (map-set token-balances volunteer (+ current-balance amount))
        true
    )
)

;; Public Functions

(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (var-get contract-initialized)) err-already-exists)
        (var-set contract-initialized true)
        (ok true)
    )
)

(define-public (register-volunteer (name (string-ascii 100)))
    (let
        (
            (existing-volunteer (map-get? volunteers tx-sender))
        )
        (asserts! (is-none existing-volunteer) err-already-exists)
        (asserts! (> (len name) u0) err-invalid-amount)
        (map-set volunteers tx-sender
            {
                name: name,
                total-hours: u0,
                badge-level: u0,
                active: true,
                registered-at: burn-block-height
            }
        )
        (var-set total-volunteers (+ (var-get total-volunteers) u1))
        (ok true)
    )
)

(define-public (register-ngo (name (string-ascii 100)))
    (let
        (
            (existing-ngo (map-get? ngos tx-sender))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none existing-ngo) err-already-exists)
        (asserts! (> (len name) u0) err-invalid-amount)
        (map-set ngos tx-sender
            {
                name: name,
                reward-rate: (var-get default-reward-rate),
                total-activities: u0,
                active: true,
                registered-at: burn-block-height
            }
        )
        (var-set total-ngos (+ (var-get total-ngos) u1))
        (ok true)
    )
)

(define-public (update-volunteer-status (volunteer principal) (active bool))
    (let
        (
            (volunteer-data (unwrap! (map-get? volunteers volunteer) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set volunteers volunteer
            (merge volunteer-data {active: active})
        )
        (ok true)
    )
)

(define-public (update-ngo-status (ngo principal) (active bool))
    (let
        (
            (ngo-data (unwrap! (map-get? ngos ngo) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set ngos ngo
            (merge ngo-data {active: active})
        )
        (ok true)
    )
)

(define-public (update-reward-rate (ngo principal) (new-rate uint))
    (let
        (
            (ngo-data (unwrap! (map-get? ngos ngo) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-rate u0) err-invalid-amount)
        (map-set ngos ngo
            (merge ngo-data {reward-rate: new-rate})
        )
        (ok true)
    )
)

(define-public (submit-activity 
    (volunteer principal) 
    (hours uint) 
    (activity-type (string-ascii 50)) 
    (description (string-ascii 500)))
    (let
        (
            (ngo-data (unwrap! (map-get? ngos tx-sender) err-unauthorized))
            (volunteer-data (unwrap! (map-get? volunteers volunteer) err-not-found))
            (activity-id (var-get next-activity-id))
        )
        (asserts! (get active ngo-data) err-inactive)
        (asserts! (get active volunteer-data) err-inactive)
        (asserts! (> hours u0) err-invalid-amount)
        (asserts! (> (len activity-type) u0) err-invalid-amount)
        
        (map-set activities activity-id
            {
                volunteer: volunteer,
                ngo: tx-sender,
                hours: hours,
                activity-type: activity-type,
                description: description,
                status: status-pending,
                submitted-at: burn-block-height,
                verified-at: u0
            }
        )
        
        (map-set volunteer-activities
            {volunteer: volunteer, activity-id: activity-id}
            true
        )
        
        (map-set ngos tx-sender
            (merge ngo-data {total-activities: (+ (get total-activities ngo-data) u1)})
        )
        
        (var-set next-activity-id (+ activity-id u1))
        (ok activity-id)
    )
)

(define-public (verify-activity (activity-id uint))
    (let
        (
            (activity-data (unwrap! (map-get? activities activity-id) err-not-found))
            (ngo-data (unwrap! (map-get? ngos tx-sender) err-unauthorized))
            (volunteer-data (unwrap! (map-get? volunteers (get volunteer activity-data)) err-not-found))
            (new-total-hours (+ (get total-hours volunteer-data) (get hours activity-data)))
            (old-badge-level (get badge-level volunteer-data))
            (new-badge-level (calculate-badge-tier new-total-hours))
            (tokens-to-award (* (get hours activity-data) (get reward-rate ngo-data)))
        )
        (asserts! (is-eq tx-sender (get ngo activity-data)) err-unauthorized)
        (asserts! (is-eq (get status activity-data) status-pending) err-invalid-status)
        (asserts! (get active ngo-data) err-inactive)
        
        (map-set activities activity-id
            (merge activity-data {
                status: status-verified,
                verified-at: burn-block-height
            })
        )
        
        (map-set volunteers (get volunteer activity-data)
            (merge volunteer-data {
                total-hours: new-total-hours,
                badge-level: new-badge-level
            })
        )
        
        (add-tokens (get volunteer activity-data) tokens-to-award)
        
        (var-set total-hours-served (+ (var-get total-hours-served) (get hours activity-data)))
        
        (if (> new-badge-level old-badge-level)
            (award-badge (get volunteer activity-data) new-badge-level new-total-hours)
            true
        )
        
        (ok true)
    )
)

(define-public (reject-activity (activity-id uint))
    (let
        (
            (activity-data (unwrap! (map-get? activities activity-id) err-not-found))
            (ngo-data (unwrap! (map-get? ngos tx-sender) err-unauthorized))
        )
        (asserts! (is-eq tx-sender (get ngo activity-data)) err-unauthorized)
        (asserts! (is-eq (get status activity-data) status-pending) err-invalid-status)
        (asserts! (get active ngo-data) err-inactive)
        
        (map-set activities activity-id
            (merge activity-data {
                status: status-rejected,
                verified-at: burn-block-height
            })
        )
        
        (ok true)
    )
)

(define-public (withdraw-tokens (amount uint))
    (let
        (
            (volunteer-data (unwrap! (map-get? volunteers tx-sender) err-not-found))
            (current-balance (default-to u0 (map-get? token-balances tx-sender)))
        )
        (asserts! (get active volunteer-data) err-inactive)
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        
        (map-set token-balances tx-sender (- current-balance amount))
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-volunteer (volunteer principal))
    (ok (map-get? volunteers volunteer))
)

(define-read-only (get-ngo (ngo principal))
    (ok (map-get? ngos ngo))
)

(define-read-only (get-activity (activity-id uint))
    (ok (map-get? activities activity-id))
)

(define-read-only (get-volunteer-badge (volunteer principal) (badge-id uint))
    (ok (map-get? volunteer-badges {volunteer: volunteer, badge-id: badge-id}))
)

(define-read-only (get-token-balance (volunteer principal))
    (ok (default-to u0 (map-get? token-balances volunteer)))
)

(define-read-only (get-contract-stats)
    (ok {
        total-volunteers: (var-get total-volunteers),
        total-ngos: (var-get total-ngos),
        total-hours-served: (var-get total-hours-served),
        next-activity-id: (var-get next-activity-id),
        default-reward-rate: (var-get default-reward-rate)
    })
)

(define-read-only (get-badge-requirements)
    (ok {
        bronze: hours-bronze,
        silver: hours-silver,
        gold: hours-gold,
        platinum: hours-platinum,
        diamond: hours-diamond
    })
)

(define-read-only (is-activity-verified (activity-id uint))
    (match (map-get? activities activity-id)
        activity-data (ok (is-eq (get status activity-data) status-verified))
        (ok false)
    )
)

(define-read-only (get-volunteer-activity-status (volunteer principal) (activity-id uint))
    (ok (default-to false (map-get? volunteer-activities {volunteer: volunteer, activity-id: activity-id})))
)

(define-read-only (calculate-potential-tokens (hours uint) (ngo principal))
    (match (map-get? ngos ngo)
        ngo-data (ok (* hours (get reward-rate ngo-data)))
        err-not-found
    )
)

;; title: volunteer-system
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

