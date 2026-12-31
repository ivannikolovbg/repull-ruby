# Repull::PropertyAvailability

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Repull property id (equal to &#x60;listings.id&#x60;), emitted as a string like every other id in the API. |  |
| **currency** | **String** | ISO 4217 currency code for the nightly prices in &#x60;days&#x60;. |  |
| **days** | [**Array&lt;PropertyAvailabilityDay&gt;**](PropertyAvailabilityDay.md) | Per-date calendar for the requested window (capped at 366 days), ordered ascending by date. Contains only dates we hold data for — it may be shorter than the window, or empty. |  |
| **coverage** | [**PropertyAvailabilityCoverage**](PropertyAvailabilityCoverage.md) |  |  |
| **stored_window** | [**PropertyAvailabilityStoredWindow**](PropertyAvailabilityStoredWindow.md) |  | [optional] |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) | How recently the Airbnb calendar was synced into Repull&#39;s copy, as on every Airbnb read. &#x60;null&#x60; when the property is not on Airbnb. When this listing&#39;s calendar was never imported from Airbnb (for example, it was connected while unlisted on Airbnb), it reads &#x60;stale: true&#x60;, &#x60;reason: &#39;never_synced&#39;&#x60; and &#x60;lastSyncedAt: null&#x60; whatever the account&#39;s own last sync — Repull holds only the nights written since. Activating the listing, or &#x60;POST /v1/connections/{id}/imports&#x60; with &#x60;scope: \&quot;listings\&quot;&#x60;, imports the missing nights. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PropertyAvailability.new(
  property_id: 12345,
  currency: USD,
  days: null,
  coverage: null,
  stored_window: null,
  data_freshness: null
)
```

