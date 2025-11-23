;; title: ClothFlow
;; version: 1.0.0
;; summary: Textile batch tracking with SFT tokens for manufacturing transparency
;; description: Mints semi-fungible tokens representing textile batches, offering on-chain
;; transparency for manufacturing and sustainable sourcing practices.

;; traits
;;

;; token definitions
;; Define a semi-fungible token for textile batches
(define-non-fungible-token textile-batch uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-quantity (err u104))

;; data vars
;;
(define-data-var last-batch-id uint u0)

;; data maps
;;
;; Store textile batch information
(define-map textile-batches
    uint
    {
        material-type: (string-ascii 50),
        quantity: uint,
        origin: (string-ascii 100),
        manufacturer: principal,
        certification: (string-ascii 50),
        timestamp: uint,
        sustainability-score: uint,
        is-organic: bool
    }
)

;; Track batch ownership
(define-map batch-owners
    uint
    principal
)

;; Store manufacturing records for each batch
(define-map manufacturing-records
    uint
    {
        production-date: uint,
        facility-id: (string-ascii 50),
        process-steps: (string-ascii 200),
        quality-check: bool
    }
)

;; Track supply chain transfers
(define-map transfer-history
    { batch-id: uint, transfer-index: uint }
    {
        from: principal,
        to: principal,
        timestamp: uint,
        location: (string-ascii 100)
    }
)

;; Count transfers per batch
(define-map transfer-counts
    uint
    uint
)

;; public functions
;;

;; Mint a new textile batch token
(define-public (mint-batch
    (material-type (string-ascii 50))
    (quantity uint)
    (origin (string-ascii 100))
    (certification (string-ascii 50))
    (sustainability-score uint)
    (is-organic bool))
    (let
        (
            (new-batch-id (+ (var-get last-batch-id) u1))
        )
        ;; Validate inputs
        (asserts! (> quantity u0) err-invalid-quantity)
        (asserts! (<= sustainability-score u100) (err u105))

        ;; Mint the NFT
        (try! (nft-mint? textile-batch new-batch-id tx-sender))

        ;; Store batch information
        (map-set textile-batches new-batch-id {
            material-type: material-type,
            quantity: quantity,
            origin: origin,
            manufacturer: tx-sender,
            certification: certification,
            timestamp: stacks-block-height,
            sustainability-score: sustainability-score,
            is-organic: is-organic
        })

        ;; Set owner
        (map-set batch-owners new-batch-id tx-sender)

        ;; Initialize transfer count
        (map-set transfer-counts new-batch-id u0)

        ;; Update last batch ID
        (var-set last-batch-id new-batch-id)

        (ok new-batch-id)
    )
)

;; Add manufacturing record to a batch
(define-public (add-manufacturing-record
    (batch-id uint)
    (production-date uint)
    (facility-id (string-ascii 50))
    (process-steps (string-ascii 200))
    (quality-check bool))
    (let
        (
            (batch-owner (unwrap! (map-get? batch-owners batch-id) err-not-found))
        )
        ;; Only batch owner can add manufacturing records
        (asserts! (is-eq tx-sender batch-owner) err-unauthorized)

        ;; Store manufacturing record
        (map-set manufacturing-records batch-id {
            production-date: production-date,
            facility-id: facility-id,
            process-steps: process-steps,
            quality-check: quality-check
        })

        (ok true)
    )
)

;; Transfer batch ownership and record in supply chain
(define-public (transfer-batch
    (batch-id uint)
    (recipient principal)
    (location (string-ascii 100)))
    (let
        (
            (current-owner (unwrap! (map-get? batch-owners batch-id) err-not-found))
            (transfer-count (default-to u0 (map-get? transfer-counts batch-id)))
        )
        ;; Verify sender is the current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Transfer the NFT
        (try! (nft-transfer? textile-batch batch-id tx-sender recipient))

        ;; Update owner
        (map-set batch-owners batch-id recipient)

        ;; Record transfer in history
        (map-set transfer-history
            { batch-id: batch-id, transfer-index: transfer-count }
            {
                from: tx-sender,
                to: recipient,
                timestamp: stacks-block-height,
                location: location
            }
        )

        ;; Increment transfer count
        (map-set transfer-counts batch-id (+ transfer-count u1))

        (ok true)
    )
)

;; Update sustainability score (only by contract owner for verification purposes)
(define-public (update-sustainability-score
    (batch-id uint)
    (new-score uint))
    (let
        (
            (batch-info (unwrap! (map-get? textile-batches batch-id) err-not-found))
        )
        ;; Only contract owner can update scores (verification authority)
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-score u100) (err u105))

        ;; Update the batch info with new score
        (map-set textile-batches batch-id
            (merge batch-info { sustainability-score: new-score })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get batch information
(define-read-only (get-batch-info (batch-id uint))
    (map-get? textile-batches batch-id)
)

;; Get batch owner
(define-read-only (get-batch-owner (batch-id uint))
    (map-get? batch-owners batch-id)
)

;; Get manufacturing record
(define-read-only (get-manufacturing-record (batch-id uint))
    (map-get? manufacturing-records batch-id)
)

;; Get transfer history for a specific transfer
(define-read-only (get-transfer-record (batch-id uint) (transfer-index uint))
    (map-get? transfer-history { batch-id: batch-id, transfer-index: transfer-index })
)

;; Get total number of transfers for a batch
(define-read-only (get-transfer-count (batch-id uint))
    (default-to u0 (map-get? transfer-counts batch-id))
)

;; Get the last minted batch ID
(define-read-only (get-last-batch-id)
    (ok (var-get last-batch-id))
)

;; Get the NFT owner
(define-read-only (get-owner (batch-id uint))
    (ok (nft-get-owner? textile-batch batch-id))
)

;; Verify if a batch is certified organic
(define-read-only (is-batch-organic (batch-id uint))
    (match (map-get? textile-batches batch-id)
        batch-info (ok (get is-organic batch-info))
        err-not-found
    )
)

;; Get sustainability score for a batch
(define-read-only (get-sustainability-score (batch-id uint))
    (match (map-get? textile-batches batch-id)
        batch-info (ok (get sustainability-score batch-info))
        err-not-found
    )
)

;; private functions
;;
