<div align="center">

# ☁️ Recruiter App

### A recruiting platform built on Salesforce: data model, automation, Apex, Lightning Web Components, Visualforce and an OAuth-secured API

![Salesforce](https://img.shields.io/badge/Salesforce-Developer%20Edition-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)
![Apex](https://img.shields.io/badge/Apex-Triggers%20%7C%20Batch%20%7C%20Queueable-1798C1?style=for-the-badge)
![LWC](https://img.shields.io/badge/LWC-Lightning%20Web%20Components-032D60?style=for-the-badge)
![Visualforce](https://img.shields.io/badge/Visualforce-Pages%20%26%20PDF-5C2D91?style=for-the-badge)
![Flow](https://img.shields.io/badge/Flow-Record--Triggered-FF6F00?style=for-the-badge)
![OAuth](https://img.shields.io/badge/OAuth%202.0-PKCE-2E844A?style=for-the-badge)

</div>

---

## 📖 Overview

The Recruiter App manages the hiring pipeline end to end. Candidates apply for **Positions** through **Job Applications**, recruiters add **Reviews** with a rating out of 5, and the platform decides what happens next:

- an average rating **above 3** moves the application to **Extend Offer**, anything else to **Rejected**
- **Extend Offer** creates follow-up tasks and generates an **offer letter PDF** for the candidate
- stale positions are flagged automatically, and duplicate applications are blocked
- an **OAuth-secured REST API** lets outside systems create applications and read scorecards

> 🎓 Built as a Salesforce internship project covering the admin, development and integration topics of the course.

---

## 🧭 Table of contents

- [Features at a glance](#-features-at-a-glance)
- [Data model](#-data-model)
- [How the automation fits together](#-how-the-automation-fits-together)
- [Components](#-components)
- [REST API and OAuth](#-rest-api-and-oauth)
- [Project structure](#-project-structure)
- [Getting started](#-getting-started)
- [Running the tests](#-running-the-tests)
- [Known limitations](#-known-limitations)
- [Roadmap](#-roadmap)
- [Development notes](#-development-notes)

---

## ✨ Features at a glance

| | Area | What it does |
|---|---|---|
| 🗂️ | **Admin** | Six custom objects, roll-up summaries, a formula field, validation rules, record types, a duplicate rule, list views and a Recruiter Lightning app |
| 🔄 | **Flows** | Rating-based status automation and a status-change email, with fault paths |
| ⚙️ | **Apex triggers** | Duplicate-application guard using a handler pattern |
| ⏱️ | **Asynchronous Apex** | A queueable chain, a batch job with a scheduler, and offer letter generation |
| ⚡ | **Lightning Web Components** | Record forms, an Application Explorer, a rating-stars child component and a Pin Code Check |
| 📄 | **Visualforce** | A Position Pipeline board, a scorecard PDF, an offer letter PDF and a public job board |
| 🔌 | **Integration** | An inbound REST API (OAuth 2.0 with PKCE) and an outbound HTTP callout |
| 🧪 | **Testing** | Test classes for each piece, sharing one test data factory |

---

## 🗃️ Data model

```mermaid
erDiagram
    CANDIDATE ||--o{ JOB_APPLICATION : "applies through"
    POSITION ||--o{ JOB_APPLICATION : "receives"
    JOB_APPLICATION ||--o{ REVIEW : "is reviewed by"
    POSITION ||--o{ JOB_POSTING : "is advertised in"
    EMPLOYMENT_WEBSITE ||--o{ JOB_POSTING : "hosts"

    JOB_APPLICATION {
        picklist Status__c
        rollup Total_Rating__c
        rollup No_of_Reviews__c
        formula Avg_Rating_Number__c
    }
    REVIEW {
        number Rating__c
    }
```

| Object | API name | Purpose |
|---|---|---|
| 🧑‍💼 Position | `Position__c` | A job opening, with record types for technical and non-technical roles |
| 👤 Candidate | `Candidate__c` | A person applying, protected by a duplicate rule on email and phone |
| 📝 Job Application | `Job_Application__c` | Links a candidate to a position and holds the status and rating summary |
| ⭐ Review | `Review__c` | A rating (validated) given to an application |
| 📢 Job Posting | `Job_Posting__c` | A position advertised on an employment website |
| 🌐 Employment Website | `Employment_Website__c` | A job board such as Glassdoor, with pricing and budget fields |

**Status values on Job Application:** `Review Resume` → `Schedule Interview` → `Extend Offer` / `Rejected`

---

## 🔁 How the automation fits together

```mermaid
flowchart LR
    A["⭐ Review saved"] --> B["Roll-ups update<br/>the Job Application"]
    B --> C{"🔄 Rating flow<br/>average above 3?"}
    C -- "Yes" --> D["Status = Extend Offer"]
    C -- "No" --> E["Status = Rejected"]
    D --> F["⚙️ Trigger: after update"]
    F --> G["OfferTaskQueueable<br/>offer letter task"]
    G --> H["OfferFollowUpQueueable<br/>follow-up task"]
    F --> I["OfferLetterQueueable<br/>PDF + email + file"]
    D --> J["✉️ Status email flow"]
    E --> J
```

| Step | Component | Behaviour |
|---|---|---|
| 1 | `Review_Rating_Automation` (before-save flow) | Divides total rating by number of reviews, so the decision never reads a stale formula value |
| 2 | `JobApplicationTrigger` and handler | Blocks duplicates before save, and queues jobs when a status moves into *Extend Offer* |
| 3 | Queueable chain | The follow-up task is only created after the first job's insert succeeds |
| 4 | `OfferLetterQueueable` | Builds the PDF, emails it, then stores it on the application (skipped if one already exists) |
| 5 | `StalePositionBatch` | Daily job that creates a task for positions open 30 days or more, without duplicates |

---

## 🧩 Components

### ⚡ Lightning Web Components

| Component | Placed on | Highlights |
|---|---|---|
| `positionForm`, `reviewForm`, `jobPostingForm`, `employmentWebsiteForm` | Home and record pages | `lightning-record-edit-form`, toast events, no Apex needed |
| `jobApplicationForm` | Candidate record page | `@api recordId` pre-fills the candidate |
| `applicationExplorer` | Home page | Reactive `@wire`, debounced search, wrapper class from Apex |
| `ratingStars` | Child of `applicationExplorer` | Custom events up, `@api` values down |
| `pinCodeVerifier` | Candidate record page | Imperative Apex that makes an outbound callout |

### 📄 Visualforce pages

| Page | Controller | Purpose |
|---|---|---|
| `PositionPipeline` | `PositionPipelineExt` | Applications grouped into four status columns on a Position |
| `ApplicationScorecardPdf` | `ApplicationScorecardExt` | One-page PDF with candidate, rating summary and reviews |
| `OfferLetterPdf` | Standard controller | Offer letter rendered as a PDF |
| `JobBoard`, `JobDetail`, `ApplyForm`, `ThankYou` | `JobBoardController`, `ApplyFormController` | Public job board served through Salesforce Sites |

### 🧱 Apex classes

| Class | Role |
|---|---|
| `JobApplicationTrigger`, `JobApplicationTriggerHandler` | Duplicate guard and queueable launcher |
| `OfferTaskQueueable`, `OfferFollowUpQueueable`, `OfferLetterQueueable` | Asynchronous offer workflow |
| `StalePositionBatch`, `StalePositionScheduler` | Daily stale-position task creation |
| `ApplicationListController` | `@AuraEnabled` data for the Application Explorer |
| `PinCodeLookupService` | Outbound callout to a postal-code API |
| `RecruiterApplicationAPI` | Apex REST endpoint (POST, GET, PATCH) |
| `RecruiterTestData` | Shared test data factory |

---

## 🔌 REST API and OAuth

The API runs as the authenticated user, so it works where the public guest form cannot.

```mermaid
sequenceDiagram
    participant P as Postman
    participant S as Salesforce
    P->>S: Authorization request (PKCE challenge)
    S-->>P: Login, consent, authorization code
    P->>S: Token request (code + verifier)
    S-->>P: Access token
    P->>S: POST /services/apexrest/recruiter/applications/
    S-->>P: 201 with candidateId and applicationId
```

| Method | Path | Purpose |
|---|---|---|
| `POST` | `/services/apexrest/recruiter/applications/` | Create a Candidate and a Job Application |
| `GET` | `/services/apexrest/recruiter/applications/{applicationId}` | Return status, review count and average rating |
| `PATCH` | `/services/apexrest/recruiter/applications/` | Change an application's status |

**Example `POST` body**

```json
{
  "positionId": "a03XXXXXXXXXXXXXXX",
  "fullName": "Test Candidate",
  "email": "candidate@example.com",
  "phone": "9876500001",
  "city": "Gurugram",
  "state": "Haryana",
  "pinCode": "122001",
  "country": "India",
  "experience": 2,
  "education": "B.Tech",
  "coverLetter": "Created through the API"
}
```

> 🔐 The External Client App, its consumer key and its secret are **not** stored in this repository. Create your own (see [Getting started](#-getting-started)) and keep secrets in a Postman environment, never in a committed file.

---

## 🗂️ Project structure

```text
recruiter-app/
├── force-app/main/default/
│   ├── applications/        Recruiter Lightning app
│   ├── classes/             Apex classes and test classes
│   ├── triggers/            JobApplicationTrigger
│   ├── lwc/                 Lightning Web Components
│   ├── pages/               Visualforce pages
│   ├── flows/               Record-triggered flows
│   ├── objects/             Custom objects, fields, list views, validation rules
│   ├── flexipages/          Lightning record pages
│   ├── tabs/                Custom tabs
│   ├── duplicateRules/      Candidate duplicate rule
│   └── remoteSiteSettings/  Callout endpoints
├── manifest/package.xml     Metadata retrieved from the org
├── sfdx-project.json
└── README.md
```

---

## 🚀 Getting started

### 📋 Prerequisites

- A Salesforce Developer Edition org
- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`sf --version` should print a version)
- [Node.js](https://nodejs.org) LTS and [Git](https://git-scm.com)
- VS Code with the Salesforce Extension Pack (optional)

### 🛠️ Deploy to your org

```bash
git clone https://github.com/YOUR_USERNAME/recruiter-app.git
cd recruiter-app
npm install

sf org login web --alias recruiter
sf project deploy start --source-dir force-app --target-org recruiter
```

### ⚙️ Setup that is not in the metadata

| Task | Where |
|---|---|
| Allow **Activities** on Position and Job Application | Setup, Object Manager, Details |
| Give **Candidate Status** a default value | Object Manager, Candidate |
| Set **Deliverability** to *All email* | Setup, Deliverability |
| Create the **External Client App** (OAuth, scopes `api` and `refresh_token`, PKCE, Postman callback URLs) | Setup, External Client App Manager |
| Create the **Site** and guest access for the public job board | Setup, Sites |
| Schedule the stale-position job: `System.schedule('Stale Positions Daily 9AM', '0 0 9 * * ?', new StalePositionScheduler());` | Execute Anonymous |

---

## 🧪 Running the tests

```bash
sf apex run test --target-org recruiter --test-level RunLocalTests --result-format human --code-coverage --wait 10
```

| Test class | Covers |
|---|---|
| `JobApplicationTriggerTest` | Duplicate guard, bulk inserts, updates |
| `OfferQueueableTest`, `OfferLetterQueueableTest` | Offer tasks and letter generation |
| `StalePositionBatchTest` | Batch logic, duplicates, scheduler |
| `RecruiterApplicationAPITest` | REST create, read, update, rollback and errors |
| `ApplicationListControllerTest`, `PositionPipelineExtTest`, `JobBoardControllerTest`, `ApplicationScorecardExtTest` | UI controllers |
| `PinCodeLookupServiceTest` | Callout logic using `HttpCalloutMock` |

---

## ⚠️ Known limitations

- 🌐 **Public Apply form:** a guest user on a Salesforce Site cannot link a Job Application to the Candidate it has just created. The authenticated REST API is the supported route for creating applications, and the public job board is read-only in practice.
- ✉️ **Email limits:** Developer Edition orgs have a small daily cap on emails sent from automation.
- 🛰️ **Outbound API:** the Pin Code Check uses a free public service with no uptime guarantee.
- 📦 **Metadata scope:** reports, dashboards, page layouts, the External Client App and Site settings are not in this repository.

---

## 🗺️ Roadmap

- [ ] Move the public job board and application form to **Experience Cloud**
- [ ] Replace the Remote Site Setting with a **Named Credential** for secured outbound APIs
- [ ] Add a **Finalizer** to the queueable chain for logging
- [ ] Add a Lightning Web Component for drag-and-drop status changes on the pipeline

---

## 📝 Development notes

Built by **Rishideep Sengupta** as part of a Salesforce internship. AI tools were used for guidance and debugging during development, and each component was reviewed and tested in the org.

---

<div align="center">

☁️ Built on the Salesforce Platform

</div>
