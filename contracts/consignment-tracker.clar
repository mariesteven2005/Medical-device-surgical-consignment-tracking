;; Medical Device Surgical Consignment Tracking Smart Contract
;; Manages loaned surgical instruments, implant tracking, vendor billing coordination,
;; sterilization monitoring, and surgical availability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-data (err u105))
(define-constant err-not-available (err u106))
(define-constant err-expired (err u107))

;; Data Variables
(define-data-var instrument-set-nonce uint u0)
(define-data-var implant-nonce uint u0)
(define-data-var vendor-nonce uint u0)
(define-data-var sterilization-nonce uint u0)
(define-data-var billing-nonce uint u0)

;; Data Maps

;; Vendor registry
(define-map vendors
  { vendor-id: uint }
  {
    name: (string-ascii 100),
    contact: (string-ascii 100),
    is-active: bool,
    registered-at: uint,
    total-instrument-sets: uint,
    total-implants-used: uint
  }
)

;; Instrument sets
(define-map instrument-sets
  { set-id: uint }
  {
    vendor-id: uint,
    set-name: (string-ascii 100),
    instrument-count: uint,
    description: (string-ascii 200),
    status: (string-ascii 20),
    location: (string-ascii 100),
    checked-out-by: (optional principal),
    checked-out-at: (optional uint),
    sterilization-status: (string-ascii 20),
    sterilization-expires: (optional uint),
    created-at: uint,
    last-updated: uint
  }
)

;; Implants
(define-map implants
  { implant-id: uint }
  {
    vendor-id: uint,
    implant-type: (string-ascii 100),
    lot-number: (string-ascii 50),
    serial-number: (string-ascii 50),
    expiration-date: uint,
    unit-cost: uint,
    status: (string-ascii 20),
    used-in-case: (optional (string-ascii 50)),
    used-at: (optional uint),
    created-at: uint
  }
)

;; Sterilization cycles
(define-map sterilization-cycles
  { cycle-id: uint }
  {
    set-id: uint,
    cycle-type: (string-ascii 50),
    started-at: uint,
    completed-at: uint,
    expires-at: uint,
    operator: principal,
    equipment-id: (string-ascii 50),
    passed: bool
  }
)

;; Billing records
(define-map billing-records
  { billing-id: uint }
  {
    vendor-id: uint,
    implant-id: uint,
    case-reference: (string-ascii 50),
    amount: uint,
    billed-at: uint,
    status: (string-ascii 20),
    paid-at: (optional uint)
  }
)

;; Case tracking (anonymized)
(define-map case-instruments
  { case-reference: (string-ascii 50), set-id: uint }
  {
    used-at: uint,
    returned-at: (optional uint),
    condition-notes: (string-ascii 200)
  }
)

;; Read-only functions

(define-read-only (get-vendor (vendor-id uint))
  (ok (map-get? vendors { vendor-id: vendor-id }))
)

(define-read-only (get-instrument-set (set-id uint))
  (ok (map-get? instrument-sets { set-id: set-id }))
)

(define-read-only (get-implant (implant-id uint))
  (ok (map-get? implants { implant-id: implant-id }))
)

(define-read-only (get-sterilization-cycle (cycle-id uint))
  (ok (map-get? sterilization-cycles { cycle-id: cycle-id }))
)

(define-read-only (get-billing-record (billing-id uint))
  (ok (map-get? billing-records { billing-id: billing-id }))
)

(define-read-only (get-case-instrument-usage (case-reference (string-ascii 50)) (set-id uint))
  (ok (map-get? case-instruments { case-reference: case-reference, set-id: set-id }))
)

(define-read-only (is-instrument-set-available (set-id uint))
  (match (map-get? instrument-sets { set-id: set-id })
    instrument-set
      (ok (and
        (is-eq (get status instrument-set) "available")
        (is-eq (get sterilization-status instrument-set) "sterile")
      ))
    (ok false)
  )
)

(define-read-only (get-vendor-stats (vendor-id uint))
  (ok (map-get? vendors { vendor-id: vendor-id }))
)

;; Public functions

