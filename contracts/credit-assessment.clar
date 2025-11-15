
(define-map applicants
  { applicant-id: principal }
  { name: (string-ascii 50), credit-score: uint, debt-ratio: uint, payment-history: uint, status: (string-ascii 20) }
)

(define-map credit-models
  { model-id: uint }
  { model-name: (string-ascii 40), weights-score: uint, weights-debt: uint, weights-history: uint, threshold: uint }
)

(define-map lending-recommendations
  { recommendation-id: uint }
  { applicant: principal, recommended-amount: uint, interest-rate: uint, term-months: uint, risk-level: (string-ascii 20) }
)

(define-data-var model-counter uint u0)
(define-data-var recommendation-counter uint u0)

(define-public (register-applicant (applicant-id principal) (name (string-ascii 50)) (credit-score uint) (debt-ratio uint) (payment-history uint))
  (begin
    (map-insert applicants { applicant-id: applicant-id } { name: name, credit-score: credit-score, debt-ratio: debt-ratio, payment-history: payment-history, status: "submitted" })
    (ok true)
  )
)

(define-public (create-credit-model (model-name (string-ascii 40)) (weight-score uint) (weight-debt uint) (weight-history uint) (threshold uint))
  (begin
    (let ((model-id (var-get model-counter)))
      (map-insert credit-models { model-id: model-id } { model-name: model-name, weights-score: weight-score, weights-debt: weight-debt, weights-history: weight-history, threshold: threshold })
      (var-set model-counter (+ model-id u1))
      (ok model-id)
    )
  )
)

(define-public (generate-recommendation (applicant principal) (recommended-amount uint) (interest-rate uint) (term-months uint) (risk-level (string-ascii 20)))
  (begin
    (let ((recommendation-id (var-get recommendation-counter)))
      (map-insert lending-recommendations { recommendation-id: recommendation-id } { applicant: applicant, recommended-amount: recommended-amount, interest-rate: interest-rate, term-months: term-months, risk-level: risk-level })
      (var-set recommendation-counter (+ recommendation-id u1))
      (ok recommendation-id)
    )
  )
)

(define-public (update-applicant-status (applicant-id principal) (new-status (string-ascii 20)))
  (match (map-get? applicants { applicant-id: applicant-id })
    entry (begin
      (map-set applicants { applicant-id: applicant-id } (merge entry { status: new-status }))
      (ok true)
    )
    (err u1)
  )
)

(define-read-only (get-applicant (applicant-id principal))
  (map-get? applicants { applicant-id: applicant-id })
)

(define-read-only (get-credit-model (model-id uint))
  (map-get? credit-models { model-id: model-id })
)

(define-read-only (get-recommendation (recommendation-id uint))
  (map-get? lending-recommendations { recommendation-id: recommendation-id })
)

