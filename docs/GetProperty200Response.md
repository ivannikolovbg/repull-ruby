# Repull::GetProperty200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_standing** | [**AirbnbListingStanding**](AirbnbListingStanding.md) | Active Airbnb properties: Guest Favorite, quality score and Superhost. Absent when the property has no Airbnb connection. | [optional] |
| **accounts** | [**Array&lt;RecordAccount&gt;**](RecordAccount.md) | The connected account the property belongs to on each channel it is on. List endpoint. | [optional] |
| **id** | **String** | Internal Repull property ID. Equal to the listing id (&#x60;listings.id&#x60;); the same integer is used as &#x60;listingId&#x60; on reservations and &#x60;propertyId&#x60; on availability. | [optional] |
| **name** | **String** | Property name — the host&#39;s internal nickname. | [optional] |
| **public_name** | **String** | The title guests see on the channel (e.g. the Airbnb listing title). &#x60;name&#x60; is the host&#39;s internal nickname for the listing; show &#x60;publicName&#x60; in anything a guest or end user reads. Present on inactive rows too. | [optional] |
| **address** | **String** | Street line only, as stored on the listing — no unit, state or postal code. Kept for existing integrations; read &#x60;addressDetails&#x60; for the full postal address. | [optional] |
| **city** | **String** | City as stored on the listing. Kept for existing integrations; &#x60;addressDetails.city&#x60; is the resolved city. | [optional] |
| **address_details** | [**PostalAddress**](PostalAddress.md) |  | [optional] |
| **latitude** | **String** | Detail endpoint only. Decimal degrees, as a string. | [optional] |
| **longitude** | **String** | Detail endpoint only. Decimal degrees, as a string. | [optional] |
| **currency** | **String** | ISO 4217 currency code for this property&#39;s pricing. | [optional] |
| **status** | **String** | Derived from &#x60;listings.active&#x60;. | [optional] |
| **lifecycle_status** | **String** | The listing&#39;s lifecycle state (e.g. &#x60;live&#x60;, &#x60;draft&#x60;, &#x60;archived&#x60;). | [optional] |
| **created_at** | **Time** | When the property was created. Detail endpoint only. | [optional] |
| **updated_at** | **Time** | Last time this property record changed. Feed the newest value you have seen back as &#x60;?updated_since&#x3D;&#x60; to poll for changes only. List endpoint (&#x60;GET /v1/properties&#x60;) only. | [optional] |
| **channels** | **Array&lt;String&gt;** | OTAs/channels this property is actively published on, as channel-name strings (e.g. &#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;). Empty array when the property has no active channel links. List endpoint (&#x60;GET /v1/properties&#x60;) only. | [optional] |
| **amenities** | [**Array&lt;ListingAmenity&gt;**](ListingAmenity.md) | Amenity rows for the property. Detail endpoint only, and **only present when the caller passes &#x60;?include&#x3D;amenities&#x60;.** Empty array (&#x60;[]&#x60;) when the property has no amenity rows. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetProperty200Response.new(
  airbnb_standing: null,
  accounts: null,
  id: null,
  name: Oceanview Suite #3,
  public_name: Centre Oxford bright single room D,
  address: 2700 Northwest 2nd Avenue,
  city: Miami,
  address_details: null,
  latitude: 25.7617,
  longitude: -80.1918,
  currency: USD,
  status: null,
  lifecycle_status: null,
  created_at: null,
  updated_at: null,
  channels: [airbnb, booking],
  amenities: null,
  import_notice: null
)
```

