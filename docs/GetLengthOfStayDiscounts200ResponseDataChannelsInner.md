# Repull::GetLengthOfStayDiscounts200ResponseDataChannelsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **connected** | **Boolean** |  | [optional] |
| **supported_min_nights** | [**GetLengthOfStayDiscounts200ResponseDataChannelsInnerSupportedMinNights**](GetLengthOfStayDiscounts200ResponseDataChannelsInnerSupportedMinNights.md) |  | [optional] |
| **max_min_nights** | **Integer** | Booking.com: the longest tier it takes (30). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetLengthOfStayDiscounts200ResponseDataChannelsInner.new(
  channel: null,
  connected: null,
  supported_min_nights: null,
  max_min_nights: null
)
```

