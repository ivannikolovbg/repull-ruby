# Changelog

All notable changes to the `repull` gem are documented here.

## 0.2.124 — 2027-01-02

- Regenerated from the live spec (automated spec refresh).

## 0.2.123 — 2027-01-01

- Vrbo house rules (`PUT /v1/channels/vrbo/listings/{id}/house-rules`): the request body declares its limits — every note at most 50 characters, `customRules` up to 3 rules of 1–150 characters, `maxGuests` / `maxAdults` 1–99, `minimumAge` 0–100. `vrbo.customRules` on listing content is now at most 150 characters per rule (was 500).
- `VrboCalendarJobQueued` (the `202` of a Vrbo-only calendar write) has an optional `warning` string, set when some nights were not written (e.g. nights after the end of the calendar, today + 1,095 days).
- Docs: current descriptions for the 1,095-day calendar horizon on calendar writes, the nightly `price` on Airbnb calendar reads, and the `fix` text of Vrbo refusals.

## 0.2.122 — 2026-12-31

- Docs: every example in the spec now uses made-up ids, confirmation codes, names and addresses (more real customer values had been copied into listing, reservation, conversation, message, review and channel-id examples). No change to any operation or schema shape.

## 0.2.121 — 2026-12-31

- Docs: spec examples use made-up ids (a real listing id had been copied into the `ListingPublishBookingAccepted` and listing-settings examples). Also picks up current descriptions for disconnecting a connection, applying mappings and deactivating a workspace.

## 0.2.120 — 2026-12-31

- Expedia rate plans: derived plans (`derived.kind` non_refundable | package, `alsoCreated`, `alreadyExisted`, `linkErrors`, catalog `derived.available`), `pricingModel` on rate plans, and per-guest `occupancyPrices` for Expedia rate plans on `PUT /v1/availability/{propertyId}`; errors `no_refundable_parent`, `derived_not_available`, `pricing_model_not_supported`.

## 0.2.119 — 2026-12-30

- Card vault: list/get/delete cards, one-time reveal link, workspace settings (`cardVault`), `card` on reservations, card-vault webhook events; `ratePlan.mealPlan` on reservations.

## 0.2.118 — 2026-12-30

- Listing settings: new `sameDayCutoff` (same-day booking cut-off, e.g. `{"time": "20:00"}` = no same-day bookings after 8 PM) on `GET` and `PATCH /v1/listings/{id}/settings`, top level and per channel (Expedia, Airbnb, Booking.com) — vanio-repull-api#1220.

## 0.2.117 — 2026-12-30

- Regenerated from the live spec (automated spec refresh).

## 0.2.116 — 2026-12-29

New endpoints:

- Seasonal rule groups: save a set of seasonal pricing rules once and reuse it across listings. `GET/POST /v1/pricing/seasonal-rule-groups`, `GET/PUT/DELETE /v1/pricing/seasonal-rule-groups/{id}`.
- `PUT /v1/listings/{id}/pricing`: apply seasonal rule groups to a listing, or remove them.
- `GET /v1/listings/{id}/pricing/length-of-stay/prices` (beta): read back the length-of-stay prices Repull sent.
- `POST /v1/listings/{id}/pull/booking`: refresh a listing from Booking.com.
- `PUT` / `PATCH /v1/channels/expedia/listings/{id}/connectivity`: turn Expedia Rate Auto-Renewal off or on for a listing.

New fields and request shapes:

- `PUT /v1/availability/{propertyId}` accepts an `operations[]` list (several changes in one request) and channel-scoped changes.
- `POST /v1/connect/booking/verify` accepts several Booking.com hotels in one request (bulk claim) and returns a result per hotel.
- `airbnbStanding` on listings, properties and Airbnb connections.
- `reputation` and `reputationAtBooking` on a reservation's primary guest, and `reputation` on inquiry guests.
- `roomAccessibilityFeatures` on Airbnb listing rooms (`GET /v1/channels/airbnb/listings/{id}/rooms`).
- Airbnb alterations show the host payout before and after the change (`originalHostPayout`, `newHostPayout`).
- Expedia: property list items, promotions, and Expedia versions of the invalid-card and guest-misconduct reports.

Type changes (check your code if you compare these as numbers):

- `Transaction.reservationId` and `Transaction.listingId` are now strings.
- `promotionId` is now a string.
- Invalid-card and guest-misconduct report bodies are now one shape per channel (Booking.com or Expedia).
- Two nested response models have short names: `BookingChargeConfiguration` (Booking.com charge period configuration) and `ExpediaConnectivityProviderService` (Expedia connectivity provider services).

## 0.2.115 — 2026-12-28

- Regenerated from the live spec (automated spec refresh).

## 0.2.114 — 2026-12-27

- Availability writes (`PUT /v1/availability/{propertyId}`, `PATCH /v1/availability/batch`): a channel entry can be `status: "skipped"` with `skipReason` (`pms_write_policy_off`, `pms_calendar_write_unsupported`, `pms_link_inactive`), and `synced.skipped` counts them. `GET /v1/listings/{id}/calendar-sync`: the same three values in `offReason`.

## 0.2.113 — 2026-12-26

- New: `GET /v1/reservations/{id}/virtual-card`
- Regenerated from the live spec (automated spec refresh).

## 0.2.112 — 2026-12-26

- Regenerated from the live spec (automated spec refresh).

## 0.2.111 — 2026-12-25

- New: `GET /v1/listings/{id}/settings`
- New: `PATCH /v1/listings/{id}/settings`
- Listing settings: `get_listing_settings` and `update_listing_settings` on `ListingsApi` with the `GetListingSettings200Response*` / `UpdateListingSettings*` models.
- Expedia: `calendar` on Expedia property summaries (`ExpediaPropertyCalendarAccess`) and per-property `properties` on the `account.calendar_access_changed` payload.
- Updated description of `policies.booking.advanceBooking` on `PUT /v1/listings/{id}/content`.
- Regenerated from the live spec.

## 0.2.110 — 2026-12-25

- New: `DELETE /v1/channels/airbnb/listings/{id}/seamless-entry`
- New: `GET /v1/channels/airbnb/listings/{id}/seamless-entry`
- New: `PUT /v1/channels/airbnb/listings/{id}/seamless-entry`
- Seamless Entry: `get_airbnb_listing_seamless_entry`, `update_airbnb_listing_seamless_entry`, `disable_airbnb_listing_seamless_entry` and the `AirbnbSeamlessEntry*` models; `channel_details.airbnb.seamless_entry` on reservations; webhook event `airbnb.seamless_entry.disconnected`.
- Regenerated from the live spec.

## 0.2.109 — 2026-12-25

- New: `DELETE /v1/channels/booking/listings/{id}/photos`
- New: `GET /v1/channels/airbnb/listings/{id}/optimize`
- New: `GET /v1/channels/airbnb/optimize`
- New: `GET /v1/channels/booking/listings/{id}/details`
- New: `GET /v1/channels/booking/listings/{id}/photos`
- New: `GET /v1/channels/booking/listings/{id}/quality`
- New: `GET /v1/channels/booking/listings/{id}/rooms`
- New: `GET /v1/listings/{id}/quality`
- New: `PATCH /v1/channels/booking/listings/{id}/photos`
- New: `POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}`
- New: `POST /v1/channels/airbnb/optimize/bulk`
- New: `POST /v1/channels/booking/listings/{id}/photos`
- New: `PUT /v1/channels/booking/listings/{id}/details`
- New: `PUT /v1/channels/booking/listings/{id}/photos/cover`
- New: `PUT /v1/channels/booking/listings/{id}/photos/order`
- New: `PUT /v1/channels/booking/listings/{id}/rooms`
- Regenerated from the live spec (automated spec refresh).

## 0.2.108 — 2026-12-24

Currency conversion for channel prices: `PUT /v1/listings/{id}/markups` accepts `fx` (`{ "enabled": true, "markupPct": 2 }`) to convert prices from the listing currency to the channel currency. Listing and markups reads carry `currency`, `channelCurrency` and `fx`. Booking.com setup (`create-property`) accepts `currency` and refuses one Booking.com does not allow for the country with `422 currency_not_allowed` (`valid_values`). Availability write results report per channel `currency`, `sourceCurrency`, `fxRate`, `fxRateDate`, `fxMarkupPct`, and `priceRefused` when a price was not sent because the currencies differ (`currency_mismatch` / `currency_conversion_unavailable`).

## 0.2.107 — 2026-12-23

- Regenerated from the live spec (automated spec refresh).

## 0.2.106 — 2026-12-22

One transactions ledger for every channel: `GET /v1/transactions` gains `account` / `account_id` (one connected account), `start_date` / `end_date` (filed date), `payout_id` (one payout and every line it paid), `confirmation_code` (every row for one reservation) and `include_total`; `platform` adds `expedia`. Each row carries `account` and channel-specific `details` (`airbnb`, `booking`, `vrbo`, `expedia`); the page carries `dataFreshness`. New `POST /v1/transactions/refresh` reads the ledger from the channels now (optional `platform`, `account`, `account_id`, `start_date`, `end_date`) and returns what happened to each account. See https://repull.dev/docs/api/transactions.

