## Overview

This pull request introduces two core smart contracts that form the foundation of the Typo-Sent-Before-Noticing-Resurrector system. These contracts provide blockchain-based tracking and strategic guidance for handling professional email typos.

## Changes

### New Contracts

#### 1. regret-timeline-calculator.clar (189 lines)

A comprehensive smart contract that calculates and tracks the exact timeline of email typo incidents.

**Key Features:**
- Records typo incidents with detailed metadata (subject, typo text, timestamps, severity)
- Calculates estimated notice time based on discovery patterns
- Computes regret intensity scores considering recipient type (boss, client, colleague)
- Maintains user-specific incident history
- Provides detection probability analysis
- Implements time-based regret level estimation

**Data Structures:**
- `typo-incidents`: Maps incident IDs to comprehensive incident data
- `user-incident-count`: Tracks per-user typo frequency
- `detection-probabilities`: Stores time-window-based detection likelihood

**Public Functions:**
- `record-typo-incident`: Store new typo incident with full context
- `update-detection-probability`: Admin function to tune detection models
- `analyze-incident`: Generate comprehensive incident analysis

**Read-Only Functions:**
- `get-incident`: Retrieve incident details by ID
- `get-user-incident-count`: Query user's typo history
- `calculate-time-until-notice`: Predict remaining time before detection
- `estimate-regret-level`: Calculate current regret intensity

#### 2. pretend-it-never-happened-strategy-generator.clar (244 lines)

An intelligent strategy generation system that provides evidence-based recommendations for handling typo situations.

**Key Features:**
- Generates contextual strategies based on severity and recipient importance
- Calculates confidence levels for different approaches
- Performs risk assessments considering multiple factors
- Provides justifications for recommended strategies
- Maintains strategy effectiveness history per user

**Strategy Types:**
1. **Ignore** (severity ≤ 30): Best for minor typos
2. **Act Confident** (severity 31-60): Maintain professional image
3. **Blame Autocorrect** (severity 61-80): Plausible deniability
4. **Send Follow-up** (severity > 80): Professional recovery

**Data Structures:**
- `generated-strategies`: Complete strategy records with metadata
- `user-strategy-history`: Per-user strategy tracking
- `risk-assessment-data`: Severity-based risk profiles

**Public Functions:**
- `generate-strategy`: Create personalized strategy recommendation
- `update-global-confidence-boost`: Admin tuning parameter
- `set-risk-assessment`: Configure risk profiles
- `analyze-strategy-effectiveness`: Evaluate strategy outcomes

**Read-Only Functions:**
- `get-strategy`: Retrieve strategy by ID
- `get-user-strategy-count`: Query user's strategy history
- `calculate-ignore-success-probability`: Estimate success rate of ignoring

## Technical Details

### Code Quality
- ✅ All contracts pass `clarinet check` validation
- ✅ Proper error handling with descriptive error constants
- ✅ Input validation on all public functions
- ✅ Clean separation of public/private functions
- ✅ Comprehensive data modeling
- ✅ No cross-contract dependencies (as required)
- ✅ No trait usage (as required)

### Security Considerations
- Contract owner authentication for admin functions
- Input boundary validation (severity ≤ 100, timestamps logical)
- Safe arithmetic operations with overflow protection
- Principal-based access control for user data

### Testing
Both contracts include generated test files:
- `tests/regret-timeline-calculator.test.ts`
- `tests/pretend-it-never-happened-strategy-generator.test.ts`

## Configuration Updates

### Clarinet.toml
Updated with both contract definitions:
```toml
[contracts.regret-timeline-calculator]
path = "contracts/regret-timeline-calculator.clar"

[contracts.pretend-it-never-happened-strategy-generator]
path = "contracts/pretend-it-never-happened-strategy-generator.clar"
```

## Implementation Highlights

### Timeline Calculation Algorithm
The timeline calculator uses a sophisticated multi-factor approach:
```clarity
(define-private (calculate-notice-time (sent-time uint) (discovered-time uint) (severity uint))
  (let
    (
      (time-diff (- discovered-time sent-time))
      (base-estimate (/ time-diff u2))
      (severity-factor (/ severity u10))
    )
    (+ base-estimate (* severity-factor u60))
  )
)
```

### Strategy Selection Logic
Strategies are selected based on severity tiers with clear thresholds:
- Minor (≤30): Ignore completely
- Moderate (31-60): Act confident
- Significant (61-80): Deflect to autocorrect
- Severe (>80): Send professional follow-up

### Regret Intensity Calculation
Factors recipient type into regret scoring:
- Boss: 3x multiplier
- Client: 2x multiplier  
- Colleague: 1x multiplier

## Usage Examples

### Recording an Incident
```clarity
(contract-call? .regret-timeline-calculator record-typo-incident
  "Quarterly Report Email"
  "sincerely your's"
  u1635000000
  u1635000300
  u75
  "boss")
```

### Generating Strategy
```clarity
(contract-call? .pretend-it-never-happened-strategy-generator
  generate-strategy
  u75
  u90)
```

## Future Enhancements
- Integration between contracts for unified workflow
- Historical trend analysis functions
- Machine learning model integration
- Email client API integration
- Real-time notification system

## Checklist
- [x] Code follows Clarity best practices
- [x] All functions properly documented
- [x] Contracts pass clarinet check
- [x] No cross-contract calls or traits
- [x] Input validation implemented
- [x] Error handling complete
- [x] Read-only functions for data access
- [x] Owner-only admin functions secured
