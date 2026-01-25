(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_DEBRIS_NOT_FOUND (err u2))
(define-constant ERR_INVALID_COORDINATES (err u3))
(define-constant ERR_TELESCOPE_NOT_AUTHORIZED (err u4))
(define-constant ERR_CLEANUP_MISSION_EXISTS (err u5))
(define-constant ERR_INSUFFICIENT_REWARDS (err u6))
(define-constant ERR_DEBRIS_ALREADY_CLEANED (err u7))

(define-data-var debris-counter uint u0)
(define-data-var mission-counter uint u0)
(define-data-var total-reward-pool uint u0)

(define-map debris-registry
  uint
  {
    id: uint,
    object-name: (string-ascii 64),
    x-coordinate: int,
    y-coordinate: int,
    z-coordinate: int,
    velocity-x: int,
    velocity-y: int,
    velocity-z: int,
    size-category: uint,
    threat-level: uint,
    verified-by: principal,
    timestamp: uint,
    is-cleaned: bool,
    last-updated: uint
  }
)

(define-map authorized-telescopes principal bool)

(define-map cleanup-missions
  uint
  {
    mission-id: uint,
    debris-id: uint,
    operator: principal,
    reward-amount: uint,
    status: uint,
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map telescope-rewards principal uint)
(define-map cleanup-rewards principal uint)
(define-map debris-alerts uint (list 10 principal))

(define-map debris-relationships
  uint
  {
    parent-id: (optional uint),
    fragments: (list 10 uint)
  }
)

(define-public (authorize-telescope (telescope principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set authorized-telescopes telescope true)
    (ok true)
  )
)

(define-public (revoke-telescope (telescope principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-delete authorized-telescopes telescope)
    (ok true)
  )
)

(define-public (register-debris 
  (object-name (string-ascii 64))
  (x-coord int)
  (y-coord int) 
  (z-coord int)
  (vel-x int)
  (vel-y int)
  (vel-z int)
  (size-cat uint)
  (threat uint))
  (let ((telescope-authorized (default-to false (map-get? authorized-telescopes tx-sender)))
        (debris-id (+ (var-get debris-counter) u1)))
    (asserts! telescope-authorized ERR_TELESCOPE_NOT_AUTHORIZED)
    (asserts! (and (>= size-cat u1) (<= size-cat u5)) ERR_INVALID_COORDINATES)
    (asserts! (and (>= threat u1) (<= threat u10)) ERR_INVALID_COORDINATES)
    
    (map-set debris-registry debris-id
      {
        id: debris-id,
        object-name: object-name,
        x-coordinate: x-coord,
        y-coordinate: y-coord,
        z-coordinate: z-coord,
        velocity-x: vel-x,
        velocity-y: vel-y,
        velocity-z: vel-z,
        size-category: size-cat,
        threat-level: threat,
        verified-by: tx-sender,
        timestamp: stacks-block-height,
        is-cleaned: false,
        last-updated: stacks-block-height
      }
    )
    
    (var-set debris-counter debris-id)
    (map-set telescope-rewards tx-sender (+ (default-to u0 (map-get? telescope-rewards tx-sender)) u10))
    
    (if (>= threat u7)
      (begin
        (map-set debris-alerts debris-id (list tx-sender))
        (print {event: "high-threat-debris", debris-id: debris-id, threat-level: threat})
        true
      )
      true
    )
    
    (ok debris-id)
  )
)

(define-public (update-debris-position
  (debris-id uint)
  (x-coord int)
  (y-coord int)
  (z-coord int)
  (vel-x int)
  (vel-y int)
  (vel-z int))
  (let ((debris-data (unwrap! (map-get? debris-registry debris-id) ERR_DEBRIS_NOT_FOUND))
        (telescope-authorized (default-to false (map-get? authorized-telescopes tx-sender))))
    (asserts! telescope-authorized ERR_TELESCOPE_NOT_AUTHORIZED)
    (asserts! (not (get is-cleaned debris-data)) ERR_DEBRIS_ALREADY_CLEANED)
    
    (map-set debris-registry debris-id
      (merge debris-data {
        x-coordinate: x-coord,
        y-coordinate: y-coord,
        z-coordinate: z-coord,
        velocity-x: vel-x,
        velocity-y: vel-y,
        velocity-z: vel-z,
        last-updated: stacks-block-height
      })
    )
    
    (map-set telescope-rewards tx-sender (+ (default-to u0 (map-get? telescope-rewards tx-sender)) u5))
    (ok true)
  )
)

(define-public (create-cleanup-mission (debris-id uint) (reward-amount uint))
  (let ((debris-data (unwrap! (map-get? debris-registry debris-id) ERR_DEBRIS_NOT_FOUND))
        (mission-id (+ (var-get mission-counter) u1)))
    (asserts! (not (get is-cleaned debris-data)) ERR_DEBRIS_ALREADY_CLEANED)
    (asserts! (> reward-amount u0) ERR_INSUFFICIENT_REWARDS)
    
    (map-set cleanup-missions mission-id
      {
        mission-id: mission-id,
        debris-id: debris-id,
        operator: tx-sender,
        reward-amount: reward-amount,
        status: u1,
        created-at: stacks-block-height,
        completed-at: none
      }
    )
    
    (var-set mission-counter mission-id)
    (var-set total-reward-pool (+ (var-get total-reward-pool) reward-amount))
    (ok mission-id)
  )
)

(define-public (complete-cleanup-mission (mission-id uint))
  (let ((mission-data (unwrap! (map-get? cleanup-missions mission-id) ERR_DEBRIS_NOT_FOUND))
        (debris-id (get debris-id mission-data))
        (debris-data (unwrap! (map-get? debris-registry debris-id) ERR_DEBRIS_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get operator mission-data)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status mission-data) u1) ERR_CLEANUP_MISSION_EXISTS)
    (asserts! (not (get is-cleaned debris-data)) ERR_DEBRIS_ALREADY_CLEANED)
    
    (map-set cleanup-missions mission-id
      (merge mission-data {
        status: u2,
        completed-at: (some stacks-block-height)
      })
    )
    
    (map-set debris-registry debris-id
      (merge debris-data {
        is-cleaned: true,
        last-updated: stacks-block-height
      })
    )
    
    (map-set cleanup-rewards tx-sender 
      (+ (default-to u0 (map-get? cleanup-rewards tx-sender)) (get reward-amount mission-data)))
    
    (var-set total-reward-pool (- (var-get total-reward-pool) (get reward-amount mission-data)))
    (print {event: "debris-cleaned", debris-id: debris-id, mission-id: mission-id})
    (ok true)
  )
)

