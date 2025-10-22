;; title: TwinTech
;; version: 1.0.0
;; summary: Industrial metaverse tracker for IoT integration and digital twin technology
;; description: This contract manages digital twins (virtual replicas) of IoT devices,
;;              tracks simulations, and enables virtual-physical integration in the industrial metaverse

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-parameters (err u104))
(define-constant err-twin-inactive (err u105))

;; data vars
;;
(define-data-var twin-id-nonce uint u0)
(define-data-var simulation-id-nonce uint u0)

;; data maps
;;

;; Digital Twin Registry - Maps twin ID to twin data
(define-map digital-twins
  { twin-id: uint }
  {
    owner: principal,
    device-id: (string-ascii 64),
    device-type: (string-ascii 32),
    metadata-uri: (string-ascii 256),
    created-at: uint,
    last-updated: uint,
    is-active: bool
  }
)

;; IoT Device Data - Real-time sensor data from physical devices
(define-map iot-data
  { twin-id: uint }
  {
    temperature: int,
    humidity: uint,
    pressure: uint,
    status: (string-ascii 32),
    timestamp: uint
  }
)

;; Simulation Records - Virtual simulations run on digital twins
(define-map simulations
  { simulation-id: uint }
  {
    twin-id: uint,
    simulation-type: (string-ascii 32),
    parameters: (string-ascii 256),
    result: (string-ascii 256),
    started-at: uint,
    completed-at: uint,
    initiator: principal
  }
)

;; Twin ownership lookup
(define-map owner-twins
  { owner: principal, twin-id: uint }
  { registered: bool }
)

;; public functions
;;

;; Register a new digital twin for an IoT device
(define-public (register-digital-twin (device-id (string-ascii 64))
                                       (device-type (string-ascii 32))
                                       (metadata-uri (string-ascii 256)))
  (let
    (
      (new-twin-id (+ (var-get twin-id-nonce) u1))
    )
    ;; Validate inputs
    (asserts! (> (len device-id) u0) err-invalid-parameters)
    (asserts! (> (len device-type) u0) err-invalid-parameters)

    ;; Create the digital twin
    (map-set digital-twins
      { twin-id: new-twin-id }
      {
        owner: tx-sender,
        device-id: device-id,
        device-type: device-type,
        metadata-uri: metadata-uri,
        created-at: block-height,
        last-updated: block-height,
        is-active: true
      }
    )

    ;; Register ownership
    (map-set owner-twins
      { owner: tx-sender, twin-id: new-twin-id }
      { registered: true }
    )

    ;; Increment nonce
    (var-set twin-id-nonce new-twin-id)

    (ok new-twin-id)
  )
)

;; Update IoT sensor data for a digital twin
(define-public (update-iot-data (twin-id uint)
                                 (temperature int)
                                 (humidity uint)
                                 (pressure uint)
                                 (status (string-ascii 32)))
  (let
    (
      (twin (unwrap! (map-get? digital-twins { twin-id: twin-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner twin)) err-unauthorized)
    ;; Verify twin is active
    (asserts! (get is-active twin) err-twin-inactive)

    ;; Update IoT data
    (map-set iot-data
      { twin-id: twin-id }
      {
        temperature: temperature,
        humidity: humidity,
        pressure: pressure,
        status: status,
        timestamp: block-height
      }
    )

    ;; Update twin's last-updated timestamp
    (map-set digital-twins
      { twin-id: twin-id }
      (merge twin { last-updated: block-height })
    )

    (ok true)
  )
)

;; Run a simulation on a digital twin
(define-public (run-simulation (twin-id uint)
                               (simulation-type (string-ascii 32))
                               (parameters (string-ascii 256))
                               (result (string-ascii 256)))
  (let
    (
      (twin (unwrap! (map-get? digital-twins { twin-id: twin-id }) err-not-found))
      (new-simulation-id (+ (var-get simulation-id-nonce) u1))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner twin)) err-unauthorized)
    ;; Verify twin is active
    (asserts! (get is-active twin) err-twin-inactive)
    ;; Validate inputs
    (asserts! (> (len simulation-type) u0) err-invalid-parameters)

    ;; Record simulation
    (map-set simulations
      { simulation-id: new-simulation-id }
      {
        twin-id: twin-id,
        simulation-type: simulation-type,
        parameters: parameters,
        result: result,
        started-at: block-height,
        completed-at: block-height,
        initiator: tx-sender
      }
    )

    ;; Increment nonce
    (var-set simulation-id-nonce new-simulation-id)

    (ok new-simulation-id)
  )
)

;; Update digital twin metadata
(define-public (update-twin-metadata (twin-id uint)
                                      (metadata-uri (string-ascii 256)))
  (let
    (
      (twin (unwrap! (map-get? digital-twins { twin-id: twin-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner twin)) err-unauthorized)

    ;; Update metadata
    (map-set digital-twins
      { twin-id: twin-id }
      (merge twin {
        metadata-uri: metadata-uri,
        last-updated: block-height
      })
    )

    (ok true)
  )
)

;; Activate or deactivate a digital twin
(define-public (set-twin-status (twin-id uint) (is-active bool))
  (let
    (
      (twin (unwrap! (map-get? digital-twins { twin-id: twin-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner twin)) err-unauthorized)

    ;; Update status
    (map-set digital-twins
      { twin-id: twin-id }
      (merge twin {
        is-active: is-active,
        last-updated: block-height
      })
    )

    (ok true)
  )
)

;; Transfer ownership of a digital twin
(define-public (transfer-twin (twin-id uint) (new-owner principal))
  (let
    (
      (twin (unwrap! (map-get? digital-twins { twin-id: twin-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner twin)) err-unauthorized)
    ;; Validate new owner
    (asserts! (not (is-eq new-owner tx-sender)) err-invalid-parameters)

    ;; Remove old ownership mapping
    (map-delete owner-twins { owner: tx-sender, twin-id: twin-id })

    ;; Update twin owner
    (map-set digital-twins
      { twin-id: twin-id }
      (merge twin {
        owner: new-owner,
        last-updated: block-height
      })
    )

    ;; Add new ownership mapping
    (map-set owner-twins
      { owner: new-owner, twin-id: twin-id }
      { registered: true }
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get digital twin information
(define-read-only (get-digital-twin (twin-id uint))
  (ok (map-get? digital-twins { twin-id: twin-id }))
)

;; Get IoT data for a digital twin
(define-read-only (get-iot-data (twin-id uint))
  (ok (map-get? iot-data { twin-id: twin-id }))
)

;; Get simulation details
(define-read-only (get-simulation (simulation-id uint))
  (ok (map-get? simulations { simulation-id: simulation-id }))
)

;; Check if an address owns a specific twin
(define-read-only (is-twin-owner (owner principal) (twin-id uint))
  (ok (default-to false
    (get registered (map-get? owner-twins { owner: owner, twin-id: twin-id }))
  ))
)

;; Get current twin ID nonce (total twins created)
(define-read-only (get-total-twins)
  (ok (var-get twin-id-nonce))
)

;; Get current simulation ID nonce (total simulations run)
(define-read-only (get-total-simulations)
  (ok (var-get simulation-id-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;
