# BarberGo — System Analysis Review

**Contributor:** ZyadRR  
**Issue:** #5  
**Target branch:** `docs/analysis`  
**Reviewed file:** `docs/barbergo_system_analysis.md`

---

## 1. Overall Review

The document is a good starting point. It explains the product, its users, main features, booking flow, and planned development sprints.

However, some important details need to be clarified before implementation. The biggest gaps are:

- The backend choice is not final.
- The booking conflict-prevention mechanism needs more detail.
- Some booking states and permissions are not clearly defined.
- Barber schedules and unexpected changes need better handling.
- Notifications and live queue updates need failure-handling rules.
- The database model is missing a few useful entities.

The following suggestions focus on making the requirements clearer and easier to implement.

---

## 2. Suggested Improvements

### 2.1 Product Scope and User Roles

**Current issue:** The document explains the main roles, but some permissions are still unclear.

**Suggestion:**
- Add a clear list of actions each role can perform.
- Customers should only access their own bookings.
- Barbers should only manage bookings assigned to them.
- Salon owners should manage their own salon, services, and barbers.
- Important permissions must be checked by the backend, not only hidden in the Flutter UI.

**Why it matters:** This makes the system safer and prevents users from accessing or changing data they do not own.

### 2.2 Location and Discovery

**Current issue:** The app depends on GPS or saved addresses, but it does not explain what happens if location permission is denied.

**Suggestion:**
- Allow customers to choose a saved address or enter a location manually.
- Define a default search radius.
- Explain whether displayed distance is straight-line distance or road distance.
- Hide salons that do not have valid location information.

**Why it matters:** Customers should still be able to search even when GPS is unavailable.

### 2.3 Salon and Barber Profiles

**Current issue:** The document describes profiles and reviews, but does not explain how review data is protected.

**Suggestion:**
- Only customers with completed bookings can submit reviews.
- A customer can submit only one review per booking.
- Calculate salon and barber ratings from saved reviews on the backend.
- Define whether customers can edit or delete their reviews.

**Why it matters:** This helps keep ratings trustworthy and prevents fake or repeated reviews.

### 2.4 Booking and Available Time Slots

**Current issue:** The booking engine considers service duration and barber schedules, but some scheduling rules are missing.

**Suggestion:**
- Define how breaks, holidays, and temporary schedule changes affect availability.
- Do not show a slot if it is shorter than the total service duration.
- Keep the original price and duration in the booking, even if the salon changes its service details later.
- Define `Fastest Slot` as the earliest available time across eligible barbers.
- Use the salon's timezone when displaying appointment times.

**Why it matters:** These rules prevent confusing availability results and protect existing bookings.

### 2.5 HOLD and Booking Status

**Current issue:** A selected slot is held for five minutes, but the document does not explain exactly how expired holds are released.

**Suggestion:**
- Save a `holdExpiresAt` timestamp for every HOLD.
- Use server time to check whether the hold has expired.
- Release expired holds even if the customer closes the app.
- If image upload fails, allow the customer to retry while the hold is still valid.
- Define which role is allowed to perform each booking status transition.
- Prevent repeated requests from creating duplicate bookings.

**Why it matters:** This reduces stuck time slots and duplicate bookings.

### 2.6 Preventing Double Booking

**Current issue:** The document mentions an atomic transaction and an index on `(barberId, startTime, status)`. However, this index alone does not prevent two bookings with overlapping time ranges.

For example, these bookings overlap:

- Booking A: 10:00–10:45
- Booking B: 10:30–11:00

**Suggestion:**
- Check the complete time range, not only the start time.
- Perform the final availability check and booking creation on the backend.
- Use a database-level constraint or a reliable server-side transaction to prevent overlapping active bookings.
- Test two customers trying to book overlapping slots at the same time.

**Why it matters:** Preventing double booking is one of the most important requirements in BarberGo.

### 2.7 Live Queue

**Current issue:** The document allows barbers to add a 15-minute delay, but does not explain how the expected waiting time is recalculated.

**Suggestion:**
- Keep the original appointment time unchanged.
- Store the updated expected time separately.
- Recalculate the estimated waiting time when a barber starts or finishes a service, or reports a delay.
- Notify customers when their expected waiting time changes significantly.

**Why it matters:** This makes queue updates clearer without changing the customer's original booking.

### 2.8 Notifications