(define-public (subscribe-to-alerts (debris-id uint))
  (let ((current-alerts (default-to (list) (map-get? debris-alerts debris-id))))
    (map-set debris-alerts debris-id 
      (unwrap! (as-max-len? (append current-alerts tx-sender) u10) ERR_INVALID_COORDINATES))
    (ok true)
  )
)

(define-public (withdraw-telescope-rewards)
  (let ((reward-amount (default-to u0 (map-get? telescope-rewards tx-sender))))
    (asserts! (> reward-amount u0) ERR_INSUFFICIENT_REWARDS)
    (map-delete telescope-rewards tx-sender)
    (try! (stx-transfer? reward-amount (as-contract tx-sender) tx-sender))
    (ok reward-amount)
  )
)

(define-public (withdraw-cleanup-rewards)
  (let ((reward-amount (default-to u0 (map-get? cleanup-rewards tx-sender))))
    (asserts! (> reward-amount u0) ERR_INSUFFICIENT_REWARDS)
    (map-delete cleanup-rewards tx-sender)
    (try! (stx-transfer? reward-amount (as-contract tx-sender) tx-sender))
    (ok reward-amount)
  )
)

(define-read-only (get-debris-info (debris-id uint))
  (map-get? debris-registry debris-id)
)

(define-read-only (get-mission-info (mission-id uint))
  (map-get? cleanup-missions mission-id)
)

(define-read-only (get-telescope-rewards (telescope principal))
  (default-to u0 (map-get? telescope-rewards telescope))
)

(define-read-only (get-cleanup-rewards (operator principal))
  (default-to u0 (map-get? cleanup-rewards operator))
)

(define-read-only (is-telescope-authorized (telescope principal))
  (default-to false (map-get? authorized-telescopes telescope))
)

(define-read-only (get-debris-count)
  (var-get debris-counter)
)

(define-read-only (get-mission-count)
  (var-get mission-counter)
)

(define-read-only (get-total-reward-pool)
  (var-get total-reward-pool)
)

(define-read-only (get-debris-alerts (debris-id uint))
  (default-to (list) (map-get? debris-alerts debris-id))
)

(define-read-only (get-debris-threat-level (debris-id uint))
  (match (map-get? debris-registry debris-id)
    debris-data (get threat-level debris-data)
    u0
  )
)

(define-private (is-high-threat (debris-id uint))
  (match (map-get? debris-registry debris-id)
    debris-data (>= (get threat-level debris-data) u7)
    false
  )
)

