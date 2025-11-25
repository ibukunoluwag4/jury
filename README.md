Blockchain Jury Duty Contract

Overview

The Blockchain Jury Duty Contract is a decentralized dispute resolution system built on the Stacks blockchain. It allows participants to register as jurors, participate in disputes, vote on outcomes, and ensures fair, pseudo-random selection of jurors for resolving conflicts. The system is designed to be trustless, transparent, and efficient, enabling decentralized arbitration for blockchain-based or off-chain disputes.

Features

Juror Registration & Management

Users can register or unregister as jurors.

Tracks the total number of registered jurors.

Dispute Creation

Any user can create a dispute against another user (plaintiff vs. defendant).

Stores dispute metadata including description, creation block height, and current status.

Ensures minimum jurors are registered before dispute creation.

Juror Selection

Contract owner selects jurors for a dispute from registered jurors.

Adds selected jurors to a dispute and tracks their participation.

Voting

Selected jurors can vote for the plaintiff or defendant.

Prevents double voting and ensures only selected jurors can vote.

Dispute Resolution

The contract owner or the plaintiff can close a dispute.

Winner is determined based on majority votes.

Dispute status is updated to "plaintiff" or "defendant" upon closure.

Read-Only Functions

Check juror registration status.

Retrieve dispute details.

Verify if a juror is selected for a dispute.

Check if a juror has voted.

Get total number of registered jurors and next dispute ID.

Constants & Errors

Owner & Access

contract-owner – The deployer of the contract.

Only the contract owner can select jurors for a dispute.

Errors

err-owner-only – Operation restricted to contract owner.

err-not-registered / err-already-registered – Juror registration checks.

err-dispute-not-found – Non-existent dispute.

err-not-selected-juror – Only selected jurors can vote.

err-already-voted – Prevents double voting.

err-dispute-closed – Prevents actions on closed disputes.

err-insufficient-jurors – Cannot create disputes without enough jurors.

err-invalid-vote – Invalid vote input.

Data Structures

Variables

next-dispute-id – Tracks the ID for the next dispute.

juror-count – Total number of registered jurors.

min-jurors-required – Minimum jurors needed to create a dispute (default 3).

Maps

jurors – Tracks whether an address is registered as a juror.

disputes – Stores all dispute metadata.

dispute-jurors – Tracks jurors assigned to a dispute.

juror-votes – Tracks votes cast by jurors for disputes.

Public Functions
Juror Management

register-as-juror – Registers caller as a juror.

unregister-as-juror – Removes caller from juror registry.

Dispute Management

create-dispute(defendant, description) – Creates a new dispute.

select-jurors-for-dispute(dispute-id, juror-addresses) – Selects jurors for a dispute (owner only).

vote-on-dispute(dispute-id, vote-for-plaintiff) – Selected jurors vote for plaintiff or defendant.

close-dispute(dispute-id) – Closes dispute and determines winner.

Read-Only Functions

is-juror(address) – Checks if an address is registered as a juror.

get-dispute(dispute-id) – Retrieves dispute details.

is-selected-juror(dispute-id, juror) – Checks if juror is assigned to dispute.

has-voted(dispute-id, juror) – Checks if juror has voted.

get-juror-count() – Total registered jurors.

get-next-dispute-id() – Next dispute ID.

Private Functions

add-juror-to-dispute(juror, dispute-id) – Helper to assign a juror to a dispute and update dispute juror count.

Usage Example
;; Register as a juror
(register-as-juror)

;; Create a dispute
(create-dispute 'SP2CDEF...' "Breach of agreement")

;; Owner selects jurors for dispute ID 0
(select-jurors-for-dispute u0 (list 'SP2JUR1...' 'SP2JUR2...' 'SP2JUR3...'))

;; Jurors vote
(vote-on-dispute u0 true)

;; Close dispute
(close-dispute u0)