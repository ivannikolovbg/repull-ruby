# Repull::BookingSetupRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **action** | **String** |  |  |
| **listing_id** | **Integer** | Repull listing id — required for &#x60;create-property&#x60;, &#x60;add-room&#x60; and &#x60;add-unit&#x60;. NOT a Booking.com Hotel ID. &#x60;listingId&#x60; is accepted as an alias. | [optional] |
| **property_id** | **String** | Booking.com Hotel ID — required for &#x60;add-room&#x60;, &#x60;add-unit&#x60;, &#x60;advance&#x60;, and the readiness/open/contacts/policies actions. | [optional] |
| **room_id** | **Integer** | Booking.com room id — required for &#x60;add-unit&#x60;. &#x60;GET /v1/channels/booking/properties/{listingId}/rooms&#x60; lists them. &#x60;roomId&#x60; is accepted as an alias. | [optional] |
| **legal_entity_id** | **Integer** | Optional override for &#x60;create-property&#x60;. Omit it: the legal entity this workspace already uses is resolved automatically. An id that carries another workspace&#39;s properties is refused with &#x60;403 legal_entity_not_yours&#x60;. &#x60;legalEntityId&#x60; is accepted as an alias. | [optional] |
| **legal_entity** | [**BookingSetupRequestLegalEntity**](BookingSetupRequestLegalEntity.md) |  | [optional] |
| **name** | **String** | &#x60;create-property&#x60;: the property name guests see on Booking.com. Default: the listing&#39;s guest title. 3–255 characters, no emoji, none of &#x60;| &lt; &gt;&#x60;, not all capitals. Rename later with &#x60;PATCH /v1/channels/booking/properties/{id}&#x60;. &#x60;propertyName&#x60; is accepted as an alias. | [optional] |
| **property_category** | **Integer** | &#x60;create-property&#x60;: Booking.com property category, e.g. 201 Apartment, 220 Holiday home, 213 Villa, 228 Chalet, 206 Resort. It decides the room&#39;s type (an Apartment property gets an Apartment room). Default: the category of the Booking.com property this listing is already on, else the listing&#39;s property type. &#x60;propertyCategory&#x60; is accepted as an alias. | [optional] |
| **occupancy** | [**BookingSetupRequestOccupancy**](BookingSetupRequestOccupancy.md) |  | [optional] |
| **rooms** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | &#x60;create-property&#x60;: the listing&#39;s rooms and the beds in each — what the Booking.com room&#39;s bedrooms and beds are built from. Saved on the listing first; same shape as &#x60;PUT /v1/listings/{id}/content&#x60; &#x60;rooms&#x60; (a full replacement). | [optional] |
| **advance_booking** | [**BookingSetupRequestAdvanceBooking**](BookingSetupRequestAdvanceBooking.md) |  | [optional] |
| **pricing_type** | **String** | &#x60;create-property&#x60;: pricing type of the first room-rate, set as it is created (no price exists yet, so nothing is lost). &#x60;rlo&#x60; &#x3D; one price with occupancy offsets, for up to &#x60;max_occupancy&#x60; (default: the room&#39;s max adults). &#x60;obp&#x60; and &#x60;los&#x60; only where Booking.com has enabled them for the property. Default: Booking.com&#39;s (&#x60;standard&#x60;). Change it later with &#x60;PATCH /v1/listings/{id}/rate-plans/{ratePlanId}&#x60; &#x60;pricingType&#x60; (which removes that rate&#39;s prices). &#x60;pricingType&#x60; is accepted as an alias. | [optional] |
| **max_occupancy** | **Integer** | &#x60;create-property&#x60; with &#x60;pricing_type: \&quot;rlo\&quot;&#x60; only. &#x60;maxOccupancy&#x60; is accepted as an alias. | [optional] |
| **accepted_payment_types** | **Array&lt;Integer&gt;** | &#x60;create-property&#x60;: the payment methods the property accepts, as Booking.com payment type codes (developers.booking.com, \&quot;Booking.com payment type codes\&quot;); written to the property&#39;s settings (&#x60;accepted_payment_types&#x60;). The same block can be changed later with &#x60;POST /v1/channels/booking/content&#x60; &#x60;type: \&quot;settings\&quot;&#x60;. **Payments by Booking.com itself cannot be switched off through any Booking.com API** — only in the Extranet or by your Booking.com account manager. &#x60;acceptedPaymentTypes&#x60; is accepted as an alias. | [optional] |
| **currency** | **String** | &#x60;create-property&#x60; only. The currency the Booking.com property runs in (ISO 4217, e.g. &#x60;EUR&#x60;). Default: the listing&#39;s currency — never chosen for you. Booking.com allows only its listed currencies for the property&#39;s country (one, or two in its dual-currency countries, e.g. Tunisia: EUR or TND) and the currency can&#39;t be changed after the property is created, so it is checked before anything is created: one Booking.com doesn&#39;t allow is refused with &#x60;422 currency_not_allowed&#x60; naming the ones it does (&#x60;valid_values&#x60;). When it differs from the listing&#39;s currency, prices reach Booking.com only once FX conversion is on for this listing (&#x60;PUT /v1/listings/{id}/markups&#x60; with &#x60;fx&#x60;); see &#x60;nextSteps&#x60;. | [optional] |
| **copy_fees** | **Boolean** | &#x60;create-property&#x60; only. &#x60;false&#x60; creates the property without copying the listing&#39;s fees (cleaning fee, pet fee) as Booking.com charges, now or on later publishes; set them with &#x60;PUT /v1/channels/booking/charges&#x60;. Default &#x60;true&#x60;. &#x60;copyFees&#x60; is accepted as an alias. | [optional] |
| **leid** | **Integer** | Legal entity id — required for &#x60;check-legal-status&#x60;. Only this workspace&#39;s own legal entities answer; any other id is &#x60;404&#x60;. | [optional] |
| **contacts** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | Contacts payload for &#x60;set-contacts&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingSetupRequest.new(
  action: null,
  listing_id: null,
  property_id: null,
  room_id: null,
  legal_entity_id: null,
  legal_entity: null,
  name: Maple Road Apartments,
  property_category: 220,
  occupancy: null,
  rooms: [{&quot;roomType&quot;:&quot;bedroom&quot;,&quot;beds&quot;:[{&quot;bedType&quot;:&quot;queen_bed&quot;,&quot;quantity&quot;:1}]},{&quot;roomType&quot;:&quot;bedroom&quot;,&quot;beds&quot;:[{&quot;bedType&quot;:&quot;single_bed&quot;,&quot;quantity&quot;:2}]}],
  advance_booking: null,
  pricing_type: standard,
  max_occupancy: 4,
  accepted_payment_types: [1,2,3],
  currency: EUR,
  copy_fees: null,
  leid: null,
  contacts: null
)
```

