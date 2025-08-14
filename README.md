# RepFi - Decentralized Freelancing with Escrow and Reputation System

## Overview

**RepFi** is a Clarity smart contract built to power secure and transparent freelancing transactions on the blockchain. It combines escrow-based payments with a decentralized reputation system, ensuring that freelancers are paid for verified work and clients can hire based on proven performance records.

## Features

* **Secure Escrow Payments**: Client funds are held in a smart contract until agreed milestones are completed and verified.
* **Milestone-Based Payouts**: Automatic payment releases upon client confirmation of completed work.
* **Decentralized Reputation System**: Ratings from verified clients contribute to a public, immutable freelancer reputation score.
* **Fair Dispute Resolution**: Disputed funds remain locked until an agreed resolution is reached.
* **Fraud Prevention**: Prevents premature withdrawals or manipulation of escrowed funds.

## How It Works

1. **Project Setup**

   * The client creates a project and deposits the agreed payment into the contract.
   * The freelancer accepts the terms to begin work.

2. **Milestone Delivery**

   * The freelancer submits work for a milestone.
   * The client reviews and either approves payment release or raises a dispute.

3. **Reputation Scoring**

   * After project completion, the client rates the freelancer.
   * Scores are recorded on-chain to maintain a public performance history.

4. **Dispute Handling**

   * If disputes arise, an arbitration process is triggered.
   * Funds remain locked until the issue is resolved fairly.

## Benefits

* **Trustless Transactions**: No need for intermediaries to manage payments or verify work.
* **Transparency**: Reputation scores are stored on-chain for public viewing.
* **Secure Payments**: Funds are protected in escrow until both parties agree on release.
* **Performance-Driven Hiring**: Clients can assess freelancers based on their verified track record.