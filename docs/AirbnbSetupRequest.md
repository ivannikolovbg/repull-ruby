# Repull::AirbnbSetupRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **action** | **String** |  |  |
| **type** | **String** | &#x60;create-property&#x60;: the kind of building. &#x60;BNB&#x60; for a bed &amp; breakfast, &#x60;SERVICED_APARTMENT&#x60; for a serviced-apartment building. | [optional] |
| **name** | **String** | &#x60;create-property&#x60;: the property name guests see. | [optional] |
| **host_id** | **String** | &#x60;create-property&#x60;: the Airbnb account that will own the property. Required only when the workspace has several Airbnb accounts connected. | [optional] |
| **property_id** | **String** | The Airbnb property id (a string — 19 digits). Required for every action except &#x60;create-property&#x60;. | [optional] |
| **listing_id** | **Integer** | A Repull listing id. &#x60;add-room&#x60;: the listing to create as a room. &#x60;link-listing&#x60; / &#x60;unlink-listing&#x60;: the Airbnb listing to move in or out. &#x60;create-property&#x60;: optional, the listing to copy the shared settings from. | [optional] |
| **replace_settings** | **Boolean** | &#x60;link-listing&#x60;: must be &#x60;true&#x60; — you accept that the property&#39;s check-in/out, house rules, Instant Book, cancellation and address replace the listing&#39;s. | [optional] |
| **confirm** | **String** | &#x60;delete-property&#x60;: must equal &#x60;property_id&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbSetupRequest.new(
  action: null,
  type: null,
  name: null,
  host_id: null,
  property_id: 1516536547027629608,
  listing_id: 41821,
  replace_settings: null,
  confirm: null
)
```

