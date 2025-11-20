(define-data-var system-controller principal tx-sender)
(define-data-var tuning-counter uint u0)

(define-map system-metrics
  { metric-id: uint }
  {
    system-id: principal,
    baseline-efficiency: uint,
    current-efficiency: uint,
    peak-demand-kw: uint,
    avg-demand-kw: uint,
    timestamp: uint
  }
)

(define-map optimization-algorithms
  { algorithm-id: uint }
  {
    system-id: principal,
    algorithm-type: (string-ascii 50),
    optimization-level: uint,
    estimated-savings: uint,
    status: (string-ascii 20),
    applied-date: uint
  }
)

(define-map energy-savings
  { savings-id: uint }
  {
    algorithm-id: uint,
    weekly-savings-kwh: uint,
    monthly-savings-kwh: uint,
    annual-savings-est: uint,
    cost-savings-usd: uint,
    verification-status: (string-ascii 20)
  }
)

(define-public (record-system-metrics (system-id principal) (baseline uint) (current uint) (peak-kw uint) (avg-kw uint) (time uint))
  (let
    ((metric-id (var-get tuning-counter)))
    (map-set system-metrics
      { metric-id: metric-id }
      {
        system-id: system-id,
        baseline-efficiency: baseline,
        current-efficiency: current,
        peak-demand-kw: peak-kw,
        avg-demand-kw: avg-kw,
        timestamp: time
      }
    )
    (var-set tuning-counter (+ metric-id u1))
    (ok metric-id)
  )
)

(define-public (apply-optimization (system-id principal) (algo-type (string-ascii 50)) (opt-level uint) (est-savings uint) (app-timestamp uint))
  (let
    ((algorithm-id (var-get tuning-counter)))
    (map-set optimization-algorithms
      { algorithm-id: algorithm-id }
      {
        system-id: system-id,
        algorithm-type: algo-type,
        optimization-level: opt-level,
        estimated-savings: est-savings,
        status: "applied",
        applied-date: app-timestamp
      }
    )
    (var-set tuning-counter (+ algorithm-id u1))
    (ok algorithm-id)
  )
)

(define-public (verify-energy-savings (algo-id uint) (weekly-kwh uint) (monthly-kwh uint) (annual-est uint) (cost-usd uint))
  (let
    ((savings-id (var-get tuning-counter)))
    (map-set energy-savings
      { savings-id: savings-id }
      {
        algorithm-id: algo-id,
        weekly-savings-kwh: weekly-kwh,
        monthly-savings-kwh: monthly-kwh,
        annual-savings-est: annual-est,
        cost-savings-usd: cost-usd,
        verification-status: "verified"
      }
    )
    (var-set tuning-counter (+ savings-id u1))
    (ok savings-id)
  )
)

(define-read-only (get-system-metrics (metric-id uint))
  (map-get? system-metrics { metric-id: metric-id })
)

(define-read-only (get-optimization (algorithm-id uint))
  (map-get? optimization-algorithms { algorithm-id: algorithm-id })
)

(define-read-only (get-savings-verification (savings-id uint))
  (map-get? energy-savings { savings-id: savings-id })
)

