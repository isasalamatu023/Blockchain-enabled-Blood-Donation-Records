(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-blood-type (err u103))
(define-constant err-invalid-quantity (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-expired (err u107))
(define-constant err-ineligible (err u108))

(define-map donors
    { donor-id: principal }
    {
        name: (string-ascii 50),
        blood-type: (string-ascii 3),
        age: uint,
        contact: (string-ascii 100),
        last-donation: uint,
        total-donations: uint,
        is-active: bool,
    }
)

(define-map donations
    { donation-id: uint }
    {
        donor-id: principal,
        blood-type: (string-ascii 3),
        quantity: uint,
        donation-date: uint,
        blood-bank: principal,
        is-used: bool,
        expiry-date: uint,
    }
)

(define-map blood-banks
    { bank-id: principal }
    {
        name: (string-ascii 100),
        location: (string-ascii 200),
        contact: (string-ascii 100),
        is-authorized: bool,
        total-collected: uint,
    }
)

(define-map blood-inventory
    {
        bank-id: principal,
        blood-type: (string-ascii 3),
    }
    { quantity: uint }
)

(define-map emergency-requests
    { request-id: uint }
    {
        requester: principal,
        blood-type: (string-ascii 3),
        quantity: uint,
        urgency: (string-ascii 10),
        request-date: uint,
        is-fulfilled: bool,
    }
)

(define-data-var next-donation-id uint u1)
(define-data-var next-request-id uint u1)
(define-data-var min-donation-interval uint u5184000)

(define-private (is-valid-blood-type (blood-type (string-ascii 3)))
    (or
        (is-eq blood-type "A+")
        (is-eq blood-type "A-")
        (is-eq blood-type "B+")
        (is-eq blood-type "B-")
        (is-eq blood-type "AB+")
        (is-eq blood-type "AB-")
        (is-eq blood-type "O+")
        (is-eq blood-type "O-")
    )
)

(define-private (is-eligible-donor (donor-id principal))
    (match (map-get? donors { donor-id: donor-id })
        donor-info (let (
                (last-donation (get last-donation donor-info))
                (current-height stacks-block-height)
            )
            (and
                (get is-active donor-info)
                (>= (get age donor-info) u18)
                (<= (get age donor-info) u65)
                (or
                    (is-eq last-donation u0)
                    (>= (- current-height last-donation)
                        (var-get min-donation-interval)
                    )
                )
            )
        )
        false
    )
)

(define-private (calculate-expiry-date (donation-date uint))
    (+ donation-date u302400)
)

(define-public (register-donor
        (name (string-ascii 50))
        (blood-type (string-ascii 3))
        (age uint)
        (contact (string-ascii 100))
    )
    (let ((donor-id tx-sender))
        (asserts! (is-valid-blood-type blood-type) err-invalid-blood-type)
        (asserts! (>= age u18) err-ineligible)
        (asserts! (<= age u65) err-ineligible)
        (asserts! (is-none (map-get? donors { donor-id: donor-id }))
            err-already-exists
        )
        (ok (map-set donors { donor-id: donor-id } {
            name: name,
            blood-type: blood-type,
            age: age,
            contact: contact,
            last-donation: u0,
            total-donations: u0,
            is-active: true,
        }))
    )
)

(define-public (register-blood-bank
        (name (string-ascii 100))
        (location (string-ascii 200))
        (contact (string-ascii 100))
    )
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set blood-banks { bank-id: tx-sender } {
            name: name,
            location: location,
            contact: contact,
            is-authorized: true,
            total-collected: u0,
        }))
    )
)

(define-public (record-donation
        (donor-id principal)
        (blood-type (string-ascii 3))
        (quantity uint)
    )
    (let (
            (donation-id (var-get next-donation-id))
            (current-height stacks-block-height)
            (blood-bank tx-sender)
        )
        (asserts! (is-some (map-get? blood-banks { bank-id: blood-bank }))
            err-unauthorized
        )
        (asserts! (is-valid-blood-type blood-type) err-invalid-blood-type)
        (asserts! (> quantity u0) err-invalid-quantity)
        (asserts! (is-eligible-donor donor-id) err-ineligible)
        (match (map-get? donors { donor-id: donor-id })
            donor-info (begin
                (map-set donations { donation-id: donation-id } {
                    donor-id: donor-id,
                    blood-type: blood-type,
                    quantity: quantity,
                    donation-date: current-height,
                    blood-bank: blood-bank,
                    is-used: false,
                    expiry-date: (calculate-expiry-date current-height),
                })
                (map-set donors { donor-id: donor-id }
                    (merge donor-info {
                        last-donation: current-height,
                        total-donations: (+ (get total-donations donor-info) u1),
                    })
                )
                (update-blood-inventory blood-bank blood-type quantity)
                (var-set next-donation-id (+ donation-id u1))
                (ok donation-id)
            )
            err-not-found
        )
    )
)

