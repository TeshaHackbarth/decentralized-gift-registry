;; title: registry-creator
;; version: 1.0.0
;; summary: Creates and manages gift registries for any occasion
;; description: A smart contract for creating universal gift registries with multi-store integration,
;; gift claiming, group gifting support, and thank-you tracking capabilities.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-claimed (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-registry-closed (err u105))
(define-constant err-item-not-available (err u106))

;; Data Variables
(define-data-var registry-nonce uint u0)
(define-data-var item-nonce uint u0)
(define-data-var claim-nonce uint u0)

;; Data Maps
(define-map registries
  { registry-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    occasion-type: (string-ascii 50),
    is-public: bool,
    is-active: bool,
    created-at: uint,
    event-date: (optional uint)
  }
)

(define-map registry-items
  { registry-id: uint, item-id: uint }
  {
    item-name: (string-utf8 200),
    description: (string-utf8 500),
    price: uint,
    store-url: (string-ascii 256),
    quantity-requested: uint,
    quantity-claimed: uint,
    quantity-purchased: uint,
    allows-group-gifting: bool,
    is-available: bool
  }
)

(define-map gift-claims
  { claim-id: uint }
  {
    registry-id: uint,
    item-id: uint,
    claimer: principal,
    quantity: uint,
    is-purchased: bool,
    claimed-at: uint,
    purchased-at: (optional uint)
  }
)

(define-map item-claims
  { registry-id: uint, item-id: uint, claimer: principal }
  { claim-id: uint, quantity: uint }
)

(define-map thank-you-notes
  { registry-id: uint, recipient: principal }
  {
    sent: bool,
    sent-at: (optional uint),
    note: (optional (string-utf8 500))
  }
)

(define-map cash-funds
  { registry-id: uint, fund-id: uint }
  {
    fund-name: (string-utf8 200),
    description: (string-utf8 500),
    target-amount: uint,
    current-amount: uint,
    is-active: bool
  }
)

(define-map fund-contributions
  { registry-id: uint, fund-id: uint, contributor: principal }
  { amount: uint, contributed-at: uint }
)

;; Public Functions

;; Create a new gift registry
(define-public (create-registry (title (string-ascii 100)) 
                                (description (string-utf8 500))
                                (occasion (string-ascii 50))
                                (is-public bool)
                                (event-date (optional uint)))
  (let
    (
      (new-registry-id (+ (var-get registry-nonce) u1))
    )
    (map-set registries
      { registry-id: new-registry-id }
      {
        owner: tx-sender,
        title: title,
        description: description,
        occasion-type: occasion,
        is-public: is-public,
        is-active: true,
        created-at: stacks-block-height,
        event-date: event-date
      }
    )
    (var-set registry-nonce new-registry-id)
    (ok new-registry-id)
  )
)

;; Add an item to a registry
(define-public (add-item (registry-id uint)
                        (item-name (string-utf8 200))
                        (description (string-utf8 500))
                        (price uint)
                        (store-url (string-ascii 256))
                        (quantity uint)
                        (allows-group bool))
  (let
    (
      (registry (unwrap! (map-get? registries { registry-id: registry-id }) err-not-found))
      (new-item-id (+ (var-get item-nonce) u1))
    )
    (asserts! (is-eq (get owner registry) tx-sender) err-unauthorized)
    (asserts! (get is-active registry) err-registry-closed)
    (map-set registry-items
      { registry-id: registry-id, item-id: new-item-id }
      {
        item-name: item-name,
        description: description,
        price: price,
        store-url: store-url,
        quantity-requested: quantity,
        quantity-claimed: u0,
        quantity-purchased: u0,
        allows-group-gifting: allows-group,
        is-available: true
      }
    )
    (var-set item-nonce new-item-id)
    (ok new-item-id)
  )
)

;; Claim a gift from a registry
(define-public (claim-gift (registry-id uint) (item-id uint) (quantity uint))
  (let
    (
      (registry (unwrap! (map-get? registries { registry-id: registry-id }) err-not-found))
      (item (unwrap! (map-get? registry-items { registry-id: registry-id, item-id: item-id }) err-not-found))
      (new-claim-id (+ (var-get claim-nonce) u1))
      (new-claimed (+ (get quantity-claimed item) quantity))
    )
    (asserts! (get is-active registry) err-registry-closed)
    (asserts! (get is-available item) err-item-not-available)
    (asserts! (<= new-claimed (get quantity-requested item)) err-already-claimed)
    
    ;; Update item claimed quantity
    (map-set registry-items
      { registry-id: registry-id, item-id: item-id }
      (merge item { quantity-claimed: new-claimed })
    )
    
    ;; Record the claim
    (map-set gift-claims
      { claim-id: new-claim-id }
      {
        registry-id: registry-id,
        item-id: item-id,
        claimer: tx-sender,
        quantity: quantity,
        is-purchased: false,
        claimed-at: stacks-block-height,
        purchased-at: none
      }
    )
    
    ;; Track claimer's claim
    (map-set item-claims
      { registry-id: registry-id, item-id: item-id, claimer: tx-sender }
      { claim-id: new-claim-id, quantity: quantity }
    )
    
    (var-set claim-nonce new-claim-id)
    (ok new-claim-id)
  )
)

