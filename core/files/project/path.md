# Path

From an idea to something people use, in nine stages. A stage ends when its exit is met. A stage left out on purpose says so here with its reason, so nobody reads the gap as an oversight.

## Where {{PROJECT_NAME}} stands

**Profile:** <private, public or paid>. Private: the owner or one known person uses it. Public: strangers use it. Paid: strangers pay for it.

| # | Stage | State | Evidence, or why it is skipped |
|---|---|---|---|
| 1 | Market | <open, done or skipped> | <file or reason> |
| 2 | Job and problem | <open, done or skipped> | <file or reason> |
| 3 | Options | <open, done or skipped> | <file or reason> |
| 4 | Prototype | <open, done or skipped> | <file or reason> |
| 5 | Design | <open, done or skipped> | <file or reason> |
| 6 | Build setup | <open, done or skipped> | <file or reason> |
| 7 | Build and test | <open, done or skipped> | <file or reason> |
| 8 | Launch readiness | <open, done or skipped> | <file or reason> |
| 9 | Publish and after | <open, done or skipped> | <file or reason> |

An existing project marks what it has already done and starts at the first open stage. A stage reopens when a later one proves it wrong.

## What each profile skips

| Stage | Private | Public | Paid |
|---|---|---|---|
| 1. Market | skip | do | do |
| 2. Job and problem | one review date in place of kill lines | do | do |
| 3. Options | skip when it replaces one known product | do | do |
| 4. Prototype | the one user tries it | do | do |
| 5. Design | do it small | do | do |
| 6. Build setup | do | do | do |
| 7. Build and test | do | do | do |
| 8. Launch readiness | keep privacy, skip the rest | skip payments | do |
| 9. Publish and after | hand it over, keep the review date | do | do |

A private project has no market, testers or prototype file. What its one user said and did goes in `project/decisions.md`, and its review date stands wherever a stage below says kill line.

## The stages

### 1. Market

- **Questions:** who has the problem, how many of them, what do they use today, who leads?
- **Steps:** take the leaders apart (first use, screens, prices, one- and two-star reviews); size the demand with a source and a date per number; name three alternatives, doing nothing included.
- **Output:** `project/market.md`, dated before the first code.
- **Exit:** the three alternatives, and one reason this can win. A number that misses its bar gets a written decision before anyone builds.

### 2. Job and problem

- **Questions:** what do people hire this for, and when did one of them last pay, switch or complain?
- **Steps:** the job in one sentence; the riskiest belief with its kill line; people who will try the first build.
- **Output:** the beliefs and kill lines in `project/brief.md`, and `project/testers.md`.
- **Exit:** every kill line has a calendar date, and the testers have said yes.

### 3. Options

- **Questions:** which two or three ways could solve it, what does each cost, which one would you bet on?
- **Steps:** where it must run and how often it is opened, before any form is recommended; the options with their costs; one challenge of the chosen one. A rule the product calculates by is challenged as text before anyone builds it.
- **Output:** a row in `project/decisions.md`.
- **Exit:** one option chosen, with the strongest counter beside it.

### 4. Prototype

- **Questions:** do real people reach the result, and do they want it again?
- **Steps:** the screens or steps listed; a version that can be tapped through or run on invented data; simulated users first, then three to five real ones.
- **Output:** `project/prototype.md`, with the pass line written before the test.
- **Exit:** the pass line is met and the result stands beside it, or the kill line is.

### 5. Design

- **Questions:** what do the leaders look like, which marks and colors do users already read, which look wins?
- **Steps:** screenshots of the product it replaces and of two or three leaders; three to five looks drawn as full screens; tokens and components in code from one source.
- **Output:** `project/looks.md`, `docs/DESIGN.md` and the token file.
- **Exit:** the owner picked a look from full screens, and a check fails on a color typed outside the tokens.

### 6. Build setup

- **Questions:** which stack, which environments, where do keys live, what is the check?
- **Steps:** names cleared and accounts active, with their renewal dates; the check running; a build on the real target before the second screen is built; what data is collected and why.
- **Output:** the repository, and the accounts table in `project/owner.md`.
- **Exit:** the first screen runs on the real phone or address, with sign-in when the product has accounts, and the check passes.

### 7. Build and test

- **Questions:** what is the smallest version, and what did the owner's walk find?
- **Steps:** small slices, each checked with the `verify` skill; a test build; the owner's walk, at the largest text size too; the testers on a build, unaided.
- **Output:** builds, and the issues each walk produced.
- **Exit:** a walk with no blocker, and the first kill line read on its date.

### 8. Launch readiness

- **Questions:** are the legal pages, the listing, the site, payments and support ready?
- **Output:** `project/launch.md`.
- **Exit:** every line there is done or skipped with a reason.

### 9. Publish and after

- **Questions:** did it ship, what do the numbers say, do you continue, change or stop?
- **Steps:** release; the kill lines read on their dates; support and reviews answered by a named person.
- **Output:** a row in `project/decisions.md` per reading.
- **Exit:** one decision: continue, change or stop.
