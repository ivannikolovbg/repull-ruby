# Repull::ConfirmReservation200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **confirmation_code** | **String** |  | [optional] |
| **listing_id** | **String** |  | [optional] |
| **status** | **String** | The status it is back to (normally &#x60;confirmed&#x60;). | [optional] |
| **check_in** | **Date** |  | [optional] |
| **check_out** | **Date** |  | [optional] |
| **updated_at** | **String** |  | [optional] |
| **already_confirmed** | **Boolean** | Present and true when the reservation was not cancelled. Nothing was changed. | [optional] |
| **confirmed_in** | **String** | Present when it was reinstated. | [optional] |
| **channels** | [**ConfirmReservation200ResponseChannels**](ConfirmReservation200ResponseChannels.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConfirmReservation200Response.new(
  id: null,
  confirmation_code: null,
  listing_id: null,
  status: confirmed,
  check_in: null,
  check_out: null,
  updated_at: null,
  already_confirmed: null,
  confirmed_in: null,
  channels: null
)
```

