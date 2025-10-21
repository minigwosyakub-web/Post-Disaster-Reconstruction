(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_INVALID_PROJECT (err u402))
(define-constant ERR_INVALID_RESOURCE (err u403))
(define-constant ERR_INSUFFICIENT_FUNDS (err u404))
(define-constant ERR_PROJECT_COMPLETE (err u405))
(define-constant ERR_PROJECT_NOT_FOUND (err u406))
(define-constant ERR_INVALID_STATUS (err u407))
(define-constant ERR_DEADLINE_PASSED (err u408))

(define-constant CONTRACT_OWNER tx-sender)

(define-constant STATUS_PENDING u0)
(define-constant STATUS_APPROVED u1)
(define-constant STATUS_IN_PROGRESS u2)
(define-constant STATUS_COMPLETED u3)
(define-constant STATUS_CANCELLED u4)

(define-constant RESOURCE_MATERIALS u0)
(define-constant RESOURCE_LABOR u1)
(define-constant RESOURCE_EQUIPMENT u2)
(define-constant RESOURCE_TRANSPORT u3)

(define-data-var project-counter uint u0)
(define-data-var resource-counter uint u0)
(define-data-var total-funding uint u0)
(define-data-var allocated-funding uint u0)

(define-map projects
  { project-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    contractor: principal,
    budget: uint,
    allocated-budget: uint,
    deadline: uint,
    status: uint,
    priority: uint,
    completion-percentage: uint,
    created-at: uint
  }
)

(define-map resources
  { resource-id: uint }
  {
    name: (string-ascii 50),
    resource-type: uint,
    quantity: uint,
    unit-cost: uint,
    supplier: principal,
    project-id: uint,
    allocated: bool,
    delivered: bool
  }
)

(define-map contractors
  { contractor: principal }
  {
    name: (string-ascii 100),
    rating: uint,
    completed-projects: uint,
    active-projects: uint,
    certified: bool
  }
)

(define-map project-funding
  { project-id: uint }
  {
    total-received: uint,
    total-spent: uint,
    pending-payments: uint
  }
)

(define-map disaster-zones
  { zone-id: uint }
  {
    name: (string-ascii 100),
    severity: uint,
    affected-population: uint,
    priority: uint,
    active: bool
  }
)

(define-public (create-project 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (contractor principal)
  (budget uint)
  (deadline uint)
  (priority uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (current-height burn-block-height)
    )
    (asserts! (> budget u0) ERR_INSUFFICIENT_FUNDS)
    (asserts! (> deadline current-height) ERR_DEADLINE_PASSED)
    (asserts! (<= priority u5) ERR_INVALID_PROJECT)
    
    (map-set projects
      { project-id: project-id }
      {
        title: title,
        description: description,
        contractor: contractor,
        budget: budget,
        allocated-budget: u0,
        deadline: deadline,
        status: STATUS_PENDING,
        priority: priority,
        completion-percentage: u0,
        created-at: current-height
      }
    )
    
    (map-set project-funding
      { project-id: project-id }
      {
        total-received: u0,
        total-spent: u0,
        pending-payments: u0
      }
    )
    
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (approve-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project) STATUS_PENDING) ERR_INVALID_STATUS)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: STATUS_APPROVED })
    )
    (ok true)
  )
)

(define-public (start-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get contractor project))) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project) STATUS_APPROVED) ERR_INVALID_STATUS)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: STATUS_IN_PROGRESS })
    )
    (ok true)
  )
)

(define-public (update-project-progress (project-id uint) (completion-percentage uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get contractor project)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project) STATUS_IN_PROGRESS) ERR_INVALID_STATUS)
    (asserts! (<= completion-percentage u100) ERR_INVALID_PROJECT)
    
    (map-set projects
      { project-id: project-id }
      (merge project { 
        completion-percentage: completion-percentage,
        status: (if (is-eq completion-percentage u100) STATUS_COMPLETED STATUS_IN_PROGRESS)
      })
    )
    (ok true)
  )
)

(define-public (add-resource 
  (name (string-ascii 50))
  (resource-type uint)
  (quantity uint)
  (unit-cost uint)
  (supplier principal)
  (project-id uint))
  (let
    (
      (resource-id (+ (var-get resource-counter) u1))
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get contractor project))) ERR_UNAUTHORIZED)
    (asserts! (<= resource-type RESOURCE_TRANSPORT) ERR_INVALID_RESOURCE)
    (asserts! (> quantity u0) ERR_INVALID_RESOURCE)
    
    (map-set resources
      { resource-id: resource-id }
      {
        name: name,
        resource-type: resource-type,
        quantity: quantity,
        unit-cost: unit-cost,
        supplier: supplier,
        project-id: project-id,
        allocated: false,
        delivered: false
      }
    )
    
    (var-set resource-counter resource-id)
    (ok resource-id)
  )
)

