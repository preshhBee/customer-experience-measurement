# Customer Experience Measurement

Blockchain solution designed to implement comprehensive feedback and sentiment analysis capabilities for customer experience measurement platforms. The smart contract handles survey creation, distributed response collection, and automated sentiment scoring with immutable audit trails.

## Capabilities

1. **Survey Management**: Create and manage surveys with full lifecycle control including creation and closure
2. **Dynamic Questioning**: Add multiple questions with type classification to surveys
3. **Response Collection**: Allow participants to submit feedback with sentiment scores
4. **Sentiment Analysis**: Record aggregated sentiment metrics and track analysis trends
5. **Data Integrity**: Maintain tamper-proof records of all feedback submissions

## Technical Architecture

Implements distributed survey infrastructure using Clarity maps with composite keys for survey-to-question relationships and respondent tracking. The contract validates sentiment scores within 0-100 range and enforces owner authorization for administrative operations. Response storage preserves individual feedback data while enabling aggregate sentiment calculation.
