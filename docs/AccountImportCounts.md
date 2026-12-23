# Repull::AccountImportCounts

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listings** | **Integer** |  | [optional] |
| **reservations** | **Integer** |  | [optional] |
| **conversations** | **Integer** |  | [optional] |
| **messages** | **Integer** |  | [optional] |
| **reviews** | **Integer** |  | [optional] |
| **payments** | **Integer** |  | [optional] |
| **unplaced_reservations** | **Integer** | Expedia: bookings the import pulled that are on no listing yet because their units are not mapped (the import is then &#x60;partial&#x60; with reason &#x60;needs_mapping&#x60;). They land on their listings once the units are mapped. Not counted in &#x60;reservations&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AccountImportCounts.new(
  listings: null,
  reservations: null,
  conversations: null,
  messages: null,
  reviews: null,
  payments: null,
  unplaced_reservations: null
)
```