Newly deprecated (they keep working; responses carry `Deprecation: true` — see https://repull.dev/docs/channel-endpoints-migration): `GET`/`POST /v1/channels/airbnb/transactions`, `GET /v1/channels/booking/transactions`, `GET`/`POST /v1/channels/vrbo/transactions`, `GET /v1/channels/expedia/transactions`.

- Regenerated from the live spec (automated spec refresh).

## 0.2.105 — 2026-12-21

- Regenerated from the live spec (automated spec refresh).

## 0.2.104 — 2026-12-19

Unified availability and rates: new `GET /v1/availability` (many listings in one call: `listing_ids`, `source=channel`, `room_level`, `include`, `hotel_id`, `channel`), `GET /v1/availability/{propertyId}/jobs/{jobId}` and `GET`/`PUT /v1/listings/{id}/base-rates`. `PUT /v1/availability/{id}` gains the rate-plan write (`ratePlanId`, `occupancyPrices`, `minNightsArrival`/`maxNightsArrival`, `minAdvanceRes`/`maxAdvanceRes`, `closed`, `verify`, `currency`) and `channels: ["vrbo"]`; `PATCH /v1/availability/batch` takes `items[]`; `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` takes `occupancyRules`. The unified availability read gains `storedWindow`, `dataFreshness`, `fullStayRequired` and `source=channel`.

Newly deprecated (they keep working; responses carry `Deprecation: true` — see https://repull.dev/docs/channel-endpoints-migration): `GET`/`PUT /v1/channels/booking/availability`, `GET /v1/channels/airbnb/reservations`, `GET /v1/channels/airbnb/listings/{id}/availability`, `GET`/`PUT /v1/channels/vrbo/listings/{id}/availability`, `GET`/`PUT /v1/channels/vrbo/listings/{id}/rates`.

- Regenerated from the live spec (automated spec refresh).

## 0.2.103 — 2026-12-18

Booking.com review replies: reviews carry `replyStatus` (`pending`, `published`, `rejected`) and `replyStatusAt` — where the host's reply stands in Booking.com's moderation. `POST /v1/reviews/{id}/reply` returns them too; a review that already has a reply is `409 already_replied` carrying that reply, a score-only review is `422 reply_not_allowed`, a rejected reply is sent again as an edit (`409 reply_edit_unavailable` without an Extranet login), and a Booking.com refusal is `422 booking_rejected` with Booking.com's reason. See https://repull.dev/docs/reviews.

- Regenerated from the live spec (automated spec refresh).

## 0.2.102 — 2026-12-18

Listing content: `PUT /v1/listings/{id}/content` now declares every field it accepts — `space`, `guestAccess`, `interactionWithGuests`, `neighborhoodOverview`, `transit`, `notes`, `stayRules`, `checkinGuide`, `permits`; `details.propertySize`/`yearBuilt`/`numberOfFloors`/`listingFloor`/`directions`/`houseManual`/`wifiNetwork`/`wifiPassword`; `pricing.earlyBirdDays`/`earlyBirdDiscount`/`lastMinuteDays`/`lastMinuteDiscount`; `policies.damageDeposit`, `policies.petFee`, `policies.booking.copyFees`. Also carries the Vrbo-only `vrbo` object on listing content, `followUp` on the Vrbo publish job and the extra `sections` values on `POST /v1/listings/{id}/publish/vrbo`.

- Regenerated from the live spec (automated spec refresh).

## 0.2.101 — 2026-12-18

Booking.com setup: rename a property (`PATCH /v1/channels/booking/properties/{id}`); read a room's occupancy and bathrooms (`GET …/rooms/{roomId}`) and change them with the room rename (`maxGuests`, `maxAdults`, `maxChildren`, `bathrooms`, `bathroomDetails`); a rate plan's Booking.com pricing type (`pricingType`, `maxOccupancy`, `confirm` on `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}`); `create-property` on `POST /v1/channels/booking/setup` takes the name, category, occupancy, rooms, advance booking, pricing type and accepted payment types; `PUT /v1/listings/{id}/content` takes `occupancy.maxAdults`/`maxChildren`/`bathroomDetails` and `policies.booking.advanceBooking`. See https://repull.dev/docs/channels/booking/setup.

- New: `GET /v1/channels/booking/properties/{id}/rooms/{roomId}`
- New: `PATCH /v1/channels/booking/properties/{id}`
- Regenerated from the live spec (automated spec refresh).

## 0.2.100 — 2026-12-18

Booking.com host profile: read and set the host profile, photo, host messages and languages spoken, on one property or all. See https://repull.dev/docs/channels/booking/host-profile.

- New: `DELETE /v1/channels/booking/properties/{id}/host-profile/photo`
- New: `GET /v1/channels/booking/properties/{id}/host-profile`
- New: `PUT /v1/channels/booking/host-profile`
- New: `PUT /v1/channels/booking/properties/{id}/host-profile`
- New: `PUT /v1/channels/booking/properties/{id}/host-profile/photo`
- Regenerated from the live spec (automated spec refresh).

## 0.2.99 — 2026-12-17

- New: `POST /v1/connect/streamline/credentials` — connect Streamline VRS (Partner OLB) with the token key, token secret and distributor code.
- `GET /v1/quotes`: `pricingSource` can be `pms` (a live quote from the PMS that manages the listing) and the new `provider` field names that PMS.
- Regenerated from the live spec (automated spec refresh).

## 0.2.98 — 2026-12-17

- `GET /v1/billing` and `GET /v1/usage/tier`: `billingUnit` (`listing` or `room`) and `billable` (`unit`, `quantity`, `listings`, `rooms`); `GET /v1/billing?include=listings` adds `billable.byListing`.
- New: `GET /v1/listings/{id}/calendar-settings`
- New: `PATCH /v1/listings/{id}/calendar-settings`
- Regenerated from the live spec (automated spec refresh).

## 0.2.97 — 2026-12-16

- Find reservations by confirmation code: `list_reservations(confirmation_code: ...)` (exact match on the channel's code). `confirmation_code2` (`confirmationCode`), `start_date` and `end_date` are accepted as deprecated aliases.
- `get_availability(property_id, number_of_days: ...)` — how many days to return from the start date.
- `PropertyAvailabilityDay`: `max_nights`, `closed_to_arrival`, `closed_to_departure`.
- `list_booking_reservations`: documents 422 and 429 answers.
- Deprecated (still working; the method docs say what to use instead): `list_vrbo_reservations` (use `list_reservations(platform: 'vrbo')`) and the Expedia listing availability and rate-plan methods.
- Regenerated from the live spec.

## 0.2.96 — 2026-12-16

- Booking.com charges: remove a charge with configuration null; copy_fees on create-property; Booking.com-only pets (policies.booking.allowsPets).
- `PUT /v1/channels/booking/charges`: `charges` is now `UpdateBookingChargesRequestCharges` with `property_charges` / `room_charges` arrays (was an array); only the charge types named are changed.
- `POST /v1/channels/booking/setup` (`create-property`): `copy_fees` on `BookingSetupRequest` (default `true`).
- `PUT /v1/listings/{id}/content`: `policies.booking.allows_pets` (`ListingContentUpdateRequestPoliciesBooking`).
- Regenerated from the live spec.

## 0.2.95 — 2026-12-16

- Webhooks: `workspaceScope` (`all` | `attached`) — send events only to attached workspaces, e.g. to keep staging and production apart. An attached endpoint with no workspaces receives nothing.
- `POST /v1/webhooks/{id}/test` can answer 409 `workspace_not_attached` when the endpoint would not receive the event.
- Regenerated from the live spec.

## 0.2.94 — 2026-12-16

- Airbnb checkout requests: new `PUT /v1/channels/airbnb/listings/{id}/checkout-guide` sets what the guest is asked to do before leaving (`requestsBeforeCheckout`) and the lock-up step (`lockUp: { enabled, detail }`); send only the fields to change, `null` clears one. The answer is what Airbnb holds after the write, read back.
- `GET …/house-rules` and `GET …/checkout-guide` take `source` (`live` reads Airbnb now, default `stored`). House rules now carry `requestsDuringStay`, `localRules`, `quietHours`, `requestsSource` and `requestsSyncedAt`; the checkout guide carries `requestsBeforeCheckout` and `lockUp`.
- `PUT …/house-rules` takes either the listing-wide rules (`requestsDuringStay`, `localRules`, `quietHours`, …) or the written rules for one language.
- Regenerated from the live spec.

## 0.2.93 — 2026-12-16

- Booking.com rooms: rename a room (`PATCH /v1/channels/booking/properties/{id}/rooms/{roomId}`) and list the names it can take (`GET …/rooms/{roomId}/names`), without touching prices or availability.
- Regenerated from the live spec.

## 0.2.92 — 2026-12-16

- `GET /v1/channels/airbnb/reservations/{code}`: the reservation now carries `guestAirbnbId` at the top level, the guest's Airbnb user id as a string (the number in the guest's airbnb.com profile URL). Same value as `airbnb.guestAirbnbId`; `null` when Airbnb has not given it.
- Removed `senderAvatar` from messages (`GET /v1/conversations/{id}/messages`) and `guestAvatar` from reviews (`GET /v1/reviews`, `GET /v1/reviews/{id}`). The API never returned them: Airbnb, Booking.com and Vrbo do not share guest photos. `guestProfilePicture` on Airbnb reservations is always `null`, and `senderAvatar` on message webhooks is only set for a teammate's message.
- Regenerated from the live spec.

## 0.2.91 — 2026-12-16

- Workspaces: `active` on `GET /v1/workspaces` (`true`, `false`, `all`) is now sent only when you set it. Left out, the API lists active workspaces only (deactivated ones hidden since 2026-12-15), and a lookup by `externalRef` also finds a deactivated workspace. The previous release sent `active=true` by default, so an `externalRef` lookup missed deactivated workspaces.
- Regenerated from the live spec.

## 0.2.90 — 2026-12-15

- `GET /v1/channels/booking/properties/{id}/rooms`: each rate plan now carries `policyCode`, Booking.com's own cancellation policy code. `policy` is named from that code with the same names `GET /v1/listings/{id}/rate-plans` uses (`flexible`, `non_refundable`, …), never from Booking.com's label. `policyCode` is `null` when `source` is `mirror`.
- Regenerated from the live spec.

## 0.2.89 — 2026-12-15

- Rate plans (Booking.com and Expedia): `GET/POST /v1/listings/{id}/rate-plans`, `GET /v1/listings/{id}/rate-plans/catalog`, `GET/PATCH/DELETE /v1/listings/{id}/rate-plans/{ratePlanId}`. Covers standalone and derived plans (`adjustPercent` against a parent), meal plans, cancellation policies, linked listings, deactivate and reactivate. New schemas: `RatePlan`, `RatePlanCreateRequest`, `RatePlanUpdateRequest`, `RatePlanListResponse`, `RatePlanResponse`, `RatePlanCatalogResponse`.
- Length-of-stay pricing: `GET/PUT /v1/listings/{id}/pricing/length-of-stay` (discount tiers for Airbnb, Booking.com and Vrbo) and `PUT /v1/listings/{id}/pricing/length-of-stay/prices` (beta).
- `GET /v1/listings/{id}`: `capabilities.ratePlans` and `capabilities.pricing.lengthOfStay`.
- Regenerated from the live spec.

## 0.2.88 — 2026-12-15

- Webhooks: `workspaceIds` on `POST /v1/webhooks` and `PATCH /v1/webhooks/{id}`, returned on `WebhookSubscription`. Limits an endpoint to chosen workspaces (your own workspace id and/or sub-workspace ids from `GET /v1/workspaces`), so staging and production sub-workspaces can have separate endpoints. `null` = every workspace (the default).
- Regenerated from the live spec.

## 0.2.87 — 2026-12-15

- Airbnb promotions: `PATCH /v1/listings/{id}/promotions/{promotionId}` takes `blackoutDates` (`{ add, remove }`, new `PromotionBlackoutDatesChange`) to block dates on Airbnb's top-rated-guests and mobile-only promotions; `Promotion` now returns `blackoutDates` and `blackoutQuota` (exact used / available blackout days per year)
- `GET /v1/listings/{id}/promotions` takes `status` (`enabled` | `disabled` | `all`) to include disabled promotions
- `POST /v1/listings/promotions/bulk` gains action `update` (with `blackoutDates`)
- Reservations: exact promotion usage per booking — `ReservationMoneyLine.promotionId`, new `ReservationPromotionLine`, `ReservationHostFinancials.promotions`
- Regenerated from the live spec.

## 0.2.86 — 2026-12-15

- New: `GET/PUT /v1/channels/airbnb/listings/{id}/contracts` (`get_airbnb_listing_contract`, `set_airbnb_listing_contract_reasons`) and `PUT/DELETE /v1/channels/airbnb/listings/{id}/contracts/{locale}` (`upload_airbnb_listing_contract`, `delete_airbnb_listing_contract`) — upload rental agreements to Airbnb listings per language, and follow Airbnb's review of each file
- New webhook: `listing.contract.status_changed`
- Regenerated from the live spec (automated spec refresh).

## 0.2.85 — 2026-12-15

- New: `GET /v1/channels/airbnb/listings/{id}/content-reviews` (`get_airbnb_content_reviews`) — what Airbnb flagged in a listing's house rules and checkout requests, with the exact text (`annotations`, `endIndex` inclusive) and how to fix it; `fieldTypes`, `source=live`
- `GET /v1/channels/airbnb/listings/{id}/house-rules` and `…/checkout-guide` carry `contentReview`
- New webhook: `listing.content_review.status_changed`
- Regenerated from the live spec (automated spec refresh).

## 0.2.84 — 2026-12-15

- New: `POST /v1/channels/airbnb/setup` (`airbnb_setup`) — create, add or link rooms, unlink, activate and delete Airbnb multi-unit properties
- New: `GET` / `PUT /v1/channels/airbnb/properties/{id}`
- New: `GET` / `POST` / `PATCH` / `DELETE /v1/channels/airbnb/properties/{id}/photos`
- `POST /v1/listings/{id}/publish/airbnb` accepts `airbnbPropertyId`; hotels carry `status` and `hostId`
- Regenerated from the live spec (automated spec refresh).

## 0.2.83 — 2026-12-14

- New: `GET /v1/reservations/guest-misconduct-categories`
- New: `POST /v1/reservations/{id}/guest-misconduct`
- New: `POST /v1/reservations/{id}/invalid-card`
- New: `POST /v1/reservations/{id}/no-show`
- Regenerated from the live spec (automated spec refresh).

## 0.2.82 — 2026-12-14

- Regenerated from the live spec (automated spec refresh).

## 0.2.81 — 2026-12-13

- Regenerated from the live spec (automated spec refresh).

## 0.2.80 — 2026-12-09

- Regenerated from the live spec (automated spec refresh).

## 0.2.79 — 2026-12-08

- Regenerated from the live spec: `syncEnabled` removed from the Airbnb and Booking.com listing-map requests (`map_airbnb_listing`, `map_booking_room`); the API ignores it if sent.
- Regenerated from the live spec (automated spec refresh).

## 0.2.78 — 2026-12-07

- Regenerated from the live spec: `ConnectionsApi#start_connection_import` (`POST /v1/connections/{id}/imports`) now documents PMS connections (Hostaway, Guesty, Smoobu and the rest): the `full` and `listings` scopes, PMS connection handles for `id`, and `replacedImportId` for PMS imports. The `202` body now has its own model (`StartConnectionImport202Response`). No method signature changes.

## 0.2.77 — 2026-12-06

- Regenerated from the live spec (automated spec refresh).

## 0.2.76 — 2026-12-05

- New: transaction rows (Airbnb, Vrbo and `/v1/transactions`) carry `collapsedLineCount` — on a `type: "inactive_listings"` row, how many lines on listings that are not billed it stands for.
- New: `payout.statementUnavailableReason` on transactions (`covers_inactive_listings`) says why a payout has no statement.
- New: `403 ListingInactive` on `GET /v1/transactions/{id}/statement`, `GET /v1/channels/airbnb/resolutions/{id}`, and `GET`/`DELETE` on `/v1/unit-blocks/{id}` and `/v1/group-holds/{id}` when the record belongs to an inactive listing.
- New: `PUT /v1/usage/spend-cap`
- Regenerated from the live spec (automated spec refresh).

## 0.2.75 — 2026-12-04

- Regenerated from the live spec (automated spec refresh).

## 0.2.74 — 2026-12-03

- Fixed: Expedia listing ids are strings, matching the API (`listing_id`, `unit_listing_ids`, `rate_source_listing_id` on the Expedia listing responses; `listing_ids`, `rate_source_listing_id` on Expedia property room types).
- Regenerated from the live spec.

## 0.2.73 — 2026-12-02

- New: **Expedia (beta)** — `ExpediaApi`: the Partner Central connection and Connect sign-in, properties and room types, listing sections (photos, amenities, policies, fees, rate plans), rates and availability, reservations, guest messages, reviews and payments, and publishing a listing to Expedia.
- New: listing markups take `expedia` (with `property_id`).
- Regenerated from the live spec.

## 0.2.72 — 2026-12-02

- New: several units in one booking — `units` (`ReservationUnitLine[]`: `listing_id`, optional `unit_id`, `quantity`, per-line guests) and `group_hold_id` on `ReservationCreateRequest` (`ReservationsApi#create_reservation`); `reservations` on `ReservationCreateResponse` lists every reservation created.
- New: unit blocks — `HotelsApi#list_unit_blocks`, `#create_unit_block`, `#get_unit_block`, `#delete_unit_block` (`/v1/unit-blocks`, `/v1/unit-blocks/{id}`); models `UnitBlock`, `UnitBlockCreateRequest`.
- New: group holds — `HotelsApi#list_group_holds`, `#create_group_hold`, `#get_group_hold`, `#delete_group_hold` (`/v1/group-holds`, `/v1/group-holds/{id}`); models `GroupHold`, `GroupHoldCreateRequest`, `InventoryDeleted`.
- New: `inventory` (`InventoryCapabilities`) on listing, reservation and connect-status capabilities.
- Regenerated from the live spec.

## 0.2.71 — 2026-12-02

- New: `pricing_source` (`website` | `listing`) on `Quote` from `QuotesApi#get_quote`. A workspace with no booking website now gets a quote priced from the listing's own rates, fees and taxes (`pricing_source: "listing"`, `website_id: nil`) instead of `422 quote_unavailable`. `website_id` is now nullable.
- `get_quote`: `:guests` documented; omit it to price the stay without a capacity check.
- Regenerated from the live spec.

## 0.2.70 — 2026-12-01

- New: `country` (ISO 3166-1 alpha-2) and `address` (`PostalAddress`) on the reservation's `primary_guest` (`ReservationPrimaryGuest`). Both nullable; Booking.com reports them for the booker.
- Regenerated from the live spec.

## 0.2.69 — 2026-12-01

- New: `POST /v1/reservations/{id}/confirm` — confirm (reinstate) a reservation cancelled in Repull; `confirmedIn` on `reservation.updated`.
- Regenerated from the live spec (automated spec refresh).

## 0.2.68 — 2026-12-01

- Cancel a channel booking in Repull only (`scope: "repull"` on reservations cancel); `cancelledIn` on `reservation.cancelled`.
- Regenerated from the live spec (automated spec refresh).

## 0.2.67 — 2026-12-01

- Regenerated from the live spec (automated spec refresh).

## 0.2.66 — 2026-11-30

- New: `GET /v1/sandbox`
- New: `POST /v1/sandbox`
- Regenerated from the live spec (automated spec refresh).

## 0.2.65 — 2026-11-28

- Removed (no longer in the API): `POST /v1/migrations/channex`
- Regenerated from the live spec (automated spec refresh).

## 0.2.64 — 2026-11-27

- Regenerated from the live spec (automated spec refresh).

## 0.2.63 — 2026-11-26

- Regenerated from the live spec (automated spec refresh).

## 0.2.62 — 2026-11-24

- New: tiket.com channel — 16 operations: properties and room types, rates / availability / restrictions read and write (by property or by listing, read back after every write), reservations as tiket.com sent them, content, room mapping, full calendar sync and property setup; `POST /v1/listings/{id}/publish/tiket`; and the tiket.com Connect steps (claim a Hotel ID, list rooms, map rooms). New `Repull::TiketApi` (`list_tiket_properties`, `get_tiket_property`, `list_tiket_property_rooms`, `get_tiket_availability`, `update_tiket_availability`, `get_tiket_listing_pricing`, `update_tiket_listing_pricing`, `list_tiket_reservations`, `get_tiket_content`, `map_tiket_listings`, `sync_tiket`, `tiket_setup`); `ListingsApi#publish_listing_tiket`; `ConnectApi#verify_tiket_claim`, `list_tiket_connect_rooms`, `map_tiket_connect_rooms`.
- `Reservation.source` / `platform` and `GET /v1/properties?channel=` accept `tiket`.
- tiket.com children rates are paused at tiket.com's request: a rates write that includes `childPrices` returns 422 and nothing is sent.
- Fix: the `Reservation#source` / `#platform` value for Booking.com is documented as `booking` (was `booking.com`, which the API never returns).
- Docs: tiket.com room type codes (`room_booking_id` from the tiket.com Connect rooms list) are free-form strings, kept exactly as tiket.com sends them.

## 0.2.61 — 2026-11-24

- Regenerated from the live spec (automated spec refresh).

## 0.2.60 — 2026-11-24

- New: `HospitableWebhook` schema and a `webhook` field on `Connection`, `ConnectStatus` and the `POST /v1/connect/hospitable/credentials` response: the URL the host adds in Hospitable for instant updates.
- Regenerated from the live spec (automated spec refresh).

## 0.2.59 — 2026-11-24

- Regenerated from the live spec (automated spec refresh).

## 0.2.58 — 2026-11-23

- New: `GET /v1/connect/pricelabs/session`
- New: `POST /v1/connect/pricelabs/key`
- Regenerated from the live spec (automated spec refresh).

## 0.2.57 — 2026-11-22

- New: `DELETE /v1/channels/vrbo/offers`
- New: `GET /v1/channels/airbnb/listings/{id}/cancellation`
- New: `GET /v1/channels/airbnb/listings/{id}/fees`
- New: `GET /v1/channels/airbnb/listings/{id}/house-rules`
- New: `GET /v1/channels/airbnb/listings/{id}/location`
- New: `GET /v1/channels/airbnb/listings/{id}/taxes`
- New: `GET /v1/channels/vrbo/listings/{id}/settings`
- New: `GET /v1/channels/vrbo/messaging`
- New: `GET /v1/channels/vrbo/messaging/{threadId}`
- New: `GET /v1/channels/vrbo/messaging/{threadId}/messages`
- New: `GET /v1/channels/vrbo/offers`
- New: `GET /v1/channels/vrbo/reviews`
- New: `POST /v1/channels/vrbo/messaging/{threadId}/messages`
- New: `POST /v1/channels/vrbo/offers`
- New: `POST /v1/listings/{id}/pull/vrbo`
- New: `PUT /v1/channels/airbnb/listings/{id}/cancellation`
- New: `PUT /v1/channels/airbnb/listings/{id}/fees`
- New: `PUT /v1/channels/airbnb/listings/{id}/house-rules`
- New: `PUT /v1/channels/vrbo/reviews/{id}`
- Regenerated from the live spec (automated spec refresh).

## 0.2.56 — 2026-11-21

Vrbo bookings on Airbnb's reservation endpoints: `GET /v1/channels/vrbo/reservations/{code}` (the booking as Vrbo shows it; `options=cancel|change|decline` for Vrbo's choices), `POST /v1/channels/vrbo/reservations/{code}` (accept, decline, cancel, extra charge, refund — `preview: true` returns Vrbo's own preview) and `POST /v1/channels/vrbo/alterations` (dates, times, guests, pets, price). `POST /v1/reviews/{id}/guest-review` also rates Vrbo guests (same body; Vrbo takes the ratings, not the text). The Vrbo payout ledger: `GET /v1/channels/vrbo/transactions` (every deposit with the bookings it paid, scheduled payouts) and `POST` to refresh it.

## 0.2.55 — 2026-11-21

Vrbo listing content on the Airbnb endpoints' names and verbs: `descriptions` (every language, `locale`), `details`, `permits`, `checkin-guide`, `checkout-guide`, `safety-disclosures`; photos (add, caption / move, delete, cover, order) and rooms (add, update, delete) as separate calls; the listing itself with its actions (push, unlist, relist, delete), `listings/map`, the Vrbo-only calendar (`availability`) and `connection`. Reads answer `{ data, dataFreshness }` from Repull's copy. The old section names (`description`, `property`, `registration`, `welcome-guide`, `translations`) are gone.

- New: `GET /v1/channels/vrbo/connection`
- New: `POST /v1/channels/vrbo/listings/map`
- New: `GET /v1/channels/vrbo/listings/{id}`
- New: `POST /v1/channels/vrbo/listings/{id}`
- New: `GET /v1/channels/vrbo/listings/{id}/availability`
- New: `PUT /v1/channels/vrbo/listings/{id}/availability`
- New: `GET /v1/channels/vrbo/listings/{id}/checkin-guide`
- New: `PUT /v1/channels/vrbo/listings/{id}/checkin-guide`
- New: `GET /v1/channels/vrbo/listings/{id}/checkout-guide`
- New: `DELETE /v1/channels/vrbo/listings/{id}/descriptions`
- New: `GET /v1/channels/vrbo/listings/{id}/descriptions`
- New: `PUT /v1/channels/vrbo/listings/{id}/descriptions`
- New: `GET /v1/channels/vrbo/listings/{id}/details`
- New: `PUT /v1/channels/vrbo/listings/{id}/details`
- New: `GET /v1/channels/vrbo/listings/{id}/permits`
- New: `PUT /v1/channels/vrbo/listings/{id}/permits`
- New: `DELETE /v1/channels/vrbo/listings/{id}/photos`
- New: `PATCH /v1/channels/vrbo/listings/{id}/photos`
- New: `POST /v1/channels/vrbo/listings/{id}/photos`
- New: `PUT /v1/channels/vrbo/listings/{id}/photos/cover`
- New: `PUT /v1/channels/vrbo/listings/{id}/photos/order`
- New: `DELETE /v1/channels/vrbo/listings/{id}/rooms`
- New: `POST /v1/channels/vrbo/listings/{id}/rooms`
- New: `GET /v1/channels/vrbo/listings/{id}/safety-disclosures`
- New: `PUT /v1/channels/vrbo/listings/{id}/safety-disclosures`
- Removed: `GET /v1/channels/vrbo/listings/{id}/description`
- Removed: `PUT /v1/channels/vrbo/listings/{id}/description`
- Removed: `PUT /v1/channels/vrbo/listings/{id}/photos`
- Removed: `GET /v1/channels/vrbo/listings/{id}/property`
- Removed: `PUT /v1/channels/vrbo/listings/{id}/property`
- Removed: `GET /v1/channels/vrbo/listings/{id}/registration`
- Removed: `PUT /v1/channels/vrbo/listings/{id}/registration`
- Removed: `GET /v1/channels/vrbo/listings/{id}/translations`
- Removed: `PUT /v1/channels/vrbo/listings/{id}/translations`
- Removed: `GET /v1/channels/vrbo/listings/{id}/welcome-guide`
- Removed: `PUT /v1/channels/vrbo/listings/{id}/welcome-guide`

## 0.2.54 — 2026-11-21

- New: `DELETE /v1/channels/vrbo/listings/{id}/videos`
- New: `GET /v1/channels/vrbo/listings/{id}/additional-info`
- New: `GET /v1/channels/vrbo/listings/{id}/amenities`
- New: `GET /v1/channels/vrbo/listings/{id}/booking-settings`
- New: `GET /v1/channels/vrbo/listings/{id}/cancellation`
- New: `GET /v1/channels/vrbo/listings/{id}/content`
- New: `GET /v1/channels/vrbo/listings/{id}/description`
- New: `GET /v1/channels/vrbo/listings/{id}/fees`
- New: `GET /v1/channels/vrbo/listings/{id}/house-rules`
- New: `GET /v1/channels/vrbo/listings/{id}/location`
- New: `GET /v1/channels/vrbo/listings/{id}/payment-terms`
- New: `GET /v1/channels/vrbo/listings/{id}/photos`
- New: `GET /v1/channels/vrbo/listings/{id}/pricing`
- New: `GET /v1/channels/vrbo/listings/{id}/property`
- New: `GET /v1/channels/vrbo/listings/{id}/protection`
- New: `GET /v1/channels/vrbo/listings/{id}/rates`
- New: `GET /v1/channels/vrbo/listings/{id}/registration`
- New: `GET /v1/channels/vrbo/listings/{id}/rooms`
- New: `GET /v1/channels/vrbo/listings/{id}/story`
- New: `GET /v1/channels/vrbo/listings/{id}/taxes`
- New: `GET /v1/channels/vrbo/listings/{id}/translations`
- New: `GET /v1/channels/vrbo/listings/{id}/videos`
- New: `GET /v1/channels/vrbo/listings/{id}/welcome-guide`
- New: `POST /v1/channels/vrbo/listings/{id}/videos`
- New: `PUT /v1/channels/vrbo/listings/{id}/additional-info`
- New: `PUT /v1/channels/vrbo/listings/{id}/amenities`
- New: `PUT /v1/channels/vrbo/listings/{id}/booking-settings`
- New: `PUT /v1/channels/vrbo/listings/{id}/cancellation`
- New: `PUT /v1/channels/vrbo/listings/{id}/description`
- New: `PUT /v1/channels/vrbo/listings/{id}/fees`
- New: `PUT /v1/channels/vrbo/listings/{id}/house-rules`
- New: `PUT /v1/channels/vrbo/listings/{id}/location`
- New: `PUT /v1/channels/vrbo/listings/{id}/payment-terms`
- New: `PUT /v1/channels/vrbo/listings/{id}/photos`
- New: `PUT /v1/channels/vrbo/listings/{id}/pricing`
- New: `PUT /v1/channels/vrbo/listings/{id}/property`
- New: `PUT /v1/channels/vrbo/listings/{id}/protection`
- New: `PUT /v1/channels/vrbo/listings/{id}/rates`
- New: `PUT /v1/channels/vrbo/listings/{id}/registration`
- New: `PUT /v1/channels/vrbo/listings/{id}/rooms`
- New: `PUT /v1/channels/vrbo/listings/{id}/story`
- New: `PUT /v1/channels/vrbo/listings/{id}/taxes`
- New: `PUT /v1/channels/vrbo/listings/{id}/translations`
- New: `PUT /v1/channels/vrbo/listings/{id}/welcome-guide`
- Regenerated from the live spec (automated spec refresh).

## 0.2.53 — 2026-11-20

- Regenerated from the live spec (automated spec refresh).

## 0.2.52 — 2026-11-19

- New: `GET /v1/listings/{id}/ical`
- Regenerated from the live spec (automated spec refresh).

## 0.2.51 — 2026-11-18

- Regenerated from the live spec (automated spec refresh).

## 0.2.50 — 2026-11-17

- Regenerated from the live spec (automated spec refresh).

## 0.2.49 — 2026-11-16

- Regenerated from the live spec (automated spec refresh).

## 0.2.48 — 2026-11-15

- Regenerated from the live spec (automated spec refresh).

## 0.2.47 — 2026-11-13

- New: `POST /v1/connections/{id}/imports`
- Regenerated from the live spec (automated spec refresh).

## 0.2.46 — 2026-11-12

- New: `POST /v1/workspaces/{workspaceId}/deactivate`
- New: `POST /v1/workspaces/{workspaceId}/reactivate`
- Regenerated from the live spec (automated spec refresh).

## 0.2.45 — 2026-11-12

- Regenerated from the live spec (automated spec refresh).

## 0.2.44 — 2026-11-11

- Message webhooks (`reservation.message.received`, `reservation.message.sent`, `reservation.message.updated`) now type every field they deliver: `externalThreadId`, `listingId`, `channel`, `messageId`, `externalMessageId`, `confirmationCode`, `direction`, `senderType`, `senderName`, `senderAvatar`, `translatedBody`, `isAutomated`, `aiGenerated`, `status` and `revision`. `threadId` is the numeric conversation id as a string (the old example showed `thr_…`); `reservationId` can be null.
- Regenerated from the live spec.

## 0.2.43 — 2026-11-11

- New: `GET /v1/reservations/summary` (`get_reservation_summary`) — bookings, nights, revenue, payout, average nightly rate, occupancy and cancellations for a period, optionally grouped by `month`, `listing` and/or `channel`. `as_of` gives a like-for-like pace comparison with last year.
- Reservation `listing_name`: the listing's name next to its id, on list, get and reservation webhooks.
- Regenerated from the live spec (also picks up the latest listing, markup and message changes).

## 0.2.42 — 2026-11-08

- Booking.com: `PUT /v1/channels/booking/availability` with `type: "derived-pricing"` now has a typed item, `BookingDerivedPricingUpdate`: `roomId`, `rateId`, `leadingOccupancy` and `occupancies[]` (`BookingOccupancyRule`: `persons`, `additional` or `percentage`, `round`). The response is `BookingDerivedPricingWriteResponse`, with the rules read back from Booking.com. A restriction-only `availability` write returns `BookingRestrictionWriteResponse`, which includes a read-back.
- Booking.com restrictions: `maxStay`/`maxStayArrival` are 0–90 and `minStay`/`minStayArrival` are 0–91. A value outside that range returns `422 restriction_out_of_range`.
- `GET /v1/channels/booking/properties/{id}/rooms`: rates carry `occupancyPricing`. Verification reports carry `rowsOmitted`. Regenerated from the live spec.

## 0.2.41 — 2026-11-06

- Conversations: `POST /v1/conversations/{id}/messages` takes an optional `account` — on Airbnb, send as exactly that connected account (the listing's owner or one of its co-hosts). Never swapped for another account: if it is disconnected or not on the listing, nothing is sent and the error says why.
- Conversations and listings carry `airbnbAccess` (new `AirbnbAccess` model): `defaultAccount` — the account that sends when none is named — and `accounts[]` with `account`, `name`, `role` (owner/cohost), `state` (connected/disconnected/never_connected) and `disconnectedAt`. Regenerated from the live spec.

## 0.2.40 — 2026-11-05

- Listings: `GET /v1/listings/{id}` returns `latitude` and `longitude` — the map pin in decimal degrees, as strings (null when the listing has no coordinates).
- Conversations: `account` is now documented on `GET /v1/conversations/{id}`. Regenerated from the live spec.

## 0.2.39 — 2026-11-03

- Availability: each day on a listing with units (Cloudbeds/Mews room type, Guesty multi-unit listing) carries `units: [{ id, available }]` — which unit is free that night.
- Listings: `parent` on a unit of a Guesty multi-unit listing; `units[].listingId` (the unit's own listing).

## 0.2.38 — 2026-11-03

- Channel health `status` can now be `unknown`: the health numbers could not be read at that moment (HTTP 200, `message` gives the reason). Regenerated from the live spec.

## [0.2.37] - 2026-10-31

### Added
- `Reservation#access_codes` (`ReservationAccessCode`): door codes from the PMS's lock manager (Guesty Locks Manager) — `code`, `type` (`guest` / `backup` / `other`), `status`, `valid_from`, `valid_until`, `locks`, `source`, `updated_at`. `nil` when codes are not read for the reservation.
- `Reservation#pms_reservation_id`: the PMS's own reservation id (e.g. Guesty `_id`).
- `ListingChannel#account`: which connected account each listing channel belongs to; `account.disconnected` payloads carry the account's `listings`.
- `ConnectApi#submit_ciirus_credentials` (`POST /v1/connect/ciirus`).

### Changed
- Regenerated from the live spec. `scripts/regen.sh` now carries the current gem version (it was resetting `VERSION` to 0.2.34).

## [0.2.36] - 2026-10-23

### Added
- Listing expansions on `ListingsApi#list_listings` / `#get_listing`: pass `include: 'rooms,policies,rules,pricing,fees,taxes,photos'` (comma-separated, combinable with `content` / `details`). `Listing` gains `rooms` (`ListingRoom`), `policies` (`ListingPolicies`), `rules` (`ListingRules`), `pricing` (`ListingPricingSettings`), `fees` (`ListingFee`), `taxes` (`ListingTax`) and `photos` (`ListingContentPhoto`). Fees and taxes carry `charged_per` (`ChargePer`: `stay`, `night`, `guest`, `guest_night`); rules carry `allows_booking_requests` and `instant_book`.

### Changed
- Removed the stale `PlumguideApi` spec left over from 0.2.35.
- Regenerated from the live spec (also picks up `POST /v1/migrations/channex` and the `booking.unacknowledged`, `channel.degraded`, `channel.sync.failed` and `reservation.thread.assigned` webhook events).

## [0.2.35] - 2026-10-22

### Added
- `Property#address_details` (`PostalAddress`) on list/get properties: `line1`, `line2`, `city`, `state`, `postalCode`, `countryCode`. `line2` carries the apartment / unit number. The existing `address` string and `city` are unchanged.
- `ListingAddress` gains `line1`, `line2`, `state`, `postal_code`, `country_code` next to `street` and `city`.

### Changed
- Regenerated from the live spec (also picks up the Plum Guide channel hidden until certified, and `calendar.updated` removed from webhook events).

## [0.2.34] - 2026-10-16

### Added
- Listing promotions — Airbnb and Booking.com in one model: `Repull::PromotionsApi` (`list_listing_promotions`, `create_listing_promotion`, `get_listing_promotion`, `update_listing_promotion`, `delete_listing_promotion`, `refresh_listing_promotions`, `get_listing_promotion_catalog`, `bulk_listing_promotions`). Guide: https://repull.dev/docs/promotions
- `listing.updated` area `promotions`.
- `ReservationMoneyLine#promotion_type` on discount lines produced by an Airbnb promotion.

## [0.2.33] - 2026-10-16

### Added
- Account import status: `Connection.import` carries each connected account's latest import run, and `GET /v1/connections/{id}/imports` lists an account's runs (`AccountImport`, `AccountImportStage`, `AccountImportCounts`). New webhook events `account.import.started`, `account.import.completed` and `account.import.failed`.
- Airbnb resolutions: `GET` and `POST /v1/channels/airbnb/resolutions`, `GET /v1/channels/airbnb/resolutions/{id}` (`Resolution`).
- `GET /v1/transactions/{id}/statement`.

Regenerated from the live spec.

## [0.2.32] - 2026-10-14

Regenerated against the live `https://api.repull.dev/openapi.json`:

- Reservations (`Reservation` and the `ReservationWebhookObject` on every `reservation.*` webhook) now carry `conversationId`, `externalThreadId` and `inquiryId`: the conversation the booking belongs to (the same id from inquiry through pre-approval to the confirmed booking) and the inquiry it came from.
- Reservations also carry `guestNotes`: what the guest wrote with the booking (on Booking.com, the estimated arrival time and special requests).
- Picks up any other spec changes since the previous release.

## [0.2.31] - 2026-10-13

Regenerated against the live `https://api.repull.dev/openapi.json`:

- New `GET /v1/hotels` and `GET /v1/hotels/{id}`: hotels and their room types, with room counts. Listings carry `kind`, `hotel` and `unitCount`.
- New `GET /v1/workspaces`: the customer workspaces your account has opened (`Workspace`).
- New `GET /v1/billing`: plan, request limits, usage this period and `manageUrl`. `POST /v1/billing` takes `plan` and returns `checkoutUrl`.
- `POST /v1/connect` accepts `includeRequestOnly`, so the picker also lists PMSs available on request.
- Zeevou and RentalReady Connect callbacks.

## [0.2.30] - 2026-10-03

Regenerated against the live `https://api.repull.dev/openapi.json`. Spec examples no longer use real reservation, host or listing data: sample confirmation codes, host names and listing names are now fictional (`HMEXAMPLE1`, `Casey`, `Lakeview Loft`). No API changes.

## [0.2.29] - 2026-10-03

Regenerated against the live `https://api.repull.dev/openapi.json` — the PMS API surface for connected Guesty and Hostaway accounts:

- New `Repull::GuestsApi#update_guest` (`PATCH /v1/guests/{id}`, body `GuestUpdateRequest`, returns `GuestUpdateResponse`, optional `idempotency_key:`): change a guest's `first_name`, `last_name`, `email`, `phone` or `language`. A guest linked to a connected PMS is changed there first; `pms` lists each PMS written to.
- `GuestCreateRequest#provider`: also create the guest in a connected PMS; `GuestCreateResponse#pms` carries the PMS's guest id (`external_id`).
- New `Repull::PmsCapabilities`, returned as `capabilities.pms` on `Listing` (`GET /v1/listings/{id}`) and `ConnectStatus` (`GET /v1/connect/{provider}`): review replies, request accept/decline and pre-approval, listing content sections, guest create/update, message channel and attachments, calendar writes, payments and tasks.
- `Review#pms` and the review reply response's `pms`: the PMS a review was read from, and the PMS the reply went through.
- `ListingContentUpdateResponse#pms`: per-section outcome when a PMS manages the listing.
- `SendMessageRequest#channel` accepts a PMS's own channel names on PMS-relayed conversations.
- The guest contact model is now generated as `GuestUpdateResponseContactsInner` (same shape, shared by create and update); `GuestCreateResponseContactsInner` is gone.

## [0.2.28] - 2026-10-03

Regenerated against the live `https://api.repull.dev/openapi.json`:

- New `Repull::ConnectApi#submit_track_credentials` (`POST /v1/connect/track/credentials`, with `SubmitTrackCredentialsRequest` / `SubmitTrackCredentialsRequestCredentials`): connect a Track (TRACK Hospitality Software) account with `domain`, `api_key`, `api_secret` and optional `key_type` (`server` / `channel`), `auth_mode` (`hmac` / `basic`), `hmac_realm`, `secret_is_base64`, `payment_type_id`, `move_reason_id`.
- New `Repull::ConnectApi#recheck_booking_extranet_login` (`POST /v1/connect/booking-extranet-login/recheck`) and `#resume_connect` (`GET /v1/connect/resume`).
- Track listed in the per-PMS reservation write tables.

## [0.2.27] - 2026-10-02

Regenerated against the live `https://api.repull.dev/openapi.json`:

- New `Repull::ReservationsApi#quote_reservation` (`POST /v1/reservations/quote`, with `Repull::ReservationQuoteRequest` / `Repull::ReservationQuoteResponse`): price a stay and check availability in the PMS without booking. `available == false` is an answer; read `restrictions`.
- `Repull::ReservationCreateRequest` (used by `#create_reservation`) gains the PMS booking fields `adults`, `children`, `notes`, `total_price`, `unit_id`, `status` (`confirmed` / `tentative`), `send_confirmation_email`.
- Reservation write responses (create / update / cancel) carry a `pms` block describing what the PMS did with the write.
- `capabilities.reservations` on listing and connection responses (`create`, `change`, `cancel`, `quote`…).
- Connections expose `action` and `fixUrl`; Smoobu credentials accept `apiSecret`; new error codes (`pms_not_linked`, `pms_write_unsupported`, …).

**Type change (patch release):** reservation, listing and guest ids on reservation write responses (`id`, `listingId`, `guestId`) are now typed as strings, where they were integers. The API returns them as strings; code that treated them as integers must convert.

## [0.2.21] - 2026-09-25

Regenerated against the live `https://api.repull.dev/openapi.json`:

- `GET /v1/listings/{id}/markups` and `PUT /v1/listings/{id}/markups` — a listing's markup per channel (Airbnb per listing, Booking.com per property), as a percentage; prices are re-sent to the channel on change.
- The `markup` field on Airbnb connections and Booking.com properties is documented as a fraction (`"0.35"` = +35%).
- `/v1/properties` is documented as the older name for `/v1/listings`.

## [0.2.20] - 2026-09-25

Regenerated against the live `https://api.repull.dev/openapi.json`:

- `Reservation.statusDetail` now says how every `cancelled` reservation ended: `declined`, `request_expired`, `request_voided`, `verification_failed`, `hold_voided`, `cancelled_by_guest`, `cancelled_by_host`, `cancelled_by_platform` — the same on `GET /v1/reservations` and in reservation webhooks.

## [0.2.19] - 2026-09-24

Regenerated against the live `https://api.repull.dev/openapi.json` (210 operations):

- `POST /v1/channels/booking/listings/map` — map a Booking.com room to a listing with an API key; the property's reservations import automatically.
- `/v1/channels/booking/content` rebuilt on Booking.com's Property Management APIs — types `photos`, `facilities`, `description`, `settings`, `policies`, `licences`, `checkin_methods`, `contacts`.
- `/v1/channels/booking/setup` — `check-readiness` and `advance` return `blockers`; `create-property` accepts `contact`.
- `PUT /v1/listings/{id}/content` — `rooms` (with beds) and `checkoutTasks`; `weeklyDiscount`/`monthlyDiscount` are percentages.
- `GET /v1/channels/booking/availability` and `…/listings/{id}/pricing` read per room by default.

## [0.2.18] - 2026-09-24

Regenerated against the live `https://api.repull.dev/openapi.json` (202 → 209 operations).

### Added
- **Repull Migrate** — `Repull::MigrateApi`: `list_migrations`, `get_migration`, `get_migration_report`,
  `get_migration_channel_map`, `run_migration_import`, `check_migration_cutover`, `cutover_migration`,
  `delete_migration`.
- `create_connect_session` accepts `purpose: 'migrate'`, `workspace`, `copy` and `scope`; the session returns `workspace_id`.
- `migration.completed` / `migration.failed` webhook events; child-workspace events carry `workspace_id`.
- `ConnectProvider#migration_capabilities`.

### Changed
- Airbnb permits write takes Airbnb's submission shape (`flow_slug` + `answers` keyed by `answer_key`).

### Removed
- `get_atlas_health` (endpoint retired).

## [0.2.17] - 2026-09-23

### Added

- **Regenerated against the live spec (199 → 202 operations, none removed).**
- **Market state** — `ListingsApi#take_listing_online` / `#take_listing_offline` (`POST /v1/listings/{id}/online|offline`). Takes a listing off sale, or puts it back, on every connected channel in one call. Not the same as deactivating in Repull: going offline stops the listing taking bookings but leaves billing, plan limits and API access untouched; `active: false` does the opposite. The answer is per channel item — read each `ChannelMarketStateItem#ok`, because channels fail independently and a partial result is the ordinary outcome. Models: `ListingMarketStateRequest`, `ListingMarketStateResponse`, `ChannelMarketStateItem`.
- **Booking.com unlist / relist** — `BookingComApi#booking_property_action` (`POST /v1/channels/booking/properties/{id}`; `id` is a Repull listing id, not a hotel id). Booking.com has no unlist, so `unlist` closes the mapped room across the forward window; `relist` re-syncs the true calendar rather than opening everything, so genuinely blocked dates stay blocked. Pass `hotel_id` when the listing maps to several properties, or the call is refused with `409 ambiguous_booking_mapping` and nothing is written. Models: `BookingPropertyActionRequest`, `BookingPropertyActionResponse`.
- **Booking.com setup actions** — `POST /v1/channels/booking/setup` gains `create-property`, `add-room`, `add-unit`, `advance`.
- **Listing address + room type on create** — `ListingCreateRequest` gains `room_type_category`, `property_type_category`, `postal_code` (plus the `zipcode` alias); `ListingContentUpdateRequestAddress` gains `state` and `postal_code`. Airbnb refuses to activate a listing that has not stated a room type.
- **Publish diagnostics** — `ListingPublishStatusChannel#push_error` (the channel's own reason for the last failed push, verbatim), `ListingPublishStatusConnection#locked_fields`, `ListingPublishStatusResponse#address_readiness` (`ListingAddressReadiness`).
- **Publish results** — new `BookingPublishResult` / `BookingPublishSectionError`; `AirbnbPublishResult` gains `live` and `warnings`. `published: true` with `live: false` is a real and common outcome — content landed but activation never ran; `warnings` says why. `nil` is not `false`.
- **Errors** — the error envelope gains `previous_code`.

### Changed

- `ListingPublishResponse` is now `ListingPublishBookingResponse` (the model behind `POST /v1/listings/{id}/publish/booking`); the old name is gone.

## [0.2.16] - 2026-09-22

### Added

- **Regenerated against the live spec (191 → 199 operations, none removed).**
- **Inquiries** — `ConversationsApi#list_inquiries` (`GET /v1/inquiries`; `status` defaults to `open`, `all` for every state).
- **Pre-approval** — `ConversationsApi#preapprove_conversation` (`POST /v1/conversations/{id}/pre-approval`, optional `block_instant_booking`).
- **Special offers** — `ConversationsApi#create_conversation_special_offer` / `#get_conversation_special_offer` / `#withdraw_conversation_special_offer` (`POST`/`GET`/`DELETE /v1/conversations/{id}/special-offers[/{offerId}]`), plus `AirbnbApi#get_airbnb_offer` (`GET /v1/channels/airbnb/offers?offerId=`).
- **Booking requests** — `ReservationsApi#accept_reservation_request` / `#decline_reservation_request` (`POST /v1/reservations/{id}/accept|decline`).
- **Message attachments** — `SendMessageRequest#attachments` (1–5 `SendMessageAttachment`s by public `https://` URL) on `ConversationsApi#send_conversation_message`; the response carries `SentAttachment`s.
- **Webhooks** — `WebhookEventType` gains `reservation.request.created`, `reservation.request.updated`, `inquiry.created`, `inquiry.updated`; models `ReservationRequestCreatedEvent`, `ReservationRequestUpdatedEvent`, `InquiryCreatedEvent`, `InquiryUpdatedEvent`, `InquiryWebhookObject`.
- `Reservation` gains `status_detail` (`request_expired`) and `respond_by`.

### Changed

- `AirbnbApi#airbnb_reservation_action(code, airbnb_reservation_action_request, opts = {})` — the spec now marks the request body as required, so it is a positional argument instead of `opts[:body]`.

## [0.2.15] - 2026-09-18

### Added

- **Regenerated against the live spec (175 → 191 operations).** New Airbnb listing content write surface, plus a manual pull-from-Airbnb operation.
- **Airbnb booking settings** — `AirbnbApi#get_airbnb_booking_settings` / `#update_airbnb_booking_settings` (`GET`/`PUT /v1/channels/airbnb/listings/{id}/booking-settings`). Covers cancellation policy (including non-refundable), instant book, advance notice, booking window, check-in/check-out windows, and preparation time.
- **Airbnb listing details** — `AirbnbApi#get_airbnb_listing_details` / `#update_airbnb_listing_details` (`GET`/`PUT .../details`). Property type, room type, quiet hours, check-in method, and the `lockedFields` Airbnb will not let this listing change.
- **Airbnb permits** — `AirbnbApi#list_airbnb_listing_permits` / `#update_airbnb_listing_permits` (`GET`/`PUT .../permits`).
- **Airbnb safety disclosures** — `AirbnbApi#list_airbnb_listing_safety_disclosures` / `#update_airbnb_listing_safety_disclosures` (`GET`/`PUT .../safety-disclosures`).
- **Airbnb per-locale descriptions** — `AirbnbApi#update_airbnb_listing_descriptions` (`PUT .../descriptions`), for non-primary-locale content (the existing publish flow only pushes the primary locale).
- **Airbnb photo management** — `AirbnbApi#update_airbnb_listing_photo` (`PATCH .../photos`), `#reorder_airbnb_listing_photos` (`PUT .../photos/order`), `#set_airbnb_listing_cover_photo` (`PUT .../photos/cover`).
- **Airbnb rooms + amenities** — `AirbnbApi#update_airbnb_listing_room` (`PUT .../rooms`), `#update_airbnb_listing_amenities` (`PUT .../amenities`).
- **Airbnb alteration cancel** — `AirbnbApi#cancel_airbnb_alteration` (`POST /v1/channels/airbnb/alterations/{id}/cancel`), alongside the existing accept/reject.
- **Manual Airbnb pull** — `ListingsApi#pull_listing_from_airbnb` (`POST /v1/listings/{id}/pull/airbnb`), typed `ListingPullResponse`.
- `?include=thumbnail` now works on **both** listing list endpoints — `ListingsApi#list_listings` and `AirbnbApi#list_airbnb_listings` — guaranteeing `thumbnailUrl` on every row, including reduced inactive ones.
- `AirbnbConnection` gains `syncCategory` (Airbnb's own per-listing API sync decision — `sync_all` / `sync_rates_and_availability` / `none`) and `writable` (`false` exactly when `syncCategory` is `none`), plus `lockedFields`, `accountId`, `accountName`, `hostName` (`hostId`/`hostName` kept as compatibility aliases for `accountId`/`accountName`).
- `AirbnbDataFreshness.accounts` (`AirbnbAccountFreshness`) — per-connected-account freshness verdict, so one disconnected host no longer marks the whole response stale (`stale` becomes `false` with `reason: partial_account_staleness` instead).
- `Reservation.checkInTime` / `Reservation.checkOutTime` — local `HH:MM` check-in/check-out time in the property's own timezone.
- New error code `listing_not_api_connected`, with `ErrorError.listingId` / `.airbnbListingId` / `.syncCategory` — returned when a write targets a listing Airbnb has not authorized for API sync.
- Typed `AirbnbPublishResult.lockedFields` on the publish response.

### BREAKING

- `AirbnbApi#create_airbnb_alteration` request model renamed: `CreateAirbnbAlterationRequest` → `AirbnbAlterationCreateRequest`. The old class is removed.
- `ListingsApi#publish_listing_to_airbnb` now returns the newly-typed `ListingPublishAirbnbResponse` instead of the generic `ListingPublishResponse`. (`ListingPublishResponse` itself is unchanged and still used by the non-Airbnb-specific publish endpoint.)

## [0.2.14] - 2026-09-15

### Added

- **Regenerated against the live spec (174 → 175 operations).**
- `ListingsApi#set_listings_status` — `POST /v1/listings/status`. Activate or deactivate up to 500 listings in one all-or-nothing call. New models `ListingStatusBatchRequest` (`listing_ids`, `active`) and `ListingStatusBatchResponse` (`active`, `updated`, `unchanged`).
- `ConnectApi#delete_connection(provider, account_id: ...)` — optional `accountId` query param on `DELETE /v1/connect/{provider}`, required when a workspace has more than one account for the provider. Typed `DeleteConnection200Response` (`disconnected`, `provider`, `account_id`, `listings_deactivated`); the account's listings are deactivated, not deleted.
- `ConnectStatus#accounts` (`ConnectStatusAccountsInner`) — every Airbnb account the workspace has connected.
- New `403 listing_inactive` error response, declared on 83 operations.
- Airbnb calendar operations gain `busy_subtype`; `AirbnbPricingWriteRequest` LOS `records` are now typed (`AirbnbPricingWriteRequestRecordsInner`).

### Changed

- Lists default to active listings: `GET /v1/listings` accepts `status=active|inactive|archived|all`, `GET /v1/properties` accepts `status=active|inactive|all`. Inactive rows carry identity fields only; reading or writing an inactive listing returns `403 listing_inactive`.
- Airbnb calendar writes (`PUT .../pricing`, `PUT .../availability`) validate more strictly (unknown fields such as `price` are refused with `422 invalid_params`) and declare new errors: `422 airbnb_rejected`, `403 connection_reauth_required`, `429 airbnb_rate_limited`.
- Sending `accessType` to `POST /v1/connect/airbnb` now locks the consent screen to that tier; omit it to let the host choose.

### Deprecated

- Booking.com webhooks endpoints (`GET`/`POST`/`DELETE /v1/channels/booking/webhooks`) are deprecated and always return `403`.

### Fixed

- Removed the stale generated `spec/api/ai_api_spec.rb`, which tested the long-removed `AIApi` and failed `rspec` on every run.

## [0.2.13] - 2026-09-11

### Fixed

- **Regenerated against 19 schema corrections merged into the live spec.** Path/operation inventory is unchanged (124 paths / 174 operations) — only shapes changed:
  - 10 fields renamed snake_case → camelCase on the wire (`data_freshness`→`dataFreshness`, `last_synced_at`→`lastSyncedAt`, `fix_url`→`fixUrl`, `next_cursor`→`nextCursor`, `has_more`→`hasMore`, `monthly_requests`→`monthlyRequests`, `daily_ai_requests`→`dailyAiRequests`, `daily_ai`→`dailyAi`, `dynamic_pricing_listings`→`dynamicPricingListings`, `resets_at`→`resetsAt`). The Ruby attribute names stay snake_case (Ruby convention); `attribute_map` now maps each to the correct camelCase JSON key.
  - 3 list responses changed from `{data, pagination}` envelopes to bare arrays: `BookingComApi#list_booking_properties` now returns `Array<BookingProperty>`, `BookingComApi#list_booking_conversations` now returns `Array<BookingConversation>`, `VrboApi#vrbo_listings_get` now returns `Array<VrboListing>`. The now-unused wrapper models (`BookingPropertyListResponse`, `BookingConversationListResponse`, `VrboListingListResponse`) were dropped.
  - 4 id fields changed integer → string: `AirbnbAlteration.id`, `AirbnbAlteration.reservationId`, `AirbnbConnection.id`, `AirbnbListing.listingId`.
  - `Property.latitude` / `Property.longitude` changed number → string.

### Notes

- `scripts/check-spec-freshness.py` now compares schema shapes (not just operation counts) and confirms zero drift post-regen.

## [0.2.12] - 2026-09-11

### Added

Four new write operations, present in `lib/repull/`:

- `GuestsApi#create_guest` (`POST /v1/guests`)
- `ReservationsApi#create_reservation` (`POST /v1/reservations`)
- `ReservationsApi#update_reservation` (`PATCH /v1/reservations/{id}`)
- `ConversationsApi#send_conversation_message` (`POST /v1/conversations/{id}/messages`)

### Notes

- Operation-set parity with the live spec verified programmatically post-regen: 174 = 174, zero diff (path count unchanged at 124 — these are new methods on existing paths).

## [0.2.11] - 2026-09-11

### Fixed

- **Synced OpenAPI spec to the live API** (102 → 124 paths). The checked-in `openapi/v1.json` snapshot had drifted from `https://api.repull.dev/openapi.json`.

### Removed

- **Sandbox endpoints and generated code.** `/v1/sandbox/reset` and `/v1/sandbox/seed` were removed from the live API (both now 404; `sk_test_` keys now return 401). Deleted the dead generated surface: `Repull::SandboxApi` and its models (`SandboxFixtureRef`, `SandboxResetResult`, `SandboxResetResultDeleted`, `SandboxSeedResult`) plus their docs pages. Updated the README to stop recommending `sk_test_` keys.

### Added

24 previously-generated-but-unreachable operations, now present in `lib/repull/`:

- `AvailabilityApi#availability_batch_post` (`POST /v1/availability/batch`)
- `AirbnbApi` alteration accept/decline (`POST /v1/channels/airbnb/alterations/{id}/accept`, `.../decline`)
- `BookingComApi#booking_properties_id_rooms_get` (`GET /v1/channels/booking/properties/{id}/rooms`)
- `ConnectApi` credentials-based connect for Beds24, BookingSync, Guesty, Hospitable, Hostaway, iGMS, Lodgify, OwnerRez, Smoobu, VRBO (`POST /v1/connect/{provider}/credentials`)
- `ConnectApi#booking_callback_get` (`GET /v1/connect/booking/callback`)
- `HealthApi` subsystem checks: Atlas, Auth, per-channel, MCP, Webhooks
- `ListingsApi` photo endpoints (`GET/POST /v1/listings/{id}/photos`, `POST /v1/listings/{id}/photos/upload-url`)
- `QuotesApi#quotes_post` (`POST /v1/quotes`)
- `ReviewsApi#reviews_id_reply_post` (`POST /v1/reviews/{id}/reply`)

### Notes

- `scripts/regen.sh` now also patches a missing `id` path-parameter declaration on `POST /v1/reviews/{id}/reply` in the fetched spec (openapi-generator's spec validator rejected the live spec as published). Remove that patch once the live spec declares the parameter itself.
- Path-set parity with the live spec verified programmatically post-regen: local and live `paths` keys are set-equal (124 = 124, zero diff).

## [0.2.6] - 2026-06-25

### Added

- **`Property#channels` accessor.** `Array<String>` of the OTAs/channels a property is actively published on (e.g. `airbnb`, `booking`, `vrbo`). Empty array when the property has no active channel links.
- **`channel` filter on `GET /v1/properties`.** Pass `channel:` to `PropertiesApi#properties_get` to return only properties published on that channel.

## [0.2.5] - 2026-06-24

### Added

- Add `messaging` Airbnb Connect access scope (read + send guest messages, no property management).

## [0.2.4] - 2026-05-15

### Added

- **`listings_limit_exceeded` (402) error type** for plan-listings cap enforcement. The API now returns `402 Payment Required` with `error.code = "listings_limit_exceeded"` when a customer is over their tier's active-listing cap (free=5, starter=50, custom=unlimited). Unlike 429, this is NOT a "wait and retry" condition — `Retry-After` is not set. Recovery paths: `DELETE` listings to fall under the cap, or upgrade at `repull.dev/dashboard/billing`. `/v1/health`, `/v1/usage/*`, and any `DELETE` are exempt. The 402 envelope mirrors `rate_limit_exceeded` and adds `tier`, `limit`, `active_listings`, `upgrade_url`. Tracks repull-api PR #66.

## [0.2.3] - 2026-05-09

### Added

- **`Listing#content` and `Listing#details` accessors.** Optional, populated only when the caller passes `?include=content` or `?include=details` on listing read endpoints. Sourced from `listings_descriptions` (en locale) and `listings_details` respectively. Field absent = caller did not opt in; field `null` = no row stored.
- **`Repull::ListingDetails` model.** New schema for the structured details payload returned by `?include=details`.

## [0.2.0] - 2026-05-02

### Changed (breaking)

This release locks the Repull SDK against the canonical, AI-agent-friendly response envelope shipped on `api.repull.dev`. All breaking changes are deliberate and consumers should expect to update wire-format readers.

- **Pagination canonical envelope.** All list endpoints now return `{ data: [...], pagination: { next_cursor, has_more, total? } }`. The `pagination` block guarantees `next_cursor` and `has_more` (both required); `total` is opt-in via a request flag. Replace any code that read top-level arrays or legacy keys (`markets`, `total_in_filter`, `data` aliases, etc.).
- **camelCase field names everywhere.** Every property on every model is camelCase across all responses, requests, and webhook payloads. Snake_case Ruby accessors map to camelCase JSON via the generator's existing attribute-map layer — no consumer code change is required for accessor names, but raw-hash consumers (e.g. anyone reading `body['next_cursor']`) must switch to camelCase keys (`body['nextCursor']`).
- **All IDs are string-typed.** `Reservation.id`, `Property.id`, `Guest.id`, `Connection.id`, `Webhook.id`, etc. are now `String` (not numeric). Stop coercing to `Integer`. Schema-side this is reflected at `components.schemas.Reservation.id.type = "string"`.
- **`POST /v1/connect/airbnb` response field renamed.** `oauth_url` (snake) / `oauthUrl` (camel) is now simply `url`. Consumers that read `response.oauth_url` must switch to `response.url`.
- **`GET /v1/markets` envelope normalized.** `markets` → `data`; `total_in_filter` → `pagination.total`. The endpoint now matches the canonical envelope used by every other list endpoint.
- **`GET /v1/reviews/{id}` returns the bare `Review` object.** No more `{ review: {...} }` wrapper. Read fields directly off the response (`response.id`, `response.rating`, etc.).
- **`/v1/channels/airbnb/*` endpoints now return canonical envelope.** All Airbnb channel list endpoints (reservations, listings, conversations, etc.) now return `{ data, pagination }` like the rest of the API. Single-resource GETs return the bare object.

### Added

- **Self-documenting error envelope.** Every 4xx/5xx response now ships with structured fields designed for LLM self-recovery: `error.code` (stable identifier), `error.message`, `error.fix` (exact recovery steps), `error.docs_url`, `error.request_id`, plus parameter-specific fields when applicable (`error.field`, `error.value_received`, `error.valid_values`, `error.did_you_mean`, `error.retry_after`). Reflected in the `Error` and `ErrorError` model surface.
- **Rate-limit headers exposed on every response.** `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset`, `X-RateLimit-Policy`, plus `Retry-After` on 429s. Default policy: 600 requests / 60 seconds, sliding window, per API key. Consumers should honor `Retry-After` and back off with jitter.
- **`X-Request-ID` correlation.** Every response carries `X-Request-ID` (also embedded as `error.request_id` on failures). Set the header on the inbound request to forward your own trace id; we'll echo it back. Format: `^[\w.-]{1,128}$`.
- **`X-Schema` reshape header.** Send `X-Schema: <name>` on any read endpoint to apply a workspace-scoped field-mapping schema to the response. Sending `native` (or omitting the header) returns the canonical shape.
- **Schema CRUD API** (carried forward from 0.1.2): `Repull::SchemaApi` — `create_custom_schema`, `list_custom_schemas`, `get_custom_schema(id)`, `update_custom_schema(id, ...)`, `delete_custom_schema(id)`.
- **New detail endpoints** for individual resources across reservations, listings, guests, conversations, reviews, and webhook deliveries.
- **API key prefix.** `sk_test_` for sandbox, `sk_live_` for production.
- **`pagination.total` opt-in.** Pass the appropriate request flag to receive a `total` count in the pagination envelope (off by default to keep list endpoints fast).
- **Strict params.** Typo'd or unknown query parameters now return a 400 with `error.code = "invalid_params"` and `error.did_you_mean` suggestions, instead of being silently ignored.

### Notes

- Generated from `https://api.repull.dev/openapi.json` via `openapi-generator-cli` 7.22.0.
- See `scripts/regen.sh` for the regen flow.
- Stale generator-artifact spec files (e.g. `v1_webhooks_test_post_request_spec.rb` referencing `Repull::V1WebhooksTestPostRequest`) have been removed; the actual model is `Repull::TestWebhookRequest`. The full spec suite (168 examples) is green.

## [0.1.2] - 2026-05-02

### Added
- **Custom Schemas API** (`Repull::SchemaApi`) — five new operations to create, list, retrieve, update, and delete workspace-scoped field-mapping schemas:
  - `create_custom_schema`
  - `list_custom_schemas`
  - `get_custom_schema(id)`
  - `update_custom_schema(id, ...)`
  - `delete_custom_schema(id)`
- New models: `CustomSchema`, `CustomSchemaCreate`, `CustomSchemaUpdate`, `CustomSchemaSummary`, `CustomSchemaListResponse`, `CustomSchemaCreateResponse`, `CustomSchemaDeleteResponse`. (The `mappings` field is represented as `Hash<String, String>` directly.)
- Custom schemas reshape `native` read responses to a workspace's preferred field names. Apply one per request via the `X-Schema: <name>` header on any read endpoint. Sending a header value of `native` (or omitting it) returns the canonical shape.

### Changed (breaking)
- **Reservation shape drift fixed.** The `Reservation` model has been regenerated against the current OpenAPI spec. Consumers parsing reservations defensively (e.g. checking field presence) will be unaffected; consumers depending on the previous field set should diff `docs/Reservation.md` against v0.1.1.
- Regenerated affected APIs: `ConversationsApi`, `GuestsApi`, `ListingsApi`, `ReservationsApi`, `ReviewsApi`.

### Notes
- Generated from `https://api.repull.dev/api/repull/openapi.json` via `openapi-generator-cli` 7.22.0.
- See `scripts/regen.sh` for the regen flow.

## [0.1.1] - earlier

- Adds `Conversations`, `Guests`, `Reviews` APIs.
- Cursor-paginated reservations.

## [0.1.0] - initial

- Initial Ruby SDK generated from OpenAPI.
