# Repull::UpdateAirbnbCheckoutGuide200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **requests_before_checkout** | **String** | What the guest is asked to do before leaving, as one text. &#x60;null&#x60; when empty. | [optional] |
| **lock_up** | [**GetAirbnbCheckoutGuide200ResponseLockUp**](GetAirbnbCheckoutGuide200ResponseLockUp.md) |  | [optional] |
| **requests_source** | **String** | Where the request fields come from: &#x60;airbnb&#x60; &#x3D; Repull&#39;s copy of Airbnb&#39;s current read (see &#x60;requestsSyncedAt&#x60;); &#x60;legacy_sync&#x60; &#x3D; the listing has not been read on Airbnb&#39;s newer API yet, so the values come from the older sync (it has no local rules or quiet hours); &#x60;none&#x60; &#x3D; no data yet. &#x60;?source&#x3D;live&#x60; reads Airbnb now. | [optional] |
| **requests_synced_at** | **Time** | When Repull last read these fields from Airbnb. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbCheckoutGuide200ResponseData.new(
  requests_before_checkout: Please close all windows before you leave.,
  lock_up: null,
  requests_source: null,
  requests_synced_at: null
)
```