;; Mark a claimed gift as purchased
(define-public (mark-purchased (claim-id uint))
  (let
    (
      (claim (unwrap! (map-get? gift-claims { claim-id: claim-id }) err-not-found))
      (item (unwrap! (map-get? registry-items 
              { registry-id: (get registry-id claim), item-id: (get item-id claim) }) err-not-found))
    )
    (asserts! (is-eq (get claimer claim) tx-sender) err-unauthorized)
    (asserts! (not (get is-purchased claim)) err-invalid-status)
    
    ;; Update claim status
    (map-set gift-claims
      { claim-id: claim-id }
      (merge claim { 
        is-purchased: true,
        purchased-at: (some stacks-block-height)
      })
    )
    
    ;; Update item purchased quantity
    (map-set registry-items
      { registry-id: (get registry-id claim), item-id: (get item-id claim) }
      (merge item { quantity-purchased: (+ (get quantity-purchased item) (get quantity claim)) })
    )
    
    (ok true)
  )
)

;; Update registry details
(define-public (update-registry (registry-id uint)
                               (title (string-ascii 100))
                               (description (string-utf8 500))
                               (is-public bool))
  (let
    (
      (registry (unwrap! (map-get? registries { registry-id: registry-id }) err-not-found))
    )
    (asserts! (is-eq (get owner registry) tx-sender) err-unauthorized)
    (map-set registries
      { registry-id: registry-id }
      (merge registry {
        title: title,
        description: description,
        is-public: is-public
      })
    )
    (ok true)
  )
)

;; Close/deactivate a registry
(define-public (close-registry (registry-id uint))
  (let
    (
      (registry (unwrap! (map-get? registries { registry-id: registry-id }) err-not-found))
    )
    (asserts! (is-eq (get owner registry) tx-sender) err-unauthorized)
    (map-set registries
      { registry-id: registry-id }
      (merge registry { is-active: false })
    )
    (ok true)
  )
)

;; Record a thank-you note
(define-public (send-thank-you (registry-id uint)
                               (recipient principal)
                               (note (string-utf8 500)))
  (let
    (
      (registry (unwrap! (map-get? registries { registry-id: registry-id }) err-not-found))
    )
    (asserts! (is-eq (get owner registry) tx-sender) err-unauthorized)
    (map-set thank-you-notes
      { registry-id: registry-id, recipient: recipient }
      {
        sent: true,
        sent-at: (some stacks-block-height),
        note: (some note)
      }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get registry details
(define-read-only (get-registry (registry-id uint))
  (ok (map-get? registries { registry-id: registry-id }))
)

;; Get item details
(define-read-only (get-item (registry-id uint) (item-id uint))
  (ok (map-get? registry-items { registry-id: registry-id, item-id: item-id }))
)

;; Get claim details
(define-read-only (get-claim (claim-id uint))
  (ok (map-get? gift-claims { claim-id: claim-id }))
)

;; Check if item is fully claimed
(define-read-only (is-item-fully-claimed (registry-id uint) (item-id uint))
  (match (map-get? registry-items { registry-id: registry-id, item-id: item-id })
    item (ok (>= (get quantity-claimed item) (get quantity-requested item)))
    (err err-not-found)
  )
)

;; Get thank-you status
(define-read-only (get-thank-you-status (registry-id uint) (recipient principal))
  (ok (map-get? thank-you-notes { registry-id: registry-id, recipient: recipient }))
)

;; Get user's claim for an item
(define-read-only (get-user-claim (registry-id uint) (item-id uint) (user principal))
  (ok (map-get? item-claims { registry-id: registry-id, item-id: item-id, claimer: user }))
)

;; Get current registry nonce
(define-read-only (get-registry-count)
  (ok (var-get registry-nonce))
)

;; Get current item nonce
(define-read-only (get-item-count)
  (ok (var-get item-nonce))
)

;; Check if registry is active
(define-read-only (is-registry-active (registry-id uint))
  (match (map-get? registries { registry-id: registry-id })
    registry (ok (get is-active registry))
    (err err-not-found)
  )
)