(define-read-only (get-debris-age (debris-id uint))
  (match (map-get? debris-registry debris-id)
    debris-data (some (- stacks-block-height (get timestamp debris-data)))
    none))

(define-read-only (calculate-collision-risk (debris-id-1 uint) (debris-id-2 uint))
  (let ((debris-1 (unwrap! (map-get? debris-registry debris-id-1) u0))
        (debris-2 (unwrap! (map-get? debris-registry debris-id-2) u0)))
    (let ((dx (- (get x-coordinate debris-1) (get x-coordinate debris-2)))
          (dy (- (get y-coordinate debris-1) (get y-coordinate debris-2)))
          (dz (- (get z-coordinate debris-1) (get z-coordinate debris-2)))
          (dvx (- (get velocity-x debris-1) (get velocity-x debris-2)))
          (dvy (- (get velocity-y debris-1) (get velocity-y debris-2)))
          (dvz (- (get velocity-z debris-1) (get velocity-z debris-2))))
      (let ((distance-squared (to-uint (+ (* dx dx) (* dy dy) (* dz dz))))
            (velocity-squared (to-uint (+ (* dvx dvx) (* dvy dvy) (* dvz dvz)))))
        (if (> distance-squared u0)
          (/ velocity-squared distance-squared)
          u999999999
        )
      )
    )
  )
)

(define-public (transfer-debris-ownership (debris-id uint) (new-owner principal))
  (let ((debris-data (unwrap! (map-get? debris-registry debris-id) ERR_DEBRIS_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get verified-by debris-data)) ERR_UNAUTHORIZED)
    (asserts! (not (get is-cleaned debris-data)) ERR_DEBRIS_ALREADY_CLEANED)
    (map-set debris-registry debris-id
      (merge debris-data {
        verified-by: new-owner,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (register-debris-fragment
  (parent-id uint)
  (object-name (string-ascii 64))
  (x-coord int)
  (y-coord int)
  (z-coord int)
  (vel-x int)
  (vel-y int)
  (vel-z int)
  (size-cat uint)
  (threat uint))
  (let ((telescope-authorized (default-to false (map-get? authorized-telescopes tx-sender)))
        (debris-id (+ (var-get debris-counter) u1))
        (parent-data (unwrap! (map-get? debris-registry parent-id) ERR_DEBRIS_NOT_FOUND)))
    (asserts! telescope-authorized ERR_TELESCOPE_NOT_AUTHORIZED)
    (asserts! (and (>= size-cat u1) (<= size-cat u5)) ERR_INVALID_COORDINATES)
    (asserts! (and (>= threat u1) (<= threat u10)) ERR_INVALID_COORDINATES)
    (asserts! (not (get is-cleaned parent-data)) ERR_DEBRIS_ALREADY_CLEANED)
    (map-set debris-registry debris-id
      {
        id: debris-id,
        object-name: object-name,
        x-coordinate: x-coord,
        y-coordinate: y-coord,
        z-coordinate: z-coord,
        velocity-x: vel-x,
        velocity-y: vel-y,
        velocity-z: vel-z,
        size-category: size-cat,
        threat-level: threat,
        verified-by: tx-sender,
        timestamp: stacks-block-height,
        is-cleaned: false,
        last-updated: stacks-block-height
      }
    )
    (var-set debris-counter debris-id)
    (map-set telescope-rewards tx-sender (+ (default-to u0 (map-get? telescope-rewards tx-sender)) u10))
    (let ((current-relationship (default-to {parent-id: none, fragments: (list)} (map-get? debris-relationships parent-id))))
      (map-set debris-relationships parent-id
        (merge current-relationship {
          fragments: (unwrap! (as-max-len? (append (get fragments current-relationship) debris-id) u10) ERR_INVALID_COORDINATES)
        })
      )
    )
    (map-set debris-relationships debris-id {parent-id: (some parent-id), fragments: (list)})
    (if (>= threat u7)
      (begin
        (map-set debris-alerts debris-id (list tx-sender))
        (print {event: "high-threat-debris", debris-id: debris-id, threat-level: threat})
        true
      )
      true
    )
    (ok debris-id)
  )
)

(define-read-only (get-debris-parent (debris-id uint))
  (match (map-get? debris-relationships debris-id)
    relationship (get parent-id relationship)
    none
  )
)

(define-read-only (get-debris-fragments (debris-id uint))
  (match (map-get? debris-relationships debris-id)
    relationship (get fragments relationship)
    (list)
  )
)
