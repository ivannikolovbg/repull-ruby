# Repull::Quote

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **website_id** | **String** | The booking website the stay was priced against. Null when &#x60;pricingSource&#x60; is &#x60;listing&#x60;. | [optional] |
| **pricing_source** | **String** | What the price is based on. &#x60;website&#x60;: the workspace&#39;s booking website, with its markup, custom fees and tax overrides. &#x60;listing&#x60;: the host&#39;s own rates, fees and taxes for the listing (the workspace has no booking website). &#x60;pms&#x60;: a live quote from the PMS that manages the listing (named in &#x60;provider&#x60;), at the PMS&#39;s own price. A listing or PMS price does not include the guest fees a channel such as Airbnb or Booking.com adds on its side. | [optional] |
| **provider** | **String** | The PMS that priced the stay, when &#x60;pricingSource&#x60; is &#x60;pms&#x60; (e.g. &#x60;streamline&#x60;). | [optional] |
| **check_in** | **Date** |  | [optional] |
| **check_out** | **Date** |  | [optional] |
| **guests** | **Integer** |  | [optional] |
| **nights** | **Integer** |  | [optional] |
| **available** | **Boolean** | False when the listing is unavailable for the range or outside its min/max stay. That is an answer, not an error. | [optional] |
| **reason** | **String** | Why it is unavailable. Present only when &#x60;available&#x60; is false. | [optional] |
| **currency** | **String** |  | [optional] |
| **available_units** | **Float** |  | [optional] |
| **pricing** | [**QuotePricing**](QuotePricing.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::Quote.new(
  listing_id: null,
  website_id: null,
  pricing_source: null,
  provider: streamline,
  check_in: null,
  check_out: null,
  guests: null,
  nights: null,
  available: null,
  reason: null,
  currency: null,
  available_units: null,
  pricing: null
)
```

