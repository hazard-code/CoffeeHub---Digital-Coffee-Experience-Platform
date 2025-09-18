;; CoffeeHub - Digital Coffee Experience Platform
;; A blockchain-based platform for coffee reviews, brewing logs,
;; and cafe discovery rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "CoffeeHub Bean Token")
(define-constant token-symbol "CBT")
(define-constant token-decimals u6)
(define-constant token-max-supply u30000000000) ;; 30k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-review u2000000) ;; 2 CBT
(define-constant reward-brew u1000000) ;; 1 CBT
(define-constant reward-milestone u6000000) ;; 6 CBT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-coffee-id uint u1)
(define-data-var next-brew-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Coffee enthusiast profiles
(define-map coffee-profiles
  principal
  {
    username: (string-ascii 24),
    brew-method: (string-ascii 12), ;; "espresso", "pour-over", "french-press", "cold-brew"
    reviews-count: uint,
    brews-logged: uint,
    enthusiast-level: uint, ;; 1-5
    join-date: uint
  }
)

;; Coffee bean registry
(define-map coffee-beans
  uint
  {
    bean-name: (string-ascii 48),
    origin-country: (string-ascii 24),
    roast-level: (string-ascii 8), ;; "light", "medium", "dark"
    flavor-notes: (string-ascii 64),
    submitter: principal,
    average-rating: uint,
    review-count: uint
  }
)

;; Coffee reviews
(define-map coffee-reviews
  { coffee-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    review-text: (string-ascii 128),
    brewing-method: (string-ascii 12),
    review-date: uint
  }
)

;; Brewing logs
(define-map brewing-logs
  uint
  {
    brewer: principal,
    coffee-id: uint,
    grind-size: (string-ascii 8), ;; "coarse", "medium", "fine"
    water-temp: uint, ;; celsius
    brew-time: uint, ;; seconds
    taste-rating: uint, ;; 1-10
    brew-date: uint
  }
)

;; Coffee milestones
(define-map coffee-milestones
  { enthusiast: principal, milestone: (string-ascii 12) }
  {
    achievement-date: uint,
    milestone-value: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (enthusiast principal))
  (match (map-get? coffee-profiles enthusiast)
    profile profile
    {
      username: "",
      brew-method: "espresso",
      reviews-count: u0,
      brews-logged: u0,
      enthusiast-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add coffee bean
(define-public (add-coffee-bean (bean-name (string-ascii 48)) (origin-country (string-ascii 24)) (roast-level (string-ascii 8)) (flavor-notes (string-ascii 64)))
  (let (
    (coffee-id (var-get next-coffee-id))
  )
    (asserts! (> (len bean-name) u0) err-invalid-input)
    (asserts! (> (len origin-country) u0) err-invalid-input)
    
    (map-set coffee-beans coffee-id {
      bean-name: bean-name,
      origin-country: origin-country,
      roast-level: roast-level,
      flavor-notes: flavor-notes,
      submitter: tx-sender,
      average-rating: u0,
      review-count: u0
    })
    
    (var-set next-coffee-id (+ coffee-id u1))
    (print {action: "coffee-bean-added", coffee-id: coffee-id, submitter: tx-sender})
    (ok coffee-id)
  )
)

;; Write coffee review
(define-public (write-review (coffee-id uint) (rating uint) (review-text (string-ascii 128)) (brewing-method (string-ascii 12)))
  (let (
    (coffee (unwrap! (map-get? coffee-beans coffee-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (is-none (map-get? coffee-reviews {coffee-id: coffee-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set coffee-reviews {coffee-id: coffee-id, reviewer: tx-sender} {
      rating: rating,
      review-text: review-text,
      brewing-method: brewing-method,
      review-date: stacks-block-height
    })
    
    ;; Update coffee average rating
    (let (
      (new-review-count (+ (get review-count coffee) u1))
      (new-average (/ (+ (* (get average-rating coffee) (get review-count coffee)) rating) new-review-count))
    )
      (map-set coffee-beans coffee-id
        (merge coffee {
          average-rating: new-average,
          review-count: new-review-count
        })
      )
    )
    
    ;; Update profile
    (map-set coffee-profiles tx-sender
      (merge profile {reviews-count: (+ (get reviews-count profile) u1)})
    )
    
    ;; Award review tokens
    (try! (mint-tokens tx-sender reward-review))
    
    (print {action: "review-written", coffee-id: coffee-id, reviewer: tx-sender})
    (ok true)
  )
)

;; Log brewing session
(define-public (log-brew (coffee-id uint) (grind-size (string-ascii 8)) (water-temp uint) (brew-time uint) (taste-rating uint))
  (let (
    (brew-id (var-get next-brew-id))
    (coffee (unwrap! (map-get? coffee-beans coffee-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= water-temp u70) (<= water-temp u100)) err-invalid-input)
    (asserts! (> brew-time u0) err-invalid-input)
    (asserts! (and (>= taste-rating u1) (<= taste-rating u10)) err-invalid-input)
    
    (map-set brewing-logs brew-id {
      brewer: tx-sender,
      coffee-id: coffee-id,
      grind-size: grind-size,
      water-temp: water-temp,
      brew-time: brew-time,
      taste-rating: taste-rating,
      brew-date: stacks-block-height
    })
    
    ;; Update profile
    (map-set coffee-profiles tx-sender
      (merge profile {
        brews-logged: (+ (get brews-logged profile) u1),
        enthusiast-level: (+ (get enthusiast-level profile) (/ taste-rating u20))
      })
    )
    
    ;; Award brewing tokens
    (try! (mint-tokens tx-sender reward-brew))
    
    (var-set next-brew-id (+ brew-id u1))
    (print {action: "brew-logged", brew-id: brew-id, brewer: tx-sender})
    (ok brew-id)
  )
)

;; Claim milestone
(define-public (claim-milestone (milestone (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? coffee-milestones {enthusiast: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "reviewer-10") (>= (get reviews-count profile) u10)
        (if (is-eq milestone "brewer-25") (>= (get brews-logged profile) u25)
        false)))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set coffee-milestones {enthusiast: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        milestone-value: (+ (get reviews-count profile) (get brews-logged profile))
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", enthusiast: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set coffee-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", enthusiast: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-coffee-profile (enthusiast principal))
  (map-get? coffee-profiles enthusiast)
)

(define-read-only (get-coffee-bean (coffee-id uint))
  (map-get? coffee-beans coffee-id)
)

(define-read-only (get-review (coffee-id uint) (reviewer principal))
  (map-get? coffee-reviews {coffee-id: coffee-id, reviewer: reviewer})
)

(define-read-only (get-brewing-log (brew-id uint))
  (map-get? brewing-logs brew-id)
)

(define-read-only (get-milestone (enthusiast principal) (milestone (string-ascii 12)))
  (map-get? coffee-milestones {enthusiast: enthusiast, milestone: milestone})
)