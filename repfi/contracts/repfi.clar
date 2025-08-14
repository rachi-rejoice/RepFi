;; Define the contract
(define-constant contract-admin tx-sender)

;; Data structures
(define-data-var current-task-id uint u0)

(define-map tasks
  uint ;; task-id
  {
    client: principal,
    contractor: (optional principal),
    name: (string-utf8 100),
    details: (string-utf8 500),
    payment: uint,
    phase-count: uint,
    finished-phases: uint,
    is-finished: bool
  })

(define-map phase-info
  { task-id: uint, phase-id: uint }
  {
    details: (string-utf8 200),
    is-validated: bool,
    is-settled: bool
  })

;; Errors
(define-constant err-forbidden (err u100))
(define-constant err-task-not-found (err u101))
(define-constant err-phase-not-found (err u102))
(define-constant err-invalid-contractor (err u103))
(define-constant err-phase-already-validated (err u104))
(define-constant err-phase-already-settled (err u105))
(define-constant err-task-already-finished (err u106))

;; Create a new project
(define-public (create-project (name (string-utf8 100)) (details (string-utf8 500)) (payment uint) (total-phases uint))
  (let ((new-task-id (+ (var-get current-task-id) u1)))
    (asserts! (is-eq tx-sender contract-admin) err-forbidden)
    (map-set tasks new-task-id
      {
        client: tx-sender,
        contractor: none,
        name: name,
        details: details,
        payment: payment,
        phase-count: total-phases,
        finished-phases: u0,
        is-finished: false
      }
    )
    (var-set current-task-id new-task-id)
    (ok new-task-id)
  ))

;; Assign a freelancer to a project
(define-public (assign-freelancer (tid uint) (contractor principal))
  (let ((task (map-get? tasks tid)))
    (asserts! (is-some task) err-task-not-found)
    (asserts! (is-eq (get client (unwrap-panic task)) tx-sender) err-forbidden)
    (map-set tasks tid
      (merge (unwrap-panic task)
        {
          contractor: (some contractor)
        }
      )
    )
    (ok true)
  ))

;; Submit a milestone
(define-public (submit-milestone (tid uint) (phase-id uint) (details (string-utf8 200)))
  (let ((task (map-get? tasks tid)))
    (asserts! (is-some task) err-task-not-found)
    (asserts! (is-eq (get contractor (unwrap-panic task)) (some tx-sender)) err-invalid-contractor)
    (map-set phase-info { task-id: tid, phase-id: phase-id }
      {
        details: details,
        is-validated: false,
        is-settled: false
      }
    )
    (ok true)
  ))

;; Approve a milestone
(define-public (approve-milestone (tid uint) (phase-id uint))
  (let ((task (map-get? tasks tid))
        (phase (map-get? phase-info { task-id: tid, phase-id: phase-id })))
    (asserts! (is-some task) err-task-not-found)
    (asserts! (is-some phase) err-phase-not-found)
    (asserts! (is-eq (get client (unwrap-panic task)) tx-sender) err-forbidden)
    (asserts! (not (get is-validated (unwrap-panic phase))) err-phase-already-validated)
    (map-set phase-info { task-id: tid, phase-id: phase-id }
      (merge (unwrap-panic phase)
        {
          is-validated: true
        }
      )
    )
    (map-set tasks tid
      (merge (unwrap-panic task)
        {
          finished-phases: (+ (get finished-phases (unwrap-panic task)) u1)
        }
      )
    )
    (ok true)
  ))

;; Release payment for a milestone
(define-public (release-payment (tid uint) (phase-id uint))
  (let ((task (map-get? tasks tid))
        (phase (map-get? phase-info { task-id: tid, phase-id: phase-id })))
    (asserts! (is-some task) err-task-not-found)
    (asserts! (is-some phase) err-phase-not-found)
    (asserts! (is-eq (get client (unwrap-panic task)) tx-sender) err-forbidden)
    (asserts! (get is-validated (unwrap-panic phase)) err-phase-not-found)
    (asserts! (not (get is-settled (unwrap-panic phase))) err-phase-already-settled)
    (map-set phase-info { task-id: tid, phase-id: phase-id }
      (merge (unwrap-panic phase)
        {
          is-settled: true
        }
      )
    )
    (ok true)
  ))

;; Mark project as completed
(define-public (complete-project (tid uint))
  (let ((task (map-get? tasks tid)))
    (asserts! (is-some task) err-task-not-found)
    (asserts! (is-eq (get client (unwrap-panic task)) tx-sender) err-forbidden)
    (asserts! (not (get is-finished (unwrap-panic task))) err-task-already-finished)
    (asserts! (is-eq (get finished-phases (unwrap-panic task)) (get phase-count (unwrap-panic task))) err-forbidden)
    (map-set tasks tid
      (merge (unwrap-panic task)
        {
          is-finished: true
        }
      )
    )
    (ok true)
  ))

;; Helper function to get project details
(define-read-only (get-project-details (tid uint))
  (map-get? tasks tid))

;; Helper function to get milestone details
(define-read-only (get-milestone-details (tid uint) (phase-id uint))
  (map-get? phase-info { task-id: tid, phase-id: phase-id }))