# Repull::ListingChannel

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **platform** | **String** |  | [optional] |
| **external_id** | **String** | ID in the platform (Airbnb listing id, Booking room id, etc.) | [optional] |
| **active** | **Boolean** |  | [optional] |
| **sync_enabled** | **Boolean** |  | [optional] |
| **account** | [**RecordAccount**](RecordAccount.md) | The connected account this listing belongs to on this channel — for Airbnb the host account (&#x60;externalAccountId&#x60; is the Airbnb host id). The same account &#x60;account.disconnected&#x60; names, so a disconnect can be matched to its listings. Null when it cannot be resolved. | [optional] |
| **channel_currency** | **String** | &#x60;GET /v1/listings/{id}&#x60; only. The channel&#39;s currency — the channel reads every price in it. When it differs from the listing&#39;s &#x60;currency&#x60;, prices reach this channel only with &#x60;fx.enabled&#x60; (otherwise &#x60;422 currency_mismatch&#x60;). &#x60;null&#x60; when the channel&#39;s currency is not known (e.g. Vrbo, PMS links). See https://repull.dev/docs/currencies. | [optional] |
| **fx** | [**ListingChannelFx**](ListingChannelFx.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingChannel.new(
  platform: airbnb,
  external_id: null,
  active: null,
  sync_enabled: null,
  account: null,
  channel_currency: EUR,
  fx: null
)
```

