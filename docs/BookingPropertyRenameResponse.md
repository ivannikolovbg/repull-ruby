# Repull::BookingPropertyRenameResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** |  | [optional] |
| **listing_id** | **String** |  | [optional] |
| **name** | **String** | The name Booking.com holds now, read back. | [optional] |
| **changed** | **Boolean** | &#x60;false&#x60;: the property already had this name; nothing was sent. | [optional] |
| **verified** | **Boolean** | The name was read back from Booking.com after the change. | [optional] |
| **stored** | **Boolean** | Repull&#39;s stored copy of the property name was updated. | [optional] |
| **previous** | [**BookingPropertyRenameResponsePrevious**](BookingPropertyRenameResponsePrevious.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingPropertyRenameResponse.new(
  hotel_id: 17319836,
  listing_id: 30084,
  name: Maple Road Apartments,
  changed: null,
  verified: null,
  stored: null,
  previous: null
)
```

