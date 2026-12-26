# Repull::AvailabilityWriteResultSyncedChannelsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **channel** | **String** | &#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, or another connected channel. | [optional] |
| **channel_listing_id** | **String** | The channel&#39;s own id for the listing or room. | [optional] |
| **status** | **String** | &#x60;accepted&#x60;: the channel took the write in this request. &#x60;queued&#x60; (Vrbo and Expedia): the change is on its way and is read back or pushed shortly after; for Vrbo, &#x60;GET /v1/listings/{id}/calendar-sync&#x60; shows the outcome. &#x60;failed&#x60;: the channel refused the push; see &#x60;error&#x60;. | [optional] |
| **error** | **String** |  | [optional] |
| **auth_error** | **Boolean** | True when the channel&#39;s authorization has expired: reconnect, don&#39;t retry. | [optional] |
| **currency** | **String** | FX conversion on: the channel&#39;s currency the price was sent in. Absent when no conversion happened. | [optional] |
| **source_currency** | **String** | FX conversion on: the listing&#39;s currency the price was set in. | [optional] |
| **fx_rate** | **Float** | Units of &#x60;currency&#x60; per 1 &#x60;sourceCurrency&#x60; — the ECB euro reference rate used, before the markup. | [optional] |
| **fx_rate_date** | **Date** | The ECB reference date of &#x60;fxRate&#x60;. | [optional] |
| **fx_markup_pct** | **Float** | Percent added on top of the converted price (&#x60;fx.markupPct&#x60;). | [optional] |
| **price_refused** | [**AvailabilityWriteResultSyncedChannelsInnerPriceRefused**](AvailabilityWriteResultSyncedChannelsInnerPriceRefused.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityWriteResultSyncedChannelsInner.new(
  listing_id: null,
  channel: booking,
  channel_listing_id: null,
  status: null,
  error: null,
  auth_error: null,
  currency: EUR,
  source_currency: USD,
  fx_rate: 0.961538,
  fx_rate_date: Wed Dec 23 00:00:00 UTC 2026,
  fx_markup_pct: 0,
  price_refused: null
)
```

