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
| **unplaced_reservations** | **Integer** | Expedia: bookings the import pulled that are on no listing yet. The import is then &#x60;partial&#x60;: reason &#x60;needs_mapping&#x60; while units are left to map (they land on their listings once the units are mapped), or &#x60;unplaced_reservations&#x60; when every unit is mapped (nothing for the host to do). Not counted in &#x60;reservations&#x60;. | [optional] |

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