(define-private (update-blood-inventory
        (bank-id principal)
        (blood-type (string-ascii 3))
        (quantity uint)
    )
    (let ((current-qty (default-to u0
            (get quantity
                (map-get? blood-inventory {
                    bank-id: bank-id,
                    blood-type: blood-type,
                })
            ))))
        (map-set blood-inventory {
            bank-id: bank-id,
            blood-type: blood-type,
        } { quantity: (+ current-qty quantity) }
        )
        (match (map-get? blood-banks { bank-id: bank-id })
            bank-info (map-set blood-banks { bank-id: bank-id }
                (merge bank-info { total-collected: (+ (get total-collected bank-info) quantity) })
            )
            true
        )
    )
)

(define-public (use-blood
        (bank-id principal)
        (blood-type (string-ascii 3))
        (quantity uint)
    )
    (let ((current-qty (default-to u0
            (get quantity
                (map-get? blood-inventory {
                    bank-id: bank-id,
                    blood-type: blood-type,
                })
            ))))
        (asserts! (is-some (map-get? blood-banks { bank-id: tx-sender }))
            err-unauthorized
        )
        (asserts! (>= current-qty quantity) err-insufficient-balance)
        (ok (map-set blood-inventory {
            bank-id: bank-id,
            blood-type: blood-type,
        } { quantity: (- current-qty quantity) }
        ))
    )
)

(define-public (create-emergency-request
        (blood-type (string-ascii 3))
        (quantity uint)
        (urgency (string-ascii 10))
    )
    (let ((request-id (var-get next-request-id)))
        (asserts! (is-valid-blood-type blood-type) err-invalid-blood-type)
        (asserts! (> quantity u0) err-invalid-quantity)
        (map-set emergency-requests { request-id: request-id } {
            requester: tx-sender,
            blood-type: blood-type,
            quantity: quantity,
            urgency: urgency,
            request-date: stacks-block-height,
            is-fulfilled: false,
        })
        (var-set next-request-id (+ request-id u1))
        (ok request-id)
    )
)

(define-public (fulfill-emergency-request
        (request-id uint)
        (bank-id principal)
    )
    (match (map-get? emergency-requests { request-id: request-id })
        request-info (let (
                (blood-type (get blood-type request-info))
                (quantity (get quantity request-info))
            )
            (asserts! (not (get is-fulfilled request-info)) err-already-exists)
            (try! (use-blood bank-id blood-type quantity))
            (ok (map-set emergency-requests { request-id: request-id }
                (merge request-info { is-fulfilled: true })
            ))
        )
        err-not-found
    )
)

(define-read-only (get-donor-info (donor-id principal))
    (map-get? donors { donor-id: donor-id })
)

(define-read-only (get-donation-info (donation-id uint))
    (map-get? donations { donation-id: donation-id })
)

(define-read-only (get-blood-bank-info (bank-id principal))
    (map-get? blood-banks { bank-id: bank-id })
)

(define-read-only (get-blood-inventory
        (bank-id principal)
        (blood-type (string-ascii 3))
    )
    (map-get? blood-inventory {
        bank-id: bank-id,
        blood-type: blood-type,
    })
)

(define-read-only (get-emergency-request (request-id uint))
    (map-get? emergency-requests { request-id: request-id })
)

(define-read-only (check-donor-eligibility (donor-id principal))
    (is-eligible-donor donor-id)
)

(define-read-only (get-total-donations-by-donor (donor-id principal))
    (match (map-get? donors { donor-id: donor-id })
        donor-info (some (get total-donations donor-info))
        none
    )
)

(define-read-only (is-donation-expired (donation-id uint))
    (match (map-get? donations { donation-id: donation-id })
        donation-info (some (>= stacks-block-height (get expiry-date donation-info)))
        none
    )
)
