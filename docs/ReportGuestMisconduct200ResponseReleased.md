# Repull::ReportGuestMisconduct200ResponseReleased

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **released_on** | **Array&lt;String&gt;** | Your other channels the nights were reopened on. | [optional] |
| **not_released_on** | **Array&lt;String&gt;** | Channels that did not accept the update. Retry with &#x60;PUT /v1/availability/{listingId}&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReportGuestMisconduct200ResponseReleased.new(
  released_on: [&quot;airbnb&quot;,&quot;vrbo&quot;],
  not_released_on: []
)
```

