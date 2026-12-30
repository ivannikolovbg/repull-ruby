# Repull::UpdateListingSettings200ResponseListing

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **updated** | **Array&lt;String&gt;** | The listing&#39;s own values that changed. A &#x60;sameDayCutoff&#x60; that Airbnb or Booking.com took is listed as &#x60;advanceNotice&#x60;, the listing value it sets. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettings200ResponseListing.new(
  updated: null
)
```