;; Vendor management
(define-public (register-vendor (name (string-ascii 100)) (contact (string-ascii 100)))
  (let
    (
      (vendor-id (+ (var-get vendor-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-data)
    
    (map-set vendors
      { vendor-id: vendor-id }
      {
        name: name,
        contact: contact,
        is-active: true,
        registered-at: stacks-block-height,
        total-instrument-sets: u0,
        total-implants-used: u0
      }
    )
    
    (var-set vendor-nonce vendor-id)
    (ok vendor-id)
  )
)

(define-public (deactivate-vendor (vendor-id uint))
  (let
    (
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set vendors
      { vendor-id: vendor-id }
      (merge vendor { is-active: false })
    )
    
    (ok true)
  )
)

;; Instrument set management
(define-public (register-instrument-set
  (vendor-id uint)
  (set-name (string-ascii 100))
  (instrument-count uint)
  (description (string-ascii 200))
)
  (let
    (
      (set-id (+ (var-get instrument-set-nonce) u1))
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get is-active vendor) err-unauthorized)
    (asserts! (> instrument-count u0) err-invalid-data)
    
    (map-set instrument-sets
      { set-id: set-id }
      {
        vendor-id: vendor-id,
        set-name: set-name,
        instrument-count: instrument-count,
        description: description,
        status: "available",
        location: "storage",
        checked-out-by: none,
        checked-out-at: none,
        sterilization-status: "sterile",
        sterilization-expires: (some (+ stacks-block-height u1440)),
        created-at: stacks-block-height,
        last-updated: stacks-block-height
      }
    )
    
    (map-set vendors
      { vendor-id: vendor-id }
      (merge vendor { total-instrument-sets: (+ (get total-instrument-sets vendor) u1) })
    )
    
    (var-set instrument-set-nonce set-id)
    (ok set-id)
  )
)

(define-public (checkout-instrument-set (set-id uint) (location (string-ascii 100)))
  (let
    (
      (instrument-set (unwrap! (map-get? instrument-sets { set-id: set-id }) err-not-found))
    )
    (asserts! (is-eq (get status instrument-set) "available") err-not-available)
    (asserts! (is-eq (get sterilization-status instrument-set) "sterile") err-invalid-status)
    
    (match (get sterilization-expires instrument-set)
      expiry (asserts! (> expiry stacks-block-height) err-expired)
      true
    )
    
    (map-set instrument-sets
      { set-id: set-id }
      (merge instrument-set {
        status: "checked-out",
        location: location,
        checked-out-by: (some tx-sender),
        checked-out-at: (some stacks-block-height),
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (return-instrument-set (set-id uint) (condition-notes (string-ascii 200)))
  (let
    (
      (instrument-set (unwrap! (map-get? instrument-sets { set-id: set-id }) err-not-found))
    )
    (asserts! (is-eq (get status instrument-set) "checked-out") err-invalid-status)
    (asserts! (is-eq (some tx-sender) (get checked-out-by instrument-set)) err-unauthorized)
    
    (map-set instrument-sets
      { set-id: set-id }
      (merge instrument-set {
        status: "needs-sterilization",
        location: "sterilization",
        sterilization-status: "unsterile",
        checked-out-by: none,
        checked-out-at: none,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Sterilization management
(define-public (start-sterilization-cycle
  (set-id uint)
  (cycle-type (string-ascii 50))
  (equipment-id (string-ascii 50))
)
  (let
    (
      (cycle-id (+ (var-get sterilization-nonce) u1))
      (instrument-set (unwrap! (map-get? instrument-sets { set-id: set-id }) err-not-found))
    )
    (map-set sterilization-cycles
      { cycle-id: cycle-id }
      {
        set-id: set-id,
        cycle-type: cycle-type,
        started-at: stacks-block-height,
        completed-at: u0,
        expires-at: u0,
        operator: tx-sender,
        equipment-id: equipment-id,
        passed: false
      }
    )
    
    (var-set sterilization-nonce cycle-id)
    (ok cycle-id)
  )
)

(define-public (complete-sterilization-cycle (cycle-id uint) (passed bool))
  (let
    (
      (cycle (unwrap! (map-get? sterilization-cycles { cycle-id: cycle-id }) err-not-found))
      (set-id (get set-id cycle))
      (instrument-set (unwrap! (map-get? instrument-sets { set-id: set-id }) err-not-found))
      (expires-at (+ stacks-block-height u1440))
    )
    (asserts! (is-eq tx-sender (get operator cycle)) err-unauthorized)
    
    (map-set sterilization-cycles
      { cycle-id: cycle-id }
      (merge cycle {
        completed-at: stacks-block-height,
        expires-at: expires-at,
        passed: passed
      })
    )
    
    (if passed
      (map-set instrument-sets
        { set-id: set-id }
        (merge instrument-set {
          status: "available",
          location: "storage",
          sterilization-status: "sterile",
          sterilization-expires: (some expires-at),
          last-updated: stacks-block-height
        })
      )
      (map-set instrument-sets
        { set-id: set-id }
        (merge instrument-set {
          status: "needs-sterilization",
          sterilization-status: "failed",
          last-updated: stacks-block-height
        })
      )
    )
    
    (ok true)
  )
)

;; Implant management
(define-public (register-implant
  (vendor-id uint)
  (implant-type (string-ascii 100))
  (lot-number (string-ascii 50))
  (serial-number (string-ascii 50))
  (expiration-date uint)
  (unit-cost uint)
)
  (let
    (
      (implant-id (+ (var-get implant-nonce) u1))
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get is-active vendor) err-unauthorized)
    (asserts! (> expiration-date stacks-block-height) err-invalid-data)
    
    (map-set implants
      { implant-id: implant-id }
      {
        vendor-id: vendor-id,
        implant-type: implant-type,
        lot-number: lot-number,
        serial-number: serial-number,
        expiration-date: expiration-date,
        unit-cost: unit-cost,
        status: "available",
        used-in-case: none,
        used-at: none,
        created-at: stacks-block-height
      }
    )
    
    (var-set implant-nonce implant-id)
    (ok implant-id)
  )
)

(define-public (record-implant-usage
  (implant-id uint)
  (case-reference (string-ascii 50))
)
  (let
    (
      (implant (unwrap! (map-get? implants { implant-id: implant-id }) err-not-found))
      (vendor-id (get vendor-id implant))
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
      (billing-id (+ (var-get billing-nonce) u1))
    )
    (asserts! (is-eq (get status implant) "available") err-not-available)
    (asserts! (> (get expiration-date implant) stacks-block-height) err-expired)
    
    (map-set implants
      { implant-id: implant-id }
      (merge implant {
        status: "used",
        used-in-case: (some case-reference),
        used-at: (some stacks-block-height)
      })
    )
    
    (map-set billing-records
      { billing-id: billing-id }
      {
        vendor-id: vendor-id,
        implant-id: implant-id,
        case-reference: case-reference,
        amount: (get unit-cost implant),
        billed-at: stacks-block-height,
        status: "pending",
        paid-at: none
      }
    )
    
    (map-set vendors
      { vendor-id: vendor-id }
      (merge vendor { total-implants-used: (+ (get total-implants-used vendor) u1) })
    )
    
    (var-set billing-nonce billing-id)
    (ok billing-id)
  )
)

;; Billing management
(define-public (mark-billing-paid (billing-id uint))
  (let
    (
      (billing (unwrap! (map-get? billing-records { billing-id: billing-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status billing) "pending") err-invalid-status)
    
    (map-set billing-records
      { billing-id: billing-id }
      (merge billing {
        status: "paid",
        paid-at: (some stacks-block-height)
      })
    )
    
    (ok true)
  )
)

;; Case tracking
(define-public (link-instrument-to-case
  (case-reference (string-ascii 50))
  (set-id uint)
  (condition-notes (string-ascii 200))
)
  (let
    (
      (instrument-set (unwrap! (map-get? instrument-sets { set-id: set-id }) err-not-found))
    )
    (asserts! (is-eq (get status instrument-set) "checked-out") err-invalid-status)
    (asserts! (is-eq (some tx-sender) (get checked-out-by instrument-set)) err-unauthorized)
    
    (map-set case-instruments
      { case-reference: case-reference, set-id: set-id }
      {
        used-at: stacks-block-height,
        returned-at: none,
        condition-notes: condition-notes
      }
    )
    
    (ok true)
  )
)

;; title: consignment-tracker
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

