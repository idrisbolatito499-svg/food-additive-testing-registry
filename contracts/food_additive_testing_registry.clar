;; title: food_additive_testing_registry
;; version: 1.0.0
;; summary: Smart contract for Food Additive Testing Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-STATUS u400)
(define-constant CONTRACT-OWNER tx-sender)

(define-data-var total-additives uint u0)
(define-data-var total-tests uint u0)

(define-map additives
  { additive-id: uint }
  { name: (string-ascii 100), manufacturer: principal, created-at: uint, status: (string-ascii 20) }
)

(define-map test-results
  { test-id: uint }
  { additive-id: uint, tester: principal, result: (string-ascii 50), timestamp: uint, approved: bool }
)

(define-map additive-approvals
  { additive-id: uint }
  { approved-by: principal, approval-date: uint, notes: (string-ascii 200) }
)

(define-public (register-additive (name (string-ascii 100)) (manufacturer principal))
  (let ((additive-id (+ (var-get total-additives) u1)))
    (if (is-some (map-get? additives { additive-id: additive-id }))
      (err ERR-ALREADY-EXISTS)
      (begin
        (map-set additives
          { additive-id: additive-id }
          { name: name, manufacturer: manufacturer, created-at: burn-block-height, status: "pending" }
        )
        (var-set total-additives additive-id)
        (ok additive-id)
      )
    )
  )
)

(define-public (submit-test-result (additive-id uint) (result (string-ascii 50)))
  (let ((test-id (+ (var-get total-tests) u1)))
    (if (is-none (map-get? additives { additive-id: additive-id }))
      (err ERR-NOT-FOUND)
      (begin
        (map-set test-results
          { test-id: test-id }
          { additive-id: additive-id, tester: tx-sender, result: result, timestamp: burn-block-height, approved: false }
        )
        (var-set total-tests test-id)
        (ok test-id)
      )
    )
  )
)

(define-public (approve-additive (additive-id uint) (notes (string-ascii 200)))
  (if (is-none (map-get? additives { additive-id: additive-id }))
    (err ERR-NOT-FOUND)
    (begin
      (map-set additive-approvals
        { additive-id: additive-id }
        { approved-by: tx-sender, approval-date: burn-block-height, notes: notes }
      )
      (map-set additives
        { additive-id: additive-id }
        (merge (unwrap! (map-get? additives { additive-id: additive-id }) (err ERR-NOT-FOUND)) { status: "approved" })
      )
      (ok true)
    )
  )
)

(define-public (reject-additive (additive-id uint) (reason (string-ascii 200)))
  (if (is-none (map-get? additives { additive-id: additive-id }))
    (err ERR-NOT-FOUND)
    (begin
      (map-set additives
        { additive-id: additive-id }
        (merge (unwrap! (map-get? additives { additive-id: additive-id }) (err ERR-NOT-FOUND)) { status: "rejected" })
      )
      (ok true)
    )
  )
)

(define-read-only (get-additive (additive-id uint))
  (map-get? additives { additive-id: additive-id })
)

(define-read-only (get-test-result (test-id uint))
  (map-get? test-results { test-id: test-id })
)

(define-read-only (get-approval-status (additive-id uint))
  (map-get? additive-approvals { additive-id: additive-id })
)