**Current issue:** The document lists the required notifications but does not explain what happens if sending one fails.

**Suggestion:**
- Save notification records and their delivery status.
- Retry failed notifications a limited number of times.
- Avoid sending the same notification more than once for the same event.
- Keep booking information available inside the app even if a push notification is not delivered.

**Why it matters:** A notification failure should not affect the booking itself.

### 2.9 Security and Reference Images

**Current issue:** The document mentions security rules and image compression, but more detail is needed.

**Suggestion:**
- Check image type and file size before accepting uploads.
- Store private reference images with access limited to the customer and authorized salon staff.
- Do not allow customers to change booking status, price, or barber assignment directly.
- Apply access rules on the backend or database.

**Why it matters:** This protects customer data and prevents unauthorized changes.

---

## 3. Database Improvements

The current database model covers the main entities, but a few additions would make implementation easier.

| Suggested addition | Purpose |
|---|---|
| `booking_services` | Save the service name, price, and duration at booking time. |
| `barber_schedule_exceptions` | Store holidays and temporary changes to barber schedules. |
| `booking_events` | Keep a history of booking status changes. |
| `notifications` | Track notification delivery and retries. |
| `user_devices` | Store users' push notification tokens. |

I also suggest adding these fields to `bookings` where needed:

- `holdExpiresAt`
- `createdAt`
- `updatedAt`
- `cancellationReason`
- `estimatedStartTime`

**Important:** The booking should keep a copy of the service price and duration at the time it is confirmed. This prevents later service changes from affecting old bookings.

---

## 4. Backend Recommendation

**Current issue:** The document mentions both Firebase and Supabase without selecting one.

**Suggestion:** The team should choose one backend before implementing the booking engine.

Supabase with PostgreSQL and PostGIS is worth considering because the project needs relational data, transactions, and geographic search.

If the team chooses Firebase instead, it should document how Cloud Functions and Firestore transactions will prevent overlapping bookings.

Firebase Cloud Messaging can still be used for push notifications if Supabase is selected as the main database.

**Why it matters:** Choosing the backend early avoids different team members building features around different assumptions.

---

## 5. Additional Edge Cases

| Situation | Suggested handling |
|---|---|
| Customer denies GPS permission | Allow saved or manually selected location. |
| HOLD expires during image upload | Reject confirmation and ask the customer to select a slot again. |
| Customer sends the booking request twice | Prevent duplicates using an idempotency key. |
| Barber changes working hours after bookings exist | Do not silently invalidate confirmed bookings. |
| Salon subscription expires | Hide the salon from new search results but preserve existing confirmed bookings. |
| FCM notification fails | Keep the booking saved and retry notification delivery. |
| Customer loses internet during booking | Do not show success until the server confirms the booking. |
| Customer tries to review an unfinished booking | Reject the review on the backend. |
| Barber reports a delay | Update estimated waiting times without changing original appointment times. |
| Customer uploads an invalid image | Reject the file and show a clear error message. |

---

## 6. Suggested MVP Priorities

To keep the four-week timeline realistic, I recommend this order:

### Must be clarified before implementation
- Backend selection.
- Double-booking prevention.
- HOLD expiration.
- Booking status permissions.
- Barber schedule rules.

### Important for the MVP
- Saved service details in bookings.
- Basic notification failure handling.
- GPS fallback.
- Secure reference image access.
- Tests for booking and user permissions.

### Can be improved later
- Advanced review moderation.
- Detailed booking audit history.
- More advanced queue predictions.

---

## 7. Additional Testing Suggestions

The Definition of Done is good, but I recommend adding tests for these important cases:

- Two customers try to book overlapping slots at the same time.
- An expired HOLD cannot be confirmed.
- Repeating the same booking request does not create duplicates.
- Changing a service price does not affect existing bookings.
- A customer cannot access another customer's booking.
- A barber cannot update a booking assigned to another barber.
- A failed notification does not cancel a booking.
- A customer cannot review a booking that is not completed.
- Search still works when GPS permission is denied.

---

## 8. Final Notes

The current analysis document provides a solid foundation for BarberGo. The most important improvements are related to booking reliability, database design, permissions, and handling unexpected situations.

I recommend resolving the backend choice and double-booking strategy first, because several other features depend on these decisions.

These suggestions are intended to improve the existing analysis while keeping the MVP achievable within the planned four weeks.
