# Sahayata (सहायता)
### Bridging Trust in Hyper-Local Philanthropy

**Sahayata** (Help/Support) is a next-generation iOS platform designed to revolutionize how surplus resources (food, medicine, books) reach those in need. By digitizing trust and automating compliance, we bridge the gap between donors, logistics volunteers (Sahayaks), and NGOs.

---

## 🛑 The Problem
- **Trust Deficit**: Donors hesitate because they don't know if their aid reaches the actual beneficiary.
- **Logistical Hurdles**: "Last-mile" delivery of small donations is expensive and unorganized.
- **Compliance Friction**: Getting tax certificates (80G/10BE) is often a manual, paper-heavy process.

## 💡 The Sahayata Solution
A hyper-local, trust-first marketplace for aid. We verify every interaction cryptographically and visually, ensuring transparency from pickup to drop-off.

---

## 🛡️ Core Pillars of Trust

### 1. Escrow-Style "Handshake" Protocol
We solved the "proof of delivery" problem.
- **QR Code Verification**: Every exchange (Donor → Sahayak → Recipient) requires a cryptographic QR scan.
- **GPS Vicinity Check**: The handshake *only* unlocks if both parties are within 50 meters of each other.
- **Anti-Ghosting**: Penalties for users who commit to a task but fail to show up.

### 2. The Trust Score (Reliability Index)
- Every user (Donor/volunteer) has a dynamic **Reliability Score**.
- Successful handshakes boost your score.
- Ghosting or fake items reduce it.
- **Result**: A self-policing community of high-trust actors.

### 3. Compliance Automations (The Tax Vault)
- **Instant Certificates**: Automated generation of Form 10BE and Section 80G certificates upon handshake completion.
- **Tamper-Proof**: Stored securely in the user's "Tax Vault" for easy export during filing season.

---

## 📱 Experience: "Forest Glass" Design
Sahayata isn't just a utility; it's an emotional experience. We employ a **Modern Organic** design language to evoke calmness and trust.

- **Theme**: Deep Forest Green (`#0B3D2E`) & Warm Bone (`#F9F7F2`).
- **Glassmorphism**: Frosted glass UI elements that give a premium, layered depth.
- **Micro-interactions**: 
  - *Blooming Launch*: The app opens with a seed growing into a tree.
  - *Confetti Bursts*: Celebrating every successful act of kindness.
  - *Elastic Navigation*: Fluid, natural movement across the app.

---

## 🛠️ Tech Stack
- **Native iOS**: Built 100% in **SwiftUI** for performance and fluidity.
- **CoreLocation**: Real-time geo-fencing and distance calculations.
- **MapKit**: Dynamic mapping of needs and donation drop-points.
- **CoreImage**: On-device QR generation for privacy-first verification.
- **Persistence**: Robust local data management with `DataManager` singletons.

---

## 🚀 Impact Metrics
*Measurable change, visible in real-time.*
- **Lives Impacted**: Tracked per item/kg of aid delivered.
- **Volunteer Hours**: Logged automatically for social credit.
- **Green Badge**: Environmental impact tracking for waste diverted from landfills.

> *"Sahayata doesn't just move goods; it moves trust."*