(define-public (allocate-resource (resource-id uint))
  (let
    (
      (resource (unwrap! (map-get? resources { resource-id: resource-id }) ERR_INVALID_RESOURCE))
      (project-id (get project-id resource))
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (total-cost (* (get quantity resource) (get unit-cost resource)))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get contractor project))) ERR_UNAUTHORIZED)
    (asserts! (not (get allocated resource)) ERR_INVALID_RESOURCE)
    (asserts! (<= (+ (get allocated-budget project) total-cost) (get budget project)) ERR_INSUFFICIENT_FUNDS)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource { allocated: true })
    )
    
    (map-set projects
      { project-id: project-id }
      (merge project { allocated-budget: (+ (get allocated-budget project) total-cost) })
    )
    
    (ok true)
  )
)

(define-public (mark-resource-delivered (resource-id uint))
  (let
    (
      (resource (unwrap! (map-get? resources { resource-id: resource-id }) ERR_INVALID_RESOURCE))
      (project-id (get project-id resource))
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get supplier resource))) ERR_UNAUTHORIZED)
    (asserts! (get allocated resource) ERR_INVALID_RESOURCE)
    (asserts! (not (get delivered resource)) ERR_INVALID_RESOURCE)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource { delivered: true })
    )
    (ok true)
  )
)

(define-public (register-contractor 
  (contractor principal)
  (name (string-ascii 100))
  (certified bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set contractors
      { contractor: contractor }
      {
        name: name,
        rating: u0,
        completed-projects: u0,
        active-projects: u0,
        certified: certified
      }
    )
    (ok true)
  )
)

(define-public (fund-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (funding (default-to 
        { total-received: u0, total-spent: u0, pending-payments: u0 }
        (map-get? project-funding { project-id: project-id })
      ))
    )
    (asserts! (> amount u0) ERR_INSUFFICIENT_FUNDS)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set project-funding
      { project-id: project-id }
      (merge funding { total-received: (+ (get total-received funding) amount) })
    )
    
    (var-set total-funding (+ (var-get total-funding) amount))
    (ok true)
  )
)

(define-public (withdraw-funds (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (funding (unwrap! (map-get? project-funding { project-id: project-id }) ERR_INSUFFICIENT_FUNDS))
      (available-funds (- (get total-received funding) (get total-spent funding)))
    )
    (asserts! (is-eq tx-sender (get contractor project)) ERR_UNAUTHORIZED)
    (asserts! (<= amount available-funds) ERR_INSUFFICIENT_FUNDS)
    
    (try! (as-contract (stx-transfer? amount tx-sender (get contractor project))))
    
    (map-set project-funding
      { project-id: project-id }
      (merge funding { total-spent: (+ (get total-spent funding) amount) })
    )
    
    (ok true)
  )
)

(define-public (create-disaster-zone 
  (zone-id uint)
  (name (string-ascii 100))
  (severity uint)
  (affected-population uint)
  (priority uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= severity u5) ERR_INVALID_PROJECT)
    (asserts! (<= priority u5) ERR_INVALID_PROJECT)
    
    (map-set disaster-zones
      { zone-id: zone-id }
      {
        name: name,
        severity: severity,
        affected-population: affected-population,
        priority: priority,
        active: true
      }
    )
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-resource (resource-id uint))
  (map-get? resources { resource-id: resource-id })
)

(define-read-only (get-contractor (contractor principal))
  (map-get? contractors { contractor: contractor })
)

(define-read-only (get-project-funding (project-id uint))
  (map-get? project-funding { project-id: project-id })
)

(define-read-only (get-disaster-zone (zone-id uint))
  (map-get? disaster-zones { zone-id: zone-id })
)

(define-read-only (get-project-count)
  (var-get project-counter)
)

(define-read-only (get-resource-count)
  (var-get resource-counter)
)

(define-read-only (get-total-funding)
  (var-get total-funding)
)

(define-read-only (get-allocated-funding)
  (var-get allocated-funding)
)

(define-read-only (get-available-funding)
  (- (var-get total-funding) (var-get allocated-funding))
)

(define-read-only (is-project-overdue (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (> burn-block-height (get deadline project))
    false
  )
)

(define-read-only (get-project-status (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (some (get status project))
    (some u999)
  )
)
