# Repull::BookingPropertyRenameRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** | The property name guests see on Booking.com. 3–255 characters, no emoji, none of &#x60;| &lt; &gt;&#x60;, not all capitals. |  |

## Example

```ruby
require 'repull'

instance = Repull::BookingPropertyRenameRequest.new(
  name: Maple Road Apartments
)
```

