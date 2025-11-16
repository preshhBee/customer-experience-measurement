(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-SURVEY (err u101))
(define-constant ERR-INVALID-RESPONSE (err u102))
(define-constant ERR-SURVEY-CLOSED (err u103))

(define-map surveys
  { survey-id: uint }
  { title: (string-utf8 256), status: uint, total-responses: uint }
)

(define-map survey-questions
  { survey-id: uint, question-index: uint }
  { question-text: (string-utf8 512), question-type: uint }
)

(define-map survey-responses
  { survey-id: uint, respondent: principal }
  { response-data: (buff 256), sentiment-score: uint }
)

(define-map sentiment-analysis
  { survey-id: uint }
  { avg-sentiment: uint, total-analyzed: uint }
)

(define-data-var survey-counter uint u0)
(define-data-var global-response-count uint u0)

(define-public (create-survey (survey-id uint) (title (string-utf8 256)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-SURVEY)
    (ok (map-set surveys
      { survey-id: survey-id }
      { title: title, status: u1, total-responses: u0 }
    ))
  )
)

(define-public (add-question (survey-id uint) (question-index uint) (question-text (string-utf8 512)) (question-type uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> (len question-text) u0) ERR-INVALID-SURVEY)
    (ok (map-set survey-questions
      { survey-id: survey-id, question-index: question-index }
      { question-text: question-text, question-type: question-type }
    ))
  )
)

(define-public (submit-response (survey-id uint) (response-data (buff 256)) (sentiment-score uint))
  (begin
    (asserts! (< sentiment-score u101) ERR-INVALID-RESPONSE)
    (map-set survey-responses
      { survey-id: survey-id, respondent: tx-sender }
      { response-data: response-data, sentiment-score: sentiment-score }
    )
    (var-set global-response-count (+ (var-get global-response-count) u1))
    (ok u1)
  )
)

(define-public (close-survey (survey-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (if (is-some (map-get? surveys { survey-id: survey-id }))
      (begin
        (map-set surveys
          { survey-id: survey-id }
          { title: (get title (unwrap! (map-get? surveys { survey-id: survey-id }) ERR-SURVEY-CLOSED)), status: u0, total-responses: (get total-responses (unwrap! (map-get? surveys { survey-id: survey-id }) ERR-SURVEY-CLOSED)) }
        )
        (ok u1)
      )
      ERR-SURVEY-CLOSED
    )
  )
)

(define-public (record-sentiment-analysis (survey-id uint) (avg-sentiment uint) (total-analyzed uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= avg-sentiment u100) ERR-INVALID-RESPONSE)
    (ok (map-set sentiment-analysis
      { survey-id: survey-id }
      { avg-sentiment: avg-sentiment, total-analyzed: total-analyzed }
    ))
  )
)

(define-read-only (get-survey (survey-id uint))
  (map-get? surveys { survey-id: survey-id })
)

(define-read-only (get-question (survey-id uint) (question-index uint))
  (map-get? survey-questions { survey-id: survey-id, question-index: question-index })
)

(define-read-only (get-response (survey-id uint) (respondent principal))
  (map-get? survey-responses { survey-id: survey-id, respondent: respondent })
)

(define-read-only (get-sentiment-data (survey-id uint))
  (map-get? sentiment-analysis { survey-id: survey-id })
)

(define-read-only (get-total-responses)
  (var-get global-response-count)
)

