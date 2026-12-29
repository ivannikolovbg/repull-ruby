# Repull::PullListingFromBooking200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **channel** | **String** |  |  |
| **connection_id** | **String** | The Booking.com property connection the values came from. | [optional] |
| **external_id** | **String** | The Booking.com hotel id. |  |
| **refreshed_from_channel** | **Boolean** | True when Booking.com answered and the stored copy was rewritten from it. |  |
| **refresh_error** | **String** | Present when &#x60;refreshedFromChannel&#x60; is false: why Booking.com did not answer. | [optional] |
| **sections** | **Array&lt;String&gt;** |  |  |
| **pulled_at** | **Time** |  |  |
| **next_pull_available_at** | **Time** | Earliest time another pull of this listing is accepted. |  |
| **min_interval_seconds** | **Integer** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::PullListingFromBooking200Response.new(
  listing_id: 48213,
  channel: null,
  connection_id: 4812,
  external_id: 1234567,
  refreshed_from_channel: null,
  refresh_error: null,
  sections: [&quot;details&quot;,&quot;description&quot;,&quot;photos&quot;,&quot;rooms&quot;,&quot;policies&quot;],
  pulled_at: null,
  next_pull_available_at: null,
  min_interval_seconds: 900
)
```

