(define-constant err-not-found (err u101))

(define-map donor-status
    { donor-id: principal }
    { is-active: bool }
)

(define-public (toggle-donor-status (new-status bool))
    (begin
        (map-set donor-status { donor-id: tx-sender }
            { is-active: new-status }
        )
        (ok new-status)
    )
)

(define-read-only (get-donor-status (donor-id principal))
    (match (map-get? donor-status { donor-id: donor-id })
        status-info (some (get is-active status-info))
        none
    )
)
